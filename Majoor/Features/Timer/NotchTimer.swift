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

private let timerAccent = NotchUI.green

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
                    .font(.system(size: 11, weight: .medium))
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
                    .transition(.opacity.combined(with: .scale(scale: 0.97)))
            } else {
                idleBody
                    .transition(.opacity.combined(with: .scale(scale: 0.97)))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(NotchUI.spring, value: timer.isActive)
    }

    private var idleBody: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 7) {
                Image(systemName: "timer")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(timerAccent)
                Text("Timer").notchTitle()
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
                ForEach(presets, id: \.self) { m in
                    TimerChip(minutes: Int(m)) { timer.start(minutes: m) }
                }
            }
            Button { timer.startPomodoro() } label: {
                HStack(spacing: 7) {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(timerAccent)
                    Text("Pomodoro")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(NotchUI.label)
                    Spacer(minLength: 4)
                    Text("25 · 5")
                        .font(.system(size: 11, weight: .medium).monospacedDigit())
                        .foregroundStyle(NotchUI.tertiary)
                }
                .padding(.horizontal, 12)
            }
            .buttonStyle(NotchCapsuleStyle(height: 30, horizontalPadding: 0, fullWidth: true))
            .help("25 minutes of focus, then a 5 minute break")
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
        HStack(spacing: 16) {
            ZStack {
                Circle().stroke(Color.white.opacity(0.1), lineWidth: 6)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(timerAccent, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: progress)
                Image(systemName: timerIcon(for: timer.kind))
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(timerAccent)
                    .symbolEffect(.pulse, isActive: !timer.isRunning)
            }
            .frame(width: 78, height: 78)
            .opacity(timer.isRunning ? 1 : 0.6)

            VStack(alignment: .leading, spacing: 6) {
                Text(label)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(NotchUI.secondary)
                    .lineLimit(1)
                Text(timer.remainingText)
                    .font(.system(size: 30, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(NotchUI.label)
                    .opacity(timer.isRunning ? 1 : 0.55)
                    .contentTransition(.numericText(countsDown: true))
                    .animation(.default, value: timer.remainingText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                HStack(spacing: 8) {
                    TimerIconButton(symbol: timer.isRunning ? "pause.fill" : "play.fill", prominent: true,
                                    help: timer.isRunning ? "Pause" : "Resume") {
                        timer.isRunning ? timer.pause() : timer.resume()
                    }
                    TimerIconButton(symbol: "plus", help: "Add a minute") { timer.addMinute() }
                    TimerIconButton(symbol: "xmark", help: "Cancel") { timer.cancel() }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Controls

private struct TimerChip: View {
    let minutes: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("\(minutes)")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                Text("min")
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(NotchUI.tertiary)
            }
        }
        .buttonStyle(NotchCapsuleStyle(height: 30, horizontalPadding: 0, fullWidth: true))
        .help("Start a \(minutes) minute timer")
    }
}

private struct TimerIconButton: View {
    let symbol: String
    var prominent = false
    let help: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(prominent ? Color.black : NotchUI.label)
                .frame(width: 30, height: 30)
                .background(Circle().fill(prominent ? AnyShapeStyle(timerAccent) : AnyShapeStyle(NotchUI.control)))
                .contentShape(Circle())
        }
        .buttonStyle(NotchPressStyle(scale: 0.9))
        .help(help)
    }
}
