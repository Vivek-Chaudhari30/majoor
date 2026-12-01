# X / Twitter — 15-day plan

Ready-to-post copy for 15 days. Nothing here has been posted.

## Why X matters most here

The notch apps that took off (Coucou, Boring Notch) grew mainly on X and in AI newsletters, not on Hacker News. Treat X as the main channel and every other channel as a reason to post on X.

## Ground rules

- **Concentrate the push.** GitHub Trending rewards stars arriving within 24–48 h, and the Swift filter needs far fewer than the main page. Days 7–9 are the burst: Show HN Sunday night, then r/ClaudeCode, the newsletter emails and the X posts Monday–Tuesday, all within 48 h.

- **Video in every post.** A notch app has to be seen. Use a 6–20 s screen recording: no intro, cursor visible, the notch fills most of the frame (crop to the top ~40 % of the screen, 16:9 or 1:1). Upload the video natively to X, never as a YouTube link.
- **Link in the first reply, not the main post.** X shows posts with outside links to fewer people. Main post = video + hook. First reply = `github.com/Vivek-Chaudhari30/my_majoor` (+ site).
- **Post 1 main post a day** at about 9–11 am US Eastern (Tue–Thu do best). Spend 20–30 minutes a day replying to other people's posts (Mac devs, Claude Code users, #buildinpublic). Early on, replies bring more followers than your own posts.
- **Tag only when it's relevant** (a person who made a tool you built on or mention). Never mass-tag.
- Hashtags: at most one (`#buildinpublic`, `#macOS`, `#SwiftUI`, `#ClaudeCode`). Usually none.
- Pin the Day 1 launch post. After Day 8, pin the HN / PH day post if it does better.
- Ask for stars at most every few days, and always with a reason ("I'm trying to get it into Homebrew, which needs 75 stars").

## Clips to record before Day 1

| # | Clip | Used on |
|---|---|---|
| A | 15 s tour: hover the notch → Home → Shelf → Agents → Notes → Prompter | Day 1, 8 |
| B | Claude Code asks for permission → card drops from the notch → press Return → Claude carries on | Day 2, 8, 12 |
| C | Drag a file from Finder onto the notch → it sits in the Shelf → drag it out into Slack / Mail | Day 3 |
| D | Hold ⌃⌥, "remind me to call mom in 30 minutes" → to-do appears, spoken reply | Day 4 |
| E | Teleprompter scrolling under the camera, voice pacing stops when you stop talking | Day 5 |
| F | AirPods connect → alert drops out with battery; meeting alert with Join | Day 6 |
| G | Theme switch Graphite → Coral → Sky + the Stats tab | Day 10 |
| H | Codex + Claude Code side by side in the Agents tab, usage limits | Day 12 |

`brag-output/brag.mp4` (already made) also works as a launch-day video.

---

## Day 1 — Launch (Mon)

**Post (clip A):**
> My MacBook's notch has been unemployed since 2021, so I gave it a job.
>
> Majoor: music, a file shelf, timers, notes, a teleprompter, meeting + AirPods alerts, and Claude Code approvals, all living in the notch.
>
> Free, open source, native Swift.

**First reply:**
> GitHub: github.com/Vivek-Chaudhari30/my_majoor
> Download: majoor.vercel.app
>
> Built solo. Every bug report helps, and a ⭐ helps more people find it.

**Second reply (thread):**
> What's in it:
> • Now playing (Spotify + Apple Music)
> • File shelf: drop files on the notch, drag them out later
> • Clipboard + voice history
> • Notes, to-dos with reminders
> • Timer / Pomodoro
> • Teleprompter under your camera
> • Live alerts: meetings, AirPods, charger, downloads
> • Claude Code / Codex status + Allow / Deny

## Day 2 — The Claude Code hook (Tue)

Coucou and Vibe Notch already do notch approvals, so don't sell this as a first. Sell it as "one notch app instead of three" and show what they don't have: typed answers to Claude's questions, Always allow, usage limits, Codex.

**Post (clip B):**
> Claude Code asks for permission while you're in another window.
>
> In Majoor the prompt drops out of the notch: Return = Allow, Esc = Deny, Always allow, or type an answer to Claude's question. Claude's own prompt stays up too, so you can answer in either place.
>
> Same notch as your music, files and meetings. One app, not three.

**First reply:**
> How it works: Claude Code hooks → a tiny script → a local Unix socket → the notch. Nothing leaves your Mac. It adds its hooks next to yours and keeps a backup.
>
> Open source: github.com/Vivek-Chaudhari30/my_majoor

## Day 3 — File shelf (Wed)

**Post (clip C):**
> Dragging a file across two Spaces and three windows is pain.
>
> Drop it on the notch. It waits there. Drag it out when you need it. AirDrop, Quick Look, multi-select.
>
> Files you already have aren't copied, and it has a 1 GB cap so it can't eat your disk.

## Day 4 — Voice (Thu)

**Post (clip D):**
> Hold Ctrl+Option and talk to your Mac.
>
> "Remind me to call mom in 30 minutes"
> "Keep my Mac awake for 2 hours"
> "Skip this song"
> "How are my agents doing?"
>
> It runs on your own OpenAI key, a fraction of a cent per request.

## Day 5 — Teleprompter (Fri)

**Post (clip E):**
> Recording a video and reading from notes? Your eyes give it away.
>
> I put a teleprompter right under the camera, in the notch. With voice pacing on, it only scrolls while you're talking.
>
> Recording mode hides the notch from screen recordings.

## Day 6 — Alerts (Sat)

**Post (clip F):**
> The notch is the best place for an alert. It's right where you're looking, and it never covers your work.
>
> Meeting in 1 minute → Join button.
> AirPods connected → battery.
> Download finished → Open / Reveal.
>
> One at a time, quiet during Focus.

## Day 7 — Build in public: the numbers (Sun; submit Show HN ~7 pm ET)

**Post (text + a screenshot of the star graph or the release list):**
> Week 1 of launching my first Mac app, in honest numbers:
>
> ⭐ [stars before] → [stars now]
> ⬇️ [downloads]
> 🐛 [issues fixed]
>
> What worked: [one thing]
> What didn't: [one thing]
>
> Just posted it on Show HN: [link in reply].

(Fill in real numbers. Don't round them up.)

## Day 8 — Show HN day (Mon; submit Sunday ~7 pm ET, post this Monday morning)

**Post (clip B or A):**
> I'm on Show HN today with Majoor, my open-source notch app with Claude Code built in.
>
> Questions, roasts, feature ideas, all welcome there.

**First reply:** the HN link (post it once the submission is live).

Spend the day in the HN comments, not on X.

## Day 9 — How it was built (Tue)

**Thread:**
> 1/ How a borderless window became a notch app. A thread on the parts of macOS that fought back 🧵
>
> 2/ The panel: a non-activating NSPanel above the menu bar. It must never take focus, or your typing goes into the notch.
>
> 3/ The hotkey: Ctrl+Option alone has no letter key, so normal shortcuts can't see it. A CGEvent tap on flagsChanged can.
>
> 4/ Drag and drop: the panel ignores the mouse until you're mid-drag over it, so it never eats a click meant for another app.
>
> 5/ Bluetooth: IOBluetooth calls back on different threads for different events. Assuming the main thread crashed on a real AirPods connect.
>
> 6/ All of it is open source if you want to steal any of it: [link]

## Day 10 — Themes + stats (Wed)

**Post (clip G):**
> Three themes for the notch: Graphite, Coral and Sky.
>
> The island itself stays pure black, so it blends into the real notch. Only the accents change.
>
> Plus a live Stats tab: CPU per core, memory pressure, GPU, network, battery health.

## Day 11 — Ask the audience (Thu)

**Post (clip A, short):**
> What should the notch do next?
>
> • Calendar day view
> • Weather
> • Screenshot shelf
> • Something I haven't thought of
>
> Most-liked reply gets built next week.

(Then actually build it and post it on Day 14 or later. That reply thread is your roadmap.)

## Day 12 — Codex + usage limits (Fri)

**Post (clip H):**
> Running Claude Code and Codex at the same time?
>
> The notch shows every session: working, needs you, done. Plus your 5-hour and weekly usage limits with reset countdowns.
>
> No keychain access, no private endpoints.

## Day 13 — Privacy (Sat)

**Post (text, or a screenshot of the README "None of the notch features need an API key" line):**
> Things Majoor does not do:
> ✗ No account
> ✗ No analytics
> ✗ No data leaves your Mac for the notch features
> ✗ Doesn't read anything that looks like a password from your clipboard
>
> Voice is the only feature that calls a server, and it uses your own key.

## Day 14 — Ship the community pick (Sun)

**Post (clip of the Day 11 feature):**
> You asked for [feature] on Friday. It's in v1.x today.
>
> Thanks to @[person] for the idea.

## Day 15 — Recap + Product Hunt (Mon)

**Post (star-history chart from star-history.com + clip A):**
> 15 days ago Majoor had [N] stars. Today: [N].
>
> Thank you to everyone who downloaded it, filed a bug or roasted my README.
>
> We're on Product Hunt today: [link in reply]

---

## Reply templates (for daily engagement)

- On someone's notch app / Dynamic Island post: "Love this. I went the other way and put Claude Code approvals in mine, the notch turns out to be great for 'needs you' alerts." (Only where it fits. Don't drop links in other people's threads unless they ask.)
- On "Claude Code keeps stopping to ask for permission" complaints: "I got tired of tabbing back for that, so the prompt drops out of my notch now and I hit Return. Open source if it helps: [link]."
- On #buildinpublic launch posts: congratulate them and ask one real question. No link.
