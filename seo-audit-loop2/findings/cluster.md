# Cluster / Keyword Gap Findings (pass 2, majoor.vercel.app)

Pass 2: loop1 cluster.json + keyword-discovery.json + crawl-summary.json + live source titles; 3 WebSearches (claude code notch approve, notch teleprompter, boring notch alternative); no volume/difficulty/position data; autocomplete not used

## Keyword Opportunity Table (volume/difficulty/position = null; qualitative only)

| keyword | cluster | intent | difficulty | opportunity | action | target |
|---|---|---|---|---|---|---|
| best notch apps for mac | notch-apps | commercial | high | medium | Covered on-site: /compare is titled 'Best Notch Apps for Mac Compared (2026)' with 4-app table (Majoor, NotchNook, Boring Notch, Alcove). Next: off-site roundup pitches; add more rows (ComfyNotch, NotchNest, Droppy) | https://majoor.vercel.app/compare |
| macbook notch app free | notch-apps | commercial | medium | high | Strengthen homepage/compare 'free, open source' framing | https://majoor.vercel.app/ |
| boring notch alternative | notch-apps | commercial | medium | high | Page exists with matching title; add FAQPage/Table markup and an explicit 'alternative' H2; AlternativeTo listing is the main SERP rival | https://majoor.vercel.app/compare/boring-notch |
| notchnook alternative free | notch-apps | commercial | medium | high | Page exists ('NotchNook Alternative: Majoor vs NotchNook'); keep price lead; refresh prices | https://majoor.vercel.app/compare/notchnook |
| boring notch vs notchnook | notch-apps | commercial | medium | medium | New 3-way compare page including Majoor | https://majoor.vercel.app/compare/boring-notch-vs-notchnook (new) |
| notchnest / notchbox / macnotch alternative | notch-apps | commercial | low | medium | Alcove now in /compare table; NotchNest, ComfyNotch, Droppy (listed as top free/open-source alternatives on AlternativeTo) still missing | https://majoor.vercel.app/compare |
| how to use macbook notch | notch-apps | informational | medium | medium | New guide: 'What can you do with the MacBook notch' | https://majoor.vercel.app/guides/macbook-notch-uses (new) |
| claude code notifications mac | agents | informational | medium | high | Page title updated (notifications framing). SERP now also shows Vibe Notch, Coucou, Coder Island, CC-Beeper, ccnotifs: add 'vs hook scripts / vs other notch tools' section and FAQ/HowTo schema | https://majoor.vercel.app/features/agent-alerts |
| claude code permission prompt notch approve deny | agents | commercial | medium | high | Higher competition than pass 1: Vibe Notch, Coucou, ClaudeNotch, Coder Island, CC-Beeper all target it. Difficulty raised to medium; differentiate on Always-allow, typed deny reason, AskUserQuestion answers, unattended 30 s timeout | https://majoor.vercel.app/features/agent-alerts |
| codex notifications mac | agents | informational | low | high | Partly covered: /docs/claude-code-setup title now names Codex hooks. Still no standalone Codex page; Coder Island also targets Codex. Add Codex H2 + FAQ (no Notification hook) before splitting a page | https://majoor.vercel.app/docs/claude-code-setup (extend) or /docs/codex-setup (new) |
| vibe island alternative free open source | agents | commercial | medium | high | New compare page: Majoor vs Vibe Island (free/open vs pay-once) | https://majoor.vercel.app/compare/vibe-island (new) |
| claude code usage limit meter mac | agents | informational | low | medium | Usage meter documented inside /docs/claude-code-setup (section); standalone page still optional | https://majoor.vercel.app/docs/claude-code-setup#usage-meter (covered); /features/agent-usage optional |
| mac notch file shelf | shelf | commercial | medium | high | Compare vs Dropover; emphasize bounded 1GB cache, referenced-not-copied files | https://majoor.vercel.app/features/file-shelf |
| dropover alternative free | shelf | commercial | medium | medium | New compare page or section Majoor vs Dropover | https://majoor.vercel.app/compare/dropover (new) |
| notch teleprompter mac free | teleprompter | commercial | medium | high | Page title now 'Free Notch Teleprompter for Mac (Under the Camera)'. SERP competitors NotchPrompter/NotchPrompt (free OSS), PromptCam, CueNotch (hiding is paid), Notchie ($29.99). Add comparison table; verify hide-from-capture claim per app (Loom caveat reported) | https://majoor.vercel.app/features/teleprompter |
| hide teleprompter from screen recording mac | teleprompter | informational | low | medium | Covered on teleprompter page (Recording mode); add a dedicated H2 + tested-apps list (Zoom, OBS, Loom, QuickTime) | https://majoor.vercel.app/features/teleprompter |
| push to talk dictation mac free | voice | commercial | high | medium | Add dictation (hold ⌃⌥⇧) section; frame as bonus not core; note OpenAI key required | https://majoor.vercel.app/features/voice |
| mac voice assistant open apps by voice | voice | commercial | high | low | Low priority; keep as feature page | https://majoor.vercel.app/features/voice |
| macos notch clipboard history free | clipboard | commercial | medium | medium | New feature page for clipboard (+ notes, timer) | https://majoor.vercel.app/features/clipboard (new) |
| majoor install / setup accessibility permission | brand | navigational | low | low | Docs/install exists with Macs-without-notch section; add FAQPage schema for Accessibility re-grant, mic | https://majoor.vercel.app/docs/install |
| droppy / comfynotch / notchnest alternative (open-source notch apps) | notch-apps | commercial | low | medium | Add rows to /compare table; list Majoor on AlternativeTo | https://majoor.vercel.app/compare |
| macbook notch app without notch / external display | notch-apps | informational | low | low | Covered by /docs/install#no-notch; add to homepage FAQ | https://majoor.vercel.app/docs/install#no-notch |

## PAA / Questions (question-mining fallback; live PAA not visible)

| question | source_type | funnel | answered | target |
|---|---|---|---|---|
| What is the best free notch app for Mac? | autocomplete_or_forum | consideration | True | https://majoor.vercel.app/compare |
| Is Boring Notch really free? | autocomplete_or_forum | consideration | True | https://majoor.vercel.app/compare/boring-notch |
| How much does NotchNook cost? | autocomplete_or_forum | consideration | True | https://majoor.vercel.app/compare/notchnook |
| How do I get Claude Code notifications on Mac? | autocomplete_or_forum | awareness | True | https://majoor.vercel.app/features/agent-alerts |
| Can I approve Claude Code permission prompts from the notch? | inferred_question | consideration | True | https://majoor.vercel.app/features/agent-alerts |
| Does Codex support notch notifications / hooks? | inferred_question | consideration | partial | https://majoor.vercel.app/docs/claude-code-setup |
| How does a notch file shelf work (does it copy files)? | inferred_question | consideration | True | https://majoor.vercel.app/features/file-shelf |
| Can I hide a teleprompter from screen sharing on Mac? | autocomplete_or_forum | consideration | True | https://majoor.vercel.app/features/teleprompter |
| What can you do with the MacBook notch? | inferred_question | awareness | False | https://majoor.vercel.app/guides/macbook-notch-uses (new) |
| Does Majoor need an OpenAI key? | inferred_question | decision | True | https://majoor.vercel.app/docs/install |
| Is Majoor safe / what data does it send? | inferred_question | decision | True | https://majoor.vercel.app/privacy |
| Does it work on Macs without a notch? | inferred_question | decision | True | https://majoor.vercel.app/docs/install#no-notch |

## Competitor snapshot

Organic/App Store/GitHub results across 'best notch app', 'Boring Notch vs NotchNook', and 'Vibe Island Claude Code' queries; pass 2 added agent-notch (Vibe Notch, Coucou, Coder Island, CC-Beeper) and teleprompter (NotchPrompter, CueNotch, Notchie, PromptCam) SERP rivals

- NotchNook: $25 license or ~$3/mo (per search snippets); agents: none noted; shelf: yes (tray); proof: most-recommended in roundups (MacObserver, MacUpdate, Digital Trends)
- Boring Notch: free, open source; agents: none noted; shelf: yes + AirDrop; proof: Product Hunt, Korben, GitHub
- Vibe Island: pay once, proprietary; agents: Claude Code, Codex, Gemini CLI, Cursor; 25-30 agents claimed; shelf: no; proof: dedicated /guides and per-agent pages (vibeisland.app/claude-code, /guides/claude-code-notifications-mac)
- Added rivals (agents): Vibe Notch, Coucou (MIT), Coder Island (MIT, Claude+Codex), ClaudeNotch (noncommercial), CC-Beeper
- Added rivals (teleprompter): NotchPrompter/NotchPrompt (free OSS), PromptCam, CueNotch (hide = Pro), Notchie ($29.99)
- Added rivals (free notch alternatives): ComfyNotch, NotchNest, Droppy

## Content Gap Matrix

| topic | type | stage | priority | effort | on-site status | note |
|---|---|---|---|---|---|---|
| Majoor vs Vibe Island | competitor comparison | consideration | high | low | open | No Vibe Island mention anywhere on site; SERP now also has open-source Vibe Notch/Coucou/Coder Island: consider one 'Claude Code notch apps compared' page instead |
| Codex setup and limits | documentation | consideration | high | low | partly covered | Codex hooks in /docs/claude-code-setup title/description; dedicated section/FAQ on Codex limits still advisable |
| Boring Notch vs NotchNook vs Majoor (3-way) | competitor comparison | consideration | medium | medium | open |  |
| Claude Code notifications on Mac (hooks vs notch) | informational | awareness | high | medium | partly covered | agent-alerts retitled around notifications; hooks-vs-notch comparison and HowTo schema not confirmed |
| What can you do with the MacBook notch | informational | awareness | medium | medium | open | No /guides section; /features is the nearest page |
| Majoor vs Dropover (file shelf) | competitor comparison | consideration | medium | low | open | No Dropover mention on site |
| Clipboard history, Notes, Timer pages | feature coverage | consideration | medium | medium | partly covered | Clipboard listed on /features; no dedicated pages |
| Claude Code/Codex usage meter | feature coverage | consideration | low | low | covered | Section in /docs/claude-code-setup and listed on features; standalone page optional/low |
| More competitors on /compare (NotchNest, NotchBox, MacNotch, Alcove) | competitor comparison | consideration | medium | low | partly covered | Alcove added; NotchNest, ComfyNotch, Droppy still missing |
| FAQ/HowTo/SoftwareApplication schema and PAA blocks | technical/on-page | all | medium | low | partly covered | FAQPage + SoftwareApplication on homepage, FAQ section on claude-code-setup; compare/feature pages only WebPage/BreadcrumbList |
| Third-party presence (Product Hunt, AlternativeTo, roundups) | off-site | consideration | medium | medium | open | off-site; AlternativeTo is the dominant SERP for 'boring notch alternative' |
| Teleprompter comparison (NotchPrompter, CueNotch, Notchie, PromptCam) with tested screen-share hiding | competitor comparison | consideration | medium | low | open |  |

## Cannibalization re-check

- /docs/claude-code-setup vs /features/agent-alerts: Set Up Claude Code & Codex Hooks: Majoor Setup Guide / Claude Code & Codex Notifications in Your Mac Notch -> resolved at title level (setup/how-to vs notifications/benefit). Residual: both H1s start 'Claude Code & Codex'; acceptable, keep agent-alerts as the 'notifications' target and setup as the 'hooks/setup' target; link agent-alerts -> setup with 'set up' anchor
- /compare/boring-notch vs /features/teleprompter: Majoor vs Boring Notch: Free Notch Apps Compared / Free Notch Teleprompter for Mac (Under the Camera) -> low risk: different head terms (comparison vs teleprompter); 'Free Notch' shared only as modifier. Optionally drop 'Free' from teleprompter title only if it ever outranks the compare page for 'boring notch alternative'
- /compare vs /compare/boring-notch vs /compare/notchnook: Best Notch Apps for Mac Compared (2026) | Majoor / Majoor vs Boring Notch: Free Notch Apps Compared -> fine: hub targets 'best', spokes target 'X alternative'; boring-notch title lacks 'alternative' keyword

## Hub/spoke

Site is small product site (13 pages); hubs: /features (spokes: agent-alerts, file-shelf, teleprompter, voice) and /compare (boring-notch, notchnook). New spokes recommended above. No blog, so no full cluster plan.

Compare hub retitled and includes Alcove; claude-code-setup and agent-alerts titles differentiated; docs/install has no-notch section; usage meter and Codex covered in setup doc; still no Vibe Island/Dropover/Codex-specific pages, no guides, FAQ schema only on homepage