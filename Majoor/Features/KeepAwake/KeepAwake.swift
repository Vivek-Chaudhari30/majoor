import SwiftUI
import AppKit
import IOKit.pwr_mgt

// MARK: - Controller

@MainActor
final class KeepAwakeController: ObservableObject {
    static let shared = KeepAwakeController()

    @Published private(set) var isActive: Bool = false
    @Published private(set) var endsAt: Date?
    @Published var keepDisplayOn: Bool {
        didSet {
            UserDefaults.standard.set(keepDisplayOn, forKey: Self.displayKey)
            if isActive, oldValue != keepDisplayOn { createAssertion() }
        }
    }
    /// User preference: also stay awake with the lid closed (needs admin).
    @Published var lidClosedMode: Bool {
        didSet {
            guard oldValue != lidClosedMode else { return }
            UserDefaults.standard.set(lidClosedMode, forKey: Self.lidKey)
            syncLidSleep()
        }
    }
    /// True while lid sleep is actually disabled system-wide.
    @Published private(set) var lidSleepBlocked = false
    /// True while the admin password prompt is up.
    @Published private(set) var lidRequestPending = false
    /// True when lid sleep is still off system-wide although Keep Awake no
    /// longer wants it (the watcher died, the Mac restarted, …). The card
    /// then shows a button to turn it back on.
    @Published private(set) var lidSleepStuck = false
    @Published private(set) var whileAppBundleID: String?
    @Published private(set) var remainingText: String = ""

    private static let displayKey = "keepAwake.keepDisplayOn"
    private static let lidKey = "keepAwake.lidClosedMode"
    private var tickCount = 0
    private static let assertionName = "Majoor Keep Awake" as CFString

    private var assertionID: IOPMAssertionID = IOPMAssertionID(kIOPMNullAssertionID)
    private var hasAssertion = false
    private var startedAt: Date?
    private var ticker: Timer?
    private var terminateObserver: NSObjectProtocol?

    private init() {
        keepDisplayOn = UserDefaults.standard.bool(forKey: Self.displayKey)
        lidClosedMode = UserDefaults.standard.bool(forKey: Self.lidKey)
        Task { @MainActor in
            await LidSleep.recoverIfNeeded()
            await refreshLidSleepState()
        }
        terminateObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didTerminateApplicationNotification,
            object: nil, queue: .main
        ) { [weak self] note in
            let bid = (note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)?.bundleIdentifier
            Task { @MainActor [weak self] in
                guard let self, let target = self.whileAppBundleID, target == bid else { return }
                Log.info("KeepAwake: watched app \(target) quit, stopping")
                self.stop()
            }
        }
    }

    // MARK: API

    func start(duration: TimeInterval?) {
        begin(duration: duration, bundleID: nil)
    }

    func startWhileAppRuns(bundleID: String) {
        begin(duration: nil, bundleID: bundleID)
    }

    /// Stops Keep Awake and switches off every option with it, so nothing
    /// (screen on, lid-closed mode) is left running or armed for next time.
    func stopEverything() {
        keepDisplayOn = false
        stop()
    }

    func stop() {
        releaseAssertion()
        ticker?.invalidate()
        ticker = nil
        isActive = false
        endsAt = nil
        startedAt = nil
        whileAppBundleID = nil
        remainingText = ""
        // Lid-closed mode never outlives a session: untick it (its didSet
        // restores lid sleep), then sync in case it was already unticked.
        lidClosedMode = false
        syncLidSleep()
        Log.info("KeepAwake: stopped")
    }

    func toggle() {
        if isActive { stop() } else { start(duration: nil) }
    }

    func shutdown() {
        if lidSleepBlocked { LidSleep.disable() }
        releaseAssertion()
        ticker?.invalidate()
        ticker = nil
    }

    // MARK: Internals

    private func begin(duration: TimeInterval?, bundleID: String?) {
        guard createAssertion() else {
            Log.error("KeepAwake: could not create power assertion")
            return
        }
        isActive = true
        startedAt = Date()
        endsAt = duration.map { Date().addingTimeInterval($0) }
        whileAppBundleID = bundleID
        Log.info("KeepAwake: started (duration=\(duration.map { String(Int($0)) } ?? "indefinite"), app=\(bundleID ?? "-"))")
        startTicker()
        updateText()
        syncLidSleep()
    }

    /// Brings the system lid-sleep setting in line with `isActive && lidClosedMode`.
    private func syncLidSleep() {
        let want = isActive && lidClosedMode
        if want, !lidSleepBlocked, !lidRequestPending {
            lidRequestPending = true
            Task { @MainActor in
                let ok = await LidSleep.enable()
                lidRequestPending = false
                if ok {
                    lidSleepBlocked = true
                    Log.info("KeepAwake: lid sleep disabled")
                    // Stopped (or unticked) while the password prompt was up.
                    if !(isActive && lidClosedMode) { syncLidSleep() }
                } else {
                    Log.warn("KeepAwake: lid-closed mode not enabled (cancelled or failed)")
                    lidClosedMode = false
                }
            }
        } else if !want, lidSleepBlocked {
            LidSleep.disable()
            lidSleepBlocked = false
            Log.info("KeepAwake: asked the watcher to restore lid sleep")
            // The watcher polls every 5 s. If it is gone, nothing happens, so
            // verify and fall back to restoring it directly.
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(7))
                guard !(isActive && lidClosedMode) else { return }
                if await LidSleep.isSleepDisabled() {
                    Log.warn("KeepAwake: watcher did not restore lid sleep, restoring directly")
                    await restoreLidSleep()
                } else {
                    LidSleep.markRestored()
                    lidSleepStuck = false
                    Log.info("KeepAwake: lid sleep restored")
                }
            }
        }
    }

    /// Turns normal lid sleep back on (asks for the admin password).
    func restoreLidSleep() async {
        guard !lidRequestPending else { return }
        lidRequestPending = true
        let ok = await LidSleep.forceRestore()
        lidRequestPending = false
        if ok { Log.info("KeepAwake: lid sleep restored directly") }
        await refreshLidSleepState()
    }

    /// Re-reads the real system setting and updates `lidSleepStuck`.
    func refreshLidSleepState() async {
        let wanted = isActive && lidClosedMode && lidSleepBlocked
        let disabled = await LidSleep.isSleepDisabled()
        lidSleepStuck = disabled && !wanted && !lidRequestPending
    }

    /// The root watcher may restore lid sleep on its own (low battery), so
    /// re-check the real setting now and then.
    private func checkLidSleepStillBlocked() {
        guard lidSleepBlocked else { return }
        Task { @MainActor in
            if await !LidSleep.isSleepDisabled(), lidSleepBlocked {
                lidSleepBlocked = false
                lidClosedMode = false
                Log.info("KeepAwake: lid sleep was restored by the watcher (low battery?)")
            }
        }
    }

    @discardableResult
    private func createAssertion() -> Bool {
        releaseAssertion()
        let type = keepDisplayOn
            ? kIOPMAssertionTypePreventUserIdleDisplaySleep
            : kIOPMAssertionTypePreventUserIdleSystemSleep
        var id = IOPMAssertionID(kIOPMNullAssertionID)
        let result = IOPMAssertionCreateWithName(
            type as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            Self.assertionName,
            &id
        )
        if result == kIOReturnSuccess {
            assertionID = id
            hasAssertion = true
            return true
        }
        Log.warn("KeepAwake: IOPMAssertionCreateWithName failed (\(result))")
        return false
    }

    private func releaseAssertion() {
        guard hasAssertion else { return }
        IOPMAssertionRelease(assertionID)
        hasAssertion = false
        assertionID = IOPMAssertionID(kIOPMNullAssertionID)
    }

    private func startTicker() {
        ticker?.invalidate()
        let t = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in self?.tick() }
        }
        RunLoop.main.add(t, forMode: .common)
        ticker = t
    }

    private func tick() {
        guard isActive else { return }
        if let end = endsAt, end <= Date() {
            Log.info("KeepAwake: timer expired")
            stop()
            return
        }
        tickCount += 1
        if tickCount % 15 == 0 { checkLidSleepStillBlocked() }
        updateText()
    }

    private func updateText() {
        guard isActive else { remainingText = ""; return }
        let new: String
        if let end = endsAt {
            new = Self.format(max(0, end.timeIntervalSinceNow.rounded(.up)))
        } else if whileAppBundleID != nil {
            new = "∞"
        } else {
            new = "∞"
        }
        if new != remainingText { remainingText = new }
    }

    static func format(_ seconds: TimeInterval) -> String {
        let s = Int(seconds)
        let h = s / 3600, m = (s % 3600) / 60, sec = s % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, sec)
                     : String(format: "%02d:%02d", m, sec)
    }

    /// Display name of the watched app, if still running.
    fileprivate var watchedAppName: String? {
        guard let id = whileAppBundleID else { return nil }
        return NSWorkspace.shared.runningApplications
            .first { $0.bundleIdentifier == id }?.localizedName ?? id
    }
}

// MARK: - Shared style

private let keepAwakeAccent = Color(red: 1, green: 0.62, blue: 0.25)

// MARK: - Compact view

struct KeepAwakeCompactView: View {
    @ObservedObject private var controller = KeepAwakeController.shared

    var body: some View {
        if controller.isActive {
            HStack(spacing: 4) {
                Image(systemName: "cup.and.saucer.fill")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(keepAwakeAccent)
                Text(controller.remainingText)
                    .font(.system(size: 11, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .lineLimit(1)
            }
            .frame(height: 22)
        }
    }
}

// MARK: - Expanded view

struct KeepAwakeExpandedView: View {
    @ObservedObject private var controller = KeepAwakeController.shared
    /// True while the "Stop Keep Awake?" confirmation is showing.
    @State private var confirmingStop = false

    private let chips: [(label: String, seconds: TimeInterval?)] = [
        ("15m", 15 * 60), ("30m", 30 * 60), ("1h", 3600),
        ("2h", 7200), ("4h", 14400), ("∞", nil)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header
            HStack(spacing: 6) {
                ForEach(chips, id: \.label) { chip in
                    chipView(chip.label, seconds: chip.seconds)
                }
            }
            HStack {
                Toggle(isOn: $controller.keepDisplayOn) {
                    Text("Keep screen on")
                }
                .toggleStyle(NotchCheckboxStyle(tint: keepAwakeAccent, onTint: .black))
                Spacer(minLength: 8)
                appMenu
            }
            Toggle(isOn: $controller.lidClosedMode) {
                HStack(spacing: 4) {
                    Text("Stay awake with lid closed")
                    Image(systemName: "lock.fill")
                        .font(.system(size: 9))
                        .foregroundStyle(NotchUI.tertiary)
                }
            }
            .toggleStyle(NotchCheckboxStyle(tint: keepAwakeAccent, onTint: .black))
            .help("Asks for your admin password once. Normal lid sleep comes back when Keep Awake stops, Majoor quits, or the battery drops to 10%.")
            if confirmingStop && controller.isActive {
                stopConfirmRow
            } else if controller.lidSleepStuck {
                lidStuckRow
            } else {
                HStack(spacing: 6) {
                    Circle()
                        .fill(controller.isActive ? keepAwakeAccent : NotchUI.quaternary)
                        .frame(width: 6, height: 6)
                    Text(statusText)
                        .font(.system(size: 11).monospacedDigit())
                        .foregroundStyle(NotchUI.secondary)
                        .lineLimit(1)
                }
            }
        }
        .frame(maxWidth: 300, alignment: .leading)
        .task { await controller.refreshLidSleepState() }
        #if DEBUG
        .onReceive(NotificationCenter.default.publisher(for: .majoorDebugAskStopKeepAwake)) { _ in
            confirmingStop = true
        }
        #endif
    }

    /// "Do you really want to stop?" — stopping also turns off the screen
    /// and lid-closed options.
    private var stopConfirmRow: some View {
        HStack(spacing: 6) {
            Text(controller.lidSleepBlocked
                 ? "Stop? Lid sleep turns back on too."
                 : "Stop Keep Awake?")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.85))
                .lineLimit(1)
            Spacer(minLength: 4)
            Button {
                withAnimation(.easeInOut(duration: 0.15)) { confirmingStop = false }
            } label: {
                Text("Cancel")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .frame(height: 20)
                    .background(Capsule().fill(Color.white.opacity(0.12)))
            }
            .buttonStyle(.plain)
            Button {
                confirmingStop = false
                controller.stopEverything()
            } label: {
                Text("Stop")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 10)
                    .frame(height: 20)
                    .background(Capsule().fill(keepAwakeAccent.opacity(0.9)))
            }
            .buttonStyle(.plain)
        }
    }

    /// Shown when the Mac still won't sleep with the lid closed although
    /// Keep Awake doesn't need it any more.
    private var lidStuckRow: some View {
        HStack(spacing: 6) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 10))
                .foregroundStyle(keepAwakeAccent)
            Text("Lid sleep is still off")
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.8))
                .lineLimit(1)
            Spacer(minLength: 4)
            Button {
                Task { await controller.restoreLidSleep() }
            } label: {
                Text(controller.lidRequestPending ? "Waiting…" : "Turn back on")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 8)
                    .frame(height: 20)
                    .background(Capsule().fill(keepAwakeAccent.opacity(0.9)))
            }
            .buttonStyle(.plain)
            .disabled(controller.lidRequestPending)
            .help("Asks for your admin password and turns normal sleep back on when the lid closes.")
        }
    }

    private var header: some View {
        HStack(spacing: 8) {
            Image(systemName: "cup.and.saucer.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(keepAwakeAccent)
            Text("Keep Awake").notchTitle()
            Spacer()
            Toggle("", isOn: Binding(
                get: { controller.isActive },
                set: { newValue in
                    if newValue {
                        confirmingStop = false
                        if !controller.isActive { controller.start(duration: nil) }
                    } else if controller.isActive {
                        // Ask first; the switch stays on until confirmed.
                        withAnimation(.easeInOut(duration: 0.15)) { confirmingStop = true }
                    }
                }
            ))
            .labelsHidden()
            .toggleStyle(NotchSwitchStyle(tint: keepAwakeAccent))
        }
    }

    private func isSelected(_ seconds: TimeInterval?) -> Bool {
        guard controller.isActive, controller.whileAppBundleID == nil else { return false }
        if seconds == nil { return controller.endsAt == nil }
        guard let end = controller.endsAt, let s = seconds else { return false }
        // Selected if the remaining time is within the chip's duration (and above the previous chip's).
        let remaining = end.timeIntervalSinceNow
        let durations = chips.compactMap { $0.seconds }
        let prev = durations.last(where: { $0 < s }) ?? 0
        return remaining <= s + 1 && remaining > prev
    }

    private func chipView(_ label: String, seconds: TimeInterval?) -> some View {
        let selected = isSelected(seconds)
        return Button {
            controller.start(duration: seconds)
        } label: {
            Text(label)
                .font(.system(size: 11.5, weight: selected ? .semibold : .medium).monospacedDigit())
        }
        .buttonStyle(NotchCapsuleStyle(prominent: selected, tint: keepAwakeAccent, onTint: .black,
                                       height: 26, horizontalPadding: 0, fullWidth: true))
        .animation(NotchUI.spring, value: selected)
    }

    private var appMenu: some View {
        Menu {
            let apps = NSWorkspace.shared.runningApplications
                .filter { $0.activationPolicy == .regular && $0.bundleIdentifier != nil }
                .sorted { ($0.localizedName ?? "").localizedCaseInsensitiveCompare($1.localizedName ?? "") == .orderedAscending }
            ForEach(apps, id: \.processIdentifier) { app in
                Button(app.localizedName ?? app.bundleIdentifier ?? "App") {
                    if let id = app.bundleIdentifier { controller.startWhileAppRuns(bundleID: id) }
                }
            }
        } label: {
            HStack(spacing: 3) {
                Text("While an app runs")
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 8, weight: .semibold))
            }
            .font(.system(size: 11.5, weight: .medium))
            .foregroundStyle(NotchUI.secondary)
            .contentShape(Rectangle())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
    }

    private var statusText: String {
        guard controller.isActive else { return "Off" }
        if controller.lidRequestPending { return "Waiting for your password…" }
        let base = baseStatusText
        return controller.lidSleepBlocked ? "\(base) · lid can close" : base
    }

    private var baseStatusText: String {
        if controller.whileAppBundleID != nil {
            return "Until \(controller.watchedAppName ?? "app") quits"
        }
        if controller.endsAt != nil { return "Awake for \(controller.remainingText)" }
        return "Awake indefinitely"
    }
}

#if DEBUG
extension Notification.Name {
    static let majoorDebugAskStopKeepAwake = Notification.Name("majoor.debug.keepAwake.askStop")
}
#endif
