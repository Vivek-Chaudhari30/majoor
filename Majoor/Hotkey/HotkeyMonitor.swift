import AppKit
import CoreGraphics

final class HotkeyMonitor {
    /// What a hold was for, decided when it ends.
    enum Mode: String {
        /// ⌃⌥: talk to Majoor.
        case assistant
        /// ⌃⌥⇧ (⇧ at any point during the hold): type the words into the
        /// focused text field.
        case dictation
    }

    var onPressed: (() -> Void)?
    var onReleased: ((Mode) -> Void)?
    /// ⇧ joined the hold, so it is now a dictation (for the notch's cue).
    var onModeChanged: ((Mode) -> Void)?
    /// The hold turned out not to be a voice request: another key joined the
    /// chord (⌃⌥← in a window manager, ⌃⌥K in an editor…) or it was a quick
    /// tap. The recording that `onPressed` started should be thrown away.
    var onCancelled: (() -> Void)?

    /// Holds shorter than this are accidental taps, not requests.
    static let minimumHold: TimeInterval = 0.15

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var isHeld = false
    /// Set when another key was pressed during the hold. Stays set until both
    /// modifiers are released so the rest of that chord can't re-trigger.
    private var isCancelled = false
    private var pressedAt = Date.distantPast
    private var sawShift = false

    var isRunning: Bool { eventTap != nil }

    /// Start only if Accessibility is already on (no system prompt).
    func startIfTrusted() {
        guard !isRunning, AXIsProcessTrusted() else { return }
        start()
    }

    func start() {
        guard !isRunning else { return }
        guard ensureAccessibilityPermission() else {
            Log.warn("Accessibility not granted. Hotkey will not fire. Enable Majoor in System Settings → Privacy & Security → Accessibility, then quit and relaunch.")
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
                let monitor = Unmanaged<HotkeyMonitor>.fromOpaque(refcon).takeUnretainedValue()
                monitor.handle(type: type, event: event)
                return Unmanaged.passUnretained(event)
            },
            userInfo: opaqueSelf
        ) else {
            Log.error("Failed to create CGEvent tap. Accessibility permission likely missing.")
            return
        }

        self.eventTap = tap
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        self.runLoopSource = source
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        Log.info("HotkeyMonitor started. Hold Ctrl+Option to talk, Ctrl+Option+Shift to dictate.")
    }

    func stop() {
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
            runLoopSource = nil
        }
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
            eventTap = nil
        }
    }

    private func handle(type: CGEventType, event: CGEvent) {
        // macOS may disable a tap that takes too long; just re-enable it.
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return
        }
        if type == .keyDown {
            // Any real key while ⌃⌥ is held means this is someone else's shortcut.
            if isHeld && !isCancelled {
                isCancelled = true
                Log.info("Hotkey cancelled: another key was pressed during the hold.")
                DispatchQueue.main.async { [weak self] in self?.onCancelled?() }
            }
            return
        }
        guard type == .flagsChanged else { return }

        let flags = event.flags
        let hasBoth = flags.contains(.maskControl) && flags.contains(.maskAlternate)
        // ⌘ joining the chord makes it someone else's shortcut. ⇧ means
        // dictation; a ⌃⌥⇧ shortcut in another app still cancels on its key.
        let hasOthers = flags.contains(.maskCommand)
        let hasShift = flags.contains(.maskShift)

        if hasBoth && !isHeld {
            isHeld = true
            isCancelled = hasOthers
            sawShift = hasShift
            pressedAt = Date()
            guard !hasOthers else { return }
            DispatchQueue.main.async { [weak self] in
                self?.onPressed?()
                if hasShift { self?.onModeChanged?(.dictation) }
            }
        } else if hasBoth && isHeld && hasOthers && !isCancelled {
            isCancelled = true
            DispatchQueue.main.async { [weak self] in self?.onCancelled?() }
        } else if hasBoth && isHeld && hasShift && !sawShift && !isCancelled {
            sawShift = true
            DispatchQueue.main.async { [weak self] in self?.onModeChanged?(.dictation) }
        } else if !hasBoth && isHeld {
            isHeld = false
            let mode: Mode = sawShift ? .dictation : .assistant
            sawShift = false
            if isCancelled {
                isCancelled = false
                return
            }
            if Date().timeIntervalSince(pressedAt) < Self.minimumHold {
                Log.info("Hotkey tap too short; ignored.")
                DispatchQueue.main.async { [weak self] in self?.onCancelled?() }
                return
            }
            DispatchQueue.main.async { [weak self] in self?.onReleased?(mode) }
        }
    }

    private func ensureAccessibilityPermission() -> Bool {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        let opts = [key: true] as CFDictionary
        return AXIsProcessTrustedWithOptions(opts)
    }
}
