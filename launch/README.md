# Majoor launch kit

Research (Dec 1, 2026) and ready-to-post content. **Nothing has been posted or submitted.** Everything here is for you to post yourself.

| File | What's in it |
|---|---|
| [x-twitter-15-days.md](x-twitter-15-days.md) | 15 days of X posts, clips to record, reply templates |
| [reddit.md](reddit.md) | Which subreddits, which to skip, a post for each |
| [show-hn.md](show-hn.md) | Titles, first comment, likely questions |
| [product-hunt.md](product-hunt.md) | Tagline, description, maker comment, launch-day plan |
| [awesome-lists-and-directories.md](awesome-lists-and-directories.md) | Awesome-list entries, Homebrew cask draft, AlternativeTo etc. |
| [outreach-and-other-channels.md](outreach-and-other-channels.md) | Newsletter and YouTuber emails, blog post outline, Discord, LinkedIn |

## Where Majoor is today

- 4 stars, 0 forks, 4 unique visitors in the last 14 days, 1–5 downloads per release.
- Repo name `my_majoor` reads like a personal project.
- Signed with an Apple **Development** certificate, not notarized. Since macOS Sequoia, right-click → Open no longer bypasses Gatekeeper: every new user has to dig into System Settings → Privacy & Security → Open Anyway.
- The README's top image is a static screenshot, it links v1.4.0 as latest, and it says TTS is `/usr/bin/say` (it's OpenAI TTS now).

## What the research found

1. **"Approve Claude Code from the notch" is already taken.** Coucou (7.5k stars, launched Sept 2026) and Vibe Notch (2.5k, on Homebrew) do it, and a GitHub search for "claude code notch" finds 731 repos. Majoor can't win as "the Claude Code notch app". Its pitch is **the full notch app (music, shelf, alerts, teleprompter, voice) with agents built in, free and MIT**, plus the extras the agent-first apps lack: typed answers to Claude's questions, Always allow with Claude's own rule, 5-hour / weekly usage limits, Codex, and opening the exact Claude desktop session.
2. **Notch apps grow on X and in newsletters, not Hacker News.** Of ~50 Show HN posts for notch apps, none scored above 24 points; Boring Notch (11.5k stars) got 2. Coucou's jump came from X and an AlphaSignal write-up (+511 stars in one day, then #1 on Trendshift).
3. **GitHub Trending compounds.** It rewards a burst of stars within 24–48 h. The Swift-filtered page needs far fewer. So stack the launches into the same two days instead of spreading them out.
4. **r/macapps (~229k) is the best Reddit fit but allows one self-promo post per developer every 30 days** and dislikes "vibe-coded" apps. r/MacOS, r/apple and r/opensource are effectively closed to Majoor (App Store-only promo, heavy restrictions, AI-project ban).
5. **Product Hunt is a late, modest bump.** Only ~10 % of launches get featured. Boring Notch launched there with thousands of stars already and got 198 upvotes.
6. **Homebrew is blocked for now.** A dev submitting their own app needs 225 stars (or 90 forks / 90 watchers), and casks must pass Gatekeeper, i.e. be notarized.
7. **awesome-claude-code takes Majoor today** (repo is 14+ days old with ongoing commits). Submission is by its web issue form only.
8. **Personality and a star ask work.** Coucou and Notchi have mascots; Coucou's README asks for a star right under a demo GIF.

Not verified: every Reddit thread and upvote count (Reddit blocked automated fetching), Boring Notch's 2024 breakout channel, YouTube coverage.

## Before posting anywhere (in order of impact)

1. **Notarize.** Apple Developer Program ($99/yr) → Developer ID Application certificate → `notarytool` + `stapler` in `scripts/release.sh`. It removes the Open Anyway dance for every user who tries it, and Homebrew requires it.
2. **README top section:** a 10–15 s GIF or video of the notch above the fold, one-line pitch, Download button, and a line like "If Majoor saves you a click, a ⭐ helps a solo dev a lot." Fix the v1.4.0 link and the TTS row.
3. **Rename the repo** to `majoor` (GitHub redirects the old URL, and Sparkle's feed URL keeps working through the redirect, but update `SUFeedURL` in the next release anyway). Then update every link in these files.
4. **Record clips A–H** (list in the X file).
5. Make sure first launch works on a clean Mac with no OpenAI key: the notch features must work with zero setup.
6. Turn on GitHub Discussions and add a few `good first issue` issues so visitors have something to do.

## Calendar

| Day | X | Elsewhere |
|---|---|---|
| 1 (Mon) | Launch post (tour) | awesome-claude-code issue form; open-source-mac-os-apps PR; awesome-mac PR |
| 2 | Claude Code approvals | r/ClaudeAI |
| 3 | File shelf | AlternativeTo, MacUpdate listings |
| 4 | Voice | r/SideProject |
| 5 | Teleprompter | |
| 6 | Alerts | |
| 7 (Sun) | Week-1 numbers | **Burst starts:** Show HN Sunday ~7 pm ET |
| 8 (Mon) | "On HN today" | r/ClaudeCode in the morning; newsletter emails (AlphaSignal, Korben, Changelog, TLDR) |
| 9 | Build thread | r/coolgithubprojects; Discord showcases |
| 10 | Themes + stats | r/swift technical post |
| 11 | Ask what to build | dev.to / Hashnode blog post |
| 12 | Codex + limits | YouTuber emails |
| 13 | Privacy | |
| 14 | Ship the community pick | r/macapps on Monday morning instead if possible (weekday traffic); your one post for the month, with the new feature |
| 15 | Recap + star chart | Product Hunt |
| ~25 | | Submit the blog post to HN as a plain link |

## What to track

Daily: stars (star-history.com), release downloads (`gh api repos/Vivek-Chaudhari30/my_majoor/releases --jq '.[] | .tag_name + " " + ([.assets[].download_count]|tostring)'`), GitHub traffic → Referring sites (Insights tab). Note which day each channel ran so you can tell what worked.
