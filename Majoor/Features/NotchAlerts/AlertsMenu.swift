import SwiftUI

/// Bell chip in the Home bar: per-type on/off, sounds, meeting lead time.
struct AlertsMenu: View {
    @ObservedObject private var settings = NotchAlertSettings.shared

    var body: some View {
        Menu {
            Section("Meeting starting soon") {
                ForEach([0] + NotchAlertSettings.leadChoices, id: \.self) { m in
                    Button {
                        settings.meetingLeadMinutes = m
                    } label: {
                        let text = m == 0 ? "Off" : "\(m) minute\(m == 1 ? "" : "s") before"
                        if settings.meetingLeadMinutes == m { Label(text, systemImage: "checkmark") } else { Text(text) }
                    }
                }
            }
            Section("Show alerts for") {
                ForEach(NotchAlertKind.toggleable) { kind in
                    Toggle(kind.label, isOn: Binding(
                        get: { settings.isEnabled(kind) },
                        set: { settings.setEnabled(kind, $0) }))
                }
            }
            Menu("Sounds") {
                ForEach(NotchAlertKind.withSound) { kind in
                    Toggle(kind.label, isOn: Binding(
                        get: { settings.soundOn(kind) },
                        set: { settings.setSound(kind, $0) }))
                }
                Divider()
                Text("Always silent in Recording mode")
            }
            Divider()
            Text(FocusStatus.isDetectable
                 ? "During Focus: only meetings, reminders and low battery"
                 : "Focus can't be detected without Full Disk Access")
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "bell.badge").font(.system(size: 10, weight: .semibold))
                Text("Alerts").font(.system(size: 10.5, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                    .fixedSize()
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .foregroundStyle(Color.white.opacity(0.75))
            .background(Capsule().fill(Color.white.opacity(0.08)))
            .contentShape(Capsule())
            .id(settings.revision)
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .help("Alerts that drop out of the notch")
    }
}

/// Starts every alert source. Called once at launch.
@MainActor
enum NotchAlertSources {
    static func start() {
        MeetingAlerts.shared.start()
        BluetoothAlerts.shared.start()
        PowerAlerts.shared.start()
        DownloadAlerts.shared.start()
    }
}
