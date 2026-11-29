import AppKit
import SwiftUI

/// "I'm recording": one switch that hides the notch from screen sharing and
/// recordings, shows the prompter if a script is loaded, puts a take timer on
/// the pill, and silences Majoor's spoken replies so they don't end up in the take.
@MainActor
final class RecordingModeController: ObservableObject {
    static let shared = RecordingModeController()

    @Published private(set) var isOn = false
    @Published private(set) var takeNumber = 0
    @Published private(set) var takeStart: Date?
    @Published private(set) var elapsedText = "0:00"

    /// Hide the notch window from Zoom, Meet, QuickTime, etc. while recording.
    @Published var hideFromCapture: Bool {
        didSet { defaults.set(hideFromCapture, forKey: Keys.hide) }
    }
    /// Show the loaded script when recording mode turns on.
    @Published var showPrompterOnStart: Bool {
        didSet { defaults.set(showPrompterOnStart, forKey: Keys.showPrompter) }
    }

    /// True when the notch window should be excluded from screen capture.
    var shouldHideFromCapture: Bool { isOn && hideFromCapture }

    private let defaults = UserDefaults.standard
    private var timer: Timer?

    private enum Keys {
        static let hide = "recording.hideFromCapture"
        static let showPrompter = "recording.showPrompterOnStart"
    }

    private init() {
        let d = UserDefaults.standard
        hideFromCapture = d.object(forKey: Keys.hide) as? Bool ?? true
        showPrompterOnStart = d.object(forKey: Keys.showPrompter) as? Bool ?? true
    }

    func toggle() { isOn ? stop() : start() }

    func start() {
        guard !isOn else { return }
        isOn = true
        takeNumber = 1
        takeStart = Date()
        updateElapsed()
        startTimer()
        Speaker.stop()
        let prompter = PrompterController.shared
        if showPrompterOnStart, prompter.hasScript, !prompter.isActive {
            prompter.show()
        }
        Log.info("Recording mode on (hide from capture: \(hideFromCapture)).")
    }

    func stop() {
        guard isOn else { return }
        isOn = false
        timer?.invalidate()
        timer = nil
        takeStart = nil
        elapsedText = "0:00"
        Log.info("Recording mode off.")
    }

    /// Restart the take timer and rewind the script.
    func newTake() {
        guard isOn else { return }
        takeNumber += 1
        takeStart = Date()
        updateElapsed()
        if PrompterController.shared.isActive { PrompterController.shared.restart() }
    }

    private func startTimer() {
        timer?.invalidate()
        let t = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.updateElapsed() }
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func updateElapsed() {
        guard let start = takeStart else { elapsedText = "0:00"; return }
        let s = Int(Date().timeIntervalSince(start))
        elapsedText = s >= 3600
            ? String(format: "%d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
            : String(format: "%d:%02d", s / 60, s % 60)
    }
}

/// Collapsed pill: pulsing red dot + take timer.
struct RecordingCompactView: View {
    @ObservedObject private var rec = RecordingModeController.shared
    @State private var pulse = false

    var body: some View {
        if rec.isOn {
            HStack(spacing: 5) {
                Circle()
                    .fill(Color.red)
                    .frame(width: 7, height: 7)
                    .opacity(pulse ? 0.35 : 1)
                    .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: pulse)
                    .onAppear { pulse = true }
                Text(rec.elapsedText)
                    .font(.system(size: 11, weight: .semibold, design: .rounded).monospacedDigit())
                    .foregroundStyle(.white)
            }
            .frame(height: 22)
        }
    }
}

/// Expanded header button: "● Record" when off, "■ Take 2 · 1:23" when on.
struct RecordingToggleButton: View {
    @ObservedObject private var rec = RecordingModeController.shared

    var body: some View {
        HStack(spacing: 4) {
            if rec.isOn {
                Button { rec.newTake() } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.7))
                }
                .buttonStyle(.plain)
                .help("New take")
            }
            Button { rec.toggle() } label: {
                HStack(spacing: 5) {
                    Image(systemName: rec.isOn ? "stop.fill" : "record.circle")
                        .font(.system(size: 10, weight: .bold))
                    Text(rec.isOn ? "Take \(rec.takeNumber) · \(rec.elapsedText)" : "Record")
                        .font(.system(size: 11, weight: .semibold, design: .rounded).monospacedDigit())
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .foregroundStyle(.white)
                .background(Capsule().fill(rec.isOn ? Color.red.opacity(0.85) : Color.white.opacity(0.08)))
            }
            .buttonStyle(.plain)
            .help(rec.isOn ? "Stop recording mode" : "Recording mode: hide the notch from screen share and show your script")
        }
    }
}
