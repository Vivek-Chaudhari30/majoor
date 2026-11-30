import AppKit
import AVFoundation
import SwiftUI

// MARK: - Voice activity

/// Listens to the microphone level on-device (nothing leaves the Mac) and
/// reports whether the user is currently talking. Used to scroll the prompter
/// only while you speak.
final class VoiceActivityMonitor {
    /// Minimum level that can ever count as speech, in dBFS.
    var thresholdDB: Float = -50
    /// Speech must be at least this far above the room's background noise.
    var marginDB: Float = 12
    /// Running estimate of the background noise level, in dBFS. Falls quickly
    /// to quieter levels and rises slowly, and only while nobody is talking.
    private(set) var noiseFloor: Float = -60
    /// How long speech "sticks" after the level drops, so short gaps between
    /// words don't stop the scroll.
    var hangover: TimeInterval = 0.7

    var onChange: ((Bool) -> Void)?
    var onLevel: ((Float) -> Void)?

    private var engine: AVAudioEngine?
    private var lastLoud = Date.distantPast
    private var speaking = false

    var isRunning: Bool { engine != nil }

    func start() {
        guard engine == nil else { return }
        guard AVCaptureDevice.authorizationStatus(for: .audio) == .authorized else {
            Log.warn("Prompter: microphone not authorized; voice pacing disabled.")
            return
        }
        let engine = AVAudioEngine()
        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.channelCount > 0, format.sampleRate > 0 else {
            Log.warn("Prompter: no microphone input available.")
            return
        }
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            guard let self, let data = buffer.floatChannelData?[0] else { return }
            let n = Int(buffer.frameLength)
            guard n > 0 else { return }
            var sum: Float = 0
            for i in 0..<n { sum += data[i] * data[i] }
            let rms = sqrt(sum / Float(n))
            let db = 20 * log10(max(rms, 0.000_001))
            self.process(db: db)
        }
        do {
            try engine.start()
            self.engine = engine
            Log.info("Prompter: voice pacing on.")
        } catch {
            input.removeTap(onBus: 0)
            Log.error("Prompter: mic engine failed: \(error.localizedDescription)")
        }
    }

    func stop() {
        guard let engine else { return }
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        self.engine = nil
        if speaking {
            speaking = false
            DispatchQueue.main.async { self.onChange?(false) }
        }
    }

    private func process(db: Float) {
        let now = Date()
        let threshold = max(thresholdDB, noiseFloor + marginDB)
        if db > threshold {
            lastLoud = now
        } else if db < noiseFloor {
            noiseFloor += (db - noiseFloor) * 0.2
        } else {
            noiseFloor += (db - noiseFloor) * 0.01
        }
        let isSpeaking = now.timeIntervalSince(lastLoud) < hangover
        DispatchQueue.main.async {
            self.onLevel?(db)
            if isSpeaking != self.speaking {
                self.speaking = isSpeaking
                self.onChange?(isSpeaking)
            }
        }
    }
}

// MARK: - Controller

/// Plays a note as a teleprompter in the notch, right under the camera.
/// `[bracketed text]` is a stage direction: shown to you in a different style,
/// never read as part of the script.
@MainActor
final class PrompterController: ObservableObject {
    struct Segment: Identifiable, Equatable {
        let id = UUID()
        let text: String
        let isDirection: Bool
    }

    enum FontChoice: String, CaseIterable, Identifiable {
        case system = "System", rounded = "Rounded", serif = "Serif", mono = "Mono"
        var id: String { rawValue }
    }

    static let shared = PrompterController()

    // Script
    @Published private(set) var noteID: UUID?
    @Published private(set) var title = ""
    @Published private(set) var segments: [Segment] = []

    // Playback
    @Published private(set) var isActive = false      // prompter is on screen
    @Published private(set) var isPlaying = false     // not paused by the user
    @Published private(set) var isSpeaking = false    // mic hears you (voice pacing)
    @Published private(set) var countdown: Int?       // 3, 2, 1 before scrolling
    @Published private(set) var offset: CGFloat = 0
    @Published private(set) var reachedEnd = false

    // Settings (persisted)
    @Published var speed: Double { didSet { defaults.set(speed, forKey: Keys.speed) } }
    @Published var fontSize: Double { didSet { defaults.set(fontSize, forKey: Keys.fontSize) } }
    @Published var font: FontChoice { didSet { defaults.set(font.rawValue, forKey: Keys.font) } }
    @Published var voicePaced: Bool {
        didSet {
            defaults.set(voicePaced, forKey: Keys.voicePaced)
            updateVoiceMonitor()
        }
    }

    /// Latest mic level in dBFS (not published: updates ~40x/second).
    private(set) var micLevel: Float = -160
    /// Estimated background noise level in dBFS.
    var noiseFloor: Float { voice.noiseFloor }

    /// Height of the rendered script, reported by the view.
    var contentHeight: CGFloat = 0
    /// Height of the visible prompter window.
    let viewportHeight: CGFloat = 150

    var hasScript: Bool { !segments.isEmpty }
    /// Whether the text is moving right now.
    var isScrolling: Bool { isActive && isPlaying && countdown == nil && (!voicePaced || isSpeaking) }

    static let speedRange: ClosedRange<Double> = 5...150
    static let fontSizeRange: ClosedRange<Double> = 14...48

    private let defaults = UserDefaults.standard
    private let voice = VoiceActivityMonitor()
    private var ticker: Timer?
    private var countdownTimer: Timer?
    private var lastTick = Date()

    private enum Keys {
        static let speed = "prompter.speed"
        static let fontSize = "prompter.fontSize"
        static let font = "prompter.font"
        static let voicePaced = "prompter.voicePaced"
    }

    private init() {
        let d = UserDefaults.standard
        speed = d.object(forKey: Keys.speed) as? Double ?? 30
        fontSize = d.object(forKey: Keys.fontSize) as? Double ?? 24
        font = FontChoice(rawValue: d.string(forKey: Keys.font) ?? "") ?? .rounded
        voicePaced = d.object(forKey: Keys.voicePaced) as? Bool ?? true
        voice.onChange = { [weak self] speaking in
            MainActor.assumeIsolated { self?.isSpeaking = speaking }
        }
        voice.onLevel = { [weak self] db in
            MainActor.assumeIsolated { self?.micLevel = db }
        }
    }

    // MARK: Script

    /// Load a note as the current script without showing it.
    func load(noteID: UUID) {
        guard let note = NotesStore.shared.note(noteID) else { return }
        self.noteID = noteID
        title = note.title
        segments = Self.parse(note.text)
        offset = 0
        reachedEnd = false
    }

    /// "Play this note": load, show, count down, scroll.
    func start(noteID: UUID) {
        load(noteID: noteID)
        guard hasScript else { return }
        show()
        beginCountdown()
    }

    /// Show the loaded script, paused at its current position.
    func show() {
        guard hasScript else { return }
        isActive = true
        startTicker()
        updateVoiceMonitor()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            NotchState.shared.isExpanded = false
        }
    }

    func stop() {
        countdownTimer?.invalidate()
        countdownTimer = nil
        countdown = nil
        isPlaying = false
        isActive = false
        ticker?.invalidate()
        ticker = nil
        updateVoiceMonitor()
    }

    // MARK: Transport

    func togglePlay() { isPlaying ? pause() : play() }

    func play() {
        guard isActive else { return }
        if reachedEnd { restart(); return }
        isPlaying = true
    }

    func pause() { isPlaying = false }

    func restart() {
        offset = 0
        reachedEnd = false
        beginCountdown()
    }

    /// Jump back about two lines.
    func jumpBack() {
        offset = max(0, offset - CGFloat(fontSize) * 2.6)
        reachedEnd = false
    }

    func faster() { speed = min(Self.speedRange.upperBound, speed + 5) }
    func slower() { speed = max(Self.speedRange.lowerBound, speed - 5) }
    func bigger() { fontSize = min(Self.fontSizeRange.upperBound, fontSize + 2) }
    func smaller() { fontSize = max(Self.fontSizeRange.lowerBound, fontSize - 2) }

    // MARK: Internals

    private func beginCountdown() {
        countdownTimer?.invalidate()
        isPlaying = false
        countdown = 3
        let t = Timer(timeInterval: 1, repeats: true) { [weak self] timer in
            MainActor.assumeIsolated {
                guard let self else { timer.invalidate(); return }
                if let c = self.countdown, c > 1 {
                    self.countdown = c - 1
                } else {
                    self.countdown = nil
                    self.isPlaying = true
                    timer.invalidate()
                }
            }
        }
        RunLoop.main.add(t, forMode: .common)
        countdownTimer = t
    }

    private func startTicker() {
        guard ticker == nil else { return }
        lastTick = Date()
        let t = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        RunLoop.main.add(t, forMode: .common)
        ticker = t
    }

    private func tick() {
        let now = Date()
        let dt = min(now.timeIntervalSince(lastTick), 0.1)
        lastTick = now
        guard isScrolling else { return }
        let maxOffset = max(0, contentHeight - viewportHeight * 0.35)
        let next = offset + CGFloat(speed * dt)
        if next >= maxOffset, contentHeight > 0 {
            offset = maxOffset
            isPlaying = false
            reachedEnd = true
        } else {
            offset = next
        }
    }

    private func updateVoiceMonitor() {
        if isActive && voicePaced {
            voice.start()
        } else {
            voice.stop()
            isSpeaking = false
        }
    }

    /// Splits text into script and `[stage direction]` segments.
    static func parse(_ text: String) -> [Segment] {
        var result: [Segment] = []
        var current = ""
        var inDirection = false
        for ch in text {
            if ch == "[" && !inDirection {
                if !current.isEmpty { result.append(Segment(text: current, isDirection: false)) }
                current = "["
                inDirection = true
            } else if ch == "]" && inDirection {
                current.append("]")
                result.append(Segment(text: current, isDirection: true))
                current = ""
                inDirection = false
            } else {
                current.append(ch)
            }
        }
        if !current.isEmpty { result.append(Segment(text: current, isDirection: inDirection)) }
        return result.filter { !$0.text.isEmpty }
    }

    func swiftUIFont(size: Double? = nil) -> Font {
        let s = CGFloat(size ?? fontSize)
        switch font {
        case .system: return .system(size: s, weight: .medium)
        case .rounded: return .system(size: s, weight: .medium, design: .rounded)
        case .serif: return .system(size: s, weight: .regular, design: .serif)
        case .mono: return .system(size: s, weight: .regular, design: .monospaced)
        }
    }
}

// MARK: - Shared styling

private let directionColor = Color(red: 1, green: 0.62, blue: 0.25)

private func styledScript(_ segments: [PrompterController.Segment]) -> Text {
    segments.reduce(Text("")) { acc, seg in
        if seg.isDirection {
            return acc + Text(seg.text).italic().foregroundColor(directionColor.opacity(0.85))
        }
        return acc + Text(seg.text).foregroundColor(.white)
    }
}

private struct IconButton: View {
    let symbol: String
    var size: CGFloat = 12
    var tint: Color = .white
    var help: String = ""
    let action: () -> Void
    @State private var hover = false

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: size, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 24, height: 22)
                .background(RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(hover ? 0.12 : 0)))
        }
        .buttonStyle(.plain)
        .onHover { hover = $0 }
        .help(help)
    }
}

// MARK: - Live prompter (shown in the notch while active)

/// The scrolling script, right under the camera, with a slim control strip.
struct PrompterView: View {
    @ObservedObject private var p = PrompterController.shared
    @ObservedObject private var player = NowPlayingController.shared

    static let width: CGFloat = 560

    var body: some View {
        VStack(spacing: 8) {
            ZStack(alignment: .top) {
                styledScript(p.segments)
                    .font(p.swiftUIFont())
                    .lineSpacing(CGFloat(p.fontSize) * 0.3)
                    .multilineTextAlignment(.center)
                    .frame(width: Self.width - 20)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, p.viewportHeight * 0.6)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { h in
                        PrompterController.shared.contentHeight = h
                    }
                    .offset(y: -p.offset)
                    .frame(width: Self.width - 20, height: p.viewportHeight, alignment: .top)

                if let c = p.countdown {
                    Text("\(c)")
                        .font(.system(size: 56, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.black.opacity(0.55))
                        .transition(.opacity)
                }
            }
            .frame(width: Self.width - 20, height: p.viewportHeight)
            .clipped()
            .mask(
                LinearGradient(stops: [
                    .init(color: .black, location: 0),
                    .init(color: .black, location: 0.72),
                    .init(color: .clear, location: 1),
                ], startPoint: .top, endPoint: .bottom)
            )
            .contentShape(Rectangle())
            .onTapGesture { p.togglePlay() }

            controls
        }
        .frame(width: Self.width)
    }

    private var controls: some View {
        HStack(spacing: 4) {
            IconButton(symbol: p.isPlaying ? "pause.fill" : "play.fill", help: "Play / pause (space)") { p.togglePlay() }
            IconButton(symbol: "gobackward", help: "Back two lines") { p.jumpBack() }
            IconButton(symbol: "arrow.counterclockwise", help: "Restart") { p.restart() }

            divider
            IconButton(symbol: "tortoise.fill", size: 11, help: "Slower (↓)") { p.slower() }
            Text("\(Int(p.speed))")
                .font(.system(size: 10, weight: .medium, design: .rounded).monospacedDigit())
                .foregroundStyle(.white.opacity(0.6))
                .frame(width: 24)
            IconButton(symbol: "hare.fill", size: 11, help: "Faster (↑)") { p.faster() }

            divider
            IconButton(symbol: "textformat.size.smaller", size: 11, help: "Smaller text") { p.smaller() }
            IconButton(symbol: "textformat.size.larger", size: 11, help: "Larger text") { p.bigger() }

            divider
            IconButton(symbol: p.voicePaced ? "mic.fill" : "mic.slash",
                       tint: p.voicePaced ? (p.isSpeaking ? Color.green : .white) : .white.opacity(0.5),
                       help: p.voicePaced ? "Scrolls only while you talk" : "Scrolls continuously") {
                p.voicePaced.toggle()
            }

            if player.track != nil {
                divider
                IconButton(symbol: "backward.fill", size: 10, help: "Previous track") { player.previous() }
                IconButton(symbol: (player.track?.isPlaying ?? false) ? "pause.fill" : "play.fill",
                           size: 10, help: "Play / pause music") { player.playPause() }
                IconButton(symbol: "forward.fill", size: 10, help: "Next track") { player.next() }
            }

            Spacer(minLength: 4)
            Text(statusText)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.45))
                .lineLimit(1)
            IconButton(symbol: "xmark", size: 11, help: "Stop the script") { p.stop() }
        }
        .padding(.horizontal, 6)
    }

    private var divider: some View {
        Rectangle().fill(Color.white.opacity(0.12)).frame(width: 1, height: 14).padding(.horizontal, 2)
    }

    private var statusText: String {
        if p.countdown != nil { return "Get ready" }
        if p.reachedEnd { return "End" }
        if !p.isPlaying { return "Paused" }
        if p.voicePaced && !p.isSpeaking { return "Waiting for you" }
        return p.title
    }
}

// MARK: - Prompter tab (pick a script, settings, recording mode)

struct PrompterSetupView: View {
    @ObservedObject private var p = PrompterController.shared
    @ObservedObject private var notes = NotesStore.shared
    @ObservedObject private var rec = RecordingModeController.shared
    @State private var selected: UUID?

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            scriptList.frame(width: 290)
            // Divider as an overlay: a bare Rectangle in an HStack is
            // vertically greedy and stretched the card to the full panel.
            settings
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 14)
                .overlay(alignment: .leading) {
                    Rectangle().fill(Color.white.opacity(0.08)).frame(width: 1)
                }
        }
        .onAppear { if selected == nil { selected = p.noteID ?? notes.notes.first?.id } }
    }

    private var scriptList: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Scripts").font(.system(size: 13, weight: .semibold, design: .rounded))
                Spacer()
                Button {
                    let note = notes.create(text: "Hi, I'm… [pause]\n\nToday I want to show you…")
                    selected = note.id
                    NotchState.shared.tab = .notes
                } label: {
                    Image(systemName: "plus").font(.system(size: 11, weight: .semibold))
                }
                .buttonStyle(.plain)
                .help("New script (opens Notes)")
            }
            if notes.notes.isEmpty {
                Text("Write a script in Notes, then play it here.\nText in [brackets] shows only to you.")
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(.white.opacity(0.55))
                    .frame(maxWidth: .infinity, minHeight: 120, alignment: .center)
                    .multilineTextAlignment(.center)
            } else {
                ScrollView {
                    VStack(spacing: 2) {
                        ForEach(notes.notes) { note in
                            scriptRow(note)
                        }
                    }
                }
                .frame(maxHeight: 190)
            }
        }
    }

    private func scriptRow(_ note: QuickNote) -> some View {
        let isSelected = selected == note.id
        return HStack(spacing: 8) {
            Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                .font(.system(size: 10))
                .foregroundStyle(isSelected ? .white : .white.opacity(0.4))
            VStack(alignment: .leading, spacing: 1) {
                Text(note.title).font(.system(size: 12, weight: .medium, design: .rounded)).lineLimit(1)
                Text(preview(note.text))
                    .font(.system(size: 10, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            Button { p.start(noteID: note.id) } label: {
                Image(systemName: "play.fill").font(.system(size: 10))
            }
            .buttonStyle(.plain)
            .help("Start this script")
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color.white.opacity(isSelected ? 0.10 : 0)))
        .contentShape(Rectangle())
        .onTapGesture { selected = note.id }
    }

    private func preview(_ text: String) -> String {
        let words = text.split(whereSeparator: \.isWhitespace).count
        let minutes = max(1, Int((Double(words) / 150).rounded()))
        return "\(words) words · ~\(minutes) min"
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("Prompter").font(.system(size: 13, weight: .semibold, design: .rounded))

            sliderRow("Speed", value: $p.speed, range: PrompterController.speedRange, label: "\(Int(p.speed))")
            sliderRow("Size", value: $p.fontSize, range: PrompterController.fontSizeRange, label: "\(Int(p.fontSize))")

            Picker("", selection: $p.font) {
                ForEach(PrompterController.FontChoice.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .controlSize(.small)

            Toggle("Scroll only while I talk", isOn: $p.voicePaced)
                .toggleStyle(.checkbox)
                .font(.system(size: 11, design: .rounded))

            Button {
                if let id = selected { p.start(noteID: id) }
            } label: {
                Label("Start script", systemImage: "play.fill")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .foregroundStyle(.black)
                    .background(Capsule().fill(Color.white.opacity(selected == nil ? 0.3 : 0.9)))
            }
            .buttonStyle(.plain)
            .disabled(selected == nil)

            Rectangle().fill(Color.white.opacity(0.08)).frame(height: 1)

            // Recording mode (was the Record button in the notch header).
            HStack(spacing: 8) {
                Button {
                    if !rec.isOn, let id = selected, !p.hasScript { p.load(noteID: id) }
                    rec.toggle()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: rec.isOn ? "stop.fill" : "record.circle")
                            .font(.system(size: 11, weight: .semibold))
                        Text(rec.isOn ? "Stop · take \(rec.takeNumber) · \(rec.elapsedText)" : "Record")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 24)
                    .foregroundStyle(.white)
                    .background(Capsule().fill(rec.isOn ? Color.red.opacity(0.85) : Color.white.opacity(0.12)))
                }
                .buttonStyle(.plain)
                .help("Recording mode: hides Majoor from screen sharing while you record in another app")
                if rec.isOn {
                    Button { rec.newTake() } label: {
                        Label("New take", systemImage: "arrow.counterclockwise")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .padding(.horizontal, 10)
                            .frame(height: 24)
                            .background(Capsule().fill(Color.white.opacity(0.12)))
                    }
                    .buttonStyle(.plain)
                }
            }
            Toggle("Hide the notch from screen sharing", isOn: $rec.hideFromCapture)
                .toggleStyle(.checkbox)
                .font(.system(size: 11, design: .rounded))
            Toggle("Show the prompter when recording starts", isOn: $rec.showPrompterOnStart)
                .toggleStyle(.checkbox)
                .font(.system(size: 11, design: .rounded))
        }
    }

    private func sliderRow(_ title: String, value: Binding<Double>, range: ClosedRange<Double>, label: String) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.system(size: 11, design: .rounded))
                .foregroundStyle(.white.opacity(0.7))
                .frame(width: 38, alignment: .leading)
            Slider(value: value, in: range).controlSize(.mini)
            Text(label)
                .font(.system(size: 10, design: .rounded).monospacedDigit())
                .foregroundStyle(.white.opacity(0.55))
                .frame(width: 26, alignment: .trailing)
        }
    }
}
