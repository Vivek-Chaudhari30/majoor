import SwiftUI

/// Bottom row of the Home tab. Left: version (click to check for updates)
/// and the theme swatches. Right: Alerts, Recording Mode and a "more" menu
/// holding the rarely used app actions (Launch at Login, Login Items,
/// Onboarding, Quit), so the row never crowds the island's edges.
/// Keep Awake has its own card right above, so it isn't repeated here.
struct HomeActionsBar: View {
    @ObservedObject private var actions = AppActions.shared
    @ObservedObject private var recording = RecordingModeController.shared
    @ObservedObject private var updater = Updater.shared
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default

    var body: some View {
        HStack(spacing: 8) {
            versionControl

            Rectangle().fill(NotchUI.separator).frame(width: 1, height: 12)

            ThemeSwatchPicker(size: 9)

            Spacer(minLength: 6)

            AlertsMenu()

            Button { recording.toggle() } label: {
                HStack(spacing: 5) {
                    Image(systemName: recording.isOn ? "record.circle.fill" : "record.circle")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(recording.isOn ? NotchUI.red : NotchUI.secondary)
                        .symbolEffect(.pulse, isActive: recording.isOn)
                    Text(recording.isOn ? "Recording" : "Record")
                }
            }
            .buttonStyle(NotchCapsuleStyle(height: 24, horizontalPadding: 9))
            .help(recording.isOn ? "Recording Mode is on. Click to turn it off." : "Recording Mode")

            moreMenu
        }
        .onAppear { actions.refreshLaunchAtLogin() }
    }

    @ViewBuilder
    private var versionControl: some View {
        if let ready = updater.readyVersion {
            Button { updater.restartToUpdate() } label: {
                Label("Update now", systemImage: "arrow.down.circle.fill")
            }
            .buttonStyle(NotchCapsuleStyle(prominent: true, tint: theme.accent, onTint: theme.onAccent,
                                           height: 22, horizontalPadding: 9))
            .help("Majoor v\(ready) is downloaded. Click to install and relaunch.")
        } else if let next = updater.pendingVersion {
            Button { updater.checkForUpdates() } label: {
                Label("v\(next) available", systemImage: "arrow.down.circle")
            }
            .buttonStyle(NotchCapsuleStyle(prominent: true, tint: theme.accent, onTint: theme.onAccent,
                                           height: 22, horizontalPadding: 9))
            .help("Majoor v\(next) is available. Click to install.")
        } else {
            Button { updater.checkForUpdates() } label: {
                HStack(spacing: 4) {
                    Text("Majoor").fontWeight(.semibold).foregroundStyle(NotchUI.secondary)
                    Text(actions.version).monospacedDigit()
                }
                .font(.system(size: 10.5))
                .foregroundStyle(NotchUI.tertiary)
                .lineLimit(1)
                .contentShape(Rectangle())
            }
            .buttonStyle(NotchPressStyle())
            .focusEffectDisabled()
            .help("Majoor v\(actions.version) · Check for updates")
            .fixedSize()
        }
    }

    private var moreMenu: some View {
        Menu {
            Button {
                actions.toggleLaunchAtLogin()
            } label: {
                switch actions.launchAtLoginStatus {
                case .enabled: Label("Launch at Login", systemImage: "checkmark")
                case .requiresApproval: Label("Launch at Login (needs approval)", systemImage: "exclamationmark.circle")
                default: Text("Launch at Login")
                }
            }
            Button("Login Items Settings…") { actions.openLoginItemsSettings() }
            Divider()
            Button("Check for Updates…") { updater.checkForUpdates() }
            Button("Show Onboarding…") { actions.showOnboarding() }
            Divider()
            Button("Quit Majoor") { actions.quit() }
        } label: {
            FooterIcon(symbol: "ellipsis")
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .help("More")
    }
}

/// Round icon used for the footer's menus (Alerts, More).
struct FooterIcon: View {
    let symbol: String
    @State private var hovering = false

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(hovering ? NotchUI.label : NotchUI.secondary)
            .frame(width: 24, height: 24)
            .background(Circle().fill(hovering ? NotchUI.controlHover : NotchUI.control))
            .contentShape(Circle())
            .onHover { h in withAnimation(NotchUI.quick) { hovering = h } }
    }
}
