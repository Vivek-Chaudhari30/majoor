import Foundation

/// Runs a short helper process off the calling thread, with a timeout.
/// Output is drained while the process runs, so a chatty helper can't block
/// on a full pipe.
enum ProcessRunner {
    struct Output: Sendable {
        let status: Int32
        let stdout: String
        let stderr: String
        let timedOut: Bool
        var ok: Bool { !timedOut && status == 0 }
    }

    private final class Buffer: @unchecked Sendable {
        private let lock = NSLock()
        private var data = Data()
        func append(_ d: Data) { lock.lock(); data.append(d); lock.unlock() }
        var string: String {
            lock.lock(); defer { lock.unlock() }
            return String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        }
    }

    /// Returns nil when the executable couldn't be started.
    static func run(_ path: String, _ args: [String], timeout: TimeInterval = 10) async -> Output? {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: path)
        task.arguments = args
        let out = Pipe(), err = Pipe()
        task.standardOutput = out
        task.standardError = err
        task.standardInput = FileHandle.nullDevice
        let outBuf = Buffer(), errBuf = Buffer()
        out.fileHandleForReading.readabilityHandler = { h in outBuf.append(h.availableData) }
        err.fileHandleForReading.readabilityHandler = { h in errBuf.append(h.availableData) }

        return await withCheckedContinuation { (cont: CheckedContinuation<Output?, Never>) in
            let lock = NSLock()
            var finished = false
            var timedOut = false
            func finish(_ value: Output?) {
                lock.lock()
                guard !finished else { lock.unlock(); return }
                finished = true
                lock.unlock()
                cont.resume(returning: value)
            }
            task.terminationHandler = { p in
                out.fileHandleForReading.readabilityHandler = nil
                err.fileHandleForReading.readabilityHandler = nil
                outBuf.append(out.fileHandleForReading.readDataToEndOfFile())
                errBuf.append(err.fileHandleForReading.readDataToEndOfFile())
                lock.lock(); let late = timedOut; lock.unlock()
                finish(Output(status: p.terminationStatus, stdout: outBuf.string,
                              stderr: errBuf.string, timedOut: late))
            }
            do {
                try task.run()
            } catch {
                Log.error("\(path) failed to start: \(error.localizedDescription)")
                out.fileHandleForReading.readabilityHandler = nil
                err.fileHandleForReading.readabilityHandler = nil
                finish(nil)
                return
            }
            DispatchQueue.global().asyncAfter(deadline: .now() + timeout) {
                guard task.isRunning else { return }
                lock.lock(); timedOut = true; lock.unlock()
                Log.warn("\(path) timed out after \(Int(timeout)) s; stopping it.")
                task.terminate()
            }
        }
    }

    /// Run an AppleScript and return its result text, or nil on failure.
    static func osascript(_ script: String, timeout: TimeInterval = 10) async -> Output? {
        await run("/usr/bin/osascript", ["-e", script], timeout: timeout)
    }
}
