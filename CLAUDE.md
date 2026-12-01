# Majoor — Context for Claude

Notch-island utilities + voice-first macOS assistant. The notch (`Notch/`) hosts Now playing, Keep awake, Recents (voice requests + clipboard), Notes, Timer, Next meeting, Teleprompter, Recording mode and drop-down alerts (`Features/`). Voice loop:

    Hold Ctrl+Option → record audio → Whisper (STT) → gpt-4o-mini tool call → execute (open app / URL) → say reply → idle
    Hold Ctrl+Option+Shift → record audio → STT → type the words into the focused field (dictation, no model call)

## Stack

- Swift + SwiftUI + AppKit, macOS 14+
- Notch-only app: no menu-bar icon, no dock icon (`LSUIElement = YES`). All controls live in the notch.
- xcodegen-managed Xcode project. `project.yml` is the source of truth — never hand-edit `Majoor.xcodeproj`. Re-run `xcodegen` after structural changes.
- OpenAI: `gpt-4o-mini-transcribe` (`/v1/audio/transcriptions`) + `gpt-4o-mini` (`/v1/chat/completions`) + `gpt-4o-mini-tts` (`/v1/audio/speech`) + `gpt-4o-mini` with the built-in `web_search` tool (`/v1/responses`, only for `web_answer`; OpenAI bills a per-search fee on top of tokens). NO other paid services. (`gpt-4o-mini-search-preview` is deprecated and returns 404.)
- TTS: `Speech/Speaker.swift`, single entry `Speaker.speak`. OpenAI `gpt-4o-mini-tts` (voice `marin`, tone set by `instructions`), MP3 played with `AVAudioPlayer`. Short replies are cached in `~/Library/Caches/Majoor/tts/` (sha256 of model|voice|instructions|text, max 400 files), so repeats are free and instant. No key / offline / error → best installed macOS voice via `AVSpeechSynthesizer` (Premium > Enhanced > default, no novelty voices). UserDefaults: `ttsEngine` = openai|system, `ttsVoice`. Voice picker: chip in the Recents tab's Voice card header (`VoicePicker` in `Features/VoiceHistory/VoiceHistory.swift`): 13 OpenAI voices (Marin, Cedar first) + "Mac voice" (offline); choosing one calls `Speaker.choose` and plays a cached sample. Debug commands: `tts.engine:`, `tts.voice:`, `tts.choose:<voice|mac>` (same as the picker), `tts.clearcache`.

## Architecture

```
HotkeyMonitor (CGEventTap, Ctrl+Option)
  → AudioRecorder (AVAudioEngine → temp .wav)
  → OpenAIClient.transcribe
  → Brain.process (chat + tools)
  → ToolExecutor (Process: /usr/bin/open ...)
  → Speaker.speak (OpenAI TTS, cached; system voice fallback)
  → AppState.idle
```

`AppState` is an `ObservableObject` enum: `idle / listening / transcribing / thinking / executing / speaking`. The notch's `VoiceWaveform` binds to it (plus `micLevel`, the live mic level while listening). There is no orb — the notch is the only UI.

## Tools

Schemas: `Resources/Tools.json` (strict). Prompt + routing examples: `Resources/SystemPrompt.txt`. Both are read by the app and by `evals/run_eval.py`.

- `open_app(name)`, `open_url(url)`, `open_url_in_app(url, app)`, `search_web(query)` → `https://www.google.com/search?q=...`
- `remember(fact)` → `~/.majoor/memory.json`
- `system_command(command)`: dark mode, mute/unmute, lock; `empty_trash` / `sleep` need a spoken "yes" (`RiskyCommandGate`)
- Notch tools (`Tools/NotchTools.swift`, run on the main actor, call the feature controllers directly so the notch updates):
  `timer(action: start|focus|stop|pause|resume|status, minutes?, label?)`, `keep_awake(on, duration_minutes?, keep_screen_on?)`, `add_todo(text, remind_in_minutes?, remind_at?)` (`remind_at` is spoken text like "tomorrow 9am", parsed with `NSDataDetector`), `add_note(text)`, `media(action: play|pause|play_pause|next|previous|now_playing)`, `meeting(action: info|join)`, `read_clipboard()` (latest unpinned clip; never reads anything that looks like a key or password), `start_prompter(note_query)`, `agent_status()`.

- Text tools (`Tools/TextTools.swift`, on top of `Tools/TextControl.swift`): `edit_selection(instruction)` rewrites the selected text in the current app and pastes it back over the selection (gpt-4o-mini, names from the STT vocabulary list are kept as written); `read_selection()` returns the selection so the model can summarize / explain it aloud; `web_answer(question)` speaks a 1–3 sentence answer from a live web search (`OpenAIClient.webAnswer`, Markdown stripped by `speakable`, source hosts go in the tool summary so they show in Recents). `search_web` is only for "google X" / "search for X".

**Dictation** (⌃⌥⇧, `HotkeyMonitor.Mode.dictation`; ⇧ may be added any time during the hold, ⌘ or a key still cancels): `AppDelegate.runDictation` → transcribe → `TextControl.insert`. Silent on success; the notch shows "Dictating…" / "Typing…" (`AppState.isDictating`) and Recents logs "Typed into <app>".

**TextControl**: reads focus and selection with Accessibility (`kAXFocusedUIElementAttribute`, `kAXSelectedTextAttribute`), falling back to a ⌘C round-trip; never reads secure (password) fields and never types into them. Writes by **paste**: transient pasteboard item + synthetic ⌘V (flags set explicitly so the held ⌃⌥ can't leak in), then the user's clipboard is restored after 250 ms. Setting text through Accessibility is avoided on purpose: Chrome / Electron report success and ignore it. If the focus can't be confirmed as editable, the text is pasted anyway and left on the clipboard. `ClipboardController.setSuspended` keeps these round-trips out of clipboard history.

Speech-to-text guard: on silence the model sometimes returns the vocabulary `prompt` itself; `OpenAIClient.isHintEcho` turns that into an empty transcript ("I didn't catch that"). `open_app` falls back to the closest installed app (`AppCatalog.closestInstalledApp`: same letters ignoring case/spaces → prefix → edit distance ≤ 2) before saying it doesn't know the app.

Every tool returns an honest `ToolResult` summary; the model turns it into the spoken reply. `ToolExecutor.execute` is async. If the model writes a tool call as text instead of calling it, `OpenAIClient.chat` re-asks once and never speaks it. Add an eval case in `evals/cases.json` for every new tool or phrasing (`also_accept` for equally correct routes) and run `python3 evals/run_eval.py`.

Debug (DEBUG builds): `tool:<name> <json args>` runs one tool without the model; `ask:<transcript>` runs model → tools → spoken reply without the mic; `type:<text>` inserts text into the focused app like dictation; `selection` logs what read_selection sees. Results log as `TOOL …` / `ASK …` / `TYPE …` / `SELECTION …`.

Common spoken-name aliases (gmail, vs code, linkedin, …) live in `Tools/AppCatalog.swift`.

## API key

Read at launch by `Core/Config.swift`:

1. `~/.majoor/config.json` → `{ "openai_api_key": "sk-..." }`
2. fallback: `OPENAI_API_KEY` env var

Never hardcode. The config file and `.env*` are gitignored.

## Permissions (must be granted before things work)

- Microphone — `NSMicrophoneUsageDescription` in `Info.plist`.
- Bluetooth (alerts for AirPods / headphones), Downloads folder (download-finished alerts) — `NSBluetoothAlwaysUsageDescription`, `NSDownloadsFolderUsageDescription`. Both are asked so they never block the main thread (see Notch alerts).
- Accessibility — required for `CGEventTap`. **Until granted, the hotkey silently fails.** Re-grant after every clean build because the codesigned identity changes.

App is **not** sandboxed in v1 so `Process` can run `/usr/bin/open` and `/usr/bin/say`. Entitlements: `com.apple.security.app-sandbox = false`.

## CGEvent tap, not AppKit global monitor

Modifier-only shortcuts (Ctrl+Option alone with no letter key) are detected reliably with `CGEvent.tapCreate` listening for `flagsChanged`. AppKit's `NSEvent.addGlobalMonitorForEvents(.flagsChanged)` works but is flakier and requires the same Accessibility permission.

## Notch island

`Notch/NotchPanel.swift` is a borderless, non-activating `NSPanel` (`.nonactivatingPanel`, floating level, `hidesOnDeactivate = false`, `canHide = false`) that follows the display under the cursor. Hosts `NotchView` (SwiftUI): collapsed wings (now playing / voice waveform on the left; timer, recording, keep-awake on the right; empty when idle), expands on hover into Home / Shelf / Recents / Stats / Agents / Notes / Prompter tabs. Home's bottom row (`HomeActionsBar`) holds the app controls (Alerts menu, Recording, Launch at Login, Login Items, Onboarding, Quit) via `Core/AppActions.swift`, plus the theme swatches.

**Themes** (`Core/Theme.swift`): `NotchTheme` = Graphite (default) / Coral / Sky, stored in `@AppStorage("notchTheme")`. A theme only changes accents (selected tab, active chips, listening waveform, onboarding buttons). The island itself is always plain opaque black, collapsed or expanded (no tint, no drop shadow: on a light desktop either one shows as a gray box around the notch), and status colours (recording red, timer-done green, warnings) never follow the theme. Every ⌃⌥ request is logged to `~/.majoor/voice-history.json` (`Features/VoiceHistory/`).

**File shelf** (`Features/Shelf/`): drop files, folders, images, links or text on the notch; they sit in the **Shelf** tab (left, after Home) until they expire.

- **Drop in.** `NotchPanel.trackExternalDrag` rides the hover timer: while the left button is held inside the drop zone (a generous area around the island), the panel is *armed* (accepts mouse events). That never takes a click, because the press already belongs to another app. A change of the shared drag pasteboard's `changeCount` opens the shelf at once (Finder, most apps). Drags that use their own pasteboard (Safari links) open it when the session enters the armed panel. The panel's content view is `NotchDropView` (hosts the SwiftUI view, takes the drop, refuses drops outside the visible island and our own tiles). No click grace for a drop expansion.
- **Ingest order** (`ShelfStore.ingest`): file URLs → file promises (an internet-location promise next to a web URL is kept as a **link**, so Safari links don't become `.webloc` files) → PNG/TIFF data → web URL → text (a bare URL string becomes a link). Text is capped at 100 000 chars.
- **Storage.** Files already on disk somewhere stable are **referenced** by bookmark (no copy, follows renames; plain bookmarks, since the app isn't sandboxed). Only temp files (`/var/folders`, `/tmp`, `~/Library/Caches`, `Containers`, `Group Containers`), file promises and image data are **copied** into `~/Library/Application Support/Majoor/Shelf/files/<id>/`. The index is `Shelf/shelf.json`. Thumbnails (QuickLookThumbnailing, made lazily, NSCache + PNG) and `.txt` copies of text items are in `~/Library/Caches/Majoor/Shelf/`.
- **Bounded cache** (don't repeat Boring Notch's 14 GB shelf): 1 GB hard cap on copied bytes (oldest copies removed first; a single file bigger than the cap is refused), 100 items max, expiry 1 h / **1 day** (default) / 1 week / forever (`shelf.expiry` in UserDefaults; clock menu in the tab). Expiry is one one-shot timer for the next item due; no polling. On launch: expired and vanished originals are dropped, folders in `files/` that no item points at are deleted, orphan thumbnails / text copies are swept, and every copy is re-measured from disk.
- **Drag out** (`ShelfTileNSView`, an AppKit layer over each tile): click selects, ⌘ toggles, ⇧ extends, double-click opens; dragging sends the whole selection as real pasteboard items (`public.file-url` + `public.url` + path / URL + name / string). **Copy only** (`[.copy, .generic]`): a referenced original must never be moved out of its folder. The notch stays open while dragging out or while Quick Look is up.
- **Actions:** right-click menu and the header bar (for the selection): AirDrop (`NSSharingService .sendViaAirDrop`; text goes as a .txt), Share (`NSSharingServicePicker`), Quick Look (`ShelfQuickLook`; `NotchPanel` is the panel controller), Reveal in Finder, Copy, Remove; "AirDrop all" and "Clear" with nothing selected. Keys while the Shelf tab is up: space Quick Look, ⌫ remove, ⌘A, ⌘C, esc clears the selection.
- Collapsed right wing: tray + count badge while the shelf isn't empty (neutral white, not the theme). **Recording mode** hides the contents ("Show anyway" reveals them until recording ends) and clears the selection.
- **Testing:** run a test build under another bundle id (`PRODUCT_BUNDLE_IDENTIFIER=com.majoor.app.shelftest`) so settings stay apart (the shelf folder is shared). Debug commands: `shelf.add:<path>`, `shelf.text:<text>`, `shelf.expiry:<seconds>` (0 = back to the setting), `shelf.age:<seconds>`, `shelf.cap:<bytes>` (0 = 1 GB), `shelf.selectall`, `shelf.quicklook`, `shelf.airdrop`, `shelf.clear`; `state` prints a shelf line. Synthetic CGEvent drags *into* the notch work, but Finder refuses synthetic drags *out* of Majoor (a real drag works), so test drag-out by hand.

## Onboarding and first-run tips

- **Onboarding** (`Onboarding/`, 600×560 window): Welcome → What Majoor does (feature tiles + looping notch sketch, or `OnboardingState.introVideoURL` when set) → Permissions (one live checklist: Microphone, Accessibility; starts the ⌃⌥ tap the moment Accessibility is on via `AppActions.restartHotkeyIfNeeded`, no relaunch) → Voice key (**optional**: numbered how-to, spots a copied `sk-` key on the clipboard, checks it with `GET /v1/models` before saving, "Skip, no voice for now") → Try it (live ticks: notch opened, ⌃⌥ pressed, something on the shelf). No step blocks Continue: only voice needs the key and permissions.
- **No key:** every notch feature works. ⌃⌥ doesn't record; it posts the `setup:openai-key` alert (kind `.setup`, Add key → onboarding at the key step).
- **Tips** (`Features/Tips/NotchTips.swift`): started when onboarding finishes. A hint under the collapsed notch until the first hover, then a one-line strip per tab the first time it's opened (Got it / Hide tips; leaving the tab counts as read) and a dot on unopened tabs. State in UserDefaults `notchTips.*`.
- **Debug:** env `MAJOOR_DEBUG_NO_KEY=1` (act as if no key), `MAJOOR_DEBUG_ONBOARDING=<0-4>` (open onboarding at that step); commands `setup.nokey`, `tips.start`, `tips.hide`. Onboarding reads the real `~/.majoor` (`homeDirectoryForCurrentUser` ignores `HOME`).

## Notch alerts (`Features/NotchAlerts/`)

Live-Activity-style alerts that drop out of the notch. **One center, one view:** `NotchAlertCenter.shared.post(NotchAlert(...))`; nothing else draws a banner under the notch (the agent drop-down is the one exception until it migrates, see below).

- **Model** (`NotchAlert`): `id` (de-dup key: posting an id that's on screen updates it in place with no new sound; one already queued is replaced), `kind` (`NotchAlertKind`: reminder, timer, meeting, bluetooth, charging, lowBattery, download, agent), `priority` (`normal` < `high` < `critical`), SF symbol or `image`, fixed status `tint` (`NotchAlertTint`, never the theme), `eyebrow` / `title` / `subtitle`, `accessory` (`.battery` / `.progress` ring), `countdownTo` (live "0:42", a `TimelineView` that ticks only while shown), `actions` (primary = filled with the tint), `duration` (nil = until handled; paused while hovered), `expiresAt`, `onDismiss` (close / outside click / timeout only; not after an action or `remove(id:)`).
- **Queue:** one alert on screen. Higher priority goes first and pushes a lower one back to the front of the queue; same priority keeps arrival order. Owners withdraw with `remove(id:)`; `perform(action, on:)` runs the handler then removes by id, so a handler may post the next alert itself (the reminder does).
- **Rules:** `critical` (meetings, reminders) ignores outside clicks; everything else is dismissed by a click in another app (NotchPanel's global click monitor). Collapsed, the alert widens the island via `minWidth` and never squeezes the wings; its buttons take clicks directly (NotchPanel's alert branch in `tick`, same as the old reminder banner; no hover-expand while an alert is up). Expanded, it's the one-line `NotchAlertStrip` above the content, never a full card (fixed 720×500 panel). A new alert moves the panel to the pointer's display. Sounds: per kind, off by default except meeting (Hero), reminder and timer (Glass, as before); never in Recording mode. Alerts live in the notch panel, so Recording mode's hide-from-capture covers them.
- **Focus:** no public API (`INFocusStatusCenter` needs the Communication Notifications entitlement). `FocusStatus` reads `~/Library/DoNotDisturb/DB/Assertions.json` on each post, which only works with Full Disk Access; otherwise Focus counts as off. During Focus: `normal` alerts are dropped, `high` show silently, `critical` keep their sound. Scheduled / automatic Focus modes may not appear there.
- **Settings** (`NotchAlertSettings`, the **Alerts** bell chip in the Home bar, `AlertsMenu`): `alerts.meeting.leadMinutes` (0 = off, 1 default, 2, 5), `alerts.<kind>.enabled`, `alerts.<kind>.sound`. Sources register with `NotchAlertSettings.onChange` to start / stop their watchers.
- **Sources** (all event-driven, started by `NotchAlertSources.start()` in AppDelegate):
  - Reminders: `TodosStore.alerting` didSet posts / removes `reminder:<uuid>` (critical, sticky, Snooze 10m / Done, close = dismiss). Same queue and behaviour as before.
  - Timer done: `TimerController.phaseEnded` posts `timer` (6 s). Replaced the green border flash.
  - Meeting (`MeetingAlerts`): one one-shot `Timer` at `start − lead` for `CalendarController.upcoming` (next event not started yet; `next` may be one in progress), re-armed when `upcoming` or the setting changes and on wake. Join uses `CalendarController.join(meeting)`. Critical, stays until handled, gone 5 min after start. The panel is `mainMenu + 3` with `.canJoinAllSpaces, .stationary, .fullScreenAuxiliary`, so it shows over fullscreen apps and every Space; nothing alert-specific was needed.
  - Bluetooth audio (`BluetoothAlerts`): `IOBluetoothDevice.register(forConnectNotifications:)` + per-device disconnect notifications, major class audio only, connects in the first 3 s after registering (already connected) are ignored. Audio devices already connected at registration are watched for disconnect directly (the connect callback doesn't reliably list them), and one alert per connect (a device reports one connect per profile). **IOBluetooth calls back on the main thread for some events and on a CoreBluetooth background queue for others**: hop to the main thread, never `MainActor.assumeIsolated` in the callback (that crashed on a real AirPods Pro connect). The first IOBluetooth call shows the Bluetooth prompt **synchronously on the main thread**, so Majoor only registers when `CBManager.authorization == .allowedAlways`; otherwise the toggle defaults off and turning it on asks via `CBCentralManager` (async prompt). Battery: no public API for AirPods (IOBluetooth only has the hands-free 0–5 indicator, which needs an HFP connection). Majoor reads `BatteryPercent` from the IORegistry entry with the same address (`AppleDeviceManagementHIDEventService`, Apple HID accessories); AirPods usually have none, so they alert without battery. Never shell out to `system_profiler`.
  - Power (`PowerAlerts`): `IOPSNotificationCreateRunLoopSource`. Charger in / out (`power`, with % and time to full; updated in place when the estimate arrives), low battery once per discharge at 20 % and 10 % (`high`). Thresholds already passed at launch don't fire. Nothing on Macs without a battery.
  - Downloads (`DownloadAlerts`): `DispatchSource` vnode watcher on `~/Downloads`, rescan (debounced 0.4 s) and diff names; skips `.crdownload` / `.download` / `.part` / … until renamed, waits for the size to settle, and only alerts for files with `com.apple.quarantine` or `kMDItemWhereFroms` (so moving or saving a file there yourself doesn't). Open / Reveal in Finder, Finder icon, size and source host. The folder is opened off the main thread because the first access shows the Downloads prompt, which blocks the calling thread.
- **Agents can adopt it later** (Features/AgentAlerts is untouched here): post `NotchAlert(id: "agent:<request id>", kind: .agent, priority: .high, actions: Allow / Deny, duration: nil, onDismiss: …)` from `AgentAlertsController` when a request arrives, and `remove(id:)` when it settles (PostToolUse, Stop, hook gone). Two gaps first: the alert view has no text field (deny reason, typed answers) or multi-choice list, so add a custom content slot to `NotchAlert` (e.g. `detail: AnyView?`), and Return / Esc would need a hook in NotchPanel's key monitor for `kind == .agent`. Then drop `AgentRequestBanner` / `AgentRequestStrip` and the agent branch in `NotchPanel.tick`.
- **Debug:** `alerts.test:meeting|airpods|airpods-battery|airpods-off|charging|unplugged|lowbattery|lowbattery10|download|timer|reminder|queue`, `alerts.dismiss`, `alerts.outside` (outside click), `alerts.action:<index>`, `alerts.focus:on|off|auto`, `alerts.lead:<minutes>`, `alerts.enable:<kind>=on|off`, `alerts.sound:<kind>=on|off`; `state` prints an `alerts` line (current, queue, Focus, upcoming meeting, battery). `alerts.test:reminder` fires your first open to-do's reminder (adds one if there are none). A test build under another bundle id has none of the real app's permissions (Calendar, Bluetooth, Downloads) and asks for each.

## Agents tab (Claude Code / Codex)

`Features/AgentAlerts/`: live view of coding-agent sessions. The **Agents** tab (right of the notch, before Notes) lists every session grouped by project: **Working** (blue), **Needs you** / **Has a question** (amber), **Done** (green, with the first line of the agent's last reply), **Idle**. The collapsed right wing shows **Needs you** / **Done** badges (bounces + optional sound when one newly needs you); Home has an Agents card under the next meeting (fills the left column beside Keep Awake: needs you first, then working, then done; header opens the tab). Status colours never follow the theme.

- Connect (chips in the tab) writes Majoor's hooks into `~/.claude/settings.json` (SessionStart, UserPromptSubmit, PreToolUse[AskUserQuestion], PermissionRequest, PostToolUse, Notification, Stop, SessionEnd) and `~/.codex/hooks.json` (same minus Notification and AskUserQuestion; Codex has no Notification hook), always merging with the user's own hooks and saving `<file>.majoor-backup` first. On launch, an older install is upgraded in place: missing hooks or old timeouts → hooks rewritten; script without `# majoor-agent-hook v<AgentHookInstaller.scriptVersion>` → script rewritten (bump `scriptVersion` whenever the script changes). Disconnect removes only commands containing `/.majoor/bin/agent-hook` (and restores the user's statusLine if the usage meter was on). Never touch Codex's `notify` key.
- **Transport** (`AgentBridge.swift`): hooks run `~/.majoor/bin/agent-hook <claude|codex> <event>`, which sends one JSON line `{"v","source","event","app","host","pid","payload"}` to the Unix socket `~/.majoor/agent.sock` (0600, peer uid checked) with `/usr/bin/nc -U`, and prints whatever Majoor writes back. No socket → exit 0 at once, no output. Always exits 0. `app` = `__CFBundleIdentifier`, `host` = `CLAUDE_CODE_HOST_SESSION_ID` (the Claude desktop app's `local_…` id, undocumented). PostToolUse payloads are cut down to session, cwd and tool name. Files dropped in `~/.majoor/agent-events/` are still read (tests). `$MAJOOR_DIR` overrides `~/.majoor` for both the app and the script (run a test build against a scratch folder).
- **Answer from the notch** (Claude Code, on by default, toggle in the tab): only a Claude `permission` event keeps its connection open (`nc -w AgentHookInstaller.answerWait`, 3600 s; hook timeout +30). Unattended runs (`CLAUDE_CODE_SESSION_ATTENDED=0`: `claude -p`, SDK scripts; undocumented, verified: terminal = `cli`/1, `-p` = `sdk-cli`/0, Claude app = 1) wait only `unattendedWait` (30 s, countdown chip on the card), because nothing else can answer them and a script must not stall for an hour. Majoor writes the `PermissionRequest` decision and closes: allow (+ `updatedPermissions` for Always allow: Claude's own `permission_suggestions` addRules/addDirectories, else `{addRules, rules:[{toolName, ruleContent?}], behavior: allow, destination: session}`; Bash uses the exact command, MCP tools omit `ruleContent`), deny (+ `message` = the typed reason), or for `AskUserQuestion` allow + `updatedInput` = original input + `answers` {question text: label(s) joined ", " or typed text}. Close without writing = no decision.
- **Why waiting costs nothing** (verified on Claude Code 2.1.333 with a pty test): Claude's own dialog renders ~0.1 s before the PermissionRequest hook even starts, and answering it in the terminal applies at once while the hook is still blocked. The docs say the same for SDK hosts (the Claude app). Majoor then settles the card when: PostToolUse for that tool arrives (answered in Claude), UserPromptSubmit / Stop / SessionEnd for the session, the hook PID is gone (checked every 1 s; covers SIGKILL / timeouts; the script traps TERM/INT/HUP and kills its nc), the user disconnects or turns the setting off, or Majoor quits. Known gap: a *deny* in the terminal sends no event, so that card lingers until the session's next prompt / stop. On an older Claude Code that waited for the hook before showing its dialog, the notch would be the only prompt until answered (or `answerWait`): turn the setting off there.
- **UI**: the oldest non-quiet request drops down under the collapsed notch (`AgentRequestBanner`; clicks only, the notch band still hover-expands); on other expanded tabs it's a one-line strip (`AgentRequestStrip`: Allow / Deny, or Answer → Agents tab); the Agents tab shows every request inline (`AgentRequestCard`). Never stack a full card on top of expanded content: the panel is a fixed 720×500 box and `NotchPanel` sets `NSHostingView.sizingOptions = []` because content taller than the box made AppKit abort in an Update Constraints loop (crash found in testing). Return = Allow, Esc = Deny, but only once the panel is key (you clicked into it): the panel never takes focus by itself, so a Return meant for another app can't approve anything. Allow green / Deny red / ask amber are fixed status colours.
- **Quiet when looking**: if the session's app (`app` bundle id) is frontmost when a request / Done arrives, no badge, sound or drop-down (request still answerable in the tab). Activating that app later quiets its drop-downs and turns Done into Idle.
- **Usage meter** (`AgentUsage.swift`): Codex = latest `rate_limits` line in the newest `~/.codex/sessions/YYYY/MM/DD/rollout-*.jsonl` (`primary`/`secondary`, `used_percent`, `window_minutes` 300 = 5h / 10080 = Week, `resets_at`). Claude Code = statusline JSON `rate_limits.five_hour|seven_day.{used_percentage,resets_at}` (Pro/Max only, after the first reply). Opt-in: sets `statusLine.command` to `agent-hook claude statusline`, which forwards the JSON (fire-and-forget) and runs the user's saved command (`~/.majoor/claude-statusline`, original object in `claude-statusline.json`). Never read Keychain tokens or call private endpoints.
- Open: a Claude desktop session opens exactly via `claude://code/continue?session=local_…` (undocumented route found in the Claude app; validated against `^local_[A-Za-z0-9-]{1,64}$`); anything else activates the app the agent runs in.
- `PermissionRequest` is instant; the desktop app's `Notification/permission_prompt` only fires ~6 s later, so it's ignored while a permission is already shown. `idle_prompt` is ignored (Stop covers it).
- Sessions clear on SessionEnd, after 1 h idle, or 30 min quiet while "working" (never while a request is open). Done turns Idle when you switch to that app.
- Measured (Debug build, M5 Pro): answer sent → hook exits with the decision ≈ 6 ms; debug command → answer sent ≈ 1–1.5 ms; Majoor quit → waiting hook released ≈ 12 ms; terminal answer → card cleared and hook released ≈ 0.1 s (PostToolUse); statusline pass-through overhead ≈ 14 ms.
- Testing: run a test build with `MAJOOR_DIR=~/.majoor-test MAJOOR_AGENT_HOME=<scratch home>` (and a different `PRODUCT_BUNDLE_IDENTIFIER`) so it never touches the real `~/.majoor`, `~/.claude` or `~/.codex`; or set `AgentHookInstaller.home` to a scratch folder, or run `claude --setting-sources project,local --settings <scratch.json>` with the same hook commands (add `MAJOOR_DIR=<scratch>` in front of the command to target a test build). Don't run the installer against the real `~/.claude` / `~/.codex`. Debug commands: `agents.answermode:on|off`, `agents.answer:allow|always|deny|deny=<reason>|answer=<text>` (oldest request), `agents.usagemeter:on|off`, `agents.toggle:claude|codex`, `agents.usage` (logs the meters). Launch test builds by absolute path and find them with `pgrep -f` on the *same* path; other sessions' builds share the notch and the debug notification name. `claude -p` denies prompts nobody answers but still runs PermissionRequest hooks, so it can test allow/deny; questions need an interactive session (drive it with `expect`).

## Releasing

Bump **both** `MARKETING_VERSION` and `CURRENT_PROJECT_VERSION` in `project.yml` (Sparkle compares the build number, so it must go up every release), write release notes to a Markdown file, then:

    scripts/release.sh notes.md                       # build + package into dist/
    scripts/release.sh notes.md --publish "vX.Y.Z — Title"   # …and create the GitHub release

The script builds Release universal, packages `dist/Majoor-vX.Y.Z.dmg` (styled install window via `scripts/dmg/make_dmg.sh`: art in `design/dmg/`, redraw with `python3 -I scripts/dmg/make_background.py`; first run asks to let Terminal control Finder) + `.zip`, signs the zip and writes `dist/appcast.xml` with Sparkle's `generate_appcast`, and (with `--publish`) attaches all three to a GitHub release on the current commit (push it first). The site's download button prefers the `.dmg` asset of the latest release.

## In-app updates (Sparkle)

`Core/Updater.swift` wraps Sparkle 2 (SPM package in `project.yml`). Info.plist: `SUFeedURL` = `releases/latest/download/appcast.xml` (so every release **must** attach `appcast.xml`), `SUPublicEDKey`, daily checks, `SUAutomaticallyUpdate` (download quietly, install on quit). When an update is downloaded the Home bar shows **Update now** (installs + relaunches); clicking the version label checks manually.

- The EdDSA **private key** lives only in the release Mac's login Keychain (account `majoor`). Never commit it. Back it up with `generate_keys --account majoor -x <file>` (tools in `build/release/SourcePackages/artifacts/sparkle/Sparkle/bin/`). Losing it means existing installs can't verify new updates.
- Sparkle also requires the update to be signed with the same Apple team (`27WFRH77ZP`).
- Testing: `MAJOOR_FEED_URL=http://localhost:8765/appcast.xml` overrides the feed; serve a higher-build zip + appcast generated with `--download-url-prefix http://localhost:8765/`.

## Failure modes — always return to idle

- No speech → say "I didn't catch that"
- Whisper empty/error → say "Couldn't hear you"
- OpenAI error/timeout → say "Something went wrong"
- Unknown app → say "I don't know that app"

Never crash on the unhappy path. Log via `Core/Logger.swift`.

## Build flow

```
brew install xcodegen
xcodegen
open Majoor.xcodeproj
# ⌘R
```

## Future (NOT v1)

Screenshots, screen reading, mouse control, calendar, email, Slack, GitHub, terminal exec, file ops, workflows, local SQLite memory, Cloudflare Worker proxy.
