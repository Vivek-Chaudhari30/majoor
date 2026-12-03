import SwiftUI
import AppKit

// MARK: - Model

struct QuickNote: Identifiable, Codable, Equatable {
    let id: UUID
    var text: String
    var created: Date
    var updated: Date
    var pinned: Bool

    var title: String {
        for line in text.split(whereSeparator: \.isNewline) {
            let t = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if !t.isEmpty { return String(t.prefix(60)) }
        }
        return "New note"
    }
}

// MARK: - Store

@MainActor
final class NotesStore: ObservableObject {
    static let shared = NotesStore()

    @Published private(set) var notes: [QuickNote] = []

    private var saveTask: Task<Void, Never>?
    private let fileURL: URL

    private init() {
        let dir = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".majoor", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("notes.json")
        load()
    }

    @discardableResult
    func create(text: String = "") -> QuickNote {
        let now = Date()
        let note = QuickNote(id: UUID(), text: text, created: now, updated: now, pinned: false)
        notes.append(note)
        sortNotes()
        scheduleSave()
        return note
    }

    func update(_ id: UUID, text: String) {
        guard let i = notes.firstIndex(where: { $0.id == id }), notes[i].text != text else { return }
        notes[i].text = text
        notes[i].updated = Date()
        sortNotes()
        scheduleSave()
    }

    func togglePin(_ id: UUID) {
        guard let i = notes.firstIndex(where: { $0.id == id }) else { return }
        notes[i].pinned.toggle()
        sortNotes()
        scheduleSave()
    }

    func delete(_ id: UUID) {
        notes.removeAll { $0.id == id }
        scheduleSave()
    }

    func search(_ query: String) -> [QuickNote] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return notes }
        return notes.filter { $0.text.localizedCaseInsensitiveContains(q) }
    }

    func note(_ id: UUID) -> QuickNote? { notes.first { $0.id == id } }

    /// Saves immediately (call on app terminate).
    func flush() {
        saveTask?.cancel()
        saveTask = nil
        save()
    }

    // MARK: Private

    private func sortNotes() {
        notes.sort {
            if $0.pinned != $1.pinned { return $0.pinned }
            return $0.updated > $1.updated
        }
    }

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 500_000_000)
            guard !Task.isCancelled else { return }
            self?.save()
        }
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            let data = try Data(contentsOf: fileURL)
            let dec = JSONDecoder()
            dec.dateDecodingStrategy = .iso8601
            notes = try dec.decode([QuickNote].self, from: data)
            sortNotes()
            Log.info("Notes loaded: \(notes.count)")
        } catch {
            Log.error("Notes load failed: \(error.localizedDescription)")
        }
    }

    private func save() {
        do {
            let enc = JSONEncoder()
            enc.dateEncodingStrategy = .iso8601
            enc.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try enc.encode(notes)
            try data.write(to: fileURL, options: .atomic)
            try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: fileURL.path)
        } catch {
            Log.error("Notes save failed: \(error.localizedDescription)")
        }
    }
}

// MARK: - View

struct NotesExpandedView: View {
    @ObservedObject private var store = NotesStore.shared
    @State private var openID: UUID?
    @State private var query = ""
    @State private var draft = ""
    @State private var hoveredID: UUID?
    @FocusState private var editorFocused: Bool

    private let secondary = Color.white.opacity(0.55)

    var body: some View {
        Group {
            if let id = openID {
                editor(id)
            } else {
                list
            }
        }
        .frame(maxWidth: .infinity)
        .font(.system(size: 12))
        .foregroundStyle(.white)
    }

    // MARK: List

    private var list: some View {
        VStack(alignment: .leading, spacing: 8) {
            NotchCardHeader(symbol: "note.text", title: "Notes") {
                Spacer()
                Button {
                    open(store.create().id)
                } label: {
                    Image(systemName: "square.and.pencil").font(.system(size: 11, weight: .semibold))
                }
                .buttonStyle(NotchIconStyle(size: 22, restingFill: NotchUI.control))
                .help("New note")
            }

            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(NotchUI.tertiary)
                TextField("Search", text: $query)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12))
                if !query.isEmpty {
                    Button { query = "" } label: {
                        Image(systemName: "xmark.circle.fill").font(.system(size: 11))
                            .foregroundStyle(NotchUI.tertiary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 9)
            .frame(height: 28)
            .background(RoundedRectangle(cornerRadius: 9, style: .continuous).fill(NotchUI.control))

            let results = store.search(query)
            if results.isEmpty {
                Text(query.isEmpty ? "No notes yet" : "No matches")
                    .font(.system(size: 11))
                    .foregroundStyle(secondary)
                    .frame(maxWidth: .infinity, minHeight: 40)
            } else {
                ScrollView {
                    VStack(spacing: 2) {
                        ForEach(results) { note in row(note) }
                    }
                }
                .frame(maxHeight: 150)
                .notchListFade(top: 0, bottom: 0.9)
            }
        }
    }

    private func row(_ note: QuickNote) -> some View {
        HStack(spacing: 6) {
            if note.pinned {
                Image(systemName: "pin.fill").font(.system(size: 9)).foregroundStyle(secondary)
            }
            Text(note.title)
                .font(.system(size: 12, weight: .medium))
                .lineLimit(1)
            Spacer(minLength: 4)
            if hoveredID == note.id {
                Button {
                    store.flush()
                    PrompterController.shared.start(noteID: note.id)
                } label: {
                    Image(systemName: "play.fill").font(.system(size: 9)).foregroundStyle(secondary)
                }
                .buttonStyle(.plain)
                .help("Play in the prompter")
                Button { store.delete(note.id) } label: {
                    Image(systemName: "trash").font(.system(size: 10)).foregroundStyle(secondary)
                }
                .buttonStyle(.plain)
            } else {
                Text(relative(note.updated))
                    .font(.system(size: 10))
                    .foregroundStyle(secondary)
            }
        }
        .padding(.horizontal, 8).padding(.vertical, 6)
        .background(RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(hoveredID == note.id ? 0.08 : 0)))
        .contentShape(Rectangle())
        .onTapGesture { open(note.id) }
        .onHover { hoveredID = $0 ? note.id : (hoveredID == note.id ? nil : hoveredID) }
    }

    // MARK: Editor

    private func editor(_ id: UUID) -> some View {
        let note = store.note(id)
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Button { close(id) } label: {
                    Image(systemName: "chevron.left").font(.system(size: 12, weight: .semibold))
                }
                .buttonStyle(.plain)
                Text(note?.title ?? "New note")
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(1)
                Spacer()
                Button {
                    store.flush()
                    PrompterController.shared.start(noteID: id)
                } label: {
                    Image(systemName: "play.rectangle").font(.system(size: 11))
                }
                .buttonStyle(.plain)
                .help("Play as a script in the prompter")
                Button { store.togglePin(id) } label: {
                    Image(systemName: (note?.pinned ?? false) ? "pin.fill" : "pin").font(.system(size: 11))
                }
                .buttonStyle(.plain)
                Button {
                    store.delete(id)
                    openID = nil
                } label: {
                    Image(systemName: "trash").font(.system(size: 11))
                }
                .buttonStyle(.plain)
            }

            TextEditor(text: $draft)
                .font(.system(size: 12))
                .scrollContentBackground(.hidden)
                .focused($editorFocused)
                .padding(4)
                .frame(height: 150)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color.white.opacity(0.06)))
                .onChange(of: draft) { _, new in store.update(id, text: new) }
        }
    }

    // MARK: Actions

    private func open(_ id: UUID) {
        draft = store.note(id)?.text ?? ""
        openID = id
        DispatchQueue.main.async { editorFocused = true }
    }

    private func close(_ id: UUID) {
        if draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            store.delete(id)
        }
        editorFocused = false
        openID = nil
    }

    private func relative(_ date: Date) -> String {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .abbreviated
        return f.localizedString(for: date, relativeTo: Date())
    }
}
