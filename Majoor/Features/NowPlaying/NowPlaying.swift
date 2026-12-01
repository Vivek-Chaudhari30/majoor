import AppKit
import Foundation
import SwiftUI

// MARK: - Model

struct NowPlayingTrack: Equatable {
    var title: String
    var artist: String
    var album: String
    var artwork: NSImage?
    var isPlaying: Bool
    var position: Double
    var duration: Double
    var source: String // "Spotify" or "Music"
}

// MARK: - Script runner (lives on the serial queue only)

/// Raw snapshot returned by a player script, before artwork is attached.
private struct PlayerSnapshot {
    var title: String
    var artist: String
    var album: String
    var isPlaying: Bool
    var position: Double
    var duration: Double
    var source: String
    var artworkURL: String? // Spotify only
}

/// Executes AppleScript. Only ever touched from `NowPlayingController.queue`.
private final class ScriptRunner: @unchecked Sendable {
    static let spotifyBundleID = "com.spotify.client"
    static let musicBundleID = "com.apple.Music"

    private var loggedErrors = Set<String>()
    private var compiled: [String: NSAppleScript] = [:]

    static func isRunning(_ bundleID: String) -> Bool {
        !NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).isEmpty
    }

    @discardableResult
    func run(_ source: String) -> NSAppleEventDescriptor? {
        let script: NSAppleScript
        if let cached = compiled[source] {
            script = cached
        } else {
            guard let s = NSAppleScript(source: source) else { return nil }
            compiled[source] = s
            script = s
        }
        var error: NSDictionary?
        let result = script.executeAndReturnError(&error)
        if let error {
            let msg = (error[NSAppleScript.errorMessage] as? String) ?? "\(error)"
            let num = (error[NSAppleScript.errorNumber] as? Int) ?? 0
            let key = "\(num): \(msg)"
            if !loggedErrors.contains(key) {
                loggedErrors.insert(key)
                Log.warn("NowPlaying AppleScript error \(key)")
            }
            return nil
        }
        return result
    }

    // Returns {name, artist, album, state, position, duration, artworkURL} or "STOPPED".
    private static let spotifyScript = """
    tell application "Spotify"
        set pstate to (player state as string)
        if pstate is "stopped" then return "STOPPED"
        set t to current track
        return {name of t, artist of t, album of t, pstate, player position, duration of t, artwork url of t}
    end tell
    """

    private static let musicScript = """
    tell application "Music"
        set pstate to (player state as string)
        if pstate is "stopped" then return "STOPPED"
        try
            set t to current track
        on error
            -- Apple Music radio and other streams have no current track,
            -- only a stream title ("Artist - Song" on most stations).
            try
                set s to current stream title
                if s is missing value or s is "" then return "STOPPED"
                return {s, "", "Radio", pstate, 0, 0}
            end try
            return "STOPPED"
        end try
        set d to 0
        try
            set d to duration of t
        end try
        return {name of t, artist of t, album of t, pstate, player position, d}
    end tell
    """

    private static let musicArtworkScript = """
    tell application "Music" to get raw data of artwork 1 of current track
    """

    func snapshotSpotify() -> PlayerSnapshot? {
        guard Self.isRunning(Self.spotifyBundleID),
              let d = run(Self.spotifyScript), d.numberOfItems >= 6 else { return nil }
        let durationMs = Self.double(d, 6)
        return PlayerSnapshot(
            title: Self.string(d, 1),
            artist: Self.string(d, 2),
            album: Self.string(d, 3),
            isPlaying: Self.string(d, 4) == "playing",
            position: Self.double(d, 5),
            duration: durationMs / 1000.0,
            source: "Spotify",
            artworkURL: d.numberOfItems >= 7 ? d.atIndex(7)?.stringValue : nil
        )
    }

    func snapshotMusic() -> PlayerSnapshot? {
        guard Self.isRunning(Self.musicBundleID),
              let d = run(Self.musicScript), d.numberOfItems >= 6 else { return nil }
        return PlayerSnapshot(
            title: Self.string(d, 1),
            artist: Self.string(d, 2),
            album: Self.string(d, 3),
            isPlaying: Self.string(d, 4) == "playing",
            position: Self.double(d, 5),
            duration: Self.double(d, 6),
            source: "Music",
            artworkURL: nil
        )
    }

    func musicArtwork() -> NSImage? {
        guard Self.isRunning(Self.musicBundleID),
              let d = run(Self.musicArtworkScript) else { return nil }
        let data = d.data
        guard !data.isEmpty else { return nil }
        return NSImage(data: data)
    }

    /// Run a control command, but only if the target app is already running.
    func control(app: String, command: String) {
        let bundleID = app == "Spotify" ? Self.spotifyBundleID : Self.musicBundleID
        guard Self.isRunning(bundleID) else { return }
        run("tell application \"\(app)\" to \(command)")
    }

    private static func string(_ d: NSAppleEventDescriptor, _ i: Int) -> String {
        d.atIndex(i)?.stringValue ?? ""
    }

    private static func double(_ d: NSAppleEventDescriptor, _ i: Int) -> Double {
        guard let item = d.atIndex(i) else { return 0 }
        let v = item.doubleValue
        if v.isFinite, v != 0 { return v }
        // Fallback: some values arrive as text; normalise locale decimal commas.
        if let s = item.stringValue, let parsed = Double(s.replacingOccurrences(of: ",", with: ".")) {
            return parsed
        }
        return v.isFinite ? v : 0
    }
}

// MARK: - Controller

@MainActor
final class NowPlayingController: ObservableObject {
    static let shared = NowPlayingController()

    /// nil when neither app is running or nothing is loaded.
    @Published private(set) var track: NowPlayingTrack?

    /// When `track.position` was last sampled from the player (for local interpolation).
    private(set) var positionSampledAt = Date()

    private let queue = DispatchQueue(label: "com.majoor.nowplaying", qos: .utility)
    private let runner = ScriptRunner()
    private var started = false
    private var timer: Timer?
    private var observers: [NSObjectProtocol] = []
    private var pollInFlight = false
    private var pollQueued = false

    private var spotifyArtCache: [String: NSImage] = [:]
    private var spotifyArtInFlight = Set<String>()
    private var musicArtCache: [String: NSImage] = [:]
    private var musicArtMisses = Set<String>()
    private var currentArtKey: String?

    /// Right after a seek the player can still report the old position for a
    /// poll or two; hold the seek target until it catches up so the bar
    /// doesn't snap back.
    private var seekHold: (title: String, target: Double, at: Date)?

    private init() {}

    func start() {
        guard !started else { return }
        started = true

        let t = Timer(timeInterval: 1.0, repeats: true) { _ in
            MainActor.assumeIsolated { NowPlayingController.shared.poll() }
        }
        t.tolerance = 0.2
        RunLoop.main.add(t, forMode: .common)
        timer = t

        let dnc = DistributedNotificationCenter.default()
        for name in ["com.spotify.client.PlaybackStateChanged", "com.apple.Music.playerInfo"] {
            let obs = dnc.addObserver(forName: Notification.Name(name), object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { NowPlayingController.shared.poll() }
            }
            observers.append(obs)
        }
        poll()
    }

    /// Position extrapolated from the last sample while playing.
    func displayPosition(at date: Date = Date()) -> Double {
        guard let track else { return 0 }
        guard track.isPlaying else { return track.position }
        let p = track.position + date.timeIntervalSince(positionSampledAt)
        return track.duration > 0 ? min(max(p, 0), track.duration) : max(p, 0)
    }

    // MARK: Controls

    func playPause() {
        guard let app = targetApp() else { return }
        if var t = track {
            t.position = displayPosition()
            t.isPlaying.toggle()
            positionSampledAt = Date()
            track = t
        }
        sendControl(app: app, command: "playpause")
    }

    func next() {
        guard let app = targetApp() else { return }
        sendControl(app: app, command: "next track")
    }

    func previous() {
        guard let app = targetApp() else { return }
        sendControl(app: app, command: "previous track")
    }

    func seek(to seconds: Double) {
        guard let app = targetApp(), seconds.isFinite else { return }
        let clamped = max(0, track.map { $0.duration > 0 ? min(seconds, $0.duration) : seconds } ?? seconds)
        if var t = track {
            t.position = clamped
            positionSampledAt = Date()
            track = t
            seekHold = (t.title, clamped, Date())
        }
        let literal = String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), clamped)
        sendControl(app: app, command: "set player position to \(literal)")
    }

    private func targetApp() -> String? {
        if let source = track?.source { return source }
        if ScriptRunner.isRunning(ScriptRunner.spotifyBundleID) { return "Spotify" }
        if ScriptRunner.isRunning(ScriptRunner.musicBundleID) { return "Music" }
        return nil
    }

    private func sendControl(app: String, command: String) {
        let runner = self.runner
        queue.async { runner.control(app: app, command: command) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            MainActor.assumeIsolated { self?.poll() }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            MainActor.assumeIsolated { self?.poll() }
        }
    }

    // MARK: Polling

    private func poll() {
        if pollInFlight { pollQueued = true; return }
        pollInFlight = true
        let runner = self.runner
        queue.async { [weak self] in
            let spotify = runner.snapshotSpotify()
            let music = runner.snapshotMusic()
            let chosen: PlayerSnapshot?
            if let s = spotify, s.isPlaying { chosen = s }
            else if let m = music, m.isPlaying { chosen = m }
            else { chosen = spotify ?? music }
            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    guard let self else { return }
                    self.apply(chosen)
                    self.pollInFlight = false
                    if self.pollQueued {
                        self.pollQueued = false
                        self.poll()
                    }
                }
            }
        }
    }

    private func apply(_ snap: PlayerSnapshot?) {
        guard let snap, !(snap.title.isEmpty && snap.artist.isEmpty) else {
            if track != nil { track = nil }
            currentArtKey = nil
            return
        }

        let artKey: String
        var artwork: NSImage?
        if snap.source == "Spotify" {
            artKey = "spotify|" + (snap.artworkURL ?? snap.title + "|" + snap.album)
            if let url = snap.artworkURL, !url.isEmpty {
                artwork = spotifyArtCache[url]
                if artwork == nil { fetchSpotifyArtwork(url) }
            }
        } else {
            let key = snap.title + "|" + snap.album
            artKey = "music|" + key
            artwork = musicArtCache[key]
            if artwork == nil, !musicArtMisses.contains(key) {
                fetchMusicArtwork(key, artist: snap.artist, album: snap.album, title: snap.title)
            }
        }
        // Keep previous artwork while the new one loads for the same track.
        if artwork == nil, artKey == currentArtKey { artwork = track?.artwork }
        currentArtKey = artKey

        var position = snap.position
        if let hold = seekHold {
            let elapsed = Date().timeIntervalSince(hold.at)
            let expected = hold.target + (snap.isPlaying ? elapsed : 0)
            if hold.title != snap.title || elapsed > 2.5 || abs(snap.position - expected) < 1.5 {
                seekHold = nil
            } else {
                position = expected
            }
        }

        let new = NowPlayingTrack(
            title: snap.title,
            artist: snap.artist,
            album: snap.album,
            artwork: artwork,
            isPlaying: snap.isPlaying,
            position: position,
            duration: snap.duration,
            source: snap.source
        )
        positionSampledAt = Date()
        if new != track { track = new }
    }

    /// Album art from the iTunes Search API (public, no key). Blocking: call
    /// it off the main thread only.
    nonisolated private static func catalogArtwork(artist: String, album: String, title: String) -> NSImage? {
        let term = [artist, album.isEmpty || album == "Radio" ? title : album]
            .filter { !$0.isEmpty }.joined(separator: " ")
        guard !term.isEmpty else { return nil }
        var comps = URLComponents(string: "https://itunes.apple.com/search")!
        comps.queryItems = [
            URLQueryItem(name: "term", value: term),
            URLQueryItem(name: "media", value: "music"),
            URLQueryItem(name: "entity", value: album.isEmpty || album == "Radio" ? "song" : "album"),
            URLQueryItem(name: "limit", value: "1"),
        ]
        guard let url = comps.url,
              let data = syncGet(url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let first = (json["results"] as? [[String: Any]])?.first,
              let small = first["artworkUrl100"] as? String,
              let artURL = URL(string: small.replacingOccurrences(of: "100x100bb", with: "600x600bb")),
              let artData = syncGet(artURL) else { return nil }
        return NSImage(data: artData)
    }

    nonisolated private static func syncGet(_ url: URL) -> Data? {
        var request = URLRequest(url: url)
        request.timeoutInterval = 6
        let sem = DispatchSemaphore(value: 0)
        var result: Data?
        URLSession.shared.dataTask(with: request) { data, response, _ in
            if (response as? HTTPURLResponse)?.statusCode == 200 { result = data }
            sem.signal()
        }.resume()
        _ = sem.wait(timeout: .now() + 8)
        return result
    }

    private func fetchSpotifyArtwork(_ urlString: String) {
        guard !spotifyArtInFlight.contains(urlString), let url = URL(string: urlString) else { return }
        spotifyArtInFlight.insert(urlString)
        URLSession.shared.dataTask(with: url) { data, _, error in
            let image = data.flatMap { NSImage(data: $0) }
            let errText = error?.localizedDescription
            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    let c = NowPlayingController.shared
                    c.spotifyArtInFlight.remove(urlString)
                    guard let image else {
                        if let errText { Log.warn("NowPlaying artwork fetch failed: \(errText)") }
                        return
                    }
                    if c.spotifyArtCache.count > 64 { c.spotifyArtCache.removeAll() }
                    c.spotifyArtCache[urlString] = image
                    if c.currentArtKey == "spotify|" + urlString, var t = c.track, t.source == "Spotify" {
                        t.artwork = image
                        c.track = t
                    }
                }
            }
        }.resume()
    }

    private func fetchMusicArtwork(_ key: String, artist: String, album: String, title: String) {
        musicArtMisses.insert(key) // prevents refetch every poll; removed on success
        let runner = self.runner
        queue.async {
            // Library tracks carry their artwork; streamed Apple Music tracks
            // often don't expose it to AppleScript, so look it up in Apple's
            // catalog instead.
            let image = runner.musicArtwork() ?? Self.catalogArtwork(artist: artist, album: album, title: title)
            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    let c = NowPlayingController.shared
                    guard let image else { return }
                    c.musicArtMisses.remove(key)
                    if c.musicArtCache.count > 64 { c.musicArtCache.removeAll() }
                    c.musicArtCache[key] = image
                    if c.currentArtKey == "music|" + key, var t = c.track, t.source == "Music" {
                        t.artwork = image
                        c.track = t
                    }
                }
            }
        }
    }
}

// MARK: - Helpers

private func formatTime(_ seconds: Double) -> String {
    guard seconds.isFinite, seconds >= 0 else { return "0:00" }
    let total = Int(seconds.rounded(.down))
    let h = total / 3600, m = (total % 3600) / 60, s = total % 60
    return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
}

private struct ArtworkView: View {
    let image: NSImage?
    let size: CGFloat
    let radius: CGFloat

    var body: some View {
        Group {
            if let image {
                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                ZStack {
                    Color.white.opacity(0.1)
                    Image(systemName: "music.note")
                        .font(.system(size: size * 0.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.7))
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
}

private struct NotchIconButton: View {
    let systemName: String
    let size: CGFloat
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: size, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.white)
                .frame(width: size + 16, height: size + 12)
                .background(
                    Circle().fill(Color.white.opacity(hovering ? 0.12 : 0))
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
    }
}

// MARK: - Compact view (collapsed pill)

struct NowPlayingCompactView: View {
    @ObservedObject private var controller = NowPlayingController.shared

    var body: some View {
        HStack(spacing: 6) {
            ArtworkView(image: controller.track?.artwork, size: 18, radius: 4)
            Text(controller.track?.title ?? "Nothing playing")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(controller.track == nil ? Color.white.opacity(0.55) : Color.white)
                .lineLimit(1)
                .truncationMode(.tail)
        }
        .frame(maxWidth: 140, alignment: .leading)
        .frame(height: 22)
        .onAppear { controller.start() }
    }
}

// MARK: - Expanded view (notch card)

struct NowPlayingExpandedView: View {
    @ObservedObject private var controller = NowPlayingController.shared

    var body: some View {
        Group {
            if let track = controller.track {
                content(track)
            } else {
                placeholder
            }
        }
        .onAppear { controller.start() }
    }

    private var placeholder: some View {
        HStack(spacing: 8) {
            Image(systemName: "music.note")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
            Text("Nothing playing")
                .font(.system(size: 12, weight: .medium, design: .rounded))
        }
        .foregroundStyle(Color.white.opacity(0.55))
        .frame(maxWidth: .infinity, minHeight: 56)
    }

    private func content(_ track: NowPlayingTrack) -> some View {
        HStack(alignment: .center, spacing: 12) {
            ArtworkView(image: track.artwork, size: 56, radius: 10)
                .overlay(alignment: .bottomTrailing) { SourceBadge(source: track.source) }
                .help(track.source == "Music" ? "Playing in Apple Music" : "Playing in Spotify")

            VStack(alignment: .leading, spacing: 4) {
                Text(track.title)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white)
                    .lineLimit(1)
                Text(track.artist)
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.55))
                    .lineLimit(1)

                TimelineView(.periodic(from: .now, by: 0.5)) { context in
                    progress(track, position: controller.displayPosition(at: context.date))
                }
                .padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 2) {
                NotchIconButton(systemName: "backward.fill", size: 14) { controller.previous() }
                NotchIconButton(systemName: track.isPlaying ? "pause.fill" : "play.fill", size: 18) {
                    controller.playPause()
                }
                NotchIconButton(systemName: "forward.fill", size: 14) { controller.next() }
            }
        }
    }

    private func progress(_ track: NowPlayingTrack, position: Double) -> some View {
        SeekBar(position: position, duration: track.duration) { controller.seek(to: $0) }
    }
}

// MARK: - Seek bar

/// Drag (or click) anywhere on the bar to jump through the song. The bar
/// thickens and shows a knob on hover; while dragging, the elapsed time follows
/// the finger and the seek is sent once, on release.
private struct SeekBar: View {
    let position: Double
    let duration: Double
    let onSeek: (Double) -> Void

    @State private var hovering = false
    @State private var dragFraction: Double?

    private var canSeek: Bool { duration > 0 }
    private var liveFraction: Double {
        dragFraction ?? (canSeek ? min(max(position / duration, 0), 1) : 0)
    }

    var body: some View {
        let active = canSeek && (hovering || dragFraction != nil)
        VStack(spacing: 3) {
            GeometryReader { geo in
                let width = geo.size.width
                let fillWidth = max(0, width * liveFraction)
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.18))
                        .frame(height: active ? 5 : 3)
                    Capsule().fill(Color.white)
                        .frame(width: fillWidth, height: active ? 5 : 3)
                    Circle().fill(Color.white)
                        .frame(width: 11, height: 11)
                        .shadow(color: .black.opacity(0.4), radius: 2)
                        .offset(x: min(max(fillWidth - 5.5, -5.5), width - 5.5))
                        .opacity(active ? 1 : 0)
                        .scaleEffect(dragFraction != nil ? 1.15 : 1)
                }
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            guard canSeek, width > 0 else { return }
                            dragFraction = min(max(Double(value.location.x / width), 0), 1)
                        }
                        .onEnded { value in
                            guard canSeek, width > 0 else { dragFraction = nil; return }
                            let f = min(max(Double(value.location.x / width), 0), 1)
                            onSeek(f * duration)
                            dragFraction = nil
                        }
                )
                .onHover { hovering = $0 }
                .animation(.easeOut(duration: 0.12), value: active)
            }
            .frame(height: 14)

            HStack {
                Text(formatTime(dragFraction.map { $0 * duration } ?? position))
                Spacer()
                Text(formatTime(duration))
            }
            .font(.system(size: 10, weight: .medium, design: .rounded).monospacedDigit())
            .foregroundStyle(Color.white.opacity(0.55))
            .padding(.top, -4)
        }
    }
}

// MARK: - Source badge

/// The player's own app icon in the artwork's corner, so it's clear whether
/// Apple Music or Spotify is playing.
private struct SourceBadge: View {
    let source: String

    private static var icons: [String: NSImage] = [:]

    private var icon: NSImage? {
        if let cached = Self.icons[source] { return cached }
        let bundleID = source == "Music" ? "com.apple.Music" : "com.spotify.client"
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else { return nil }
        let image = NSWorkspace.shared.icon(forFile: url.path)
        Self.icons[source] = image
        return image
    }

    var body: some View {
        if let icon {
            Image(nsImage: icon)
                .resizable().interpolation(.high)
                .frame(width: 20, height: 20)
                .shadow(color: .black.opacity(0.5), radius: 2)
                .offset(x: 5, y: 5)
        }
    }
}
