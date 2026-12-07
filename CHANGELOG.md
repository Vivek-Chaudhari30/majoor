# Changelog

Every release, newest first. Full notes, downloads and checksums are on the [releases page](https://github.com/Vivek-Chaudhari30/majoor/releases). Majoor 1.5.0 and later update themselves.

## [1.9.1] — 2026-12-07: CPU and RAM no longer hide under the camera

- **Notch fix:** with CPU / RAM shown on the closed notch and nothing playing, the readout slid under the camera. The island now keeps the camera gap centred, whatever is on either side.
- The CPU / RAM readout keeps a fixed width, so the island no longer jumps as the numbers change.
- Agents tab: says when Codex hasn't turned on Majoor's hooks yet (run `codex`, type `/hooks`), instead of looking connected and showing nothing.

## [1.9.0] — 2026-12-05: Redesigned notch and more voice control

- **Redesigned notch:** a sliding tab bar that fits all seven tabs, consistent cards, switches and empty states everywhere, a timer with presets, Pomodoro and a progress ring, voice history shown as a conversation and clipboard rows with app icons.
- **Control your Mac by voice:** volume, brightness, Wi-Fi, dark mode, quit or hide apps, screenshots and lock. Emptying the Trash and sleep still ask for a spoken "yes".
- **Apple Shortcuts by voice:** "run my Morning shortcut" runs it and reads out what it returns.
- **Find files:** "find my resume PDF" searches Spotlight, then opens, reveals or puts the file on the Shelf.
- **Faster replies:** simple actions answer without a second model call.
- Your OpenAI key lives in `~/.majoor/config.json` again (no more Keychain password prompts). A key saved by 1.8.0 is moved back automatically.

## [1.8.0] — 2026-12-02: Keychain key and side-by-side Assistant

- Voice requests and clipboard history side by side in the Assistant tab; settings behind the gear.
- Notch menus close with the island; the Prompter is readable in light mode.

## [1.7.0] — 2026-12-02: Dictation, notch alerts and no key needed

- **Dictation:** hold ⌃⌥⇧ and speak to type into any text field. Voice can also rewrite or read out selected text ("make this shorter", "summarize this") and answer questions from a live web search.
- **Notch alerts:** meeting starting (with Join), AirPods and headphones connecting or disconnecting, charger in or out, low battery, finished downloads. Each can be turned on or off, with or without sound, from the new Alerts menu on Home. Focus is respected.
- **Assistant tab:** voice requests, clipboard history and settings in one tab. Pick an OpenAI voice or the Mac voice, turn spoken replies on or off, clear history or the voice cache.
- **Choose your push-to-talk shortcut:** presets (⌃⇧, ⌥⌘, Right ⌥, Right ⌘, fn…) or record your own, and test it in Settings.
- **No API key needed to start:** every notch feature works without one. New welcome flow and first-run tips.
- Fixes: plain black island on light wallpapers; crash when the Mac voice was stopped mid-sentence; crash when AirPods connected; launch never waits on the Bluetooth or Downloads prompt.

## [1.6.0] — 2026-12-01: File shelf and instant agent approvals

- **File shelf:** drop files, images, links or text on the notch and drag them back out later. Quick Look (space), remove (⌫), ⌘A / ⌘C, one-click AirDrop.
- **Approve coding agents from the notch:** Claude Code permission requests and questions appear instantly. Allow or deny (Return / Esc) or type an answer. 5-hour and weekly usage meters for Claude Code and Codex.
- **Voice runs the notch:** timers, Keep Awake, to-dos, notes, music, joining your next meeting, reading the clipboard, the teleprompter and agent status.
- Fixes: Apple Music radio in Now Playing; progress bar no longer jumps back after seeking; a rare layout crash; old reminder notifications cleared on launch.

## [1.5.2] — 2026-12-01: Natural voice

- Replies use OpenAI's `gpt-4o-mini-tts` voice. Frequent short replies are cached, so they play instantly and cost nothing again.
- No internet, no key or an error falls back to the best installed Mac voice.
- The new icon shows everywhere, including the welcome screen and link previews.

## [1.5.1] — 2026-12-01: New icon

- New **Eclipse** app icon and matching website favicon. No feature changes.

## [1.5.0] — 2026-11-30: Automatic updates

- Majoor checks daily, downloads updates quietly and verifies their signature. **Update now** on Home installs and relaunches; otherwise it installs on quit.
- Click the version label on Home to check by hand.

## [1.4.0] — 2026-11-30: Notch themes

- Graphite, Coral or Sky accents.
- Notch-only: the menu-bar icon is gone; app controls live in the Home tab.
- A live voice waveform in the notch replaces the orb.
- History tab with recent voice requests next to clipboard history.
- Also since 1.3.0: to-dos with reminders, a Stats tab, Keep Awake with the lid closed.

## [1.3.0] — 2026-11-29: Notch island

- The pill becomes a notch island with Home, Clipboard, Notes and Prompter tabs, following the display under the cursor.
- Now playing, Keep Awake, clipboard history, quick notes, timer and Pomodoro, next meeting with Join, an under-camera teleprompter and Recording mode.
- Ships as a DMG.

## [1.2.0] — 2026-06-08: Orb and onboarding fix

- The notch orb is drawn like the app icon.
- Fix: the onboarding key step could leave Continue disabled; it's now a single Save & Continue.

## [1.1.0] — 2026-06-08: Onboarding

- Guided first-launch window: microphone, Accessibility, OpenAI key and a "try it" step. Reopen it from the menu.

## [1.0.1] — 2026-06-07: App icon

- First app icon. No functional changes.

## [1.0.0] — 2026-06-07: Majoor goes conversational

- Agent loop with `tool_choice: "auto"` and strict tools: replies in plain text or acts.
- `open_url_in_app` keeps "X in Y" requests intact. Speech-to-text moved to `gpt-4o-mini-transcribe`.
- Notch pill UI, a 6-turn in-session memory and persistent memory in `~/.majoor/memory.json`.
- Lock added to system commands; Launch at Login.

[1.9.0]: https://github.com/Vivek-Chaudhari30/majoor/releases/tag/v1.9.0
[1.8.0]: https://github.com/Vivek-Chaudhari30/majoor/releases/tag/v1.8.0
[1.7.0]: https://github.com/Vivek-Chaudhari30/majoor/releases/tag/v1.7.0
[1.6.0]: https://github.com/Vivek-Chaudhari30/majoor/releases/tag/v1.6.0
[1.5.2]: https://github.com/Vivek-Chaudhari30/majoor/releases/tag/v1.5.2
[1.5.1]: https://github.com/Vivek-Chaudhari30/majoor/releases/tag/v1.5.1
[1.5.0]: https://github.com/Vivek-Chaudhari30/majoor/releases/tag/v1.5.0
[1.4.0]: https://github.com/Vivek-Chaudhari30/majoor/releases/tag/v1.4.0
[1.3.0]: https://github.com/Vivek-Chaudhari30/majoor/releases/tag/v1.3.0
[1.2.0]: https://github.com/Vivek-Chaudhari30/majoor/releases/tag/v1.2.0
[1.1.0]: https://github.com/Vivek-Chaudhari30/majoor/releases/tag/v1.1.0
[1.0.1]: https://github.com/Vivek-Chaudhari30/majoor/releases/tag/v1.0.1
[1.0.0]: https://github.com/Vivek-Chaudhari30/majoor/releases/tag/v1.0.0
