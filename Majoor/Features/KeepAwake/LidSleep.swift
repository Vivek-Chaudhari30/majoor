import Foundation

/// Keeps the Mac awake with the lid closed — the same trick Amphetamine's
/// "closed-display mode" uses: `pmset -a disablesleep 1`.
///
/// macOS ignores power assertions when the lid shuts, so this has to flip a
/// system-wide setting, which needs admin rights. To keep it to ONE password
/// prompt and make it impossible to leave the Mac stuck awake, `enable()`
/// runs a single admin command that sets the flag and starts a tiny root
/// watcher. The watcher restores normal lid sleep as soon as any of these
/// happens:
///   • Majoor creates `stopFile` (Keep Awake stopped / box unticked) — no password needed
///   • Majoor's process exits or crashes
///   • the Mac is on battery at 10% or less
enum LidSleep {
    /// Root only checks whether this exists; the worst anyone can do by
    /// creating it is turn lid sleep back on.
    static let stopFile = "/private/tmp/majoor-lid-\(getuid()).stop"

    private static let restoredByMajoorKey = "keepAwake.lidSleepDisabledByMajoor"

    /// Asks for the admin password, disables lid sleep and starts the watcher.
    /// Returns false if the user cancelled or the command failed.
    static func enable() async -> Bool {
        try? FileManager.default.removeItem(atPath: stopFile)
        let pid = ProcessInfo.processInfo.processIdentifier
        // No double quotes or backslashes in here: it is embedded in an
        // AppleScript string literal, and the loop in a single-quoted sh -c.
        let loop = [
            "while /bin/kill -0 \(pid) 2>/dev/null && [ ! -e \(stopFile) ]; do",
            "B=$(/usr/bin/pmset -g batt | /usr/bin/grep -Eo [0-9]+% | /usr/bin/head -1 | /usr/bin/tr -d %);",
            "if /usr/bin/pmset -g batt | /usr/bin/grep -q discharging && [ ${B:-100} -le 10 ]; then break; fi;",
            "/bin/sleep 5;",
            "done;",
            "/usr/bin/pmset -a disablesleep 0;",
            "/bin/rm -f \(stopFile)",
        ].joined(separator: " ")
        let command = "/usr/bin/pmset -a disablesleep 1 && /usr/bin/nohup /bin/sh -c '\(loop)' >/dev/null 2>&1 &"
        let ok = await runAdmin(command, prompt: "Majoor needs your password to keep your Mac awake with the lid closed.")
        if ok { UserDefaults.standard.set(true, forKey: restoredByMajoorKey) }
        return ok
    }

    /// Asks the root watcher to restore normal lid sleep (no password).
    /// This only works while the watcher is alive, so callers should check
    /// `isSleepDisabled()` afterwards and fall back to `forceRestore()`.
    static func disable() {
        FileManager.default.createFile(atPath: stopFile, contents: nil)
    }

    /// The watcher has done its job: forget that Majoor changed the setting.
    static func markRestored() {
        UserDefaults.standard.set(false, forKey: restoredByMajoorKey)
        try? FileManager.default.removeItem(atPath: stopFile)
    }

    /// Turns lid sleep back on directly (asks for the admin password).
    /// Used when the watcher is gone, e.g. after a restart or a crash.
    static func forceRestore() async -> Bool {
        let ok = await runAdmin("/usr/bin/pmset -a disablesleep 0",
                                prompt: "Majoor needs your password to turn normal sleep back on when the lid closes.")
        if ok { markRestored() }
        return ok
    }

    /// True if lid sleep is currently disabled system-wide.
    static func isSleepDisabled() async -> Bool {
        await Task.detached {
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
            p.arguments = ["-g"]
            let out = Pipe()
            p.standardOutput = out
            p.standardError = FileHandle.nullDevice
            do { try p.run() } catch { return false }
            let data = out.fileHandleForReading.readDataToEndOfFile()
            p.waitUntilExit()
            let text = String(decoding: data, as: UTF8.self)
            return text.split(separator: "\n").contains { line in
                let parts = line.split(whereSeparator: { $0 == " " || $0 == "\t" })
                return parts.first == "SleepDisabled" && parts.last == "1"
            }
        }.value
    }

    /// Called at launch. If Majoor turned lid sleep off and the watcher is
    /// gone (e.g. the Mac rebooted, since the setting survives restarts),
    /// turn it back on.
    static func recoverIfNeeded() async {
        guard UserDefaults.standard.bool(forKey: restoredByMajoorKey) else { return }
        guard await isSleepDisabled() else {
            UserDefaults.standard.set(false, forKey: restoredByMajoorKey)
            return
        }
        Log.warn("LidSleep: lid sleep was left disabled by a previous session, restoring")
        _ = await forceRestore()
    }

    private static func runAdmin(_ command: String, prompt: String) async -> Bool {
        let script = "do shell script \"\(command)\" with prompt \"\(prompt)\" with administrator privileges"
        return await Task.detached {
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
            p.arguments = ["-e", script]
            p.standardOutput = FileHandle.nullDevice
            let err = Pipe()
            p.standardError = err
            do { try p.run() } catch {
                Log.error("LidSleep: could not run osascript: \(error)")
                return false
            }
            let errData = err.fileHandleForReading.readDataToEndOfFile()
            p.waitUntilExit()
            if p.terminationStatus != 0 {
                Log.warn("LidSleep: admin command failed: \(String(decoding: errData, as: UTF8.self))")
                return false
            }
            return true
        }.value
    }
}
