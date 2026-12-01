import Darwin
import Foundation

/// Unix-domain socket the agent hooks talk to (`~/.majoor/agent.sock`).
///
/// Protocol: the hook script connects, writes one JSON line (the event, see
/// `AgentHookInstaller.writeScript`) and half-closes. For most events Majoor
/// just closes the connection. For a request it can answer (a Claude Code
/// permission prompt or question) it keeps the connection open and later
/// writes the hook's decision JSON, or nothing, and closes. Whatever Majoor
/// writes is what the hook prints to the agent, so "close without writing"
/// means "no decision": the agent's own prompt stays in charge.
///
/// Accepting and reading happen on a private queue, so a busy main thread
/// never stalls a hook; parsed events are handed to the main actor.
final class AgentBridge: @unchecked Sendable {
    /// One open hook connection waiting for an answer.
    final class Connection: @unchecked Sendable {
        fileprivate let fd: Int32
        /// PID of the hook process (the script `exec`s into nc, so this is
        /// the process holding the socket). 0 if unknown.
        let pid: Int32
        private var closed = false
        private let lock = NSLock()

        fileprivate init(fd: Int32, pid: Int32) {
            self.fd = fd
            self.pid = pid
        }

        /// Writes `data` (if any) plus a newline, then closes. Safe to call twice.
        func reply(_ data: Data?) {
            lock.lock(); defer { lock.unlock() }
            guard !closed else { return }
            closed = true
            if var data, !data.isEmpty {
                data.append(0x0A)
                data.withUnsafeBytes { buf in
                    var off = 0
                    while off < buf.count {
                        let n = Darwin.write(fd, buf.baseAddress! + off, buf.count - off)
                        if n <= 0 { break }
                        off += n
                    }
                }
            }
            Darwin.close(fd)
        }

        /// The hook process is gone (killed by the agent, timed out, Ctrl-C).
        var isHookGone: Bool {
            guard pid > 0 else { return false }
            return Darwin.kill(pid, 0) != 0 && errno == ESRCH
        }
    }

    typealias Handler = @MainActor (_ event: [String: Any], _ connection: Connection) -> Void

    let path: String
    private let queue = DispatchQueue(label: "majoor.agent-bridge")
    private var listenFD: Int32 = -1
    private var acceptSource: DispatchSourceRead?
    private let handler: Handler

    init(path: String, handler: @escaping Handler) {
        self.path = path
        self.handler = handler
    }

    /// Binds the socket (replacing a stale one) and starts accepting.
    func start() -> Bool {
        stop()
        Darwin.unlink(path)
        let fd = socket(AF_UNIX, SOCK_STREAM, 0)
        guard fd >= 0 else { return false }
        var addr = sockaddr_un()
        addr.sun_family = sa_family_t(AF_UNIX)
        let bytes = Array(path.utf8)
        guard bytes.count < MemoryLayout.size(ofValue: addr.sun_path) else {
            Darwin.close(fd)
            Log.error("Agent bridge: socket path too long: \(path)")
            return false
        }
        withUnsafeMutableBytes(of: &addr.sun_path) { raw in
            raw.copyBytes(from: bytes)
            raw[bytes.count] = 0
        }
        let len = socklen_t(MemoryLayout<sockaddr_un>.size)
        // Only this user may connect: create it 0600 from the start.
        let oldMask = umask(0o177)
        let bound = withUnsafePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { bind(fd, $0, len) }
        }
        umask(oldMask)
        guard bound == 0, listen(fd, 32) == 0 else {
            Log.error("Agent bridge: couldn't listen on \(path): \(String(cString: strerror(errno)))")
            Darwin.close(fd)
            return false
        }
        _ = fcntl(fd, F_SETFL, fcntl(fd, F_GETFL) | O_NONBLOCK)
        listenFD = fd
        let src = DispatchSource.makeReadSource(fileDescriptor: fd, queue: queue)
        src.setEventHandler { [weak self] in self?.acceptAll() }
        src.setCancelHandler { Darwin.close(fd) }
        src.resume()
        acceptSource = src
        return true
    }

    func stop() {
        acceptSource?.cancel()
        acceptSource = nil
        if listenFD >= 0 { Darwin.unlink(path) }
        listenFD = -1
    }

    private func acceptAll() {
        while true {
            let client = accept(listenFD, nil, nil)
            if client < 0 { return }
            // Reading is blocking on the private queue, bounded by a short
            // receive timeout so a misbehaving client can't wedge the bridge.
            var tv = timeval(tv_sec: 2, tv_usec: 0)
            setsockopt(client, SOL_SOCKET, SO_RCVTIMEO, &tv, socklen_t(MemoryLayout<timeval>.size))
            var nosig: Int32 = 1
            setsockopt(client, SOL_SOCKET, SO_NOSIGPIPE, &nosig, socklen_t(MemoryLayout<Int32>.size))
            // Only our own user's processes (the socket is 0600 anyway).
            var uid: uid_t = 0, gid: gid_t = 0
            if getpeereid(client, &uid, &gid) != 0 || uid != getuid() {
                Darwin.close(client)
                continue
            }
            readEvent(client)
        }
    }

    /// Hook events are small, but a permission request carries the tool
    /// input (a whole file for Write). Cap it well above that.
    private static let maxEventBytes = 8 << 20

    private func readEvent(_ fd: Int32) {
        var data = Data()
        var buf = [UInt8](repeating: 0, count: 64 * 1024)
        while data.count < Self.maxEventBytes {
            let n = Darwin.read(fd, &buf, buf.count)
            if n <= 0 { break }
            data.append(buf, count: n)
            if buf[n - 1] == 0x0A { break }
        }
        guard let obj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else {
            Darwin.close(fd)
            return
        }
        let pid = (obj["pid"] as? NSNumber)?.int32Value ?? Int32((obj["pid"] as? String) ?? "") ?? 0
        let connection = Connection(fd: fd, pid: pid)
        let handler = self.handler
        DispatchQueue.main.async {
            MainActor.assumeIsolated { handler(obj, connection) }
        }
    }
}
