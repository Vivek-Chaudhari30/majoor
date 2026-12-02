# Cluster / Keyword & Gap Findings (Audit Mode)

Data source: WebSearch fallback (8 queries) + raw/keyword-discovery.json. Volume, difficulty and position are null (no paid/GSC data). Autocomplete not used. Difficulty/opportunity are qualitative.

## Keyword Opportunity Table

| # | keyword | cluster | intent | est. difficulty | opportunity | SERP features | action | target |
|---|---|---|---|---|---|---|---|---|
| 1 | best notch apps for mac | notch-apps | commercial | high | medium | roundups (MacObserver, MacUpdate, BGR), App Store listings | Keep /compare; add inline comparison table + dates; pitch for inclusion in roundups | https://majoor.vercel.app/compare |
| 2 | macbook notch app free | notch-apps | commercial | medium | high | App Store, roundups | Strengthen homepage/compare 'free, open source' framing | https://majoor.vercel.app/ |
| 3 | boring notch alternative | notch-apps | commercial | medium | high | alternativeto, Product Hunt, GitHub | Expand compare page with feature matrix; add FAQ schema | https://majoor.vercel.app/compare/boring-notch |
| 4 | notchnook alternative free | notch-apps | commercial | medium | high | alternativeto, PH, vendor compare pages (Notchly) | Lead with price ($25 or $3/mo vs free); add table | https://majoor.vercel.app/compare/notchnook |
| 5 | boring notch vs notchnook | notch-apps | commercial | medium | medium | alternativeto, PH | New 3-way compare page including Majoor | https://majoor.vercel.app/compare/boring-notch-vs-notchnook (new) |
| 6 | notchnest / notchbox / macnotch alternative | notch-apps | commercial | low | medium | App Store listings, Setapp | Add NotchNest, NotchBox, MacNotch, Alcove rows to /compare; consider per-competitor pages | https://majoor.vercel.app/compare |
| 7 | how to use macbook notch | notch-apps | informational | medium | medium | roundups, how-to guides (MacUpdate, PopSci) | New guide: 'What can you do with the MacBook notch' | https://majoor.vercel.app/guides/macbook-notch-uses (new) |
| 8 | claude code notifications mac | agents | informational | medium | high | dev.to guides, vibeisland.app guide, hook tutorials | Add hook-based vs notch comparison section; add HowTo schema | https://majoor.vercel.app/features/agent-alerts |
| 9 | claude code permission prompt notch approve deny | agents | commercial | low | high | GitHub repos (Vibe Notch, ClaudeNotch, CodeIsland) | Add screenshots/video of Allow/Deny from notch; note answer-from-notch details | https://majoor.vercel.app/features/agent-alerts |
| 10 | codex notifications mac | agents | informational | low | high | few dedicated results; GitHub READMEs | New doc page for Codex hooks (Codex has no Notification hook; explain behavior) | https://majoor.vercel.app/docs/codex-setup (new) |
| 11 | vibe island alternative free open source | agents | commercial | medium | high | vibeisland.app (paid, proprietary), GitHub clones | New compare page: Majoor vs Vibe Island (free/open vs pay-once) | https://majoor.vercel.app/compare/vibe-island (new) |
| 12 | claude code usage limit meter mac | agents | informational | low | medium | few results | Document usage meter (5h/week) as own section/page | https://majoor.vercel.app/features/agent-usage (new) |
| 13 | mac notch file shelf | shelf | commercial | medium | high | Dropover, NotchBox, Folder Hub App Store | Compare vs Dropover; emphasize bounded 1GB cache, referenced-not-copied files | https://majoor.vercel.app/features/file-shelf |
| 14 | dropover alternative free | shelf | commercial | medium | medium | App Store, alternativeto | New compare page or section Majoor vs Dropover | https://majoor.vercel.app/compare/dropover (new) |
| 15 | notch teleprompter mac free | teleprompter | commercial | medium | high | NotchPrompter (MIT), CueNotch, Notchie, PromptCam, PH | Add honest comparison table (screen-share hiding via Recording mode) and demo | https://majoor.vercel.app/features/teleprompter |
| 16 | hide teleprompter from screen recording mac | teleprompter | informational | low | medium | PH comments, Notchie marketing | Explain Recording mode hide-from-capture; how-to | https://majoor.vercel.app/features/teleprompter |
| 17 | push to talk dictation mac free | voice | commercial | high | medium | GitHub (open-wispr, OpenWhispr, VoiceInk), AssemblyAI blog | Add dictation (hold ⌃⌥⇧) section; frame as bonus not core; note OpenAI key required | https://majoor.vercel.app/features/voice |
| 18 | mac voice assistant open apps by voice | voice | commercial | high | low | Siri, Raycast, assorted | Low priority; keep as feature page | https://majoor.vercel.app/features/voice |
| 19 | macos notch clipboard history free | clipboard | commercial | medium | medium | NotchNest, clipboard managers | New feature page for clipboard (+ notes, timer) | https://majoor.vercel.app/features/clipboard (new) |
| 20 | majoor install / setup accessibility permission | brand | navigational | low | low | n/a | Add FAQ schema to docs/install (Accessibility re-grant, mic) | https://majoor.vercel.app/docs/install |

## PAA / Questions (question-mining fallback; live PAA not visible)

| question | source_type | intent | stage | answered on site | target |
|---|---|---|---|---|---|
| What is the best free notch app for Mac? | autocomplete_or_forum | commercial | consideration | True | https://majoor.vercel.app/compare |
| Is Boring Notch really free? | autocomplete_or_forum | commercial | consideration | True | https://majoor.vercel.app/compare/boring-notch |
| How much does NotchNook cost? | autocomplete_or_forum | commercial | consideration | True | https://majoor.vercel.app/compare/notchnook |
| How do I get Claude Code notifications on Mac? | autocomplete_or_forum | informational | awareness | True | https://majoor.vercel.app/features/agent-alerts |
| Can I approve Claude Code permission prompts from the notch? | inferred_question | informational | consideration | True | https://majoor.vercel.app/features/agent-alerts |
| Does Codex support notch notifications / hooks? | inferred_question | informational | consideration | False | https://majoor.vercel.app/docs/codex-setup (new) |
| How does a notch file shelf work (does it copy files)? | inferred_question | informational | consideration | True | https://majoor.vercel.app/features/file-shelf |
| Can I hide a teleprompter from screen sharing on Mac? | autocomplete_or_forum | informational | consideration | True | https://majoor.vercel.app/features/teleprompter |
| What can you do with the MacBook notch? | inferred_question | informational | awareness | False | https://majoor.vercel.app/guides/macbook-notch-uses (new) |
| Does Majoor need an OpenAI key? | inferred_question | informational | decision | True | https://majoor.vercel.app/docs/install |
| Is Majoor safe / what data does it send? | inferred_question | informational | decision | True | https://majoor.vercel.app/privacy |
| Does it work on Macs without a notch? | inferred_question | informational | decision | False | https://majoor.vercel.app/docs/install |

## Competitor Snapshot

Selection: Organic/App Store/GitHub results across 'best notch app', 'Boring Notch vs NotchNook', and 'Vibe Island Claude Code' queries

| | pricing | agents | shelf | voice | proof | landing depth |
|---|---|---|---|---|---|---|
| NotchNook | $25 license or ~$3/mo (per search snippets) | none noted | yes (tray) | no | most-recommended in roundups (MacObserver, MacUpdate, Digital Trends) | strong brand + roundup coverage |
| Boring Notch | free, open source | none noted | yes + AirDrop | no | Product Hunt, Korben, GitHub | repo + aggregators |
| Vibe Island | pay once, proprietary | Claude Code, Codex, Gemini CLI, Cursor; 25-30 agents claimed | no | no | dedicated /guides and per-agent pages (vibeisland.app/claude-code, /guides/claude-code-notifications-mac) | per-agent landing pages and guides |

Only free app combining shelf + agent alerts + voice + teleprompter; has 13 pages incl. 2 compare pages, but no Vibe Island/Dropover compare, no Codex page, no guides, and no third-party roundup presence (not measured).

## Content Gap Matrix

| topic | type | stage | why | format | priority | effort | target |
|---|---|---|---|---|---|---|---|
| Majoor vs Vibe Island | competitor comparison | consideration | Agent-alert audience is highest-intent and Vibe Island is the paid incumbent | compare page | high | low | /compare/vibe-island (new) |
| Codex setup and limits | documentation | consideration | Codex has fewer hooks; no dedicated page for 'codex notifications mac' | doc page | high | low | /docs/codex-setup (new) |
| Boring Notch vs NotchNook vs Majoor (3-way) | competitor comparison | consideration | Captures 'X vs Y' query that currently only third parties answer | compare page + table | medium | medium | /compare/boring-notch-vs-notchnook (new) |
| Claude Code notifications on Mac (hooks vs notch) | informational | awareness | Existing SERP is dev.to/hook tutorials; Majoor can be the no-script option | guide with HowTo schema | high | medium | /features/agent-alerts (extend) or /guides/claude-code-notifications-mac (new) |
| What can you do with the MacBook notch | informational | awareness | Top-funnel query dominated by roundups | guide | medium | medium | /guides/macbook-notch-uses (new) |
| Majoor vs Dropover (file shelf) | competitor comparison | consideration | Dropover is the shelf incumbent | compare section | medium | low | /features/file-shelf or /compare/dropover (new) |
| Clipboard history, Notes, Timer pages | feature coverage | consideration | Features hub lists them but no dedicated pages | feature pages | medium | medium | /features/clipboard, /features/notes-timer (new) |
| Claude Code/Codex usage meter | feature coverage | consideration | Unique differentiator, undocumented as own page | feature page | low | low | /features/agent-usage (new) |
| More competitors on /compare (NotchNest, NotchBox, MacNotch, Alcove) | competitor comparison | consideration | Roundup SERPs list these; compare hub shows only 2 | extend table | medium | low | /compare (existing) |
| FAQ/HowTo/SoftwareApplication schema and PAA blocks | technical/on-page | all | Captures PAA and AI answers; answers to 12 questions above | schema + FAQ sections | medium | low | existing pages |
| Third-party presence (Product Hunt, AlternativeTo, roundups) | off-site | consideration | Rankings for 'best notch apps' come from roundups/aggregators | outreach/listings | medium | medium | off-site |

## Cannibalization & Hub/Spoke

Pairs: /docs/claude-code-setup vs /features/agent-alerts both target 'claude code codex' (h1+title); /compare/boring-notch vs /features/teleprompter both 'free notch' in title. Differentiate: agent-alerts = notifications/benefit, setup = install steps; avoid 'free notch' in the teleprompter title.

Site is small product site (13 pages); hubs: /features (spokes: agent-alerts, file-shelf, teleprompter, voice) and /compare (boring-notch, notchnook). New spokes recommended above. No blog, so no full cluster plan.