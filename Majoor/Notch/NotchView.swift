import SwiftUI

/// The notch island. Collapsed: a black band that hugs the hardware notch with
/// a "wing" on each side (now playing on the left; recording / timer /
/// keep-awake on the right; voice status overrides both). The next meeting
/// only appears in the expanded Home tab. Expanded: the Home, Shelf,
/// Assistant, Stats, Agents, Notes and Prompter tabs.
struct NotchView: View {
    @ObservedObject private var notch = NotchState.shared
    @ObservedObject private var app = AppState.shared
    @ObservedObject private var player = NowPlayingController.shared
    @ObservedObject private var timer = TimerController.shared
    @ObservedObject private var awake = KeepAwakeController.shared
    @ObservedObject private var prompter = PrompterController.shared
    @ObservedObject private var recording = RecordingModeController.shared
    @ObservedObject private var stats = SystemStatsController.shared
    @ObservedObject private var alerts = NotchAlertCenter.shared
    @ObservedObject private var agents = AgentAlertsController.shared
    @ObservedObject private var tips = NotchTips.shared
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default
    @Namespace private var tabNamespace
    @State private var leftWingContent: CGFloat = 0
    @State private var rightWingContent: CGFloat = 0

    private let expandedWidth: CGFloat = 660

    var body: some View {
        VStack(spacing: 0) {
            island
                .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                    NotchState.shared.islandSize = size
                }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .preferredColorScheme(.dark)
    }

    // MARK: - Island

    private var island: some View {
        VStack(spacing: 0) {
            topBand
                .frame(height: notch.notchHeight)
            if notch.isExpanded {
                if alerts.current != nil {
                    // One line only: the expanded panel is a fixed box.
                    NotchAlertStrip()
                        .padding(.horizontal, 16)
                        .padding(.top, 6)
                        .transition(.opacity)
                } else if agents.bannerRequest != nil && notch.tab != .agents {
                    AgentRequestStrip()
                        .padding(.horizontal, 16)
                        .padding(.top, 6)
                        .transition(.opacity)
                } else if tips.tip(for: notch.tab) != nil {
                    // First-run tour: what this tab is for (one line).
                    NotchTipStrip()
                        .padding(.horizontal, 16)
                        .padding(.top, 6)
                        .transition(.opacity)
                }
                expandedContent
                    .padding(.horizontal, 16)
                    .padding(.top, 6)
                    .padding(.bottom, 16)
                    .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .top)))
            } else if alerts.current != nil {
                NotchAlertView()
                    .padding(.top, 6)
                    .padding(.bottom, 14)
                    .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .top)))
            } else if agents.bannerRequest != nil {
                AgentRequestBanner()
                    .padding(.top, 8)
                    .padding(.bottom, 14)
                    .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .top)))
            } else if prompter.isActive {
                PrompterView()
                    .padding(.top, 4)
                    .padding(.bottom, 10)
                    .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .top)))
            } else if tips.showsHoverHint && !voiceActive {
                NotchHoverHint()
                    .padding(.top, 6)
                    .padding(.bottom, 10)
                    .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .top)))
            }
        }
        .frame(width: collapsedPanelWidth)
        // An alert widens the island but never squeezes the wings.
        .frame(minWidth: notch.isExpanded ? nil
               : alerts.current != nil ? NotchAlertView.width + 20
               : agents.bannerRequest != nil ? AgentRequestBanner.width + 20 : nil)
        // Solid black only: no tint, no shadow, nothing drawn outside the island.
        .background(islandShape.fill(Color.black))
        .animation(.spring(response: 0.42, dampingFraction: 0.8), value: notch.isExpanded)
        .animation(.spring(response: 0.32, dampingFraction: 0.8), value: app.phase)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: prompter.isActive)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: alerts.current?.id)
        .animation(.spring(response: 0.32, dampingFraction: 0.8), value: agents.alerts.map(\.id))
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: agents.bannerRequest?.id)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: tips.showsHoverHint)
        .onChange(of: notch.isExpanded) { _, expanded in
            if expanded {
                tips.didExpand()
                OnboardingState.shared.notchOpenedOnce = true
            }
        }
        .onChange(of: notch.tab) { old, _ in
            // Leaving a tab whose tip was showing counts as read.
            if notch.isExpanded { tips.markSeen(old) }
        }
    }

    private var islandShape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            bottomLeadingRadius: notch.isExpanded ? 32 : 14,
            bottomTrailingRadius: notch.isExpanded ? 32 : 14,
            style: .continuous
        )
    }

    /// Fixed width when something hangs below the notch; nil = fit the wings.
    private var collapsedPanelWidth: CGFloat? {
        if notch.isExpanded { return expandedWidth }
        if prompter.isActive { return PrompterView.width + 20 }
        return nil
    }

    // MARK: - Top band (collapsed wings / expanded header)

    private var voiceActive: Bool { app.phase != .idle }

    private var topBand: some View {
        HStack(spacing: 0) {
            if notch.isExpanded {
                // Equal fixed wings keep the notch gap centred and pin the
                // tabs to the island's left edge.
                leftWing
                    .frame(width: leftWingWidth, alignment: .leading)
                Color.clear.frame(width: notch.notchWidth)
                rightWing
                    .frame(width: leftWingWidth, alignment: .trailing)
            } else {
                // The island is centred on the screen, so both wings must be
                // the same width or the gap slides off the hardware notch and
                // the wider wing (CPU / RAM, timer) ends up under the camera.
                // Each wing is measured at its own size; both get the wider.
                leftWing
                    .fixedSize()
                    .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { leftWingContent = $0 }
                    .frame(width: collapsedWingWidth, alignment: .leading)
                Color.clear.frame(width: notch.notchWidth)
                rightWing
                    .fixedSize()
                    .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { rightWingContent = $0 }
                    .frame(width: collapsedWingWidth, alignment: .trailing)
            }
        }
        .padding(.horizontal, notch.isExpanded ? 16 : 12)
    }

    private var wingMinWidth: CGFloat { notch.notchWidth > 0 ? 36 : 20 }

    private var collapsedWingWidth: CGFloat {
        max(wingMinWidth, ceil(leftWingContent), ceil(rightWingContent))
    }

    @ViewBuilder
    private var leftWing: some View {
        if notch.isExpanded {
            scrollableTabBar
        } else if voiceActive {
            VoiceWaveform(phase: app.phase, level: app.micLevel)
                .transition(.opacity.combined(with: .scale(scale: 0.6)))
        } else if player.track != nil {
            NowPlayingCompactView()
        }
        // Idle with nothing playing: the wing stays empty, like the plain notch.
    }

    @ViewBuilder
    private var rightWing: some View {
        if notch.isExpanded {
            // Scrolls sideways like the left tabs if it ever runs out of room.
            ScrollView(.horizontal, showsIndicators: false) {
                // Recording mode lives in the Prompter tab.
                HStack(spacing: 2) {
                    ForEach(Self.rightTabs) { tabButton($0) }
                }
                .frame(minWidth: leftWingWidth, alignment: .trailing)
            }
            .defaultScrollAnchor(.trailing)
            .frame(width: leftWingWidth)
        } else if voiceActive {
            Text(voiceLabel)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.95))
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: 220, alignment: .trailing)
        } else {
            HStack(spacing: 10) {
                if !agents.alerts.isEmpty {
                    AgentAlertCompactView()
                        .transition(.opacity.combined(with: .scale(scale: 0.6)))
                }
                ShelfCompactView()
                if stats.showInNotch {
                    SystemStatsCompactView()
                }
                RecordingCompactView()
                if timer.isActive {
                    TimerCompactView()
                }
                if awake.isActive {
                    KeepAwakeCompactView()
                }
            }
        }
    }

    private var voiceLabel: String {
        switch app.phase {
        case .idle: return ""
        case .listening: return app.isDictating ? "Dictating…" : "Listening…"
        case .transcribing: return app.isDictating ? "Typing…" : "Transcribing…"
        case .thinking: return "Thinking…"
        case .executing: return "Doing it…"
        case .speaking:
            let r = app.lastReply.trimmingCharacters(in: .whitespacesAndNewlines)
            return r.isEmpty ? "Speaking…" : r
        }
    }

    // MARK: - Expanded

    /// Space to the left of the hardware notch in the expanded header.
    private var leftWingWidth: CGFloat {
        max(120, (expandedWidth - 32 - notch.notchWidth) / 2)
    }

    /// Tabs scroll sideways (trackpad swipe or Shift+wheel) once they no
    /// longer fit beside the notch (e.g. on displays with a wide notch).
    private var scrollableTabBar: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                tabBar
            }
            .frame(width: leftWingWidth, alignment: .leading)
            .onAppear {
                if Self.leftTabs.contains(notch.tab) { proxy.scrollTo(notch.tab) }
            }
            .onChange(of: notch.tab) { _, tab in
                guard Self.leftTabs.contains(tab) else { return }
                withAnimation(.easeInOut(duration: 0.2)) { proxy.scrollTo(tab) }
            }
        }
    }

    /// Tabs that sit on the right of the notch.
    private static let rightTabs: [NotchState.Tab] = [.agents, .notes, .prompter]
    private static var leftTabs: [NotchState.Tab] {
        NotchState.Tab.allCases.filter { !rightTabs.contains($0) }
    }

    private var tabBar: some View {
        HStack(spacing: 2) {
            ForEach(Self.leftTabs) { tabButton($0) }
        }
    }

    private func tabButton(_ tab: NotchState.Tab) -> some View {
        NotchTabButton(
            tab: tab,
            selected: notch.tab == tab,
            theme: theme,
            namespace: tabNamespace,
            badge: tab == .agents && agents.needsYouCount > 0 ? .needsYou
                : (tips.isNew(tab) && notch.tab != tab ? .new : nil)
        ) {
            withAnimation(NotchUI.spring) { notch.tab = tab }
        }
        .id(tab)
    }

    @ViewBuilder
    private var expandedContent: some View {
        switch notch.tab {
        case .home:
            VStack(spacing: 10) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(spacing: 12) {
                        card { NowPlayingExpandedView() }
                        card { NextMeetingExpandedView() }
                        // Fills the rest of the column, beside Keep Awake.
                        card { AgentsHomeCard() }
                    }
                    .frame(width: 308)
                    VStack(spacing: 12) {
                        card { TimerExpandedView() }
                        card { KeepAwakeExpandedView() }
                    }
                    .frame(width: 308)
                }
                // Both columns share the taller one's height, so the Agents
                // card ends level with Keep Awake.
                .fixedSize(horizontal: false, vertical: true)
                HomeActionsBar()
                    .padding(.horizontal, 4)
            }
        case .assistant:
            // Voice requests, clipboard history and settings.
            AssistantTabView()
        case .notes:
            // Both cards share the taller one's height.
            HStack(alignment: .top, spacing: 12) {
                card { TodosView().frame(maxHeight: .infinity, alignment: .top) }
                    .frame(width: 308)
                card { NotesExpandedView().frame(maxHeight: .infinity, alignment: .top) }
                    .frame(width: 308)
            }
            .fixedSize(horizontal: false, vertical: true)
        case .shelf:
            ShelfTabView()
        case .agents:
            AgentsTabView()
        case .prompter:
            card { PrompterSetupView() }
        case .stats:
            SystemStatsExpandedView()
        }
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .notchCard()
    }
}

// MARK: - Tab button

/// One tab in the expanded header. The selected tab is a filled capsule
/// with its name (the capsule slides between tabs); the others are icons
/// only, so every tab fits beside the hardware notch without scrolling.
private struct NotchTabButton: View {
    enum Badge { case new, needsYou }

    let tab: NotchState.Tab
    let selected: Bool
    let theme: NotchTheme
    let namespace: Namespace.ID
    let badge: Badge?
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: tab.symbol)
                    .font(.system(size: 11, weight: .semibold))
                    .frame(width: 14)
                if selected {
                    Text(tab.rawValue)
                        .font(.system(size: 11.5, weight: .semibold))
                        .fixedSize()
                        .transition(.opacity.combined(with: .scale(scale: 0.85, anchor: .leading)))
                }
            }
            .padding(.horizontal, selected ? 10 : 7)
            .frame(height: 24)
            .foregroundStyle(selected ? theme.onAccent : Color.white.opacity(hovering ? 0.95 : 0.55))
            .background {
                if selected {
                    Capsule().fill(theme.accent)
                        .matchedGeometryEffect(id: "selectedTab", in: namespace)
                } else if hovering {
                    Capsule().fill(NotchUI.control)
                }
            }
            .overlay(alignment: .topTrailing) {
                switch badge {
                case .needsYou:
                    // Status colour, not the theme: an agent is waiting on you.
                    Circle().fill(NotchUI.amber)
                        .frame(width: 6, height: 6)
                        .overlay(Circle().stroke(Color.black, lineWidth: 1.5))
                        .offset(x: 0, y: 1)
                case .new:
                    NotchTipDot().offset(x: 0, y: 1)
                case nil:
                    EmptyView()
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(NotchPressStyle())
        .focusEffectDisabled()
        .onHover { h in withAnimation(NotchUI.quick) { hovering = h } }
        .help(tab.rawValue)
        .accessibilityLabel(Text(tab.rawValue))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
