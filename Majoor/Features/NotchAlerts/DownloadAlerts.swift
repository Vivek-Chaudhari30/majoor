import AppKit

/// "Download finished": watches ~/Downloads with a DispatchSource (vnode
/// write events on the folder: a file appears or is renamed). Browsers write
/// to a temp name (`.crdownload`, `.download`, `.part`, …) and rename it when
/// done, so the final name appearing is the "finished" signal. Only files
/// that carry a download marker (quarantine or "where from" attribute) count,
/// so files you move or save there yourself don't alert.
@MainActor
final class DownloadAlerts {
    static let shared = DownloadAlerts()

    static let tempExtensions: Set<String> = ["crdownload", "download", "part", "partial", "tmp",
                                             "opdownload", "filepart", "aria2", "!ut", "!qb"]

    private var source: DispatchSourceFileSystemObject?
    private var known: Set<String> = []
    private var rescanWork: DispatchWorkItem?
    private var pending: Set<String> = []
    private let folder = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0]

    private init() {}

    func start() {
        NotchAlertSettings.shared.onChange.append { DownloadAlerts.shared.applySetting() }
        applySetting()
    }

    private func applySetting() {
        let on = NotchAlertSettings.shared.isEnabled(.download)
        if on, source == nil { watch() } else if !on, source != nil { unwatch() }
    }

    private var opening = false

    /// Opening ~/Downloads the first time shows macOS's folder-access
    /// prompt, which blocks the calling thread: do it off the main thread.
    private func watch() {
        guard !opening else { return }
        opening = true
        let path = folder.path
        DispatchQueue.global(qos: .utility).async {
            let fd = open(path, O_EVTONLY)
            let err = errno
            let names = fd >= 0 ? ((try? FileManager.default.contentsOfDirectory(atPath: path)) ?? []) : []
            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    let me = DownloadAlerts.shared
                    me.opening = false
                    guard fd >= 0 else {
                        Log.warn("Download alerts: can't watch ~/Downloads (\(err))")
                        return
                    }
                    guard NotchAlertSettings.shared.isEnabled(.download), me.source == nil else { close(fd); return }
                    me.known = Set(names.filter { !$0.hasPrefix(".") })
                    me.attach(fd)
                }
            }
        }
    }

    private func attach(_ fd: Int32) {
        let src = DispatchSource.makeFileSystemObjectSource(fileDescriptor: fd,
                                                            eventMask: [.write, .rename, .delete],
                                                            queue: .main)
        src.setEventHandler { [weak self] in
            MainActor.assumeIsolated {
                guard let self, let src = self.source else { return }
                if src.data.contains(.delete) || src.data.contains(.rename) {
                    // The folder itself moved or was replaced: watch the new one.
                    self.unwatch()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        MainActor.assumeIsolated { self.applySetting() }
                    }
                    return
                }
                self.scheduleRescan()
            }
        }
        src.setCancelHandler { close(fd) }
        src.resume()
        source = src
        Log.info("Download alerts: watching ~/Downloads (\(known.count) items)")
    }

    private func unwatch() {
        source?.cancel()
        source = nil
        rescanWork?.cancel()
    }

    private func scheduleRescan() {
        rescanWork?.cancel()
        let work = DispatchWorkItem { MainActor.assumeIsolated { DownloadAlerts.shared.rescan() } }
        rescanWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: work)
    }

    private func listing() -> [String] {
        (try? FileManager.default.contentsOfDirectory(atPath: folder.path))?
            .filter { !$0.hasPrefix(".") } ?? []
    }

    private func rescan() {
        let now = Set(listing())
        let added = now.subtracting(known)
        known = now
        for name in added where !Self.isTemp(name) && !pending.contains(name) {
            pending.insert(name)
            settle(folder.appendingPathComponent(name), lastSize: -1, tries: 0)
        }
    }

    /// Waits until the size stops changing (a file written in place, not
    /// renamed into place). Short and bounded: at most ~20 checks a second
    /// apart, only for a new file.
    private func settle(_ url: URL, lastSize: Int64, tries: Int) {
        DispatchQueue.main.asyncAfter(deadline: .now() + (tries == 0 ? 0.3 : 1)) {
            MainActor.assumeIsolated {
                let shelf = DownloadAlerts.shared
                guard let size = Self.size(url) else { shelf.pending.remove(url.lastPathComponent); return }
                if size != lastSize && tries < 20 {
                    shelf.settle(url, lastSize: size, tries: tries + 1)
                    return
                }
                shelf.pending.remove(url.lastPathComponent)
                guard Self.isDownload(url) else { return }
                shelf.post(url, size: size)
            }
        }
    }

    func post(_ url: URL, size: Int64?) {
        var parts: [String] = []
        if let size, size > 0 { parts.append(ByteCountFormatter.string(fromByteCount: size, countStyle: .file)) }
        if let host = Self.sourceHost(url) { parts.append(host) }
        let icon = NSWorkspace.shared.icon(forFile: url.path)
        icon.size = NSSize(width: 64, height: 64)
        NotchAlertCenter.shared.post(NotchAlert(
            id: "download:\(url.path)", kind: .download,
            symbol: "arrow.down.circle.fill", tint: NotchAlertTint.done,
            image: icon,
            eyebrow: "Download finished", title: url.lastPathComponent,
            subtitle: parts.isEmpty ? nil : parts.joined(separator: " · "),
            actions: [
                .init(title: "Reveal in Finder") { NSWorkspace.shared.activateFileViewerSelecting([url]) },
                .init(title: "Open", style: .primary) { NSWorkspace.shared.open(url) },
            ],
            duration: 8))
    }

    static func isTemp(_ name: String) -> Bool {
        let ext = (name as NSString).pathExtension.lowercased()
        return tempExtensions.contains(ext) || name.hasPrefix("Unconfirmed ") || name.hasPrefix("~$")
    }

    private static func size(_ url: URL) -> Int64? {
        guard let values = try? url.resourceValues(forKeys: [.fileSizeKey, .isDirectoryKey]) else { return nil }
        if values.isDirectory == true { return 0 }
        return Int64(values.fileSize ?? 0)
    }

    /// Browsers and most download tools tag what they download.
    private static func isDownload(_ url: URL) -> Bool {
        url.withUnsafeFileSystemRepresentation { path in
            guard let path else { return false }
            return getxattr(path, "com.apple.quarantine", nil, 0, 0, 0) >= 0
                || getxattr(path, "com.apple.metadata:kMDItemWhereFroms", nil, 0, 0, 0) >= 0
        }
    }

    /// Host of the page or file it came from, if recorded.
    private static func sourceHost(_ url: URL) -> String? {
        url.withUnsafeFileSystemRepresentation { path -> String? in
            guard let path else { return nil }
            let name = "com.apple.metadata:kMDItemWhereFroms"
            let len = getxattr(path, name, nil, 0, 0, 0)
            guard len > 0 else { return nil }
            var data = Data(count: len)
            let read = data.withUnsafeMutableBytes { getxattr(path, name, $0.baseAddress, len, 0, 0) }
            guard read == len,
                  let list = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String] else { return nil }
            // The last entry is usually the page, the first the file URL.
            for s in list.reversed() {
                if let host = URL(string: s)?.host, !host.isEmpty {
                    return host.replacingOccurrences(of: "www.", with: "")
                }
            }
            return nil
        }
    }
}
