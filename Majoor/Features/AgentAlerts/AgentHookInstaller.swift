import Foundation

/// Adds / removes Majoor's hooks in Claude Code (`~/.claude/settings.json`)
/// and Codex (`~/.codex/hooks.json`). Both use the same hooks format:
///
///     { "hooks": { "Stop": [ { "hooks": [ { "type": "command", "command": "…" } ] } ] } }
///
/// Rules: only ever touch entries whose command points at our script, keep
/// every other key and hook as-is, back the file up before writing, and
/// refuse to write a file we can't parse.
enum AgentHookInstaller {
    enum InstallError: LocalizedError {
        case notFound(String)
        case unreadable(String)

        var errorDescription: String? {
            switch self {
            case .notFound(let what): return "\(what) isn't installed on this Mac."
            case .unreadable(let path): return "Couldn't read \(path) as JSON, so it was left untouched."
            }
        }
    }

    /// Every command we add contains this, so we can find (and only remove) ours.
    static let marker = "/.majoor/bin/agent-hook"

    /// Settable so tests can point the installer at a scratch folder;
    /// `$MAJOOR_AGENT_HOME` does the same for a whole test build, so it never
    /// reads or upgrades the real `~/.claude` / `~/.codex`.
    static var home: URL = {
        if let dir = ProcessInfo.processInfo.environment["MAJOOR_AGENT_HOME"], !dir.isEmpty {
            return URL(fileURLWithPath: dir, isDirectory: true)
        }
        return FileManager.default.homeDirectoryForCurrentUser
    }()

    static var scriptURL: URL { home.appendingPathComponent(".majoor/bin/agent-hook") }

    private static func toolDir(_ s: AgentAlertsController.Source) -> URL {
        switch s {
        case .claude: return home.appendingPathComponent(".claude", isDirectory: true)
        case .codex: return home.appendingPathComponent(".codex", isDirectory: true)
        }
    }

    static func configURL(_ s: AgentAlertsController.Source) -> URL {
        switch s {
        case .claude: return toolDir(s).appendingPathComponent("settings.json")
        case .codex: return toolDir(s).appendingPathComponent("hooks.json")
        }
    }

    /// One hook we add: the agent's event, an optional matcher, the argument
    /// our script receives, and how long the agent may wait for it.
    struct HookSpec {
        let hook: String
        var matcher: String? = nil
        let arg: String
        var timeout: Int = 5
    }

    /// Longest a Claude Code permission request / question stays answerable
    /// from the notch (seconds). Claude Code shows its own prompt at the same
    /// time (verified in 2.1.333: the dialog appears before the hook even
    /// starts, and answering it there applies at once), so waiting costs the
    /// user nothing; this only bounds how long a forgotten request keeps a
    /// tiny `sh` + `nc` pair alive. Majoor closes the connection as soon as
    /// the request is settled anywhere else (terminal answer, next tool, Stop,
    /// SessionEnd), so in practice they're short-lived.
    static let answerWait = 3600

    /// Wait for an unattended run (`claude -p`, Agent SDK scripts:
    /// `CLAUDE_CODE_SESSION_ATTENDED=0`). Nothing else can answer those, so
    /// a short window lets you approve from the notch without stalling a
    /// script or CI job for long when nobody's looking.
    static let unattendedWait = 30

    /// Bumped whenever the script changes, so launch can tell an old install.
    static let scriptVersion = 3

    static func events(_ s: AgentAlertsController.Source) -> [HookSpec] {
        switch s {
        case .claude:
            return [
                HookSpec(hook: "SessionStart", arg: "start"),
                HookSpec(hook: "UserPromptSubmit", arg: "prompt"),
                HookSpec(hook: "PreToolUse", matcher: "AskUserQuestion", arg: "question"),
                HookSpec(hook: "PermissionRequest", arg: "permission", timeout: answerWait + 30),
                HookSpec(hook: "PostToolUse", arg: "tool"),
                HookSpec(hook: "Notification", arg: "attention"),
                HookSpec(hook: "Stop", arg: "stop"),
                HookSpec(hook: "SessionEnd", arg: "end"),
            ]
        case .codex:
            // Codex has no Notification hook; PermissionRequest covers "needs you".
            return [
                HookSpec(hook: "SessionStart", arg: "start"),
                HookSpec(hook: "UserPromptSubmit", arg: "prompt"),
                HookSpec(hook: "PermissionRequest", arg: "permission"),
                HookSpec(hook: "PostToolUse", arg: "tool"),
                HookSpec(hook: "Stop", arg: "stop"),
                HookSpec(hook: "SessionEnd", arg: "end"),
            ]
        }
    }

    private static func command(_ s: AgentAlertsController.Source, _ arg: String) -> String {
        let script = scriptURL.path.replacingOccurrences(of: "'", with: "'\\''")
        return "'\(script)' \(s.rawValue) \(arg)"
    }

    static func isAvailable(_ s: AgentAlertsController.Source) -> Bool {
        var isDir: ObjCBool = false
        return FileManager.default.fileExists(atPath: toolDir(s).path, isDirectory: &isDir) && isDir.boolValue
    }

    static func isInstalled(_ s: AgentAlertsController.Source) -> Bool {
        guard let text = try? String(contentsOf: configURL(s).resolvingSymlinksInPath(), encoding: .utf8) else { return false }
        return text.contains(marker)
    }

    /// Codex runs a hook from `hooks.json` only after the user reviews it in
    /// Codex (`/hooks`); it then records `[hooks.state."<file>:<event>:<group>:<hook>"]`
    /// with a `trusted_hash` in `config.toml`. Claude Code has no such step,
    /// so without this check Codex looks connected but sends nothing.
    /// Returns how many of Majoor's Codex hooks have no trust entry (or are
    /// turned off). It can't tell a stale hash (hook edited since review), so
    /// 0 means "reviewed once", not "certainly running".
    static func codexHooksAwaitingReview() -> Int {
        let file = configURL(.codex).resolvingSymlinksInPath()
        guard let root = try? readConfig(file), let hooks = root["hooks"] as? [String: Any] else { return 0 }
        let toml = (try? String(contentsOf: toolDir(.codex).appendingPathComponent("config.toml"), encoding: .utf8)) ?? ""
        let states = codexHookStates(toml)
        var waiting = 0
        for (event, value) in hooks {
            for (g, group) in ((value as? [[String: Any]]) ?? []).enumerated() {
                for (h, hook) in ((group["hooks"] as? [[String: Any]]) ?? []).enumerated()
                where ((hook["command"] as? String) ?? "").contains(marker) {
                    let key = "\(configURL(.codex).path):\(snakeCase(event)):\(g):\(h)"
                    if states[key] != true { waiting += 1 }
                }
            }
        }
        return waiting
    }

    /// `[hooks.state."KEY"]` tables in Codex's config.toml → trusted and not disabled.
    static func codexHookStates(_ toml: String) -> [String: Bool] {
        var out: [String: Bool] = [:]
        var key: String?
        var trusted = false, disabled = false
        func flush() { if let key { out[key] = trusted && !disabled } }
        for raw in toml.split(separator: "\n", omittingEmptySubsequences: false) {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.hasPrefix("[") {
                flush()
                key = nil; trusted = false; disabled = false
                let prefix = "[hooks.state.\""
                if line.hasPrefix(prefix), line.hasSuffix("\"]") {
                    key = String(line.dropFirst(prefix.count).dropLast(2))
                }
            } else if key != nil {
                if line.hasPrefix("trusted_hash") { trusted = true }
                if line.replacingOccurrences(of: " ", with: "") == "enabled=false" { disabled = true }
            }
        }
        flush()
        return out
    }

    /// "PermissionRequest" → "permission_request" (Codex's hook-state keys).
    static func snakeCase(_ s: String) -> String {
        var out = ""
        for (i, c) in s.enumerated() {
            if c.isUppercase, i > 0 { out += "_" }
            out += c.lowercased()
        }
        return out
    }

    /// Connected, but by an older Majoor that added fewer hooks.
    static func needsUpgrade(_ s: AgentAlertsController.Source) -> Bool {
        guard let text = try? String(contentsOf: configURL(s).resolvingSymlinksInPath(), encoding: .utf8),
              text.contains(marker) else { return false }
        let escaped = text.replacingOccurrences(of: "\\/", with: "/")
        if events(s).contains(where: { !escaped.contains("\(s.rawValue) \($0.arg)\"") }) { return true }
        // Same hooks, older timeouts (e.g. the 35 s permission wait of v1).
        guard let root = try? readConfig(configURL(s).resolvingSymlinksInPath()),
              let hooks = root["hooks"] as? [String: Any] else { return false }
        for spec in events(s) {
            let groups = hooks[spec.hook] as? [[String: Any]] ?? []
            let ours = groups.flatMap { ($0["hooks"] as? [[String: Any]]) ?? [] }
                .filter { (($0["command"] as? String) ?? "").contains(marker) }
            if ours.contains(where: { ($0["timeout"] as? Int) != spec.timeout }) { return true }
        }
        return false
    }

    // MARK: - Install / uninstall

    static func install(_ s: AgentAlertsController.Source) throws {
        guard isAvailable(s) else { throw InstallError.notFound(s.name) }
        try writeScript()

        let url = configURL(s).resolvingSymlinksInPath()
        var root = try readConfig(url)
        var hooks = removingOurs(from: root["hooks"] as? [String: Any] ?? [:])

        for spec in events(s) {
            var groups = hooks[spec.hook] as? [[String: Any]] ?? []
            var group: [String: Any] = ["hooks": [[
                "type": "command",
                "command": command(s, spec.arg),
                "timeout": spec.timeout,
            ]]]
            if let matcher = spec.matcher { group["matcher"] = matcher }
            groups.append(group)
            hooks[spec.hook] = groups
        }
        root["hooks"] = hooks
        try writeConfig(root, to: url)
    }

    static func uninstall(_ s: AgentAlertsController.Source) throws {
        if s == .claude { try uninstallUsageMeter() }
        let url = configURL(s).resolvingSymlinksInPath()
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        var root = try readConfig(url)
        guard let hooks = root["hooks"] as? [String: Any] else { return }
        let cleaned = removingOurs(from: hooks)
        if cleaned.isEmpty { root.removeValue(forKey: "hooks") } else { root["hooks"] = cleaned }
        try writeConfig(root, to: url)
    }

    // MARK: - Usage meter (Claude Code statusline)

    /// Your own statusLine, saved while Majoor's is in place, and the command
    /// Majoor's runs after forwarding the usage JSON.
    static var savedStatusLineURL: URL { home.appendingPathComponent(".majoor/claude-statusline.json") }
    static var savedStatusCommandURL: URL { home.appendingPathComponent(".majoor/claude-statusline") }

    static var usageMeterInstalled: Bool {
        guard let root = try? readConfig(configURL(.claude).resolvingSymlinksInPath()),
              let line = root["statusLine"] as? [String: Any] else { return false }
        return ((line["command"] as? String) ?? "").contains(marker)
    }

    /// Points Claude Code's statusLine at `agent-hook claude statusline`,
    /// which forwards the rate-limit JSON to Majoor and then runs your own
    /// statusline command (saved aside) with the same input, so your
    /// statusline looks exactly as before.
    static func installUsageMeter() throws {
        guard isAvailable(.claude) else { throw InstallError.notFound(AgentAlertsController.Source.claude.name) }
        try writeScript()
        let url = configURL(.claude).resolvingSymlinksInPath()
        var root = try readConfig(url)
        let current = root["statusLine"] as? [String: Any]
        if let current, ((current["command"] as? String) ?? "").contains(marker) { return }
        let fm = FileManager.default
        try? fm.removeItem(at: savedStatusLineURL)
        try? fm.removeItem(at: savedStatusCommandURL)
        if let current {
            let data = try JSONSerialization.data(withJSONObject: current, options: [.prettyPrinted, .sortedKeys])
            try data.write(to: savedStatusLineURL, options: .atomic)
            if let cmd = current["command"] as? String, !cmd.isEmpty {
                try (cmd + "\n").write(to: savedStatusCommandURL, atomically: true, encoding: .utf8)
            }
        }
        var line: [String: Any] = ["type": "command", "command": command(.claude, "statusline")]
        if let padding = current?["padding"] { line["padding"] = padding }
        if let refresh = current?["refreshInterval"] { line["refreshInterval"] = refresh }
        root["statusLine"] = line
        try writeConfig(root, to: url)
    }

    /// Puts your own statusLine back (or none, if you had none).
    static func uninstallUsageMeter() throws {
        let url = configURL(.claude).resolvingSymlinksInPath()
        let fm = FileManager.default
        defer {
            try? fm.removeItem(at: savedStatusLineURL)
            try? fm.removeItem(at: savedStatusCommandURL)
        }
        guard fm.fileExists(atPath: url.path) else { return }
        var root = try readConfig(url)
        guard let line = root["statusLine"] as? [String: Any],
              ((line["command"] as? String) ?? "").contains(marker) else { return }
        if let data = try? Data(contentsOf: savedStatusLineURL),
           let saved = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            root["statusLine"] = saved
        } else {
            root.removeValue(forKey: "statusLine")
        }
        try writeConfig(root, to: url)
    }

    /// Drops every hook whose command contains `marker`, then any group or
    /// event left empty by that. Everything else is returned untouched.
    private static func removingOurs(from hooks: [String: Any]) -> [String: Any] {
        var out: [String: Any] = [:]
        for (event, value) in hooks {
            guard let groups = value as? [[String: Any]] else { out[event] = value; continue }
            var kept: [[String: Any]] = []
            for var group in groups {
                guard let entries = group["hooks"] as? [[String: Any]] else { kept.append(group); continue }
                let remaining = entries.filter { !(($0["command"] as? String)?.contains(marker) ?? false) }
                if remaining.isEmpty && !entries.isEmpty { continue }
                group["hooks"] = remaining
                kept.append(group)
            }
            if !kept.isEmpty { out[event] = kept }
        }
        return out
    }

    private static func readConfig(_ url: URL) throws -> [String: Any] {
        guard FileManager.default.fileExists(atPath: url.path) else { return [:] }
        let data = try Data(contentsOf: url)
        if data.allSatisfy({ $0 == 0x20 || $0 == 0x0A || $0 == 0x0D || $0 == 0x09 }) { return [:] }
        guard let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw InstallError.unreadable(url.path.replacingOccurrences(of: home.path, with: "~"))
        }
        return obj
    }

    private static func writeConfig(_ root: [String: Any], to url: URL) throws {
        let fm = FileManager.default
        if fm.fileExists(atPath: url.path) {
            let backup = url.appendingPathExtension("majoor-backup")
            try? fm.removeItem(at: backup)
            try fm.copyItem(at: url, to: backup)
        }
        var data = try JSONSerialization.data(withJSONObject: root,
                                              options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
        data.append(0x0A)
        try data.write(to: url, options: .atomic)
    }

    // MARK: - Script

    /// True when the installed script is older than this build's.
    static var scriptIsCurrent: Bool {
        guard let text = try? String(contentsOf: scriptURL, encoding: .utf8) else { return false }
        return text.contains("# majoor-agent-hook v\(scriptVersion)")
    }

    /// Tiny forwarder the hooks call: `agent-hook <claude|codex> <event>` with
    /// the hook's JSON on stdin. It sends one JSON line to Majoor's socket
    /// (`~/.majoor/agent.sock`, see `AgentBridge`) with `/usr/bin/nc` and
    /// prints whatever Majoor answers, which is nothing except for a Claude
    /// Code permission request or question answered from the notch.
    ///
    /// Never in the way: no socket (Majoor not running) → exit 0 at once,
    /// with no output. Always exits 0. Only a Claude Code `permission` event
    /// waits (up to `answerWait`); Claude Code's own prompt is on screen the
    /// whole time and answering it there settles the request, after which
    /// Majoor closes the connection. If the agent kills the hook, the trap
    /// takes nc down too; Majoor also notices the PID is gone and drops the card.
    static func writeScript() throws {
        let script = """
        #!/bin/sh
        # majoor-agent-hook v\(scriptVersion)
        # Installed by Majoor: forwards Claude Code / Codex hook events to the notch.
        # Usage: agent-hook <claude|codex> <event>   (hook JSON on stdin)
        # Remove it from the notch: Agents tab → Disconnect.
        m="${MAJOOR_DIR:-$HOME/.majoor}"
        sock="$m/agent.sock"
        if [ "$2" = statusline ]; then
          # Usage meter: hand Majoor the rate limits (never waiting on it), then
          # draw your own statusline from the same JSON, if you had one.
          payload=$(cat)
          if [ -S "$sock" ] && [ -O "$sock" ]; then
            printf '{"v":\(scriptVersion),"source":"claude","event":"statusline","pid":0,"payload":%s}\\n' "${payload:-null}" \\
              | /usr/bin/nc -U -w 1 "$sock" >/dev/null 2>&1 &
          fi
          [ -s "$m/claude-statusline" ] && printf '%s' "$payload" | /bin/sh "$m/claude-statusline"
          exit 0
        fi
        if [ ! -S "$sock" ] || [ ! -O "$sock" ]; then cat >/dev/null; exit 0; fi
        payload=$(cat)
        [ -n "$payload" ] || payload=null
        clean() { printf '%s' "$1" | /usr/bin/tr -cd 'A-Za-z0-9._-'; }
        field() { printf '%s' "$payload" | /usr/bin/grep -o "\\"$1\\" *: *\\"[^\\"]*\\"" | /usr/bin/head -n 1; }
        if [ "$2" = tool ]; then
          # Tool output can be huge; Majoor only needs the session, folder and tool.
          out=""
          for k in session_id cwd tool_name; do
            v=$(field $k); [ -n "$v" ] && out="${out:+$out,}$v"
          done
          payload="{$out}"
        fi
        w=3
        att=1
        [ "${CLAUDE_CODE_SESSION_ATTENDED:-1}" = 0 ] && att=0
        if [ "$1" = claude ] && [ "$2" = permission ]; then
          w=\(answerWait); [ $att = 0 ] && w=\(unattendedWait)
        fi
        line=$(printf '{"v":\(scriptVersion),"source":"%s","event":"%s","app":"%s","host":"%s","pid":%s,"attended":%s,"payload":%s}' \\
          "$(clean "$1")" "$(clean "$2")" "$(clean "${__CFBundleIdentifier:-}")" \\
          "$(clean "${CLAUDE_CODE_HOST_SESSION_ID:-}")" "$$" "$att" "$payload")
        /usr/bin/nc -U -w "$w" "$sock" 2>/dev/null <<MAJOOR_EOF &
        $line
        MAJOOR_EOF
        nc=$!
        trap 'kill $nc 2>/dev/null; exit 0' TERM INT HUP
        wait $nc
        exit 0

        """
        let fm = FileManager.default
        try fm.createDirectory(at: scriptURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try script.write(to: scriptURL, atomically: true, encoding: .utf8)
        try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: scriptURL.path)
    }
}
