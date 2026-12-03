import AppKit
import CoreGraphics
import CoreWLAN

/// `mac_control` (issue #14): volume, brightness, Wi-Fi, quit / hide apps,
/// screenshot, plus the old `system_command` actions (dark mode, lock,
/// empty trash, sleep). `empty_trash` and `sleep` stay behind
/// `RiskyCommandGate` (a spoken "yes").
enum MacControl {
    static let actions: Set<String> = [
        "volume_set", "volume_up", "volume_down", "mute", "unmute",
        "brightness_up", "brightness_down", "wifi_on", "wifi_off",
        "quit_app", "hide_app", "hide_others", "screenshot",
        "toggle_dark_mode", "lock", "empty_trash", "sleep"
    ]

    static func execute(_ args: [String: Any]) async -> ToolResult {
        let action = (args["action"] as? String ?? args["command"] as? String ?? "")
        guard actions.contains(action) else {
            return ToolResult(ok: false, summary: "mac_control got an unknown action: \(action)")
        }
        if let held = RiskyCommandGate.hold(action) { return held }
        let value = (args["value"] as? NSNumber)?.doubleValue
        let app = (args["app"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        return await run(action, value: value, app: (app?.isEmpty ?? true) ? nil : app)
    }

    /// Run an action without the risky-command check (it was confirmed).
    static func run(_ action: String, value: Double? = nil, app: String? = nil) async -> ToolResult {
        switch action {
        case "volume_set":
            guard let value else { return ToolResult(ok: false, summary: "volume_set needs a level from 0 to 100.") }
            return await setVolume(to: value)
        case "volume_up":   return await stepVolume(by: abs(value ?? 10))
        case "volume_down": return await stepVolume(by: -abs(value ?? 10))
        case "mute":
            return await script("set volume with output muted", done: "Muted the volume.", spoken: "Muted.")
        case "unmute":
            return await script("set volume without output muted", done: "Unmuted the volume.", spoken: "Unmuted.")
        case "brightness_up":   return await Brightness.step(up: true)
        case "brightness_down": return await Brightness.step(up: false)
        case "wifi_on":  return wifi(on: true)
        case "wifi_off": return wifi(on: false)
        case "quit_app": return await MainActor.run { quit(app) }
        case "hide_app": return await MainActor.run { hide(app) }
        case "hide_others": return await MainActor.run { hideOthers() }
        case "screenshot": return await screenshot()
        case "toggle_dark_mode":
            return await script("tell application \"System Events\" to tell appearance preferences to set dark mode to not dark mode",
                                done: "Toggled dark mode.", spoken: "Done.", automation: true)
        case "lock":
            // Ctrl+Cmd+Q is the lock shortcut on modern macOS.
            return await script("tell application \"System Events\" to keystroke \"q\" using {control down, command down}",
                                done: "Locked the screen.", spoken: "Locking.", automation: true)
        case "empty_trash":
            return await script("tell application \"Finder\" to empty trash", done: "Emptied the trash.", automation: true)
        case "sleep":
            return await script("tell application \"System Events\" to sleep", done: "Putting the Mac to sleep.", automation: true)
        default:
            return ToolResult(ok: false, summary: "mac_control got an unknown action: \(action)")
        }
    }

    // MARK: - AppleScript

    private static func script(_ source: String, done: String, spoken: String? = nil,
                               automation: Bool = false) async -> ToolResult {
        guard let out = await ProcessRunner.osascript(source), out.ok else {
            let hint = automation ? " Majoor may need Automation permission in System Settings → Privacy & Security → Automation." : ""
            return ToolResult(ok: false, summary: "That didn't work.\(hint)")
        }
        return ToolResult(ok: true, summary: done, spoken: spoken)
    }

    // MARK: - Volume

    private static func setVolume(to level: Double) async -> ToolResult {
        let v = Int(min(max(level, 0), 100).rounded())
        guard let out = await ProcessRunner.osascript(
            "set volume output volume \(v)\nset volume without output muted\noutput volume of (get volume settings)"),
              out.ok else {
            return ToolResult(ok: false, summary: "Couldn't change the volume.")
        }
        let now = Int(out.stdout) ?? v
        return ToolResult(ok: true, summary: "Volume set to \(now) percent.", spoken: "Volume \(now).")
    }

    private static func stepVolume(by delta: Double) async -> ToolResult {
        let d = Int(delta.rounded())
        guard let out = await ProcessRunner.osascript("""
            set v to output volume of (get volume settings)
            set n to v + (\(d))
            if n < 0 then set n to 0
            if n > 100 then set n to 100
            set volume output volume n
            if n > 0 then set volume without output muted
            output volume of (get volume settings)
            """), out.ok else {
            return ToolResult(ok: false, summary: "Couldn't change the volume.")
        }
        guard let now = Int(out.stdout) else {
            // "missing value": the output device has no volume control (HDMI, some interfaces).
            return ToolResult(ok: false, summary: "The current sound output has no volume control Majoor can change.")
        }
        return ToolResult(ok: true, summary: "Volume is now \(now) percent.", spoken: "Volume \(now).")
    }

    // MARK: - Wi-Fi

    private static func wifi(on: Bool) -> ToolResult {
        guard let iface = CWWiFiClient.shared().interface() else {
            return ToolResult(ok: false, summary: "This Mac has no Wi-Fi interface.")
        }
        if iface.powerOn() == on {
            return ToolResult(ok: true, summary: "Wi-Fi was already \(on ? "on" : "off").",
                              spoken: "Wi-Fi is already \(on ? "on" : "off").")
        }
        do {
            try iface.setPower(on)
        } catch {
            Log.error("Wi-Fi power \(on): \(error.localizedDescription)")
            return ToolResult(ok: false, summary: "Couldn't turn Wi-Fi \(on ? "on" : "off"): \(error.localizedDescription)")
        }
        // Spoken from here (no second model call): with Wi-Fi off there is
        // no network for one, and turning it on takes a few seconds.
        return ToolResult(ok: true, summary: "Turned Wi-Fi \(on ? "on" : "off").",
                          spoken: "Wi-Fi \(on ? "on" : "off").")
    }

    // MARK: - Apps

    /// The running app the user named, or the frontmost app when nil.
    @MainActor
    static func runningApp(named spoken: String?) -> NSRunningApplication? {
        let apps = NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular }
        guard let spoken else { return NSWorkspace.shared.frontmostApplication }
        var wanted = spoken
        if case .app(let canonical) = AppCatalog.resolve(spokenName: spoken) { wanted = canonical }
        let names = apps.compactMap(\.localizedName)
        for candidate in [wanted, spoken] {
            if let hit = apps.first(where: { $0.localizedName?.caseInsensitiveCompare(candidate) == .orderedSame }) {
                return hit
            }
            if let name = AppCatalog.closestInstalledApp(to: candidate, in: names),
               let hit = apps.first(where: { $0.localizedName == name }) {
                return hit
            }
        }
        return nil
    }

    @MainActor
    private static func quit(_ spoken: String?) -> ToolResult {
        guard let spoken else {
            return ToolResult(ok: false, summary: "quit_app needs an app name. Ask which app to quit.")
        }
        guard let app = runningApp(named: spoken), let name = app.localizedName else {
            return ToolResult(ok: true, summary: "\(spoken) isn't running, so nothing was quit.", spoken: "\(spoken) isn't open.")
        }
        if app.processIdentifier == ProcessInfo.processInfo.processIdentifier {
            return ToolResult(ok: false, summary: "Majoor can't quit itself by voice. Use Quit in the notch's Home tab.")
        }
        // terminate(), never forceTerminate(): the app can still ask to save.
        guard app.terminate() else {
            return ToolResult(ok: false, summary: "\(name) didn't accept the request to quit.")
        }
        return ToolResult(ok: true, summary: "Asked \(name) to quit.", spoken: "Quitting \(name).")
    }

    @MainActor
    private static func hide(_ spoken: String?) -> ToolResult {
        guard let app = runningApp(named: spoken), let name = app.localizedName else {
            let who = spoken ?? "That app"
            return ToolResult(ok: true, summary: "\(who) isn't running, so nothing was hidden.", spoken: "\(who) isn't open.")
        }
        guard app.hide() else {
            return ToolResult(ok: false, summary: "\(name) couldn't be hidden.")
        }
        return ToolResult(ok: true, summary: "Hid \(name).", spoken: "Hid \(name).")
    }

    /// Hide every app except the frontmost one. (NSWorkspace's
    /// hideOtherApplications would hide the user's app too, since it keeps
    /// only the caller, Majoor, visible.)
    @MainActor
    private static func hideOthers() -> ToolResult {
        let front = NSWorkspace.shared.frontmostApplication
        let me = ProcessInfo.processInfo.processIdentifier
        let others = NSWorkspace.shared.runningApplications.filter {
            $0.activationPolicy == .regular && !$0.isHidden
                && $0.processIdentifier != me && $0.processIdentifier != front?.processIdentifier
        }
        let hidden = others.filter { $0.hide() }.count
        let keep = front?.localizedName ?? "the current app"
        return ToolResult(ok: true, summary: "Hid \(hidden) other app\(hidden == 1 ? "" : "s"); \(keep) stays visible.",
                          spoken: hidden == 0 ? "Nothing else was open." : "Done, just \(keep) now.")
    }

    // MARK: - Screenshot

    /// With Screen Recording permission, `screencapture -x` saves to the
    /// user's screenshot folder and the file goes on the Shelf. Without it,
    /// press ⌘⇧3 so macOS takes it the usual way (no new permission).
    private static func screenshot() async -> ToolResult {
        guard CGPreflightScreenCaptureAccess() else {
            return pressScreenshotShortcut()
        }
        let folder = screenshotFolder()
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd 'at' HH.mm.ss"
        let url = folder.appendingPathComponent("Screenshot \(f.string(from: Date())).png")
        guard let out = await ProcessRunner.run("/usr/sbin/screencapture", ["-x", url.path], timeout: 15),
              out.ok, FileManager.default.fileExists(atPath: url.path) else {
            return pressScreenshotShortcut()
        }
        await MainActor.run { ShelfStore.shared.add(fileURL: url) }
        return ToolResult(ok: true, summary: "Saved a screenshot to \(folder.lastPathComponent) and put it on the shelf.",
                          spoken: "Screenshot saved. It's on the shelf.")
    }

    private static func screenshotFolder() -> URL {
        let fm = FileManager.default
        if let path = UserDefaults(suiteName: "com.apple.screencapture")?.string(forKey: "location") {
            let url = URL(fileURLWithPath: (path as NSString).expandingTildeInPath, isDirectory: true)
            var isDir: ObjCBool = false
            if fm.fileExists(atPath: url.path, isDirectory: &isDir), isDir.boolValue { return url }
        }
        return fm.urls(for: .desktopDirectory, in: .userDomainMask).first ?? fm.homeDirectoryForCurrentUser
    }

    private static func pressScreenshotShortcut() -> ToolResult {
        let src = CGEventSource(stateID: .hidSystemState)
        let key: CGKeyCode = 20   // "3"
        guard let down = CGEvent(keyboardEventSource: src, virtualKey: key, keyDown: true),
              let up = CGEvent(keyboardEventSource: src, virtualKey: key, keyDown: false) else {
            return ToolResult(ok: false, summary: "Couldn't take a screenshot.")
        }
        down.flags = [.maskCommand, .maskShift]
        up.flags = [.maskCommand, .maskShift]
        down.post(tap: .cghidEventTap)
        up.post(tap: .cghidEventTap)
        return ToolResult(ok: true, summary: "Pressed Command-Shift-3, so macOS took a screenshot and saved it where screenshots usually go.",
                          spoken: "Screenshot taken.")
    }
}

// MARK: - Brightness

/// Built-in display brightness through DisplayServices (private, loaded at
/// run time so a missing symbol can't crash), falling back to the
/// brightness keys, which also work for displays macOS controls itself.
enum Brightness {
    private typealias GetFn = @convention(c) (CGDirectDisplayID, UnsafeMutablePointer<Float>) -> Int32
    private typealias SetFn = @convention(c) (CGDirectDisplayID, Float) -> Int32

    private static let handle = dlopen("/System/Library/PrivateFrameworks/DisplayServices.framework/DisplayServices", RTLD_LAZY)
    private static let getFn: GetFn? = handle.flatMap { dlsym($0, "DisplayServicesGetBrightness") }
        .map { unsafeBitCast($0, to: GetFn.self) }
    private static let setFn: SetFn? = handle.flatMap { dlsym($0, "DisplayServicesSetBrightness") }
        .map { unsafeBitCast($0, to: SetFn.self) }

    static let stepSize: Float = 0.125

    static func step(up: Bool) async -> ToolResult {
        let display = CGMainDisplayID()
        var level: Float = 0
        if let getFn, let setFn, getFn(display, &level) == 0 {
            let target = min(max(level + (up ? stepSize : -stepSize), 0), 1)
            if setFn(display, target) == 0 {
                let pct = Int((target * 100).rounded())
                return ToolResult(ok: true, summary: "Brightness set to \(pct) percent.",
                                  spoken: "Brightness \(up ? "up" : "down").")
            }
        }
        // Two key presses ≈ one DisplayServices step.
        for _ in 0..<2 { pressKey(up ? 2 : 3) }   // NX_KEYTYPE_BRIGHTNESS_UP / _DOWN
        return ToolResult(ok: true, summary: "Pressed the brightness \(up ? "up" : "down") key. It may not affect external displays.",
                          spoken: "Brightness \(up ? "up" : "down").")
    }

    /// Post a system-defined media key event (key down, then key up).
    private static func pressKey(_ keyType: Int32) {
        for down in [true, false] {
            let flags = NSEvent.ModifierFlags(rawValue: down ? 0xa00 : 0xb00)
            let data1 = Int((keyType << 16) | ((down ? 0xa : 0xb) << 8))
            let event = NSEvent.otherEvent(with: .systemDefined, location: .zero, modifierFlags: flags,
                                           timestamp: 0, windowNumber: 0, context: nil,
                                           subtype: 8, data1: data1, data2: -1)
            event?.cgEvent?.post(tap: .cghidEventTap)
        }
    }
}
