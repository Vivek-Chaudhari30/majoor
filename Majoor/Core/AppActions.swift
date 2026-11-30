import AppKit
import ServiceManagement

/// App-level actions shared by the menu-bar menu and the notch Home tab, so
/// both surfaces run the same code.
@MainActor
final class AppActions: ObservableObject {
    static let shared = AppActions()

    /// Set by AppDelegate (it owns the onboarding window).
    var showOnboarding: () -> Void = {}

    @Published private(set) var launchAtLoginStatus: SMAppService.Status = SMAppService.mainApp.status

    private init() {}

    var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    func refreshLaunchAtLogin() {
        launchAtLoginStatus = SMAppService.mainApp.status
    }

    func toggleLaunchAtLogin() {
        let service = SMAppService.mainApp
        do {
            switch service.status {
            case .enabled:
                try service.unregister()
                Log.info("Launch-at-login: unregistered.")
            case .notRegistered, .notFound:
                try service.register()
                Log.info("Launch-at-login: registered.")
            case .requiresApproval:
                Log.warn("Launch-at-login requires approval. Opening Login Items settings…")
                openLoginItemsSettings()
            @unknown default:
                break
            }
        } catch {
            Log.error("Launch-at-login toggle failed: \(error.localizedDescription)")
        }
        refreshLaunchAtLogin()
    }

    func openLoginItemsSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.LoginItems-Settings.extension") {
            NSWorkspace.shared.open(url)
        }
    }

    func quit() {
        NSApp.terminate(nil)
    }
}
