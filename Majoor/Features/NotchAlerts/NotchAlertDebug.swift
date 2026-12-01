#if DEBUG
import AppKit

/// `alerts.test:<kind>` debug command: fires each alert type with sample data.
@MainActor
enum NotchAlertDebug {
    static func fire(_ what: String) {
        let center = NotchAlertCenter.shared
        switch what {
        case "meeting":
            let start = Date().addingTimeInterval(60)
            center.post(MeetingAlerts.alert(for: NextMeeting(
                title: "Design review", start: start, end: start.addingTimeInterval(30 * 60),
                joinURL: URL(string: "https://meet.google.com/abc-defg-hij"),
                calendarColor: nil, isNow: false, key: "debug-\(Int(start.timeIntervalSince1970))")))
        case "airpods":
            BluetoothAlerts.post(name: "AirPods Pro", address: "debug-airpods", connected: true, battery: nil)
        case "airpods-battery":
            BluetoothAlerts.post(name: "AirPods Pro", address: "debug-airpods", connected: true, battery: 82)
        case "airpods-off":
            BluetoothAlerts.post(name: "AirPods Pro", address: "debug-airpods", connected: false, battery: nil)
        case "charging":
            center.post(PowerAlerts.chargerAlert(.init(onAC: true, charging: true, percent: 64, toFull: 72, toEmpty: nil)))
        case "unplugged":
            center.post(PowerAlerts.chargerAlert(.init(onAC: false, charging: false, percent: 64, toFull: nil, toEmpty: 245)))
        case "lowbattery":
            center.post(PowerAlerts.lowAlert(.init(onAC: false, charging: false, percent: 20, toFull: nil, toEmpty: 48), threshold: 20))
        case "lowbattery10":
            center.post(PowerAlerts.lowAlert(.init(onAC: false, charging: false, percent: 10, toFull: nil, toEmpty: 21), threshold: 10))
        case "download":
            let url = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("Majoor-v1.7.0.dmg")
            DownloadAlerts.shared.post(url, size: 18_400_000)
        case "timer":
            center.post(NotchAlert(id: "timer", kind: .timer, symbol: "timer", tint: NotchAlertTint.done,
                                   title: "Pasta is done", subtitle: "10 min timer", duration: 6))
        case "reminder":
            if TodosStore.shared.open.isEmpty { _ = TodosStore.shared.add("Send the invoice") }
            TodosStore.shared.debugFireFirst()
        case "queue":
            fire("download"); fire("airpods"); fire("meeting")
        default:
            Log.warn("alerts.test: unknown \(what)")
        }
    }
}
#endif
