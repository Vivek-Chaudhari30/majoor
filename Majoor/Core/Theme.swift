import SwiftUI

/// User-selectable colour theme for the notch and onboarding.
///
/// The collapsed notch always stays pure black so it blends with the hardware
/// cutout; a theme only changes the accent (selected tab, active chips, the
/// listening waveform, onboarding buttons). The notch island is plain black,
/// expanded too. Status colours (recording red, timer-done green, warnings) never
/// change with the theme.
///
/// Swatches come from the Majoor palette set: Graphite (ink), Coral (accent)
/// and Sky (info). All three accents clear WCAG AA on black.
enum NotchTheme: String, CaseIterable, Identifiable {
    case graphite, coral, sky

    static let storageKey = "notchTheme"
    static let `default`: NotchTheme = .graphite

    var id: String { rawValue }

    var name: String {
        switch self {
        case .graphite: return "Graphite"
        case .coral: return "Coral"
        case .sky: return "Sky"
        }
    }

    /// Fill for selected / active controls.
    var accent: Color {
        switch self {
        case .graphite: return Color(hex: 0xECEBE8) // graphite-100
        case .coral: return Color(hex: 0xE2664B)    // coral-500
        case .sky: return Color(hex: 0x4C93C9)      // sky-500
        }
    }

    /// Text / icon colour drawn on top of `accent`.
    var onAccent: Color { Color(hex: 0x1F1E1C) } // graphite-900

    /// Accent for surfaces that follow the system appearance (onboarding).
    /// Graphite's near-white accent vanishes on a light background, so it
    /// flips to graphite-900 there; Coral and Sky read fine on both.
    func accent(in scheme: ColorScheme) -> Color {
        scheme == .light && self == .graphite ? Color(hex: 0x1F1E1C) : accent
    }

    func onAccent(in scheme: ColorScheme) -> Color {
        scheme == .light && self == .graphite ? Color(hex: 0xF8F7F4) : onAccent
    }

    /// Light → base → dark, top to bottom, for the listening waveform.
    var gradient: [Color] {
        switch self {
        case .graphite: return [Color(hex: 0xF8F7F4), Color(hex: 0xD9D7D4), Color(hex: 0xA3A19F)]
        case .coral: return [Color(hex: 0xFFA28C), Color(hex: 0xE2664B), Color(hex: 0xB1432C)]
        case .sky: return [Color(hex: 0x8EC4F1), Color(hex: 0x4C93C9), Color(hex: 0x3071A1)]
        }
    }

    /// Very dark shade (900) used to tint the expanded panel and backgrounds.
    var tint: Color {
        switch self {
        case .graphite: return Color(hex: 0x1F1E1C)
        case .coral: return Color(hex: 0x470A01)
        case .sky: return Color(hex: 0x01263F)
        }
    }

    /// Soft glow colour for large backgrounds (onboarding).
    var glow: Color {
        switch self {
        case .graphite: return Color(hex: 0xD9D7D4)
        case .coral, .sky: return accent
        }
    }
}

extension Color {
    /// `Color(hex: 0xE2664B)`
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}

/// A row of round swatches that switches the theme.
struct ThemeSwatchPicker: View {
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default
    var size: CGFloat = 12
    var showsLabel = false

    var body: some View {
        HStack(spacing: size * 0.55) {
            ForEach(NotchTheme.allCases) { t in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { theme = t }
                } label: {
                    VStack(spacing: 6) {
                        Circle()
                            .fill(t.accent)
                            .overlay(Circle().strokeBorder(Color.primary.opacity(0.15), lineWidth: 0.5))
                            .frame(width: size, height: size)
                            .padding(2.5)
                            .overlay(Circle().strokeBorder(
                                Color.primary.opacity(theme == t ? 0.9 : 0), lineWidth: 1.5))
                        if showsLabel {
                            Text(t.name)
                                .font(.system(size: 11, weight: theme == t ? .semibold : .regular,
                                              design: .rounded))
                                .foregroundStyle(Color.primary.opacity(theme == t ? 0.95 : 0.55))
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .focusEffectDisabled()
                .help("\(t.name) theme")
                .accessibilityLabel(Text("\(t.name) theme"))
                .accessibilityAddTraits(theme == t ? .isSelected : [])
            }
        }
    }
}
