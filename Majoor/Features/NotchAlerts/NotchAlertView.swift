import SwiftUI

/// The one alert style: icon (or battery / progress ring), caption, title,
/// subtitle, optional live countdown, close button and action buttons.
/// Drops out of the collapsed notch.
struct NotchAlertView: View {
    @ObservedObject private var center = NotchAlertCenter.shared
    static let width: CGFloat = 360

    var body: some View {
        if let alert = center.current {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    NotchAlertIcon(alert: alert, size: 30)
                    VStack(alignment: .leading, spacing: 1) {
                        if let eyebrow = alert.eyebrow {
                            Text(eyebrow)
                                .font(.system(size: 10, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white.opacity(0.5))
                                .lineLimit(1)
                        }
                        Text(alert.title)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                            .lineLimit(2)
                        if let subtitle = alert.subtitle {
                            Text(subtitle)
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.6))
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                    }
                    Spacer(minLength: 0)
                    if let to = alert.countdownTo {
                        NotchAlertCountdown(to: to, tint: alert.tint)
                    }
                    if alert.showsClose {
                        Button { center.dismiss(id: alert.id) } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.5))
                                .frame(width: 18, height: 18)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .help("Dismiss")
                    }
                }
                if !alert.actions.isEmpty {
                    HStack(spacing: 8) {
                        ForEach(alert.actions) { action in
                            NotchAlertButton(action: action, tint: alert.tint, height: 26) {
                                center.perform(action, on: alert.id)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 14)
            .frame(width: Self.width)
            .id(alert.id)
            .transition(.opacity)
        }
    }
}

/// One-line version shown above the content while the island is expanded.
/// The expanded panel is a fixed box, so a full card must never stack on
/// top of it (see NotchPanel).
struct NotchAlertStrip: View {
    @ObservedObject private var center = NotchAlertCenter.shared

    var body: some View {
        if let alert = center.current {
            HStack(spacing: 8) {
                NotchAlertIcon(alert: alert, size: 20)
                Text(alert.title)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                if let subtitle = alert.subtitle ?? alert.eyebrow {
                    Text(subtitle)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.55))
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                Spacer(minLength: 4)
                if let to = alert.countdownTo {
                    NotchAlertCountdown(to: to, tint: alert.tint)
                }
                ForEach(alert.actions) { action in
                    NotchAlertButton(action: action, tint: alert.tint, height: 22) {
                        center.perform(action, on: alert.id)
                    }
                    .fixedSize()
                }
                if alert.showsClose {
                    Button { center.dismiss(id: alert.id) } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.5))
                            .frame(width: 16, height: 16)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help("Dismiss")
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.white.opacity(0.06)))
        }
    }
}

struct NotchAlertIcon: View {
    let alert: NotchAlert
    let size: CGFloat

    var body: some View {
        ZStack {
            switch alert.accessory {
            case .battery(let percent, let charging):
                ring(Double(percent) / 100)
                if size >= 26 {
                    Text("\(percent)")
                        .font(.system(size: size * 0.32, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                } else {
                    Image(systemName: charging ? "bolt.fill" : "battery.25")
                        .font(.system(size: size * 0.42, weight: .bold))
                        .foregroundStyle(alert.tint)
                }
            case .progress(let value):
                ring(value)
                symbol(scale: 0.42)
            case nil:
                if let image = alert.image {
                    Image(nsImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: size, height: size)
                } else {
                    Circle().fill(alert.tint.opacity(0.18))
                    symbol(scale: 0.46)
                }
            }
        }
        .frame(width: size, height: size)
    }

    private func ring(_ value: Double) -> some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.14), lineWidth: max(2, size * 0.1))
            Circle()
                .trim(from: 0, to: max(0.02, min(1, value)))
                .stroke(alert.tint, style: StrokeStyle(lineWidth: max(2, size * 0.1), lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .padding(max(1, size * 0.05))
    }

    @ViewBuilder
    private func symbol(scale: CGFloat) -> some View {
        let image = Image(systemName: alert.symbol)
            .font(.system(size: size * scale, weight: .semibold))
            .foregroundStyle(alert.tint)
        if alert.bounces, #available(macOS 15, *) {
            image.symbolEffect(.bounce, options: .repeating.speed(0.5))
        } else if alert.bounces {
            image.symbolEffect(.pulse, options: .repeating)
        } else {
            image
        }
    }
}

/// "0:42" until the date, then "now". Ticks once a second only while shown.
struct NotchAlertCountdown: View {
    let to: Date
    let tint: Color

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let left = to.timeIntervalSince(context.date)
            Text(Self.text(left))
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(left <= 0 ? tint : .white.opacity(0.85))
        }
    }

    static func text(_ left: TimeInterval) -> String {
        guard left > 0 else { return "now" }
        let s = Int(left.rounded(.up))
        if s >= 3600 { return "\(s / 3600)h \((s % 3600) / 60)m" }
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}

struct NotchAlertButton: View {
    let action: NotchAlert.Action
    let tint: Color
    let height: CGFloat
    let run: () -> Void

    var body: some View {
        let filled = action.style == .primary
        Button(action: run) {
            Text(action.title)
                .font(.system(size: height > 24 ? 12 : 11, weight: .semibold, design: .rounded))
                .foregroundStyle(filled ? Color.black : Color.white)
                .lineLimit(1)
                .padding(.horizontal, 10)
                .frame(maxWidth: height > 24 ? .infinity : nil)
                .frame(height: height)
                .background(Capsule().fill(filled ? tint : Color.white.opacity(0.12)))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Fixed status colours (never the theme).
enum NotchAlertTint {
    static let reminder = Color(red: 1.0, green: 0.78, blue: 0.3)
    static let done = Color(red: 0.35, green: 0.85, blue: 0.55)
    static let meeting = Color(red: 0.4, green: 0.68, blue: 1.0)
    static let device = Color(red: 0.62, green: 0.72, blue: 1.0)
    static let warning = Color(red: 1.0, green: 0.62, blue: 0.2)
    static let critical = Color(red: 1.0, green: 0.36, blue: 0.33)
    static let neutral = Color.white.opacity(0.85)
}
