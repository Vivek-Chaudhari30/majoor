import AppKit
import Combine

/// "Meeting starting soon": N minutes (1 / 2 / 5, setting) before the next
/// calendar event. One one-shot timer for the next event, re-armed when the
/// calendar changes; nothing polls (CalendarController already refreshes on
/// EKEventStoreChanged and every 30 s for the Home card).
@MainActor
final class MeetingAlerts {
    static let shared = MeetingAlerts()

    private var timer: Timer?
    private var fired: Set<String> = []
    private var cancellable: AnyCancellable?

    private init() {}

    func start() {
        cancellable = CalendarController.shared.$upcoming
            .removeDuplicates()
            .sink { [weak self] _ in
                // @Published fires before the value is stored.
                DispatchQueue.main.async { MainActor.assumeIsolated { self?.reschedule() } }
            }
        NotchAlertSettings.shared.onChange.append { MeetingAlerts.shared.reschedule() }
        // The Mac slept through the fire date: re-check on wake.
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
        ) { _ in MainActor.assumeIsolated { MeetingAlerts.shared.reschedule() } }
    }

    func reschedule() {
        timer?.invalidate()
        timer = nil
        let lead = NotchAlertSettings.shared.meetingLeadMinutes
        guard lead > 0, let m = CalendarController.shared.upcoming, !fired.contains(m.key) else { return }
        let fireAt = m.start.addingTimeInterval(-Double(lead) * 60)
        if fireAt <= Date() {
            fire(m, lead: lead)
            return
        }
        let t = Timer(fire: fireAt, interval: 0, repeats: false) { _ in
            MainActor.assumeIsolated { MeetingAlerts.shared.reschedule() }
        }
        t.tolerance = 1
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func fire(_ m: NextMeeting, lead: Int) {
        fired.insert(m.key)
        Log.info("Meeting alert: starts in \(Int(m.start.timeIntervalSinceNow)) s")
        NotchAlertCenter.shared.post(Self.alert(for: m))
    }

    static func alert(for m: NextMeeting) -> NotchAlert {
        let f = DateFormatter()
        f.dateFormat = "h:mm"
        var subtitle = "\(f.string(from: m.start)) – \(f.string(from: m.end))"
        if let host = m.joinURL?.host?.replacingOccurrences(of: "www.", with: "") {
            subtitle += " · \(Self.serviceName(host))"
        }
        var actions: [NotchAlert.Action] = []
        if m.joinURL != nil {
            actions.append(.init(title: "Join", style: .primary) { CalendarController.shared.join(m) })
        }
        actions.append(.init(title: "Dismiss") {})
        return NotchAlert(
            id: "meeting:\(m.key)", kind: .meeting, priority: .critical,
            symbol: m.joinURL != nil ? "video.fill" : "calendar",
            tint: NotchAlertTint.meeting,
            eyebrow: "Meeting starting", title: m.title, subtitle: subtitle,
            countdownTo: m.start, actions: actions,
            // Stays until handled, or 5 minutes after it started.
            duration: nil, expiresAt: m.start.addingTimeInterval(5 * 60),
            bounces: true, showsClose: false)
    }

    private static func serviceName(_ host: String) -> String {
        if host.hasSuffix("zoom.us") { return "Zoom" }
        if host.hasSuffix("meet.google.com") { return "Google Meet" }
        if host.contains("teams.") { return "Teams" }
        if host.hasSuffix("webex.com") { return "Webex" }
        if host.hasSuffix("facetime.apple.com") { return "FaceTime" }
        return host
    }
}
