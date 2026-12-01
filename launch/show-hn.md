# Show HN

Not submitted yet.

## When

An April 2026 analysis of 188k Show HN posts found Sunday ~7 pm US Eastern (Monday 00:00 UTC) the best slot, with Sunday midday and Friday morning ET next. The same data: the median Show HN gets 2 points, 50 points is the top 6 %, and each point brought ~1.4 stars within 48 h. So it's a lottery ticket with a big prize.

Clear the next 4 hours: reply to every comment. HN readers reward the maker answering in detail and penalise anything that sounds like marketing.

Use an account with some comment history (HN has talked about limiting Show HN for brand-new accounts after the 2026 wave of AI-built projects), and put an email in your HN profile so the moderators can invite you to the "second chance" pool. The app must be tryable without a signup: it is, as long as you say the notch features need no key.

Submit **the GitHub repo URL**, not the website: HN readers want the code, and every visit lands one click from the Star button.

Don't ask friends to upvote, and never share a direct "please upvote" link. HN detects voting rings and buries the post. Telling people "it's on HN today" is fine.

## Title (pick one, max 80 chars)

1. `Show HN: Majoor – An open-source notch app for macOS with Claude Code built in`
2. `Show HN: Majoor – Music, file shelf, alerts and Claude Code approvals in the notch`
3. `Show HN: Majoor – Open-source MacBook notch app (Swift, MIT)`

**Set expectations low.** None of ~50 Show HN posts for notch apps scored above 24 points, including Boring Notch (11k stars, 2 points on HN), and the Claude Code notch apps (Notchi, Notch-Pilot and others) got 1–9. "Approve Claude Code from the notch" is no longer new: Coucou (7.5k stars) and Vibe Notch (2.5k) do it. Do one Show HN in the burst window because it's cheap, but don't build the launch around it.

The HN angle with a real chance is a **technical write-up** (the blog post in `outreach-and-other-channels.md`: hooks → Unix socket → why waiting costs nothing), submitted as a normal link a week or two later. A small single-purpose Claude usage menu-bar app got 161 points that way in Jan 2026.

## First comment (post right after submitting)

> Hi HN, I'm Vivek, a student. Majoor is a free, MIT-licensed notch app for macOS written in Swift / SwiftUI.
>
> The part I use most: when Claude Code (or Codex) needs permission, the prompt drops out of the notch and you can press Return to allow or Esc to deny, without going back to the terminal. It works through Claude Code's hooks: a small shell script sends the event over a local Unix socket (owner-only, peer uid checked) and waits for the answer. Claude's own prompt stays up at the same time, so answering in either place works, and if Majoor isn't running the hook exits at once. Majoor adds its hooks next to yours and saves a backup of settings.json first.
>
> The rest of the notch: now playing, a file shelf (drop files on the notch and drag them out later; existing files are referenced, not copied, and there's a 1 GB cap), clipboard history, notes and to-dos with reminders, a timer, a teleprompter that sits under the camera, and alerts for meetings, AirPods, the charger and downloads.
>
> There's also a push-to-talk voice assistant (hold Ctrl+Option) that uses your own OpenAI key. Everything else works offline with no key and no account.
>
> Things that fought back: a modifier-only hotkey needs a CGEvent tap; a non-activating panel that can still accept drags without stealing clicks; IOBluetooth calling back on different threads for different events.
>
> Known rough edges: [be honest, e.g. "it isn't notarized yet, so the first launch shows a Gatekeeper warning"].
>
> I'd love feedback, especially on the agent approval flow. Is there anything that would make you trust a tool that answers permission prompts for you?

## Likely questions (prepare answers)

- **"Isn't approving from the notch unsafe?"** Panel never takes focus by itself; Return only works after you clicked into it, so a Return meant for another app can't approve anything. Unattended `claude -p` runs only wait 30 s. Deny with reason is supported.
- **"How is this different from Boring Notch / NotchNook?"** Agents, voice, teleprompter, alerts queue. Be kind about the others.
- **"How is this different from Coucou / Vibe Notch?"** Those are agent-first. Majoor is a full notch app (music, shelf, alerts, teleprompter) where agents are one tab, plus AskUserQuestion answers, Always allow with Claude's own rule, usage limits, Codex, and opening the exact Claude desktop session. Credit them.
- **"Why OpenAI and not local Whisper?"** Honest answer (latency / simplicity in v1) + whether local is on the roadmap.
- **"Notarization?"** Say what's planned.
- **"Privacy?"** No analytics, no account; notch features never touch the network (Sparkle update checks aside: say so).

## If it doesn't take off

HN allows a small number of reposts when the first one got no real attention. Wait a couple of weeks and come back with something new (notarized build, a new feature), with a different title. Moderators may also invite it into the second-chance pool; you can't put it there yourself.
