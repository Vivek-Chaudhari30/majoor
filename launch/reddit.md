# Reddit

Nothing here has been posted. **Read each sidebar before posting.** Rules change, and the ones below came from mirrors because Reddit blocks automated fetching.

## Rules that apply everywhere

- Post from your own account, and comment in the subreddit for a week or two before you launch. Brand-new accounts get filtered.
- Lead with a short video (Reddit's own upload, not YouTube).
- Put the GitHub link in the post. Ask for feedback, never for upvotes or stars.
- Say up front that it isn't notarized and how to open it (System Settings → Privacy & Security → Open Anyway). People will find out anyway and trust you less if you didn't say.
- Say how you built it. r/macapps in particular dislikes "vibe-coded" apps that nobody understands. Describe the hard parts in your own words and answer technical questions in detail.
- Space posts out: one subreddit a day, not all at once (cross-posting the same text everywhere looks like spam).

## Where to post (in order)

| Subreddit | Fit | Notes |
|---|---|---|
| r/ClaudeCode | High | The approval feature is exactly their problem. |
| r/ClaudeAI | High | Use the "Built with Claude" / showcase flair if there is one. |
| r/macapps (~229k) | High | **Once per developer every 30 days.** Save it for your best version. "Free open-source alternative to…" posts do well. |
| r/SideProject | Medium | Friendly to "I built" posts. |
| r/coolgithubprojects | Medium | Link post to the repo. |
| r/swift, r/SwiftUI | Medium | Only a technical write-up, not an ad. |
| r/macbookpro | Low–medium | Check whether self-promotion is allowed. |
| r/MacOS | **Skip** | Self-promotion reportedly only for Mac App Store apps. |
| r/apple | **Skip** | Self-promotion heavily restricted. |
| r/opensource | **Skip** | Banned AI-focused projects in late 2025; the voice and agent features would trip that. |

---

## r/ClaudeCode

r/ClaudeCode has already seen Coucou and Vibe Notch, so expect "how is this different?" Answer it in the post: answer Claude's questions by typing, Always allow with Claude's own rule, 5-hour / weekly usage limits, Codex, and the rest of the notch.

**Title:** `I got tired of tabbing back to approve Claude Code, so the prompt drops out of my MacBook notch now`

**Body:**
> [video: Claude asks for permission → card drops from the notch → Return → Claude carries on]
>
> When Claude Code needs permission and I'm in another window, I don't notice for ages. So I made the permission prompt show up in the notch:
>
> - **Return** allows, **Esc** denies, **Always allow** adds the rule Claude suggests (e.g. `Bash(npm test:*)`), **Reason…** sends Claude a note with the denial
> - AskUserQuestion works too: pick an answer or type your own
> - Claude's own prompt stays up at the same time, so you can answer in either place
> - The panel never takes focus by itself, so a Return typed into another app can't approve anything
> - Sessions show as working / needs you / done, plus 5-hour and weekly usage limits
> - Works with Codex too (status only)
>
> How it works: Majoor adds hooks to `~/.claude/settings.json` (next to yours, backup saved first). A small script sends each event over a local Unix socket to the app and waits for the answer. If the app isn't running, the hook exits immediately. Nothing leaves your Mac.
>
> If you've tried Coucou or Vibe Notch: those are agent-first and great. Majoor is a whole notch app (music, file shelf, alerts, teleprompter) where agents are one tab, so it's one app instead of several. Free, open source (MIT).
>
> GitHub: https://github.com/Vivek-Chaudhari30/my_majoor
>
> It isn't notarized yet, so the first launch needs System Settings → Privacy & Security → Open Anyway.
>
> Would love feedback, especially: what would make you comfortable approving things from outside the terminal?

## r/ClaudeAI

Same video. Shorter, less technical.

**Title:** `I built a Mac app that lets you approve Claude Code from the notch (free, open source)`

**Body:**
> [video]
>
> Permission prompts and Claude's questions drop out of the MacBook notch, so you can answer without going back to the terminal: Return to allow, Esc to deny, or type an answer. It also shows every running session and your usage limits.
>
> Built in Swift. It plugs into Claude Code's hooks over a local socket, so nothing leaves your Mac. [If true: I used Claude Code to help build it, and the notch approvals were the feature I wanted most while doing that.]
>
> https://github.com/Vivek-Chaudhari30/my_majoor
>
> Happy to answer anything about how the hooks work.

## r/macapps

Post this **once**, after notarization if you can, with your best video. Use the developer / self-promotion flair the sidebar asks for.

**Title:** `[Free / Open source] Majoor: a notch app with a file shelf, alerts, teleprompter and Claude Code approvals`

**Body:**
> [video: clip A, the 15 s tour]
>
> Hi r/macapps, I'm the developer. Majoor is a free, MIT-licensed notch app written in native Swift / SwiftUI (no Electron), macOS 14+.
>
> **What's in the notch**
> - Now playing (Spotify, Apple Music) with seekable progress
> - File shelf: drop files, folders, images, links or text on the notch and drag them out later. Existing files are referenced, not copied, and there's a 1 GB cap, so it can't fill your disk
> - Clipboard history (skips password-manager copies)
> - Notes and to-dos with reminders, timer / Pomodoro
> - Teleprompter right under the camera, with optional voice pacing
> - Alerts: meeting starting (with Join), AirPods connected, charger, low battery, download finished
> - Live system stats
> - Claude Code / Codex session status, with Allow / Deny from the notch
> - Optional push-to-talk voice assistant (hold ⌃⌥), using your own OpenAI key
>
> **Privacy:** no account, no analytics. The notch features never need a key or send anything anywhere.
>
> **Honest caveats:** it isn't notarized yet (System Settings → Privacy & Security → Open Anyway on first launch). It's a solo project, so expect rough edges. I fix bugs fast.
>
> **How it compares:** Boring Notch and NotchNook are great. Majoor is for people who also want the alerts, the teleprompter, or the coding-agent features.
>
> GitHub: https://github.com/Vivek-Chaudhari30/my_majoor · Download: https://majoor.vercel.app
>
> What would you want the notch to do that none of these apps do yet?

## r/SideProject

**Title:** `My MacBook's notch was unemployed, so I gave it a job`

**Body:**
> [video]
>
> I've been building Majoor on my own for the last few months: a free, open-source notch app for macOS. It started as a voice assistant (hold Ctrl+Option and talk) and turned into a whole notch island: music, a file shelf, timers, notes, a teleprompter, alerts, and Claude Code approvals.
>
> Things I learned:
> - [one real lesson, e.g. the panel must never take focus, or your typing ends up in the notch]
> - [one real lesson about shipping updates with Sparkle]
> - [one real lesson about launching]
>
> GitHub: https://github.com/Vivek-Chaudhari30/my_majoor
>
> Feedback welcome, especially on the website and README: would they make you try it?

## r/coolgithubprojects

Link post to `https://github.com/Vivek-Chaudhari30/my_majoor`.

**Title:** `Majoor – open-source macOS notch app (Swift): file shelf, alerts, teleprompter, Claude Code approvals`

## r/swift / r/SwiftUI (technical post)

**Title:** `Lessons from building a notch app in SwiftUI + AppKit: NSPanel focus, CGEvent taps, drag and drop, IOBluetooth threads`

**Body outline (write it in your own words):**
1. The panel: a borderless non-activating `NSPanel` above the menu bar, `hidesOnDeactivate = false`, following the display under the cursor. Why it must never become key on its own.
2. `NSHostingView.sizingOptions = []`: content taller than the fixed panel made AppKit loop in Update Constraints and abort.
3. Modifier-only hotkey (Ctrl+Option alone) with `CGEvent.tapCreate` on `flagsChanged`, and why `NSEvent` global monitors are flakier.
4. Accepting drags without stealing clicks: arming the panel only while a drag is over the drop zone, watching the drag pasteboard's `changeCount`.
5. IOBluetooth calls back on the main thread for some events and a background queue for others. `MainActor.assumeIsolated` crashed on a real AirPods connect.
6. Shipping outside the App Store with Sparkle 2.

End with: "Code is MIT if any of it is useful: [link]".
