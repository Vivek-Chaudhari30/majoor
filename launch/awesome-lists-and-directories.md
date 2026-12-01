# Awesome lists, Homebrew and directories

Each list has its own format and rules. Read its CONTRIBUTING.md before opening the PR and copy the style of the entries around yours. Nothing here has been submitted.

## One-line descriptions to reuse

- **Short:** `Notch app for macOS: now playing, file shelf, timers, notes, teleprompter, alerts and Claude Code approvals.`
- **Dev tools angle:** `Shows Claude Code and Codex sessions in the MacBook notch and lets you allow or deny permission prompts from there.`
- **Open-source Mac angle:** `Free, MIT-licensed notch island in Swift / SwiftUI with a file shelf, alerts, teleprompter and push-to-talk voice.`

## Pull requests to open

### serhii-londar/open-source-mac-os-apps
Their CONTRIBUTING says: edit **`applications.json`** (the README is generated from it), keep alphabetical order, one app per PR. Requirements: a recent commit, an English README, a license, and it builds with current Xcode. No star minimum. Copy an existing entry's fields; the description:
```
Notch app for macOS with now playing, a file shelf, timers, notes, a teleprompter, alerts and Claude Code approvals.
```
Categories: productivity, menubar. Language: swift. PR title: `Add Majoor`

### jaywcjlove/awesome-mac
Section: Utilities → Menu Bar Tools (look for a notch subsection). Mark it open source and free with their icons, e.g.
```
* [Majoor](https://majoor.vercel.app) - Notch island with music, file shelf, alerts and Claude Code approvals. [![Open-Source Software][OSS Icon]](https://github.com/Vivek-Chaudhari30/my_majoor) ![Freeware][Freeware Icon]
```

### hesreallyhim/awesome-claude-code
**Best fit of all.** Submit through the repo's **web issue form** only (not a PR, not the `gh` CLI), by hand. Rules: repo 14+ days old with ongoing commits (Majoor qualifies) or 100+ stars, one resource at a time, no signup or payment needed, one-line description, no emojis. Category: hooks / tooling.
```
macOS notch app that shows Claude Code sessions and lets you allow, deny or answer permission prompts from the notch through hooks, with 5-hour and weekly usage limits.
```

### matteocrippa/awesome-swift / vsouza/awesome-ios (only if they have a macOS app section)
```
- [Majoor](https://github.com/Vivek-Chaudhari30/my_majoor) - SwiftUI + AppKit notch app (NSPanel, CGEvent tap, IOBluetooth, Sparkle).
```

## Homebrew cask (later)

The official homebrew-cask repo is closed to Majoor for now, for two reasons:
- **Notability:** if you submit your own app, it needs 90 forks, 90 watchers or 225 stars. When someone else submits it, the bar is 30 / 30 / 75.
- **Gatekeeper:** casks must pass Gatekeeper on a default Mac, which means Developer ID signing plus notarization. `--no-quarantine` is gone.

Until then you can run your own tap. It skips Homebrew's review but not Gatekeeper, so users still have to click Open Anyway:

```bash
brew install --cask vivek-chaudhari30/tap/majoor
```

That means a repo `Vivek-Chaudhari30/homebrew-tap` with `Casks/majoor.rb`:

```ruby
cask "majoor" do
  version "1.6.0"
  sha256 "<sha256 of Majoor-v1.6.0.zip>"

  url "https://github.com/Vivek-Chaudhari30/my_majoor/releases/download/v#{version}/Majoor-v#{version}.zip"
  name "Majoor"
  desc "Notch app with music, file shelf, alerts and Claude Code approvals"
  homepage "https://majoor.vercel.app"

  depends_on macos: ">= :sonoma"

  app "Majoor.app"

  zap trash: [
    "~/.majoor",
    "~/Library/Application Support/Majoor",
    "~/Library/Caches/Majoor",
  ]
end
```

## Directories (free listings)

| Site | What to submit |
|---|---|
| AlternativeTo | Add Majoor as an alternative to NotchNook, Boring Notch, Vibe Notch and Coucou. Short description + screenshots. Boring Notch got found here as "the free NotchNook alternative". |
| MacUpdate | Free app listing with the DMG link. |
| Open Source Alternative (opensourcealternative.to) | Alternative to NotchNook. |
| Uneed, Fazier, Microlaunch, DevHunt | Small launch directories, a few visitors each and a backlink for the site. DevHunt suits the Claude Code angle. |
