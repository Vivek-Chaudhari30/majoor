import Foundation

/// Result of executing a tool. `summary` is the natural-language phrase fed
/// back to the model as the tool's `content`, e.g. "Opened Gmail in Safari".
/// The model uses it to produce its final spoken reply.
///
/// `spoken` is set only by simple actions whose reply needs no wording
/// ("Opening Safari."). When the model made exactly one call and it came back
/// ok with a `spoken` reply, `OpenAIClient.chat` says that and skips the
/// second chat call (issue #12). Failures, answers and anything that needs
/// the model to phrase it leave `spoken` nil.
struct ToolResult: Sendable {
    let ok: Bool
    let summary: String
    let spoken: String?

    init(ok: Bool, summary: String, spoken: String? = nil) {
        self.ok = ok
        self.summary = summary
        self.spoken = spoken
    }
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
        switch call.name {
        case "mac_control", "system_command":   // system_command: older name, same actions
            return await MacControl.execute(call.arguments)
        case "run_shortcut":
            return await ShortcutsTool.run(call.arguments)
        case "find_file":
            return await FindFile.run(call.arguments)
        default:
            return executeSystemTool(call)
        }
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
                    return ToolResult(ok: true, summary: "Opened \(canonical)", spoken: "Opening \(canonical).")
                }
                if let match = AppCatalog.closestInstalledApp(to: canonical), match != canonical,
                   runOpen(["-a", match]) {
                    return ToolResult(ok: true, summary: "No app is called \(canonical); opened the closest installed app, \(match).")
                }
                return ToolResult(ok: false, summary: "App not found: \(canonical). Nothing was opened. Offer to search the web for it instead.")
            case .url(let url):
                let ok = runOpen([url.absoluteString])
                return ToolResult(ok: ok, summary: ok ? "Opened \(url.absoluteString)" : "Could not open \(url.absoluteString)",
                                  spoken: ok ? "Opening \(spokenSite(url, fallback: raw))." : nil)
            }

        case "open_url":
            guard let urlString = call.arguments["url"] as? String,
                  let url = normalizedURL(urlString) else {
                return ToolResult(ok: false, summary: "open_url got an invalid URL")
            }
            let ok = runOpen([url.absoluteString])
            return ToolResult(ok: ok, summary: ok ? "Opened \(url.absoluteString)" : "Could not open \(url.absoluteString)",
                              spoken: ok ? "Opening \(spokenSite(url))." : nil)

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
                            : "App not found: \(appName). Nothing was opened.",
                spoken: ok ? "Opening \(spokenSite(url)) in \(appName)." : nil
            )

        case "search_web":
            guard let query = call.arguments["query"] as? String, !query.isEmpty else {
                return ToolResult(ok: false, summary: "search_web missing query")
            }
            let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
            let ok = runOpen(["https://www.google.com/search?q=\(encoded)"])
            return ToolResult(ok: ok, summary: ok ? "Searched the web for \"\(query)\"" : "Search failed",
                              spoken: ok ? "Searching for \(query)." : nil)

        case "remember":
            guard let fact = call.arguments["fact"] as? String, !fact.isEmpty else {
                return ToolResult(ok: false, summary: "remember missing fact")
            }
            Task { @MainActor in MemoryStore.shared.append(fact) }
            return ToolResult(ok: true, summary: "Saved: \(fact)")

        default:
            Log.error("Unknown tool: \(call.name)")
            return ToolResult(ok: false, summary: "Unknown tool: \(call.name)")
        }
    }

    /// Run a risky command the user just confirmed out loud (see RiskyCommandGate).
    static func runConfirmed(_ command: String) async -> ToolResult {
        await MacControl.run(command)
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

    /// "https://www.linkedin.com/feed" → "linkedin.com", read aloud as a site
    /// name. Known aliases ("gmail") keep the name the user said.
    static func spokenSite(_ url: URL, fallback: String? = nil) -> String {
        if let fallback, !fallback.isEmpty, !fallback.contains(".") {
            return fallback.prefix(1).uppercased() + fallback.dropFirst()
        }
        var host = url.host ?? url.absoluteString
        if host.hasPrefix("www.") { host.removeFirst(4) }
        return host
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
