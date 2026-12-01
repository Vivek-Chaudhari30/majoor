# Copy and off-site edits (verified facts only; TO CONFIRM marked)

Verified facts: free, open source (MIT), macOS 14+, universal build, v1.6.0 (2026-12-01), STT gpt-4o-mini-transcribe, routing gpt-4o-mini, TTS gpt-4o-mini-tts (Mac voice fallback), user's own OpenAI key, no analytics/account, DMG on GitHub Releases, not notarized yet.

## 1. Homepage card (site/app/page.tsx ~line 415)
Current: "MIT licensed. Only voice requests leave your Mac."
Proposed: "MIT licensed. No account, no analytics. Only voice requests go to OpenAI, using your own key."

## 2. llms.txt voice bullet
Current end: "Only voice requests (the audio, the transcript and the reply text) are sent to OpenAI"
Proposed: "Only voice requests go to OpenAI: the audio, the transcript with recent conversation, and the reply text. No account, no analytics"

## 3. Title/brand disambiguation
Use "Majoor: free open-source notch app for macOS" consistently; add `alternateName: "Majoor for Mac"` to SoftwareApplication JSON-LD.

## 4. GitHub profile (Off-Site Accounts)
- Website field: https://majoor.vercel.app
- Bio proposal: "Building Majoor, a free open-source notch app for macOS (Swift). github.com/Vivek-Chaudhari30/my_majoor"
- Pin my_majoor. Optionally rename display of repo via README title only (slug rename would break links; not recommended).

## 5. AlternativeTo / Product Hunt listing blurb (submit as owner)
"Majoor is a free, open-source (MIT) notch app for macOS 14+. It adds now playing, a file shelf, clipboard history, notes and to-dos, timers, system stats, a teleprompter, live Claude Code and Codex agent status with permission approvals, and optional push-to-talk voice using your own OpenAI key."
Link: https://majoor.vercel.app ; Source: https://github.com/Vivek-Chaudhari30/my_majoor

## TO CONFIRM
- X handle Chaudhar1Vivek ownership and bio; add to sameAs only if confirmed.
- LinkedIn/YouTube URLs: none found; do not add to schema until they exist.
- Bing Webmaster verification / IndexNow status.
