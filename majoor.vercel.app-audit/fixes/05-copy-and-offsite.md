# Copy and off-site suggestions (verified facts only; TO CONFIRM flagged)

## GitHub (Off-Site)
- Description: "Notch island for macOS: now playing, keep awake, clipboard history, notes, timers, teleprompter and a push-to-talk voice assistant (hold Ctrl+Option)." (replaces "menu-bar assistant"; app has no menu-bar icon)
- Topics: macos, swift, swiftui, notch, dynamic-island, teleprompter, menubar-alternative.
- Add LICENSE. TO CONFIRM: which license (owner's decision). Until then avoid "open source" in third-party copy.
- README header says v1.4.0; site links v1.5.1. Update.

## Definition paragraph for the site (verified from README/CLAUDE.md)
"Majoor is a free macOS app that turns the MacBook notch into a utility island. It shows now playing (Spotify, Apple Music), keep-awake, clipboard history, quick notes, timers and Pomodoro, your next meeting, live system stats and a teleprompter. Hold Ctrl+Option to talk to a voice assistant that opens apps and answers questions." Requires macOS 14+ (CLAUDE.md).

## FAQ candidates
- What does it need? macOS 14+. TO CONFIRM: Intel vs Apple silicon (release script builds universal).
- Does voice cost money? Uses OpenAI Whisper + gpt-4o-mini via the user's own API key (~/.majoor/config.json or OPENAI_API_KEY). TO CONFIRM wording on cost.
- Where is data stored? Locally in ~/.majoor/.
- Is it open source? TO CONFIRM after license added.

## Launch posts
- Show HN / r/macapps / Product Hunt: title "Majoor: a free notch island for Mac with a teleprompter and push-to-talk voice". Link the repo and the demo. Do not claim benchmarks or user counts.
- Record a 60-90s YouTube demo; title with "notch", "teleprompter", "Mac".
- AlternativeTo: list as alternative to NotchNook and boring.notch.

## Privacy claim (site/app/page.tsx:421)

Current: `MIT licensed. Nothing leaves your Mac.`
Proposed: `MIT licensed. Everything stays on your Mac, except voice requests, which go to OpenAI with your own key.`
Basis: README Privacy section (voice audio and transcripts are sent to OpenAI); page.tsx:231 ("Voice uses your own OpenAI key").
