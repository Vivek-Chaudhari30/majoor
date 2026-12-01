import SwiftUI
import AppKit
import EventKit

struct NextMeeting: Equatable {
    var title: String
    var start: Date
    var end: Date
    var joinURL: URL?
    var calendarColor: NSColor?
    var isNow: Bool
    /// Stable per occurrence (repeating events share an identifier).
    var key: String = ""
}

@MainActor
final class CalendarController: ObservableObject {
    static let shared = CalendarController()

    enum Access: Equatable { case unknown, granted, denied }

    @Published private(set) var access: Access = .unknown
    @Published private(set) var next: NextMeeting?
    /// The next event that hasn't started yet (`next` can be one in progress).
    /// Drives the "meeting starting soon" alert.
    @Published private(set) var upcoming: NextMeeting?
    @Published private(set) var shortText: String = ""

    private let store = EKEventStore()
    private var timer: Timer?
    private var observer: NSObjectProtocol?
    private var started = false

    private init() {}

    // MARK: Lifecycle

    func start() {
        updateAccess()
        if !started {
            started = true
            observer = NotificationCenter.default.addObserver(
                forName: .EKEventStoreChanged, object: store, queue: .main
            ) { [weak self] _ in
                Task { @MainActor in self?.refresh() }
            }
            let t = Timer(timeInterval: 30, repeats: true) { [weak self] _ in
                Task { @MainActor in self?.refresh() }
            }
            RunLoop.main.add(t, forMode: .common)
            timer = t
        }
        refresh()
    }

    func requestAccess() {
        Task { @MainActor in
            do {
                let ok = try await store.requestFullAccessToEvents()
                Log.info("Calendar access \(ok ? "granted" : "denied")")
            } catch {
                Log.error("Calendar access request failed: \(error.localizedDescription)")
            }
            start()
        }
    }

    func join() {
        guard let next else { return }
        join(next)
    }

    func join(_ meeting: NextMeeting) {
        guard let url = meeting.joinURL else { return }
        NSWorkspace.shared.open(url)
    }

    func openCalendar() {
        if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.iCal") {
            NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
        } else {
            Log.warn("Calendar app not found")
        }
    }

    // MARK: Loading

    private func updateAccess() {
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess: access = .granted
        case .notDetermined: access = .unknown
        default: access = .denied
        }
    }

    private func refresh() {
        updateAccess()
        guard access == .granted else {
            next = nil
            upcoming = nil
            shortText = ""
            return
        }
        let now = Date()
        let pred = store.predicateForEvents(
            withStart: now.addingTimeInterval(-12 * 3600),
            end: now.addingTimeInterval(12 * 3600),
            calendars: nil)
        let events = store.events(matching: pred)
            .filter { ev in
                guard !ev.isAllDay, ev.endDate > now, ev.startDate <= now.addingTimeInterval(12 * 3600) else { return false }
                if let me = ev.attendees?.first(where: { $0.isCurrentUser }), me.participantStatus == .declined { return false }
                if ev.status == .canceled { return false }
                return true
            }
            .sorted { $0.startDate < $1.startDate }

        func meeting(_ ev: EKEvent) -> NextMeeting {
            NextMeeting(
                title: ev.title ?? "Event",
                start: ev.startDate,
                end: ev.endDate,
                joinURL: Self.joinURL(for: ev),
                calendarColor: ev.calendar?.color,
                isNow: ev.startDate <= now,
                key: "\(ev.calendarItemIdentifier)@\(Int(ev.startDate.timeIntervalSince1970))")
        }
        if let ev = events.first {
            let m = meeting(ev)
            if m != next { next = m }
        } else {
            next = nil
        }
        let soon = events.first { $0.startDate > now }.map(meeting)
        if soon != upcoming { upcoming = soon }
        shortText = Self.shortText(for: next, now: now)
    }

    static func shortText(for m: NextMeeting?, now: Date) -> String {
        guard let m else { return "" }
        if m.isNow || m.start.timeIntervalSince(now) < 60 { return "\(m.title) now" }
        return "\(m.title) in \(relative(m.start.timeIntervalSince(now)))"
    }

    static func relative(_ interval: TimeInterval) -> String {
        let mins = max(1, Int((interval / 60).rounded(.up)))
        if mins < 60 { return "\(mins)m" }
        let h = mins / 60, r = mins % 60
        return r == 0 ? "\(h)h" : "\(h)h \(r)m"
    }

    // MARK: Join URL

    private static let hosts = ["zoom.us", "meet.google.com", "teams.microsoft.com", "teams.live.com",
                                "webex.com", "whereby.com", "around.co", "facetime.apple.com"]

    private static func isMeetingURL(_ url: URL) -> Bool {
        guard let host = url.host?.lowercased() else { return false }
        return hosts.contains { host == $0 || host.hasSuffix("." + $0) }
    }

    private static let urlRegex = try? NSRegularExpression(pattern: #"https://[^\s<>"')\]]+"#)

    private static func firstMeetingURL(in text: String?) -> URL? {
        guard let text, let re = urlRegex else { return nil }
        let range = NSRange(text.startIndex..., in: text)
        for match in re.matches(in: text, range: range) {
            guard let r = Range(match.range, in: text) else { continue }
            var s = String(text[r])
            while let last = s.last, ".,;".contains(last) { s.removeLast() }
            if let url = URL(string: s), isMeetingURL(url) { return url }
        }
        return nil
    }

    private static func joinURL(for ev: EKEvent) -> URL? {
        if let u = ev.url, isMeetingURL(u) { return u }
        if let u = firstMeetingURL(in: ev.location) { return u }
        if let u = firstMeetingURL(in: ev.notes) { return u }
        return nil
    }
}

// MARK: - Views

private let notchSecondary = Color.white.opacity(0.55)
private let joinBlue = Color(red: 0.25, green: 0.55, blue: 1.0)

struct NextMeetingCompactView: View {
    @ObservedObject private var controller = CalendarController.shared

    var body: some View {
        if let m = controller.next {
            HStack(spacing: 6) {
                Circle()
                    .fill(Color(nsColor: m.calendarColor ?? .systemBlue))
                    .frame(width: 6, height: 6)
                Text(controller.shortText)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
            }
            .frame(height: 22)
        }
    }
}

struct NextMeetingExpandedView: View {
    @ObservedObject private var controller = CalendarController.shared

    var body: some View {
        Group {
            if controller.access != .granted {
                permissionRow
            } else if let m = controller.next {
                meetingRow(m)
            } else {
                HStack(spacing: 8) {
                    Image(systemName: "calendar")
                        .font(.system(size: 13))
                    Text("No more meetings today")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                }
                .foregroundStyle(notchSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var permissionRow: some View {
        HStack(spacing: 10) {
            Text("Show your next meeting")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(notchSecondary)
                .lineLimit(1)
            Spacer(minLength: 8)
            Button {
                if controller.access == .denied,
                   let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars") {
                    NSWorkspace.shared.open(url)
                } else {
                    controller.requestAccess()
                }
            } label: {
                Text("Allow Calendar")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(joinBlue))
            }
            .buttonStyle(.plain)
        }
    }

    private func meetingRow(_ m: NextMeeting) -> some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 1.5)
                .fill(Color(nsColor: m.calendarColor ?? .systemBlue))
                .frame(width: 3, height: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(m.title)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(subtitle(m))
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(notchSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            if m.joinURL != nil {
                Button { controller.join() } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "video.fill")
                        Text("Join")
                    }
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(joinBlue))
                }
                .buttonStyle(.plain)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { controller.openCalendar() }
    }

    private func subtitle(_ m: NextMeeting) -> String {
        let f = DateFormatter()
        f.dateFormat = DateFormatter.dateFormat(fromTemplate: "jmm", options: 0, locale: .current) ?? "HH:mm"
        let range = "\(f.string(from: m.start)) \u{2013} \(f.string(from: m.end))"
        let rel: String
        if m.isNow {
            rel = "now"
        } else {
            rel = "in " + CalendarController.relative(m.start.timeIntervalSinceNow)
        }
        return "\(range) \u{00B7} \(rel)"
    }
}
