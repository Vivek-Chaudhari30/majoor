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
            NotchCardHeader(symbol: "waveform", title: "Voice") {
                VoicePicker()
                Spacer()
                if !store.entries.isEmpty {
                    Button("Clear") { store.clear() }
                        .buttonStyle(NotchTextButtonStyle())
                        .help("Clear voice history")
                }
                if let onSettings {
                    HeaderIconButton(symbol: "gearshape", help: "Settings: push-to-talk shortcut, reply voice, clear data",
                                     action: onSettings)
                }
            }

            if store.entries.isEmpty {
                VStack(spacing: 10) {
                    Text(ptt.shortcut.symbols)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(NotchUI.label)
                        .padding(.horizontal, 12)
                        .frame(height: 34)
                        .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(NotchUI.control))
                        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.1), lineWidth: 0.75))
                    Text("Hold \(ptt.shortcut.symbols) and ask something.\nEvery request shows up here.")
                        .font(.system(size: 11.5))
                        .foregroundStyle(NotchUI.tertiary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, minHeight: 140)
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 10) {
                        ForEach(store.entries) { VoiceRow(entry: $0, store: store) }
                    }
                    .padding(.top, 4)
                    .padding(.bottom, 18)
                }
                .frame(maxHeight: listHeight)
                .notchListFade()
            }
        }
    }
}

private struct VoiceRow: View {
    let entry: VoiceEntry
    let store: VoiceHistoryStore
    @State private var hovering = false
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default

    /// One request as a tiny conversation: what you said on the right (in
    /// the theme accent), what was done as small lines, Majoor's reply on the
    /// left in a grey bubble, then the time.
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 0) {
                Spacer(minLength: 36)
                if let t = entry.transcript {
                    Text(t)
                        .font(.system(size: 12))
                        .foregroundStyle(theme.onAccent)
                        .lineLimit(3)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(bubble.fill(theme.accent))
                } else {
                    Text("No transcript")
                        .font(.system(size: 11).italic())
                        .foregroundStyle(NotchUI.tertiary)
                        .padding(.horizontal, 4)
                }
            }

            ForEach(Array(entry.actions.enumerated()), id: \.offset) { _, action in
                HStack(spacing: 5) {
                    Image(systemName: action.ok ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .font(.system(size: 9.5, weight: .semibold))
                    Text(action.summary)
                        .font(.system(size: 10.5, weight: .medium))
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                .foregroundStyle(action.ok ? NotchUI.green : NotchUI.amber)
                .padding(.leading, 4)
            }

            HStack(alignment: .bottom, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    if entry.failed {
                        Image(systemName: "exclamationmark.circle.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(NotchUI.amber)
                    }
                    Text(entry.reply)
                        .font(.system(size: 12))
                        .foregroundStyle(NotchUI.label.opacity(entry.failed ? 0.7 : 1))
                        .lineLimit(3)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(bubble.fill(Color.white.opacity(0.1)))
                Spacer(minLength: 24)
            }

            HStack(spacing: 2) {
                Text(Self.relative(entry.created))
                    .font(.system(size: 9.5, weight: .medium))
                    .foregroundStyle(NotchUI.tertiary)
                    .padding(.leading, 4)
                Spacer(minLength: 4)
                if let t = entry.transcript {
                    iconButton("doc.on.doc", help: "Copy what you said") { store.copy(t) }
                }
                iconButton("xmark", help: "Delete") { store.delete(entry) }
            }
            .frame(height: 16)
        }
        .contentShape(Rectangle())
        .onHover { h in withAnimation(NotchUI.quick) { hovering = h } }
    }

    private var bubble: RoundedRectangle {
        RoundedRectangle(cornerRadius: 13, style: .continuous)
    }

    private func iconButton(_ symbol: String, help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 9.5, weight: .semibold))
                .foregroundStyle(NotchUI.secondary)
                .frame(width: 18, height: 16)
                .contentShape(Rectangle())
        }
        .buttonStyle(NotchPressStyle())
        .help(help)
        .opacity(hovering ? 1 : 0)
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
                    .font(.system(size: 10, weight: .medium))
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
