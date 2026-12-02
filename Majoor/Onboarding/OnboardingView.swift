import SwiftUI
import AVFoundation
import AVKit
import AppKit

/// First-run setup. Five short steps, none of which blocks you:
///   Welcome → What Majoor does → Permissions → Voice key (optional) → Try it.
/// Only voice needs the key and the permissions; everything else in the
/// notch works without them. Finishing starts the notch tips (NotchTips).
struct OnboardingView: View {
    @EnvironmentObject var state: OnboardingState
    var onFinish: () -> Void = {}
    /// Called after a key is saved so AppDelegate can refresh the OpenAI client.
    var onAPIKeySaved: () -> Void = {}

    static let size = NSSize(width: 600, height: 560)

    var body: some View {
        VStack(spacing: 0) {
            StepHeader()
                .padding(.top, 20)

            ZStack {
                switch state.step {
                case .welcome:     WelcomeStep()
                case .tour:        TourStep()
                case .permissions: PermissionsStep()
                case .apiKey:      APIKeyStep(onSaved: onAPIKeySaved)
                case .tryIt:       TryItStep(onDone: onFinish)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, 36)
            .padding(.top, 14)
            .padding(.bottom, 18)
            .transition(.opacity)
            .animation(.easeInOut(duration: 0.18), value: state.step)
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .background(BackgroundGradient())
    }
}

// MARK: - Header (progress)

private struct StepHeader: View {
    @EnvironmentObject var state: OnboardingState
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                ForEach(OnboardingState.Step.allCases, id: \.rawValue) { s in
                    Capsule()
                        .fill(s.rawValue <= state.step.rawValue ? theme.accent(in: scheme) : Color.primary.opacity(0.18))
                        .frame(width: s == state.step ? 22 : 6, height: 6)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: state.step)
            if state.step != .welcome {
                Text("Step \(state.step.rawValue) of \(OnboardingState.Step.allCases.count - 1) · \(state.step.title)")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.primary.opacity(0.5))
            }
        }
    }
}

// MARK: - Background

private struct BackgroundGradient: View {
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack {
            if scheme == .dark {
                LinearGradient(colors: [Color(white: 0.08), Color(white: 0.02)],
                               startPoint: .top, endPoint: .bottom)
                LinearGradient(colors: [Color.clear, theme.tint.opacity(0.7)],
                               startPoint: .center, endPoint: .bottom)
            } else {
                LinearGradient(colors: [Color(white: 0.995), Color(hex: 0xF1EFEC)],
                               startPoint: .top, endPoint: .bottom)
                LinearGradient(colors: [Color.clear, theme.glow.opacity(theme == .graphite ? 0.25 : 0.12)],
                               startPoint: .center, endPoint: .bottom)
            }
            RadialGradient(colors: [theme.glow.opacity(theme == .graphite ? 0.10 : (scheme == .dark ? 0.20 : 0.12)), Color.clear],
                           center: .init(x: 0.5, y: 0.38),
                           startRadius: 30, endRadius: 300)
        }
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 0.3), value: theme)
    }
}

// MARK: - Step 0: Welcome

private struct WelcomeStep: View {
    @EnvironmentObject var state: OnboardingState
    @ObservedObject private var ptt = PushToTalkSettings.shared
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 14) {
            Spacer(minLength: 0)
            // Bundled copy of the icon: NSApp.applicationIconImage can come
            // back stale from macOS's icon cache after an icon change.
            Image("MajoorLogo")
                .resizable().interpolation(.high).scaledToFit().frame(width: 92, height: 92)
                .shadow(color: Color(red: 0.45, green: 0.40, blue: 0.95).opacity(scheme == .dark ? 0.35 : 0.18), radius: 16, y: 6)
                .accessibilityLabel("Majoor icon")

            Text("Meet Majoor")
                .font(.system(size: 30, weight: .bold, design: .rounded))

            Text("Your Mac's notch, made useful.")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.primary.opacity(0.85))

            Text("Music, files, timers, notes, alerts and your coding agents live in the black notch at the top of your screen. Hold \(ptt.shortcut.symbols) and talk to get things done.")
                .font(.system(size: 13, design: .rounded))
                .foregroundStyle(Color.primary.opacity(0.68))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 440)

            HStack(spacing: 8) {
                Pill(icon: "hand.raised.fill", text: "Nothing runs until you ask")
                Pill(icon: "lock.fill", text: "Stays on your Mac")
                Pill(icon: "mic.slash.fill", text: "Voice is optional")
            }
            .padding(.top, 2)

            VStack(spacing: 8) {
                Text("Pick your accent color")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.primary.opacity(0.5))
                ThemeSwatchPicker(size: 22, showsLabel: true)
            }
            .padding(.top, 8)

            Spacer(minLength: 0)

            PrimaryButton("Show me around") { state.advance() }

            Text("Takes about a minute.")
                .font(.system(size: 11, design: .rounded))
                .foregroundStyle(Color.primary.opacity(0.45))

            Button {
                if let url = URL(string: "https://github.com/Vivek-Chaudhari30") { NSWorkspace.shared.open(url) }
            } label: {
                Text("Built by Vivek Chaudhari")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.primary.opacity(0.4))
            }
            .buttonStyle(.plain)
            .pointingHandCursor()
        }
    }
}

// MARK: - Step 1: What Majoor does

private struct TourStep: View {
    @EnvironmentObject var state: OnboardingState
    @ObservedObject private var ptt = PushToTalkSettings.shared

    private var features: [Feature] { [
        .init(icon: "waveform", title: "Talk to it", text: "Hold \(ptt.shortcut.symbols), say \"open Gmail\" or \"timer for 10 minutes\", let go.", badge: "Needs OpenAI key"),
        .init(icon: "tray.full", title: "File shelf", text: "Drag files, links or text onto the notch. Drag them out later.", badge: nil),
        .init(icon: "music.note", title: "Music & timer", text: "Control what's playing, run a focus timer, keep your Mac awake.", badge: nil),
        .init(icon: "checklist", title: "Notes & reminders", text: "Quick notes and to-dos that drop down from the notch on time.", badge: nil),
        .init(icon: "sparkles", title: "Coding agents", text: "Watch Claude Code and Codex. Allow or deny requests from the notch.", badge: nil),
        .init(icon: "bell.badge", title: "Smart alerts", text: "Meetings, AirPods, battery and downloads, right under the notch.", badge: nil),
    ] }

    var body: some View {
        VStack(spacing: 14) {
            Text("Everything lives in your notch")
                .font(.system(size: 22, weight: .semibold, design: .rounded))
            Text("Move your pointer to the top of the screen and the notch opens. No dock icon, no menu-bar clutter.")
                .font(.system(size: 13, design: .rounded))
                .foregroundStyle(Color.primary.opacity(0.7))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            if let url = OnboardingState.introVideoURL {
                IntroVideo(url: url)
                    .frame(height: 150)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            } else {
                NotchIllustration()
                    .frame(height: 112)
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                ForEach(features) { FeatureTile(feature: $0) }
            }

            Spacer(minLength: 0)
            NavRow(continueLabel: "Continue")
        }
    }
}

private struct Feature: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let text: String
    let badge: String?
}

private struct FeatureTile: View {
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default
    @Environment(\.colorScheme) private var scheme
    let feature: Feature

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: feature.icon)
                .font(.system(size: 13, weight: .semibold))
                .frame(width: 28, height: 28)
                .background(Circle().fill(theme.accent(in: scheme).opacity(0.22)))
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(feature.title)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                    if let badge = feature.badge {
                        Text(badge)
                            .font(.system(size: 9, weight: .semibold, design: .rounded))
                            .padding(.horizontal, 5).padding(.vertical, 1)
                            .background(Capsule().fill(Color.orange.opacity(0.18)))
                            .foregroundStyle(scheme == .dark ? Color.orange : Color(red: 0.7, green: 0.35, blue: 0))
                    }
                }
                Text(feature.text)
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(Color.primary.opacity(0.65))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .frame(maxWidth: .infinity, minHeight: 62, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.primary.opacity(0.05)))
    }
}

/// A looping sketch of the notch: closed pill → pointer arrives → it opens
/// into tabs and cards → closes. Shows what "hover the notch" means.
private struct NotchIllustration: View {
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default
    @State private var open = false
    @State private var pointerIn = false
    private let timer = Timer.publish(every: 2.4, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack(alignment: .top) {
            // Menu bar strip.
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.primary.opacity(0.06))
                .frame(height: 112)
            VStack(spacing: 6) {
                if open {
                    HStack(spacing: 4) {
                        ForEach(["Home", "Shelf", "Assistant"], id: \.self) { t in
                            Text(t)
                                .font(.system(size: 8, weight: .semibold, design: .rounded))
                                .padding(.horizontal, 5).padding(.vertical, 2)
                                .foregroundStyle(t == "Home" ? theme.onAccent : .white.opacity(0.7))
                                .background(Capsule().fill(t == "Home" ? theme.accent : Color.white.opacity(0.1)))
                        }
                        Spacer()
                        Image(systemName: "sparkles").font(.system(size: 8)).foregroundStyle(.white.opacity(0.7))
                        Image(systemName: "note.text").font(.system(size: 8)).foregroundStyle(.white.opacity(0.7))
                    }
                    HStack(spacing: 6) {
                        ForEach(["music.note", "calendar", "timer"], id: \.self) { s in
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(Color.white.opacity(0.08))
                                .overlay(Image(systemName: s).font(.system(size: 12)).foregroundStyle(.white.opacity(0.7)))
                        }
                    }
                    .frame(height: 44)
                }
            }
            .padding(.horizontal, open ? 10 : 0)
            .padding(.top, open ? 6 : 0)
            .frame(width: open ? 300 : 120, height: open ? 92 : 22, alignment: .top)
            .background(UnevenRoundedRectangle(bottomLeadingRadius: open ? 16 : 9,
                                               bottomTrailingRadius: open ? 16 : 9,
                                               style: .continuous).fill(Color.black))
            .clipped()

            Image(systemName: "cursorarrow")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.primary)
                .shadow(color: .black.opacity(0.25), radius: 2)
                .offset(x: pointerIn ? 22 : 120, y: pointerIn ? 8 : 76)
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: open)
        .animation(.easeInOut(duration: 0.6), value: pointerIn)
        .onReceive(timer) { _ in
            if !open {
                pointerIn = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { open = true }
            } else {
                pointerIn = false
                open = false
            }
        }
        .accessibilityLabel("Animation: the pointer moves to the notch and it opens")
    }
}

private struct IntroVideo: View {
    let url: URL
    @State private var player: AVPlayer?
    var body: some View {
        VideoPlayer(player: player)
            .onAppear {
                let p = AVPlayer(url: url)
                p.isMuted = true
                p.play()
                player = p
            }
            .onDisappear { player?.pause() }
    }
}

// MARK: - Step 2: Permissions (one checklist, live)

private struct PermissionsStep: View {
    @EnvironmentObject var state: OnboardingState
    @ObservedObject private var ptt = PushToTalkSettings.shared
    @State private var tick = 0
    @State private var micRequested = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            StepTitle(icon: "checkmark.shield.fill", title: "Two permissions, for voice only")

            Text("Majoor only listens while you hold \(ptt.shortcut.symbols). Nothing is recorded in the background, and nothing runs until you ask. The notch, shelf, notes and alerts work without these.")
                .font(.system(size: 13, design: .rounded))
                .foregroundStyle(Color.primary.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 10) {
                PermissionRow(
                    icon: "mic.fill",
                    title: "Microphone",
                    detail: "Hears you while \(ptt.shortcut.symbols) is held. The clip is sent to OpenAI to turn it into text, then deleted.",
                    granted: state.micGranted,
                    buttonTitle: state.micDenied ? "Open Settings" : "Allow",
                    action: {
                        if state.micDenied {
                            open("x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone")
                        } else {
                            AVCaptureDevice.requestAccess(for: .audio) { _ in
                                DispatchQueue.main.async { micRequested = true; state.objectWillChange.send() }
                            }
                        }
                    }
                )
                PermissionRow(
                    icon: "command",
                    title: "Accessibility",
                    detail: "Lets Majoor notice when you hold \(ptt.shortcut.symbols) in any app. It never reads what you type.",
                    granted: state.accessibilityGranted,
                    buttonTitle: "Open Settings",
                    action: {
                        open("x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
                    }
                )
            }

            if !state.accessibilityGranted {
                Label("In Settings, switch on Majoor in the list. This screen updates by itself.", systemImage: "info.circle")
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(Color.primary.opacity(0.55))
            }

            Spacer(minLength: 0)
            NavRow(continueLabel: state.micGranted && state.accessibilityGranted ? "Continue" : "Continue without voice",
                   secondary: state.micGranted && state.accessibilityGranted)
        }
        .onReceive(Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()) { _ in
            tick &+= 1
            state.objectWillChange.send()
            // The ⌃⌥ tap can't start until Accessibility is on: start it
            // the moment it is, so there's no relaunch.
            if state.accessibilityGranted { AppActions.shared.restartHotkeyIfNeeded() }
        }
    }

    private func open(_ s: String) {
        if let url = URL(string: s) { NSWorkspace.shared.open(url) }
    }
}

private struct PermissionRow: View {
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default
    @Environment(\.colorScheme) private var scheme
    let icon: String
    let title: String
    let detail: String
    let granted: Bool
    let buttonTitle: String
    let action: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .frame(width: 32, height: 32)
                .background(Circle().fill(theme.accent(in: scheme).opacity(0.22)))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 13, weight: .semibold, design: .rounded))
                Text(detail)
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(Color.primary.opacity(0.62))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            if granted {
                Label("On", systemImage: "checkmark.circle.fill")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.green)
                    .transition(.scale.combined(with: .opacity))
            } else {
                Button(action: action) {
                    Text(buttonTitle)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 12).padding(.vertical, 6)
                }
                .buttonStyle(AccentButtonStyle())
                .fixedSize()
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.primary.opacity(0.05)))
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: granted)
    }
}

// MARK: - Step 3: OpenAI key (optional)

private struct APIKeyStep: View {
    @EnvironmentObject var state: OnboardingState
    @ObservedObject private var ptt = PushToTalkSettings.shared
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default
    @Environment(\.colorScheme) private var scheme
    var onSaved: () -> Void

    @State private var checking = false
    @State private var errorText: String?
    @State private var noteText: String?
    @State private var revealed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                StepTitle(icon: "key.fill", title: "Turn on voice")
                Text("Optional")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .padding(.horizontal, 7).padding(.vertical, 2)
                    .background(Capsule().fill(Color.primary.opacity(0.08)))
            }

            Text("Voice runs on your own OpenAI key, so you pay OpenAI directly: a typical request costs a fraction of a cent. The key is saved only on this Mac, in your Keychain.")
                .font(.system(size: 13, design: .rounded))
                .foregroundStyle(Color.primary.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)

            if state.apiKeyConfigured {
                StatusLine(ok: true, text: "Key saved. Voice is ready.")
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    HowToRow(n: 1, text: "Open the OpenAI keys page and sign in (or sign up).") {
                        SmallButton("Open page") {
                            if let url = URL(string: "https://platform.openai.com/api-keys") { NSWorkspace.shared.open(url) }
                        }
                    }
                    HowToRow(n: 2, text: "Click \"Create new secret key\", then Copy. New accounts need a few dollars of credit under Billing.") { EmptyView() }
                    HowToRow(n: 3, text: "Come back here. Majoor spots a copied key by itself.") {
                        SmallButton("Paste") { pasteFromClipboard(force: true) }
                    }
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.primary.opacity(0.05)))

                HStack(spacing: 8) {
                    Group {
                        if revealed { TextField("sk-...", text: $state.keyInput) }
                        else { SecureField("sk-...", text: $state.keyInput) }
                    }
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 13, design: .monospaced))
                    .onSubmit { save() }
                    Button { revealed.toggle() } label: { Image(systemName: revealed ? "eye.slash" : "eye") }
                        .buttonStyle(.borderless)
                        .foregroundStyle(Color.primary.opacity(0.7))
                        .help(revealed ? "Hide key" : "Show key")
                }

                if let errorText { StatusLine(ok: false, text: errorText) }
                else if let noteText { StatusLine(ok: true, text: noteText) }
            }

            Spacer(minLength: 0)

            HStack {
                Button("Back") { state.goBack() }.buttonStyle(.bordered)
                Spacer()
                if !state.apiKeyConfigured {
                    Button("Skip, no voice for now") {
                        state.skippedKey = true
                        state.advance()
                    }
                    .buttonStyle(.bordered)
                    .help("Everything else works without a key. \(ptt.shortcut.symbols) will remind you to add one.")
                }
                PrimaryButton(primaryLabel) {
                    if state.apiKeyConfigured { state.advance() } else { save() }
                }
                .disabled(!state.apiKeyConfigured && (checking || !OnboardingState.looksLikeKey(state.keyInput)))
            }
        }
        .onAppear { pasteFromClipboard(force: false) }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            pasteFromClipboard(force: false)
        }
        .onChange(of: state.keyInput) { _, _ in errorText = nil }
    }

    private var primaryLabel: String {
        if state.apiKeyConfigured { return "Continue" }
        return checking ? "Checking…" : "Check & save"
    }

    /// Fills the field from the clipboard when it holds something key-shaped.
    private func pasteFromClipboard(force: Bool) {
        guard !state.apiKeyConfigured else { return }
        guard let s = NSPasteboard.general.string(forType: .string)?.trimmingCharacters(in: .whitespacesAndNewlines) else {
            if force { errorText = "The clipboard is empty. Copy the key on the OpenAI page first." }
            return
        }
        if OnboardingState.looksLikeKey(s) {
            if force || state.keyInput.isEmpty {
                state.keyInput = s
                noteText = "Found a key on your clipboard. Click Check & save."
            }
        } else if force {
            errorText = "The clipboard doesn't hold an OpenAI key (they start with sk-)."
        }
    }

    private func save() {
        guard !checking else { return }
        let key = state.keyInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard OnboardingState.looksLikeKey(key) else {
            errorText = "That doesn't look like an OpenAI key (it should start with sk-)."
            return
        }
        checking = true
        errorText = nil
        noteText = nil
        Task {
            let result = await OnboardingState.check(key: key)
            checking = false
            switch result {
            case .invalid:
                errorText = "OpenAI says this key isn't valid. Copy it again from the keys page."
                return
            case .ok, .noCredit, .unreachable, .other:
                break
            }
            guard Config.saveAPIKey(key) else {
                errorText = "Couldn't save the key in your Keychain. Unlock your Mac's login Keychain and try again."
                return
            }
            onSaved()
            state.objectWillChange.send()
            switch result {
            case .noCredit:
                noteText = nil
                errorText = "Saved, but this OpenAI account has no credit yet. Add some under Billing on platform.openai.com."
            case .unreachable:
                errorText = "Saved. Couldn't reach OpenAI to check it, so voice will tell you if it doesn't work."
            default:
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { state.advance() }
            }
        }
    }
}

private struct HowToRow<Trailing: View>: View {
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default
    @Environment(\.colorScheme) private var scheme
    let n: Int
    let text: String
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Text("\(n)")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(theme.onAccent(in: scheme))
                .frame(width: 20, height: 20)
                .background(Circle().fill(theme.accent(in: scheme)))
            Text(text)
                .font(.system(size: 12, design: .rounded))
                .foregroundStyle(Color.primary.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 6)
            trailing()
        }
    }
}

// MARK: - Step 4: Try it

private struct TryItStep: View {
    @EnvironmentObject var state: OnboardingState
    @ObservedObject private var ptt = PushToTalkSettings.shared
    @ObservedObject private var shelf = ShelfStore.shared
    var onDone: () -> Void

    private let phrases = ["open Safari", "timer for 5 minutes", "remind me to stretch in 20 minutes", "what's playing", "search for pizza near me"]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            StepTitle(icon: "hand.tap.fill", title: "Try it now")
            Text("Do these for real. Each one ticks itself off.")
                .font(.system(size: 13, design: .rounded))
                .foregroundStyle(Color.primary.opacity(0.72))

            VStack(spacing: 10) {
                TaskRow(done: state.notchOpenedOnce,
                        title: "Open the notch",
                        detail: "Move your pointer to the black notch at the top center of your screen.")
                if state.voiceReady {
                    TaskRow(done: state.hotkeyFiredOnce,
                            title: "Talk to Majoor",
                            detail: "Hold ⌃ Control + ⌥ Option, say one of these, then let go.")
                    FlowChips(items: phrases)
                        .padding(.leading, 40)
                } else {
                    TaskRow(done: state.hotkeyFiredOnce,
                            title: "Press \(ptt.shortcut.symbols)",
                            detail: state.apiKeyConfigured
                                ? "Voice needs the Microphone and Accessibility permissions from step 2."
                                : "Without a key, the notch tells you voice needs one. Add it any time: Home → Onboarding.")
                }
                TaskRow(done: !shelf.items.isEmpty,
                        title: "Drop something on the shelf",
                        detail: "Drag any file or link from Finder or Safari onto the notch.",
                        optional: true)
            }

            Label("The first time you open each notch tab, a short tip explains it.", systemImage: "lightbulb")
                .font(.system(size: 11, design: .rounded))
                .foregroundStyle(Color.primary.opacity(0.55))

            Spacer(minLength: 0)
            HStack {
                Button("Back") { state.goBack() }.buttonStyle(.bordered)
                Spacer()
                PrimaryButton(state.notchOpenedOnce ? "Finish" : "Finish anyway") { onDone() }
            }
        }
    }
}

private struct TaskRow: View {
    let done: Bool
    let title: String
    let detail: String
    var optional = false

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 20))
                .foregroundStyle(done ? Color.green : Color.primary.opacity(0.35))
                .frame(width: 28)
                .contentTransition(.symbolEffect(.replace))
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(title).font(.system(size: 13, weight: .semibold, design: .rounded))
                        .strikethrough(done, color: .primary.opacity(0.4))
                    if optional {
                        Text("optional").font(.system(size: 10, design: .rounded)).foregroundStyle(Color.primary.opacity(0.45))
                    }
                }
                Text(detail)
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(Color.primary.opacity(0.62))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(done ? Color.green.opacity(0.08) : Color.primary.opacity(0.05)))
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: done)
    }
}

private struct FlowChips: View {
    let items: [String]
    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 6) { chips(items) }
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) { chips(Array(items.prefix(3))) }
                HStack(spacing: 6) { chips(Array(items.dropFirst(3))) }
            }
        }
    }
    @ViewBuilder private func chips(_ list: [String]) -> some View {
        ForEach(list, id: \.self) { p in
            Text("\u{201C}\(p)\u{201D}")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .padding(.horizontal, 9).padding(.vertical, 4)
                .background(Capsule().fill(Color.primary.opacity(0.07)))
        }
    }
}

// MARK: - Shared pieces

private extension View {
    func pointingHandCursor() -> some View {
        self.onHover { inside in
            if inside { NSCursor.pointingHand.push() } else { NSCursor.pop() }
        }
    }
}

private struct StepTitle: View {
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default
    @Environment(\.colorScheme) private var scheme
    let icon: String
    let title: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 36, height: 36)
                .background(Circle().fill(theme.accent(in: scheme).opacity(0.22)))
            Text(title)
                .font(.system(size: 20, weight: .semibold, design: .rounded))
        }
    }
}

private struct Pill: View {
    let icon: String
    let text: String
    var body: some View {
        Label(text, systemImage: icon)
            .font(.system(size: 11, weight: .medium, design: .rounded))
            .foregroundStyle(Color.primary.opacity(0.75))
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(Capsule().fill(Color.primary.opacity(0.06)))
    }
}

private struct StatusLine: View {
    let ok: Bool
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: ok ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .foregroundStyle(ok ? Color.green : Color.orange)
            Text(text)
                .font(.system(size: 12, design: .rounded))
                .foregroundStyle(Color.primary.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
}

private struct NavRow: View {
    @EnvironmentObject var state: OnboardingState
    var continueLabel = "Continue"
    /// false = the step isn't complete, so Continue is styled as a skip.
    var secondary = true

    var body: some View {
        HStack {
            Button("Back") { state.goBack() }
                .buttonStyle(.bordered)
                .disabled(state.step == .welcome)
            Spacer()
            if secondary {
                PrimaryButton(continueLabel) { state.advance() }
            } else {
                Button(continueLabel) { state.advance() }
                    .buttonStyle(.bordered)
                    .keyboardShortcut(.return, modifiers: [])
            }
        }
    }
}

private struct SmallButton: View {
    let title: String
    let action: () -> Void
    init(_ title: String, action: @escaping () -> Void) { self.title = title; self.action = action }
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .padding(.horizontal, 10).padding(.vertical, 4)
        }
        .buttonStyle(AccentButtonStyle())
        .fixedSize()
    }
}

private struct PrimaryButton: View {
    let label: String
    let action: () -> Void

    init(_ label: String, action: @escaping () -> Void) {
        self.label = label
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
        }
        .buttonStyle(AccentButtonStyle())
        .keyboardShortcut(.return, modifiers: [])
    }
}

/// Filled button in the current theme's accent.
private struct AccentButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        AccentButtonBody(configuration: configuration)
    }

    private struct AccentButtonBody: View {
        let configuration: ButtonStyle.Configuration
        @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default
        @Environment(\.colorScheme) private var scheme
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            configuration.label
                .foregroundStyle(theme.onAccent(in: scheme))
                .background(RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(theme.accent(in: scheme)))
                .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.45)
                .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .animation(.easeInOut(duration: 0.2), value: theme)
        }
    }
}
