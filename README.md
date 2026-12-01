<h1 align="center">Majoor</h1>

<p align="center"><b>Your MacBook's notch, put to work.</b><br>
Music, a file shelf, timers, notes, a teleprompter, meeting and AirPods alerts, Claude Code and Codex approvals, and a push-to-talk voice assistant, all in the notch.<br>
Free, open source (MIT), native Swift. macOS 14+.</p>

<p align="center">
  <a href="https://github.com/Vivek-Chaudhari30/my_majoor/releases/latest"><b>⬇️ Download for macOS</b></a>
  &nbsp;·&nbsp;
  <a href="https://majoor.vercel.app">🌐 Website</a>
  &nbsp;·&nbsp;
  <a href="#install">Install guide</a>
</p>

<p align="center">
  <a href="https://github.com/Vivek-Chaudhari30/my_majoor/releases/latest"><img src="https://img.shields.io/github/v/release/Vivek-Chaudhari30/my_majoor?label=release" alt="Latest release"></a>
  <a href="https://github.com/Vivek-Chaudhari30/my_majoor/stargazers"><img src="https://img.shields.io/github/stars/Vivek-Chaudhari30/my_majoor?style=flat" alt="GitHub stars"></a>
  <img src="https://img.shields.io/badge/macOS-14%2B-black" alt="macOS 14+">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT license"></a>
</p>

<p align="center">
  <img src="docs/images/demo.gif" width="720" alt="Majoor demo: the notch expands into Home with music, a meeting and Keep Awake, a voice command sets a timer, a Claude Code permission prompt is approved from the notch, and an AirPods alert drops out">
</p>

- **No account, no tracking.** The notch features need no API key and never send anything off your Mac. Only voice uses your own OpenAI key.
- **One app for the whole notch.** Now playing, file shelf, clipboard, notes and to-dos, timer, teleprompter, system stats and alerts, with your coding agents in the same place.
- **Claude Code and Codex built in.** See every session (working, needs you, done), allow or deny Claude Code's permission prompts from the notch, answer its questions, and watch your 5-hour and weekly limits.

<p align="center"><i>If Majoor saves you a click, a ⭐ helps other people find it. It's a one-person project.</i></p>

Majoor lives as a small pill under your notch. Hover it and it expands into **Home**, **Shelf**, **Assistant** (voice and clipboard history, settings) and **Stats** on the left, and **Agents**, **Notes** (with your to-dos) and **Prompter** (teleprompter + recording mode) on the right, following whichever display your cursor is on. Hold Ctrl+Option (or the shortcut you chose) and speak, and it transcribes what you said, picks the right action (or just talks back), and opens what you asked for, answers your question, or remembers what you told it.

## The notch island

<p align="center">
  <img src="docs/images/home.png" width="660" alt="Home tab: now playing, next meeting, timer and Keep Awake">
</p>
<p align="center">
  <img src="docs/images/stats.png" width="660" alt="Stats tab: live CPU, memory, GPU, network, disk and battery">
</p>
<p align="center">
  <img src="docs/images/prompter.png" width="660" alt="Prompter tab: scripts, speed, size, font, voice pacing and recording mode">
</p>

**Closed notch** with the optional CPU / RAM readout, and the header while **recording mode** is on:

<p align="center">
  <img src="docs/images/pill.png" width="454" alt="Closed notch showing now playing and CPU / RAM">
  <br><br>
  <img src="docs/images/recording.png" width="660" alt="Header with recording mode on: Take 1 timer and new-take button">
</p>


| Feature | What it does |
|---|---|
| **Now playing** | Spotify and Apple Music: artwork, seekable progress, play / pause / next / previous. |
| **Keep awake** | IOKit power assertions with durations, keep-screen-on, and stay-awake-while-an-app-runs. **Stay awake with lid closed** (asks for your admin password once) keeps the Mac running with the lid shut; normal lid sleep comes back when Keep Awake stops, Majoor quits, or the battery drops to 10%. |
| **File shelf** | Drag files, folders, images, links or text onto the notch and they wait in the **Shelf** tab: thumbnails, names and sizes. Drag them back out into Finder, Mail, Slack or a browser (select several with ⌘-click), or AirDrop, share, Quick Look (space), reveal, copy or remove them. Files you already have are only referenced, not copied; only temporary drops are stored, under a 1 GB cap. Items expire after 1 day by default (1 hour / 1 week / forever). A count badge shows on the closed notch, and the contents hide in Recording mode. |
| **Dictation** | Hold **Ctrl+Option+Shift** (your shortcut + Shift) and speak: your words are typed wherever the cursor is, in any app. Your clipboard is put back afterwards, and nothing is ever typed into a password field. |
| **Edit or explain selected text** | Select text anywhere and say "make this more formal", "fix the grammar", "translate this to Spanish" (replaced in place) or "summarize this", "what does this mean" (answered aloud). |
| **Spoken web answers** | "What's the weather in Boston?", "who won the race last night?": Majoor searches the web and says the answer instead of opening a Google tab ("google X" still opens a search). |
| **Voice history** | Every push-to-talk request: what you said, what Majoor did, what it replied. Stored locally in `~/.majoor/voice-history.json`. **Assistant** tab → Voice. |
| **Clipboard history** | **Assistant** tab → Clipboard. Last 30 clips, pinning, click to paste back into the previous app. Skips password-manager and concealed copies. |
| **Assistant settings** | **Assistant** tab → Settings: pick the push-to-talk shortcut (⌃⌥, ⌃⇧, ⌥⌘, ⌃⌘, Right ⌥, Right ⌘, fn, or **Record…** any modifier-only chord), **Test shortcut** (a light while it's held, nothing is sent), a warning if HeyClicky is installed (it also uses ⌃⌥); reply engine (OpenAI / Mac), voice, spoken replies on/off (off = replies show on the notch); clear voice history, clipboard history or the voice cache. |
| **To-do & reminders** | A to-do list beside your notes: tick items off, double-click to rename, and pick **Remind me in** 15m / 30m / 1h / 2h / 4h / tomorrow 9 AM from the 🔔. When it's due, an alert drops out of the notch with **Done** and **Snooze 10m**, plus a macOS notification. Stored in `~/.majoor/todos.json`. |
| **Quick notes** | Searchable scratchpad stored in `~/.majoor/notes.json`. Hover a note and press ▶ to play it in the teleprompter. |
| **Timer & Pomodoro** | Countdowns and focus cycles with a chime and a "Time's up" alert under the notch. |
| **Next meeting** | Next Calendar event with a one-click **Join** button. |
| **Notch alerts** | Live-Activity-style alerts that drop out of the notch, one at a time (the rest wait in line): **meeting starting** 1 / 2 / 5 minutes before, with **Join** (also over fullscreen apps); **AirPods / Bluetooth headphones** connected or disconnected; **charger** in or out with battery % and time to full; **low battery** at 20 % and 10 %; **download finished** with **Open** and **Reveal in Finder**. Turn each one on or off, pick sounds (only the meeting alert chimes by default) and the meeting lead time from the **Alerts** chip on Home. Silent in Recording mode and hidden from screen sharing; during Focus only meetings, reminders and low battery show (Focus is detected only with Full Disk Access). Click anywhere else to dismiss, except meetings and reminders. |
| **System stats** | A **Stats** tab with live CPU (total, per core, core types), memory used with App / Wired / Compressed split and the same pressure warning Activity Monitor uses, GPU utilization, network up / down, disk space and read / write speed, and battery charge, health and cycles. An **Always show CPU and RAM** switch puts a small readout on the closed notch. Sampling only runs while the tab is open or the switch is on. |
| **Teleprompter** | Play any note as scrolling text right under the camera. 3-2-1 countdown, speed / size / font controls, jump back, restart, keyboard shortcuts, music controls in the strip. Text in `[brackets]` is a stage direction (orange italics). Optional **voice pacing** scrolls only while you talk, using an on-device mic level check — nothing is sent anywhere. Start it from the Prompter tab, or with the ▶ on any note. |
| **Coding agents** | An **Agents** tab for Claude Code and Codex sessions: working, needs you, done. Claude Code permission prompts and questions drop down from the notch: **Allow** (⏎), **Always allow**, **Deny** (esc) with an optional reason, or pick an answer / type your own. Claude's own prompt stays up at the same time, so you can answer in either place. 5-hour and weekly **usage limits** with reset countdowns. No alerts for the session whose app is already in front. Details below. |
| **Recording mode** | The **Record** button in the Prompter tab . It doesn't record anything itself: it gets Majoor out of the way while you record in QuickTime, OBS, Loom or Zoom. It hides the notch from screen sharing and recordings, shows the loaded script, puts a take timer on the pill (**↺** starts a new take and rewinds the script), and shows Majoor's replies on the pill instead of speaking them. |

None of the notch features need an API key or send data off your Mac.

### Claude Code & Codex

Open the **Agents** tab and click **Claude Code** / **Codex** (twice, to confirm). Majoor adds its hooks to `~/.claude/settings.json` / `~/.codex/hooks.json`, next to yours, and saves a `.majoor-backup` first. **Disconnect** removes only Majoor's entries.

- **Answer from the notch** (on by default, Claude Code). A permission prompt or `AskUserQuestion` drops down under the notch. Click once into it and **Return** allows, **Esc** denies. **Always allow** adds the rule Claude itself suggests (for example `Bash(npm test:*)` for this project), or allows that tool for the rest of the session. **Reason…** sends Claude a note with the denial.
- **No waiting.** Hooks talk to Majoor over a local Unix socket (`~/.majoor/agent.sock`, owner-only). A click reaches Claude in about 6 ms. Claude's own prompt is on screen the whole time; answering it there clears the card. If Majoor isn't running, the hook exits at once. `claude -p` runs (nothing else can answer them) wait at most 30 s for the notch, with a countdown.
- **Usage limits.** Codex limits are read from `~/.codex/sessions`. For Claude Code, click **Show Claude Code usage limits**: Majoor sets a statusline that hands it the 5-hour / weekly numbers and then runs your own statusline unchanged (Pro/Max plans; appears after the first reply). No Keychain access, no extra network calls.
- **Quiet when you're looking.** If the agent's app (terminal, editor, Claude app) is frontmost, there's no badge, sound or drop-down; switching to it hides the drop-down too.

## Voice

```
"Open gmail.com in Safari."     → Safari opens Gmail
"What does API stand for?"      → "Application Programming Interface."
"Mute the volume."              → Volume muted
"Wake me in 20."                → 20-minute timer on the notch
"Remind me to call mom in half an hour." → To-do with a reminder
"Keep my Mac awake for 2 hours." → Keep Awake on
"Skip this song."               → Next track in Spotify / Apple Music
"What's my next meeting?"       → "Design review, in 40 minutes."
"How are my agents doing?"      → "1 working, 1 needs you in my_majoor."
"My name is Vivek."             → Remembered. Survives reboots.
"What's my name?"               → "Vivek."
"Thanks Majoor."                → "Anytime."
```

---

## What's inside

| Layer | Tech | Notes |
|---|---|---|
| **Hotkey** | `CGEventTap` on a modifier-only chord (Ctrl+Option by default) | Push-to-talk on ⌃⌥, ⌃⇧, ⌥⌘, ⌃⌘, Right ⌥, Right ⌘, fn or a recorded chord; another key during the hold cancels it |
| **STT** | OpenAI `gpt-4o-mini-transcribe` | Whisper prompt biasing for app/brand names, language pinned to `en` |
| **Brain** | OpenAI `gpt-4o-mini`, agent loop | `tool_choice: "auto"`, `strict: true`, `temperature: 0`, bounded at 3 iterations |
| **Tools** | `open_app` · `open_url` · `open_url_in_app` · `search_web` · `system_command` · `remember` · notch tools (`timer` · `keep_awake` · `add_todo` · `add_note` · `media` · `meeting` · `read_clipboard` · `start_prompter` · `agent_status`) | Compound `open_url_in_app` preserves "X in Y" intent. `remember` writes to persistent memory. Notch tools drive Majoor's own features, so the notch updates as if you'd clicked. |
| **TTS** | OpenAI `gpt-4o-mini-tts` (voice Marin), cached on disk | Natural voice; repeated replies are free and instant. Pick from 13 voices in the Assistant tab. No key or offline → the best installed macOS voice |
| **Memory** | 6-turn in-memory buffer + `~/.majoor/memory.json` | Same-session multi-turn AND across-session user facts |
| **UI** | Native SwiftUI + AppKit, `NSPanel` | Notch island that expands on hover, follows the active display; Graphite, Coral or Sky theme |

Everything is grounded in a researched plan: see **[`MASTER_PLAN.md`](MASTER_PLAN.md)** for architecture decisions, latency budget, and what's deliberately NOT built. Quick architecture context in **[`CLAUDE.md`](CLAUDE.md)**.

---

## Install

1. Download the **`.dmg`** from the **[latest release](https://github.com/Vivek-Chaudhari30/my_majoor/releases/latest)** (or the `.zip` if you prefer), or hit **Download for macOS** on [majoor.vercel.app](https://majoor.vercel.app).
2. Open the DMG → drag `Majoor.app` onto the **Applications** shortcut.
3. **First launch:** Majoor isn't notarized yet, so macOS blocks the first open. Open it once, then go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway** (on macOS 14 Sonoma, right-click `Majoor.app` → **Open** also works). macOS remembers this, and updates install without asking again.
4. The onboarding window walks you through **Microphone** and **Accessibility**. Music controls ask for **Automation** (Spotify / Music) and Next meeting asks for **Calendar** the first time you use them.
5. Configure your OpenAI key (only needed for voice) — onboarding does this for you, or by hand:
   ```bash
   mkdir -p ~/.majoor
   cat > ~/.majoor/config.json <<'EOF'
   { "openai_api_key": "sk-..." }
   EOF
   chmod 600 ~/.majoor/config.json
   ```
6. Hold **Ctrl + Option**, speak, release. To use another shortcut, open the notch → **Assistant** → **Settings**.

The notch's Home tab offers **Launch at Login**, so Majoor starts with your Mac, and a theme picker (Graphite, Coral, Sky).

## Build from source

```bash
brew install xcodegen
git clone https://github.com/Vivek-Chaudhari30/my_majoor.git
cd my_majoor
xcodegen                                  # generates Majoor.xcodeproj
open Majoor.xcodeproj                     # ⌘R in Xcode (sets up signing the first time)
```

After signing with your own personal Apple ID (Xcode → Settings → Accounts → +), set the team in **Signing & Capabilities** for the Majoor target. The first build pops the Mic + Accessibility permission prompts.

---

## Voice capabilities

- **Chitchat** that doesn't open a Google tab.
  ("Thanks Majoor" → spoken reply, no tab.)
- **Factual answers** from model knowledge, no browser detour.
  ("What does API stand for" → answered aloud.)
- **Compound app+URL commands** with both halves preserved.
  ("Open gmail.com in Safari" → Safari, specifically.)
- **Persistent memory** in `~/.majoor/memory.json`.
  ("Remember I prefer Safari" → recalled forever.)
- **Same-session multi-turn**: a 6-turn ring buffer rides along.
- **System commands**: dark mode toggle, mute/unmute, empty trash, sleep, lock.
- **Control the notch by voice**: timers and Pomodoro focus ("wake me in 20", "focus for 50 minutes", "stop the timer"), Keep Awake ("keep my Mac awake for 2 hours", "keep the screen on"), to-dos with reminders ("remind me tomorrow at 9 to send the report"), quick notes ("take a note…"), music ("pause", "skip this song", "what song is this"), your next meeting ("what's my next meeting", "join my call"), the clipboard ("what did I just copy"; pinned clips and anything that looks like a password or key are never read aloud), the teleprompter ("start the prompter with my demo script") and coding agents ("is Claude done?"). Every tool reports honestly what it did; in Recording mode the reply shows on the pill instead of being spoken.
- **Launch at Login** via `SMAppService.mainApp`.

## Tested limits

- Eval harness (`evals/run_eval.py`, 64 labelled cases incl. 39 for the notch tools): **64/64 (100%)** on `gpt-4o-mini` with `tool_choice="auto"`, `strict: true`, in three runs (temperature 0 and 0.2). "Open Gmail" may route to `open_app` or `open_url`; both end at Gmail (`AppCatalog` redirects), so the case accepts either.
- Tested on MacBook Air M2 (notched), macOS 14+ (Sonoma+).

## Permissions

- **Microphone** — to record audio while the hotkey is held.
- **Accessibility** — for the `CGEventTap` global hotkey. Without it the push-to-talk shortcut does nothing; Assistant → Settings shows a warning and a button to the Accessibility pane, and push-to-talk starts within a few seconds of granting it.
- **Automation (Apple Events)** — to read and control Spotify / Music for Now playing.
- **Calendar** — to show your next meeting.
- **Admin password** (once) — only if you turn on *Stay awake with lid closed*.

Both are TCC-tracked by code signing identity. Stable personal team → permissions persist across rebuilds.

## Privacy

- Audio is uploaded once to OpenAI's transcription endpoint and not retained on disk after the request.
- Transcripts + chat history are sent to OpenAI for routing. OpenAI's API policy is "do not train on your data by default."
- The persistent memory file `~/.majoor/memory.json` is **owner-only** (`chmod 600`) and never leaves your machine.
- API key lives in `~/.majoor/config.json` (also `0600`), never in source, gitignored.
- Notes (`~/.majoor/notes.json`), clipboard history, calendar data, system stats and teleprompter voice pacing stay on your Mac.

## Cost

At light personal use (~30 utterances/day): **roughly $0.05–$0.15 per day**. STT is the largest line item. Spoken replies use `gpt-4o-mini-tts`; short replies are cached, so repeats cost nothing. Choose **Mac voice** in the voice picker for free, offline speech.

---

## Project structure

```
Majoor/
├── AppDelegate.swift          ← hotkey wiring, pipeline orchestration, memory buffer
├── MajoorApp.swift            ← @main entrypoint
├── AI/
│   ├── OpenAIClient.swift     ← transcribe() + agent-loop chat()
│   └── Tools.swift            ← bundle-loaded tool schemas + SystemPrompt loader
├── Audio/
│   └── AudioRecorder.swift    ← AVAudioRecorder with VAD threshold
├── Core/
│   ├── AppState.swift         ← @MainActor observable phase enum
│   ├── Config.swift           ← API key resolution (file → env)
│   ├── DebugCommands.swift    ← DEBUG-only test command channel (compiled out of Release)
│   ├── Log.swift              ← os.Logger wrapper
│   └── MemoryStore.swift      ← persistent facts (~/.majoor/memory.json)
├── Features/
│   ├── AgentAlerts/AgentAlerts.swift  ← Claude Code / Codex sessions, requests, answers
│   ├── AgentAlerts/AgentBridge.swift  ← ~/.majoor/agent.sock server the hooks talk to
│   ├── AgentAlerts/AgentHookInstaller.swift ← hooks, hook script, statusline usage meter
│   ├── AgentAlerts/AgentRequestCard.swift   ← Allow / Deny / question card + notch drop-down
│   ├── AgentAlerts/AgentUsage.swift   ← 5-hour / weekly limits (statusline JSON, Codex logs)
│   ├── AgentAlerts/AgentAlertsView.swift    ← Agents tab, Home card, wing badge
│   ├── Calendar/NextMeeting.swift     ← next event + Join button (EventKit)
│   ├── Clipboard/Clipboard.swift      ← clipboard history, pinning, paste-back
│   ├── Assistant/AssistantTab.swift   ← Assistant tab: Voice / Clipboard / Settings
│   ├── VoiceHistory/VoiceHistory.swift ← log of every push-to-talk request + voice picker
│   ├── KeepAwake/KeepAwake.swift      ← IOKit power assertions
│   ├── KeepAwake/LidSleep.swift       ← lid-closed mode (pmset disablesleep, auto-restore)
│   ├── Notes/Notes.swift              ← scratchpad (~/.majoor/notes.json)
│   ├── Notes/Todos.swift              ← to-dos + reminders (~/.majoor/todos.json)
│   ├── NowPlaying/NowPlaying.swift    ← Spotify / Music via AppleScript
│   ├── Prompter/Prompter.swift        ← teleprompter + on-device voice pacing
│   ├── Recording/RecordingMode.swift  ← hide-from-capture, take timer, silent replies
│   ├── SystemStats/SystemStats.swift  ← CPU / memory / GPU / network / disk / battery sampler
│   ├── SystemStats/SystemStatsView.swift ← Stats tab + closed-notch CPU / RAM readout
│   └── Timer/NotchTimer.swift         ← timer + Pomodoro
├── Notch/
│   ├── NotchPanel.swift       ← borderless non-activating NSPanel, follows the active display
│   ├── NotchState.swift       ← hover/expanded state + tabs
│   ├── NotchView.swift        ← the island: pill, Home / Shelf / Assistant / Stats and Agents / Notes / Prompter
│   ├── HomeActionsBar.swift   ← Home tab row: Recording, Launch at login, Login Items, Onboarding, Quit
│   └── VoiceWaveform.swift    ← voice-state bars in the notch (live mic level while listening)
├── Onboarding/                ← first-launch window: permissions + API key
├── Hotkey/
│   ├── HotkeyMonitor.swift    ← CGEventTap (flagsChanged) for the push-to-talk chord, test / record modes
│   └── PushToTalkShortcut.swift ← chord model, presets, validation, conflicts (HeyClicky, 🌐)
├── Resources/
│   ├── SystemPrompt.txt       ← single source of truth: shared with Python eval harness
│   └── Tools.json             ← single source of truth: same
├── Speech/
│   └── Speaker.swift          ← OpenAI TTS (cached) with a Mac-voice fallback, spoken-replies switch
└── Tools/
    ├── AppCatalog.swift       ← spoken-name → canonical-app / canonical-URL aliases
    ├── ToolExecutor.swift     ← dispatches each tool to /usr/bin/open, osascript or NotchTools
    └── NotchTools.swift       ← voice tools that drive the notch features (main actor)

evals/                         ← Python harness (reads SystemPrompt.txt + Tools.json directly)
MASTER_PLAN.md                 ← researched architecture + UX direction
FEATURES.md                    ← tiered roadmap of upcoming tools
ROADMAP.md                     ← earlier planning doc (superseded by MASTER_PLAN)
docs/images/                   ← README screenshots
site/                          ← majoor.vercel.app (Next.js), download button points at the latest release
CLAUDE.md                      ← quick context for future Claude sessions
project.yml                    ← xcodegen source-of-truth for the .xcodeproj
```

## Future ideas (not in v1)

These are deliberately deferred — see [`MASTER_PLAN.md` §11](MASTER_PLAN.md) for why:

- Wake-word always-listening
- On-device Whisper (`whisper.cpp`)
- OpenAI Realtime API for full-duplex voice
- Multi-agent orchestration
- Paid TTS providers (ElevenLabs etc.)

What might get built later (see [`FEATURES.md`](FEATURES.md)): screenshot + OCR, browser bookmark recall via memory, calendar / email / GitHub integrations.

---

## License

MIT. See [LICENSE](LICENSE).
