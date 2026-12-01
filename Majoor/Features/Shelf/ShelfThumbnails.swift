import AppKit
import QuickLookThumbnailing

/// Lazy, cached thumbnails for shelf files. Made with QuickLookThumbnailing
/// the first time a tile is shown, kept in memory (NSCache) and on disk as a
/// small PNG in `~/Library/Caches/Majoor/Shelf/thumbs/<id>.png`, deleted with
/// the item (and orphans swept at launch).
@MainActor
final class ShelfThumbnails {
    static let shared = ShelfThumbnails()

    nonisolated static let dir = ShelfStore.cacheDir.appendingPathComponent("thumbs", isDirectory: true)
    /// Points; rendered at 2x.
    static let side: CGFloat = 56

    private let memory = NSCache<NSUUID, NSImage>()
    private var inFlight = Set<UUID>()

    private init() { memory.countLimit = 150 }

    func cached(_ id: UUID) -> NSImage? { memory.object(forKey: id as NSUUID) }

    /// Calls back on the main actor with a thumbnail, or the file's icon.
    func load(_ item: ShelfItem, url: URL, completion: @escaping @MainActor (NSImage) -> Void) {
        if let image = cached(item.id) { completion(image); return }
        let id = item.id
        let disk = Self.dir.appendingPathComponent("\(id.uuidString).png")
        if let image = NSImage(contentsOf: disk) {
            memory.setObject(image, forKey: id as NSUUID)
            completion(image)
            return
        }
        guard !inFlight.contains(id) else { return }
        inFlight.insert(id)
        let request = QLThumbnailGenerator.Request(
            fileAt: url, size: CGSize(width: Self.side, height: Self.side),
            scale: 2, representationTypes: .thumbnail)
        QLThumbnailGenerator.shared.generateBestRepresentation(for: request) { rep, _ in
            let cg = rep?.cgImage
            Task { @MainActor in
                let thumbs = ShelfThumbnails.shared
                thumbs.inFlight.remove(id)
                let image: NSImage
                if let cg {
                    image = NSImage(cgImage: cg, size: NSSize(width: CGFloat(cg.width) / 2, height: CGFloat(cg.height) / 2))
                    Self.writePNG(cg, to: disk)
                } else {
                    // No preview (or a folder): the Finder icon, not cached on disk.
                    image = NSWorkspace.shared.icon(forFile: url.path)
                }
                thumbs.memory.setObject(image, forKey: id as NSUUID)
                completion(image)
            }
        }
    }

    func forget(_ id: UUID) {
        memory.removeObject(forKey: id as NSUUID)
        try? FileManager.default.removeItem(at: Self.dir.appendingPathComponent("\(id.uuidString).png"))
    }

    nonisolated static func deleteOrphans(keeping ids: Set<String>) {
        let fm = FileManager.default
        guard let names = try? fm.contentsOfDirectory(atPath: dir.path) else { return }
        for name in names where !ids.contains((name as NSString).deletingPathExtension) {
            try? fm.removeItem(at: dir.appendingPathComponent(name))
        }
    }

    private static func writePNG(_ cg: CGImage, to url: URL) {
        let rep = NSBitmapImageRep(cgImage: cg)
        guard let data = rep.representation(using: .png, properties: [:]) else { return }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try? data.write(to: url)
    }
}
