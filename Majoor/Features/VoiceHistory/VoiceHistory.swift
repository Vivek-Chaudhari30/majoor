import AppKit
import Foundation
import SwiftUI

// MARK: - Model

/// One push-to-talk voice interaction: what you said, what Majoor did, what it replied.
struct VoiceEntry: Identifiable, Codable, Equatable {
    let id: UUID
    let created: Date
    /// Whisper transcript. nil when transcription itself failed.
    let transcript: String?
    let reply: String
    let actions: [ChatResult.Action]
    /// True for the unhappy paths (couldn't hear, API error, missing key).
    let failed: Bool

    init(id: UUID = UUID(), created: Date = Date(), transcript: String?, reply: String,
         actions: [ChatResult.Action] = [], failed: Bool = false) {
        self.id = id
        self.created = created
        self.transcript = transcript
        self.reply = reply
        self.actions = actions
        self.failed = failed
    }
}

// MARK: - Store

/// Persistent voice history in ~/.majoor/voice-history.json (0600, local only).
@MainActor
final class VoiceHistoryStore: ObservableObject {
    static let shared = VoiceHistoryStore()

    /// Newest first.
    @Published private(set) var entries: [VoiceEntry] = []

    private let maxEntries = 200

    private let fileURL: URL = {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".majoor", isDirectory: true)
            .appendingPathComponent("voice-history.json")
    }()

    private init() { load() }

    func record(_ entry: VoiceEntry) {
        entries.insert(entry, at: 0)
        if entries.count > maxEntries { entries.removeLast(entries.count - maxEntries) }
        save()
    }

    func delete(_ entry: VoiceEntry) {
        entries.removeAll { $0.id == entry.id }
        save()
    }

    func clear() {
        entries.removeAll()
        save()
    }

    func copy(_ text: String) {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(text, forType: .string)
    }

    // MARK: Persistence

    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            entries = try decoder.decode([VoiceEntry].self, from: Data(contentsOf: fileURL))
        } catch {
            Log.error("VoiceHistory: failed to load: \(error.localizedDescription)")
        }
    }

    private func save() {
        let fm = FileManager.default
        let dir = fileURL.deletingLastPathComponent()
        do {
            if !fm.fileExists(atPath: dir.path) {
                try fm.createDirectory(at: dir, withIntermediateDirectories: true,
                                       attributes: [.posixPermissions: 0o700])
            }
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            try encoder.encode(entries).write(to: fileURL, options: .atomic)
            try fm.setAttributes([.posixPermissions: 0o600], ofItemAtPath: fileURL.path)
        } catch {
            Log.error("VoiceHistory: failed to save: \(error.localizedDescription)")
        }
    }
}

// MARK: - View

struct VoiceHistoryView: View {
    /// Height of the scrolling list.
    var listHeight: CGFloat = 190
    /// Shows a settings gear at the right of the header.
    var onSettings: (() -> Void)? = nil
    @ObservedObject private var store = VoiceHistoryStore.shared
    @ObservedObject private var ptt = PushToTalkSettings.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: "waveform")
                    .font(.system(size: 10, weight: .semibold))
                Text("Voice")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                VoicePicker()
                Spacer()
                if !store.entries.isEmpty {
                    Button("Clear") { store.clear() }
                        .buttonStyle(.plain)
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.55))
                }
                if let onSettings {
                    HeaderIconButton(symbol: "gearshape", help: "Settings: push-to-talk shortcut, reply voice, clear data",
                                     action: onSettings)
                }
            }
            .foregroundStyle(Color.white.opacity(0.7))
            .frame(height: 20)

            if store.entries.isEmpty {
                Text("Hold \(ptt.shortcut.symbols) and ask something. Every request shows up here.")
                    .font(.system(size: 12, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.55))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 60)
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 2) {
                        ForEach(store.entries) { VoiceRow(entry: $0, store: store) }
                    }
                }
                .frame(maxHeight: listHeight)
            }
        }
    }
}

private struct VoiceRow: View {
    let entry: VoiceEntry
    let store: VoiceHistoryStore
    @State private var hovering = false

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 3) {
                Text(entry.transcript ?? "No transcript")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(entry.transcript == nil ? Color.white.opacity(0.5) : Color.white)
                    .lineLimit(2)

                ForEach(Array(entry.actions.enumerated()), id: \.offset) { _, action in
                    HStack(spacing: 4) {
                        Image(systemName: action.ok ? "arrow.up.forward.app" : "exclamationmark.triangle")
                            .font(.system(size: 9, weight: .semibold))
                        Text(action.summary)
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    .foregroundStyle(action.ok ? Color(red: 0.5, green: 0.89, blue: 1.0)
                                               : Color.orange)
                }

                HStack(spacing: 4) {
                    if entry.failed {
                        Image(systemName: "exclamationmark.circle.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(Color.orange)
                    }
                    Text(entry.reply)
                        .lineLimit(2)
                }
                .font(.system(size: 11, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.6))

                Text(Self.relative(entry.created))
                    .font(.system(size: 9, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.4))
            }
            Spacer(minLength: 4)

            if hovering {
                HStack(spacing: 2) {
                    if let t = entry.transcript {
                        iconButton("doc.on.doc", help: "Copy what you said") { store.copy(t) }
                    }
                    iconButton("xmark", help: "Delete") { store.delete(entry) }
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.white.opacity(hovering ? 0.08 : 0))
        )
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
    }

    private func iconButton(_ symbol: String, help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.6))
                .frame(width: 18, height: 18)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(help)
    }

    private static func relative(_ date: Date) -> String {
        let s = max(0, Int(Date().timeIntervalSince(date)))
        if s < 60 { return "just now" }
        if s < 3600 { return "\(s / 60)m ago" }
        if s < 86_400 { return "\(s / 3600)h ago" }
        let f = DateFormatter()
        f.dateFormat = "MMM d, h:mm a"
        return f.string(from: date)
    }
}

// MARK: - Voice picker

/// Chip in the Voice card header: shows the current speaking voice and lets
/// you switch. Choosing a voice plays a short sample (cached after the first).
struct VoicePicker: View {
    @AppStorage(Speaker.engineKey) private var engine = "openai"
    @AppStorage(Speaker.voiceKey) private var voice = Speaker.defaultVoice

    private var usingOpenAI: Bool { engine == "openai" }
    private var currentLabel: String {
        guard usingOpenAI else { return "Mac voice" }
        return Speaker.openAIVoices.first { $0.id == voice }?.label ?? voice.capitalized
    }

    var body: some View {
        Menu {
            Section("Natural (OpenAI)") {
                ForEach(Speaker.openAIVoices, id: \.id) { v in
                    Button {
                        Speaker.choose(openAIVoice: v.id)
                    } label: {
                        if usingOpenAI && voice == v.id { Label(v.label, systemImage: "checkmark") } else { Text(v.label) }
                    }
                }
            }
            Section("Offline") {
                Button {
                    Speaker.choose(openAIVoice: nil)
                } label: {
                    if !usingOpenAI { Label("Mac voice", systemImage: "checkmark") } else { Text("Mac voice") }
                }
            }
        } label: {
            HStack(spacing: 3) {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 8, weight: .semibold))
                Text(currentLabel)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                Image(systemName: "chevron.down")
                    .font(.system(size: 7, weight: .bold))
            }
            .foregroundStyle(Color.white.opacity(0.75))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Capsule().fill(Color.white.opacity(0.08)))
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .help("Choose Majoor's speaking voice")
    }
}
