# Cluster findings (pass 4)

Pass 4: loop3 cluster.json + keyword-discovery.json + crawl-summary.json (13 pages, live titles/H1s) + site source check; 0 WebSearches (SERP observations carried from pass 3); no volume/difficulty/position data; autocomplete not used

Volume, difficulty score and position are null (no paid data).

## Keyword Opportunity Table
| keyword | cluster | intent | difficulty | opp | action | target |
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

## Content Gap Matrix
| topic | type | stage | status | priority | effort |
|---|---|---|---|---|---|
| Majoor vs Vibe Island | competitor comparison | consideration | open | high | low |
| Codex setup and limits | documentation | consideration | partly covered | high | low |
| Boring Notch vs NotchNook vs Majoor (3-way) | competitor comparison | consideration | open | medium | medium |
| Claude Code notifications on Mac (hooks vs notch) | informational | awareness | mostly covered | medium | medium |
| What can you do with the MacBook notch | informational | awareness | covered | low | medium |
| Majoor vs Dropover (file shelf) | competitor comparison | consideration | open | medium | low |
| Clipboard history, Notes, Timer pages | feature coverage | consideration | partly covered | high | low |
| Claude Code/Codex usage meter | feature coverage | consideration | covered | low | low |
| More competitors on /compare (NotchNest, NotchBox, MacNotch, Alcove) | competitor comparison | consideration | partly covered | medium | low |
| FAQ/HowTo/SoftwareApplication schema and PAA blocks | technical/on-page | all | partly covered | medium | low |
| Third-party presence (Product Hunt, AlternativeTo, roundups) | off-site | consideration | open | medium | medium |
| Teleprompter comparison (NotchPrompter, CueNotch, Notchie, PromptCam) with tested screen-share hiding | competitor comparison | consideration | open | medium | low |
| Homepage FAQ-to-page spin-offs (Intel/no-notch, not notarized, dictation) | informational | consideration | partly covered | medium | low |

## Cannibalization
- /docs/claude-code-setup vs /features/agent-alerts: OK: setup vs notifications intent separated in titles and H1s. Keep cross-link with 'set up' anchor
- / vs /compare: OK: home = 'free macbook notch app', compare = 'best notch apps'
- /compare vs /compare/boring-notch vs /compare/notchnook: Resolved: both compare pages now use 'X Alternative: Majoor vs X'; /compare owns 'best notch apps'. Low risk. Keep each page's body focused on its competitor
- /features vs homepage feature grid: Low risk: 'what can the notch do' now lives on /features (H2 present), homepage is 'free MacBook notch app'. Watch that /features H2 vs homepage tiles don't duplicate verbatim
- /features/teleprompter vs /compare/boring-notch: Low risk: different head terms

## PAA / Questions
- What is the best free notch app for Mac? (answered: True; autocomplete_or_forum)
- Is Boring Notch really free? (answered: True; autocomplete_or_forum)
- How much does NotchNook cost? (answered: True; autocomplete_or_forum)
- How do I get Claude Code notifications on Mac? (answered: True; autocomplete_or_forum)
- Can I approve Claude Code permission prompts from the notch? (answered: True; inferred_question)
- Does Codex support notch notifications / hooks? (answered: partial; inferred_question)
- How does a notch file shelf work (does it copy files)? (answered: True; inferred_question)
- Can I hide a teleprompter from screen sharing on Mac? (answered: True; autocomplete_or_forum)
- What can you do with the MacBook notch? (answered: True; inferred_question)
- Does Majoor need an OpenAI key? (answered: True; inferred_question)
- Is Majoor safe / what data does it send? (answered: True; inferred_question)
- Does it work on Macs without a notch? (answered: True; inferred_question)

## Competitors
{
 "selection_method": "Organic/App Store/GitHub results across 'best notch app', 'Boring Notch vs NotchNook', and 'Vibe Island Claude Code' queries; pass 2 added agent-notch (Vibe Notch, Coucou, Coder Island, CC-Beeper) and teleprompter (NotchPrompter, CueNotch, Notchie, PromptCam) SERP rivals",
 "dimensions": [
  "pricing",
  "agent (Claude Code/Codex) support",
  "file shelf",
  "teleprompter",
  "voice",
  "open source/proof",
  "dedicated landing/compare pages"
 ],
 "competitors": [
  {
   "name": "NotchNook",
   "pricing": "$25 license or ~$3/mo (per search snippets)",
   "agents": "none noted",
   "shelf": "yes (tray)",
   "voice": "no",
   "proof": "most-recommended in roundups (MacObserver, MacUpdate, Digital Trends)",
   "landing": "strong brand + roundup coverage"
  },
  {
   "name": "Boring Notch",
   "pricing": "free, open source",
   "agents": "none noted",
   "shelf": "yes + AirDrop",
   "voice": "no",
   "proof": "Product Hunt, Korben, GitHub",
   "landing": "repo + aggregators"
  },
  {
   "name": "Vibe Island",
   "pricing": "pay once, proprietary",
   "agents": "Claude Code, Codex, Gemini CLI, Cursor; 25-30 agents claimed",
   "shelf": "no",
   "voice": "no",
   "proof": "dedicated /guides and per-agent pages (vibeisland.app/claude-code, /guides/claude-code-notifications-mac)",
   "landing": "per-agent landing pages and guides"
  }
 ],
 "majoor_position": "Only free app combining shelf + agent alerts + voice + teleprompter; has 13 pages incl. 2 compare pages, but no Vibe Island/Dropover compare, no Codex page, no guides, and no third-party roundup presence (not measured).",
 "added_rivals": {
  "agents": "Vibe Notch, Coucou (MIT), Coder Island (MIT, Claude+Codex), ClaudeNotch (noncommercial), CC-Beeper",
  "teleprompter": "NotchPrompter/NotchPrompt (free OSS), PromptCam, CueNotch (hide = Pro), Notchie ($29.99)",
  "free notch alternatives": "ComfyNotch, NotchNest, Droppy"
 }
}

## Hub/spoke
13-page product site, no blog. Hub /features (spokes agent-alerts, file-shelf, teleprompter, voice) and /compare (boring-notch, notchnook). Missing spokes: productivity (clipboard/notes/timers), vibe-island/agent compare, dropover. Hub lists spokes only; no full cluster plan

Boring Notch compare retitled with 'Alternative'; /features has 'What can you do with the MacBook notch?' section; agent-alerts has hooks/notifier comparison sections; still no Vibe Island/Dropover/3-way compare pages, no clipboard/notes/timer pages, FAQPage only on homepage (compare/features/agent-alerts schema: Breadcrumb+WebPage/ItemList/CollectionPage)
