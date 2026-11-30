import SwiftUI

/// Voice-state indicator for the notch: a row of rounded bars.
///
/// - listening: bars follow the live mic level (`AppState.micLevel`)
/// - transcribing / thinking / executing: a low ripple travels across the bars
/// - speaking: a synthetic speech-like bounce (`say` gives no level to meter)
///
/// Each phase has its own colour so the state reads at a glance; listening
/// uses the selected `NotchTheme` gradient.
struct VoiceWaveform: View {
    let phase: AppState.Phase
    let level: Float

    var barCount = 5
    var barWidth: CGFloat = 3
    var spacing: CGFloat = 2.5
    var maxHeight: CGFloat = 16

    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: phase == .idle)) { ctx in
            WaveBars(
                heights: heights(at: ctx.date.timeIntervalSinceReferenceDate),
                barWidth: barWidth,
                spacing: spacing
            )
            .fill(LinearGradient(colors: palette, startPoint: .top, endPoint: .bottom))
            .shadow(color: palette[1].opacity(0.55), radius: 4)
        }
        .frame(width: CGFloat(barCount) * barWidth + CGFloat(barCount - 1) * spacing,
               height: maxHeight)
        .animation(.easeInOut(duration: 0.25), value: phase)
        .accessibilityLabel(Text(accessibilityText))
    }

    // MARK: - Bar heights (fractions of maxHeight, 0…1)

    /// Centre bars react more than the edges, like a voice memo meter.
    private var envelope: [Double] {
        (0..<barCount).map { i in
            let mid = Double(barCount - 1) / 2
            let d = abs(Double(i) - mid) / max(mid, 1)
            return 1.0 - 0.45 * d
        }
    }

    private func heights(at t: Double) -> [Double] {
        let minH = 0.18
        return (0..<barCount).map { i in
            let fi = Double(i)
            let amp: Double
            switch phase {
            case .idle:
                amp = 0
            case .listening:
                // Live level with a little per-bar shimmer so it never looks static.
                let jitter = 0.78 + 0.22 * sin(t * 11 + fi * 1.9)
                amp = Double(level) * envelope[i] * jitter
            case .transcribing, .thinking, .executing:
                amp = 0.32 * (0.5 + 0.5 * sin(t * 6.5 - fi * 0.95))
            case .speaking:
                let a = abs(sin(t * 7.3 + fi * 1.3))
                let b = 0.6 + 0.4 * sin(t * 2.9 + fi * 0.7)
                amp = 0.75 * a * b * envelope[i]
            }
            return minH + (1 - minH) * min(1, amp)
        }
    }

    // MARK: - Colours

    private var palette: [Color] {
        switch phase {
        case .idle, .listening:
            // Listening follows the user's theme; the other phases keep fixed
            // colours so the state still reads at a glance.
            return theme.gradient
        case .transcribing:
            return [Color(red: 0.84, green: 0.58, blue: 1.0),
                    Color(red: 0.58, green: 0.31, blue: 0.94),
                    Color(red: 0.36, green: 0.19, blue: 0.75)]
        case .thinking:
            return [Color(red: 1.0, green: 0.70, blue: 0.62),
                    Color(red: 1.0, green: 0.42, blue: 0.51),
                    Color(red: 0.84, green: 0.22, blue: 0.38)]
        case .executing:
            return [Color(red: 0.62, green: 1.0, blue: 0.82),
                    Color(red: 0.25, green: 0.88, blue: 0.62),
                    Color(red: 0.0, green: 0.60, blue: 0.42)]
        case .speaking:
            return [Color(red: 1.0, green: 0.94, blue: 0.52),
                    Color(red: 1.0, green: 0.76, blue: 0.22),
                    Color(red: 0.84, green: 0.50, blue: 0.10)]
        }
    }

    private var accessibilityText: String {
        switch phase {
        case .idle: return "Idle"
        case .listening: return "Listening"
        case .transcribing: return "Transcribing"
        case .thinking: return "Thinking"
        case .executing: return "Working"
        case .speaking: return "Speaking"
        }
    }
}

/// Vertically centred capsule bars. Heights are fractions of the rect height.
private struct WaveBars: Shape {
    let heights: [Double]
    let barWidth: CGFloat
    let spacing: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        for (i, h) in heights.enumerated() {
            let barH = max(barWidth, rect.height * h)
            let x = rect.minX + CGFloat(i) * (barWidth + spacing)
            let r = CGRect(x: x, y: rect.midY - barH / 2, width: barWidth, height: barH)
            p.addRoundedRect(in: r, cornerSize: CGSize(width: barWidth / 2, height: barWidth / 2))
        }
        return p
    }
}
