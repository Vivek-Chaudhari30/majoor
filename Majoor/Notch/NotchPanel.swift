import AppKit
import Combine
import Quartz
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
    /// Drag pasteboard change count when the left button went down. A change
    /// while it's held means something is being dragged (files, text, ...).
    private var dragBaseline: Int?
    /// A drag from another app reached the notch's drop zone.
    private var externalDrag = false
    /// Menus opened from the notch (Alerts, Keep awake, ...) that are still up.
    /// They close with the island: leaving both the island and the menu
    /// collapses the notch and dismisses the menu too.
    private var openMenus: [NSMenu] = []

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
        // The island is always black. `.preferredColorScheme(.dark)` alone
        // doesn't reach AppKit-backed controls (checkboxes, segmented pickers,
        // sliders) or default-coloured Text: in light mode they drew black on
        // black (the Prompter tab).
        appearance = NSAppearance(named: .darkAqua)

        let host = NSHostingView(rootView: NotchView())
        host.frame = NSRect(origin: .zero, size: Self.panelSize)
        // The panel is a fixed box; SwiftUI must never push its content's
        // min / ideal size onto the window. If it does and the content is
        // taller than the box, AppKit loops on Update Constraints and aborts.
        host.sizingOptions = []
        // The drop view only gets drags while the panel takes mouse events.
        contentView = NotchDropView(host: host)

        // Recording mode: hide the notch from Zoom, Meet, QuickTime, etc.
        let rec = RecordingModeController.shared
        rec.$isOn.combineLatest(rec.$hideFromCapture)
            .receive(on: RunLoop.main)
            .sink { [weak self] isOn, hide in
                self?.sharingType = (isOn && hide) ? .none : .readOnly
            }
            .store(in: &cancellables)

        // A new alert drops out on the display the pointer is on.
        NotchAlertCenter.shared.$current
            .map { $0?.id }
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] id in
                MainActor.assumeIsolated {
                    guard let self, id != nil, !NotchState.shared.isExpanded else { return }
                    self.followPointerScreen()
                }
            }
            .store(in: &cancellables)
    }

    private func followPointerScreen() {
        let mouse = NSEvent.mouseLocation
        if let screen = NSScreen.screens.first(where: { NSMouseInRect(mouse, $0.frame, false) }),
           screen != currentScreen {
            place(on: screen)
        }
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

    // Quick Look: the panel is key while the shelf is in use.
    override func acceptsPreviewPanelControl(_ panel: QLPreviewPanel!) -> Bool { true }
    override func beginPreviewPanelControl(_ panel: QLPreviewPanel!) { ShelfQuickLook.shared.attach(panel) }
    override func endPreviewPanelControl(_ panel: QLPreviewPanel!) {}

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

        NotificationCenter.default.addObserver(forName: NSMenu.didBeginTrackingNotification, object: nil, queue: .main) { [weak self] note in
            MainActor.assumeIsolated {
                guard let self, let menu = note.object as? NSMenu, NotchState.shared.isExpanded else { return }
                if !self.openMenus.contains(where: { $0 === menu }) { self.openMenus.append(menu) }
            }
        }
        NotificationCenter.default.addObserver(forName: NSMenu.didEndTrackingNotification, object: nil, queue: .main) { [weak self] note in
            MainActor.assumeIsolated {
                guard let self, let menu = note.object as? NSMenu else { return }
                self.openMenus.removeAll { $0 === menu }
            }
        }

        // Global monitor: only clicks that went to another app, i.e. outside.
        clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                let outside = !self.islandRect(margin: 0).contains(NSEvent.mouseLocation)
                guard outside else { return }
                // Non-critical alerts go away on an outside click.
                NotchAlertCenter.shared.outsideClick()
                if NotchState.shared.isExpanded { self.collapse(returnFocus: false) }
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
                if !ShelfStore.shared.selection.isEmpty, NotchState.shared.tab == .shelf {
                    ShelfStore.shared.selection = []
                } else {
                    self?.collapse(returnFocus: true)
                }
                return nil
            }
            // Shelf shortcuts: space = Quick Look, ⌫ = remove, ⌘A / ⌘C.
            if NotchState.shared.isExpanded, NotchState.shared.tab == .shelf, !(self?.firstResponder is NSTextView) {
                let shelf = ShelfStore.shared
                let cmd = event.modifierFlags.contains(.command)
                switch (event.keyCode, cmd) {
                case (49, false) where !shelf.selection.isEmpty:
                    ShelfQuickLook.shared.toggle(shelf.items(shelf.selection)); return nil
                case (51, _) where !shelf.selection.isEmpty, (117, _) where !shelf.selection.isEmpty:
                    shelf.remove(shelf.selection); return nil
                case (0, true):
                    shelf.selection = Set(shelf.items.map(\.id)); return nil
                case (8, true) where !shelf.selection.isEmpty:
                    shelf.copyToPasteboard(shelf.items(shelf.selection)); return nil
                default: break
                }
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
        // Same for an alert (NotchAlertCenter): its buttons take clicks directly.
        let alerts = NotchAlertCenter.shared
        if AgentAlertsController.shared.bannerRequest != nil && alerts.current == nil && !state.isExpanded {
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
        if alerts.current != nil && !state.isExpanded {
            let inside = islandRect(margin: 4).contains(mouse)
            if ignoresMouseEvents == inside { ignoresMouseEvents = !inside }
            // Hovering holds the alert's timeout; it follows the pointer's display.
            alerts.setHovering(inside)
            if !inside, !PrompterController.shared.isActive { followPointerScreen() }
            hoverSince = nil
            outsideSince = nil
            return
        }
        alerts.setHovering(false)
        if PrompterController.shared.isActive && !state.isExpanded {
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

        let dropArmed = trackExternalDrag(mouse: mouse)

        let inside = islandRect(margin: state.isExpanded ? 14 : 2).contains(mouse)
        let settling = state.isExpanded && (expandedAt.map { Date().timeIntervalSince($0) < clickGrace } ?? false)
        // While the button is held near the notch the panel listens for drags
        // (the press already belongs to another app, so no click is taken).
        let takesClicks = (inside && !settling) || dropArmed
        if ignoresMouseEvents == takesClicks { ignoresMouseEvents = !takesClicks }

        if state.isExpanded {
            // Stay open while dragging out of the shelf or previewing from it.
            let shelfBusy = ShelfStore.shared.isDraggingOut || ShelfQuickLook.shared.isVisible
            if inside || isEditingText || shelfBusy || externalDrag && dropZone.contains(mouse) || overOpenMenu(mouse) {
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

    // MARK: - Drag and drop onto the notch

    /// Generous area around the island where a drag opens the shelf.
    private var dropZone: NSRect {
        let r = islandRect(margin: 0)
        if NotchState.shared.isExpanded { return r.insetBy(dx: -14, dy: -14).offsetBy(dx: 0, dy: 14) }
        let width = max(r.width, 300) + 60
        let height = r.height + 90
        return NSRect(x: r.midX - width / 2, y: r.maxY - height, width: width, height: height + 2)
    }

    /// Notices a drag coming in from another app and opens the shelf's drop
    /// zone under it. Rides on the hover timer. While the left button is held
    /// near the notch the panel is "armed": it accepts mouse events, so a real
    /// drag session entering it reaches `NotchDropView`, which calls
    /// `openForDrop()`. As a fast path, a change of the shared drag pasteboard
    /// opens it right away (Finder, most apps). Some drags (Safari links) use
    /// their own pasteboard, which is why arming is needed. Returns whether
    /// the panel is armed.
    private func trackExternalDrag(mouse: NSPoint) -> Bool {
        let shelf = ShelfStore.shared
        guard NSEvent.pressedMouseButtons & 1 != 0 else {
            if dragBaseline != nil || externalDrag {
                dragBaseline = nil
                externalDrag = false
                shelf.dropActive = false
                shelf.dropTargeted = false
            }
            return false
        }
        if dragBaseline == nil { dragBaseline = NSPasteboard(name: .drag).changeCount }
        guard !shelf.isDraggingOut, let base = dragBaseline, dropZone.contains(mouse) else { return false }
        if !externalDrag, NSPasteboard(name: .drag).changeCount != base {
            openForDrop()
        }
        return true
    }

    /// Opens the shelf with its drop zone for a drag from another app.
    func openForDrop() {
        let shelf = ShelfStore.shared
        guard !shelf.isDraggingOut else { return }
        if !externalDrag {
            externalDrag = true
            shelf.dropActive = true
        }
        if !NotchState.shared.isExpanded {
            NotchState.shared.tab = .shelf
            expand()
            expandedAt = nil       // no click grace: the drop must land now
        }
        if ignoresMouseEvents { ignoresMouseEvents = false }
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

    /// True while the pointer is on (or just next to) a menu the notch opened,
    /// including its submenus.
    private func overOpenMenu(_ mouse: NSPoint) -> Bool {
        guard !openMenus.isEmpty else { return false }
        return NSApp.windows.contains { w in
            w !== self && w.isVisible && w.level.rawValue >= NSWindow.Level.popUpMenu.rawValue
                && w.frame.insetBy(dx: -10, dy: -10).contains(mouse)
        }
    }

    private func closeOpenMenus() {
        let menus = openMenus
        openMenus.removeAll()
        for m in menus { m.cancelTracking() }
    }

    private func collapse(returnFocus: Bool) {
        closeOpenMenus()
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
