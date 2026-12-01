import Foundation

/// Maps spoken / casual names to canonical macOS app names or web URLs.
/// The model already does most of this mapping, but this layer is a safety net
/// for cases like the user saying "gmail" and the model picking `open_app("Gmail")`.
enum AppCatalog {
    enum Resolution {
        case app(name: String)
        case url(URL)
    }

    /// Spoken names that should be opened as URLs in the default browser.
    private static let urlAliases: [String: String] = [
        "gmail": "https://mail.google.com",
        "google mail": "https://mail.google.com",
        "linkedin": "https://www.linkedin.com",
        "github": "https://github.com",
        "youtube": "https://www.youtube.com",
        "twitter": "https://x.com",
        "x": "https://x.com",
        "reddit": "https://www.reddit.com",
        "google calendar": "https://calendar.google.com",
        "google docs": "https://docs.google.com",
        "google drive": "https://drive.google.com",
        "chatgpt": "https://chatgpt.com",
        "claude": "https://claude.ai",
        "instagram": "https://www.instagram.com",
        "facebook": "https://www.facebook.com",
        "whatsapp web": "https://web.whatsapp.com"
    ]

    /// Spoken / casual app names → exact macOS app name as it appears in /Applications.
    private static let appAliases: [String: String] = [
        "vs code": "Visual Studio Code",
        "vscode": "Visual Studio Code",
        "code": "Visual Studio Code",
        "chrome": "Google Chrome",
        "brave": "Brave Browser",
        "browser": "Safari",
        "settings": "System Settings",
        "preferences": "System Settings",
        "system preferences": "System Settings",
        "calendar": "Calendar",
        "messages": "Messages",
        "imessage": "Messages",
        "notes": "Notes",
        "terminal": "Terminal",
        "iterm": "iTerm",
        "finder": "Finder",
        "music": "Music",
        "spotify": "Spotify",
        "slack": "Slack",
        "discord": "Discord",
        "zoom": "zoom.us",
        "xcode": "Xcode"
    ]

    static func resolve(spokenName raw: String) -> Resolution {
        let key = raw.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)

        if let urlStr = urlAliases[key], let url = URL(string: urlStr) {
            return .url(url)
        }
        if let canonical = appAliases[key] {
            return .app(name: canonical)
        }
        return .app(name: raw)
    }

    // MARK: - Fuzzy match against installed apps

    /// Folders scanned for `.app` bundles (one level deep, plus Utilities).
    private static let appFolders: [URL] = {
        let fm = FileManager.default
        var dirs = ["/Applications", "/Applications/Utilities",
                    "/System/Applications", "/System/Applications/Utilities"]
            .map { URL(fileURLWithPath: $0) }
        dirs.append(fm.homeDirectoryForCurrentUser.appendingPathComponent("Applications"))
        return dirs
    }()

    /// Names of installed apps (without `.app`). Read on each call: cheap, and
    /// it picks up apps installed since launch.
    static func installedAppNames() -> [String] {
        let fm = FileManager.default
        var names = Set<String>()
        for dir in appFolders {
            guard let items = try? fm.contentsOfDirectory(atPath: dir.path) else { continue }
            for item in items where item.hasSuffix(".app") {
                names.insert(String(item.dropLast(4)))
            }
        }
        return names.sorted()
    }

    private static func normalize(_ s: String) -> String {
        String(s.lowercased().unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) })
    }

    private static func distance(_ a: [Character], _ b: [Character]) -> Int {
        if a.isEmpty { return b.count }
        if b.isEmpty { return a.count }
        var prev = Array(0...b.count)
        for i in 1...a.count {
            var cur = [i] + Array(repeating: 0, count: b.count)
            for j in 1...b.count {
                cur[j] = min(prev[j] + 1, cur[j - 1] + 1,
                             prev[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1))
            }
            prev = cur
        }
        return prev[b.count]
    }

    /// Closest installed app to a misheard or partial spoken name, or nil.
    /// Order: same letters ignoring case/spaces → one name starts with the
    /// other (min 4 chars) → edit distance ≤ 2 (≤ 1 for short names).
    static func closestInstalledApp(to spoken: String, in names: [String]? = nil) -> String? {
        let target = normalize(spoken)
        guard target.count >= 3 else { return nil }
        let candidates = (names ?? installedAppNames()).map { ($0, normalize($0)) }

        if let exact = candidates.first(where: { $0.1 == target }) { return exact.0 }

        if target.count >= 4 {
            let prefixed = candidates.filter { $0.1.hasPrefix(target) || (target.hasPrefix($0.1) && $0.1.count >= 4) }
            if let best = prefixed.min(by: { abs($0.1.count - target.count) < abs($1.1.count - target.count) }) {
                return best.0
            }
        }

        let limit = target.count <= 5 ? 1 : 2
        let t = Array(target)
        let scored = candidates
            .map { ($0.0, distance(t, Array($0.1))) }
            .filter { $0.1 <= limit }
        return scored.min(by: { $0.1 < $1.1 })?.0
    }
}
