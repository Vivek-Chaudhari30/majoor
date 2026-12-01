import AppKit
import SwiftUI

// MARK: - Model

/// What an alert is about. Each kind has its own on/off setting (where the
/// user can turn it off) and its own sound setting.
enum NotchAlertKind: String, CaseIterable, Identifiable {
    case reminder, timer, meeting, bluetooth, charging, lowBattery, download
    /// Reserved for Claude Code / Codex "needs you" requests (see CLAUDE.md).
    case agent
    /// Setup nudges, e.g. ⌃⌥ pressed before an OpenAI key was added.
    case setup

    var id: String { rawValue }

    var label: String {
        switch self {
        case .reminder: return "Reminders"
        case .timer: return "Timer done"
        case .meeting: return "Meeting starting"
        case .bluetooth: return "AirPods & Bluetooth audio"
        case .charging: return "Charger connected"
        case .lowBattery: return "Low battery"
        case .download: return "Download finished"
        case .agent: return "Agents"
        case .setup: return "Setup"
        }
    }

    /// Kinds with an on/off toggle in the Alerts menu. Reminders and the
    /// timer are things you set yourself, so they always show. The meeting
    /// alert is turned off with its lead-time picker.
    static let toggleable: [NotchAlertKind] = [.bluetooth, .charging, .lowBattery, .download]
    /// Kinds with a sound toggle.
    static let withSound: [NotchAlertKind] = [.meeting, .reminder, .timer, .bluetooth, .charging, .lowBattery, .download]

    /// Off by default except the meeting alert. Reminders and the timer
    /// keep the sound they always had.
    var soundByDefault: Bool { self == .meeting || self == .reminder || self == .timer }

    var soundName: NSSound.Name {
        switch self {
        case .meeting: return "Hero"
        case .reminder, .timer: return "Glass"
        case .lowBattery: return "Sosumi"
        case .download: return "Pop"
        default: return "Tink"
        }
    }
}

/// Higher wins: it goes first in the queue and pushes a lower one off the
/// screen (that one is shown again afterwards).
enum NotchAlertPriority: Int, Comparable {
    /// Ignorable: hidden during Focus.
    case normal = 1
    /// Shown during Focus (silently).
    case high = 2
    /// Needs an answer: outside clicks don't dismiss it, and it keeps its
    /// sound during Focus. Meetings and to-do reminders.
    case critical = 3

    static func < (a: Self, b: Self) -> Bool { a.rawValue < b.rawValue }
}

struct NotchAlert: Identifiable {
    struct Action: Identifiable {
        enum Style { case primary, secondary }
        let id = UUID()
        var title: String
        var style: Style = .secondary
        var handler: @MainActor () -> Void
    }

    enum Accessory: Equatable {
        /// 0...1 ring around the icon.
        case progress(Double)
        /// Battery ring with the percentage inside.
        case battery(percent: Int, charging: Bool)
    }

    /// De-duplication key. Posting an alert whose id is already on screen
    /// updates it in place (no new sound); one already queued is replaced.
    let id: String
    var kind: NotchAlertKind
    var priority: NotchAlertPriority = .normal
    /// SF Symbol, used when there's no `image`.
    var symbol: String
    /// Status colour. Fixed per alert type, never the theme.
    var tint: Color
    /// Optional real icon (a downloaded file's Finder icon).
    var image: NSImage?
    /// Small caption above the title ("Reminder", "In 1 min").
    var eyebrow: String?
    var title: String
    var subtitle: String?
    var accessory: Accessory?
    /// Live "0:42" / "now" countdown on the right, ticking only while shown.
    var countdownTo: Date?
    var actions: [Action] = []
    /// Seconds on screen before it goes by itself (paused while hovered).
    /// nil = until handled.
    var duration: TimeInterval? = 6
    /// Gone after this, even if it never got to the front of the queue.
    var expiresAt: Date?
    var bounces = false
    var showsClose = true
    /// Called when it's dismissed without an action: the close button, an
    /// outside click or the timeout. Not when its owner removes it, and not
    /// after an action (the action handles that).
    var onDismiss: (@MainActor () -> Void)?

    fileprivate var announced = false
}

// MARK: - Center

/// The one place that decides which alert drops out of the notch. Holds a
/// priority queue; only one alert is on screen at a time. Everything here
/// is driven by `post` / `dismiss` calls and one-shot timers: nothing polls.
@MainActor
final class NotchAlertCenter: ObservableObject {
    static let shared = NotchAlertCenter()

    @Published private(set) var current: NotchAlert?
    private(set) var queue: [NotchAlert] = []

    private var dismissWork: DispatchWorkItem?
    private var deadline: Date?
    private var pausedRemaining: TimeInterval?
    private(set) var isHovering = false

    private init() {}

    /// Shows the alert now, or queues it behind a more important one.
    func post(_ alert: NotchAlert) {
        let settings = NotchAlertSettings.shared
        guard settings.isEnabled(alert.kind) else {
            Log.info("Alert \(alert.kind.rawValue) skipped: turned off")
            return
        }
        if alert.priority < .high, FocusStatus.isOn {
            Log.info("Alert \(alert.kind.rawValue) skipped: Focus is on")
            return
        }
        if let e = alert.expiresAt, e <= Date() { return }

        if var cur = current, cur.id == alert.id {
            // Same thing again: refresh what's shown, keep its slot.
            var updated = alert
            updated.announced = true
            cur = updated
            current = cur
            startTimer(for: cur)
            return
        }
        if let i = queue.firstIndex(where: { $0.id == alert.id }) {
            queue[i] = alert
            return
        }
        if let cur = current {
            if alert.priority > cur.priority {
                // More important: show it now, put the other one back first in line.
                queue.insert(cur, at: 0)
                show(alert)
            } else {
                enqueue(alert)
            }
        } else {
            show(alert)
        }
    }

    /// Changes the shown or queued alert with this id, without a sound.
    func update(id: String, _ change: (inout NotchAlert) -> Void) {
        if var cur = current, cur.id == id {
            change(&cur)
            current = cur
        } else if let i = queue.firstIndex(where: { $0.id == id }) {
            change(&queue[i])
        }
    }

    func isShowing(_ id: String) -> Bool { current?.id == id }
    func contains(_ id: String) -> Bool { current?.id == id || queue.contains { $0.id == id } }

    /// The user dismissed it (close button, outside click, timeout).
    func dismiss(id: String? = nil) {
        guard let cur = current, id == nil || cur.id == id else {
            if let id, let i = queue.firstIndex(where: { $0.id == id }) {
                let a = queue.remove(at: i)
                a.onDismiss?()
            }
            return
        }
        clearCurrent()
        cur.onDismiss?()
        advanceIfIdle()
    }

    /// The owner withdrew it (the thing it was about is settled). No callback.
    func remove(id: String) {
        queue.removeAll { $0.id == id }
        guard current?.id == id else { return }
        clearCurrent()
        advanceIfIdle()
    }

    /// Runs an action button, then takes its alert away.
    func perform(_ action: NotchAlert.Action, on alertID: String) {
        action.handler()
        remove(id: alertID)
    }

    /// A click outside the island. Non-critical alerts go away.
    func outsideClick() {
        guard let cur = current, cur.priority < .critical else { return }
        dismiss(id: cur.id)
    }

    /// The pointer is over the alert: hold the timeout until it leaves.
    func setHovering(_ hovering: Bool) {
        guard hovering != isHovering else { return }
        isHovering = hovering
        if hovering {
            if let deadline {
                pausedRemaining = deadline.timeIntervalSinceNow
                dismissWork?.cancel()
                dismissWork = nil
                self.deadline = nil
            }
        } else if let left = pausedRemaining, let cur = current {
            pausedRemaining = nil
            schedule(after: max(left, 2), id: cur.id)
        }
    }

    // MARK: Private

    private func enqueue(_ alert: NotchAlert) {
        // Highest priority first; same priority keeps arrival order.
        let i = queue.firstIndex { $0.priority < alert.priority } ?? queue.endIndex
        queue.insert(alert, at: i)
    }

    private func show(_ alert: NotchAlert) {
        var a = alert
        if !a.announced {
            a.announced = true
            playSound(for: a)
        }
        current = a
        Log.info("Alert shown: \(a.kind.rawValue) (\(queue.count) queued)")
        startTimer(for: a)
    }

    private func clearCurrent() {
        dismissWork?.cancel()
        dismissWork = nil
        deadline = nil
        pausedRemaining = nil
        current = nil
    }

    private func advanceIfIdle() {
        guard current == nil else { return }
        let now = Date()
        queue.removeAll { ($0.expiresAt.map { $0 <= now }) ?? false }
        guard !queue.isEmpty else { return }
        show(queue.removeFirst())
    }

    private func startTimer(for alert: NotchAlert) {
        dismissWork?.cancel()
        dismissWork = nil
        deadline = nil
        pausedRemaining = nil
        var wait = alert.duration
        if let e = alert.expiresAt {
            let left = e.timeIntervalSinceNow
            wait = min(wait ?? left, left)
        }
        guard let wait else { return }
        if isHovering {
            pausedRemaining = wait
        } else {
            schedule(after: wait, id: alert.id)
        }
    }

    private func schedule(after seconds: TimeInterval, id: String) {
        dismissWork?.cancel()
        deadline = Date().addingTimeInterval(seconds)
        let work = DispatchWorkItem { [weak self] in
            MainActor.assumeIsolated {
                guard let self, self.current?.id == id else { return }
                self.dismiss(id: id)
            }
        }
        dismissWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + max(0, seconds), execute: work)
    }

    private func playSound(for alert: NotchAlert) {
        guard NotchAlertSettings.shared.soundOn(alert.kind) else { return }
        // Recording mode: never make a sound that ends up in the take.
        guard !RecordingModeController.shared.isOn else { return }
        if alert.priority < .critical, FocusStatus.isOn { return }
        NSSound(named: alert.kind.soundName)?.play()
    }
}

// MARK: - Settings

/// Per-kind on/off and sound switches, plus the meeting lead time.
/// UserDefaults keys: `alerts.<kind>.enabled`, `alerts.<kind>.sound`,
/// `alerts.meeting.leadMinutes` (0 = off; default 1).
@MainActor
final class NotchAlertSettings: ObservableObject {
    static let shared = NotchAlertSettings()
    static let leadChoices = [1, 2, 5]

    private let defaults = UserDefaults.standard
    /// Bumped on every change so SwiftUI menus redraw.
    @Published private(set) var revision = 0
    /// Called after any change (sources start / stop their watchers).
    var onChange: [() -> Void] = []

    private init() {}

    var meetingLeadMinutes: Int {
        get { defaults.object(forKey: "alerts.meeting.leadMinutes") as? Int ?? 1 }
        set { defaults.set(newValue, forKey: "alerts.meeting.leadMinutes"); changed() }
    }

    func isEnabled(_ kind: NotchAlertKind) -> Bool {
        switch kind {
        case .meeting: return meetingLeadMinutes > 0
        case .reminder, .timer, .agent: return true
        case .bluetooth:
            // On by default only once Bluetooth access is granted: asking at
            // launch would block startup on the system prompt.
            return defaults.object(forKey: "alerts.bluetooth.enabled") as? Bool ?? BluetoothAlerts.isAuthorized
        default: return defaults.object(forKey: "alerts.\(kind.rawValue).enabled") as? Bool ?? true
        }
    }

    func setEnabled(_ kind: NotchAlertKind, _ on: Bool) {
        defaults.set(on, forKey: "alerts.\(kind.rawValue).enabled")
        changed()
    }

    func soundOn(_ kind: NotchAlertKind) -> Bool {
        defaults.object(forKey: "alerts.\(kind.rawValue).sound") as? Bool ?? kind.soundByDefault
    }

    func setSound(_ kind: NotchAlertKind, _ on: Bool) {
        defaults.set(on, forKey: "alerts.\(kind.rawValue).sound")
        changed()
    }

    private func changed() {
        revision += 1
        onChange.forEach { $0() }
    }
}

// MARK: - Focus

/// Best-effort Focus / Do Not Disturb check. macOS has no public API for it
/// (INFocusStatusCenter needs the Communication Notifications entitlement).
/// The active Focus is listed in `~/Library/DoNotDisturb/DB/Assertions.json`,
/// which is readable only if Majoor has Full Disk Access. Without it this
/// returns false and alerts behave as if Focus were off. Read only when an
/// alert is posted (a few KB), never polled.
@MainActor
enum FocusStatus {
    /// Debug override: true / false, nil = read the file.
    static var override: Bool?

    static var isOn: Bool {
        if let override { return override }
        let url = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/DoNotDisturb/DB/Assertions.json")
        guard let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let entries = json["data"] as? [[String: Any]] else { return false }
        return entries.contains { !(($0["storeAssertionRecords"] as? [Any]) ?? []).isEmpty }
    }

    /// Whether the Focus file can be read at all (for the settings menu).
    static var isDetectable: Bool {
        let path = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/DoNotDisturb/DB/Assertions.json").path
        return FileManager.default.isReadableFile(atPath: path)
    }
}
