import AppKit
import ApplicationServices
import CoreGraphics

/// Push-to-talk: a CGEvent tap on `flagsChanged` + `keyDown` that watches for
/// the chosen modifier-only chord (`PushToTalkSettings`, default ⌃⌥).
///
/// - Held = every key of the chord is down and no other modifier is.
/// - Another key (or modifier) during the hold makes it someone else's
///   shortcut: `onCancelled`, and nothing re-triggers until the chord is let go.
/// - Holds shorter than `minimumHold` are taps: `onCancelled`.
/// - The chord can change at any time; the tap stays as it is.
/// - ⇧ added at any point during the hold (when the chord itself doesn't use
///   ⇧) makes it a dictation hold: the words are typed, not sent to the model.
///
/// The tap's run-loop source is on the main run loop, so the callback runs on
/// the main thread.
@MainActor
final class HotkeyMonitor: ObservableObject {
    static let shared = HotkeyMonitor()

    /// What a hold was for, decided when it ends.
    enum Mode: String {
        /// The chord alone: talk to Majoor.
        case assistant
        /// The chord + ⇧ (at any point during the hold): type the words into
        /// the focused text field.
        case dictation
    }

    var onPressed: (() -> Void)?
    /// ⇧ joined the hold: it will end as dictation (fired once per hold).
    var onModeChanged: ((Mode) -> Void)?
    var onReleased: ((Mode) -> Void)?
    /// The hold turned out not to be a voice request: another key joined the
    /// chord (⌃⌥← in a window manager, ⌃⌥K in an editor…) or it was a quick
    /// tap. The recording that `onPressed` started should be thrown away.
    var onCancelled: (() -> Void)?

    /// Holds shorter than this are accidental taps, not requests.
    static let minimumHold: TimeInterval = 0.15

    enum Status: Equatable {
        case starting
        case running
        /// Accessibility isn't granted. Retried every 2 s without prompting.
        case noPermission
        /// Granted, but CGEvent.tapCreate still failed. Retried too.
        case failed
    }

    @Published private(set) var status: Status = .starting
    /// The chord is down right now (and not cancelled).
    @Published private(set) var chordHeld = false

    var shortcut: PushToTalkShortcut = PushToTalkSettings.stored {
        didSet {
            guard shortcut != oldValue else { return }
            // A hold of the old chord in progress ends here, unused.
            if isHeld && !isCancelled { finishCancelled() }
            isHeld = false
            isCancelled = false
            chordHeld = false
        }
    }

    // MARK: Test mode (Settings → "Test")

    enum TestResult: Equatable {
        case waiting
        case holding
        case ok(TimeInterval)
        case tooShort
        case cancelled
    }

    /// Non-nil while testing: holds light the indicator and report here
    /// instead of starting a voice request.
    @Published private(set) var test: TestResult?
    private var testTimeout: DispatchWorkItem?

    func startTest() {
        cancelCapture()
        test = .waiting
        armTestTimeout()
    }

    func endTest() {
        testTimeout?.cancel()
        testTimeout = nil
        test = nil
    }

    /// Test mode ends by itself 30 s after the last result.
    private func armTestTimeout() {
        testTimeout?.cancel()
        let work = DispatchWorkItem { [weak self] in
            MainActor.assumeIsolated {
                guard let self, self.test != .holding else { return }
                self.test = nil
            }
        }
        testTimeout = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 30, execute: work)
    }

    // MARK: Capture mode (Settings → "Record")

    enum CaptureState: Equatable {
        case waiting
        case holding(PhysicalModifiers)
    }

    enum CaptureError: Error, Equatable {
        case notModifier, cancelled, timedOut, tapNotRunning
    }

    /// Non-nil while recording a new chord. Holds don't start voice requests.
    @Published private(set) var capture: CaptureState?
    private var capturePeak: PhysicalModifiers = []
    private var captureDone: ((Result<PushToTalkShortcut, CaptureError>) -> Void)?
    private var captureTimeout: DispatchWorkItem?

    /// Records the next modifier-only chord: the widest set held before
    /// everything is released. Esc or a letter key ends it unrecorded.
    func startCapture(_ done: @escaping (Result<PushToTalkShortcut, CaptureError>) -> Void) {
        endTest()
        cancelCapture()
        guard status == .running else { done(.failure(.tapNotRunning)); return }
        if isHeld && !isCancelled { finishCancelled() }
        isHeld = false
        isCancelled = false
        chordHeld = false
        capturePeak = []
        captureDone = done
        capture = .waiting
        let work = DispatchWorkItem { [weak self] in
            MainActor.assumeIsolated { self?.finishCapture(.failure(.timedOut), stillDown: []) }
        }
        captureTimeout = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 10, execute: work)
    }

    func cancelCapture() {
        guard capture != nil else { return }
        finishCapture(.failure(.cancelled), stillDown: capturePeak)
    }

    private func finishCapture(_ result: Result<PushToTalkShortcut, CaptureError>,
                               stillDown: PhysicalModifiers) {
        guard capture != nil else { return }
        captureTimeout?.cancel()
        captureTimeout = nil
        capture = nil
        capturePeak = []
        // A chord still down from the capture must be let go before it counts.
        isHeld = shortcut.requiredDown(in: stillDown)
        isCancelled = isHeld
        let done = captureDone
        captureDone = nil
        done?(result)
    }

    // MARK: Hold state

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var isHeld = false
    /// Set when another key was pressed during the hold. Stays set until the
    /// chord is released so the rest of that chord can't re-trigger.
    private var isCancelled = false
    /// When the chord went down, in seconds since boot (the events' clock).
    private var pressedAt: TimeInterval = 0
    /// ⇧ was down at some point during this hold.
    private var sawShift = false

    var isRunning: Bool { eventTap != nil }

    /// Start only if Accessibility is already on (no system prompt). Used by
    /// onboarding the moment the permission is granted.
    func startIfTrusted() {
        guard !isRunning, AXIsProcessTrusted() else { return }
        start()
    }

    #if DEBUG
    /// Logs every event the tap sees (debug command `hotkey.trace:on`).
    var trace = false
    #endif
    private var retryTimer: Timer?
    private var promptedOnce = false

    private init() {}

    // MARK: Start / stop

    /// Creates the tap. Asks for Accessibility once; if it isn't granted (or
    /// the tap can't be made) it retries quietly every 2 s, so granting it in
    /// System Settings starts push-to-talk without a relaunch. Never crashes.
    func start() {
        guard eventTap == nil else { return }
        let trusted: Bool
        if promptedOnce {
            trusted = AXIsProcessTrusted()
        } else {
            promptedOnce = true
            let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
            trusted = AXIsProcessTrustedWithOptions([key: true] as CFDictionary)
        }
        guard trusted else {
            if status != .noPermission {
                Log.warn("Accessibility not granted. Push-to-talk won't fire until Majoor is enabled in System Settings → Privacy & Security → Accessibility.")
            }
            status = .noPermission
            scheduleRetry()
            return
        }

        let mask: CGEventMask = (1 << CGEventType.flagsChanged.rawValue)
                              | (1 << CGEventType.keyDown.rawValue)
        let opaqueSelf = Unmanaged.passUnretained(self).toOpaque()

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: mask,
            callback: { _, type, event, refcon in
                guard let refcon else { return Unmanaged.passUnretained(event) }
                // The source is on the main run loop: this is the main thread.
                MainActor.assumeIsolated {
                    let monitor = Unmanaged<HotkeyMonitor>.fromOpaque(refcon).takeUnretainedValue()
                    monitor.handle(type: type, event: event)
                }
                return Unmanaged.passUnretained(event)
            },
            userInfo: opaqueSelf
        ) else {
            if status != .failed { Log.error("Failed to create CGEvent tap even though Accessibility is granted; retrying.") }
            status = .failed
            scheduleRetry()
            return
        }

        retryTimer?.invalidate()
        retryTimer = nil
        eventTap = tap
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        runLoopSource = source
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        status = .running
        Log.info("HotkeyMonitor started. Hold \(shortcut.name) to talk\(dictationAvailable ? ", add Shift to dictate" : "").")
    }

    func stop() {
        retryTimer?.invalidate()
        retryTimer = nil
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
            runLoopSource = nil
        }
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
            eventTap = nil
        }
        status = .starting
    }

    private func scheduleRetry() {
        guard retryTimer == nil else { return }
        retryTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, self.eventTap == nil else { return }
                self.start()
            }
        }
    }

    #if DEBUG
    /// Shows a status without touching the tap (Settings screenshots).
    func debugShowStatus(_ s: Status) { status = s }
    #endif

    static func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    // MARK: Events

    private func handle(type: CGEventType, event: CGEvent) {
        // macOS may disable a tap that takes too long; just re-enable it.
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap { CGEvent.tapEnable(tap: tap, enable: true) }
            return
        }
        // Event time, not processing time: a busy main thread (the recorder
        // starting) must not make a long hold look like a tap.
        let time = TimeInterval(event.timestamp) / 1_000_000_000
        #if DEBUG
        if trace {
            Log.info(String(format: "TAP %@ code=%lld flags=0x%llx t=%.3f",
                            type == .keyDown ? "keyDown" : "flags",
                            event.getIntegerValueField(.keyboardEventKeycode), event.flags.rawValue, time))
        }
        #endif
        if type == .keyDown {
            if capture != nil {
                // Esc backs out; any other key means it isn't modifier-only.
                let code = event.getIntegerValueField(.keyboardEventKeycode)
                finishCapture(.failure(code == 53 ? .cancelled : .notModifier),
                              stillDown: PhysicalModifiers(flags: event.flags))
                return
            }
            otherKeyPressed()
            return
        }
        guard type == .flagsChanged else { return }
        flagsChanged(PhysicalModifiers(flags: event.flags), at: time)
    }

    /// The hold logic, fed the set of modifiers that are down. Internal so
    /// DEBUG builds can drive it without real key presses.
    func flagsChanged(_ down: PhysicalModifiers,
                      at time: TimeInterval = ProcessInfo.processInfo.systemUptime) {
        if capture != nil {
            if down.isEmpty {
                guard !capturePeak.isEmpty else { return }
                finishCapture(.success(.captured(capturePeak)), stillDown: [])
            } else {
                capturePeak.formUnion(down)
                capture = .holding(capturePeak)
            }
            return
        }

        let required = shortcut.requiredDown(in: down)
        // ⇧ means dictation when the chord doesn't use it; any other modifier
        // outside the chord (⌘ joining ⌃⌥…) makes it someone else's shortcut.
        let shiftDown = dictationAvailable && !down.isDisjoint(with: .shift)
        let extras = shortcut.hasExtras(in: dictationAvailable ? down.subtracting(.shift) : down)

        if required && !isHeld {
            isHeld = true
            isCancelled = extras
            pressedAt = time
            sawShift = shiftDown
            guard !extras else { return }
            chordHeld = true
            if test != nil {
                test = .holding
            } else {
                DispatchQueue.main.async { [weak self] in
                    self?.onPressed?()
                    if shiftDown { self?.onModeChanged?(.dictation) }
                }
            }
        } else if required && isHeld && extras && !isCancelled {
            finishCancelled()
        } else if required && isHeld && shiftDown && !sawShift && !isCancelled {
            sawShift = true
            if test == nil {
                DispatchQueue.main.async { [weak self] in self?.onModeChanged?(.dictation) }
            }
        } else if !required && isHeld {
            isHeld = false
            chordHeld = false
            let mode: Mode = sawShift ? .dictation : .assistant
            sawShift = false
            if isCancelled {
                isCancelled = false
                return
            }
            let held = time - pressedAt
            if held < Self.minimumHold {
                Log.info("Hotkey tap too short; ignored.")
                if test != nil {
                    test = .tooShort
                    armTestTimeout()
                } else {
                    DispatchQueue.main.async { [weak self] in self?.onCancelled?() }
                }
                return
            }
            if test != nil {
                test = .ok(held)
                armTestTimeout()
            } else {
                DispatchQueue.main.async { [weak self] in self?.onReleased?(mode) }
            }
        }
    }

    /// ⇧ is free for dictation only when the chord doesn't use it.
    var dictationAvailable: Bool { shortcut.allowed.isDisjoint(with: .shift) }

    /// A non-modifier key went down: during a hold, the chord is someone
    /// else's shortcut (⌃⌥←, ⌘C with Right ⌘…).
    func otherKeyPressed() {
        guard isHeld && !isCancelled else { return }
        Log.info("Hotkey cancelled: another key was pressed during the hold.")
        finishCancelled()
    }

    private func finishCancelled() {
        isCancelled = true
        chordHeld = false
        if test != nil {
            test = .cancelled
            armTestTimeout()
        } else {
            DispatchQueue.main.async { [weak self] in self?.onCancelled?() }
        }
    }
}
