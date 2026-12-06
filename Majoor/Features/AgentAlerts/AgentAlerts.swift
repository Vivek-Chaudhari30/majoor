import AppKit
import Combine

/// Live view of coding-agent sessions (Claude Code, Codex): which ones are
/// working, which need you (a permission prompt or a question), which just
/// finished. The notch's right wing shows the ones waiting on you; the Agents
/// tab lists them all.
///
/// Transport: the agents' hooks run `~/.majoor/bin/agent-hook` (installed by
/// `AgentHookInstaller`), which sends one JSON line per event to Majoor's
/// Unix socket `~/.majoor/agent.sock` (`AgentBridge`). Claude Code permission
/// requests and questions keep their connection open until they're answered
/// here, answered in Claude, or dropped; everything else is fire-and-forget.
/// No network, no URL scheme, and nothing launches Majoor if it isn't running
/// (no socket → the script exits at once). JSON files dropped into
/// `~/.majoor/agent-events/` are still read too (debugging, tests).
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

    /// A Claude Code permission request or question the notch can answer.
    /// The hook that sent it is blocked on the socket until it's settled.
    struct Request: Identifiable, Equatable {
        enum Kind: Equatable { case permission, question }

        struct Question: Equatable, Hashable {
            struct Option: Equatable, Hashable {
                let label: String
                let description: String
            }
            let question: String
            let header: String
            let options: [Option]
            let multiSelect: Bool
        }

        let id: String
        let sessionID: String
        let source: Source
        let kind: Kind
        let tool: String
        /// One line: "npm test", "NotchView.swift", the question…
        let title: String
        /// What it will do, shown in a mono box: the full command, a diff
        /// preview, the URL. Empty when the title says it all.
        let body: String
        /// "+12 −3" for edits.
        let diffStats: String?
        /// "Bash(npm test:*) in this project": what Always allow adds.
        let alwaysLabel: String?
        let questions: [Question]
        let received: Date
        /// Unattended runs (`claude -p`) only wait `unattendedWait` s, then
        /// Claude treats the prompt as unanswered (denied). nil = no limit
        /// worth showing (an interactive session has its own prompt up).
        var deadline: Date?
        /// The agent's app was frontmost when it arrived, or you switched to
        /// it since: no drop-down (you're looking at its own prompt). Still
        /// listed, and answerable, in the Agents tab.
        var quiet: Bool

        var project: String?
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
    /// Majoor's Codex hooks that Codex hasn't been told to run yet (`/hooks`).
    @Published private(set) var codexHooksAwaitingReview = 0
    @Published var lastError: String?
    /// Bumped whenever a session newly needs you; the wing badge bounces on it.
    @Published private(set) var bounce = 0
    /// Answerable requests, oldest first.
    @Published private(set) var requests: [Request] = []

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

    /// On by default. Off: requests still show as "Needs you", but the hook
    /// is released at once and you answer in the agent.
    var answerFromNotch: Bool {
        get { UserDefaults.standard.object(forKey: Self.answerKey) as? Bool ?? true }
        set {
            objectWillChange.send()
            UserDefaults.standard.set(newValue, forKey: Self.answerKey)
            if !newValue { for r in requests { settle(r.id, reply: nil) } }
        }
    }

    /// The request the drop-down shows (and Return / Esc act on).
    var bannerRequest: Request? { requests.first { !$0.quiet } }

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
    private var bridge: AgentBridge?
    /// Open hook connections and the raw input behind each request.
    private var connections: [String: AgentBridge.Connection] = [:]
    private var rawInput: [String: [String: Any]] = [:]
    private var suggestions: [String: [[String: Any]]] = [:]
    private var hookWatch: Timer?
    private var pruneTimer: Timer?
    private var activationObserver: NSObjectProtocol?

    private init() {}

    /// `~/.majoor`, or `$MAJOOR_DIR` (tests run a second build against a
    /// scratch folder; the hook script honours the same variable).
    static var majoorDir: URL {
        if let dir = ProcessInfo.processInfo.environment["MAJOOR_DIR"], !dir.isEmpty {
            return URL(fileURLWithPath: dir, isDirectory: true)
        }
        return FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".majoor", isDirectory: true)
    }
    static var eventsDir: URL { majoorDir.appendingPathComponent("agent-events", isDirectory: true) }
    static var socketURL: URL { majoorDir.appendingPathComponent("agent.sock") }

    // MARK: - Lifecycle

    func start() {
        let fm = FileManager.default
        try? fm.createDirectory(at: Self.eventsDir, withIntermediateDirectories: true,
                                attributes: [.posixPermissions: 0o700])
        // Anything left from before launch is stale.
        for file in (try? fm.contentsOfDirectory(at: Self.eventsDir, includingPropertiesForKeys: nil)) ?? [] {
            try? fm.removeItem(at: file)
        }
        // v1 leftovers: the file-polling answer folder and opt-in flag.
        try? fm.removeItem(at: Self.majoorDir.appendingPathComponent("agent-answers"))
        try? fm.removeItem(at: Self.majoorDir.appendingPathComponent("agent-answer-from-notch"))

        let bridge = AgentBridge(path: Self.socketURL.path) { [weak self] event, connection in
            guard let self else { connection.reply(nil); return }
            self.receive(event, connection: connection)
        }
        if bridge.start() { self.bridge = bridge } else { lastError = "Couldn't open \(Self.socketURL.path)" }

        AgentUsageController.shared.start()
        refreshConnections()
        if connected.values.contains(true) {
            // Keep the installed script in step with this version of Majoor…
            if !AgentHookInstaller.scriptIsCurrent {
                do {
                    try AgentHookInstaller.writeScript()
                    Log.info("Agent alerts: updated the hook script.")
                } catch {
                    Log.warn("Agent alerts: couldn't update the hook script: \(error.localizedDescription)")
                }
            }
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

    /// Quitting: release every waiting hook so nothing hangs on us.
    func stop() {
        for id in Array(connections.keys) { connections.removeValue(forKey: id)?.reply(nil) }
        bridge?.stop()
        bridge = nil
    }

    // MARK: - Connect / disconnect

    func refreshConnections() {
        var map: [Source: Bool] = [:]
        for s in Source.allCases { map[s] = AgentHookInstaller.isInstalled(s) }
        connected = map
        let waiting = map[.codex] == true ? AgentHookInstaller.codexHooksAwaitingReview() : 0
        if waiting != codexHooksAwaitingReview {
            codexHooksAwaitingReview = waiting
            if waiting > 0 { Log.warn("Agent alerts: \(waiting) Codex hook(s) need review in Codex (/hooks) before they run.") }
        }
    }

    func isAvailable(_ s: Source) -> Bool { AgentHookInstaller.isAvailable(s) }

    func toggle(_ s: Source) {
        lastError = nil
        do {
            if connected[s] == true {
                try AgentHookInstaller.uninstall(s)
                for r in requests where r.source == s { settle(r.id, reply: nil) }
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

    // MARK: - Answers

    /// Allow once, or always (adds the rule Claude itself suggested, e.g.
    /// "Bash(npm test:*)" for this project, or this tool for the session).
    func allow(_ id: String, always: Bool = false) {
        guard let r = requests.first(where: { $0.id == id }), r.kind == .permission else { return }
        var decision: [String: Any] = ["behavior": "allow"]
        if always, let updates = alwaysUpdates(for: r) { decision["updatedPermissions"] = updates }
        reply(r, decision: decision, log: always ? "always allowed" : "allowed")
        update(r.sessionID) { s in
            s.state = .working
            s.detail = ""
        }
    }

    /// Deny, with your reason passed to Claude (it adapts instead of retrying).
    func deny(_ id: String, reason: String? = nil) {
        guard let r = requests.first(where: { $0.id == id }) else { return }
        let text = reason?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let fallback = r.kind == .question
            ? "The user dismissed the question from the Majoor notch without answering."
            : "Denied from the Majoor notch."
        let decision: [String: Any] = ["behavior": "deny", "message": text.isEmpty ? fallback : text]
        reply(r, decision: decision, log: "denied")
        update(r.sessionID) { s in s.dismissed = true }
    }

    /// Answer an AskUserQuestion: question text → chosen label(s) joined by
    /// ", ", or your own words. Claude reads it exactly like a terminal answer.
    func answer(_ id: String, answers: [String: String]) {
        guard let r = requests.first(where: { $0.id == id }), r.kind == .question else { return }
        var input = rawInput[id] ?? [:]
        // Claude Code needs `questions` echoed back alongside `answers`.
        if input["questions"] == nil { input["questions"] = [] as [Any] }
        input["answers"] = answers
        reply(r, decision: ["behavior": "allow", "updatedInput": input], log: "answered")
        update(r.sessionID) { s in
            s.state = .working
            s.detail = ""
        }
    }

    /// Release the hook without deciding; Claude's own prompt stays up.
    func answerInAgent(_ id: String) {
        guard let r = requests.first(where: { $0.id == id }) else { return }
        settle(id, reply: nil)
        if let session = sessions.first(where: { $0.id == r.sessionID }) { open(session) }
    }

    /// Hide the drop-down for this one (it stays in the Agents tab).
    func quiet(_ id: String) {
        guard let i = requests.firstIndex(where: { $0.id == id }) else { return }
        requests[i].quiet = true
    }

    /// When the last answer was sent (DEBUG latency logging).
    private(set) var lastAnswerAt: Date?

    private func reply(_ r: Request, decision: [String: Any], log action: String) {
        let body: [String: Any] = ["hookSpecificOutput": [
            "hookEventName": "PermissionRequest",
            "decision": decision,
        ]]
        guard let data = try? JSONSerialization.data(withJSONObject: body, options: [.withoutEscapingSlashes]) else {
            lastError = "Couldn't encode the answer."
            return
        }
        lastAnswerAt = Date()
        settle(r.id, reply: data)
        #if DEBUG
        Log.info(String(format: "Agent alerts: %@ %@ from the notch (sent at %.4f).",
                        action, r.tool, lastAnswerAt!.timeIntervalSince1970))
        #else
        Log.info("Agent alerts: \(action) \(r.tool) from the notch.")
        #endif
    }

    /// Closes the request's hook connection (writing `reply`, if any) and
    /// removes it.
    private func settle(_ id: String, reply data: Data?) {
        connections.removeValue(forKey: id)?.reply(data)
        rawInput.removeValue(forKey: id)
        suggestions.removeValue(forKey: id)
        requests.removeAll { $0.id == id }
        if requests.isEmpty { hookWatch?.invalidate(); hookWatch = nil }
    }

    private func settleAll(inSession sessionID: String) {
        for r in requests where r.sessionID == sessionID { settle(r.id, reply: nil) }
    }

    /// The permission updates Always allow sends: Claude's own suggested
    /// rules when it gave any (what its "don't ask again" option would add),
    /// otherwise this tool for the rest of the session.
    private func alwaysUpdates(for r: Request) -> [[String: Any]]? {
        let suggested = (suggestions[r.id] ?? []).filter {
            let type = $0["type"] as? String
            return type == "addRules" || type == "addDirectories"
        }
        if !suggested.isEmpty { return suggested }
        var rule: [String: Any] = ["toolName": r.tool]
        // MCP tools never match a rule with content; Bash gets its exact command.
        if r.tool == "Bash", let cmd = rawInput[r.id]?["command"] as? String, !cmd.isEmpty {
            rule["ruleContent"] = cmd
        }
        return [["type": "addRules", "rules": [rule], "behavior": "allow", "destination": "session"]]
    }

    static func alwaysLabel(suggestions: [[String: Any]], tool: String, input: [String: Any]) -> String {
        for s in suggestions where (s["type"] as? String) == "addRules" {
            let rules = (s["rules"] as? [[String: Any]] ?? []).map { rule -> String in
                let name = rule["toolName"] as? String ?? tool
                if let content = rule["ruleContent"] as? String, !content.isEmpty { return "\(name)(\(content))" }
                return name
            }
            guard !rules.isEmpty else { continue }
            return rules.joined(separator: ", ") + where_(s["destination"] as? String)
        }
        for s in suggestions where (s["type"] as? String) == "addDirectories" {
            let dirs = (s["directories"] as? [String] ?? []).map { URL(fileURLWithPath: $0).lastPathComponent }
            if !dirs.isEmpty { return "access to " + dirs.joined(separator: ", ") + where_(s["destination"] as? String) }
        }
        if tool == "Bash", let cmd = input["command"] as? String { return "Bash(\(firstLine(cmd, limit: 60))) this session" }
        return "\(tool) this session"
    }

    private static func where_(_ destination: String?) -> String {
        switch destination {
        case "session": return " this session"
        case "localSettings", "projectSettings": return " in this project"
        case "userSettings": return " everywhere"
        default: return ""
        }
    }

    /// Drops requests whose hook process is gone (the agent killed it, timed
    /// it out, or the session was closed).
    private func watchHooks() {
        guard hookWatch == nil else { return }
        hookWatch = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                for (id, c) in self.connections where c.isHookGone {
                    Log.info("Agent alerts: request \(id) dropped (the hook ended).")
                    self.settle(id, reply: nil)
                }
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

    /// One event from the socket. Everything but an answerable request is
    /// released at once so the agent never waits on us.
    private func receive(_ obj: [String: Any], connection: AgentBridge.Connection) {
        let source = (obj["source"] as? String).flatMap(Source.init(rawValue:))
        let payload = obj["payload"] as? [String: Any] ?? [:]
        if obj["event"] as? String == "statusline" {
            connection.reply(nil)
            AgentUsageController.shared.ingestClaudeStatusline(payload)
            return
        }
        let answerable = source == .claude && obj["event"] as? String == "permission"
            && answerFromNotch && payload["session_id"] is String
        guard answerable else {
            connection.reply(nil)
            handle(obj)
            return
        }
        let id = UUID().uuidString
        connections[id] = connection
        #if DEBUG
        Log.info(String(format: "Agent alerts: request %@ received at %.4f", id, Date().timeIntervalSince1970))
        #endif
        handle(obj, requestID: id)
        // `handle` may have decided not to keep it (unparseable input…).
        if !requests.contains(where: { $0.id == id }) { settle(id, reply: nil) } else { watchHooks() }
    }

    /// Event: `{"source","event","app","host","pid","payload"}` (see the hook script).
    func handle(_ obj: [String: Any], requestID: String? = nil) {
        guard let src = (obj["source"] as? String).flatMap(Source.init(rawValue:)),
              let event = obj["event"] as? String else { return }

        let payload = obj["payload"] as? [String: Any] ?? [:]
        let sessionID = payload["session_id"] as? String ?? "default"
        let id = "\(src.rawValue):\(sessionID)"

        if event == "end" {
            settleAll(inSession: id)
            sessions.removeAll { $0.id == id }
            return
        }

        var s = sessions.first { $0.id == id } ?? Session(id: id, source: src)
        let wasNeedingYou = s.needsYou
        let before = s.state
        var newRequest: Request?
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
            settleAll(inSession: id)
        case "tool":
            // A tool ran, so the prompt it was waiting on got answered (in the
            // agent, if it's still listed here).
            let tool = nonEmpty(payload["tool_name"])
            if let tool { s.lastTool = tool }
            if let r = requests.first(where: { $0.sessionID == id && $0.tool == tool }) {
                Log.info("Agent alerts: request \(r.id) answered in \(src.shortName).")
                settle(r.id, reply: nil)
            }
            if !requests.contains(where: { $0.sessionID == id }), s.state != .working { s.state = .working; s.detail = "" }
        case "permission":
            let tool = nonEmpty(payload["tool_name"]) ?? "a tool"
            let input = payload["tool_input"] as? [String: Any] ?? [:]
            s.lastTool = tool
            let isQuestion = tool == "AskUserQuestion"
            s.state = .needsYou(isQuestion ? .question : .permission)
            s.detail = isQuestion
                ? (nonEmpty((input["questions"] as? [[String: Any]])?.first?["question"]) ?? "Has a question for you")
                : Self.describe(tool: tool, input: input)
            if let requestID {
                let unattended = (obj["attended"] as? NSNumber)?.intValue == 0
                newRequest = makeRequest(id: requestID, sessionID: id, source: src, tool: tool, input: input,
                                         suggestions: payload["permission_suggestions"] as? [[String: Any]] ?? [],
                                         project: s.project, quiet: isFrontmost(s))
                if unattended {
                    newRequest?.deadline = Date().addingTimeInterval(TimeInterval(AgentHookInstaller.unattendedWait))
                }
            }
        case "question":
            // PreToolUse for AskUserQuestion: the PermissionRequest that
            // follows carries the answerable request.
            let questions = (payload["tool_input"] as? [String: Any])?["questions"] as? [[String: Any]]
            s.state = .needsYou(.question)
            s.detail = nonEmpty(questions?.first?["question"]) ?? "Has a question for you"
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
            if src == .codex { AgentUsageController.shared.refreshCodex() }
            s.state = .done
            s.detail = Self.firstLine(nonEmpty(payload["last_assistant_message"]) ?? "")
            settleAll(inSession: id)
        default:
            return
        }

        if s.state != before {
            s.stateSince = Date()
            s.dismissed = false
        }
        // You're looking at it (its app is frontmost): no badge, no sound.
        let looking = isFrontmost(s)
        if looking && s.state != before && (s.needsYou || s.state == .done) {
            s.dismissed = true
            if s.state == .done { s.state = .idle }
        }
        sessions.removeAll { $0.id == id }
        sessions.insert(s, at: 0)
        if let newRequest { requests.append(newRequest) }

        if looking {
            return
        } else if s.needsYou && !wasNeedingYou {
            bounce += 1
            play(.needsYou)
            Log.info("Agent alerts: \(src.shortName) needs you in \(s.project ?? "?")")
        } else if s.state == .done && before != .done {
            play(.done)
            Log.info("Agent alerts: \(src.shortName) done in \(s.project ?? "?")")
        }
    }

    /// The app this session runs in is the frontmost app right now.
    private func isFrontmost(_ s: Session) -> Bool {
        guard let bundleID = s.appBundleID, !bundleID.isEmpty else { return false }
        return NSWorkspace.shared.frontmostApplication?.bundleIdentifier == bundleID
    }

    private func makeRequest(id: String, sessionID: String, source: Source, tool: String, input: [String: Any],
                             suggestions sugg: [[String: Any]], project: String?, quiet: Bool) -> Request? {
        rawInput[id] = input
        suggestions[id] = sugg
        if tool == "AskUserQuestion" {
            let questions: [Request.Question] = (input["questions"] as? [[String: Any]] ?? []).compactMap { q in
                guard let text = nonEmpty(q["question"]) else { return nil }
                let options = (q["options"] as? [[String: Any]] ?? []).compactMap { o -> Request.Question.Option? in
                    guard let label = nonEmpty(o["label"]) else { return nil }
                    return .init(label: label, description: (o["description"] as? String) ?? "")
                }
                return .init(question: text, header: (q["header"] as? String) ?? "",
                             options: options, multiSelect: (q["multiSelect"] as? Bool) ?? false)
            }
            guard !questions.isEmpty else { return nil }
            return Request(id: id, sessionID: sessionID, source: source, kind: .question, tool: tool,
                           title: questions[0].question, body: "", diffStats: nil, alwaysLabel: nil,
                           questions: questions, received: Date(), deadline: nil, quiet: quiet, project: project)
        }
        let preview = Self.preview(tool: tool, input: input)
        return Request(id: id, sessionID: sessionID, source: source, kind: .permission, tool: tool,
                       title: preview.title, body: preview.body, diffStats: preview.stats,
                       alwaysLabel: Self.alwaysLabel(suggestions: sugg, tool: tool, input: input),
                       questions: [], received: Date(), deadline: nil, quiet: quiet, project: project)
    }

    /// Title, mono body and diff stats for a permission card.
    static func preview(tool: String, input: [String: Any]) -> (title: String, body: String, stats: String?) {
        func lines(_ s: String) -> [Substring] { s.isEmpty ? [] : s.split(separator: "\n", omittingEmptySubsequences: false) }
        func clip(_ s: String, _ maxLines: Int = 8, _ maxChars: Int = 600) -> String {
            var out = lines(s).prefix(maxLines).joined(separator: "\n")
            if out.count > maxChars { out = String(out.prefix(maxChars)) + "…" }
            else if lines(s).count > maxLines { out += "\n…" }
            return out
        }
        let file = (input["file_path"] as? String ?? input["notebook_path"] as? String).map {
            URL(fileURLWithPath: $0).lastPathComponent
        }
        switch tool {
        case "Bash":
            let cmd = input["command"] as? String ?? ""
            let desc = (input["description"] as? String).map { firstLine($0, limit: 90) }
            return (desc ?? "Run a command", clip(cmd), nil)
        case "Edit":
            let old = input["old_string"] as? String ?? "", new = input["new_string"] as? String ?? ""
            let diff = lines(old).map { "- " + $0 } + lines(new).map { "+ " + $0 }
            return ("Edit \(file ?? "a file")", clip(diff.joined(separator: "\n")),
                    "+\(lines(new).count) −\(lines(old).count)")
        case "MultiEdit":
            let edits = input["edits"] as? [[String: Any]] ?? []
            var plus = 0, minus = 0
            var diff: [String] = []
            for e in edits {
                let old = lines(e["old_string"] as? String ?? ""), new = lines(e["new_string"] as? String ?? "")
                minus += old.count; plus += new.count
                diff += old.map { "- " + $0 } + new.map { "+ " + $0 }
            }
            return ("Edit \(file ?? "a file") (\(edits.count) changes)", clip(diff.joined(separator: "\n")), "+\(plus) −\(minus)")
        case "Write":
            let content = input["content"] as? String ?? ""
            return ("Write \(file ?? "a file")", clip(content, 6), "+\(lines(content).count)")
        case "WebFetch", "WebSearch":
            let target = input["url"] as? String ?? input["query"] as? String ?? ""
            return (tool == "WebFetch" ? "Fetch a page" : "Search the web", target, nil)
        case "ExitPlanMode":
            return ("Approve the plan", clip(input["plan"] as? String ?? "", 10, 900), nil)
        default:
            if let path = input["file_path"] as? String ?? input["path"] as? String {
                return ("\(tool) \(URL(fileURLWithPath: path).lastPathComponent)", path, nil)
            }
            let pretty = describe(tool: tool, input: input)
            let args = (try? JSONSerialization.data(withJSONObject: input, options: [.sortedKeys, .withoutEscapingSlashes]))
                .flatMap { String(data: $0, encoding: .utf8) } ?? ""
            return (pretty, clip(args == "{}" ? "" : args, 4, 300), nil)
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

    static func firstLine(_ text: String, limit: Int = 160) -> String {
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
        // You went to the agent's app: its own prompt is in front of you, so
        // the drop-down steps aside (still answerable in the Agents tab).
        let ids = Set(sessions.filter { $0.appBundleID == bundleID }.map(\.id))
        for i in requests.indices where ids.contains(requests[i].sessionID) { requests[i].quiet = true }
        // Only finished sessions: a permission prompt still needs an answer.
        let cutoff = Date().addingTimeInterval(-2)
        for i in sessions.indices
        where sessions[i].state == .done && sessions[i].appBundleID == bundleID && sessions[i].stateSince < cutoff {
            sessions[i].state = .idle
        }
    }

    private func prune() {
        let now = Date()
        let before = sessions.count
        sessions.removeAll { s in
            if requests.contains(where: { $0.sessionID == s.id }) { return false }
            let age = now.timeIntervalSince(s.updated)
            return s.state == .working ? age > workingMaxAge : age > idleMaxAge
        }
        if sessions.count != before { Log.info("Agent alerts: pruned \(before - sessions.count) quiet session(s).") }
    }
}
