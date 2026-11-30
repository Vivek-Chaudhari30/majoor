import AppKit
import Sparkle

/// In-app updates via Sparkle.
///
/// Sparkle checks `SUFeedURL` (the `appcast.xml` attached to the latest GitHub
/// release) once a day. Updates must be signed with the EdDSA key whose public
/// half is `SUPublicEDKey` in Info.plist; the private half lives in the
/// release machine's login Keychain (`generate_keys --account majoor`).
///
/// Majoor is a background (LSUIElement) app, so scheduled checks use Sparkle's
/// "gentle reminders": instead of popping a window over whatever the user is
/// doing, the notch Home tab shows an "Update" chip. Clicking it (or "Check for
/// updates") brings up Sparkle's standard update window.
@MainActor
final class Updater: NSObject, ObservableObject, SPUUpdaterDelegate, SPUStandardUserDriverDelegate {
    static let shared = Updater()

    /// Version string of an update found by a background check, waiting for
    /// the user. `nil` when there's nothing to show.
    @Published private(set) var pendingVersion: String?

    /// Version that has been downloaded and verified in the background
    /// (SUAutomaticallyUpdate) and will install when Majoor quits. The notch
    /// offers "Restart to update" so it doesn't wait for the next quit.
    @Published private(set) var readyVersion: String?
    private var installNow: (() -> Void)?

    private var controller: SPUStandardUpdaterController!

    private override init() {
        super.init()
        controller = SPUStandardUpdaterController(
            startingUpdater: true, updaterDelegate: self, userDriverDelegate: self)
    }

    /// Call once at launch so the scheduled checks start.
    func start() {
        Log.info("Updater: automatic checks \(controller.updater.automaticallyChecksForUpdates ? "on" : "off"), feed \(controller.updater.feedURL?.absoluteString ?? "none").")
    }

    var canCheck: Bool { controller.updater.canCheckForUpdates }

    /// User-initiated check: always shows a result (update, up to date, or error).
    func checkForUpdates() {
        NSApp.activate(ignoringOtherApps: true)
        controller.checkForUpdates(nil)
    }

    /// Installs the already-downloaded update and relaunches Majoor.
    func restartToUpdate() {
        guard let installNow else { return checkForUpdates() }
        Log.info("Updater: installing v\(readyVersion ?? "?") and relaunching.")
        installNow()
    }

    // MARK: - SPUUpdaterDelegate

    /// Testing hook: `MAJOOR_FEED_URL=http://localhost:8000/appcast.xml` points
    /// the updater at a local feed instead of the GitHub release. Ignored when
    /// unset, so normal installs always use SUFeedURL.
    nonisolated func feedURLString(for updater: SPUUpdater) -> String? {
        ProcessInfo.processInfo.environment["MAJOOR_FEED_URL"]
    }

    /// Background download finished and the update is verified; Sparkle will
    /// install it on quit. Returning true keeps that behaviour and hands us a
    /// block that installs + relaunches right away.
    nonisolated func updater(_ updater: SPUUpdater,
                             willInstallUpdateOnQuit item: SUAppcastItem,
                             immediateInstallationBlock immediateInstallHandler: @escaping () -> Void) -> Bool {
        let version = item.displayVersionString
        MainActor.assumeIsolated {
            readyVersion = version
            installNow = immediateInstallHandler
            Log.info("Updater: v\(version) downloaded, installs on quit.")
        }
        return true
    }

    // MARK: - SPUStandardUserDriverDelegate (gentle reminders)

    nonisolated var supportsGentleScheduledUpdateReminders: Bool { true }

    nonisolated func standardUserDriverShouldHandleShowingScheduledUpdate(
        _ update: SUAppcastItem, andInImmediateFocus immediateFocus: Bool
    ) -> Bool {
        // Only let Sparkle pop its window when the app is already in focus
        // (e.g. right after launch); otherwise we show the notch chip.
        immediateFocus
    }

    nonisolated func standardUserDriverWillHandleShowingUpdate(
        _ handleShowingUpdate: Bool, forUpdate update: SUAppcastItem, state: SPUUserUpdateState
    ) {
        let version = update.displayVersionString
        MainActor.assumeIsolated {
            if !state.userInitiated && !handleShowingUpdate {
                pendingVersion = version
                Log.info("Updater: v\(version) available (shown in notch).")
            }
        }
    }

    nonisolated func standardUserDriverDidReceiveUserAttention(forUpdate update: SUAppcastItem) {
        MainActor.assumeIsolated { pendingVersion = nil }
    }

    nonisolated func standardUserDriverWillFinishUpdateSession() {
        MainActor.assumeIsolated { pendingVersion = nil }
    }
}
