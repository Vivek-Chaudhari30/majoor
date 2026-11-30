# Majoor — Context for Claude

Notch-island utilities + voice-first macOS assistant. The notch (`Notch/`) hosts Now playing, Keep awake, History (voice requests + clipboard), Notes, Timer, Next meeting, Teleprompter and Recording mode (`Features/`). Voice loop:

    Hold Ctrl+Option → record audio → Whisper (STT) → gpt-4o-mini tool call → execute (open app / URL) → say reply → idle

## Stack

- Swift + SwiftUI + AppKit, macOS 14+
- Notch-only app: no menu-bar icon, no dock icon (`LSUIElement = YES`). All controls live in the notch.
- xcodegen-managed Xcode project. `project.yml` is the source of truth — never hand-edit `Majoor.xcodeproj`. Re-run `xcodegen` after structural changes.
- OpenAI: Whisper (`/v1/audio/transcriptions`) + `gpt-4o-mini` (`/v1/chat/completions`). NO other paid services.
- TTS: `/usr/bin/say` via `Process` for v1. Single swappable function in `Speech/Speaker.swift`.

## Architecture

```
HotkeyMonitor (CGEventTap, Ctrl+Option)
  → AudioRecorder (AVAudioEngine → temp .wav)
  → OpenAIClient.transcribe
  → Brain.process (chat + tools)
  → ToolExecutor (Process: /usr/bin/open ...)
  → Speaker.speak
  → AppState.idle
```

`AppState` is an `ObservableObject` enum: `idle / listening / transcribing / thinking / executing / speaking`. The notch's `VoiceWaveform` binds to it (plus `micLevel`, the live mic level while listening). There is no orb — the notch is the only UI.

## Tools (v1 only)

- `open_app(app_name: String)`
- `open_url(url: String)`
- `search_web(query: String)` → `https://www.google.com/search?q=...`

Common spoken-name aliases (gmail, vs code, linkedin, …) live in `Tools/AppCatalog.swift`.

## API key

Read at launch by `Core/Config.swift`:

1. `~/.majoor/config.json` → `{ "openai_api_key": "sk-..." }`
2. fallback: `OPENAI_API_KEY` env var

Never hardcode. The config file and `.env*` are gitignored.

## Permissions (must be granted before things work)

- Microphone — `NSMicrophoneUsageDescription` in `Info.plist`.
- Accessibility — required for `CGEventTap`. **Until granted, the hotkey silently fails.** Re-grant after every clean build because the codesigned identity changes.

App is **not** sandboxed in v1 so `Process` can run `/usr/bin/open` and `/usr/bin/say`. Entitlements: `com.apple.security.app-sandbox = false`.

## CGEvent tap, not AppKit global monitor

Modifier-only shortcuts (Ctrl+Option alone with no letter key) are detected reliably with `CGEvent.tapCreate` listening for `flagsChanged`. AppKit's `NSEvent.addGlobalMonitorForEvents(.flagsChanged)` works but is flakier and requires the same Accessibility permission.

## Notch island

`Notch/NotchPanel.swift` is a borderless, non-activating `NSPanel` (`.nonactivatingPanel`, floating level, `hidesOnDeactivate = false`, `canHide = false`) that follows the display under the cursor. Hosts `NotchView` (SwiftUI): collapsed wings (now playing / voice waveform on the left; timer, recording, keep-awake on the right; empty when idle), expands on hover into Home / History / Stats / Notes / Prompter tabs. Home's bottom row (`HomeActionsBar`) holds the app controls (Recording, Launch at Login, Login Items, Onboarding, Quit) via `Core/AppActions.swift`, plus the theme swatches.

**Themes** (`Core/Theme.swift`): `NotchTheme` = Graphite (default) / Coral / Sky, stored in `@AppStorage("notchTheme")`. A theme only changes accents (selected tab, active chips, listening waveform, onboarding buttons) and a faint tint on the expanded panel. The collapsed notch always stays opaque black, and status colours (recording red, timer-done green, warnings) never follow the theme. Every ⌃⌥ request is logged to `~/.majoor/voice-history.json` (`Features/VoiceHistory/`).

## Releasing

Bump `MARKETING_VERSION` in `project.yml`, `xcodegen`, build Release universal (`ARCHS="arm64 x86_64"`), package `dist/Majoor-vX.Y.Z.dmg` + `.zip`, attach both to a GitHub release. The site's download button prefers the `.dmg` asset of the latest release.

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

Screenshots, screen reading, mouse control, calendar, email, Slack, GitHub, terminal exec, file ops, workflows, local SQLite memory, OpenAI TTS, Cloudflare Worker proxy.
