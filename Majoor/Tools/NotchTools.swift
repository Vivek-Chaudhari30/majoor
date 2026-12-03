import AppKit

/// Voice tools that drive Majoor's own notch features (timer, keep awake,
/// to-dos, notes, media, meetings, clipboard, teleprompter, agents).
///
/// Every tool calls the existing feature controller directly, so the notch
/// updates exactly as if the user had clicked. Each returns an honest
/// `ToolResult`: the summary is what the model turns into the spoken reply,
/// and a failure says plainly what didn't happen. Nothing here throws.
@MainActor
enum NotchTools {
    nonisolated static let names: Set<String> = [
        "timer", "keep_awake", "add_todo", "add_note", "media",
        "meeting", "read_clipboard", "start_prompter", "agent_status",
    ]

    static func execute(_ name: String, _ args: [String: Any]) -> ToolResult {
        switch name {
        case "timer":          return timer(args)
        case "keep_awake":     return keepAwake(args)
        case "add_todo":       return addTodo(args)
        case "add_note":       return addNote(args)
        case "media":          return media(args)
        case "meeting":        return meeting(args)
        case "read_clipboard": return readClipboard()
        case "start_prompter": return startPrompter(args)
        case "agent_status":   return agentStatus()
        default:               return ToolResult(ok: false, summary: "Unknown tool: \(name)")
        }
    }

    // MARK: - Timer

    static let maxTimerMinutes: Double = 24 * 60

    private static func timer(_ args: [String: Any]) -> ToolResult {
        let t = TimerController.shared
        let action = args["action"] as? String ?? ""
        let minutes = number(args["minutes"])
        let label = string(args["label"])

        switch action {
        case "start":
            guard let minutes, minutes > 0 else {
                return ToolResult(ok: false, summary: "No timer started: no duration given. Ask how long.")
            }
            guard minutes <= maxTimerMinutes else {
                return ToolResult(ok: false, summary: "No timer started: \(spoken(minutes: minutes)) is longer than the 24 hour limit.")
            }
            t.start(minutes: minutes, label: label)
            let what = label.map { $0.prefix(1).uppercased() + $0.dropFirst() + " timer" } ?? "Timer"
            return ToolResult(ok: true, summary: "\(what) started for \(spoken(minutes: minutes)). It shows on the notch.",
                              spoken: "\(what) set for \(spoken(minutes: minutes)).")
        case "focus":
            let focus = (minutes ?? 0) > 0 ? min(minutes!, maxTimerMinutes) : 25
            t.startPomodoro(focus: focus, rest: 5)
            return ToolResult(ok: true, summary: "Focus session started: \(spoken(minutes: focus)) of focus, then a 5 minute break.",
                              spoken: "Focus for \(spoken(minutes: focus)). Go.")
        case "stop":
            guard t.isActive else { return ToolResult(ok: true, summary: "No timer was running, so nothing to stop.", spoken: "No timer was running.") }
            t.cancel()
            return ToolResult(ok: true, summary: "Timer stopped.", spoken: "Timer stopped.")
        case "pause":
            guard t.isActive else { return ToolResult(ok: false, summary: "No timer is running.") }
            t.pause()
            return ToolResult(ok: true, summary: "Timer paused with \(spoken(seconds: t.remaining)) left.",
                              spoken: "Paused, \(spoken(seconds: t.remaining)) left.")
        case "resume":
            guard t.isActive else { return ToolResult(ok: false, summary: "No timer to resume.") }
            t.resume()
            return ToolResult(ok: true, summary: "Timer resumed, \(spoken(seconds: t.remaining)) left.", spoken: "Timer resumed.")
        case "status":
            guard t.isActive else { return ToolResult(ok: true, summary: "No timer is running.") }
            let kind: String
            switch t.kind {
            case .countdown: kind = t.label.map { "The \($0) timer" } ?? "The timer"
            case .pomodoroFocus: kind = "Focus round \(t.pomodoroRound)"
            case .pomodoroBreak: kind = "The break"
            }
            return ToolResult(ok: true, summary: "\(kind) has \(spoken(seconds: t.remaining)) left\(t.isRunning ? "" : ", paused").")
        default:
            return ToolResult(ok: false, summary: "timer got an unknown action: \(action)")
        }
    }

    // MARK: - Keep awake

    private static func keepAwake(_ args: [String: Any]) -> ToolResult {
        let k = KeepAwakeController.shared
        guard let on = args["on"] as? Bool else {
            return ToolResult(ok: false, summary: "keep_awake missing on/off")
        }
        guard on else {
            guard k.isActive else { return ToolResult(ok: true, summary: "Keep awake was already off.", spoken: "Keep awake was already off.") }
            k.stopEverything()
            return ToolResult(ok: true, summary: "Keep awake turned off. The Mac can sleep normally.", spoken: "Keep awake is off.")
        }
        if let screen = args["keep_screen_on"] as? Bool { k.keepDisplayOn = screen }
        let minutes = number(args["duration_minutes"]).flatMap { $0 > 0 ? min($0, 7 * 24 * 60) : nil }
        k.start(duration: minutes.map { $0 * 60 })
        guard k.isActive else { return ToolResult(ok: false, summary: "Keep awake didn't start.") }
        let span = minutes.map { "for \(spoken(minutes: $0))" } ?? "until you turn it off"
        let screen = k.keepDisplayOn ? ", screen stays on" : ""
        return ToolResult(ok: true, summary: "Keep awake on \(span)\(screen).", spoken: "Keeping your Mac awake \(span).")
    }

    // MARK: - To-dos and notes

    private static func addTodo(_ args: [String: Any]) -> ToolResult {
        guard let text = string(args["text"]) else {
            return ToolResult(ok: false, summary: "No to-do added: the text was empty.")
        }
        let store = TodosStore.shared
        guard let item = store.add(text) else {
            return ToolResult(ok: false, summary: "No to-do added.")
        }
        var due: Date?
        var note = ""
        if let minutes = number(args["remind_in_minutes"]), minutes > 0 {
            due = Date().addingTimeInterval(min(minutes, 60 * 24 * 365) * 60)
        } else if let phrase = string(args["remind_at"]) {
            due = parseWhen(phrase)
            if due == nil {
                note = detectDate(normalizeWhen(phrase)) != nil
                    ? " \"\(phrase)\" has already passed, so no reminder was set."
                    : " I couldn't understand the time \"\(phrase)\", so no reminder was set."
            }
        }
        if let due {
            store.setReminder(item.id, at: due)
            return ToolResult(ok: true, summary: "Added to-do \"\(item.title)\" with a reminder \(spokenWhen(due)).",
                              spoken: "Got it. I'll remind you \(spokenWhen(due)).")
        }
        // A time that couldn't be used needs the model to explain it.
        return ToolResult(ok: true, summary: "Added to-do \"\(item.title)\" to Notes.\(note)",
                          spoken: note.isEmpty ? "Added to your to-dos." : nil)
    }

    private static func addNote(_ args: [String: Any]) -> ToolResult {
        guard let text = string(args["text"]) else {
            return ToolResult(ok: false, summary: "No note saved: the text was empty.")
        }
        let note = NotesStore.shared.create(text: text)
        NotesStore.shared.flush()
        return ToolResult(ok: true, summary: "Saved a note: \"\(note.title)\".", spoken: "Noted.")
    }

    /// "tomorrow 9am", "at 5 pm", "friday at noon" → a future date.
    static func parseWhen(_ phrase: String, now: Date = Date()) -> Date? {
        let text = normalizeWhen(phrase)
        guard var date = detectDate(text) else { return nil }
        // "9am" said at 10am means tomorrow, not an hour ago.
        if date <= now {
            let saidDay = ["today", "tomorrow", "monday", "tuesday", "wednesday", "thursday",
                           "friday", "saturday", "sunday"].contains(where: text.contains)
            guard !saidDay, let next = Calendar.current.date(byAdding: .day, value: 1, to: date), next > now else { return nil }
            date = next
        }
        return date
    }

    private static func detectDate(_ text: String) -> Date? {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue) else { return nil }
        return detector.firstMatch(in: text, range: NSRange(text.startIndex..., in: text))?.date
    }

    private static func normalizeWhen(_ phrase: String) -> String {
        var text = phrase.lowercased()
        // NSDataDetector reads "9am" but not "noon" / "midnight".
        text = text.replacingOccurrences(of: "noon", with: "12:00 pm")
                   .replacingOccurrences(of: "midnight", with: "11:59 pm")
                   .replacingOccurrences(of: "tonight", with: "today 8 pm")
                   .replacingOccurrences(of: "this evening", with: "today 6 pm")
        if text.contains("morning"), !text.contains(where: \.isNumber) {
            text = text.replacingOccurrences(of: "morning", with: "9 am")
        }
        if text.trimmingCharacters(in: .whitespaces) == "tomorrow" { text = "tomorrow 9 am" }
        return text
    }

    // MARK: - Media

    private static func media(_ args: [String: Any]) -> ToolResult {
        let np = NowPlayingController.shared
        let action = args["action"] as? String ?? ""
        let running = PlayerProbe.spotifyOrMusicRunning
        guard running else {
            return ToolResult(ok: false, summary: "Neither Spotify nor Apple Music is open, so nothing was controlled.")
        }
        let track = np.track
        let player = track?.source == "Music" ? "Apple Music" : (track?.source ?? "the player")
        switch action {
        case "play":
            if track?.isPlaying == true { return ToolResult(ok: true, summary: "Already playing \(describe(track))") }
            np.playPause()
            return ToolResult(ok: true, summary: "Resumed \(player).", spoken: "Playing.")
        case "pause":
            guard track?.isPlaying == true else { return ToolResult(ok: true, summary: "Music was already paused.", spoken: "It's already paused.") }
            np.playPause()
            return ToolResult(ok: true, summary: "Paused \(player).", spoken: "Paused.")
        case "play_pause":
            let wasPlaying = track?.isPlaying == true
            np.playPause()
            return ToolResult(ok: true, summary: wasPlaying ? "Paused \(player)." : "Resumed \(player).",
                              spoken: wasPlaying ? "Paused." : "Playing.")
        case "next":
            np.next()
            return ToolResult(ok: true, summary: "Skipped to the next track in \(player).", spoken: "Skipped.")
        case "previous":
            np.previous()
            return ToolResult(ok: true, summary: "Went back to the previous track in \(player).", spoken: "Going back.")
        case "now_playing":
            guard let track else { return ToolResult(ok: true, summary: "Nothing is playing right now.") }
            return ToolResult(ok: true, summary: "\(track.isPlaying ? "Playing" : "Paused"): \(describe(track))")
        default:
            return ToolResult(ok: false, summary: "media got an unknown action: \(action)")
        }
    }

    private static func describe(_ track: NowPlayingTrack?) -> String {
        guard let track else { return "music." }
        return track.artist.isEmpty ? "\(track.title)." : "\(track.title) by \(track.artist)."
    }

    // MARK: - Meetings

    private static func meeting(_ args: [String: Any]) -> ToolResult {
        let c = CalendarController.shared
        guard c.access == .granted else {
            return ToolResult(ok: false, summary: "Majoor doesn't have calendar access yet. Grant it from the next meeting card on the notch's Home tab.")
        }
        guard let m = c.next else {
            return ToolResult(ok: true, summary: "No more meetings today.")
        }
        let action = args["action"] as? String ?? "info"
        let when = meetingWhen(m)
        if action == "join" {
            guard m.joinURL != nil else {
                return ToolResult(ok: false, summary: "\"\(m.title)\" \(when) has no video link, so nothing was opened.")
            }
            c.join()
            return ToolResult(ok: true, summary: "Opened the link for \"\(m.title)\", \(when).")
        }
        let link = m.joinURL == nil ? "" : " It has a video link you can join."
        return ToolResult(ok: true, summary: "Next meeting: \"\(m.title)\" \(when).\(link)")
    }

    private static func meetingWhen(_ m: NextMeeting, now: Date = Date()) -> String {
        if m.isNow { return "is happening now" }
        let f = DateFormatter()
        f.timeStyle = .short
        f.dateStyle = .none
        let mins = Int((m.start.timeIntervalSince(now) / 60).rounded(.up))
        if mins < 1 { return "starts now" }
        let rel = mins < 90 ? "in \(spoken(minutes: Double(mins)))" : ""
        return rel.isEmpty ? "at \(f.string(from: m.start))" : "\(rel), at \(f.string(from: m.start))"
    }

    // MARK: - Clipboard

    static let maxSpokenClip = 300

    private static func readClipboard() -> ToolResult {
        // Pinned clips are often things people keep around on purpose
        // (addresses, keys); never read those aloud. Concealed / password
        // manager copies are never captured in the first place.
        guard let clip = ClipboardController.shared.items.first(where: { !$0.pinned }) else {
            return ToolResult(ok: true, summary: "Clipboard history is empty.")
        }
        if looksSecret(clip.text) {
            return ToolResult(ok: false, summary: "The latest copy looks like a password or key, so I won't read it aloud.")
        }
        let flat = clip.text.split(whereSeparator: \.isNewline).joined(separator: " ")
            .trimmingCharacters(in: .whitespaces)
        let clipped = flat.count > maxSpokenClip ? String(flat.prefix(maxSpokenClip)) + "… and more" : flat
        return ToolResult(ok: true, summary: "Latest copied text (read it out exactly): \(clipped)")
    }

    /// API keys, tokens and password-looking strings: one long "word" mixing
    /// letters, digits and symbols, or a known key prefix.
    static func looksSecret(_ text: String) -> Bool {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let prefixes = ["sk-", "sk_", "pk_", "ghp_", "gho_", "github_pat_", "xox", "AKIA", "AIza", "eyJ", "-----BEGIN"]
        if prefixes.contains(where: t.hasPrefix) { return true }
        guard !t.contains(where: \.isWhitespace), t.count >= 12 else { return false }
        if t.hasPrefix("http://") || t.hasPrefix("https://") || t.contains("@") && t.contains(".") && t.count < 60 {
            return false   // links and email addresses are fine
        }
        let hasLetter = t.contains(where: \.isLetter)
        let hasDigit = t.contains(where: \.isNumber)
        let hasUpper = t.contains(where: \.isUppercase)
        let hasLower = t.contains(where: \.isLowercase)
        let hasSymbol = t.contains { !$0.isLetter && !$0.isNumber }
        if t.count >= 24 && hasLetter && hasDigit { return true }      // token-ish
        return hasUpper && hasLower && hasDigit && hasSymbol          // password-ish
    }

    // MARK: - Teleprompter

    private static func startPrompter(_ args: [String: Any]) -> ToolResult {
        let store = NotesStore.shared
        let notes = store.notes.filter { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .sorted { $0.updated > $1.updated }
        guard !notes.isEmpty else {
            return ToolResult(ok: false, summary: "There are no notes to play. Write a script in the Notes tab first.")
        }
        let query = string(args["note_query"]) ?? ""
        let note: QuickNote?
        if query.isEmpty || ["latest", "last", "recent", "newest", "my script", "script", "note", "my note"].contains(query.lowercased()) {
            note = notes.first
        } else {
            note = notes.first { $0.title.localizedCaseInsensitiveContains(query) }
                ?? notes.first { $0.text.localizedCaseInsensitiveContains(query) }
                ?? bestWordMatch(query, in: notes)
        }
        guard let note else {
            return ToolResult(ok: false, summary: "No note matches \"\(query)\", so the teleprompter didn't start.")
        }
        let p = PrompterController.shared
        p.start(noteID: note.id)
        guard p.isActive else {
            return ToolResult(ok: false, summary: "The teleprompter couldn't start \"\(note.title)\".")
        }
        return ToolResult(ok: true, summary: "Teleprompter started with \"\(note.title)\". It counts down from 3.")
    }

    /// Most query words found in the note ("product demo script" vs a note
    /// titled "Demo for product launch").
    private static func bestWordMatch(_ query: String, in notes: [QuickNote]) -> QuickNote? {
        let stop: Set<String> = ["the", "a", "an", "my", "for", "note", "script", "notes", "about", "on", "of"]
        let words = query.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
            .filter { $0.count > 1 && !stop.contains($0) }
        guard !words.isEmpty else { return nil }
        let scored = notes.map { n in (n, words.filter { n.text.lowercased().contains($0) }.count) }
        guard let best = scored.max(by: { $0.1 < $1.1 }), best.1 > 0 else { return nil }
        return best.0
    }

    // MARK: - Agents

    private static func agentStatus() -> ToolResult {
        let sessions = AgentAlertsController.shared.sessions.filter { !$0.dismissed || $0.state == .working }
        guard !sessions.isEmpty else {
            let anyConnected = AgentAlertsController.shared.connected.values.contains(true)
            return ToolResult(ok: true, summary: anyConnected ? "No coding agent sessions right now."
                                                             : "No agents are connected. Connect Claude Code or Codex in the Agents tab.")
        }
        var parts: [String] = []
        let byProject = Dictionary(grouping: sessions) { $0.project ?? "an unknown project" }
        for (project, group) in byProject.sorted(by: { $0.key < $1.key }) {
            let needs = group.filter(\.needsYou)
            let working = group.filter { $0.state == .working }.count
            let done = group.filter { $0.state == .done }.count
            var bits: [String] = []
            if !needs.isEmpty {
                let what = needs.first.map { $0.detail.isEmpty ? "" : " (\($0.detail.prefix(60)))" } ?? ""
                bits.append("\(needs.count) needs you\(what)")
            }
            if working > 0 { bits.append("\(working) working") }
            if done > 0 { bits.append("\(done) done") }
            if bits.isEmpty { bits.append("\(group.count) idle") }
            parts.append("\(bits.joined(separator: ", ")) in \(project)")
        }
        return ToolResult(ok: true, summary: "Agent sessions: " + parts.joined(separator: "; ") + ".")
    }

    // MARK: - Helpers

    private static func string(_ v: Any?) -> String? {
        guard let s = (v as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !s.isEmpty else { return nil }
        return s
    }

    private static func number(_ v: Any?) -> Double? {
        if let d = v as? Double, d.isFinite { return d }
        if let i = v as? Int { return Double(i) }
        if let n = v as? NSNumber { return n.doubleValue }
        if let s = v as? String { return Double(s) }
        return nil
    }

    static func spoken(minutes: Double) -> String {
        let total = Int((minutes * 60).rounded())
        return spoken(seconds: TimeInterval(total))
    }

    static func spoken(seconds: TimeInterval) -> String {
        var s = max(0, Int(seconds.rounded(.up)))
        if s >= 300 { s = Int((Double(s) / 60).rounded()) * 60 }   // "8 minutes", not "7 minutes" at 7:57
        let h = s / 3600, m = (s % 3600) / 60, sec = s % 60
        func unit(_ n: Int, _ w: String) -> String { "\(n) \(w)\(n == 1 ? "" : "s")" }
        var bits: [String] = []
        if h > 0 { bits.append(unit(h, "hour")) }
        if m > 0 { bits.append(unit(m, "minute")) }
        if sec > 0 && h == 0 && (m < 5) { bits.append(unit(sec, "second")) }
        return bits.isEmpty ? "0 seconds" : bits.joined(separator: " ")
    }

    private static func spokenWhen(_ date: Date, now: Date = Date()) -> String {
        let mins = date.timeIntervalSince(now) / 60
        if mins < 90 { return "in \(spoken(minutes: mins.rounded()))" }
        let f = DateFormatter()
        f.timeStyle = .short
        f.dateStyle = .none
        let cal = Calendar.current
        if cal.isDateInToday(date) { return "today at \(f.string(from: date))" }
        if cal.isDateInTomorrow(date) { return "tomorrow at \(f.string(from: date))" }
        f.dateFormat = "EEEE 'at' h:mm a"
        return "on \(f.string(from: date))"
    }
}

/// Is a player we can control running? (Same bundle IDs NowPlaying uses.)
enum PlayerProbe {
    static var spotifyOrMusicRunning: Bool {
        let ids: Set<String> = ["com.spotify.client", "com.apple.Music"]
        return NSWorkspace.shared.runningApplications.contains { ids.contains($0.bundleIdentifier ?? "") }
    }
}
