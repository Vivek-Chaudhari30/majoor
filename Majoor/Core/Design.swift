import AppKit
import SwiftUI

/// Shared visual language for everything drawn inside the notch island.
///
/// The island itself is opaque black (see `NotchView`); everything on top of
/// it uses these tokens so cards, controls and text read as one system, the
/// way Control Center and the Dynamic Island do: one typeface (SF Pro, rounded
/// only for big numerals), four text levels, hairline-edged cards, soft
/// press / hover feedback and one spring for motion.
enum NotchUI {
    // MARK: Text levels (on black)

    static let label = Color.white.opacity(0.94)
    static let secondary = Color.white.opacity(0.6)
    static let tertiary = Color.white.opacity(0.38)
    static let quaternary = Color.white.opacity(0.2)

    // MARK: Fills

    /// Resting fill for buttons, chips and fields.
    static let control = Color.white.opacity(0.08)
    /// Fill for the same while hovered.
    static let controlHover = Color.white.opacity(0.14)
    /// Hairline separators inside cards.
    static let separator = Color.white.opacity(0.08)

    // MARK: Geometry

    static let cardRadius: CGFloat = 18
    static let innerRadius: CGFloat = 10
    static let cardPadding: CGFloat = 14

    // MARK: Motion

    /// The one spring used for state changes inside the island.
    static let spring = Animation.spring(response: 0.36, dampingFraction: 0.86)
    static let quick = Animation.easeOut(duration: 0.14)

    // MARK: Status colours (never follow the theme)

    static let green = Color(red: 0.30, green: 0.84, blue: 0.50)
    static let amber = Color(red: 1.0, green: 0.72, blue: 0.25)
    static let red = Color(red: 1.0, green: 0.36, blue: 0.33)
    static let blue = Color(red: 0.36, green: 0.62, blue: 1.0)
}

// MARK: - Card

/// The surface every notch card sits on: a faint top-lit fill with a
/// hairline edge, so cards separate from the black island without a box.
struct NotchCardBackground: View {
    var radius: CGFloat = NotchUI.cardRadius

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        shape
            .fill(LinearGradient(colors: [Color.white.opacity(0.075), Color.white.opacity(0.045)],
                                 startPoint: .top, endPoint: .bottom))
            .overlay(
                shape.strokeBorder(
                    LinearGradient(colors: [Color.white.opacity(0.11), Color.white.opacity(0.035)],
                                   startPoint: .top, endPoint: .bottom),
                    lineWidth: 0.75)
            )
    }
}

extension View {
    /// Pads the content and puts it on a standard notch card.
    func notchCard(padding: CGFloat = NotchUI.cardPadding, radius: CGFloat = NotchUI.cardRadius) -> some View {
        self
            .padding(padding)
            .background(NotchCardBackground(radius: radius))
    }

    /// Standard card title: 13 pt semibold, primary label colour.
    func notchTitle() -> some View {
        self.font(.system(size: 13, weight: .semibold)).foregroundStyle(NotchUI.label)
    }

    /// Small uppercase section label ("CPU", "MEMORY").
    func notchEyebrow() -> some View {
        self.font(.system(size: 10, weight: .semibold))
            .tracking(0.6)
            .textCase(.uppercase)
            .foregroundStyle(NotchUI.tertiary)
    }
}

// MARK: - Buttons

/// Soft press feedback for any plain button: a slight shrink and dim.
struct NotchPressStyle: ButtonStyle {
    var scale: CGFloat = 0.95

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .opacity(configuration.isPressed ? 0.75 : 1)
            .animation(NotchUI.quick, value: configuration.isPressed)
    }
}

/// Capsule button: quiet translucent fill by default, filled with `tint`
/// when `prominent`. Hover brightens it, press shrinks it.
struct NotchCapsuleStyle: ButtonStyle {
    var prominent = false
    var tint: Color = .white
    var onTint: Color = .black
    var height: CGFloat = 24
    var horizontalPadding: CGFloat = 10
    var fullWidth = false

    func makeBody(configuration: Configuration) -> some View {
        CapsuleBody(configuration: configuration, style: self)
    }

    private struct CapsuleBody: View {
        let configuration: Configuration
        let style: NotchCapsuleStyle
        @State private var hovering = false
        @Environment(\.isEnabled) private var enabled

        var body: some View {
            configuration.label
                .font(.system(size: 11.5, weight: .medium))
                .lineLimit(1)
                .foregroundStyle(style.prominent ? style.onTint : NotchUI.label)
                .padding(.horizontal, style.horizontalPadding)
                .frame(maxWidth: style.fullWidth ? .infinity : nil)
                .frame(height: style.height)
                .background(
                    Capsule().fill(style.prominent
                                   ? AnyShapeStyle(style.tint.opacity(hovering ? 1 : 0.92))
                                   : AnyShapeStyle(hovering ? NotchUI.controlHover : NotchUI.control))
                )
                .contentShape(Capsule())
                .scaleEffect(configuration.isPressed ? 0.96 : 1)
                .opacity(enabled ? 1 : 0.4)
                .animation(NotchUI.quick, value: configuration.isPressed)
                .animation(NotchUI.quick, value: hovering)
                .onHover { hovering = $0 }
        }
    }
}

/// Round icon-only button (transport controls, close, add).
struct NotchIconStyle: ButtonStyle {
    var size: CGFloat = 26
    /// Fill at rest; nil = no fill until hovered.
    var restingFill: Color? = nil

    func makeBody(configuration: Configuration) -> some View {
        IconBody(configuration: configuration, style: self)
    }

    private struct IconBody: View {
        let configuration: Configuration
        let style: NotchIconStyle
        @State private var hovering = false

        var body: some View {
            configuration.label
                .foregroundStyle(NotchUI.label)
                .frame(width: style.size, height: style.size)
                .background(
                    Circle().fill(hovering ? NotchUI.controlHover : (style.restingFill ?? .clear))
                )
                .contentShape(Circle())
                .scaleEffect(configuration.isPressed ? 0.9 : 1)
                .animation(NotchUI.quick, value: configuration.isPressed)
                .animation(NotchUI.quick, value: hovering)
                .onHover { hovering = $0 }
        }
    }
}

// MARK: - Toggles

/// iOS-style switch drawn by hand: the system switch tinted near-white hides
/// its own white knob, and on black its off track is barely visible.
struct NotchSwitchStyle: ToggleStyle {
    var tint: Color = NotchUI.green
    var width: CGFloat = 30
    var height: CGFloat = 18

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.label
            SwitchTrack(isOn: configuration.isOn, tint: tint, width: width, height: height)
                .onTapGesture {
                    withAnimation(NotchUI.spring) { configuration.isOn.toggle() }
                }
                .accessibilityElement()
                .accessibilityAddTraits(.isButton)
                .accessibilityValue(configuration.isOn ? "On" : "Off")
                .accessibilityAction { configuration.isOn.toggle() }
        }
    }
}

/// The track + knob of `NotchSwitchStyle`, also used directly by switches
/// that aren't backed by a `Toggle`.
struct SwitchTrack: View {
    let isOn: Bool
    var tint: Color = NotchUI.green
    var width: CGFloat = 30
    var height: CGFloat = 18

    /// A near-white tint would swallow the white knob: use a dark knob then.
    private var knob: Color {
        tint.isNearWhite && isOn ? Color(hex: 0x1F1E1C) : .white
    }

    var body: some View {
        let inset: CGFloat = 2
        Capsule()
            .fill(isOn ? tint : Color.white.opacity(0.16))
            .overlay(Capsule().strokeBorder(Color.white.opacity(isOn ? 0 : 0.06), lineWidth: 0.5))
            .frame(width: width, height: height)
            .overlay(alignment: isOn ? .trailing : .leading) {
                Circle()
                    .fill(knob)
                    .shadow(color: .black.opacity(0.3), radius: 1.5, y: 0.5)
                    .padding(inset)
            }
            .contentShape(Capsule())
            .animation(NotchUI.spring, value: isOn)
    }
}

/// Rounded-square checkbox in the theme accent, label to the right.
struct NotchCheckboxStyle: ToggleStyle {
    var tint: Color = .white
    var onTint: Color = .black

    func makeBody(configuration: Configuration) -> some View {
        Button {
            withAnimation(NotchUI.quick) { configuration.isOn.toggle() }
        } label: {
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                        .fill(configuration.isOn ? tint : Color.white.opacity(0.06))
                    RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                        .strokeBorder(Color.white.opacity(configuration.isOn ? 0 : 0.28), lineWidth: 1)
                    if configuration.isOn {
                        Image(systemName: "checkmark")
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundStyle(onTint)
                            .transition(.scale(scale: 0.5).combined(with: .opacity))
                    }
                }
                .frame(width: 15, height: 15)
                configuration.label
                    .font(.system(size: 12))
                    .foregroundStyle(NotchUI.label.opacity(0.9))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(configuration.isOn ? "On" : "Off")
    }
}

// MARK: - Helpers

extension Color {
    /// True for whites and very light greys (Graphite's accent).
    var isNearWhite: Bool {
        guard let c = NSColor(self).usingColorSpace(.sRGB) else { return false }
        return c.redComponent > 0.85 && c.greenComponent > 0.85 && c.blueComponent > 0.85
    }
}

/// A thin progress capsule (timers, disk, battery).
struct NotchProgressBar: View {
    let value: Double
    var tint: Color = .white
    var height: CGFloat = 4

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.1))
                Capsule().fill(tint)
                    .frame(width: max(height, geo.size.width * min(max(value, 0), 1)))
                    .opacity(value > 0 ? 1 : 0)
            }
        }
        .frame(height: height)
        .animation(NotchUI.spring, value: value)
    }
}

// MARK: - Lists

extension View {
    /// Fades the bottom (and a little of the top) of a scrolling list, so
    /// rows slide under the card edge instead of being cut off.
    func notchListFade(top: CGFloat = 0.03, bottom: CGFloat = 0.9) -> some View {
        self.mask(
            LinearGradient(stops: [
                .init(color: .clear, location: 0),
                .init(color: .black, location: top),
                .init(color: .black, location: bottom),
                .init(color: .clear, location: 1)
            ], startPoint: .top, endPoint: .bottom)
        )
    }
}

/// Card header used across tabs: SF Symbol + title, then trailing content.
struct NotchCardHeader<Trailing: View>: View {
    let symbol: String
    let title: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(NotchUI.secondary)
            Text(title).notchTitle()
            trailing
        }
        .frame(height: 22)
    }
}

/// Plain text button for card headers ("Clear").
struct NotchTextButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        TextBody(configuration: configuration)
    }

    private struct TextBody: View {
        let configuration: Configuration
        @State private var hovering = false

        var body: some View {
            configuration.label
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(hovering ? NotchUI.label : NotchUI.secondary)
                .padding(.horizontal, 7)
                .frame(height: 20)
                .background(Capsule().fill(hovering ? NotchUI.control : .clear))
                .contentShape(Capsule())
                .opacity(configuration.isPressed ? 0.6 : 1)
                .onHover { h in withAnimation(NotchUI.quick) { hovering = h } }
        }
    }
}

/// App icons looked up by the app's display name (what the clipboard
/// records), cached. Nil when no app with that name is installed.
@MainActor
enum AppIconCache {
    private static var cache: [String: NSImage?] = [:]

    static func icon(named name: String) -> NSImage? {
        if let hit = cache[name] { return hit }
        let dirs = ["/Applications", "/System/Applications", "/System/Applications/Utilities",
                    "/Applications/Utilities", NSHomeDirectory() + "/Applications"]
        var found: NSImage?
        for d in dirs {
            let path = "\(d)/\(name).app"
            if FileManager.default.fileExists(atPath: path) {
                found = NSWorkspace.shared.icon(forFile: path)
                break
            }
        }
        if found == nil,
           let app = NSWorkspace.shared.runningApplications.first(where: { $0.localizedName == name }) {
            found = app.icon
        }
        cache[name] = found
        return found
    }
}
