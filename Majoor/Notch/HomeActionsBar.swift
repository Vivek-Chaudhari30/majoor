import SwiftUI

/// Bottom row of the Home tab: version (click to check for updates), theme
/// swatches, and the app actions (Recording Mode, Launch at Login, Login
/// Items, Onboarding, Quit).
/// Keep Awake has its own card right above, so it isn't repeated here.
struct HomeActionsBar: View {
    @ObservedObject private var actions = AppActions.shared
    @ObservedObject private var recording = RecordingModeController.shared
    @ObservedObject private var updater = Updater.shared
    @State private var confirmQuit = false
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default

    var body: some View {
        HStack(spacing: 6) {
            if let ready = updater.readyVersion {
                chip("arrow.clockwise.circle.fill", "Update now", active: true,
                     help: "Majoor v\(ready) is downloaded. Click to install and relaunch.") {
                    updater.restartToUpdate()
                }
            } else if let next = updater.pendingVersion {
                chip("arrow.down.circle.fill", "v\(next)", active: true,
                     help: "Majoor v\(next) is available. Click to install.") {
                    updater.checkForUpdates()
                }
            } else {
                Button { updater.checkForUpdates() } label: {
                    HStack(spacing: 3) {
                        Text("v\(actions.version)")
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 8, weight: .semibold))
                    }
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.4))
                    .lineLimit(1)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .focusEffectDisabled()
                .help("Majoor v\(actions.version) · Check for updates")
                .fixedSize()
            }

            ThemeSwatchPicker(size: 10)
                .padding(.leading, 4)

            Spacer(minLength: 6)

            AlertsMenu()

            chip(recording.isOn ? "record.circle.fill" : "record.circle",
                 "Recording", active: recording.isOn,
                 help: "Recording Mode") { recording.toggle() }

            chip(launchSymbol, "Launch at login", active: actions.launchAtLoginStatus == .enabled,
                 help: launchHelp) { actions.toggleLaunchAtLogin() }

            chip("gearshape", "Login Items", help: "Open Login Items Settings…") {
                actions.openLoginItemsSettings()
            }

            chip("sparkles", "Onboarding", help: "Show Onboarding…") {
                actions.showOnboarding()
            }

            chip("power", confirmQuit ? "Quit?" : "Quit", destructive: confirmQuit,
                 help: confirmQuit ? "Click again to quit Majoor" : "Quit Majoor") {
                if confirmQuit {
                    actions.quit()
                } else {
                    withAnimation(.easeInOut(duration: 0.15)) { confirmQuit = true }
                    // Drop the confirm state if they don't follow through.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        withAnimation(.easeInOut(duration: 0.15)) { confirmQuit = false }
                    }
                }
            }
        }
        .onAppear { actions.refreshLaunchAtLogin() }
    }

    private var launchSymbol: String {
        switch actions.launchAtLoginStatus {
        case .enabled: return "checkmark.circle.fill"
        case .requiresApproval: return "exclamationmark.circle"
        default: return "circle"
        }
    }

    private var launchHelp: String {
        actions.launchAtLoginStatus == .requiresApproval
            ? "Launch at Login needs approval in System Settings"
            : "Launch at Login"
    }

    private func chip(_ symbol: String, _ label: String, active: Bool = false,
                      destructive: Bool = false, help: String,
                      action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: symbol).font(.system(size: 10, weight: .semibold))
                Text(label).font(.system(size: 10.5, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                    .fixedSize()
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .foregroundStyle(destructive ? Color.white : (active ? theme.onAccent : Color.white.opacity(0.75)))
            .background(Capsule().fill(
                destructive ? Color.red.opacity(0.75)
                    : (active ? theme.accent : Color.white.opacity(0.08))
            ))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .help(help)
    }
}
