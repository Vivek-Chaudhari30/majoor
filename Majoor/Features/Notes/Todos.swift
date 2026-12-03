import SwiftUI
import AppKit
import UserNotifications

// MARK: - Model

struct TodoItem: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var done: Bool
    var created: Date
    var completed: Date?
    /// When to pop up a reminder. Cleared once it has fired.
    var remindAt: Date?
}

// MARK: - Store

/// To-dos with optional "remind me in…" reminders. Saved to
/// `~/.majoor/todos.json`. A due reminder drops a banner out of the notch
/// (`alerting`), plays a sound and posts a macOS notification.
@MainActor
final class TodosStore: ObservableObject {
    static let shared = TodosStore()

    @Published private(set) var items: [TodoItem] = []
    /// The reminder currently shown under the notch, if any. Shown through
    /// `NotchAlertCenter` (Snooze / Done, close = dismiss).
    @Published private(set) var alerting: TodoItem? {
        didSet {
            guard oldValue?.id != alerting?.id else { return }
            if let old = oldValue { NotchAlertCenter.shared.remove(id: Self.alertID(old.id)) }
            if let item = alerting { NotchAlertCenter.shared.post(reminderAlert(item)) }
        }
    }

    private var queue: [UUID] = []
    private var saveTask: Task<Void, Never>?
    private var checker: Timer?
    private let fileURL: URL

    static let snoozeMinutes: Double = 10

    private init() {
        let dir = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".majoor", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("todos.json")
        load()
        updateChecker()
        // Reminders that came due while Majoor was closed fire right away.
        checkDue()
        dropOrphanedSystemNotifications()
    }

    /// Backup notifications for to-dos that no longer exist or no longer
    /// have a reminder (deleted or edited while Majoor was closed). Only
    /// to-dos schedule notifications in Majoor, so every pending one is ours.
    private func dropOrphanedSystemNotifications() {
        let keep = Set(items.filter { !$0.done && $0.remindAt != nil }.map(\.id.uuidString))
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let stale = requests.map(\.identifier).filter { !keep.contains($0) }
            guard !stale.isEmpty else { return }
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: stale)
            Log.info("Todos: removed \(stale.count) orphaned reminder notification(s).")
        }
    }

    // MARK: Lists

    var open: [TodoItem] { items.filter { !$0.done } }
    var finished: [TodoItem] { items.filter(\.done).sorted { ($0.completed ?? .distantPast) > ($1.completed ?? .distantPast) } }

    /// The soonest pending reminder.
    var nextReminder: TodoItem? {
        items.filter { !$0.done && $0.remindAt != nil }.min { $0.remindAt! < $1.remindAt! }
    }

    // MARK: Editing

    @discardableResult
    func add(_ title: String) -> TodoItem? {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return nil }
        let item = TodoItem(id: UUID(), title: t, done: false, created: Date(), completed: nil, remindAt: nil)
        items.append(item)
        scheduleSave()
        return item
    }

    func toggle(_ id: UUID) {
        guard let i = index(id) else { return }
        items[i].done.toggle()
        items[i].completed = items[i].done ? Date() : nil
        if items[i].done {
            setReminder(id, at: nil)
            if alerting?.id == id { dismissAlert() }
        }
        scheduleSave()
    }

    func rename(_ id: UUID, to title: String) {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let i = index(id), !t.isEmpty, items[i].title != t else { return }
        items[i].title = t
        scheduleSave()
    }

    func delete(_ id: UUID) {
        items.removeAll { $0.id == id }
        removeSystemNotification(id)
        queue.removeAll { $0 == id }
        if alerting?.id == id { showNextAlert() }
        updateChecker()
        scheduleSave()
    }

    func clearFinished() {
        items.removeAll(where: \.done)
        scheduleSave()
    }

    // MARK: Reminders

    func remind(_ id: UUID, inMinutes minutes: Double) {
        setReminder(id, at: Date().addingTimeInterval(minutes * 60))
    }

    func remindTomorrowMorning(_ id: UUID) {
        let cal = Calendar.current
        let tomorrow = cal.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        let at = cal.date(bySettingHour: 9, minute: 0, second: 0, of: tomorrow) ?? tomorrow
        setReminder(id, at: at)
    }

    func setReminder(_ id: UUID, at date: Date?) {
        guard let i = index(id) else { return }
        items[i].remindAt = date
        removeSystemNotification(id)
        if let date {
            scheduleSystemNotification(items[i], at: date)
            Log.info("Todos: reminder set for \(date)")
        }
        updateChecker()
        scheduleSave()
    }

    /// Banner "Done": ticks the item off.
    func completeAlert() {
        guard let item = alerting else { return }
        toggle(item.id)
        if alerting?.id == item.id { showNextAlert() }
    }

    /// Banner "Snooze": asks again in 10 minutes.
    func snoozeAlert() {
        guard let item = alerting else { return }
        remind(item.id, inMinutes: Self.snoozeMinutes)
        showNextAlert()
    }

    func dismissAlert() { showNextAlert() }

    private static func alertID(_ id: UUID) -> String { "reminder:\(id.uuidString)" }

    /// Same banner as before, on the shared alert system: stays until
    /// handled, outside clicks don't dismiss it, sound "Glass".
    private func reminderAlert(_ item: TodoItem) -> NotchAlert {
        NotchAlert(
            id: Self.alertID(item.id), kind: .reminder, priority: .critical,
            symbol: "bell.fill", tint: NotchAlertTint.reminder,
            eyebrow: "Reminder", title: item.title,
            actions: [
                .init(title: "Snooze \(Int(Self.snoozeMinutes))m") { TodosStore.shared.snoozeAlert() },
                .init(title: "Done", style: .primary) { TodosStore.shared.completeAlert() },
            ],
            duration: nil, bounces: true,
            onDismiss: { TodosStore.shared.dismissAlert() })
    }

    #if DEBUG
    /// Fires the first open item's reminder now (for testing).
    func debugFireFirst() {
        guard let first = open.first else { return }
        setReminder(first.id, at: Date().addingTimeInterval(-1))
        checkDue()
    }
    #endif

    // MARK: Private

    private func index(_ id: UUID) -> Int? { items.firstIndex { $0.id == id } }

    /// Runs a 1 s check only while a reminder is pending.
    private func updateChecker() {
        let pending = items.contains { !$0.done && $0.remindAt != nil }
        if pending, checker == nil {
            let t = Timer(timeInterval: 1, repeats: true) { _ in
                Task { @MainActor in TodosStore.shared.checkDue() }
            }
            RunLoop.main.add(t, forMode: .common)
            checker = t
        } else if !pending, let t = checker {
            t.invalidate()
            checker = nil
        }
    }

    private func checkDue() {
        let now = Date()
        var fired = false
        for i in items.indices where !items[i].done {
            guard let at = items[i].remindAt, at <= now else { continue }
            items[i].remindAt = nil
            if !queue.contains(items[i].id), alerting?.id != items[i].id { queue.append(items[i].id) }
            fired = true
            Log.info("Todos: reminder due")
        }
        guard fired else { return }
        scheduleSave()
        updateChecker()
        if alerting == nil { showNextAlert() }
    }

    private func showNextAlert() {
        while let id = queue.first {
            queue.removeFirst()
            if let item = items.first(where: { $0.id == id && !$0.done }) {
                alerting = item
                return
            }
        }
        alerting = nil
    }

    // System notification as a backup, e.g. when the screen is locked or
    // you're away. Asked for the first time a reminder is set.
    private func scheduleSystemNotification(_ item: TodoItem, at date: Date) {
        let center = UNUserNotificationCenter.current()
        let id = item.id.uuidString
        let title = item.title
        let seconds = max(1, date.timeIntervalSinceNow)
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = "Reminder"
            content.body = title
            content.sound = nil // the notch already plays a sound
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
            center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
        }
    }

    private func removeSystemNotification(_ id: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id.uuidString])
    }

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 500_000_000)
            guard !Task.isCancelled else { return }
            self?.save()
        }
    }

    func flush() {
        saveTask?.cancel()
        saveTask = nil
        save()
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            let dec = JSONDecoder()
            dec.dateDecodingStrategy = .iso8601
            items = try dec.decode([TodoItem].self, from: Data(contentsOf: fileURL))
            Log.info("Todos loaded: \(items.count)")
        } catch {
            Log.error("Todos load failed: \(error.localizedDescription)")
        }
    }

    private func save() {
        do {
            let enc = JSONEncoder()
            enc.dateEncodingStrategy = .iso8601
            enc.outputFormatting = [.prettyPrinted, .sortedKeys]
            try enc.encode(items).write(to: fileURL, options: .atomic)
            try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: fileURL.path)
        } catch {
            Log.error("Todos save failed: \(error.localizedDescription)")
        }
    }
}

// MARK: - Shared style

private let todoAccent = Color(red: 1.0, green: 0.78, blue: 0.3)

private func reminderText(_ date: Date) -> String {
    let secs = date.timeIntervalSinceNow
    if secs < 60 { return "<1m" }
    if secs < 3600 { return "\(Int((secs / 60).rounded(.up)))m" }
    if Calendar.current.isDateInToday(date) {
        return date.formatted(date: .omitted, time: .shortened)
    }
    return date.formatted(.dateTime.weekday(.abbreviated).hour().minute())
}

// MARK: - List view (left half of the Notes tab)

struct TodosView: View {
    @ObservedObject private var store = TodosStore.shared
    @State private var newTitle = ""
    @State private var editingID: UUID?
    @State private var editText = ""
    @State private var hoveredID: UUID?
    @State private var showFinished = false
    @FocusState private var addFocused: Bool
    @FocusState private var editFocused: Bool

    private let secondary = Color.white.opacity(0.55)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            NotchCardHeader(symbol: "checklist", title: "To-do") {
                if !store.open.isEmpty {
                    Text("\(store.open.count)")
                        .font(.system(size: 10.5, weight: .bold).monospacedDigit())
                        .foregroundStyle(.black)
                        .padding(.horizontal, 6)
                        .frame(height: 16)
                        .background(Capsule().fill(todoAccent))
                }
                Spacer()
                if !store.finished.isEmpty {
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) { showFinished.toggle() }
                    } label: {
                        Text(showFinished ? "Hide done" : "Done \(store.finished.count)")
                    }
                    .buttonStyle(NotchTextButtonStyle())
                }
            }

            HStack(spacing: 6) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(todoAccent.opacity(0.9))
                TextField("Add a to-do and press Return", text: $newTitle)
                    .textFieldStyle(.plain)
                    .focused($addFocused)
                    .onSubmit {
                        if store.add(newTitle) != nil { newTitle = "" }
                        addFocused = true
                    }
            }
            .padding(.horizontal, 9)
            .frame(height: 28)
            .background(RoundedRectangle(cornerRadius: 9, style: .continuous).fill(NotchUI.control))

            ScrollView {
                VStack(spacing: 2) {
                    if store.open.isEmpty && !showFinished {
                        VStack(spacing: 6) {
                            Image(systemName: store.finished.isEmpty ? "checklist" : "checkmark.circle.fill")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundStyle(store.finished.isEmpty ? NotchUI.tertiary : todoAccent)
                                .symbolEffect(.bounce, value: store.open.isEmpty)
                            Text(store.finished.isEmpty ? "Nothing to do yet" : "All done")
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(NotchUI.tertiary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 90)
                    }
                    ForEach(store.open) { row($0) }
                    if showFinished {
                        ForEach(store.finished) { row($0) }
                        Button("Clear done") { store.clearFinished(); showFinished = false }
                            .buttonStyle(.plain)
                            .font(.system(size: 11))
                            .foregroundStyle(secondary)
                            .padding(.top, 4)
                    }
                }
            }
            .frame(maxHeight: 150)
        }
        .font(.system(size: 12))
        .foregroundStyle(.white)
    }

    private func row(_ item: TodoItem) -> some View {
        HStack(spacing: 8) {
            Button {
                withAnimation(.easeInOut(duration: 0.15)) { store.toggle(item.id) }
            } label: {
                Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 14))
                    .foregroundStyle(item.done ? todoAccent : Color.white.opacity(0.5))
            }
            .buttonStyle(.plain)
            .help(item.done ? "Mark as not done" : "Mark as done")

            if editingID == item.id {
                TextField("", text: $editText)
                    .textFieldStyle(.plain)
                    .focused($editFocused)
                    .onSubmit { commitEdit() }
                    .onChange(of: editFocused) { _, focused in if !focused { commitEdit() } }
            } else {
                Text(item.title)
                    .font(.system(size: 12, weight: .medium))
                    .strikethrough(item.done, color: .white.opacity(0.4))
                    .foregroundStyle(item.done ? secondary : .white)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .onTapGesture(count: 2) { beginEdit(item) }
            }

            if !item.done {
                if let at = item.remindAt {
                    HStack(spacing: 3) {
                        Image(systemName: "bell.fill").font(.system(size: 9))
                        Text(reminderText(at)).monospacedDigit()
                    }
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(todoAccent)
                }
                remindMenu(item)
                    .opacity(hoveredID == item.id || item.remindAt != nil ? 1 : 0.35)
            }
            if hoveredID == item.id {
                Button { store.delete(item.id) } label: {
                    Image(systemName: "trash").font(.system(size: 10)).foregroundStyle(secondary)
                }
                .buttonStyle(.plain)
                .help("Delete")
            }
        }
        .padding(.horizontal, 8).padding(.vertical, 5)
        .background(RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(hoveredID == item.id ? 0.08 : 0)))
        .onHover { hoveredID = $0 ? item.id : (hoveredID == item.id ? nil : hoveredID) }
    }

    private func remindMenu(_ item: TodoItem) -> some View {
        Menu {
            Section("Remind me in") {
                Button("15 minutes") { store.remind(item.id, inMinutes: 15) }
                Button("30 minutes") { store.remind(item.id, inMinutes: 30) }
                Button("1 hour") { store.remind(item.id, inMinutes: 60) }
                Button("2 hours") { store.remind(item.id, inMinutes: 120) }
                Button("4 hours") { store.remind(item.id, inMinutes: 240) }
                Button("Tomorrow, 9 AM") { store.remindTomorrowMorning(item.id) }
            }
            if item.remindAt != nil {
                Divider()
                Button("Remove reminder") { store.setReminder(item.id, at: nil) }
            }
        } label: {
            Image(systemName: item.remindAt == nil ? "bell" : "bell.badge")
                .font(.system(size: 11))
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .help("Remind me")
    }

    private func beginEdit(_ item: TodoItem) {
        guard !item.done else { return }
        editText = item.title
        editingID = item.id
        DispatchQueue.main.async { editFocused = true }
    }

    private func commitEdit() {
        guard let id = editingID else { return }
        store.rename(id, to: editText)
        editingID = nil
    }
}
