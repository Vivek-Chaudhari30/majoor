import AppKit

/// `find_file` (issue #15): find a file with Spotlight (`NSMetadataQuery`,
/// the same index as `mdfind`; no new permission) and open it, reveal it in
/// Finder or put it on the Shelf. Name matches first, then file contents.
enum FindFile {
    struct Hit {
        let url: URL
        let name: String
        let date: Date
        let score: Int     // 3 same name, 2 name starts with it, 1 name contains every word, 0 contents
    }

    static let timeout: TimeInterval = 5
    static let maxItems = 3000

    /// Words that don't help find a file name.
    static let filler: Set<String> = ["my", "the", "a", "an", "file", "files", "document", "doc", "latest",
                                      "newest", "recent", "most", "last", "called", "named", "that", "this",
                                      "of", "for", "from", "to", "on", "in", "please"]

    static func run(_ args: [String: Any]) async -> ToolResult {
        let query = (args["query"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let kind = (args["kind"] as? String).flatMap { $0 == "any" ? nil : $0 }
        let then = args["then"] as? String ?? "open"
        let newest = args["newest"] as? Bool ?? false
        let words = searchWords(query)
        guard !words.isEmpty || (newest && kind != nil) else {
            return ToolResult(ok: false, summary: "find_file needs a file name to look for. Ask what the file is called.")
        }

        var hits = await search(words: words, kind: kind, contents: false)
        if hits.isEmpty, !words.isEmpty, kind != "folder", kind != "app" {
            hits = await search(words: words, kind: kind, contents: true)
        }
        let what = query.isEmpty ? (kind ?? "file") : query
        guard !hits.isEmpty else {
            return ToolResult(ok: true, summary: "Nothing was found for \"\(what)\". Say: \"I couldn't find a file called \(what).\"",
                              spoken: "I couldn't find a file called \(what).")
        }

        let ranked = newest
            ? hits.sorted { $0.date > $1.date }
            : hits.sorted { ($0.score, $0.date) > ($1.score, $1.date) }
        let top = ranked[0]
        let clear = newest || ranked.count == 1 || top.score > ranked[1].score
        guard clear else {
            let names = ranked.prefix(3).map { "\($0.name) (in \(folderName($0.url)))" }
            return ToolResult(ok: true, summary: "Found \(ranked.count) files matching \"\(what)\", none clearly the one: \(names.joined(separator: "; ")). Nothing was opened. Name the top ones briefly and ask which one.")
        }
        return await act(then, on: top)
    }

    // MARK: - Acting on the winner

    @MainActor
    private static func act(_ then: String, on hit: Hit) -> ToolResult {
        let spokenName = (hit.name as NSString).deletingPathExtension
        let place = folderName(hit.url)
        switch then {
        case "reveal":
            NSWorkspace.shared.activateFileViewerSelecting([hit.url])
            return ToolResult(ok: true, summary: "Showed \(hit.name) in Finder (in \(place)).",
                              spoken: "Here's \(spokenName) in Finder.")
        case "shelf":
            ShelfStore.shared.add(fileURL: hit.url)
            return ToolResult(ok: true, summary: "Put \(hit.name) (from \(place)) on the shelf.",
                              spoken: "\(spokenName) is on the shelf.")
        default:
            guard NSWorkspace.shared.open(hit.url) else {
                return ToolResult(ok: false, summary: "Found \(hit.name) in \(place) but couldn't open it.")
            }
            return ToolResult(ok: true, summary: "Opened \(hit.name) (in \(place)).", spoken: "Opening \(spokenName).")
        }
    }

    private static func folderName(_ url: URL) -> String {
        let parent = url.deletingLastPathComponent()
        return parent.path == FileManager.default.homeDirectoryForCurrentUser.path ? "your home folder" : parent.lastPathComponent
    }

    // MARK: - Query

    static func searchWords(_ query: String) -> [String] {
        query.lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_.")).inverted)
            .filter { !$0.isEmpty && !filler.contains($0) }
    }

    static func typePredicate(_ kind: String?) -> NSPredicate? {
        let types: [String]
        switch kind {
        case "pdf":      types = ["com.adobe.pdf"]
        case "image":    types = ["public.image"]
        case "folder":   types = ["public.folder"]
        case "app":      types = ["com.apple.application-bundle"]
        case "document": types = ["public.text", "public.composite-content", "public.presentation",
                                  "public.spreadsheet", "com.adobe.pdf"]
        default:         return nil
        }
        return NSCompoundPredicate(orPredicateWithSubpredicates: types.map {
            NSPredicate(format: "%K == %@", NSMetadataItemContentTypeTreeKey, $0)
        })
    }

    /// Paths nobody means when they ask for "my resume".
    static func isNoise(_ path: String) -> Bool {
        let parts = path.split(separator: "/")
        if parts.contains(where: { $0.hasPrefix(".") }) { return true }
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        if path.hasPrefix(home + "/Library/") { return true }
        return ["/node_modules/", "/DerivedData/", "/.Trash/", "/Caches/", ".app/", "/site-packages/", "/Pods/"]
            .contains(where: path.contains)
    }

    @MainActor
    static func search(words: [String], kind: String?, contents: Bool) async -> [Hit] {
        var parts: [NSPredicate] = words.map {
            contents ? NSPredicate(format: "%K CONTAINS[cd] %@", "kMDItemTextContent", $0)
                     : NSPredicate(format: "%K LIKE[cd] %@", NSMetadataItemFSNameKey, "*\($0)*")
        }
        if let type = typePredicate(kind) { parts.append(type) }
        let query = NSMetadataQuery()
        query.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: parts)
        query.searchScopes = kind == "app" ? [NSMetadataQueryLocalComputerScope] : [NSMetadataQueryUserHomeScope]

        await withCheckedContinuation { (cont: CheckedContinuation<Void, Never>) in
            var observer: NSObjectProtocol?
            var resumed = false
            let finish = {
                guard !resumed else { return }
                resumed = true
                query.stop()
                if let observer { NotificationCenter.default.removeObserver(observer) }
                cont.resume()
            }
            observer = NotificationCenter.default.addObserver(forName: .NSMetadataQueryDidFinishGathering,
                                                              object: query, queue: .main) { _ in
                MainActor.assumeIsolated { finish() }
            }
            guard query.start() else { finish(); return }
            DispatchQueue.main.asyncAfter(deadline: .now() + timeout) {
                MainActor.assumeIsolated {
                    if !resumed { Log.warn("find_file: Spotlight took over \(Int(timeout)) s; using what it found.") }
                    finish()
                }
            }
        }

        let phrase = words.joined()
        var hits: [Hit] = []
        for i in 0..<min(query.resultCount, maxItems) {
            guard let item = query.result(at: i) as? NSMetadataItem,
                  let path = item.value(forAttribute: NSMetadataItemPathKey) as? String,
                  !isNoise(path) else { continue }
            let name = item.value(forAttribute: NSMetadataItemFSNameKey) as? String ?? (path as NSString).lastPathComponent
            let date = item.value(forAttribute: NSMetadataItemLastUsedDateKey) as? Date
                ?? item.value(forAttribute: NSMetadataItemContentModificationDateKey) as? Date
                ?? .distantPast
            hits.append(Hit(url: URL(fileURLWithPath: path), name: name, date: date,
                            score: contents ? 0 : nameScore(name, phrase: phrase)))
        }
        Log.info("find_file: \(hits.count) hit(s) for \(words) kind=\(kind ?? "any")\(contents ? " (contents)" : "")")
        return hits
    }

    /// How well a file name matches the spoken words (joined, no spaces).
    static func nameScore(_ name: String, phrase: String) -> Int {
        let base = String((name as NSString).deletingPathExtension.lowercased()
            .unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) })
        let p = String(phrase.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) })
        if base == p { return 3 }
        if base.hasPrefix(p) { return 2 }
        return 1
    }
}
