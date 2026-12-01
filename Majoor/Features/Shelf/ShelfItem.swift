import AppKit

/// One thing on the shelf: a file or folder, a web link, or a snippet of text.
///
/// Files are either **referenced** (a bookmark to the original, which costs no
/// disk space and follows renames/moves) or **stored** (copied into
/// `~/Library/Application Support/Majoor/Shelf/files/<id>/`). Only drops that
/// have no stable file behind them are stored: temporary files (screenshot
/// thumbnails, app caches), file promises (Mail, Photos, Safari images) and raw
/// image data. Stored bytes count against the shelf's hard cap.
struct ShelfItem: Codable, Identifiable, Equatable, Hashable {
    enum Kind: String, Codable { case file, link, text }

    let id: UUID
    var kind: Kind
    var name: String
    var added: Date
    /// Bytes on disk (folders: total of their contents). nil until measured.
    var size: Int64?
    var isDirectory: Bool = false
    /// Stored copy: path relative to the shelf's `files/` folder.
    var storedPath: String?
    /// Referenced original: bookmark data + the last path it resolved to.
    var bookmark: Data?
    var originalPath: String?
    /// `.link`: the URL string. `.text`: the text itself.
    var url: String?
    var text: String?

    init(id: UUID = UUID(), kind: Kind, name: String, added: Date = Date()) {
        self.id = id
        self.kind = kind
        self.name = name
        self.added = added
    }

    var isStored: Bool { storedPath != nil }

    var webURL: URL? { url.flatMap(URL.init(string:)) }

    /// Human-readable size, or nil if unknown / not a file.
    var sizeText: String? {
        switch kind {
        case .file:
            guard let size else { return nil }
            return ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
        case .link: return webURL?.host?.replacingOccurrences(of: "www.", with: "")
        case .text: return "\(text?.count ?? 0) chars"
        }
    }
}
