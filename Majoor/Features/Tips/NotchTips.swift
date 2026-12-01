import SwiftUI

/// First-run coach marks for the notch. Started when onboarding finishes:
///  1. a small hint hangs under the collapsed notch ("Hover here…") until
///     the pointer opens the island for the first time;
///  2. then each tab shows a one-line tip the first time it's opened, and
///     tabs not opened yet carry a small dot.
/// Seen tips are kept in UserDefaults; "Hide tips" turns all of it off.
/// Replay with the Onboarding button in Home (reset on onboarding finish).
@MainActor
final class NotchTips: ObservableObject {
    static let shared = NotchTips()

    private enum Key {
        static let active = "notchTips.active"
        static let seen = "notchTips.seen"
        static let hovered = "notchTips.hoveredOnce"
    }

    @Published private(set) var active: Bool
    @Published private(set) var seen: Set<String>
    @Published private(set) var hoveredOnce: Bool

    private init() {
        let d = UserDefaults.standard
        active = d.bool(forKey: Key.active)
        seen = Set(d.stringArray(forKey: Key.seen) ?? [])
        hoveredOnce = d.bool(forKey: Key.hovered)
    }

    /// Fresh tour: called when onboarding finishes (also on a replay).
    func start() {
        active = true
        seen = []
        hoveredOnce = false
        save()
    }

    /// The hint under the collapsed notch.
    var showsHoverHint: Bool { active && !hoveredOnce }

    func tip(for tab: NotchState.Tab) -> String? {
        guard active, !seen.contains(tab.rawValue) else { return nil }
        return Self.text[tab]
    }

    func isNew(_ tab: NotchState.Tab) -> Bool { active && !seen.contains(tab.rawValue) }

    /// The island opened under the pointer.
    func didExpand() {
        guard active, !hoveredOnce else { return }
        hoveredOnce = true
        save()
    }

    func markSeen(_ tab: NotchState.Tab) {
        guard active, !seen.contains(tab.rawValue) else { return }
        seen.insert(tab.rawValue)
        if seen.count >= NotchState.Tab.allCases.count { active = false }
        save()
    }

    func hideAll() {
        active = false
        save()
    }

    private func save() {
        let d = UserDefaults.standard
        d.set(active, forKey: Key.active)
        d.set(Array(seen), forKey: Key.seen)
        d.set(hoveredOnce, forKey: Key.hovered)
    }

    /// One line each: the strip is a single line in a fixed-size panel.
    @MainActor static var text: [NotchState.Tab: String] { [
        .home: "Music, next meeting, timer and keep-awake. Hold \(HotkeyMonitor.shared.shortcut.symbols) to talk.",
        .shelf: "Drop files or links on the notch, drag them out later.",
        .assistant: "Voice requests, clipboard history and settings (shortcut, voice).",
        .stats: "CPU, memory and battery. Pin them to the closed notch.",
        .agents: "Claude Code and Codex sessions. Allow or deny from here.",
        .notes: "Notes and to-dos. Say \"remind me to call Sam at 5\".",
        .prompter: "A teleprompter under the notch, hidden from screen shares.",
    ] }
}

// MARK: - Views

/// One line above the expanded content: what this tab is for.
struct NotchTipStrip: View {
    @ObservedObject private var tips = NotchTips.shared
    @ObservedObject private var notch = NotchState.shared
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default

    var body: some View {
        if let text = tips.tip(for: notch.tab) {
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 20, height: 20)
                    .background(Circle().fill(theme.accent))
                Text(notch.tab.rawValue)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                Text(text)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .help(text)
                Spacer(minLength: 4)
                Button("Hide tips") { tips.hideAll() }
                    .buttonStyle(.plain)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
                    .fixedSize()
                Button {
                    tips.markSeen(notch.tab)
                } label: {
                    Text("Got it")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(theme.onAccent)
                        .padding(.horizontal, 10)
                        .frame(height: 22)
                        .background(Capsule().fill(theme.accent))
                }
                .buttonStyle(.plain)
                .fixedSize()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white.opacity(0.08)))
        }
    }
}

/// Hangs under the collapsed notch until the first hover.
struct NotchHoverHint: View {
    @State private var bob = false

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "cursorarrow.motionlines")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
                .offset(y: bob ? -2 : 1)
            VStack(alignment: .leading, spacing: 1) {
                Text("Majoor lives here")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                Text("Hover to open · hold ⌃⌥ to talk")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding(.horizontal, 14)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) { bob = true }
        }
    }
}

/// Small dot on a tab that hasn't been opened yet during the tour.
struct NotchTipDot: View {
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default
    var body: some View {
        Circle().fill(theme.accent)
            .frame(width: 5, height: 5)
            .overlay(Circle().stroke(Color.black, lineWidth: 1))
    }
}
