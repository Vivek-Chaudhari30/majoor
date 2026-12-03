#if DEBUG
import AppKit

/// Debug-only remote control, used for automated testing. Post a distributed
/// notification named `com.majoor.debug.command` whose object is a command
/// string, e.g. "prompter.start", "recording.toggle", "state".
/// Compiled out of Release builds.
@MainActor
enum DebugCommands {
    private static weak var panel: NSPanel?
    /// Keeps the island open without hovering (for screenshots).
    static var holdOpen = false
    /// Push-to-talk releases stop the recording but send nothing (tests).
    static var dryRun = ProcessInfo.processInfo.environment["MAJOOR_DRYRUN"] == "1"
    private static var observer: NSObjectProtocol?

    static func install(panel: NSPanel) {
        self.panel = panel
        observer = DistributedNotificationCenter.default().addObserver(
            forName: Notification.Name("com.majoor.debug.command"),
            object: nil, queue: .main
        ) { note in
            let command = note.object as? String ?? ""
            MainActor.assumeIsolated { run(command) }
        }
        Log.info("DEBUG: test commands enabled.")
    }

    private static func run(_ raw: String) {
        // "@<pid> <command>" targets one build when several debug builds run
        // at once (they share this notification). Older builds ignore it.
        var raw = raw
        if raw.hasPrefix("@") {
            let pieces = raw.dropFirst().split(separator: " ", maxSplits: 1).map(String.init)
            guard pieces.count == 2, Int32(pieces[0]) == ProcessInfo.processInfo.processIdentifier else { return }
            raw = pieces[1]
        }
        let parts = raw.split(separator: ":", maxSplits: 1).map(String.init)
        let cmd = parts.first ?? ""
        let arg = parts.count > 1 ? parts[1] : ""
        Log.info("DEBUG cmd: \(cmd)")
        let prompter = PrompterController.shared
        let rec = RecordingModeController.shared

        switch cmd {
        case "note.create":
            let note = NotesStore.shared.create(text: arg.replacingOccurrences(of: "\\n", with: "\n"))
            NotesStore.shared.flush()
            Log.info("DEBUG note created: \(note.id)")
        case "prompter.start":
            if let id = NotesStore.shared.notes.first?.id { prompter.start(noteID: id) }
        case "prompter.load":
            if let id = NotesStore.shared.notes.first?.id { prompter.load(noteID: id) }
        case "prompter.stop": prompter.stop()
        case "prompter.toggle": prompter.togglePlay()
        case "prompter.faster": prompter.faster()
        case "prompter.bigger": prompter.bigger()
        case "prompter.back": prompter.jumpBack()
        case "prompter.voice": prompter.voicePaced = (arg == "on")
        case "type":
            // Insert text into whatever app has focus, as dictation would.
            Task { @MainActor in
                let r = await TextControl.insert(arg.replacingOccurrences(of: "\\n", with: "\n"))
                Log.info("TYPE \(r)")
            }
        case "selection":
            // Log what read_selection would see in the focused app.
            Task { @MainActor in
                let f = TextControl.focus()
                let text = await TextControl.selectedText()
                Log.info("SELECTION app=\(f.appName ?? "?") editable=\(f.isEditable) secure=\(f.isSecure) ax=\(f.selectedText?.count ?? -1) text=\(text.map { "\($0.count) chars: \($0.prefix(80))" } ?? "nil")")
            }
        case "voice.phase":
            AppState.shared.phase = AppState.Phase(rawValue: arg) ?? .idle
        case "voice.level":
            AppState.shared.micLevel = Float(arg) ?? 0
        case "voice.sample":
            let h = VoiceHistoryStore.shared
            h.record(.init(created: Date().addingTimeInterval(-7200), transcript: nil,
                           reply: "Couldn't hear you.", failed: true))
            h.record(.init(created: Date().addingTimeInterval(-600),
                           transcript: "What's the capital of France?", reply: "Paris."))
            h.record(.init(transcript: "Open Safari and search for SwiftUI waveform",
                           reply: "Done — Safari is open with your search.",
                           actions: [.init(summary: "Opened Safari", ok: true),
                                     .init(summary: "Opened https://www.google.com/search?q=SwiftUI+waveform", ok: true)]))
        case "voice.clear": VoiceHistoryStore.shared.clear()
        case "recording.toggle": rec.toggle()
        case "recording.newtake": rec.newTake()
        case "recording.hide": rec.hideFromCapture = (arg == "on")
        case "keepawake.start": KeepAwakeController.shared.start(duration: Double(arg) ?? 60)
        case "keepawake.stop": KeepAwakeController.shared.stop()
        case "todo.add": TodosStore.shared.add(arg)
        case "todo.remind": if let id = TodosStore.shared.open.first?.id { TodosStore.shared.remind(id, inMinutes: Double(arg) ?? 1) }
        case "todo.fire": TodosStore.shared.debugFireFirst()
        case "todo.done": TodosStore.shared.completeAlert()
        case "todo.snooze": TodosStore.shared.snoozeAlert()
        case "keepawake.askstop": NotificationCenter.default.post(name: .majoorDebugAskStopKeepAwake, object: nil)
        case "keepawake.stopall": KeepAwakeController.shared.stopEverything()
        case "keepawake.screen": KeepAwakeController.shared.keepDisplayOn = (arg == "on")
        case "timer.start": TimerController.shared.start(minutes: Double(arg) ?? 1)
        case "timer.cancel": TimerController.shared.cancel()
        case "notch.expand": NotchState.shared.isExpanded = true
        case "notch.collapse": NotchState.shared.isExpanded = false
        case "tab": NotchState.shared.tab = NotchState.Tab(stored: arg)   // old names (Recents, History) map to Assistant
        case "notch.hold": holdOpen = (arg == "on")
        case "theme": if let t = NotchTheme(rawValue: arg) { UserDefaults.standard.set(t.rawValue, forKey: NotchTheme.storageKey) }
        case "onboarding.show": AppActions.shared.showOnboarding()
        case "setup.nokey": AppActions.shared.showMissingKeyAlert()   // the ⌃⌥-without-key alert
        case "tips.start": NotchTips.shared.start()
        case "tips.hide": NotchTips.shared.hideAll()
        case "nowplaying.seek": if let s = Double(arg) { NowPlayingController.shared.seek(to: s) }
        case "agents.answermode": AgentAlertsController.shared.answerFromNotch = (arg == "on")
        case "agents.answer":
            // allow | always | deny | deny=<reason> | answer=<text> (oldest request)
            let c = AgentAlertsController.shared
            guard let r = c.requests.first else { Log.warn("DEBUG agents.answer: nothing pending"); break }
            if arg == "allow" { c.allow(r.id) }
            else if arg == "always" { c.allow(r.id, always: true) }
            else if arg.hasPrefix("deny") { c.deny(r.id, reason: arg.hasPrefix("deny=") ? String(arg.dropFirst(5)) : nil) }
            else if arg.hasPrefix("answer=") {
                let text = String(arg.dropFirst(7))
                c.answer(r.id, answers: Dictionary(uniqueKeysWithValues: r.questions.map { ($0.question, text) }))
            }
        case "agents.usagemeter":   // on | off (Claude Code statusline pass-through)
            do {
                if arg == "on" { try AgentHookInstaller.installUsageMeter() } else { try AgentHookInstaller.uninstallUsageMeter() }
            } catch { Log.warn("DEBUG usagemeter: \(error.localizedDescription)") }
        case "agents.toggle":       // claude | codex (connect / disconnect)
            if let s = AgentAlertsController.Source(rawValue: arg) { AgentAlertsController.shared.toggle(s) }
        case "agents.codexreview":   // how many of Majoor's Codex hooks Codex hasn't been told to run
            Log.info("DEBUG codex hooks awaiting review: \(AgentHookInstaller.codexHooksAwaitingReview())")
        case "agents.usage":
            let u = AgentUsageController.shared
            u.refreshCodex()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                MainActor.assumeIsolated {
                    for (name, usage) in [("claude", u.claude), ("codex", u.codex)] {
                        let text = usage?.windows.map { "\($0.label) \(Int($0.usedPercent))% resets \($0.resetsAt.map { "\(Int($0.timeIntervalSince1970))" } ?? "-")" }
                            .joined(separator: ", ") ?? "none"
                        Log.info("DEBUG usage \(name): \(text)")
                    }
                }
            }
        case "stats.pill": SystemStatsController.shared.showInNotch = (arg == "on")
        case "speak": Task { await Speaker.speak(arg) }
        case "tts.engine": UserDefaults.standard.set(arg, forKey: Speaker.engineKey)   // openai | system
        case "tts.voice": UserDefaults.standard.set(arg, forKey: Speaker.voiceKey)
        case "tts.clearcache": TTSCache.clear()
        case "tts.choose": Speaker.choose(openAIVoice: arg == "mac" ? nil : arg)   // what the voice picker does (Voice card, Assistant → Settings)
        case "tool":
            // tool:timer {"action":"start","minutes":25,"label":null}
            // Runs one voice tool directly (no model) and logs its result.
            let pieces = arg.split(separator: " ", maxSplits: 1).map(String.init)
            let name = pieces.first ?? ""
            let json = pieces.count > 1 ? pieces[1] : "{}"
            let args = (try? JSONSerialization.jsonObject(with: Data(json.utf8))) as? [String: Any]
            guard let args else { Log.warn("DEBUG tool: bad JSON args: \(json)"); break }
            Task {
                let r = await ToolExecutor.execute(ToolCall(id: "debug", name: name, arguments: args))
                Log.info("TOOL \(name) ok=\(r.ok) summary=\(r.summary)")
            }
        case "fastreplies":   // on | off (skip the second chat call for simple actions)
            UserDefaults.standard.set(arg != "off", forKey: OpenAIClient.fastRepliesKey)
            Log.info("DEBUG fast replies \(arg != "off" ? "on" : "off")")
        case "shortcuts.refresh":
            ShortcutsCatalog.shared.refresh(force: true)
        case "ask":
            // ask:set a timer for 5 minutes — the voice pipeline from the
            // transcript on (model → tools → spoken reply), no mic needed.
            guard let key = Config.openAIKey else { Log.warn("DEBUG ask: no OpenAI key"); break }
            Task {
                do {
                    let r = try await OpenAIClient(apiKey: key).chat(transcript: arg)
                    Log.info("ASK reply=\(r.reply) actions=\(r.actions.map { "\($0.ok ? "ok" : "FAIL"): \($0.summary)" })")
                    AppState.shared.lastReply = r.reply
                    AppState.shared.phase = .speaking
                    await Speaker.speak(r.reply)
                    AppState.shared.phase = .idle
                    AppState.shared.lastReply = ""
                } catch {
                    Log.error("ASK failed: \(error.localizedDescription)")
                }
            }
        case "shelf.add": ShelfStore.shared.debugAdd(path: arg)
        case "shelf.text": ShelfStore.shared.debugAddText(arg)
        case "shelf.expiry": ShelfStore.shared.debugSetExpiry(seconds: Double(arg) ?? 0)   // seconds; 0 = back to the setting
        case "shelf.age": ShelfStore.shared.debugAge(seconds: Double(arg) ?? 0)          // pretend items are older
        case "shelf.cap": ShelfStore.shared.debugSetCap(bytes: Int64(arg) ?? 0)          // bytes; 0 = default 1 GB
        case "shelf.selectall": ShelfStore.shared.debugSelectAll()
        case "shelf.quicklook": ShelfQuickLook.shared.toggle(ShelfStore.shared.items(ShelfStore.shared.selection))
        case "shelf.airdrop": ShelfStore.shared.airDrop(ShelfStore.shared.items(ShelfStore.shared.selection))
        case "shelf.clear": ShelfStore.shared.clear()
        case "alerts.test": NotchAlertDebug.fire(arg)   // meeting|airpods|charging|unplugged|lowbattery|lowbattery10|download|timer|reminder|queue
        case "alerts.dismiss": NotchAlertCenter.shared.dismiss()
        case "alerts.outside": NotchAlertCenter.shared.outsideClick()
        case "alerts.action":   // index of the button on the current alert
            if let a = NotchAlertCenter.shared.current, let i = Int(arg), a.actions.indices.contains(i) {
                NotchAlertCenter.shared.perform(a.actions[i], on: a.id)
            }
        case "alerts.focus": FocusStatus.override = arg == "on" ? true : arg == "off" ? false : nil
        case "alerts.lead": NotchAlertSettings.shared.meetingLeadMinutes = Int(arg) ?? 1
        case "alerts.enable":   // <kind>=on|off
            let kv = arg.split(separator: "=").map(String.init)
            if kv.count == 2, let k = NotchAlertKind(rawValue: kv[0]) { NotchAlertSettings.shared.setEnabled(k, kv[1] == "on") }
        case "alerts.sound":    // <kind>=on|off
            let kv = arg.split(separator: "=").map(String.init)
            if kv.count == 2, let k = NotchAlertKind(rawValue: kv[0]) { NotchAlertSettings.shared.setSound(k, kv[1] == "on") }
        case "hotkey.set":   // preset id (ctrl-option, right-command, fn…) or keys (control+shift, rightOption)
            if let p = PushToTalkShortcut.presets.first(where: { $0.id == arg }) {
                PushToTalkSettings.shared.shortcut = p.shortcut
            } else if let s = PushToTalkShortcut(storageValue: arg) {
                PushToTalkSettings.shared.shortcut = s
            } else {
                Log.warn("DEBUG hotkey.set: unknown or rejected shortcut \(arg)")
            }
        case "hotkey.flags":   // simulate the modifiers that are down: "leftControl+leftOption", "" = none
            HotkeyMonitor.shared.flagsChanged(modifiers(arg.split(separator: "+").map(String.init)))
        case "hotkey.status":   // noperm | failed | running (display only; the tap keeps running)
            HotkeyMonitor.shared.debugShowStatus(arg == "noperm" ? .noPermission : arg == "failed" ? .failed : .running)
        case "hotkey.dryrun": dryRun = (arg == "on")
        case "hotkey.trace": HotkeyMonitor.shared.trace = (arg == "on")   // log every tap event
        case "hotkey.key": HotkeyMonitor.shared.otherKeyPressed()   // a non-modifier key went down
        case "hotkey.sim":
            // Timed sequence run in-app, so the timing is exact:
            // "+leftControl,+leftOption,wait:0.05,key,-leftOption,-leftControl"
            var down: PhysicalModifiers = []
            var at: TimeInterval = 0
            for step in arg.split(separator: ",").map(String.init) {
                if step.hasPrefix("wait:") { at += Double(step.dropFirst(5)) ?? 0; continue }
                if step == "key" {
                    DispatchQueue.main.asyncAfter(deadline: .now() + at) {
                        MainActor.assumeIsolated { HotkeyMonitor.shared.otherKeyPressed() }
                    }
                    continue
                }
                let key = modifiers([String(step.dropFirst())])
                if step.hasPrefix("+") { down.formUnion(key) } else { down.subtract(key) }
                let snapshot = down
                DispatchQueue.main.asyncAfter(deadline: .now() + at) {
                    MainActor.assumeIsolated { HotkeyMonitor.shared.flagsChanged(snapshot) }
                }
            }
        case "hotkey.record":   // what Settings → Record does
            PushToTalkSettings.shared.record { message in
                Log.info("DEBUG hotkey.record → \(message ?? "ok") shortcut=\(PushToTalkSettings.shared.shortcut.storageValue)")
            }
        case "hotkey.test": if arg == "off" { HotkeyMonitor.shared.endTest() } else { HotkeyMonitor.shared.startTest() }
        case "assistant.section": UserDefaults.standard.set(arg, forKey: AssistantTabView.sectionKey)   // voice | clipboard | settings
        case "state": break
        default: Log.warn("DEBUG unknown command: \(raw)")
        }
        // Let SwiftUI lay out before reporting.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            MainActor.assumeIsolated { logState() }
        }
    }

    /// "leftControl", "rightOption", "fn"… → the physical keys.
    private static func modifiers(_ names: [String]) -> PhysicalModifiers {
        let all: [String: PhysicalModifiers] = [
            "leftControl": .leftControl, "rightControl": .rightControl, "leftOption": .leftOption,
            "rightOption": .rightOption, "leftShift": .leftShift, "rightShift": .rightShift,
            "leftCommand": .leftCommand, "rightCommand": .rightCommand, "fn": .fn]
        return names.reduce(into: []) { $0.formUnion(all[$1] ?? []) }
    }

    private static func logState() {
        let n = NotchState.shared
        let p = PrompterController.shared
        let r = RecordingModeController.shared
        let a = KeepAwakeController.shared
        let t = TimerController.shared
        let c = CalendarController.shared
        let sharing: String
        switch panel?.sharingType {
        case .some(.none): sharing = "none"
        case .some(.readOnly): sharing = "readOnly"
        case .some(.readWrite): sharing = "readWrite"
        default: sharing = "?"
        }
        let lines = [
            "notch expanded=\(n.isExpanded) tab=\(n.tab.rawValue) island=\(Int(n.islandSize.width))x\(Int(n.islandSize.height)) notchW=\(Int(n.notchWidth)) notchH=\(Int(n.notchHeight))",
            "prompter active=\(p.isActive) playing=\(p.isPlaying) countdown=\(p.countdown.map(String.init) ?? "-") offset=\(Int(p.offset)) contentH=\(Int(p.contentHeight)) segments=\(p.segments.count) directions=\(p.segments.filter(\.isDirection).count) voice=\(p.voicePaced) speaking=\(p.isSpeaking) mic=\(Int(p.micLevel))dB floor=\(Int(p.noiseFloor))dB speed=\(Int(p.speed)) size=\(Int(p.fontSize)) end=\(p.reachedEnd)",
            "recording on=\(r.isOn) take=\(r.takeNumber) elapsed=\(r.elapsedText) hide=\(r.hideFromCapture) panelSharing=\(sharing)",
            "awake active=\(a.isActive) remaining=\(a.remainingText) lidMode=\(a.lidClosedMode) lidBlocked=\(a.lidSleepBlocked) lidStuck=\(a.lidSleepStuck) screenOn=\(a.keepDisplayOn)",
            "timer active=\(t.isActive) running=\(t.isRunning) kind=\(t.kind) label=\(t.label ?? "-") remaining=\(t.remainingText) justFinished=\(t.justFinished)",
            "music track=\(NowPlayingController.shared.track.map { "\($0.source) playing=\($0.isPlaying) art=\($0.artwork != nil)" } ?? "none")",
            "calendar access=\(c.access) next=\(c.next.map { "\($0.title) join=\($0.joinURL != nil)" } ?? "none")",
            "clips=\(ClipboardController.shared.items.count) notes=\(NotesStore.shared.notes.count) agents=\(AgentAlertsController.shared.sessions.count)",
            "todos open=\(TodosStore.shared.open.count) done=\(TodosStore.shared.finished.count) alerting=\(TodosStore.shared.alerting?.title ?? "-") next=\(TodosStore.shared.nextReminder?.remindAt.map { String(Int($0.timeIntervalSinceNow)) + "s" } ?? "-")",
        ]
        let al = NotchAlertCenter.shared
        let alertLine = "alerts current=\(al.current.map { "\($0.kind.rawValue)[\($0.id)] \"\($0.title)\" \($0.subtitle ?? "")" } ?? "-") queued=\(al.queue.map(\.kind.rawValue)) hover=\(al.isHovering) focus=\(FocusStatus.isOn) lead=\(NotchAlertSettings.shared.meetingLeadMinutes) upcoming=\(c.upcoming.map { "\($0.title) in \(Int($0.start.timeIntervalSinceNow))s" } ?? "none") power=\(PowerAlerts.read().map { "\($0.percent)% ac=\($0.onAC) charging=\($0.charging) full=\($0.toFull ?? -1)" } ?? "none")"
        let h = HotkeyMonitor.shared
        let hotkeyLine = "hotkey status=\(h.status) shortcut=\(h.shortcut.storageValue) (\(h.shortcut.symbols)) settings=\(PushToTalkSettings.shared.shortcut.storageValue) held=\(h.chordHeld) test=\(h.test.map { "\($0)" } ?? "-") capture=\(h.capture.map { "\($0)" } ?? "-") warnings=\(ShortcutConflicts.warnings(for: h.shortcut).count) section=\(UserDefaults.standard.string(forKey: AssistantTabView.sectionKey) ?? "-")"
        for line in lines + [ShelfStore.shared.debugSummary, alertLine, hotkeyLine] { Log.info("STATE " + line) }
    }
}
#endif
