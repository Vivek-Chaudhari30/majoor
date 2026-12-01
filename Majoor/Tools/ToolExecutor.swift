import Foundation

/// Result of executing a tool. `summary` is the natural-language phrase fed
/// back to the model as the tool's `content`, e.g. "Opened Gmail in Safari".
/// The model uses it to produce its final spoken reply.
struct ToolResult: Sendable {
    let ok: Bool
    let summary: String
}

enum ToolExecutor {
    /// Run one model-chosen tool. Notch tools hop to the main actor (their
    /// controllers are main-actor); the rest run `open` / `osascript` off it.
    @discardableResult
    static func execute(_ call: ToolCall) async -> ToolResult {
        if TextTools.names.contains(call.name) {
            return await TextTools.execute(call)
        }
        if NotchTools.names.contains(call.name) {
            let name = call.name
            let args = call.arguments
            return await MainActor.run { NotchTools.execute(name, args) }
        }
        return executeSystemTool(call)
    }

    private static func executeSystemTool(_ call: ToolCall) -> ToolResult {
        switch call.name {
        case "open_app":
            guard let raw = call.arguments["name"] as? String, !raw.isEmpty else {
                return ToolResult(ok: false, summary: "open_app missing name")
            }
            switch AppCatalog.resolve(spokenName: raw) {
            case .app(let canonical):
                if runOpen(["-a", canonical]) {
                    return ToolResult(ok: true, summary: "Opened \(canonical)")
                }
                if let match = AppCatalog.closestInstalledApp(to: canonical), match != canonical,
                   runOpen(["-a", match]) {
                    return ToolResult(ok: true, summary: "No app is called \(canonical); opened the closest installed app, \(match).")
                }
                return ToolResult(ok: false, summary: "App not found: \(canonical). Nothing was opened. Offer to search the web for it instead.")
            case .url(let url):
                let ok = runOpen([url.absoluteString])
                return ToolResult(ok: ok, summary: ok ? "Opened \(url.absoluteString)" : "Could not open \(url.absoluteString)")
            }

        case "open_url":
            guard let urlString = call.arguments["url"] as? String,
                  let url = normalizedURL(urlString) else {
                return ToolResult(ok: false, summary: "open_url got an invalid URL")
            }
            let ok = runOpen([url.absoluteString])
            return ToolResult(ok: ok, summary: ok ? "Opened \(url.absoluteString)" : "Could not open \(url.absoluteString)")

        case "open_url_in_app":
            guard let urlString = call.arguments["url"] as? String,
                  let url = normalizedURL(urlString) else {
                return ToolResult(ok: false, summary: "open_url_in_app got an invalid URL")
            }
            guard let appRaw = call.arguments["app"] as? String, !appRaw.isEmpty else {
                return ToolResult(ok: false, summary: "open_url_in_app missing app")
            }
            let appName: String = {
                if case .app(let canonical) = AppCatalog.resolve(spokenName: appRaw) { return canonical }
                return appRaw
            }()
            let ok = runOpen(["-a", appName, url.absoluteString])
            return ToolResult(
                ok: ok,
                summary: ok ? "Opened \(url.absoluteString) in \(appName)"
                            : "App not found: \(appName). Nothing was opened."
            )

        case "search_web":
            guard let query = call.arguments["query"] as? String, !query.isEmpty else {
                return ToolResult(ok: false, summary: "search_web missing query")
            }
            let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
            let ok = runOpen(["https://www.google.com/search?q=\(encoded)"])
            return ToolResult(ok: ok, summary: ok ? "Searched the web for \"\(query)\"" : "Search failed")

        case "remember":
            guard let fact = call.arguments["fact"] as? String, !fact.isEmpty else {
                return ToolResult(ok: false, summary: "remember missing fact")
            }
            Task { @MainActor in MemoryStore.shared.append(fact) }
            return ToolResult(ok: true, summary: "Saved: \(fact)")

        case "system_command":
            guard let command = call.arguments["command"] as? String else {
                return ToolResult(ok: false, summary: "system_command missing command")
            }
            if let blocked = RiskyCommandGate.hold(command) {
                return blocked
            }
            return runSystemCommand(command)

        default:
            Log.error("Unknown tool: \(call.name)")
            return ToolResult(ok: false, summary: "Unknown tool: \(call.name)")
        }
    }

    /// Run a risky command the user just confirmed out loud (see RiskyCommandGate).
    static func runConfirmed(_ command: String) -> ToolResult {
        runSystemCommand(command)
    }

    // MARK: - System commands

    private static func runSystemCommand(_ command: String) -> ToolResult {
        let script: String
        let summary: String
        switch command {
        case "toggle_dark_mode":
            script  = "tell application \"System Events\" to tell appearance preferences to set dark mode to not dark mode"
            summary = "Toggled dark mode"
        case "mute":
            script  = "set volume with output muted"
            summary = "Muted volume"
        case "unmute":
            script  = "set volume without output muted"
            summary = "Unmuted volume"
        case "empty_trash":
            script  = "tell application \"Finder\" to empty trash"
            summary = "Emptied the trash"
        case "sleep":
            script  = "tell application \"System Events\" to sleep"
            summary = "Putting Mac to sleep"
        case "lock":
            // Ctrl+Cmd+Q is the lock shortcut on modern macOS.
            script  = "tell application \"System Events\" to keystroke \"q\" using {control down, command down}"
            summary = "Locked the screen"
        default:
            return ToolResult(ok: false, summary: "Unknown system command: \(command)")
        }

        guard run("/usr/bin/osascript", ["-e", script]) else {
            // Usually macOS blocked Majoor from controlling System Events / Finder
            // (Privacy & Security → Automation).
            return ToolResult(ok: false, summary: "System command \(command) failed. Majoor may need Automation permission in System Settings.")
        }
        Log.info("Ran system command: \(command)")
        return ToolResult(ok: true, summary: summary)
    }

    // MARK: - /usr/bin/open helpers

    @discardableResult
    private static func runOpen(_ args: [String]) -> Bool {
        run("/usr/bin/open", args)
    }

    /// Run a short-lived helper and report whether it actually succeeded
    /// (exit status 0), not just whether it started. `open -a Foo` for a
    /// missing app starts fine and then exits 1, so checking `run()` alone
    /// would report success for apps that don't exist. Both helpers return
    /// in well under a second; this runs off the main thread.
    private static func run(_ path: String, _ args: [String]) -> Bool {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: path)
        task.arguments = args
        let errPipe = Pipe()
        task.standardError = errPipe
        task.standardOutput = FileHandle.nullDevice
        do {
            try task.run()
        } catch {
            Log.error("\(path) failed to start: \(error.localizedDescription)")
            return false
        }
        task.waitUntilExit()
        let line = "\(path) \(args.joined(separator: " "))"
        guard task.terminationStatus == 0 else {
            let err = String(data: errPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8)?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            Log.error("\(line) exited \(task.terminationStatus): \(err)")
            return false
        }
        Log.info("Ran: \(line)")
        return true
    }

    /// Accept bare domains like "gmail.com" and prepend https:// if missing.
    private static func normalizedURL(_ raw: String) -> URL? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if let url = URL(string: trimmed), let scheme = url.scheme?.lowercased(),
           scheme == "http" || scheme == "https" {
            return url
        }
        return URL(string: "https://\(trimmed)")
    }
}

// MARK: - Risky command confirmation

/// Commands that can't be undone (or interrupt the user) need a spoken "yes"
/// first, and that check lives here in code, not in the model's judgement.
/// The model's call is held and the user is asked; if the very next request
/// (within `window` seconds) is a plain "yes", AppDelegate runs the held
/// command directly without asking the model. Anything else drops it.
enum RiskyCommandGate {
    static let risky: Set<String> = ["empty_trash", "sleep"]
    static let window: TimeInterval = 60

    private static let lock = NSLock()
    private static var pending: (command: String, at: Date)?

    /// Hold a risky command and return the refusal for the model to relay,
    /// or nil if the command isn't risky and may run now.
    static func hold(_ command: String, now: Date = Date()) -> ToolResult? {
        guard risky.contains(command) else { return nil }
        lock.lock(); defer { lock.unlock() }
        pending = (command, now)
        let question = command == "empty_trash" ? "Empty the trash? It can't be undone."
                                                : "Put your Mac to sleep?"
        return ToolResult(ok: false, summary: "Not done yet: needs confirmation. Ask the user exactly: \"\(question) Say yes to confirm.\"")
    }

    /// Call with every new transcript. Returns the held command if this
    /// transcript confirms it; otherwise clears whatever was held.
    static func takeConfirmed(by transcript: String, now: Date = Date()) -> String? {
        lock.lock(); defer { lock.unlock() }
        guard let p = pending else { return nil }
        pending = nil
        guard now.timeIntervalSince(p.at) <= window, isYes(transcript) else { return nil }
        return p.command
    }

    static func isYes(_ transcript: String) -> Bool {
        let words = transcript.lowercased()
            .components(separatedBy: CharacterSet.letters.union(.whitespaces).inverted).joined()
            .split(separator: " ").map(String.init)
        guard let first = words.first, words.count <= 4 else { return false }
        if words.contains(where: { ["no", "not", "dont", "don't", "wait", "stop", "cancel"].contains($0) }) { return false }
        let phrase = words.joined(separator: " ")
        return ["yes", "yeah", "yep", "yup", "sure", "confirm", "confirmed", "ok", "okay"].contains(first)
            || ["do it", "go ahead", "please do"].contains(where: phrase.hasPrefix)
    }
}
