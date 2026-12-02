import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    @MainActor private var hotkey: HotkeyMonitor { .shared }
    private let recorder = AudioRecorder()
    private var notchPanel: NotchPanel!
    private var onboardingWindow: OnboardingWindow?

    /// In-memory conversation buffer (Phase C / MASTER_PLAN §6). Last 6 turns
    /// of (transcript, assistant reply) are sent with every chat call so the
    /// model has same-session context ("what's my name" right after "my name
    /// is Vivek"). Cleared on app quit. Persistent memory lives in
    /// ~/.majoor/memory.json via MemoryStore.
    private var conversationBuffer: [Turn] = []
    private let maxBufferTurns = 6

    /// The voice request in flight, and a counter bumped on every push-to-talk press.
    /// A new press cancels the old request and stops any speech; work from an
    /// older request checks its number before it speaks or resets the notch,
    /// so it can't talk over (or end) the new one. Main thread only.
    private var pipelineTask: Task<Void, Never>?
    private var requestID = 0

    /// Re-created when the user finishes the onboarding API-key step so the
    /// new key takes effect without a relaunch. `nil` until a key is set.
    private var openAI: OpenAIClient? = AppDelegate.makeClient()

    private static func makeClient() -> OpenAIClient? {
        guard let key = Config.openAIKey else {
            Log.warn("No OpenAI API key configured yet — chat calls will be skipped.")
            return nil
        }
        return OpenAIClient(apiKey: key)
    }

    /// Called by the onboarding API-key step.
    @MainActor
    private func refreshOpenAI() {
        openAI = AppDelegate.makeClient()
        Log.info(openAI == nil ? "Refreshed OpenAI client → still nil (no key found)."
                               : "Refreshed OpenAI client.")
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        // Older versions kept the OpenAI key in ~/.majoor/config.json in
        // plain text: move it into the Keychain before anything reads it.
        Config.migrateLegacyKeyIfNeeded()

        // No menu-bar icon: everything it offered (Recording Mode, Launch at
        // Login, Login Items, Onboarding, Quit) lives in the notch's Home tab,
        // and Keep Awake has its own Home card.

        // The notch island: always-visible pill that expands on hover into
        // now playing, next meeting, timer, keep awake, the Assistant tab
        // (voice, clipboard, settings) and notes.
        NowPlayingController.shared.start()
        ClipboardController.shared.start()
        CalendarController.shared.start()
        NotchAlertSources.start()
        _ = KeepAwakeController.shared
        _ = NotesStore.shared
        AgentAlertsController.shared.start()
        ShelfStore.shared.start()
        AppActions.shared.showOnboarding = { [weak self] in self?.showOnboarding() }
        AppActions.shared.restartHotkeyIfNeeded = { [weak self] in self?.hotkey.startIfTrusted() }
        AppActions.shared.showMissingKeyAlert = { [weak self] in self?.showMissingKeyAlert() }
        AppActions.shared.showKeySetup = { [weak self] in self?.showOnboarding(at: .apiKey) }
        Updater.shared.start()
        notchPanel = NotchPanel()
        notchPanel.show()
        #if DEBUG
        DebugCommands.install(panel: notchPanel)
        #endif

        AudioRecorder.requestPermission { granted in
            if !granted {
                Log.warn("Microphone permission denied. Enable Majoor in System Settings → Privacy & Security → Microphone, then relaunch.")
            } else {
                Log.info("Microphone permission granted.")
            }
        }

        if openAI == nil {
            Log.warn("OpenAI client is nil; transcription will be skipped until the API key is set.")
        } else {
            Log.info("OpenAI client ready.")
        }

        hotkey.onPressed = { [weak self] in
            Log.info("Hotkey PRESSED")
            guard let self else { return }
            // No OpenAI key: voice can't work, so don't record. Say so in the
            // notch (everything else in Majoor works without a key).
            if Config.openAIKey == nil {
                Task { @MainActor in
                    OnboardingState.shared.hotkeyFiredOnce = true
                    self.showMissingKeyAlert()
                }
                return
            }
            if self.openAI == nil {
                // Key was added outside onboarding (config file / env).
                Task { @MainActor in self.refreshOpenAI() }
            }
            // Barge-in: a new press always wins over whatever came before.
            self.requestID += 1
            self.pipelineTask?.cancel()
            self.pipelineTask = nil
            MainActor.assumeIsolated { Speaker.stop() }
            Task { @MainActor in
                AppState.shared.isDictating = false
                AppState.shared.phase = .listening
                OnboardingState.shared.hotkeyFiredOnce = true
                // Orb is already on-screen (Dynamic-Island idle pill); no show() needed.
            }
            do {
                try self.recorder.start()
            } catch {
                Log.error("Recorder failed to start: \(error.localizedDescription)")
                Task { @MainActor in self.returnToIdle() }
            }
        }
        hotkey.onModeChanged = { mode in
            Task { @MainActor in AppState.shared.isDictating = (mode == .dictation) }
        }
        hotkey.onReleased = { [weak self] mode in
            Log.info("Hotkey RELEASED (\(mode.rawValue))")
            guard let self else { return }
            // Nothing recorded (e.g. ⌃⌥ without a key): leave the notch alone.
            guard self.recorder.isRecording else { return }
            guard let url = self.recorder.stop() else {
                Task { @MainActor in self.returnToIdle() }
                return
            }
            Log.info("Recording saved → \(url.path)")
            #if DEBUG
            if DebugCommands.dryRun {
                // Hotkey + recorder for real, no request (tests).
                Log.info("DRYRUN: request not sent.")
                try? FileManager.default.removeItem(at: url)
                Task { @MainActor in self.returnToIdle() }
                return
            }
            #endif
            if mode == .dictation {
                self.runDictation(url: url)
            } else {
                self.runPipeline(url: url)
            }
        }
        hotkey.onCancelled = { [weak self] in
            guard let self else { return }
            self.recorder.cancel()
            Task { @MainActor in self.returnToIdle() }
        }
        hotkey.start()

        // Show onboarding on first launch (no ~/.majoor/.onboarded sentinel).
        #if DEBUG
        // Test builds: MAJOOR_DEBUG_ONBOARDING=<step number> opens onboarding there.
        if let raw = ProcessInfo.processInfo.environment["MAJOOR_DEBUG_ONBOARDING"],
           let n = Int(raw), let step = OnboardingState.Step(rawValue: n) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
                MainActor.assumeIsolated { self?.showOnboarding(at: step) }
            }
        }
        #endif
        if !OnboardingState.isOnboarded {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
                self?.showOnboarding()
            }
        }
    }

    /// ⌃⌥ was pressed but there's no OpenAI key. One alert (same id, so
    /// repeated presses update it instead of stacking).
    @MainActor
    private func showMissingKeyAlert() {
        Log.info("Hotkey pressed without an OpenAI key → setup alert.")
        NotchAlertCenter.shared.post(NotchAlert(
            id: "setup:openai-key",
            kind: .setup,
            priority: .high,
            symbol: "key.fill",
            tint: Color(red: 1.0, green: 0.72, blue: 0.25),
            eyebrow: "Voice needs a key",
            title: "You haven't added an OpenAI API key",
            subtitle: "Everything else works without one.",
            actions: [
                .init(title: "Add key", style: .primary) { [weak self] in
                    self?.showOnboarding(at: .apiKey)
                },
            ],
            duration: 8
        ))
    }

    @MainActor
    @objc private func showOnboarding() {
        showOnboarding(at: .welcome)
    }

    @MainActor
    private func showOnboarding(at step: OnboardingState.Step) {
        OnboardingState.shared.reset()
        OnboardingState.shared.step = step
        if onboardingWindow == nil {
            onboardingWindow = OnboardingWindow(
                onFinish: { [weak self] in
                    OnboardingState.markOnboarded()
                    self?.onboardingWindow?.close()
                    // First-run coach marks: the hint under the notch, then
                    // one tip per tab the first time it's opened.
                    NotchTips.shared.start()
                },
                onAPIKeySaved: { [weak self] in
                    self?.refreshOpenAI()
                },
                onClose: { [weak self] in
                    self?.onboardingWindow = nil
                    NSApp.setActivationPolicy(.accessory)
                }
            )
        }
        NSApp.setActivationPolicy(.regular)
        onboardingWindow?.present()
    }

    /// ⌃⌥⇧: transcribe and type the words where the cursor is. Silent on
    /// success (the text appearing is the feedback); spoken only on failure.
    private func runDictation(url: URL) {
        let id = requestID
        guard let openAI else {
            AudioRecorder.delete(url)
            Task { @MainActor in await self.speakAndIdle("API key is missing.", id: id) }
            return
        }
        Task { @MainActor in AppState.shared.phase = .transcribing }

        pipelineTask = Task.detached { [weak self, openAI] in
            guard let self else { return }
            func isCurrent() async -> Bool {
                await MainActor.run { !Task.isCancelled && self.requestID == id }
            }
            let transcript: String
            do {
                defer { AudioRecorder.delete(url) }
                transcript = try await openAI.transcribe(fileURL: url)
            } catch {
                Log.error("Dictation transcription failed: \(error.localizedDescription)")
                guard await isCurrent(), let reply = Self.spokenError(error, fallback: "Couldn't hear you.") else { return }
                await MainActor.run {
                    VoiceHistoryStore.shared.record(.init(transcript: nil, reply: reply, failed: true))
                    Task { await self.speakAndIdle(reply, id: id) }
                }
                return
            }
            guard await isCurrent() else { return }
            guard !transcript.isEmpty else {
                await self.speakAndIdle("I didn't catch that.", id: id)
                return
            }
            Log.info("Dictation: \(transcript.count) chars")
            await self.typeDictation(transcript, id: id)
        }
    }

    /// Put the dictated words into the focused app and log it in the Voice list.
    @MainActor
    private func typeDictation(_ transcript: String, id: Int) async {
        let app = NSWorkspace.shared.frontmostApplication?.localizedName ?? "the app"
        let result = await TextControl.insert(Self.dictationText(transcript))
        guard requestID == id else { return }
        switch result {
        case .inserted, .pastedUnconfirmed:
            let summary = result == .inserted ? "Typed into \(app)" : "Pasted into \(app) (also on your clipboard)"
            VoiceHistoryStore.shared.record(.init(transcript: transcript, reply: summary,
                                                  actions: [.init(summary: summary, ok: true)]))
            returnToIdle()
        case .refusedSecure:
            let summary = "That's a password field, so I didn't type anything."
            VoiceHistoryStore.shared.record(.init(transcript: transcript, reply: summary,
                                                  actions: [.init(summary: summary, ok: false)]))
            await speakAndIdle(summary, id: id)
        }
    }

    /// Dictated text as it should land: a trailing space after sentence
    /// punctuation so the next dictation doesn't run into this one.
    nonisolated static func dictationText(_ transcript: String) -> String {
        let t = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let last = t.last else { return t }
        return ".!?".contains(last) ? t + " " : t
    }

    private func runPipeline(url: URL) {
        let id = requestID
        guard let openAI else {
            Log.warn("Skipping pipeline — no API key.")
            Task { @MainActor in
                VoiceHistoryStore.shared.record(.init(transcript: nil, reply: "API key is missing.", failed: true))
                await self.speakAndIdle("API key is missing.", id: id)
            }
            AudioRecorder.delete(url)
            return
        }
        Task { @MainActor in AppState.shared.phase = .transcribing }

        pipelineTask = Task.detached { [weak self, openAI] in
            guard let self else { return }
            /// Still the newest request? (Checked on the main thread.)
            func isCurrent() async -> Bool {
                await MainActor.run { !Task.isCancelled && self.requestID == id }
            }

            // 1) STT — the recording is only needed for this step.
            let transcript: String
            do {
                defer { AudioRecorder.delete(url) }
                transcript = try await openAI.transcribe(fileURL: url)
            } catch {
                Log.error("Whisper failed: \(error.localizedDescription)")
                guard await isCurrent(), let reply = Self.spokenError(error, fallback: "Couldn't hear you.") else { return }
                await MainActor.run {
                    VoiceHistoryStore.shared.record(.init(transcript: nil, reply: reply, failed: true))
                    Task { await self.speakAndIdle(reply, id: id) }
                }
                return
            }
            guard await isCurrent() else { return }
            guard !transcript.isEmpty else {
                Log.warn("Transcript was empty.")
                await MainActor.run {
                    VoiceHistoryStore.shared.record(.init(transcript: nil, reply: "I didn't catch that.", failed: true))
                    Task { await self.speakAndIdle("I didn't catch that.", id: id) }
                }
                return
            }
            Log.info("Transcript: \(transcript)")

            // 1b) "Yes" to a held risky command (empty trash, sleep): run it
            // here, without the model, so the check can't be talked around.
            if let command = RiskyCommandGate.takeConfirmed(by: transcript) {
                let done = ToolExecutor.runConfirmed(command)
                let spoken = done.ok ? "Done. \(done.summary)." : "That didn't work."
                await MainActor.run {
                    self.conversationBuffer.append(Turn(userTranscript: transcript, assistantReply: spoken))
                    VoiceHistoryStore.shared.record(.init(transcript: transcript, reply: spoken,
                                                          actions: [.init(summary: done.summary, ok: done.ok)]))
                    Task { await self.speakAndIdle(spoken, id: id) }
                }
                return
            }

            // 2) Snapshot conversation buffer + persistent memory on main actor.
            let snapshot = await MainActor.run {
                (history: self.conversationBuffer,
                 injection: MemoryStore.shared.systemPromptInjection(),
                 factCount: MemoryStore.shared.facts.count)
            }
            let history = snapshot.history
            let memoryInjection = snapshot.injection
            if !memoryInjection.isEmpty {
                Log.info("Memory: \(snapshot.factCount) fact(s) injected.")
            }
            if !history.isEmpty {
                Log.info("Conversation buffer: \(history.count) turn(s) in context.")
            }

            // 3) Agent loop — handles tool selection AND execution AND final reply.
            await MainActor.run { AppState.shared.phase = .thinking }
            let result: ChatResult
            do {
                result = try await openAI.chat(
                    transcript: transcript,
                    history: history,
                    memoryInjection: memoryInjection
                )
            } catch {
                Log.error("Brain failed: \(error.localizedDescription)")
                guard await isCurrent(), let reply = Self.spokenError(error, fallback: "Something went wrong.") else { return }
                await MainActor.run {
                    VoiceHistoryStore.shared.record(.init(transcript: transcript, reply: reply, failed: true))
                    Task { await self.speakAndIdle(reply, id: id) }
                }
                return
            }
            let spoken = result.reply
            // Tools may already have run, but a newer press means the user has
            // moved on: don't speak or add this turn to the context.
            guard await isCurrent() else { return }

            // 4) Append this turn to the buffer (cap at maxBufferTurns).
            await MainActor.run {
                self.conversationBuffer.append(Turn(userTranscript: transcript, assistantReply: spoken))
                if self.conversationBuffer.count > self.maxBufferTurns {
                    self.conversationBuffer.removeFirst(self.conversationBuffer.count - self.maxBufferTurns)
                }
            }

            // 5) Speak whatever the model produced (post-loop final reply).
            Log.info("Spoken: \(spoken)")
            await MainActor.run {
                AppState.shared.lastReply = spoken
                VoiceHistoryStore.shared.record(.init(transcript: transcript, reply: spoken, actions: result.actions))
                Task { await self.speakAndIdle(spoken, id: id) }
            }
        }
    }

    /// What to say when a request fails. nil = say nothing (it was cancelled
    /// by a newer press).
    private static func spokenError(_ error: Error, fallback: String) -> String? {
        if error is CancellationError { return nil }
        if let url = error as? URLError {
            switch url.code {
            case .cancelled:
                return nil
            case .notConnectedToInternet, .networkConnectionLost, .cannotFindHost,
                 .cannotConnectToHost, .dnsLookupFailed, .dataNotAllowed:
                return "You're offline."
            case .timedOut:
                return "OpenAI took too long. Try again."
            default:
                return fallback
            }
        }
        if let openAI = error as? OpenAIError {
            switch openAI {
            case .tooShort:
                return "I didn't catch that."
            case .http(let code, let body):
                switch code {
                case 401, 403: return "Your OpenAI key isn't working."
                case 429:
                    return body.contains("insufficient_quota") ? "Your OpenAI account is out of credit."
                                                               : "OpenAI is busy. Try again in a moment."
                case 500...599: return "OpenAI is having trouble right now."
                default: return fallback
                }
            case .noHTTPResponse:
                return fallback
            }
        }
        return fallback
    }

    /// Speak, then go back to idle — unless a newer push-to-talk press (a different
    /// `id`) has taken over the notch in the meantime.
    @MainActor
    private func speakAndIdle(_ text: String, id: Int? = nil) async {
        if let id, id != requestID { return }
        AppState.shared.phase = .speaking
        if AppState.shared.lastReply.isEmpty {
            AppState.shared.lastReply = text
        }
        await Speaker.speak(text)
        if let id, id != requestID { return }
        returnToIdle()
    }

    @MainActor
    private func returnToIdle() {
        AppState.shared.phase = .idle
        AppState.shared.isDictating = false
        AppState.shared.lastReply = ""
        // Don't hide — the idle pill is the resting Dynamic-Island state.
    }

    func applicationWillTerminate(_ notification: Notification) {
        hotkey.stop()
        _ = recorder.stop()
        notchPanel?.stop()
        AgentAlertsController.shared.stop()
        MainActor.assumeIsolated {
            KeepAwakeController.shared.shutdown()
            PrompterController.shared.stop()
            NotesStore.shared.flush()
            TodosStore.shared.flush()
        }
    }
}
