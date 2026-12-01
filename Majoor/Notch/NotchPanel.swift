import AppKit
import Combine
import SwiftUI

/// Borderless, non-activating panel pinned to the top center of the screen the
/// cursor is on. Hosts `NotchView`. The panel is a fixed, generous bounding box;
/// SwiftUI draws the (smaller) island inside it, and the panel only accepts
/// mouse events while the cursor is over the island.
final class NotchPanel: NSPanel {
    static let panelSize = NSSize(width: 720, height: 500)

    private var tracker: Timer?
    private var hoverSince: Date?
    private var outsideSince: Date?
    /// When the island last expanded. For a moment after that, clicks pass
    /// through to the app underneath: a click that was aimed at that app
    /// shouldn't land on a control that just slid under the cursor.
    private var expandedAt: Date?
    private let clickGrace: TimeInterval = 0.5
    private weak var currentScreen: NSScreen?
    private var targetApp: NSRunningApplication?
    private var clickMonitor: Any?
    private var keyMonitor: Any?
    private var cancellables = Set<AnyCancellable>()

    init() {
        super.init(
            contentRect: NSRect(origin: .zero, size: Self.panelSize),
            styleMask: [.borderless, .nonactivatingPanel, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        isFloatingPanel = true
        // Above the menu bar so the island can sit in the notch band.
        level = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 3)
        collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        hidesOnDeactivate = false
        isMovable = false
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
        ignoresMouseEvents = true

        let host = NSHostingView(rootView: NotchView())
        host.frame = NSRect(origin: .zero, size: Self.panelSize)
        // The panel is a fixed box; SwiftUI must never push its content's
        // min / ideal size onto the window. If it does and the content is
        // taller than the box, AppKit loops on Update Constraints and aborts.
        host.sizingOptions = []
        contentView = host

        // Recording mode: hide the notch from Zoom, Meet, QuickTime, etc.
        let rec = RecordingModeController.shared
        rec.$isOn.combineLatest(rec.$hideFromCapture)
            .receive(on: RunLoop.main)
            .sink { [weak self] isOn, hide in
                self?.sharingType = (isOn && hide) ? .none : .readOnly
            }
            .store(in: &cancellables)
    }

    /// Key only while expanded, so text fields (Notes, search) can take typing.
    /// Also while an agent request is showing, so Return / Esc (and the
    /// reason / answer fields) work once you click into it. Never made key on
    /// its own: a stray Return meant for another app must not approve anything.
    override var canBecomeKey: Bool {
        NotchState.shared.isExpanded || PrompterController.shared.isActive
            || AgentAlertsController.shared.bannerRequest != nil
    }

    /// The request Return / Esc act on: the drop-down's, or the first one in
    /// the Agents tab.
    private var keyboardRequest: AgentAlertsController.Request? {
        let agents = AgentAlertsController.shared
        if NotchState.shared.isExpanded && NotchState.shared.tab == .agents { return agents.requests.first }
        return agents.bannerRequest
    }
    override var canBecomeMain: Bool { false }

    func show() {
        let mouse = NSEvent.mouseLocation
        place(on: NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) } ?? NSScreen.main)
        orderFrontRegardless()
        startTracking()
    }

    func stop() {
        tracker?.invalidate()
        tracker = nil
        if let clickMonitor { NSEvent.removeMonitor(clickMonitor) }
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
    }

    // MARK: - Placement

    private func place(on screen: NSScreen?) {
        guard let screen else { return }
        currentScreen = screen
        let state = NotchState.shared
        if screen.safeAreaInsets.top > 0,
           let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea {
            state.notchWidth = max(0, screen.frame.width - left.width - right.width)
            // The menu bar is usually ~1pt taller than the hardware notch; match it
            // so the island's bottom edge sits flush with the menu bar's, no grey sliver.
            let menuBarHeight = screen.frame.maxY - screen.visibleFrame.maxY
            state.notchHeight = max(screen.safeAreaInsets.top, menuBarHeight)
        } else {
            // No notch: the island is the whole thing, as tall as the menu bar.
            state.notchWidth = 0
            state.notchHeight = max(24, screen.frame.maxY - screen.visibleFrame.maxY)
        }
        let size = Self.panelSize
        setFrame(NSRect(x: screen.frame.midX - size.width / 2,
                        y: screen.frame.maxY - size.height,
                        width: size.width, height: size.height),
                 display: true)
    }

    // MARK: - Hover tracking

    private func startTracking() {
        guard tracker == nil else { return }
        let t = Timer(timeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        RunLoop.main.add(t, forMode: .common)
        tracker = t

        clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, NotchState.shared.isExpanded else { return }
                if !self.islandRect(margin: 0).contains(NSEvent.mouseLocation) {
                    self.collapse(returnFocus: false)
                }
            }
        }
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            // Agent request in focus: Return = Allow, Esc = Deny. Text fields
            // (deny reason, typed answer) handle their own Return.
            if let self, self.isKeyWindow, !(self.firstResponder is NSTextView),
               event.modifierFlags.intersection([.command, .option, .control]).isEmpty,
               let r = self.keyboardRequest {
                let agents = AgentAlertsController.shared
                let isReturn = event.keyCode == 36 || event.keyCode == 76   // Return, Enter
                if isReturn && r.kind == .permission { agents.allow(r.id); return nil }
                if event.keyCode == 53 { agents.deny(r.id); return nil }            // Escape
            }
            if event.keyCode == 53, NotchState.shared.isExpanded { // Escape
                self?.collapse(returnFocus: true)
                return nil
            }
            // Prompter shortcuts (only when the notch has keyboard focus and
            // no text field is being edited): space, ↑/↓ speed, ←/→ size.
            let prompter = PrompterController.shared
            if prompter.isActive, !NotchState.shared.isExpanded, !(self?.firstResponder is NSTextView) {
                switch event.keyCode {
                case 49: prompter.togglePlay(); return nil      // space
                case 126: prompter.faster(); return nil         // ↑
                case 125: prompter.slower(); return nil         // ↓
                case 124: prompter.bigger(); return nil         // →
                case 123: prompter.smaller(); return nil        // ←
                default: break
                }
            }
            return event
        }
    }

    private func islandRect(margin: CGFloat) -> NSRect {
        let state = NotchState.shared
        var size = state.islandSize
        // Fallback if SwiftUI hasn't reported a size yet: assume the full
        // expanded card, so moving down into it never counts as leaving.
        if state.isExpanded {
            size = CGSize(width: max(size.width, 660), height: max(size.height, state.notchHeight + 120))
        } else if PrompterController.shared.isActive {
            size = CGSize(width: max(size.width, PrompterView.width), height: max(size.height, state.notchHeight + 150))
        } else if size.width < 10 || size.height < 10 {
            size = CGSize(width: max(state.notchWidth, 180), height: state.notchHeight)
        }
        let rect = NSRect(x: frame.midX - size.width / 2,
                          y: frame.maxY - size.height,
                          width: size.width, height: size.height)
        // Extend upward so the very top pixel row (cursor pinned to the edge) counts.
        return rect.insetBy(dx: -margin, dy: -margin).offsetBy(dx: 0, dy: margin)
    }

    /// True while the user is typing in a text field inside the notch.
    private var isEditingText: Bool {
        isKeyWindow && firstResponder is NSTextView
    }

    private func tick() {
        let state = NotchState.shared
        let mouse = NSEvent.mouseLocation

        #if DEBUG
        if DebugCommands.holdOpen { return }
        #endif

        // While the prompter is up it stays put under the camera: no hover
        // expansion, no screen hopping; it just takes clicks on its controls.
        // Same for a reminder banner: its buttons take clicks directly.
        if AgentAlertsController.shared.bannerRequest != nil && TodosStore.shared.alerting == nil && !state.isExpanded {
            // Agent drop-down: its buttons take clicks directly; hovering the
            // notch band itself still opens the island as usual.
            let inside = islandRect(margin: 4).contains(mouse)
            if ignoresMouseEvents == inside { ignoresMouseEvents = !inside }
            let band = NSRect(x: frame.midX - max(state.notchWidth, 180) / 2, y: frame.maxY - state.notchHeight,
                              width: max(state.notchWidth, 180), height: state.notchHeight + 2)
            if band.contains(mouse) {
                if let since = hoverSince {
                    if Date().timeIntervalSince(since) > 0.25 { expand() }
                } else {
                    hoverSince = Date()
                }
            } else {
                hoverSince = nil
            }
            outsideSince = nil
            return
        }
        if (PrompterController.shared.isActive || TodosStore.shared.alerting != nil) && !state.isExpanded {
            let inside = islandRect(margin: 4).contains(mouse)
            if ignoresMouseEvents == inside { ignoresMouseEvents = !inside }
            hoverSince = nil
            outsideSince = nil
            return
        }

        if !state.isExpanded,
           let screen = NSScreen.screens.first(where: { NSMouseInRect(mouse, $0.frame, false) }),
           screen != currentScreen {
            place(on: screen)
        }

        let inside = islandRect(margin: state.isExpanded ? 14 : 2).contains(mouse)
        let settling = state.isExpanded && (expandedAt.map { Date().timeIntervalSince($0) < clickGrace } ?? false)
        let takesClicks = inside && !settling
        if ignoresMouseEvents == takesClicks { ignoresMouseEvents = !takesClicks }

        if state.isExpanded {
            if inside || isEditingText {
                outsideSince = nil
            } else if let since = outsideSince {
                if Date().timeIntervalSince(since) > 0.4 { collapse(returnFocus: true) }
            } else {
                outsideSince = Date()
            }
        } else {
            if inside {
                if let since = hoverSince {
                    if Date().timeIntervalSince(since) > 0.12 { expand() }
                } else {
                    hoverSince = Date()
                }
            } else {
                hoverSince = nil
            }
        }
    }

    private func expand() {
        hoverSince = nil
        outsideSince = nil
        expandedAt = Date()
        ignoresMouseEvents = true
        if let front = NSWorkspace.shared.frontmostApplication,
           front.bundleIdentifier != Bundle.main.bundleIdentifier {
            targetApp = front
            ClipboardController.shared.targetApp = front
        }
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            NotchState.shared.isExpanded = true
        }
    }

    private func collapse(returnFocus: Bool) {
        outsideSince = nil
        hoverSince = nil
        let wasKey = isKeyWindow
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            NotchState.shared.isExpanded = false
        }
        if wasKey {
            makeFirstResponder(nil)
            if returnFocus { targetApp?.activate() }
        }
        ignoresMouseEvents = true
    }
}
