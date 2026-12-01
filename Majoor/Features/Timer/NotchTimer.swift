import SwiftUI
import AppKit
import Combine

// MARK: - Controller

@MainActor
final class TimerController: ObservableObject {
    enum Kind: Equatable { case countdown, pomodoroFocus, pomodoroBreak }

    static let shared = TimerController()

    @Published private(set) var isRunning: Bool = false
    @Published private(set) var isActive: Bool = false
    @Published private(set) var kind: Kind = .countdown
    @Published private(set) var remaining: TimeInterval = 0
    @Published private(set) var total: TimeInterval = 0
    @Published private(set) var pomodoroRound: Int = 1
    @Published private(set) var justFinished: Bool = false
    /// Optional name for a countdown ("pasta"), set by the voice assistant.
    @Published private(set) var label: String?

    private var endDate: Date?
    private var ticker: Timer?
    private var finishedWork: DispatchWorkItem?
    private var pomodoroFocusMinutes: Double = 25
    private var pomodoroRestMinutes: Double = 5

    private init() {}

    var remainingText: String {
        let secs = max(0, Int(remaining.rounded(.up)))
        let h = secs / 3600
        let m = (secs % 3600) / 60
        let s = secs % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, s) }
        return String(format: "%02d:%02d", m, s)
    }

    // MARK: Public API

    func start(minutes: Double, label: String? = nil) {
        guard minutes > 0 else { return }
        let trimmed = label?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.label = (trimmed?.isEmpty ?? true) ? nil : trimmed
        kind = .countdown
        pomodoroRound = 1
        begin(duration: minutes * 60)
        Log.info("Timer started: \(minutes) min")
    }

    func startPomodoro(focus: Double = 25, rest: Double = 5) {
        guard focus > 0, rest > 0 else { return }
        label = nil
        pomodoroFocusMinutes = focus
        pomodoroRestMinutes = rest
        pomodoroRound = 1
        kind = .pomodoroFocus
        begin(duration: focus * 60)
        Log.info("Pomodoro started: focus \(focus) / rest \(rest)")
    }

    func pause() {
        guard isActive, isRunning, let end = endDate else { return }
        remaining = max(0, end.timeIntervalSinceNow)
        endDate = nil
        isRunning = false
        stopTicker()
    }

    func resume() {
        guard isActive, !isRunning else { return }
        endDate = Date().addingTimeInterval(remaining)
        isRunning = true
        startTicker()
    }

    func cancel() {
        stopTicker()
        endDate = nil
        isRunning = false
        isActive = false
        remaining = 0
        total = 0
        kind = .countdown
        label = nil
        pomodoroRound = 1
        Log.info("Timer cancelled")
    }

    func addMinute() {
        guard isActive else { return }
        if isRunning, let end = endDate {
            endDate = end.addingTimeInterval(60)
            remaining = max(0, endDate!.timeIntervalSinceNow)
        } else {
            remaining += 60
        }
        total += 60
    }

    // MARK: Internals

    private func begin(duration: TimeInterval) {
        total = duration
        remaining = duration
        endDate = Date().addingTimeInterval(duration)
        isActive = true
        isRunning = true
        startTicker()
    }

    private func startTicker() {
        stopTicker()
        let t = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        RunLoop.main.add(t, forMode: .common)
        ticker = t
    }

    private func stopTicker() {
        ticker?.invalidate()
        ticker = nil
    }

    private func tick() {
        guard isRunning, let end = endDate else { return }
        let left = end.timeIntervalSinceNow
        if left <= 0 {
            remaining = 0
            phaseEnded()
        } else {
            remaining = left
        }
    }

    private func phaseEnded() {
        flashFinished()
        postDoneAlert()
        Log.info("Timer phase ended: \(kind)")
        switch kind {
        case .countdown:
            cancelQuietly()
        case .pomodoroFocus:
            kind = .pomodoroBreak
            let longBreak = pomodoroRound % 4 == 0
            begin(duration: (longBreak ? 15 : pomodoroRestMinutes) * 60)
        case .pomodoroBreak:
            pomodoroRound += 1
            kind = .pomodoroFocus
            begin(duration: pomodoroFocusMinutes * 60)
        }
    }

    private func cancelQuietly() {
        stopTicker()
        endDate = nil
        isRunning = false
        isActive = false
        remaining = 0
        total = 0
    }

    /// "Time's up" drops out of the notch (sound "Glass", gone after 6 s).
    private func postDoneAlert() {
        let title: String, subtitle: String?
        switch kind {
        case .countdown:
            title = label.map { "\($0.prefix(1).uppercased() + $0.dropFirst()) is done" } ?? "Time's up"
            subtitle = total > 0 ? "\(Self.minutesText(total)) timer" : nil
        case .pomodoroFocus:
            let longBreak = pomodoroRound % 4 == 0
            title = "Focus done"
            subtitle = "Take a \(Int(longBreak ? 15 : pomodoroRestMinutes)) min break"
        case .pomodoroBreak:
            title = "Break's over"
            subtitle = "Back to focus · \(Int(pomodoroFocusMinutes)) min"
        }
        NotchAlertCenter.shared.post(NotchAlert(
            id: "timer", kind: .timer, symbol: "timer", tint: NotchAlertTint.done,
            title: title, subtitle: subtitle, duration: 6))
    }

    private static func minutesText(_ seconds: TimeInterval) -> String {
        let m = Int((seconds / 60).rounded())
        return m >= 60 ? "\(m / 60)h\(m % 60 > 0 ? " \(m % 60)m" : "")" : "\(max(1, m)) min"
    }

    private func flashFinished() {
        justFinished = true
        finishedWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            Task { @MainActor in self?.justFinished = false }
        }
        finishedWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 4, execute: work)
    }
}

// MARK: - Shared style

private let timerAccent = Color(red: 0.35, green: 0.85, blue: 0.55)

private func timerIcon(for kind: TimerController.Kind) -> String {
    switch kind {
    case .countdown: return "timer"
    case .pomodoroFocus: return "brain.head.profile"
    case .pomodoroBreak: return "cup.and.saucer"
    }
}

// MARK: - Compact

struct TimerCompactView: View {
    @ObservedObject private var timer = TimerController.shared

    var body: some View {
        if timer.isActive {
            HStack(spacing: 5) {
                Image(systemName: timerIcon(for: timer.kind))
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(timerAccent)
                Text(timer.remainingText)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.white)
            }
            .opacity(timer.isRunning ? 1 : 0.5)
            .frame(height: 22)
        }
    }
}

// MARK: - Expanded

struct TimerExpandedView: View {
    @ObservedObject private var timer = TimerController.shared

    private let presets: [Double] = [5, 10, 15, 25, 45, 60]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if timer.isActive {
                activeBody
            } else {
                idleBody
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 4)
    }

    private var idleBody: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Timer")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    ForEach(presets.prefix(3), id: \.self) { m in
                        TimerChip(title: "\(Int(m))m") { timer.start(minutes: m) }
                    }
                }
                HStack(spacing: 8) {
                    ForEach(presets.suffix(3), id: \.self) { m in
                        TimerChip(title: "\(Int(m))m") { timer.start(minutes: m) }
                    }
                }
                TimerChip(title: "Pomodoro", tint: timerAccent) { timer.startPomodoro() }
            }
        }
    }

    private var label: String {
        switch timer.kind {
        case .countdown: return timer.label.map { $0.prefix(1).uppercased() + $0.dropFirst() } ?? "Timer"
        case .pomodoroFocus: return "Focus · round \(timer.pomodoroRound)"
        case .pomodoroBreak: return "Break"
        }
    }

    private var progress: Double {
        guard timer.total > 0 else { return 0 }
        return min(1, max(0, timer.remaining / timer.total))
    }

    private var activeBody: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: timerIcon(for: timer.kind))
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(timerAccent)
                Text(label)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.55))
                Spacer()
            }
            Text(timer.remainingText)
                .font(.system(size: 28, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.white)
                .opacity(timer.isRunning ? 1 : 0.55)
                .frame(maxWidth: .infinity)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.1))
                    Capsule().fill(timerAccent)
                        .frame(width: geo.size.width * progress)
                }
            }
            .frame(height: 3)
            HStack(spacing: 14) {
                TimerIconButton(symbol: timer.isRunning ? "pause.fill" : "play.fill") {
                    timer.isRunning ? timer.pause() : timer.resume()
                }
                TimerIconButton(symbol: "plus") { timer.addMinute() }
                TimerIconButton(symbol: "xmark") { timer.cancel() }
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Controls

private struct TimerChip: View {
    let title: String
    var tint: Color = .white
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(tint)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color.white.opacity(hovering ? 0.15 : 0.08)))
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
    }
}

private struct TimerIconButton: View {
    let symbol: String
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 34, height: 28)
                .background(Capsule().fill(Color.white.opacity(hovering ? 0.15 : 0.08)))
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
    }
}
