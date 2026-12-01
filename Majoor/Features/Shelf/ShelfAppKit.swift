import AppKit
import Quartz
import SwiftUI

// MARK: - Drop target

/// The notch panel's content view: hosts the SwiftUI island and takes drops
/// for the shelf. It only sees drags while the panel accepts mouse events,
/// which `NotchPanel` turns on when a file drag comes near the notch, so it
/// never steals clicks otherwise. Drops outside the visible island are refused.
final class NotchDropView: NSView {
    static let types: [NSPasteboard.PasteboardType] =
        [.fileURL, .URL, .png, .tiff, .string] + NSFilePromiseReceiver.readableDraggedTypes.map { .init($0) }

    init(host: NSView) {
        super.init(frame: host.frame)
        host.autoresizingMask = [.width, .height]
        host.frame = bounds
        addSubview(host)
        registerForDraggedTypes(Self.types)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    private func islandContains(_ info: NSDraggingInfo) -> Bool {
        let p = convert(info.draggingLocation, from: nil)
        let state = NotchState.shared
        var size = state.islandSize
        // Just expanded for this drag: SwiftUI hasn't reported the new size yet.
        if state.isExpanded, size.height < state.notchHeight + 60 {
            size = CGSize(width: max(size.width, 660), height: state.notchHeight + 140)
        }
        let rect = NSRect(x: bounds.midX - size.width / 2, y: bounds.maxY - size.height,
                          width: size.width, height: size.height).insetBy(dx: -8, dy: -8)
        return rect.contains(p)
    }

    private func operation(for info: NSDraggingInfo) -> NSDragOperation {
        let store = ShelfStore.shared
        // Our own tiles being dragged back in: not a drop.
        guard !store.isDraggingOut, info.draggingSource as? ShelfTileNSView == nil else { return [] }
        // A drag reached the armed panel before the notch noticed it.
        if !NotchState.shared.isExpanded { (window as? NotchPanel)?.openForDrop() }
        let inside = NotchState.shared.isExpanded && islandContains(info)
        if store.dropTargeted != inside { store.dropTargeted = inside }
        if inside && NotchState.shared.tab != .shelf { NotchState.shared.tab = .shelf }
        return inside ? .copy : []
    }

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation { operation(for: sender) }
    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation { operation(for: sender) }
    override func draggingExited(_ sender: NSDraggingInfo?) { ShelfStore.shared.dropTargeted = false }
    // Updates while the cursor rests, so the zone lights up once the island has grown.
    override func wantsPeriodicDraggingUpdates() -> Bool { true }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        guard operation(for: sender) == .copy else { return false }
        return ShelfStore.shared.ingest(sender.draggingPasteboard)
    }

    override func concludeDragOperation(_ sender: NSDraggingInfo?) {
        ShelfStore.shared.dropTargeted = false
    }
}

// MARK: - Tiles (selection, drag out, context menu)

/// Transparent AppKit layer over each SwiftUI tile. Handles click selection
/// (⌘ toggles, ⇧ extends), double-click to open, right-click menu, and
/// dragging the selection out as real file/URL/text pasteboard items so
/// Finder, Mail, Slack and browsers all accept it.
struct ShelfTileInteraction: NSViewRepresentable {
    let id: UUID

    func makeNSView(context: Context) -> ShelfTileNSView {
        let v = ShelfTileNSView()
        v.itemID = id
        return v
    }

    func updateNSView(_ nsView: ShelfTileNSView, context: Context) { nsView.itemID = id }
}

final class ShelfTileNSView: NSView, NSDraggingSource {
    var itemID = UUID()
    private var downEvent: NSEvent?
    private var dragged = false
    private var deferredSelectOnly = false

    private var store: ShelfStore { ShelfStore.shared }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {
        downEvent = event
        dragged = false
        deferredSelectOnly = false
        window?.makeKey()
        if event.clickCount == 2, let item = store.items.first(where: { $0.id == itemID }) {
            store.open(item)
            return
        }
        let flags = event.modifierFlags
        if flags.contains(.command) {
            if store.selection.contains(itemID) { store.selection.remove(itemID) } else { store.selection.insert(itemID) }
        } else if flags.contains(.shift), let anchor = store.items.firstIndex(where: { store.selection.contains($0.id) }),
                  let here = store.items.firstIndex(where: { $0.id == itemID }) {
            let range = min(anchor, here)...max(anchor, here)
            store.selection.formUnion(store.items[range].map(\.id))
        } else if store.selection.contains(itemID) {
            // Might be the start of a multi-item drag: narrow on mouse up.
            deferredSelectOnly = store.selection.count > 1
        } else {
            store.selection = [itemID]
        }
    }

    override func mouseDragged(with event: NSEvent) {
        guard !dragged, let down = downEvent else { return }
        let a = down.locationInWindow, b = event.locationInWindow
        guard hypot(b.x - a.x, b.y - a.y) > 3 else { return }
        dragged = true
        let ids = store.selection.contains(itemID) ? store.selection : [itemID]
        let list = store.items.filter { ids.contains($0.id) }
        let items: [NSDraggingItem] = list.enumerated().compactMap { offset, item in
            guard let writer = store.pasteboardWriter(for: item) else { return nil }
            let d = NSDraggingItem(pasteboardWriter: writer)
            let side: CGFloat = 48
            let p = convert(down.locationInWindow, from: nil)
            let frame = NSRect(x: p.x - side / 2 + CGFloat(offset) * 6, y: p.y - side / 2 - CGFloat(offset) * 6,
                               width: side, height: side)
            d.setDraggingFrame(frame, contents: dragImage(for: item))
            return d
        }
        guard !items.isEmpty else { return }
        // The panel is non-activating; make Majoor the active drag source.
        NSApp.activate(ignoringOtherApps: true)
        let session = beginDraggingSession(with: items, event: down, source: self)
        session.animatesToStartingPositionsOnCancelOrFail = true
        session.draggingFormation = .pile
    }

    override func mouseUp(with event: NSEvent) {
        if !dragged && deferredSelectOnly { store.selection = [itemID] }
        downEvent = nil
    }

    override func menu(for event: NSEvent) -> NSMenu? {
        if !store.selection.contains(itemID) { store.selection = [itemID] }
        return ShelfMenu.make(for: store.items(store.selection), anchor: self)
    }

    private func dragImage(for item: ShelfItem) -> NSImage {
        if let thumb = ShelfThumbnails.shared.cached(item.id) { return thumb }
        switch item.kind {
        case .file:
            if let url = store.fileURL(for: item) { return NSWorkspace.shared.icon(forFile: url.path) }
            return NSWorkspace.shared.icon(for: .data)
        case .link: return NSImage(systemSymbolName: "link", accessibilityDescription: nil) ?? NSImage()
        case .text: return NSImage(systemSymbolName: "text.alignleft", accessibilityDescription: nil) ?? NSImage()
        }
    }

    // NSDraggingSource
    func draggingSession(_ session: NSDraggingSession,
                         sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        // Copy only: a referenced original must never be moved out of its folder.
        context == .outsideApplication ? [.copy, .generic] : []
    }

    func draggingSession(_ session: NSDraggingSession, willBeginAt screenPoint: NSPoint) {
        store.isDraggingOut = true
    }

    func draggingSession(_ session: NSDraggingSession, endedAt screenPoint: NSPoint, operation: NSDragOperation) {
        store.isDraggingOut = false
        Log.info("Shelf: drag out ended (operation \(operation.rawValue)).")
    }
}

// MARK: - Menu & sharing

@MainActor
enum ShelfMenu {
    /// Right-click menu for the selected items.
    static func make(for list: [ShelfItem], anchor: NSView) -> NSMenu {
        let menu = NSMenu()
        let store = ShelfStore.shared
        let many = list.count > 1
        menu.addItem(ActionItem("AirDrop", "dot.radiowaves.left.and.right") { store.airDrop(list) })
        let objects = store.shareObjects(for: list)
        if !objects.isEmpty {
            let share = NSSharingServicePicker(items: objects).standardShareMenuItem
            menu.addItem(share)
        }
        menu.addItem(.separator())
        menu.addItem(ActionItem("Quick Look", "eye") { ShelfQuickLook.shared.toggle(list) })
        if list.contains(where: { $0.kind == .file }) {
            menu.addItem(ActionItem("Reveal in Finder", "folder") { store.reveal(list) })
        }
        if !many, let item = list.first {
            menu.addItem(ActionItem(item.kind == .link ? "Open Link" : "Open", "arrow.up.forward.app") { store.open(item) })
        }
        menu.addItem(ActionItem("Copy", "doc.on.doc") { store.copyToPasteboard(list) })
        menu.addItem(.separator())
        menu.addItem(ActionItem(many ? "Remove \(list.count) Items" : "Remove", "xmark") {
            store.remove(Set(list.map(\.id)))
        })
        return menu
    }

    static func showSharePicker(for list: [ShelfItem], from view: NSView) {
        let objects = ShelfStore.shared.shareObjects(for: list)
        guard !objects.isEmpty else { return }
        NSSharingServicePicker(items: objects).show(relativeTo: view.bounds, of: view, preferredEdge: .minY)
    }

    /// NSMenuItem that runs a closure.
    final class ActionItem: NSMenuItem {
        private let handler: () -> Void
        init(_ title: String, _ symbol: String, _ handler: @escaping () -> Void) {
            self.handler = handler
            super.init(title: title, action: #selector(run), keyEquivalent: "")
            target = self
            image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
        }
        required init(coder: NSCoder) { fatalError("init(coder:) is not used") }
        @objc private func run() { handler() }
    }
}

/// Lets a SwiftUI button anchor an AppKit popover (the share picker).
final class AnchorBox {
    weak var view: NSView?
}

struct AnchorView: NSViewRepresentable {
    let box: AnchorBox
    func makeNSView(context: Context) -> NSView {
        let v = NSView()
        box.view = v
        return v
    }
    func updateNSView(_ nsView: NSView, context: Context) { box.view = nsView }
}

// MARK: - Quick Look

/// Quick Look for shelf items. `NotchPanel` is the panel's controller (it's
/// key while you use the shelf); the data source is set directly as well so
/// it also works when another window happens to be key.
final class ShelfQuickLook: NSObject, QLPreviewPanelDataSource, QLPreviewPanelDelegate {
    static let shared = ShelfQuickLook()
    private var urls: [URL] = []

    var isVisible: Bool {
        QLPreviewPanel.sharedPreviewPanelExists() && QLPreviewPanel.shared().isVisible
    }

    @MainActor
    func toggle(_ list: [ShelfItem]) {
        guard let panel = QLPreviewPanel.shared() else { return }
        if isVisible { panel.orderOut(nil); return }
        let store = ShelfStore.shared
        // Links can't be previewed; open them instead.
        let links = list.filter { $0.kind == .link }
        urls = list.filter { $0.kind != .link }.compactMap(store.previewURL(for:))
        if urls.isEmpty {
            links.first.map(store.open)
            return
        }
        NSApp.activate(ignoringOtherApps: true)
        panel.dataSource = self
        panel.delegate = self
        panel.currentPreviewItemIndex = 0
        panel.reloadData()
        panel.makeKeyAndOrderFront(nil)
    }

    func attach(_ panel: QLPreviewPanel) {
        panel.dataSource = self
        panel.delegate = self
    }

    func numberOfPreviewItems(in panel: QLPreviewPanel!) -> Int { urls.count }

    func previewPanel(_ panel: QLPreviewPanel!, previewItemAt index: Int) -> QLPreviewItem! {
        urls[index] as NSURL
    }
}
