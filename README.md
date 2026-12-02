<p align="center">
  <img src="Majoor/Assets.xcassets/AppIcon.appiconset/icon_256.png" width="96" height="96" alt="Majoor app icon">
</p>

<h1 align="center">Majoor</h1>

<p align="center"><b>Your MacBook's notch, put to work.</b><br>
Music, a file shelf, timers, notes, a teleprompter, meeting and AirPods alerts, Claude Code and Codex approvals, and a push-to-talk voice assistant, all in the notch.<br>
Free, open source (MIT), native Swift. macOS 14+.</p>

<p align="center">
  <a href="https://github.com/Vivek-Chaudhari30/majoor/releases/latest"><img src="docs/images/download-macos.svg" width="248" height="60" alt="Download Majoor for macOS"></a>
</p>

<p align="center">
  <a href="https://majoor.vercel.app">🌐 Website</a>
  &nbsp;·&nbsp;
  <a href="#install">Install guide</a>
  &nbsp;·&nbsp;
  <a href="#use-it">How to use</a>
</p>

<p align="center">
  <a href="https://github.com/Vivek-Chaudhari30/majoor/releases/latest"><img src="https://img.shields.io/github/v/release/Vivek-Chaudhari30/majoor?label=release" alt="Latest release"></a>
  <a href="https://github.com/Vivek-Chaudhari30/majoor/stargazers"><img src="https://img.shields.io/github/stars/Vivek-Chaudhari30/majoor?style=flat" alt="GitHub stars"></a>
  <img src="https://img.shields.io/badge/macOS-14%2B-black" alt="macOS 14+">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT license"></a>
</p>

<p align="center">
  <img src="docs/images/demo.gif" width="880" alt="Majoor on a Mac desktop: Claude Code is waiting for permission in Terminal; hovering the notch opens Home, Shelf, Assistant and Stats, the Agents tab allows the request and Terminal continues the build, then holding Control + Option asks Majoor to play the next song">
</p>

<p align="center"><i>If Majoor saves you a click, a ⭐ helps other people find it. It's a one-person project.</i></p>

<p align="center"><sub>Coming from Boring Notch? Majoor also has now playing, a file shelf with AirDrop and your next meeting, and adds clipboard history, notes and to-dos, timers, a teleprompter and Claude Code / Codex approvals. <a href="https://majoor.vercel.app/compare">Full comparison →</a></sub></p>

- **No account, no tracking.** The notch features need no API key and never send anything off your Mac. Only voice uses your own OpenAI key.
- **One app for the whole notch.** Now playing, file shelf, clipboard, notes and to-dos, timer, teleprompter, system stats and alerts, with your coding agents in the same place.
- **Claude Code and Codex built in.** See every session (working, needs you, done), allow or deny Claude Code's permission prompts from the notch, answer its questions, and watch your 5-hour and weekly limits.
- **Voice that does things.** Hold Ctrl+Option and speak to open apps, set timers, control music or ask a question; add Shift to dictate into any text field; select text and say "make this more formal".
- **Updates itself.** New versions download quietly and install when you quit (or click **Update now** on Home).

Majoor lives as a small pill under your notch. Hover it and it expands into **Home**, **Shelf**, **Assistant** (voice and clipboard history side by side, settings behind the gear) and **Stats** on the left, and **Agents**, **Notes** (with your to-dos) and **Prompter** (teleprompter + recording mode) on the right, following whichever display your cursor is on. Hold Ctrl+Option (or the shortcut you chose) and speak, and it transcribes what you said, picks the right action (or just talks back), and opens what you asked for, answers your question, or remembers what you told it.

## The notch island

<p align="center">
  <img src="docs/images/pill.png" width="420" alt="Closed notch: now playing, an agent that needs you, and the optional CPU / RAM readout">
</p>

<table>
  <tr>
    <td width="50%"><img src="docs/images/home.png" alt="Home tab: now playing, next meeting with Join, an agent that needs you, timer, Keep Awake, and the Recording / Launch at login / Onboarding bar with theme swatches"><br><sub><b>Home</b>: music, next meeting, agents, timer, Keep Awake</sub></td>
    <td width="50%"><img src="docs/images/shelf.png" alt="Shelf tab: five dropped files, images, a link and text, with AirDrop all"><br><sub><b>Shelf</b>: drop anything on the notch, drag it back out later</sub></td>
  </tr>
  <tr>
    <td><img src="docs/images/agents.png" alt="Agents tab: Claude Code needs you with Allow / Deny, Codex working, Claude Code done, 5-hour and weekly usage meters"><br><sub><b>Agents</b>: Claude Code and Codex sessions, approvals, usage limits</sub></td>
    <td><img src="docs/images/stats.png" alt="Stats tab: live CPU, memory, GPU, network, disk and battery"><br><sub><b>Stats</b>: CPU, memory, GPU, network, disk, battery</sub></td>
  </tr>
  <tr>
    <td><img src="docs/images/notes.png" alt="Notes tab: to-dos with reminders beside a notes scratchpad"><br><sub><b>Notes</b>: to-dos with reminders, plus a scratchpad</sub></td>
    <td><img src="docs/images/prompter.png" alt="Prompter tab: a script with a stage direction, Start prompter and Recording mode"><br><sub><b>Prompter</b>: teleprompter under the camera, recording mode</sub></td>
  </tr>
</table>

<sub>Shots from the interactive demo on <a href="https://majoor.vercel.app">majoor.vercel.app</a>, which mirrors the app's layout at its real sizes. Hover the notch there to try it.</sub>

| Feature | What it does |
|---|---|
| **Now playing** | Spotify and Apple Music: artwork, seekable progress, play / pause / next / previous. |
| **Keep awake** | IOKit power assertions with durations, keep-screen-on, and stay-awake-while-an-app-runs. **Stay awake with lid closed** (asks for your admin password once) keeps the Mac running with the lid shut; normal lid sleep comes back when Keep Awake stops, Majoor quits, or the battery drops to 10%. |
| **File shelf** | Drag files, folders, images, links or text onto the notch and they wait in the **Shelf** tab: thumbnails, names and sizes. Drag them back out into Finder, Mail, Slack or a browser (select several with ⌘-click), or AirDrop, share, Quick Look (space), reveal, copy or remove them. Files you already have are only referenced, not copied; only temporary drops are stored, under a 1 GB cap. Items expire after 1 day by default (1 hour / 1 week / forever). A count badge shows on the closed notch, and the contents hide in Recording mode. |
| **Dictation** | Hold **Ctrl+Option+Shift** (your shortcut + Shift) and speak: your words are typed wherever the cursor is, in any app. Your clipboard is put back afterwards, and nothing is ever typed into a password field. |
| **Edit or explain selected text** | Select text anywhere and say "make this more formal", "fix the grammar", "translate this to Spanish" (replaced in place) or "summarize this", "what does this mean" (answered aloud). |
| **Spoken web answers** | "What's the weather in Boston?", "who won the race last night?": Majoor searches the web and says the answer instead of opening a Google tab ("google X" still opens a search). |
| **Voice history** | Every push-to-talk request: what you said, what Majoor did, what it replied. Stored locally in `~/.majoor/voice-history.json`. Left half of the **Assistant** tab, with the voice picker in its header. |
| **Clipboard history** | Right half of the **Assistant** tab, beside Voice. Last 30 clips, pinning, click to paste back into the previous app. Skips password-manager and concealed copies. |
| **Assistant settings** | The gear in the Voice card's header (**Done** goes back): pick the push-to-talk shortcut (⌃⌥, ⌃⇧, ⌥⌘, ⌃⌘, Right ⌥, Right ⌘, fn, or **Record…** any modifier-only chord), **Test shortcut** (a light while it's held, nothing is sent), a warning if HeyClicky is installed (it also uses ⌃⌥); reply engine (OpenAI / Mac), voice, spoken replies on/off (off = replies show on the notch), your OpenAI key (where it's stored, last 4 characters, Add / Change / Remove); clear voice history, clipboard history or the voice cache. |
| **To-do & reminders** | A to-do list beside your notes: tick items off, double-click to rename, and pick **Remind me in** 15m / 30m / 1h / 2h / 4h / tomorrow 9 AM from the 🔔. When it's due, an alert drops out of the notch with **Done** and **Snooze 10m**, plus a macOS notification. Stored in `~/.majoor/todos.json`. |
| **Quick notes** | Searchable scratchpad stored in `~/.majoor/notes.json`. Hover a note and press ▶ to play it in the teleprompter. |
| **Timer & Pomodoro** | Countdowns and focus cycles with a chime and a "Time's up" alert under the notch. |
| **Next meeting** | Next Calendar event with a one-click **Join** button. |
| **Notch alerts** | Live-Activity-style alerts that drop out of the notch, one at a time (the rest wait in line): **meeting starting** 1 / 2 / 5 minutes before, with **Join** (also over fullscreen apps); **AirPods / Bluetooth headphones** connected or disconnected; **charger** in or out with battery % and time to full; **low battery** at 20 % and 10 %; **download finished** with **Open** and **Reveal in Finder**. Turn each one on or off, pick sounds (only the meeting alert chimes by default) and the meeting lead time from the **Alerts** chip on Home. Silent in Recording mode and hidden from screen sharing; during Focus only meetings, reminders and low battery show (Focus is detected only with Full Disk Access). Click anywhere else to dismiss, except meetings and reminders. |
| **System stats** | A **Stats** tab with live CPU (total, per core, core types), memory used with App / Wired / Compressed split and the same pressure warning Activity Monitor uses, GPU utilization, network up / down, disk space and read / write speed, and battery charge, health and cycles. An **Always show CPU and RAM** switch puts a small readout on the closed notch. Sampling only runs while the tab is open or the switch is on. |
| **Teleprompter** | Play any note as scrolling text right under the camera. 3-2-1 countdown, speed / size / font controls, jump back, restart, keyboard shortcuts, music controls in the strip. Text in `[brackets]` is a stage direction (orange italics). Optional **voice pacing** scrolls only while you talk, using an on-device mic level check — nothing is sent anywhere. Start it from the Prompter tab, or with the ▶ on any note. |
| **Coding agents** | An **Agents** tab for Claude Code and Codex sessions: working, needs you, done. Claude Code permission prompts and questions drop down from the notch: **Allow** (⏎), **Always allow**, **Deny** (esc) with an optional reason, or pick an answer / type your own. Claude's own prompt stays up at the same time, so you can answer in either place. 5-hour and weekly **usage limits** with reset countdowns. No alerts for the session whose app is already in front. Details below. |
| **Recording mode** | The **Recording mode** button in the Prompter tab (or **Recording** on Home). It doesn't record anything itself: it gets Majoor out of the way while you record in QuickTime, OBS, Loom or Zoom. It hides the notch from screen sharing and recordings, shows the loaded script, puts a take timer on the pill (**↺** starts a new take and rewinds the script), and shows Majoor's replies on the pill instead of speaking them. |

| **Onboarding & tips** | A short first-launch window: what Majoor does, Microphone and Accessibility in one live checklist, an optional OpenAI key (it spots a copied `sk-` key and checks it before saving, or **Skip, no voice for now**), then a "try it" step. Afterwards, one-line tips show the first time you open each tab. Reopen it any time from **Onboarding** on Home. |
| **Automatic updates** | Majoor checks daily, downloads new versions quietly and installs them when you quit. **Update now** appears on Home when one is ready; click the version label to check by hand. |
| **Themes** | Graphite (default), Coral or Sky accents from the swatches on Home. The island itself stays plain black. |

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
"How are my agents doing?"      → "1 working, 1 needs you in majoor."
"My name is Vivek."             → Remembered. Survives reboots.
"What's my name?"               → "Vivek."
"Thanks Majoor."                → "Anytime."
"What's the weather in Boston?" → Spoken answer from a live web search
[text selected] "Make this more formal." → Selection rewritten in place
[text selected] "Summarize this."        → Summary read aloud
[hold ⌃⌥⇧] "See you at three."  → Typed into the focused field
```

---

## What's inside

| Layer | Tech | Notes |
|---|---|---|
| **Hotkey** | `CGEventTap` on a modifier-only chord (Ctrl+Option by default) | Push-to-talk on ⌃⌥, ⌃⇧, ⌥⌘, ⌃⌘, Right ⌥, Right ⌘, fn or a recorded chord; another key during the hold cancels it |
| **STT** | OpenAI `gpt-4o-mini-transcribe` | Whisper prompt biasing for app/brand names, language pinned to `en` |
| **Brain** | OpenAI `gpt-4o-mini`, agent loop | `tool_choice: "auto"`, `strict: true`, `temperature: 0`, bounded at 3 iterations |
| **Tools** | `open_app` · `open_url` · `open_url_in_app` · `search_web` · `system_command` · `remember` · notch tools (`timer` · `keep_awake` · `add_todo` · `add_note` · `media` · `meeting` · `read_clipboard` · `start_prompter` · `agent_status`) · text tools (`edit_selection` · `read_selection` · `web_answer`) | Compound `open_url_in_app` preserves "X in Y" intent. `remember` writes to persistent memory. Notch tools drive Majoor's own features, so the notch updates as if you'd clicked. Text tools read the selection with Accessibility and write back by paste (never into password fields). |
| **Web answers** | OpenAI `gpt-4o-mini` with the built-in `web_search` tool (`/v1/responses`) | Only for `web_answer`; 1–3 spoken sentences, source sites listed in the Voice history |
| **Dictation** | Push-to-talk chord + ⇧ | Transcribe, then paste into the focused field; your clipboard is restored afterwards, no model call |
| **TTS** | OpenAI `gpt-4o-mini-tts` (voice Marin), cached on disk | Natural voice; repeated replies are free and instant. Pick from 13 voices in the Assistant tab. No key or offline → the best installed macOS voice |
| **Memory** | 6-turn in-memory buffer + `~/.majoor/memory.json` | Same-session multi-turn AND across-session user facts |
| **UI** | Native SwiftUI + AppKit, `NSPanel` | Notch island that expands on hover, follows the active display; Graphite, Coral or Sky theme |
| **Updates** | Sparkle 2 | EdDSA-signed appcast attached to every GitHub release; quiet download, install on quit |

Everything is grounded in a researched plan: see **[`MASTER_PLAN.md`](MASTER_PLAN.md)** for architecture decisions, latency budget, and what's deliberately NOT built. Quick architecture context in **[`CLAUDE.md`](CLAUDE.md)**.

---

## Install

1. **Download** `Majoor-vX.Y.Z.dmg` from the **[latest release](https://github.com/Vivek-Chaudhari30/majoor/releases/latest)** (or hit **Download for macOS** on [majoor.vercel.app](https://majoor.vercel.app)), open it and drag **Majoor** onto **Applications**.

   <img src="site/public/install/1-drag-to-applications.png" width="420" alt="Drag Majoor onto Applications">

2. **Open Majoor.** macOS says *“Majoor” Not Opened*, because the app isn't notarized by Apple yet. Click **Done** (not Move to Trash).

   <img src="site/public/install/2-not-opened-click-done.png" width="240" alt="“Majoor” Not Opened dialog, click Done">

3. Open **System Settings → Privacy & Security**, scroll down to **Security** and click **Open Anyway** next to *“Majoor” was blocked*.

   <img src="site/public/install/3-privacy-security-open-anyway.png" width="420" alt="Privacy & Security, click Open Anyway">

4. Click **Open Anyway** again and confirm with your password or Touch ID. ⚠️ The blue button there is *Move to Trash*, so pick the grey **Open Anyway**.

   <img src="site/public/install/4-confirm-open-anyway.png" width="240" alt="Open “Majoor”? dialog, click Open Anyway">

That's a one-time step. After it, Majoor opens normally and updates itself.

Terminal alternative: `xattr -dr com.apple.quarantine /Applications/Majoor.app`, then open Majoor. On macOS 14 Sonoma, right-click `Majoor.app` → **Open** also works.

Full guide with troubleshooting: [majoor.vercel.app/docs/install](https://majoor.vercel.app/docs/install)

### First launch

Onboarding takes about a minute, and no step blocks **Continue**:

1. **Permissions.** One live checklist for **Microphone** (voice) and **Accessibility** (the push-to-talk shortcut). Push-to-talk starts the moment Accessibility is on, no relaunch. Music controls ask for **Automation** (Spotify / Music) and Next meeting asks for **Calendar** the first time you use them.
2. **OpenAI key (optional, voice only).** **No OpenAI key? No problem.** Every notch feature works without one: click **Skip, no voice for now**. To add one, copy your `sk-…` key and onboarding spots it on the clipboard, checks it and saves it to your login **Keychain** (never a plain file). You can add, change or remove it later from the notch → **Assistant** → gear → **Replies** → **OpenAI key**.
3. **Try it.** Hover the notch, hold the shortcut, drop something on the shelf; each one ticks off as you do it.

<details>
<summary>Setting the key by hand</summary>

Write it once to `~/.majoor/config.json`; Majoor moves it into the Keychain at the next launch and deletes the file. The `OPENAI_API_KEY` environment variable also works.

```bash
mkdir -p ~/.majoor
cat > ~/.majoor/config.json <<'EOF'
{ "openai_api_key": "sk-..." }
EOF
chmod 600 ~/.majoor/config.json
```
</details>

## Use it

| To… | Do this |
|---|---|
| **Open the notch** | Move the pointer onto the notch. It expands into the tabs; move away and it closes. It follows whichever display your pointer is on. |
| **Talk to Majoor** | Hold **Ctrl + Option**, speak, release. "Open gmail.com in Safari", "wake me in 20", "skip this song", "what's the weather in Boston?" |
| **Dictate** | Hold **Ctrl + Option + Shift**, speak, release. The words are typed into the text field you're in. |
| **Edit selected text** | Select text in any app, hold **Ctrl + Option** and say "make this more formal", "fix the grammar" or "summarize this". |
| **Change the shortcut** | Notch → **Assistant** → gear → **Push to talk**: pick a preset or **Record…** your own, then **Test shortcut**. |
| **Keep files handy** | Drag files, images, links or text onto the notch. They wait in **Shelf**; drag them back out, AirDrop or Quick Look (space) them. |
| **Approve Claude Code** | **Agents** tab → click **Claude Code** / **Codex** to connect. Permission prompts then drop out of the notch: **Allow** (⏎), **Always allow** or **Deny** (esc). See [Claude Code & Codex](#claude-code--codex). |
| **Set a timer or stay awake** | **Home** → Timer (5m … 60m, Pomodoro) or Keep Awake (15m … ∞, keep screen on, lid closed). Or just say it. |
| **Record a video** | **Prompter** → **Start prompter** (or ▶ on any note) for a teleprompter under the camera; **Recording mode** hides Majoor from screen sharing and recordings. |
| **Pick alerts** | **Home** → **Alerts** chip: meetings, AirPods, charger, low battery, downloads, each with or without sound. |
| **Start at login, change theme** | **Home** bar: **Launch at login**, and the Graphite / Coral / Sky swatches. |
| **Get updates** | Automatic. When one is downloaded, **Update now** shows on Home; click the version label to check by hand. |

## Build from source

```bash
brew install xcodegen
git clone https://github.com/Vivek-Chaudhari30/majoor.git
cd majoor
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

- Eval harness (`evals/run_eval.py`, 74 labelled cases: 39 for the notch tools, 9 for selection and web answers, the rest for apps, URLs, chitchat and routing) on `gpt-4o-mini` with `tool_choice="auto"`, `strict: true`. The 64 cases before the text tools passed **64/64** in three runs (temperature 0 and 0.2). "Open Gmail" may route to `open_app` or `open_url`; both end at Gmail (`AppCatalog` redirects), so the case accepts either.
- Tested on MacBook Air M2 (notched), macOS 14+ (Sonoma+).

## Permissions

- **Microphone** — to record audio while the hotkey is held.
- **Accessibility** — for the `CGEventTap` global hotkey. Without it the push-to-talk shortcut does nothing; Assistant → Settings shows a warning and a button to the Accessibility pane, and push-to-talk starts within a few seconds of granting it.
- **Automation (Apple Events)** — to read and control Spotify / Music for Now playing.
- **Calendar** — to show your next meeting.
- **Admin password** (once) — only if you turn on *Stay awake with lid closed*.

Microphone and Accessibility are TCC-tracked by code signing identity. Stable personal team → permissions persist across rebuilds.

## Privacy

- Audio is uploaded once to OpenAI's transcription endpoint and not retained on disk after the request.
- Transcripts + chat history are sent to OpenAI for routing. OpenAI's API policy is "do not train on your data by default."
- Selected text is sent to OpenAI only when you ask Majoor to edit or explain it; web answers send your question to OpenAI's web search. Dictation sends only the audio.
- The persistent memory file `~/.majoor/memory.json` is **owner-only** (`chmod 600`) and never leaves your machine.
- The API key lives in your macOS login Keychain. Majoor reads it silently; any other program gets a macOS prompt instead of the key. It's never in source.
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
│   ├── OpenAIClient+Text.swift ← selection rewrites + web answers (/v1/responses)
│   └── Tools.swift            ← bundle-loaded tool schemas + SystemPrompt loader
├── Audio/
│   └── AudioRecorder.swift    ← AVAudioRecorder with VAD threshold
├── Core/
│   ├── AppActions.swift       ← Home bar actions (Recording, Launch at login, Onboarding, Quit)
│   ├── AppState.swift         ← @MainActor observable phase enum
│   ├── Config.swift           ← API key: Keychain → env var → legacy config.json (migrated into the Keychain)
│   ├── DebugCommands.swift    ← DEBUG-only test command channel (compiled out of Release)
│   ├── Log.swift              ← os.Logger wrapper
│   ├── MemoryStore.swift      ← persistent facts (~/.majoor/memory.json)
│   ├── Theme.swift            ← Graphite / Coral / Sky accents
│   └── Updater.swift          ← Sparkle 2 in-app updates
├── Features/
│   ├── AgentAlerts/AgentAlerts.swift  ← Claude Code / Codex sessions, requests, answers
│   ├── AgentAlerts/AgentBridge.swift  ← ~/.majoor/agent.sock server the hooks talk to
│   ├── AgentAlerts/AgentHookInstaller.swift ← hooks, hook script, statusline usage meter
│   ├── AgentAlerts/AgentRequestCard.swift   ← Allow / Deny / question card + notch drop-down
│   ├── AgentAlerts/AgentUsage.swift   ← 5-hour / weekly limits (statusline JSON, Codex logs)
│   ├── AgentAlerts/AgentAlertsView.swift    ← Agents tab, Home card, wing badge
│   ├── Calendar/NextMeeting.swift     ← next event + Join button (EventKit)
│   ├── Clipboard/Clipboard.swift      ← clipboard history, pinning, paste-back
│   ├── Assistant/AssistantTab.swift   ← Assistant tab: Voice + Clipboard side by side, Settings behind the gear
│   ├── VoiceHistory/VoiceHistory.swift ← log of every push-to-talk request + voice picker
│   ├── KeepAwake/KeepAwake.swift      ← IOKit power assertions
│   ├── KeepAwake/LidSleep.swift       ← lid-closed mode (pmset disablesleep, auto-restore)
│   ├── NotchAlerts/                   ← alert center + meeting, Bluetooth, power, download sources
│   ├── Notes/Notes.swift              ← scratchpad (~/.majoor/notes.json)
│   ├── Notes/Todos.swift              ← to-dos + reminders (~/.majoor/todos.json)
│   ├── NowPlaying/NowPlaying.swift    ← Spotify / Music via AppleScript
│   ├── Prompter/Prompter.swift        ← teleprompter + on-device voice pacing
│   ├── Recording/RecordingMode.swift  ← hide-from-capture, take timer, silent replies
│   ├── Shelf/                         ← file shelf: store, bounded cache, thumbnails, drag in / out
│   ├── SystemStats/SystemStats.swift  ← CPU / memory / GPU / network / disk / battery sampler
│   ├── SystemStats/SystemStatsView.swift ← Stats tab + closed-notch CPU / RAM readout
│   ├── Timer/NotchTimer.swift         ← timer + Pomodoro
│   └── Tips/NotchTips.swift           ← first-run hints per tab
├── Notch/
│   ├── NotchPanel.swift       ← borderless non-activating NSPanel, follows the active display
│   ├── NotchState.swift       ← hover/expanded state + tabs
│   ├── NotchView.swift        ← the island: pill, Home / Shelf / Assistant / Stats and Agents / Notes / Prompter
│   ├── HomeActionsBar.swift   ← Home tab row: Alerts, Recording, Launch at login, Login Items, Onboarding, Quit, themes
│   └── VoiceWaveform.swift    ← voice-state bars in the notch (live mic level while listening)
├── Onboarding/                ← first-launch window: intro, permissions, optional API key, try it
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
    ├── ToolExecutor.swift     ← dispatches each tool to /usr/bin/open, osascript, NotchTools or TextTools
    ├── NotchTools.swift       ← voice tools that drive the notch features (main actor)
    ├── TextControl.swift      ← read focus / selection (Accessibility), write by paste
    └── TextTools.swift        ← edit_selection, read_selection, web_answer

evals/                         ← Python harness (reads SystemPrompt.txt + Tools.json directly)
MASTER_PLAN.md                 ← researched architecture + UX direction
FEATURES.md                    ← tiered roadmap of upcoming tools
ROADMAP.md                     ← earlier planning doc (superseded by MASTER_PLAN)
docs/images/                   ← README demo GIF and screenshots (from the site's notch demo)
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

## Contributing

Bug reports, ideas and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for how to build and test, and [SECURITY.md](SECURITY.md) to report a security problem privately. Release history is in [CHANGELOG.md](CHANGELOG.md).

## License

MIT. See [LICENSE](LICENSE).
