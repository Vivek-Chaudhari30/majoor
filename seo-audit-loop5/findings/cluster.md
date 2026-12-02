# Cluster / Keyword Gap Findings (pass 5)

Pass 5: loop4 cluster.json + loop5 raw/crawl-summary.json (13 pages, live titles/H1s/schema, all unchanged vs pass 4) + keyword-discovery.json; 0 WebSearches (SERP observations carried); no volume/difficulty/position data (all null); autocomplete not used

## Keyword Opportunity Table (volume/difficulty/position = null; no paid data)

| keyword | cluster | intent | est_difficulty | opportunity | recommended_action | target_url |
|---|---|---|---|---|---|---|
| best notch apps for mac | notch-apps | commercial | high | medium | Covered on-site: /compare is titled 'Best Notch Apps for Mac Compared (2026)' with 4-app table (Majoor, NotchNook, Boring Notch, Alcove). Next: off-site roundup pitches; add more rows (ComfyNotch, NotchNest, Droppy) | https://majoor.vercel.app/compare |
| macbook notch app free | notch-apps | commercial | medium | high | Strengthen homepage/compare 'free, open source' framing | https://majoor.vercel.app/ |
| boring notch alternative | notch-apps | commercial | medium | high | Covered: page retitled 'Boring Notch Alternative: Majoor vs Boring Notch' (H1 'Majoor vs Boring Notch.'). Remaining: FAQPage markup (page has only BreadcrumbList + WebPage); AlternativeTo listing is the main SERP rival | https://majoor.vercel.app/compare/boring-notch |
| notchnook alternative free | notch-apps | commercial | medium | high | Page exists ('NotchNook Alternative: Majoor vs NotchNook'); keep price lead; refresh prices | https://majoor.vercel.app/compare/notchnook |
| boring notch vs notchnook | notch-apps | commercial | medium | medium | New 3-way compare page including Majoor | https://majoor.vercel.app/compare/boring-notch-vs-notchnook (new) |
| notchnest / notchbox / macnotch alternative | notch-apps | commercial | low | medium | Alcove now in /compare table; NotchNest, ComfyNotch, Droppy (listed as top free/open-source alternatives on AlternativeTo) still missing | https://majoor.vercel.app/compare |
| how to use macbook notch | notch-apps | informational | medium | medium | Covered on-site: /features now has H2 'What can you do with the MacBook notch?' with a feature list linking every spoke. No separate /guides page needed (avoids 3-way overlap). Next: add ItemList/FAQ schema, internal anchors from homepage | https://majoor.vercel.app/features |
| claude code notifications mac | agents | informational | medium | high | Largely covered: /features/agent-alerts has 'Why not just use terminal notifications?' and 'Compared with single-purpose agent notifiers' sections plus Questions. Remaining: confirm HowTo/FAQ schema (crawl shows only BreadcrumbList + WebPage) | https://majoor.vercel.app/features/agent-alerts |
| claude code permission prompt notch approve deny | agents | commercial | medium | high | Higher competition than pass 1: Vibe Notch, Coucou, ClaudeNotch, Coder Island, CC-Beeper all target it. Difficulty raised to medium; differentiate on Always-allow, typed deny reason, AskUserQuestion answers, unattended 30 s timeout | https://majoor.vercel.app/features/agent-alerts |
| codex notifications mac | agents | informational | low | high | Partly covered: /docs/claude-code-setup title now names Codex hooks. Still no standalone Codex page; Coder Island also targets Codex. Add Codex H2 + FAQ (no Notification hook) before splitting a page | https://majoor.vercel.app/docs/claude-code-setup (extend) or /docs/codex-setup (new) |
| vibe island alternative free open source | agents | commercial | medium | high | SERP is AlternativeTo + GitHub projects (Code Island GPLv3, CodeIsland MIT, open-vibe-island, VibeHub, Hawky; Vibe Island $19.99 one-time). Build one 'Claude Code notch apps compared' page; lead with Majoor being free + shelf/voice/teleprompter | https://majoor.vercel.app/compare/vibe-island (new) |
| claude code usage limit meter mac | agents | informational | low | medium | Usage meter documented inside /docs/claude-code-setup (section); standalone page still optional | https://majoor.vercel.app/docs/claude-code-setup#usage-meter (covered); /features/agent-usage optional |
| mac notch file shelf | shelf | commercial | medium | high | Compare vs Dropover; emphasize bounded 1GB cache, referenced-not-copied files | https://majoor.vercel.app/features/file-shelf |
| dropover alternative free | shelf | commercial | medium | medium | New compare page or section Majoor vs Dropover | https://majoor.vercel.app/compare/dropover (new) |
| notch teleprompter mac free | teleprompter | commercial | medium | high | Page title now 'Free Notch Teleprompter for Mac (Under the Camera)'. SERP competitors NotchPrompter/NotchPrompt (free OSS), PromptCam, CueNotch (hiding is paid), Notchie ($29.99). Add comparison table; verify hide-from-capture claim per app (Loom caveat reported) | https://majoor.vercel.app/features/teleprompter |
| hide teleprompter from screen recording mac | teleprompter | informational | low | medium | Covered on teleprompter page (Recording mode); add a dedicated H2 + tested-apps list (Zoom, OBS, Loom, QuickTime) | https://majoor.vercel.app/features/teleprompter |
| push to talk dictation mac free | voice | commercial | high | medium | Add dictation (hold ⌃⌥⇧) section; frame as bonus not core; note OpenAI key required | https://majoor.vercel.app/features/voice |
| mac voice assistant open apps by voice | voice | commercial | high | low | Low priority; keep as feature page | https://majoor.vercel.app/features/voice |
| macos notch clipboard history free | clipboard | commercial | medium | medium | Clipboard + Notes + Timers are on the homepage and /features only (no dedicated page). Closable with on-site facts: one /features/productivity page (clipboard history with pinned items, to-dos with reminders, notes, timer/Pomodoro, keep awake, next meeting) or three short sections | https://majoor.vercel.app/features/clipboard (new) |
| majoor install / setup accessibility permission | brand | navigational | low | low | Docs/install exists with Macs-without-notch section; add FAQPage schema for Accessibility re-grant, mic | https://majoor.vercel.app/docs/install |
| droppy / comfynotch / notchnest alternative (open-source notch apps) | notch-apps | commercial | low | medium | Add rows to /compare table; list Majoor on AlternativeTo | https://majoor.vercel.app/compare |
| macbook notch app without notch / external display | notch-apps | informational | low | low | Covered by /docs/install#no-notch; add to homepage FAQ | https://majoor.vercel.app/docs/install#no-notch |
| notch notes timer pomodoro clipboard mac | productivity | commercial | medium | medium | Same page as clipboard row; MacNotch/NotchThings own this SERP with the same feature set | https://majoor.vercel.app/features/productivity (new) |

## PAA / Questions
Question-mining fallback (live PAA hidden); see cluster.json paa_and_questions (12 items).

## Competitor Snapshot
Selection: Organic/App Store/GitHub results across 'best notch app', 'Boring Notch vs NotchNook', and 'Vibe Island Claude Code' queries; pass 2 added agent-notch (Vibe Notch, Coucou, Coder Island, CC-Beeper) and teleprompter (NotchPrompter, CueNotch, Notchie, PromptCam) SERP rivals

Majoor: Only free app combining shelf + agent alerts + voice + teleprompter; has 13 pages incl. 2 compare pages, but no Vibe Island/Dropover compare, no Codex page, no guides, and no third-party roundup presence (not measured).

## Content Gap Matrix

| topic | priority | effort | status | closable on-site |
|---|---|---|---|---|
| Majoor vs Vibe Island | high | low | open | False |
| Codex setup and limits | high | low | partly covered | True |
| Boring Notch vs NotchNook vs Majoor (3-way) | medium | medium | open | False |
| Claude Code notifications on Mac (hooks vs notch) | medium | medium | mostly covered | True |
| What can you do with the MacBook notch | low | medium | covered | True |
| Majoor vs Dropover (file shelf) | medium | low | open | False |
| Clipboard history, Notes, Timer pages | high | low | partly covered | True |
| Claude Code/Codex usage meter | low | low | covered | True |
| More competitors on /compare (NotchNest, NotchBox, MacNotch, Alcove) | medium | low | partly covered | False |
| FAQ/HowTo/SoftwareApplication schema and PAA blocks | medium | low | partly covered | True |
| Third-party presence (Product Hunt, AlternativeTo, roundups) | medium | medium | open | False |
| Teleprompter comparison (NotchPrompter, CueNotch, Notchie, PromptCam) with tested screen-share hiding | medium | low | open | True |
| Homepage FAQ-to-page spin-offs (Intel/no-notch, not notarized, dictation) | medium | low | partly covered | True |

## Cannibalization
None live. No duplicate titles or H1s across 13 pages; no live cannibalization. Only watch item: /features H2 'What can you do with the MacBook notch?' vs homepage tiles (avoid verbatim copy).

## Remaining gaps, prioritised
### (a) Closable with on-site facts
1. Codex setup and limits FAQ in /docs/claude-code-setup
2. Add FAQPage schema to /compare, /compare/boring-notch, /compare/notchnook, /features/agent-alerts, file-shelf, teleprompter, voice (mirror visible Q&A)
3. Clipboard / Notes / Timer feature page(s) (/features/productivity or per-feature), from CLAUDE.md facts
4. Teleprompter page: tested screen-share hiding facts, Recording mode behaviour (own facts only)
5. Spin-off answers: Intel/no-notch, not notarized, dictation (docs/install anchors)

### (b) Needs competitor research / off-site
1. Majoor vs Vibe Island compare page
2. Majoor vs Dropover compare/section
3. 3-way Boring Notch vs NotchNook vs Majoor
4. More /compare rows (NotchNest, ComfyNotch, Droppy, NotchBox) with verified claims
5. Third-party presence: Product Hunt, AlternativeTo, roundup pitches, GitHub README links
6. Teleprompter rival comparison (NotchPrompter, CueNotch, Notchie, PromptCam)
