import AppKit
import Combine
import UniformTypeIdentifiers

/// How long things stay on the shelf.
enum ShelfExpiry: Int, CaseIterable, Identifiable {
    case hour = 3600
    case day = 86_400
    case week = 604_800
    case never = 0

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .hour: return "1 hour"
        case .day: return "1 day"
        case .week: return "1 week"
        case .never: return "Forever"
        }
    }
}

/// The file shelf: things dropped on the notch, kept until they expire.
///
/// Storage policy (see `ShelfItem`): files that already live somewhere stable
/// are referenced by bookmark (no copy, so a 10 GB video costs nothing);
/// only temporary files, file promises and raw image data are copied into
/// `Application Support/Majoor/Shelf/files/`. The app isn't sandboxed, so
/// plain bookmarks are enough; no security scope is needed to read them back.
///
/// The copied cache is bounded three ways so it can't silently grow:
/// a hard byte cap (oldest stored items go first), a max item count, and
/// expiry. On launch anything in `files/` that no item points at is deleted
/// and every stored item is re-measured from disk, so the JSON can never
/// under-count what's actually there.
///
/// Idle cost: no polling. Expiry uses one one-shot timer set for the next
/// item due; thumbnails are made lazily when a tile is first shown.
@MainActor
final class ShelfStore: ObservableObject {
    static let shared = ShelfStore()

    @Published private(set) var items: [ShelfItem] = []
    @Published var selection: Set<UUID> = []
    /// A drag from another app is in progress near the notch.
    @Published var dropActive = false
    /// That drag is over the island right now.
    @Published var dropTargeted = false
    /// A drag out of the shelf is in progress (keeps the notch open, and
    /// stops the notch treating our own drag as a drop).
    @Published var isDraggingOut = false
    /// Copies / file promises still being received.
    @Published private(set) var pending = 0
    /// Short message shown in the shelf header (e.g. "Too big for the shelf").
    @Published private(set) var notice: String?
    /// In recording mode the shelf's contents are hidden until this is set.
    @Published var revealWhileRecording = false

    @Published var expiry: ShelfExpiry {
        didSet {
            defaults.set(expiry.rawValue, forKey: Keys.expiry)
            defaults.removeObject(forKey: Keys.expiryOverride)
            pruneExpired()
        }
    }

    static let defaultCapBytes: Int64 = 1 << 30 // 1 GB of copied files
    static let maxItems = 100
    /// Max characters kept for a dropped text snippet.
    static let maxTextLength = 100_000

    private let defaults = UserDefaults.standard
    private var expiryTimer: Timer?
    private var noticeTimer: Timer?
    private var resolved: [UUID: URL] = [:]

    private enum Keys {
        static let expiry = "shelf.expiry"
        static let expiryOverride = "shelf.expiryOverrideSeconds" // debug
        static let cap = "shelf.capBytes"                          // debug
    }

    // MARK: Locations

    nonisolated static let rootDir: URL = {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("Majoor/Shelf", isDirectory: true)
    }()
    nonisolated static let filesDir = rootDir.appendingPathComponent("files", isDirectory: true)
    nonisolated static let indexURL = rootDir.appendingPathComponent("shelf.json")
    nonisolated static let cacheDir: URL = {
        let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("Majoor/Shelf", isDirectory: true)
    }()
    /// Lazily written .txt copies of text items (for Quick Look / AirDrop).
    nonisolated static let textDir = cacheDir.appendingPathComponent("text", isDirectory: true)

    // MARK: Settings

    /// Seconds an item lives (0 = forever). A debug override wins if set.
    var lifetime: TimeInterval {
        let o = defaults.double(forKey: Keys.expiryOverride)
        return o > 0 ? o : TimeInterval(expiry.rawValue)
    }

    var capBytes: Int64 {
        let v = (defaults.object(forKey: Keys.cap) as? NSNumber)?.int64Value ?? 0
        return v > 0 ? v : Self.defaultCapBytes
    }

    var storedBytes: Int64 {
        items.filter(\.isStored).reduce(0) { $0 + ($1.size ?? 0) }
    }

    private init() {
        let raw = UserDefaults.standard.object(forKey: Keys.expiry) as? Int
        expiry = raw.flatMap(ShelfExpiry.init(rawValue:)) ?? .day
    }

    // MARK: Launch

    /// Load the index, drop what expired or vanished, delete orphaned files
    /// and re-measure the cache from disk. Call once at launch.
    func start() {
        load()
        pruneExpired()
        pruneMissing()
        let keep = Set(items.compactMap { $0.storedPath?.split(separator: "/").first.map(String.init) })
        let ids = Set(items.map(\.id.uuidString))
        let stored = items.filter(\.isStored).map { ($0.id, Self.filesDir.appendingPathComponent($0.storedPath!)) }
        let referencedFolders = items.filter { !$0.isStored && $0.kind == .file && $0.size == nil }
            .compactMap { item in fileURL(for: item).map { (item.id, $0) } }
        Task.detached(priority: .utility) {
            Self.deleteOrphans(in: Self.filesDir, keeping: keep)
            ShelfThumbnails.deleteOrphans(keeping: ids)
            Self.deleteOrphans(in: Self.textDir, keeping: ids, stripExtension: true)
            var sizes: [UUID: Int64] = [:]
            for (id, url) in stored + referencedFolders { sizes[id] = Self.diskSize(of: url) }
            let measured = sizes
            await MainActor.run {
                ShelfStore.shared.applySizes(measured)
                ShelfStore.shared.enforceLimits()
            }
        }
        Log.info("Shelf: \(items.count) item(s), \(ByteCountFormatter.string(fromByteCount: storedBytes, countStyle: .file)) stored.")
    }

    // MARK: Resolving

    /// The file behind a `.file` item (stored copy or resolved original).
    func fileURL(for item: ShelfItem) -> URL? {
        guard item.kind == .file else { return nil }
        if let p = item.storedPath { return Self.filesDir.appendingPathComponent(p) }
        if let url = resolved[item.id] { return url }
        if let data = item.bookmark {
            var stale = false
            if let url = try? URL(resolvingBookmarkData: data, options: [.withoutUI, .withoutMounting],
                                  relativeTo: nil, bookmarkDataIsStale: &stale) {
                resolved[item.id] = url
                if url.path != item.originalPath || stale, let i = index(of: item.id) {
                    items[i].originalPath = url.path
                    items[i].name = url.lastPathComponent
                    if stale { items[i].bookmark = try? url.bookmarkData() }
                    save()
                }
                return url
            }
        }
        return item.originalPath.map { URL(fileURLWithPath: $0) }
    }

    /// A file URL for anything (writes text to a .txt in the cache), for
    /// Quick Look and AirDrop.
    func previewURL(for item: ShelfItem) -> URL? {
        switch item.kind {
        case .file: return fileURL(for: item)
        case .link: return item.webURL
        case .text:
            let url = Self.textDir.appendingPathComponent("\(item.id.uuidString).txt")
            if !FileManager.default.fileExists(atPath: url.path) {
                try? FileManager.default.createDirectory(at: Self.textDir, withIntermediateDirectories: true)
                try? (item.text ?? "").write(to: url, atomically: true, encoding: .utf8)
            }
            return url
        }
    }

    /// What to hand to sharing services: file/web URLs, text as a string.
    func shareObjects(for items: [ShelfItem]) -> [Any] {
        items.compactMap { item -> Any? in
            switch item.kind {
            case .file: return fileURL(for: item)
            case .link: return item.webURL
            case .text: return item.text
            }
        }
    }

    // MARK: Dropping in

    /// Reads a drag (or general) pasteboard. Priority: files, file promises,
    /// image data, web links, text. Returns false if nothing usable.
    @discardableResult
    func ingest(_ pb: NSPasteboard) -> Bool {
        #if DEBUG
        Log.info("Shelf: drop types \((pb.types ?? []).map(\.rawValue).joined(separator: ", "))")
        #endif
        if let urls = pb.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL],
           !urls.isEmpty {
            urls.forEach(addFile)
            return true
        }
        let webURL = (pb.readObjects(forClasses: [NSURL.self]) as? [URL])?
            .first { ["http", "https"].contains($0.scheme?.lowercased() ?? "") }
        if let promises = pb.readObjects(forClasses: [NSFilePromiseReceiver.self]) as? [NSFilePromiseReceiver],
           !promises.isEmpty {
            // Browsers offer a .webloc promise for links: keep those as links.
            let types = promises.flatMap(\.fileTypes)
            let onlyLocations = !types.isEmpty && types.allSatisfy {
                UTType($0)?.conforms(to: .internetLocation) ?? $0.contains("internet-location")
            }
            if onlyLocations, let webURL {
                addLink(webURL, from: pb)
            } else {
                promises.forEach(receive)
            }
            return true
        }
        if let image = imageData(from: pb) {
            let name = "Image \(Self.stamp()).\(image.ext)"
            storeData(image.data, named: name)
            return true
        }
        if let webURL {
            addLink(webURL, from: pb)
            return true
        }
        if let string = pb.string(forType: .string)?.trimmingCharacters(in: .whitespacesAndNewlines), !string.isEmpty {
            if let url = URL(string: string), ["http", "https"].contains(url.scheme?.lowercased() ?? ""),
               !string.contains(where: \.isWhitespace) {
                var item = ShelfItem(kind: .link, name: url.host?.replacingOccurrences(of: "www.", with: "") ?? string)
                item.url = url.absoluteString
                insert(item)
            } else {
                let text = String(string.prefix(Self.maxTextLength))
                var item = ShelfItem(kind: .text, name: Self.firstLine(of: text))
                item.text = text
                insert(item)
            }
            return true
        }
        return false
    }

    private func addLink(_ url: URL, from pb: NSPasteboard) {
        if let existing = items.first(where: { $0.kind == .link && $0.url == url.absoluteString }) {
            bump(existing.id)
            return
        }
        var item = ShelfItem(kind: .link, name: linkTitle(pb, url: url))
        item.url = url.absoluteString
        insert(item)
    }

    /// Put a file or folder on the shelf (voice tools: find_file, screenshot).
    func add(fileURL url: URL) { addFile(url) }

    private func addFile(_ url: URL) {
        let url = url.standardizedFileURL
        // Already on the shelf? Bring it to the front instead of duplicating.
        if let existing = items.first(where: { $0.originalPath == url.path || fileURL(for: $0)?.path == url.path }) {
            bump(existing.id)
            return
        }
        let isDir = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
        if Self.isTemporary(url) {
            copyIn(url, isDirectory: isDir)
            return
        }
        var item = ShelfItem(kind: .file, name: url.lastPathComponent)
        item.isDirectory = isDir
        item.originalPath = url.path
        item.bookmark = try? url.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil)
        if !isDir { item.size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize).map(Int64.init) }
        resolved[item.id] = url
        insert(item)
        if isDir { measure(item.id, url) }
    }

    /// Copies a temporary file into the shelf so it outlives its source.
    private func copyIn(_ source: URL, isDirectory: Bool) {
        let id = UUID()
        let name = source.lastPathComponent
        let cap = capBytes
        pending += 1
        Task.detached(priority: .userInitiated) {
            let size = Self.diskSize(of: source)
            var result: Result<Int64, Error>
            if size > cap {
                result = .failure(CocoaError(.fileWriteOutOfSpace))
            } else {
                do {
                    let dir = Self.filesDir.appendingPathComponent(id.uuidString, isDirectory: true)
                    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
                    try FileManager.default.copyItem(at: source, to: dir.appendingPathComponent(name))
                    result = .success(size)
                } catch { result = .failure(error) }
            }
            let outcome = result
            await MainActor.run {
                let store = ShelfStore.shared
                store.pending -= 1
                switch outcome {
                case .success(let size):
                    var item = ShelfItem(id: id, kind: .file, name: name)
                    item.isDirectory = isDirectory
                    item.storedPath = "\(id.uuidString)/\(name)"
                    item.size = size
                    store.insert(item)
                case .failure(let error):
                    Log.warn("Shelf: couldn't copy \(name): \(error.localizedDescription)")
                    store.show(size > cap ? "\(name) is bigger than the shelf limit" : "Couldn't add \(name)")
                    try? FileManager.default.removeItem(at: Self.filesDir.appendingPathComponent(id.uuidString))
                }
            }
        }
    }

    private func receive(_ promise: NSFilePromiseReceiver) {
        let id = UUID()
        let dir = Self.filesDir.appendingPathComponent(id.uuidString, isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        } catch {
            Log.warn("Shelf: no folder for a file promise: \(error.localizedDescription)")
            return
        }
        pending += 1
        promise.receivePromisedFiles(atDestination: dir, options: [:], operationQueue: Self.promiseQueue) { url, error in
            let size = error == nil ? Self.diskSize(of: url) : 0
            let isDir = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
            let name = url.lastPathComponent
            let failed = error
            Task { @MainActor in
                let store = ShelfStore.shared
                store.pending -= 1
                if let failed {
                    Log.warn("Shelf: file promise failed: \(failed.localizedDescription)")
                    store.show("Couldn't add a dropped file")
                    try? FileManager.default.removeItem(at: dir)
                    return
                }
                var item = ShelfItem(id: id, kind: .file, name: name)
                item.isDirectory = isDir
                item.storedPath = "\(id.uuidString)/\(name)"
                item.size = size
                store.insert(item)
            }
        }
    }

    private static let promiseQueue: OperationQueue = {
        let q = OperationQueue()
        q.qualityOfService = .userInitiated
        q.name = "Majoor.shelf.promises"
        return q
    }()

    private func storeData(_ data: Data, named name: String) {
        let id = UUID()
        let dir = Self.filesDir.appendingPathComponent(id.uuidString, isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            try data.write(to: dir.appendingPathComponent(name))
        } catch {
            Log.warn("Shelf: couldn't save dropped data: \(error.localizedDescription)")
            show("Couldn't add that")
            return
        }
        var item = ShelfItem(id: id, kind: .file, name: name)
        item.storedPath = "\(id.uuidString)/\(name)"
        item.size = Int64(data.count)
        insert(item)
    }

    private func imageData(from pb: NSPasteboard) -> (data: Data, ext: String)? {
        if let png = pb.data(forType: .png) { return (png, "png") }
        if let tiff = pb.data(forType: .tiff),
           let rep = NSBitmapImageRep(data: tiff),
           let png = rep.representation(using: .png, properties: [:]) {
            return (png, "png")
        }
        return nil
    }

    private func linkTitle(_ pb: NSPasteboard, url: URL) -> String {
        let named = pb.string(forType: NSPasteboard.PasteboardType("public.url-name"))?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if let named, !named.isEmpty, named != url.absoluteString { return named }
        return url.host?.replacingOccurrences(of: "www.", with: "") ?? url.absoluteString
    }

    // MARK: Changing

    private func insert(_ item: ShelfItem) {
        items.insert(item, at: 0)
        enforceLimits()
        save()
        scheduleExpiry()
    }

    /// Moves an item to the front and restarts its expiry clock.
    private func bump(_ id: UUID) {
        guard let i = index(of: id) else { return }
        var item = items.remove(at: i)
        item.added = Date()
        items.insert(item, at: 0)
        save()
        scheduleExpiry()
    }

    func remove(_ ids: Set<UUID>) {
        guard !ids.isEmpty else { return }
        let gone = items.filter { ids.contains($0.id) }
        items.removeAll { ids.contains($0.id) }
        selection.subtract(ids)
        gone.forEach(deleteFiles)
        save()
        scheduleExpiry()
    }

    func clear() { remove(Set(items.map(\.id))) }

    private func deleteFiles(_ item: ShelfItem) {
        resolved[item.id] = nil
        ShelfThumbnails.shared.forget(item.id)
        let fm = FileManager.default
        if let p = item.storedPath, let folder = p.split(separator: "/").first {
            try? fm.removeItem(at: Self.filesDir.appendingPathComponent(String(folder)))
        }
        try? fm.removeItem(at: Self.textDir.appendingPathComponent("\(item.id.uuidString).txt"))
    }

    private func applySizes(_ sizes: [UUID: Int64]) {
        var changed = false
        for (id, size) in sizes {
            if let i = index(of: id), items[i].size != size { items[i].size = size; changed = true }
        }
        if changed { save() }
    }

    private func measure(_ id: UUID, _ url: URL) {
        Task.detached(priority: .utility) {
            let size = Self.diskSize(of: url)
            await MainActor.run { ShelfStore.shared.applySizes([id: size]) }
        }
    }

    /// Count cap, then the byte cap on stored copies (oldest stored first).
    private func enforceLimits() {
        var removed = Set<UUID>()
        if items.count > Self.maxItems {
            removed.formUnion(items.suffix(items.count - Self.maxItems).map(\.id))
        }
        let cap = capBytes
        var total = items.filter { $0.isStored && !removed.contains($0.id) }.reduce(Int64(0)) { $0 + ($1.size ?? 0) }
        if total > cap {
            for item in items.reversed() where item.isStored && !removed.contains(item.id) {
                guard total > cap else { break }
                removed.insert(item.id)
                total -= item.size ?? 0
            }
            Log.info("Shelf: over the \(ByteCountFormatter.string(fromByteCount: cap, countStyle: .file)) cap, removed \(removed.count) oldest item(s).")
            show("Shelf full: removed the oldest items")
        }
        if !removed.isEmpty { remove(removed) }
    }

    // MARK: Expiry (one-shot timer, no polling)

    private func pruneExpired() {
        let life = lifetime
        guard life > 0 else { scheduleExpiry(); return }
        let cutoff = Date().addingTimeInterval(-life)
        let expired = Set(items.filter { $0.added < cutoff }.map(\.id))
        if !expired.isEmpty {
            Log.info("Shelf: \(expired.count) item(s) expired.")
            remove(expired)
        } else {
            scheduleExpiry()
        }
    }

    private func scheduleExpiry() {
        expiryTimer?.invalidate()
        expiryTimer = nil
        let life = lifetime
        guard life > 0, let oldest = items.map(\.added).min() else { return }
        let due = oldest.addingTimeInterval(life + 0.5)
        let t = Timer(fire: max(due, Date().addingTimeInterval(0.5)), interval: 0, repeats: false) { _ in
            MainActor.assumeIsolated { ShelfStore.shared.pruneExpired() }
        }
        t.tolerance = min(60, life * 0.05)
        RunLoop.main.add(t, forMode: .common)
        expiryTimer = t
    }

    /// Referenced originals that were deleted (or are on an unmounted disk).
    private func pruneMissing() {
        let fm = FileManager.default
        let missing = items.filter { item in
            guard item.kind == .file else { return false }
            guard let url = fileURL(for: item) else { return true }
            return !fm.fileExists(atPath: url.path)
        }
        if !missing.isEmpty {
            Log.info("Shelf: \(missing.count) item(s) no longer exist.")
            remove(Set(missing.map(\.id)))
        }
    }

    // MARK: Actions

    func items(_ ids: Set<UUID>) -> [ShelfItem] { items.filter { ids.contains($0.id) } }

    func copyToPasteboard(_ list: [ShelfItem]) {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.writeObjects(list.compactMap(pasteboardWriter))
    }

    func reveal(_ list: [ShelfItem]) {
        let urls = list.compactMap(fileURL(for:))
        if !urls.isEmpty { NSWorkspace.shared.activateFileViewerSelecting(urls) }
    }

    func open(_ item: ShelfItem) {
        if let url = item.kind == .file ? fileURL(for: item) : item.webURL {
            NSWorkspace.shared.open(url)
        } else if item.kind == .text, let url = previewURL(for: item) {
            NSWorkspace.shared.open(url)
        }
    }

    func airDrop(_ list: [ShelfItem]) {
        guard let service = NSSharingService(named: .sendViaAirDrop) else { return }
        // AirDrop takes files and links; text goes as a .txt file.
        let objects: [Any] = list.compactMap { $0.kind == .text ? previewURL(for: $0) : shareObjects(for: [$0]).first }
        guard !objects.isEmpty else { return }
        guard service.canPerform(withItems: objects) else {
            show("AirDrop isn't available")
            return
        }
        NSApp.activate(ignoringOtherApps: true)
        service.perform(withItems: objects)
    }

    /// One pasteboard item per shelf item, used for copy and drag-out.
    func pasteboardWriter(for item: ShelfItem) -> NSPasteboardWriting? {
        switch item.kind {
        case .file:
            guard let url = fileURL(for: item) else { return nil }
            let p = NSPasteboardItem()
            p.setString(url.absoluteString, forType: .fileURL)
            p.setString(url.absoluteString, forType: .URL)
            p.setString(url.path, forType: .string)
            return p
        case .link:
            guard let url = item.webURL else { return nil }
            let p = NSPasteboardItem()
            p.setString(url.absoluteString, forType: .URL)
            p.setString(url.absoluteString, forType: .string)
            p.setString(item.name, forType: NSPasteboard.PasteboardType("public.url-name"))
            return p
        case .text:
            let p = NSPasteboardItem()
            p.setString(item.text ?? "", forType: .string)
            return p
        }
    }

    func show(_ message: String) {
        notice = message
        noticeTimer?.invalidate()
        noticeTimer = Timer.scheduledTimer(withTimeInterval: 4, repeats: false) { _ in
            MainActor.assumeIsolated { ShelfStore.shared.notice = nil }
        }
    }

    // MARK: Debug

    #if DEBUG
    func debugSetExpiry(seconds: Double) {
        if seconds > 0 { defaults.set(seconds, forKey: Keys.expiryOverride) }
        else { defaults.removeObject(forKey: Keys.expiryOverride) }
        pruneExpired()
    }

    func debugSetCap(bytes: Int64) {
        if bytes > 0 { defaults.set(NSNumber(value: bytes), forKey: Keys.cap) }
        else { defaults.removeObject(forKey: Keys.cap) }
        enforceLimits()
    }

    func debugAdd(path: String) { addFile(URL(fileURLWithPath: path)) }
    func debugAddText(_ text: String) {
        let pb = NSPasteboard(name: NSPasteboard.Name("com.majoor.debug.shelf"))
        pb.clearContents()
        pb.setString(text, forType: .string)
        ingest(pb)
    }
    func debugSelectAll() { selection = Set(items.map(\.id)) }
    func debugAge(seconds: Double) {
        for i in items.indices { items[i].added = items[i].added.addingTimeInterval(-seconds) }
        save()
        pruneExpired()
    }
    var debugSummary: String {
        "shelf buttons=\(NSEvent.pressedMouseButtons) dragPB=\(NSPasteboard(name: .drag).changeCount) items=\(items.count) stored=\(storedBytes)B cap=\(capBytes)B life=\(Int(lifetime))s selected=\(selection.count) pending=\(pending) drop=\(dropActive)/\(dropTargeted) out=\(isDraggingOut) " +
        items.prefix(6).map { "[\($0.kind.rawValue) \($0.isStored ? "stored" : "ref") \($0.name)]" }.joined(separator: " ")
    }
    #endif

    // MARK: Persistence

    private func index(of id: UUID) -> Int? { items.firstIndex { $0.id == id } }

    private func load() {
        guard let data = try? Data(contentsOf: Self.indexURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do { items = try decoder.decode([ShelfItem].self, from: data) }
        catch { Log.error("Shelf: couldn't read index: \(error.localizedDescription)") }
    }

    private func save() {
        let fm = FileManager.default
        do {
            try fm.createDirectory(at: Self.rootDir, withIntermediateDirectories: true,
                                   attributes: [.posixPermissions: 0o700])
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            try encoder.encode(items).write(to: Self.indexURL, options: .atomic)
        } catch {
            Log.error("Shelf: couldn't save index: \(error.localizedDescription)")
        }
    }

    // MARK: Helpers (any thread)

    /// Bytes on disk for a file or a folder's contents (stops counting after
    /// 50 000 entries so a huge referenced folder can't stall a core).
    nonisolated static func diskSize(of url: URL) -> Int64 {
        let keys: Set<URLResourceKey> = [.isDirectoryKey, .totalFileAllocatedSizeKey, .fileSizeKey]
        guard let values = try? url.resourceValues(forKeys: keys) else { return 0 }
        if values.isDirectory != true {
            return Int64(values.totalFileAllocatedSize ?? values.fileSize ?? 0)
        }
        var total: Int64 = 0
        var seen = 0
        let e = FileManager.default.enumerator(at: url, includingPropertiesForKeys: Array(keys), options: [])
        while let child = e?.nextObject() as? URL, seen < 50_000 {
            seen += 1
            if let v = try? child.resourceValues(forKeys: keys), v.isDirectory != true {
                total += Int64(v.totalFileAllocatedSize ?? v.fileSize ?? 0)
            }
        }
        return total
    }

    /// Files that may disappear soon (temp folders, app caches/containers),
    /// so they get copied instead of referenced.
    nonisolated static func isTemporary(_ url: URL) -> Bool {
        let path = url.resolvingSymlinksInPath().path
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let tmp = URL(fileURLWithPath: NSTemporaryDirectory()).resolvingSymlinksInPath().path
        let prefixes = [tmp, "/private/var/folders/", "/private/tmp/", "/tmp/",
                        home + "/Library/Caches/", home + "/Library/Containers/",
                        home + "/Library/Group Containers/"]
        return prefixes.contains { path.hasPrefix($0) }
    }

    nonisolated private static func deleteOrphans(in dir: URL, keeping keep: Set<String>, stripExtension: Bool = false) {
        let fm = FileManager.default
        guard let names = try? fm.contentsOfDirectory(atPath: dir.path) else { return }
        for name in names {
            let key = stripExtension ? (name as NSString).deletingPathExtension : name
            if !keep.contains(key) {
                try? fm.removeItem(at: dir.appendingPathComponent(name))
            }
        }
    }

    private static func firstLine(of text: String) -> String {
        let line = text.split(whereSeparator: \.isNewline).first.map(String.init) ?? text
        return String(line.trimmingCharacters(in: .whitespaces).prefix(60))
    }

    private static func stamp() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd 'at' HH.mm.ss"
        return f.string(from: Date())
    }
}
