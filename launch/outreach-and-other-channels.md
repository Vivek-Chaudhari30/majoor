# Outreach, newsletters and other channels

Nothing here has been sent. Send these yourself, from your own email, one at a time. Personalise the first line of each.

## Newsletters and sites

| Where | How | Angle | Expect |
|---|---|---|---|
| AlphaSignal | Their submission / contact page | Covered Coucou (Claude Code approvals in the notch) in Oct 2026; pitch the all-in-one notch angle | Medium |
| Korben.info | Contact page (French site, also EN/JA/DE) | Covered Boring Notch and Notchi | Medium |
| Changelog News | Form at changelog.com/submit (needs an account) | Claude Code approvals from the notch | Low–medium |
| Console.dev | Email hello@console.dev | Dev tool. They prefer cross-platform tools, so a long shot | Low |
| TLDR (AI / Dev) | Their "submit a link" form | Claude Code feature | Low–medium |
| MacStories, 9to5Mac, OSXDaily | Tips / contact form | Free open-source notch app. Pitch **after** notarization and some traction | Low, but big if it lands |
| Small Mac YouTubers ("best free Mac apps" roundups) | Business email on their channel page | Visual, they need new apps for roundups | Medium |

### Email template: newsletter / site

**Subject:** `Open-source Mac app: approve Claude Code prompts from the notch`

> Hi [name],
>
> [One sentence that shows you read them, e.g. "Your issue on Claude Code hooks last week is how I found you."]
>
> I built Majoor, a free, MIT-licensed notch app for macOS. When Claude Code needs permission, the prompt drops out of the MacBook notch and you can press Return to allow or Esc to deny without going back to the terminal. It uses Claude Code's hooks over a local socket, so nothing leaves the Mac. The rest of the notch has music, a file shelf, alerts and a teleprompter.
>
> 20-second demo: [link to the video]
> GitHub: https://github.com/Vivek-Chaudhari30/my_majoor
>
> Happy to answer anything or send more detail.
>
> Thanks,
> Vivek

### Email template: YouTuber

**Subject:** `Free notch app for your next Mac apps video`

> Hi [name],
>
> I liked your [video title] video, especially [specific thing].
>
> I make Majoor, a free, open-source notch app for macOS. It does the things people expect (now playing, a file shelf, timers) and a few they don't: a teleprompter under the camera, meeting and AirPods alerts that drop out of the notch, and approvals for AI coding agents.
>
> Demo: [video link] · Download: https://majoor.vercel.app
>
> No sponsorship ask, just thought it might fit a future roundup. Happy to add a feature if your viewers ask for it.
>
> Vivek

## Blog post (dev.to / Hashnode / Medium)

Cross-post the same article on all three, with the canonical URL pointing to one of them (or to a blog page on majoor.vercel.app if you add one).

**Title:** `How I approve Claude Code permission prompts from my MacBook's notch`

**Outline:**
1. The problem: Claude Code stops to ask, and you're in another window.
2. Claude Code hooks in two minutes: `PermissionRequest`, `PostToolUse`, `Stop`.
3. The bridge: a shell script, `nc -U` to a Unix socket, the app writes the decision back. Socket is 0600 and checks the peer's uid.
4. Why waiting costs nothing: Claude's own dialog is already up before the hook starts, so answering in the terminal still works, and the card clears on `PostToolUse`.
5. Safety: the panel never takes focus by itself; unattended `claude -p` runs time out after 30 s.
6. Numbers: ~6 ms from click to Claude.
7. Try it / read the code: [link].

## Discord

- Claude Developers server, and any Claude Code / AI coding communities you're already in: post once in the showcase channel with the clip B video. Check each server's rules first.
- Swift / SwiftUI servers: only the technical post, in the right channel.

## LinkedIn

Your network is classmates and recruiters, who won't star much, but a post helps your profile.

> I shipped Majoor: a free, open-source macOS app that turns the MacBook notch into a hub for music, files, alerts, a teleprompter and AI coding agents.
>
> What I learned building it solo: [2–3 short real lessons]
>
> Built with Swift, SwiftUI and AppKit. [video] Link in the comments.

## Ask in person

The cheapest stars are from people who've seen it working: classmates, your university's CS / Mac / AI clubs, hackathon Discords. Show it, ask them to try it, and ask the ones who like it to star it.
