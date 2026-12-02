import SwiftUI

/// The Assistant tab: voice requests on the left half, clipboard history on
/// the right half. The gear at the right of the Voice card's header swaps
/// both for the assistant's settings (push-to-talk shortcut, reply voice,
/// clearing data); "Done" in the same corner goes back. No bar above the
/// cards. Whether settings were open is remembered.
struct AssistantTabView: View {
    /// Stored in `assistant.section`. `voice` and `clipboard` both show the
    /// two lists side by side (the names are kept so old values and the
    /// `assistant.section:` debug command still work).
    enum Section: String {
        case voice, clipboard, settings
    }

    static let sectionKey = "assistant.section"
    @AppStorage(AssistantTabView.sectionKey) private var section: Section = .voice

    var body: some View {
        Group {
            if section == .settings {
                AssistantSettingsView { show(.voice) }
            } else {
                HStack(alignment: .top, spacing: 12) {
                    AssistantCard { VoiceHistoryView(listHeight: 340, onSettings: { show(.settings) }) }
                        .frame(width: 308)
                    AssistantCard { ClipboardExpandedView(listHeight: 340) }
                        .frame(width: 308)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .transition(.opacity)
        .frame(maxWidth: .infinity)
        // Fit the content like the other tabs, not the whole 500 pt panel.
        .fixedSize(horizontal: false, vertical: true)
    }

    private func show(_ s: Section) {
        withAnimation(.easeInOut(duration: 0.15)) { section = s }
    }
}

/// Small icon button for a card header (the Voice card's settings gear).
struct HeaderIconButton: View {
    let symbol: String
    let help: String
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundStyle(Color.white.opacity(hovering ? 0.9 : 0.55))
                .frame(width: 20, height: 20)
                .background(Circle().fill(Color.white.opacity(hovering ? 0.12 : 0)))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .focusEffectDisabled()
        .onHover { hovering = $0 }
        .help(help)
    }
}

/// The notch's standard card.
struct AssistantCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )
    }
}

// MARK: - Settings

struct AssistantSettingsView: View {
    /// Back to the voice and clipboard lists.
    let onDone: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            AssistantCard { PushToTalkSettingsCard(onDone: onDone) }
                .frame(width: 308)
            AssistantCard { VoiceSettingsCard() }
                .frame(width: 308)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Section title inside a settings card.
private struct CardHeader: View {
    let symbol: String
    let title: String
    /// Shows "Done" at the right, in the corner where the Voice card has its
    /// settings gear, so opening and closing settings happen in one spot.
    var onDone: (() -> Void)? = nil
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: symbol).font(.system(size: 10, weight: .semibold))
            Text(title).font(.system(size: 11, weight: .semibold, design: .rounded))
            Spacer(minLength: 0)
            if let onDone {
                Button(action: onDone) {
                    Text("Done")
                        .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(theme.onAccent)
                        .padding(.horizontal, 9).padding(.vertical, 2)
                        .background(Capsule().fill(theme.accent))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .focusEffectDisabled()
                .help("Back to voice and clipboard")
            }
        }
        .foregroundStyle(Color.white.opacity(0.7))
        .frame(height: 20)
    }
}

/// Fixed status colours (never the theme): warnings and "held" lights.
private enum StatusColor {
    static let warning = Color(red: 1.0, green: 0.72, blue: 0.25)
    static let ok = Color(red: 0.35, green: 0.85, blue: 0.45)
}

private struct Chip: View {
    let label: String
    var selected = false
    var help: String? = nil
    let action: () -> Void
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                .lineLimit(1)
                .padding(.horizontal, 7)
                .padding(.vertical, 4)
                .frame(maxWidth: .infinity)
                .foregroundStyle(selected ? theme.onAccent : Color.white.opacity(0.8))
                .background(Capsule().fill(selected ? theme.accent : Color.white.opacity(0.08)))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .focusEffectDisabled()
        .help(help ?? label)
    }
}

/// A one-line warning with the amber status colour.
private struct WarningLine: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 5) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 9, weight: .semibold))
                .padding(.top, 1)
            Text(text)
                .font(.system(size: 10, design: .rounded))
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(StatusColor.warning)
    }
}

// MARK: Push to talk

private struct PushToTalkSettingsCard: View {
    let onDone: () -> Void
    @ObservedObject private var settings = PushToTalkSettings.shared
    @ObservedObject private var monitor = HotkeyMonitor.shared
    @State private var captureMessage: String?
    @State private var warnings: [String] = []

    private var shortcut: PushToTalkShortcut { settings.shortcut }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CardHeader(symbol: "keyboard", title: "Push to talk", onDone: onDone)

            if monitor.status != .running && monitor.status != .starting {
                tapStatus
            }

            HStack(spacing: 8) {
                Text(shortcut.symbols)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(Color.white.opacity(0.1)))
                VStack(alignment: .leading, spacing: 1) {
                    Text("Hold \(shortcut.name)")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.85))
                    Text("Release to send. Another key cancels.")
                        .font(.system(size: 9.5, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.45))
                }
                Spacer(minLength: 0)
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 4), spacing: 4) {
                ForEach(PushToTalkShortcut.presets) { p in
                    Chip(label: p.shortcut.symbols, selected: p.shortcut == shortcut,
                         help: "Hold \(p.shortcut.name)") {
                        captureMessage = nil
                        monitor.cancelCapture()
                        settings.shortcut = p.shortcut
                    }
                }
                Chip(label: recordLabel, selected: monitor.capture != nil,
                     help: "Record any modifier-only chord") {
                    if monitor.capture != nil { monitor.cancelCapture() } else { record() }
                }
            }

            if monitor.capture != nil {
                Text("Hold the modifier keys you want, then let go. Esc cancels.")
                    .font(.system(size: 10, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.6))
            } else if let captureMessage {
                WarningLine(text: captureMessage)
            } else if let note = PushToTalkShortcut.presets.first(where: { $0.shortcut == shortcut })?.note {
                Text(note)
                    .font(.system(size: 10, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.5))
                    .fixedSize(horizontal: false, vertical: true)
            }

            ForEach(warnings, id: \.self) { WarningLine(text: $0) }

            testRow
        }
        .onAppear { refreshWarnings() }
        .onChange(of: settings.shortcut) { _, _ in refreshWarnings() }
        .onDisappear {
            monitor.endTest()
            monitor.cancelCapture()
        }
    }

    private var recordLabel: String {
        switch monitor.capture {
        case .none: return "Record…"
        case .waiting: return "Keys…"
        case .holding(let peak): return PushToTalkShortcut.captured(peak).symbols
        }
    }

    private var tapStatus: some View {
        VStack(alignment: .leading, spacing: 5) {
            WarningLine(text: monitor.status == .noPermission
                        ? "Accessibility is off, so Majoor can't hear the shortcut. Turn Majoor on in Accessibility; it starts working within a few seconds."
                        : "The keyboard listener couldn't start. Turning Majoor off and on in Accessibility usually fixes it.")
            Button { HotkeyMonitor.openAccessibilitySettings() } label: {
                Text("Open Accessibility Settings")
                    .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .foregroundStyle(Color.black)
                    .background(Capsule().fill(StatusColor.warning))
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .focusEffectDisabled()
        }
    }

    private var testRow: some View {
        HStack(spacing: 7) {
            Circle()
                .fill(monitor.chordHeld ? StatusColor.ok : Color.white.opacity(0.18))
                .frame(width: 9, height: 9)
                .shadow(color: monitor.chordHeld ? StatusColor.ok.opacity(0.8) : .clear, radius: 4)
                .animation(.easeOut(duration: 0.1), value: monitor.chordHeld)
            Text(testText)
                .font(.system(size: 10.5, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.7))
                .lineLimit(1)
            Spacer(minLength: 0)
            Button {
                if monitor.test == nil { captureMessage = nil; monitor.startTest() } else { monitor.endTest() }
            } label: {
                Text(monitor.test == nil ? "Test shortcut" : "Done")
                    .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(monitor.status == .running ? 0.8 : 0.3))
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(Capsule().fill(Color.white.opacity(0.08)))
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .focusEffectDisabled()
            .disabled(monitor.status != .running)
            .help("Hold your shortcut to check it. Nothing is sent while testing.")
        }
    }

    private var testText: String {
        switch monitor.test {
        case .none: return monitor.chordHeld ? "Held" : "Lights up while the chord is held"
        case .waiting: return "Hold \(shortcut.symbols) now (no request is sent)"
        case .holding: return "Held…"
        case .ok(let t): return String(format: "Works: held %.1f s", t)
        case .tooShort: return "Too short: hold a little longer"
        case .cancelled: return "Cancelled: another key joined"
        }
    }

    private func record() {
        captureMessage = nil
        settings.record { captureMessage = $0 }
    }

    private func refreshWarnings() {
        warnings = ShortcutConflicts.warnings(for: settings.shortcut)
    }
}

// MARK: Voice & data

private struct VoiceSettingsCard: View {
    @AppStorage(Speaker.engineKey) private var engine = "openai"
    @AppStorage(Speaker.voiceKey) private var voice = Speaker.defaultVoice
    @AppStorage(Speaker.spokenRepliesKey) private var spoken = true
    @ObservedObject private var history = VoiceHistoryStore.shared
    @ObservedObject private var clipboard = ClipboardController.shared
    @State private var cache: (files: Int, bytes: Int64) = (0, 0)
    @State private var keySource: Config.KeySource = .keychain
    @State private var keyHint = ""

    private var hasKey: Bool { keySource != .none }

    private var usingOpenAI: Bool { engine == "openai" }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CardHeader(symbol: "speaker.wave.2", title: "Replies")

            row("Engine") {
                HStack(spacing: 4) {
                    Chip(label: "OpenAI", selected: usingOpenAI, help: "Natural voices (gpt-4o-mini-tts)") {
                        guard !usingOpenAI else { return }
                        Speaker.choose(openAIVoice: voice)
                    }
                    Chip(label: "Mac", selected: !usingOpenAI, help: "Offline macOS voice") {
                        guard usingOpenAI else { return }
                        Speaker.choose(openAIVoice: nil)
                    }
                }
                .frame(width: 130)
            }

            row("Voice") {
                Menu {
                    ForEach(Speaker.openAIVoices, id: \.id) { v in
                        Button {
                            Speaker.choose(openAIVoice: v.id)
                        } label: {
                            if voice == v.id { Label(v.label, systemImage: "checkmark") } else { Text(v.label) }
                        }
                    }
                } label: {
                    HStack(spacing: 3) {
                        Text(Speaker.openAIVoices.first { $0.id == voice }?.label ?? voice.capitalized)
                            .font(.system(size: 10.5, weight: .medium, design: .rounded))
                        Image(systemName: "chevron.down").font(.system(size: 7, weight: .bold))
                    }
                    .foregroundStyle(Color.white.opacity(usingOpenAI ? 0.85 : 0.35))
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .frame(width: 130)
                    .background(Capsule().fill(Color.white.opacity(0.08)))
                }
                .menuStyle(.button)
                .buttonStyle(.plain)
                .menuIndicator(.hidden)
                .disabled(!usingOpenAI)
                .help(usingOpenAI ? "Choose the OpenAI voice (plays a sample)" : "Mac voice is on; switch the engine to OpenAI to pick a voice")
            }

            row("Speak replies") {
                MiniSwitch(isOn: $spoken)
                    .help("Off: replies show on the notch pill and aren't spoken")
            }

            keyRow

            if !hasKey && usingOpenAI {
                Text("No OpenAI key yet, so the Mac voice is used.")
                    .font(.system(size: 10, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.5))
            } else if !spoken {
                Text("Replies show on the notch pill instead.")
                    .font(.system(size: 10, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.5))
            }

            Divider().overlay(Color.white.opacity(0.08)).padding(.vertical, 2)

            CardHeader(symbol: "trash", title: "Clear")

            clearRow("Voice history", detail: count(history.entries.count, "request"),
                     enabled: !history.entries.isEmpty) { history.clear() }
            clearRow("Clipboard history", detail: count(clipboard.items.filter { !$0.pinned }.count, "clip") + ", pinned kept",
                     enabled: clipboard.items.contains { !$0.pinned }) { clipboard.clearUnpinned() }
            clearRow("Voice cache (TTS)", detail: cache.files == 0 ? "empty"
                     : "\(count(cache.files, "clip")), \(ByteCountFormatter.string(fromByteCount: cache.bytes, countStyle: .file))",
                     enabled: cache.files > 0) {
                TTSCache.clear()
                cache = TTSCache.usage()
            }
        }
        .onAppear {
            cache = TTSCache.usage()
            refreshKey()
        }
    }

    /// The OpenAI key: where it's stored, the last 4 characters, and
    /// Add / Change (onboarding's key step) and Remove.
    private var keyRow: some View {
        HStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 0) {
                Text("OpenAI key")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.85))
                Text(keyDetail)
                    .font(.system(size: 9.5, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.45))
            }
            Spacer(minLength: 6)
            switch keySource {
            case .none:
                PillButton(title: "Add key", help: "Paste your OpenAI key (opens setup)") {
                    AppActions.shared.showKeySetup()
                }
            case .environment:
                EmptyView()
            case .keychain, .file:
                PillButton(title: "Change", help: "Paste a different OpenAI key (opens setup)") {
                    AppActions.shared.showKeySetup()
                }
                ConfirmButton(title: "Remove", enabled: true, help: "Click twice to remove the key; voice stops until you add one") {
                    Config.removeAPIKey()
                    refreshKey()
                }
            }
        }
    }

    private var keyDetail: String {
        switch keySource {
        case .keychain: return "In your Keychain · \(keyHint)"
        case .file: return "In ~/.majoor/config.json · \(keyHint)"
        case .environment: return "From OPENAI_API_KEY · \(keyHint)"
        case .none: return "Not added · voice needs one"
        }
    }

    private func refreshKey() {
        keySource = Config.keySource
        keyHint = Config.openAIKey.map(Config.maskedKey) ?? ""
    }

    private func row<Control: View>(_ label: String, @ViewBuilder _ control: () -> Control) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.85))
            Spacer(minLength: 6)
            control()
        }
    }

    private func clearRow(_ title: String, detail: String, enabled: Bool,
                          action: @escaping () -> Void) -> some View {
        HStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.85))
                Text(detail)
                    .font(.system(size: 9.5, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.45))
            }
            Spacer(minLength: 6)
            ConfirmButton(enabled: enabled, action: action)
        }
    }

    private func count(_ n: Int, _ noun: String) -> String {
        "\(n) \(noun)\(n == 1 ? "" : "s")"
    }
}

/// Small switch in the theme's colours. The system switch tinted with
/// Graphite's near-white accent hides its white knob.
private struct MiniSwitch: View {
    @Binding var isOn: Bool
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default

    var body: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.15)) { isOn.toggle() }
        } label: {
            Capsule()
                .fill(isOn ? theme.accent : Color.white.opacity(0.14))
                .frame(width: 30, height: 17)
                .overlay(alignment: isOn ? .trailing : .leading) {
                    Circle()
                        .fill(isOn ? theme.onAccent : Color.white.opacity(0.75))
                        .frame(width: 13, height: 13)
                        .padding(2)
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .focusEffectDisabled()
        .accessibilityLabel("Speak replies")
        .accessibilityValue(isOn ? "On" : "Off")
    }
}

/// "Clear", then "Sure?" for 3 s: clearing can't be undone, and the notch
/// has no room for a dialog.
private struct ConfirmButton: View {
    var title = "Clear"
    let enabled: Bool
    var help = "Click twice to clear"
    let action: () -> Void
    @State private var armed = false

    var body: some View {
        Button {
            if armed {
                armed = false
                action()
            } else {
                armed = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) { armed = false }
            }
        } label: {
            Text(armed ? "Sure?" : title)
                .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                .padding(.horizontal, 9).padding(.vertical, 3)
                .foregroundStyle(armed ? Color.black : Color.white.opacity(enabled ? 0.8 : 0.3))
                .background(Capsule().fill(armed ? Color(red: 1.0, green: 0.45, blue: 0.4) : Color.white.opacity(0.08)))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .focusEffectDisabled()
        .disabled(!enabled)
        .help(enabled ? help : "Nothing to clear")
    }
}

/// A small capsule button that matches `ConfirmButton` at rest.
private struct PillButton: View {
    let title: String
    let help: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                .padding(.horizontal, 9).padding(.vertical, 3)
                .foregroundStyle(Color.white.opacity(0.8))
                .background(Capsule().fill(Color.white.opacity(0.08)))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .focusEffectDisabled()
        .help(help)
    }
}
