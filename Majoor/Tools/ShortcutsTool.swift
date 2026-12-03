import Foundation

/// The user's Apple Shortcuts, so `run_shortcut` can only pick real ones
/// (issue #13). Names come from `/usr/bin/shortcuts list` (no permission
/// needed), refreshed at launch and before a voice request when stale.
final class ShortcutsCatalog: @unchecked Sendable {
    static let shared = ShortcutsCatalog()

    /// How old the list may be before a voice request refreshes it.
    static let maxAge: TimeInterval = 5 * 60
    /// Prompt budget: ~50 names / ~300 tokens.
    static let maxNames = 50
    static let maxPromptChars = 1200

    private let lock = NSLock()
    private var names: [String] = []
    private var loadedAt: Date?
    private var loading = false

    var all: [String] {
        lock.lock(); defer { lock.unlock() }
        return names
    }

    /// Start a background refresh if the list is missing or older than
    /// `maxAge` (or always, with `force`). Never blocks.
    func refresh(force: Bool = false) {
        lock.lock()
        let stale = loadedAt.map { Date().timeIntervalSince($0) > Self.maxAge } ?? true
        guard (force || stale), !loading else { lock.unlock(); return }
        loading = true
        lock.unlock()
        Task.detached(priority: .utility) { await self.load() }
    }

    /// Load the list now and return it.
    @discardableResult
    func load() async -> [String] {
        let out = await ProcessRunner.run("/usr/bin/shortcuts", ["list"], timeout: 10)
        let list = (out?.ok == true ? out!.stdout : "")
            .split(separator: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        lock.lock()
        if out?.ok == true { names = list; loadedAt = Date() }
        loading = false
        let result = names
        lock.unlock()
        if out?.ok == true {
            Log.info("Shortcuts: \(list.count) found.")
        } else {
            Log.warn("shortcuts list failed: \(out?.stderr ?? "could not start")")
        }
        return result
    }

    /// `[USER SHORTCUTS]` system block for the chat, or nil when there are none.
    func promptBlock() -> String? {
        refresh()
        return Self.promptBlock(for: all)
    }

    static func promptBlock(for names: [String]) -> String? {
        guard !names.isEmpty else { return nil }
        var picked: [String] = []
        var length = 0
        for name in names.prefix(maxNames) {
            let clean = name.replacingOccurrences(of: "\n", with: " ")
            guard length + clean.count + 2 <= maxPromptChars else { break }
            picked.append(clean)
            length += clean.count + 2
        }
        return "[USER SHORTCUTS] The user's Apple Shortcuts, one per line. Call run_shortcut only with one of these names:\n"
            + picked.joined(separator: "\n")
    }

    /// Best match for a spoken shortcut name: exact (ignoring case) →
    /// same letters → prefix → edit distance (AppCatalog's matcher).
    static func match(_ spoken: String, in names: [String]) -> String? {
        let s = spoken.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !s.isEmpty else { return nil }
        if let exact = names.first(where: { $0.caseInsensitiveCompare(s) == .orderedSame }) { return exact }
        let trimmed = s.replacingOccurrences(of: #"(?i)\s*shortcut$"#, with: "", options: .regularExpression)
        if let exact = names.first(where: { $0.caseInsensitiveCompare(trimmed) == .orderedSame }) { return exact }
        return AppCatalog.closestInstalledApp(to: trimmed, in: names)
    }
}

enum ShortcutsTool {
    static let timeout: TimeInterval = 30

    static func run(_ args: [String: Any]) async -> ToolResult {
        guard let spoken = (args["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines),
              !spoken.isEmpty else {
            return ToolResult(ok: false, summary: "run_shortcut missing name")
        }
        let catalog = ShortcutsCatalog.shared
        var match = ShortcutsCatalog.match(spoken, in: catalog.all)
        if match == nil {
            // Maybe it was made since the last refresh.
            match = ShortcutsCatalog.match(spoken, in: await catalog.load())
        }
        guard let name = match else {
            return ToolResult(ok: false, summary: "No shortcut is called \"\(spoken)\". Nothing was run. Say: \"I don't have a shortcut called \(spoken).\"")
        }
        // Text a shortcut returns goes to a temp file (stdout stays empty).
        let outFile = FileManager.default.temporaryDirectory
            .appendingPathComponent("majoor-shortcut-\(UUID().uuidString).txt")
        defer { try? FileManager.default.removeItem(at: outFile) }
        guard let out = await ProcessRunner.run("/usr/bin/shortcuts",
                                                ["run", name, "--output-path", outFile.path,
                                                 "--output-type", "public.plain-text"],
                                                timeout: timeout) else {
            return ToolResult(ok: false, summary: "Couldn't start the Shortcuts tool, so \"\(name)\" didn't run.")
        }
        if out.timedOut {
            return ToolResult(ok: false, summary: "The shortcut \"\(name)\" didn't finish within \(Int(timeout)) seconds (it may be waiting for input), so it was stopped.")
        }
        guard out.status == 0 else {
            let why = out.stderr.isEmpty ? "" : " Error: \(out.stderr.prefix(200))"
            return ToolResult(ok: false, summary: "The shortcut \"\(name)\" failed.\(why)")
        }
        let output = ((try? String(contentsOf: outFile, encoding: .utf8)) ?? out.stdout)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if !output.isEmpty, output.count <= 300,
           output.unicodeScalars.allSatisfy({ $0.value >= 32 || $0 == "\n" || $0 == "\t" }) {
            // The shortcut returned text: let the model say it.
            return ToolResult(ok: true, summary: "Ran the shortcut \"\(name)\". It returned: \(output)")
        }
        return ToolResult(ok: true, summary: "Ran the shortcut \"\(name)\".", spoken: "Done, ran \(name).")
    }
}
