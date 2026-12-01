import AppKit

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
            // Barge-in: a new press always wins over whatever came before.
            self.requestID += 1
            self.pipelineTask?.cancel()
            self.pipelineTask = nil
            MainActor.assumeIsolated { Speaker.stop() }
            Task { @MainActor in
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
        hotkey.onReleased = { [weak self] in
            Log.info("Hotkey RELEASED")
            guard let self else { return }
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
            self.runPipeline(url: url)
        }
        hotkey.onCancelled = { [weak self] in
            guard let self else { return }
            self.recorder.cancel()
            Task { @MainActor in self.returnToIdle() }
        }
        hotkey.start()

        // Show onboarding on first launch (no ~/.majoor/.onboarded sentinel).
        if !OnboardingState.isOnboarded {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
                self?.showOnboarding()
            }
        }
    }

    @MainActor
    @objc private func showOnboarding() {
        OnboardingState.shared.reset()
        if onboardingWindow == nil {
            onboardingWindow = OnboardingWindow(
                onFinish: { [weak self] in
                    OnboardingState.markOnboarded()
                    self?.onboardingWindow?.close()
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
