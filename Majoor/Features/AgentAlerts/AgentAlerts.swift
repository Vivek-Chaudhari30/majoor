import AppKit
import Combine

/// Live view of coding-agent sessions (Claude Code, Codex): which ones are
/// working, which need you (a permission prompt or a question), which just
/// finished. The notch's right wing shows the ones waiting on you; the Agents
/// tab lists them all.
///
/// Transport: the agents' hooks run `~/.majoor/bin/agent-hook` (installed by
/// `AgentHookInstaller`), which drops one small JSON file per event into
/// `~/.majoor/agent-events/`. This controller watches that folder, folds each
/// file into its session and deletes it. No network, no URL scheme, and
/// nothing launches Majoor if it isn't running (the script exits early then).
@MainActor
final class AgentAlertsController: ObservableObject {
    static let shared = AgentAlertsController()

    enum Source: String, CaseIterable {
        case claude, codex

        var name: String {
            switch self {
            case .claude: return "Claude Code"
            case .codex: return "Codex"
            }
        }

        var shortName: String {
            switch self {
            case .claude: return "Claude"
            case .codex: return "Codex"
            }
        }

        var symbol: String {
            switch self {
            case .claude: return "sparkle"
            case .codex: return "terminal"
            }
        }
    }

    enum Need: Equatable {
        /// A tool is waiting for Allow / Deny.
        case permission
        /// AskUserQuestion: the agent asked you something.
        case question
        /// Any other "needs your attention" notification.
        case attention
    }

    enum State: Equatable {
        case working
        case needsYou(Need)
        case done
        /// Done and seen, or started but no prompt yet.
        case idle
    }

    /// A permission request the notch can answer (Claude Code, opt-in).
    struct PendingRequest: Equatable {
        let req: String
        let expires: Date
    }

    struct Session: Identifiable, Equatable {
        /// source + session id.
        let id: String
        let source: Source
        var cwd: String?
        /// Bundle id of the app the agent runs in (Terminal, iTerm, VS Code,
        /// the Claude app…), from the hook's environment. Used by Open.
        var appBundleID: String?
        /// The Claude app's own session id (`local_…`), for deep links.
        var hostSessionID: String?
        var permissionMode: String?
        var effort: String?
        var state: State = .idle
        /// What's going on: the tool it wants, the question, Claude's last reply…
        var detail: String = ""
        /// Last tool it used while working.
        var lastTool: String?
        var pending: PendingRequest?
        /// Hidden from the wing badge until its state changes again.
        var dismissed = false
        var stateSince = Date()
        var updated = Date()

        var project: String? { cwd.map { URL(fileURLWithPath: $0).lastPathComponent } }

        /// Shown in the wing badge: waiting on you, or finished and not seen yet.
        var isAlert: Bool {
            guard !dismissed else { return false }
            switch state {
            case .needsYou, .done: return true
            case .working, .idle: return false
            }
        }

        var needsYou: Bool { if case .needsYou = state { return true } else { return false } }
    }

    /// Newest activity first.
    @Published private(set) var sessions: [Session] = []
    @Published private(set) var connected: [Source: Bool] = [:]
    @Published var lastError: String?
    /// Bumped whenever a session newly needs you; the wing badge bounces on it.
    @Published private(set) var bounce = 0

    static let soundKey = "agentAlertSound"
    static let answerKey = "agentAnswerFromNotch"

    /// Sessions waiting on you or newly done, newest first (the wing badge).
    var alerts: [Session] {
        sessions.filter(\.isAlert).sorted { a, b in
            if a.needsYou != b.needsYou { return a.needsYou }
            return a.stateSince > b.stateSince
        }
    }

    var workingCount: Int { sessions.filter { $0.state == .working }.count }
    var needsYouCount: Int { sessions.filter(\.needsYou).count }

    var answerFromNotch: Bool {
        get { UserDefaults.standard.bool(forKey: Self.answerKey) }
        set {
            objectWillChange.send()
            UserDefaults.standard.set(newValue, forKey: Self.answerKey)
            syncAnswerFlag()
            if !newValue { for i in sessions.indices { sessions[i].pending = nil } }
        }
    }

    var soundOn: Bool {
        get { UserDefaults.standard.object(forKey: Self.soundKey) as? Bool ?? true }
        set {
            objectWillChange.send()
            UserDefaults.standard.set(newValue, forKey: Self.soundKey)
        }
    }

    /// Finished / idle sessions fade out after this long without activity.
    private let idleMaxAge: TimeInterval = 60 * 60
    /// A "working" session that's gone quiet this long probably crashed.
    private let workingMaxAge: TimeInterval = 30 * 60

    private var source: DispatchSourceFileSystemObject?
    private var pruneTimer: Timer?
    private var activationObserver: NSObjectProtocol?

    private init() {}

    private static var majoorDir: URL {
        FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".majoor", isDirectory: true)
    }
    static var eventsDir: URL { majoorDir.appendingPathComponent("agent-events", isDirectory: true) }
    static var answersDir: URL { majoorDir.appendingPathComponent("agent-answers", isDirectory: true) }
    private static var answerFlag: URL { majoorDir.appendingPathComponent("agent-answer-from-notch") }

    // MARK: - Lifecycle

    func start() {
        let fm = FileManager.default
        for dir in [Self.eventsDir, Self.answersDir] {
            try? fm.createDirectory(at: dir, withIntermediateDirectories: true,
                                    attributes: [.posixPermissions: 0o700])
            // Anything left from before launch is stale.
            for file in (try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)) ?? [] {
                try? fm.removeItem(at: file)
            }
        }
        syncAnswerFlag()

        refreshConnections()
        if connected.values.contains(true) {
            // Keep the installed script in step with this version of Majoor…
            try? AgentHookInstaller.writeScript()
            // …and add any hooks this version listens to that an older one didn't.
            for s in Source.allCases where connected[s] == true && AgentHookInstaller.needsUpgrade(s) {
                do {
                    try AgentHookInstaller.install(s)
                    Log.info("Agent alerts: updated \(s.name)'s hooks.")
                } catch {
                    Log.warn("Agent alerts: couldn't update \(s.name)'s hooks: \(error.localizedDescription)")
                }
            }
        }

        let fd = Darwin.open(Self.eventsDir.path, O_EVTONLY)
        if fd >= 0 {
            let src = DispatchSource.makeFileSystemObjectSource(fileDescriptor: fd, eventMask: .write, queue: .main)
            src.setEventHandler { [weak self] in
                MainActor.assumeIsolated { self?.drainEvents() }
            }
            src.setCancelHandler { close(fd) }
            src.resume()
            source = src
        } else {
            Log.error("Agent alerts: couldn't watch \(Self.eventsDir.path)")
        }

        pruneTimer = Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.prune() }
        }

        // Switching to the app an agent finished in counts as "seen".
        activationObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            guard let bundleID = app?.bundleIdentifier else { return }
            MainActor.assumeIsolated { self?.appActivated(bundleID) }
        }
    }

    /// The hook script only waits for notch answers while this file exists,
    /// so turning the setting off (or quitting Majoor) never delays a prompt.
    private func syncAnswerFlag() {
        let fm = FileManager.default
        if answerFromNotch {
            fm.createFile(atPath: Self.answerFlag.path, contents: Data())
        } else {
            try? fm.removeItem(at: Self.answerFlag)
        }
    }

    // MARK: - Connect / disconnect

    func refreshConnections() {
        var map: [Source: Bool] = [:]
        for s in Source.allCases { map[s] = AgentHookInstaller.isInstalled(s) }
        connected = map
    }

    func isAvailable(_ s: Source) -> Bool { AgentHookInstaller.isAvailable(s) }

    func toggle(_ s: Source) {
        lastError = nil
        do {
            if connected[s] == true {
                try AgentHookInstaller.uninstall(s)
                sessions.removeAll { $0.source == s }
                Log.info("Agent alerts: disconnected \(s.name).")
            } else {
                try AgentHookInstaller.install(s)
                Log.info("Agent alerts: connected \(s.name).")
            }
        } catch {
            lastError = "\(s.name): \(error.localizedDescription)"
            Log.error("Agent alerts: \(s.name) toggle failed: \(error.localizedDescription)")
        }
        refreshConnections()
    }

    // MARK: - Session actions

    /// Hide from the wing badge (a finished session counts as seen).
    func dismiss(_ s: Session) {
        update(s.id) { session in
            if session.state == .done { session.state = .idle } else { session.dismissed = true }
        }
    }

    /// Drop it from the list altogether.
    func forget(_ s: Session) {
        sessions.removeAll { $0.id == s.id }
    }

    /// Bring the session forward: the exact session in the Claude app,
    /// otherwise the app (terminal, editor…) the agent runs in.
    func open(_ s: Session) {
        if s.state == .done { dismiss(s) }
        if s.appBundleID == Self.claudeAppID, let host = s.hostSessionID, Self.isHostSessionID(host),
           let url = URL(string: "claude://code/continue?session=\(host)&source=majoor") {
            NSWorkspace.shared.open(url)
            return
        }
        guard let bundleID = s.appBundleID,
              let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else { return }
        let config = NSWorkspace.OpenConfiguration()
        config.activates = true
        NSWorkspace.shared.openApplication(at: url, configuration: config) { _, error in
            if let error { Log.warn("Agent alerts: couldn't open \(bundleID): \(error.localizedDescription)") }
        }
    }

    func canOpen(_ s: Session) -> Bool {
        guard let id = s.appBundleID, !id.isEmpty else { return false }
        return NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) != nil
    }

    static let claudeAppID = "com.anthropic.claudefordesktop"

    /// The Claude app only accepts `local_…` ids in its deep links.
    static func isHostSessionID(_ id: String) -> Bool {
        id.range(of: "^local_[A-Za-z0-9-]{1,64}$", options: .regularExpression) != nil
    }

    /// Answer a pending permission request from the notch. Only reachable
    /// while "Answer from the notch" is on and the hook is still waiting.
    func answer(_ s: Session, allow: Bool) {
        guard answerFromNotch, let pending = s.pending, pending.expires > Date() else { return }
        let decision: [String: Any] = allow
            ? ["behavior": "allow"]
            : ["behavior": "deny", "message": "Denied from the Majoor notch."]
        let body: [String: Any] = ["hookSpecificOutput": [
            "hookEventName": "PermissionRequest",
            "decision": decision,
        ]]
        do {
            let data = try JSONSerialization.data(withJSONObject: body)
            let url = Self.answersDir.appendingPathComponent("\(pending.req).json")
            let tmp = Self.answersDir.appendingPathComponent("\(pending.req).tmp")
            try data.write(to: tmp)
            _ = try FileManager.default.replaceItemAt(url, withItemAt: tmp)
            Log.info("Agent alerts: \(allow ? "allowed" : "denied") \(s.lastTool ?? "a tool") from the notch.")
        } catch {
            lastError = "Couldn't send the answer: \(error.localizedDescription)"
            return
        }
        update(s.id) { session in
            session.pending = nil
            if allow {
                session.state = .working
                session.detail = ""
            } else {
                session.dismissed = true
            }
        }
    }

    // MARK: - Events

    private func drainEvents() {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(at: Self.eventsDir, includingPropertiesForKeys: nil) else { return }
        for file in files.filter({ $0.pathExtension == "json" }).sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
            let data = try? Data(contentsOf: file)
            try? fm.removeItem(at: file)
            guard let data,
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                Log.warn("Agent alerts: unreadable event \(file.lastPathComponent)")
                continue
            }
            handle(obj)
        }
    }

    /// Event file: `{"source","event","app","host","req","payload"}` (see the hook script).
    func handle(_ obj: [String: Any]) {
        guard let src = (obj["source"] as? String).flatMap(Source.init(rawValue:)),
              let event = obj["event"] as? String else { return }
        let req = obj["req"] as? String ?? ""

        if event == "expired" {
            // The hook stopped waiting; the agent shows its own prompt now.
            for i in sessions.indices where sessions[i].pending?.req == req { sessions[i].pending = nil }
            return
        }

        let payload = obj["payload"] as? [String: Any] ?? [:]
        let sessionID = payload["session_id"] as? String ?? "default"
        let id = "\(src.rawValue):\(sessionID)"

        if event == "end" {
            sessions.removeAll { $0.id == id }
            return
        }

        var s = sessions.first { $0.id == id } ?? Session(id: id, source: src)
        let wasNeedingYou = s.needsYou
        let before = s.state
        if let cwd = payload["cwd"] as? String, !cwd.isEmpty { s.cwd = cwd }
        if let app = nonEmpty(obj["app"]) { s.appBundleID = app }
        if let host = nonEmpty(obj["host"]) { s.hostSessionID = host }
        if let mode = nonEmpty(payload["permission_mode"]) { s.permissionMode = mode }
        if let effort = (payload["effort"] as? [String: Any])?["level"] as? String { s.effort = effort }
        s.updated = Date()

        switch event {
        case "start":
            break
        case "prompt":
            s.state = .working
            s.detail = ""
            s.lastTool = nil
            s.pending = nil
        case "tool":
            // A tool ran, so any prompt it was waiting on got answered.
            if let tool = nonEmpty(payload["tool_name"]) { s.lastTool = tool }
            if s.state != .working { s.state = .working; s.detail = "" }
            s.pending = nil
        case "permission":
            let tool = nonEmpty(payload["tool_name"]) ?? "a tool"
            s.lastTool = tool
            s.state = .needsYou(.permission)
            s.detail = Self.describe(tool: tool, input: payload["tool_input"] as? [String: Any])
            s.pending = (src == .claude && answerFromNotch && !req.isEmpty)
                ? PendingRequest(req: req, expires: Date().addingTimeInterval(TimeInterval(AgentHookInstaller.answerWait)))
                : nil
        case "question":
            let questions = (payload["tool_input"] as? [String: Any])?["questions"] as? [[String: Any]]
            s.state = .needsYou(.question)
            s.detail = nonEmpty(questions?.first?["question"]) ?? "Has a question for you"
            s.pending = nil
        case "attention":
            let type = payload["notification_type"] as? String
            let message = nonEmpty(payload["message"]) ?? "Needs your attention"
            // "Waiting for your input" fires a minute after a turn ends; the
            // Stop event already covers it.
            if type == "idle_prompt" || message.localizedCaseInsensitiveContains("waiting for your input") { return }
            // The late permission_prompt notification repeats a PermissionRequest we already showed.
            if type == "permission_prompt", s.state == .needsYou(.permission) { return }
            if s.needsYou { return }
            s.state = .needsYou(.attention)
            s.detail = message
        case "stop":
            s.state = .done
            s.detail = Self.firstLine(nonEmpty(payload["last_assistant_message"]) ?? "")
            s.pending = nil
        default:
            return
        }

        if s.state != before {
            s.stateSince = Date()
            s.dismissed = false
        }
        sessions.removeAll { $0.id == id }
        sessions.insert(s, at: 0)

        if s.needsYou && !wasNeedingYou {
            bounce += 1
            play(.needsYou)
            Log.info("Agent alerts: \(src.shortName) needs you in \(s.project ?? "?")")
        } else if s.state == .done && before != .done {
            play(.done)
            Log.info("Agent alerts: \(src.shortName) done in \(s.project ?? "?")")
        }
    }

    private func update(_ id: String, _ change: (inout Session) -> Void) {
        guard let i = sessions.firstIndex(where: { $0.id == id }) else { return }
        change(&sessions[i])
    }

    private func nonEmpty(_ value: Any?) -> String? {
        guard let s = value as? String else { return nil }
        let t = s.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? nil : t
    }

    private static func firstLine(_ text: String, limit: Int = 160) -> String {
        let line = text.split(whereSeparator: \.isNewline).first.map(String.init) ?? ""
        let plain = line.replacingOccurrences(of: "**", with: "").replacingOccurrences(of: "`", with: "")
            .trimmingCharacters(in: .whitespaces)
        return plain.count > limit ? String(plain.prefix(limit)) + "…" : plain
    }

    /// "Bash: npm test", "Edit: NotchView.swift", or just the tool name.
    static func describe(tool: String, input: [String: Any]?) -> String {
        let input = input ?? [:]
        if let command = input["command"] as? String, !command.isEmpty {
            return "\(tool): \(firstLine(command, limit: 120))"
        }
        for key in ["file_path", "path", "notebook_path"] {
            if let path = input[key] as? String, !path.isEmpty {
                return "\(tool): \(URL(fileURLWithPath: path).lastPathComponent)"
            }
        }
        if let url = input["url"] as? String, !url.isEmpty { return "\(tool): \(firstLine(url, limit: 120))" }
        let pretty = tool.hasPrefix("mcp__") ? tool.split(separator: "_").filter { !$0.isEmpty }.dropFirst().joined(separator: " · ") : tool
        return pretty
    }

    // MARK: - Sound

    private enum Sound { case needsYou, done }

    private func play(_ sound: Sound) {
        guard soundOn else { return }
        let name = sound == .needsYou ? "Glass" : "Tink"
        guard let s = NSSound(named: NSSound.Name(name))?.copy() as? NSSound else { return }
        s.volume = sound == .needsYou ? 0.6 : 0.35
        s.play()
    }

    // MARK: - Housekeeping

    private func appActivated(_ bundleID: String) {
        // Only finished sessions: a permission prompt still needs an answer.
        let cutoff = Date().addingTimeInterval(-2)
        for i in sessions.indices
        where sessions[i].state == .done && sessions[i].appBundleID == bundleID && sessions[i].stateSince < cutoff {
            sessions[i].state = .idle
        }
    }

    private func prune() {
        let now = Date()
        // Expired notch answers: the agent has shown its own prompt by now.
        for i in sessions.indices where (sessions[i].pending?.expires ?? .distantFuture) < now {
            sessions[i].pending = nil
        }
        let before = sessions.count
        sessions.removeAll { s in
            let age = now.timeIntervalSince(s.updated)
            return s.state == .working ? age > workingMaxAge : age > idleMaxAge
        }
        if sessions.count != before { Log.info("Agent alerts: pruned \(before - sessions.count) quiet session(s).") }
    }
}
