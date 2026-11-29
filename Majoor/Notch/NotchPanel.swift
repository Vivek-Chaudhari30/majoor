import AppKit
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
    private weak var currentScreen: NSScreen?
    private var targetApp: NSRunningApplication?
    private var clickMonitor: Any?
    private var keyMonitor: Any?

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
        contentView = host
    }

    /// Key only while expanded, so text fields (Notes, search) can take typing.
    override var canBecomeKey: Bool { NotchState.shared.isExpanded }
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
            state.notchHeight = screen.safeAreaInsets.top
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
            if event.keyCode == 53, NotchState.shared.isExpanded { // Escape
                self?.collapse(returnFocus: true)
                return nil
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

        if !state.isExpanded,
           let screen = NSScreen.screens.first(where: { NSMouseInRect(mouse, $0.frame, false) }),
           screen != currentScreen {
            place(on: screen)
        }

        let inside = islandRect(margin: state.isExpanded ? 14 : 2).contains(mouse)
        if ignoresMouseEvents == inside { ignoresMouseEvents = !inside }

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
