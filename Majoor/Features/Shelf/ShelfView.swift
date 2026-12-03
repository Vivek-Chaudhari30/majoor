import SwiftUI

// MARK: - Shelf tab

/// The Shelf tab: a grid of dropped things with actions for the selection
/// (or the whole shelf when nothing is selected). While a drag from another
/// app is near the notch, a drop zone covers it.
struct ShelfTabView: View {
    @ObservedObject private var store = ShelfStore.shared
    @ObservedObject private var rec = RecordingModeController.shared
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default
    private let shareAnchor = AnchorBox()

    private var hidden: Bool { rec.isOn && !store.revealWhileRecording }
    private var selected: [ShelfItem] { store.items(store.selection) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            header
            Group {
                if hidden {
                    privatePlaceholder
                } else if store.items.isEmpty {
                    emptyState
                } else {
                    grid
                }
            }
            .frame(maxWidth: .infinity)
            .opacity(store.dropActive ? 0 : 1)
            .overlay { if store.dropActive { dropZone } }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .notchCard()
        .animation(.easeInOut(duration: 0.15), value: store.dropActive)
        .animation(.easeInOut(duration: 0.12), value: store.dropTargeted)
        .onChange(of: rec.isOn) { _, on in
            // Nothing hidden stays selected (keyboard shortcuts act on it).
            if on { store.selection = [] } else { store.revealWhileRecording = false }
        }
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 6) {
            Image(systemName: "tray.full").font(.system(size: 12, weight: .semibold))
                .foregroundStyle(NotchUI.secondary)
            Text("Shelf").notchTitle()
            Text(summary)
                .font(.system(size: 11))
                .foregroundStyle(NotchUI.tertiary)
                .lineLimit(1)
            if store.pending > 0 {
                ProgressView().controlSize(.mini)
            }
            if let notice = store.notice {
                Text(notice)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(Color(red: 1.0, green: 0.72, blue: 0.25)) // status colour
                    .lineLimit(1)
                    .transition(.opacity)
            }
            Spacer(minLength: 6)
            if !hidden && !store.items.isEmpty {
                if store.selection.isEmpty { shelfActions } else { selectionActions }
            }
            expiryMenu
        }
        .foregroundStyle(Color.white.opacity(0.7))
        .background(AnchorView(box: shareAnchor).frame(width: 1, height: 1), alignment: .trailing)
    }

    private var summary: String {
        let n = store.items.count
        guard n > 0 else { return "" }
        if !store.selection.isEmpty && !hidden { return "\(store.selection.count) of \(n) selected" }
        return n == 1 ? "1 item" : "\(n) items"
    }

    private var shelfActions: some View {
        HStack(spacing: 4) {
            chip("AirDrop all", "dot.radiowaves.left.and.right") { store.airDrop(store.items) }
            chip("Clear", "trash") { store.clear() }
        }
    }

    private var selectionActions: some View {
        HStack(spacing: 2) {
            icon("dot.radiowaves.left.and.right", "AirDrop") { store.airDrop(selected) }
            icon("square.and.arrow.up", "Share") {
                if let v = shareAnchor.view { ShelfMenu.showSharePicker(for: selected, from: v) }
            }
            icon("eye", "Quick Look (Space)") { ShelfQuickLook.shared.toggle(selected) }
            if selected.contains(where: { $0.kind == .file }) {
                icon("folder", "Reveal in Finder") { store.reveal(selected) }
            }
            icon("doc.on.doc", "Copy") { store.copyToPasteboard(selected) }
            icon("xmark", "Remove from shelf") { store.remove(store.selection) }
        }
    }

    private var expiryMenu: some View {
        Menu {
            ForEach(ShelfExpiry.allCases) { e in
                Button {
                    store.expiry = e
                } label: {
                    if store.expiry == e { Label(e.label, systemImage: "checkmark") } else { Text(e.label) }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "clock").font(.system(size: 10, weight: .semibold))
                Text(store.expiry.label).font(.system(size: 11, weight: .medium))
            }
            .foregroundStyle(NotchUI.secondary)
            .padding(.horizontal, 8)
            .frame(height: 22)
            .background(Capsule().fill(NotchUI.control))
            .contentShape(Capsule())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .help("Keep items for \(store.expiry.label.lowercased())")
    }

    private func chip(_ title: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 3) {
                Image(systemName: symbol).font(.system(size: 9, weight: .semibold))
                Text(title).font(.system(size: 10, weight: .medium))
            }
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(Capsule().fill(Color.white.opacity(0.08)))
        }
        .buttonStyle(.plain)
    }

    private func icon(_ symbol: String, _ help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 10, weight: .semibold))
                .frame(width: 22, height: 20)
                .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Color.white.opacity(0.08)))
        }
        .buttonStyle(.plain)
        .help(help)
    }

    // MARK: Content

    private static let columns = [GridItem(.adaptive(minimum: 76, maximum: 76), spacing: 8)]

    private var grid: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVGrid(columns: Self.columns, alignment: .leading, spacing: 8) {
                ForEach(store.items) { item in
                    ShelfTile(item: item, selected: store.selection.contains(item.id), theme: theme)
                }
            }
            .padding(.vertical, 2)
            .frame(maxWidth: .infinity, alignment: .leading)
            // Clicks on empty space clear the selection. A background, so it
            // never fires for clicks the tiles already handled.
            .background(Color.black.opacity(0.001).onTapGesture { store.selection = [] })
        }
        .frame(height: store.items.count > 7 ? 212 : 104)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "tray.and.arrow.down")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(NotchUI.secondary)
                .frame(width: 44, height: 44)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.18), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                )
                .padding(.bottom, 2)
            Text("Drop files, images, links or text on the notch")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(NotchUI.label)
            Text("Drag them out into any app later, or AirDrop them.")
                .font(.system(size: 11))
                .foregroundStyle(NotchUI.tertiary)
        }
        .frame(maxWidth: .infinity, minHeight: 130)
    }

    private var privatePlaceholder: some View {
        VStack(spacing: 6) {
            Image(systemName: "eye.slash").font(.system(size: 18, weight: .light))
            Text("Shelf hidden while recording")
                .font(.system(size: 12))
            Button("Show anyway") { store.revealWhileRecording = true }
                .buttonStyle(.plain)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.5))
        }
        .foregroundStyle(Color.white.opacity(0.6))
        .frame(maxWidth: .infinity, minHeight: 104)
    }

    private var dropZone: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(white: 0.07))
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(theme.accent.opacity(store.dropTargeted ? 0.22 : 0.08))
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(theme.accent.opacity(store.dropTargeted ? 1 : 0.55),
                              style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
            VStack(spacing: 5) {
                Image(systemName: "tray.and.arrow.down.fill")
                    .font(.system(size: 22, weight: .medium))
                    .scaleEffect(store.dropTargeted ? 1.12 : 1)
                Text(store.dropTargeted ? "Release to add to Shelf" : "Drop here to add to Shelf")
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(Color.white.opacity(store.dropTargeted ? 1 : 0.75))
        }
        .frame(minHeight: 104)
        .allowsHitTesting(false)
    }
}

// MARK: - Tile

private struct ShelfTile: View {
    let item: ShelfItem
    let selected: Bool
    let theme: NotchTheme
    @State private var thumb: NSImage?

    var body: some View {
        VStack(spacing: 3) {
            preview
                .frame(width: ShelfThumbnails.side, height: ShelfThumbnails.side)
            Text(item.name)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white)
                .lineLimit(1)
                .truncationMode(.middle)
            Text(item.sizeText ?? " ")
                .font(.system(size: 9).monospacedDigit())
                .foregroundStyle(Color.white.opacity(0.45))
                .lineLimit(1)
        }
        .padding(.vertical, 5)
        .padding(.horizontal, 4)
        .frame(width: 76)
        .background(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(selected ? theme.accent.opacity(0.35) : Color.clear)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .strokeBorder(selected ? theme.accent.opacity(0.9) : Color.clear, lineWidth: 1)
        )
        .overlay(ShelfTileInteraction(id: item.id))
        .help(helpText)
        .onAppear(perform: loadThumb)
    }

    @ViewBuilder
    private var preview: some View {
        switch item.kind {
        case .file:
            if let thumb {
                Image(nsImage: thumb)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                    .shadow(color: .black.opacity(0.4), radius: 2, y: 1)
            } else {
                Image(systemName: item.isDirectory ? "folder.fill" : "doc.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(Color.white.opacity(0.4))
            }
        case .link:
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.white.opacity(0.1))
                .overlay(Image(systemName: "link").font(.system(size: 20, weight: .medium)).foregroundStyle(.white.opacity(0.8)))
                .padding(4)
        case .text:
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(Color.white.opacity(0.9))
                .overlay(alignment: .topLeading) {
                    Text(item.text ?? "")
                        .font(.system(size: 6))
                        .foregroundStyle(.black.opacity(0.75))
                        .lineLimit(7)
                        .padding(4)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
        }
    }

    private var helpText: String {
        switch item.kind {
        case .file: return ShelfStore.shared.fileURL(for: item)?.path ?? item.name
        case .link: return item.url ?? item.name
        case .text: return String((item.text ?? "").prefix(300))
        }
    }

    private func loadThumb() {
        guard item.kind == .file, thumb == nil, let url = ShelfStore.shared.fileURL(for: item) else { return }
        ShelfThumbnails.shared.load(item, url: url) { thumb = $0 }
    }
}

// MARK: - Collapsed wing badge

/// Right-wing badge: tray + count, shown while the shelf has anything on it.
struct ShelfCompactView: View {
    @ObservedObject private var store = ShelfStore.shared

    var body: some View {
        if !store.items.isEmpty {
            HStack(spacing: 4) {
                Image(systemName: "tray.full.fill")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85))
                Text("\(store.items.count)")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 4)
                    .background(Capsule().fill(Color.white.opacity(0.85)))
            }
            .frame(height: 22)
            .help("Shelf: \(store.items.count) item\(store.items.count == 1 ? "" : "s")")
        }
    }
}
