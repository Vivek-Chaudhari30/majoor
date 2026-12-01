# Keyword and Gap Findings: majoor.vercel.app

data_source: WebSearch (8 queries; no autocomplete). Volume, difficulty score and position are null (no measured tool). Difficulty and opportunity are qualitative. Full rows in cluster.json.

## Keyword Opportunity Table (20 rows)
| Keyword | Cluster | Intent | Est. diff | Opp. | Action | Target |
|---|---|---|---|---|---|---|
| best notch app for mac | category | commercial | high | medium | strengthen H1/intro; list on directories | / |
| free notch app for mac | category | commercial | medium | high | "free" in title/H1 | / |
| open source notch app mac | category | commercial | medium | high | GitHub link, SoftwareApplication schema | / |
| macbook notch dynamic island app | category | commercial | high | medium | use phrase in hero/FAQ | / |
| super notch | brand | nav | low | medium | keep tagline | / |
| NotchNook alternative free | comparison | commercial | medium | high | new compare page | /compare |
| boring notch alternative | comparison | commercial | low | high | compare section | /compare |
| alcove alternative mac | comparison | commercial | low | medium | compare section | /compare |
| notchnook vs alcove vs boring notch | comparison | commercial | medium | medium | comparison table | /compare |
| notch teleprompter mac | teleprompter | commercial | medium | high | feature page | /features/teleprompter |
| free teleprompter mac | teleprompter | commercial | medium | medium | same | /features/teleprompter |
| mac notch now playing music controls | media | commercial | high | low | homepage mention only | / |
| mac notch timer pomodoro | timer | commercial | medium | medium | homepage copy | / |
| claude code notification mac | agent alerts | info/comm | medium | high | feature page | /features/agent-alerts |
| claude code notch | agent alerts | commercial | low | high | same | /features/agent-alerts |
| codex cli notification when done | agent alerts | info | low | medium | same (not SERP-verified) | /features/agent-alerts |
| claude code needs permission alert | agent alerts | info | low | medium | FAQ | /features/agent-alerts |
| mac voice assistant hold key open apps | voice | commercial | low | medium | voice section | / |
| notch app for mac without notch | compatibility | info | low | medium | FAQ (verify behaviour) | / |
| keep mac awake notch | keep awake | commercial | high | low | no page (Amphetamine, caffeinate dominate) | / |

## PAA / Questions
Fallback: question-mining (live PAA hidden; no autocomplete). source_type is mixed, see cluster.json (12 questions). Key unanswered: free alternative to NotchNook; works without a notch; Claude Code finish/permission alerts; does the installer edit ~/.claude/settings.json and can it be undone; teleprompter hidden in screen share; OpenAI key/privacy; permissions; macOS version; updates.

## Competitor snapshot
Selection: recurring results across free/alternative/comparison queries.
- NotchNook: paid (about $25 lifetime or $3/mo per press), productivity and file shelf, works on non-notch Macs.
- Boring Notch: free OSS, music-first, minimal feature set per reviewers.
- Alcove: paid, animation polish.

Dimensions: they have multi-page or App Store presence and press/Product Hunt/AlternativeTo proof, while Majoor has 1 URL and none observed. Majoor's assets are the interactive demo, free/OSS pricing, and a unique combination (agent alerts + teleprompter + voice). Agent-alert rivals (Vibe Island, ClaudeNotch) are single-purpose. Teleprompter rivals: Notchie (paid), CueNotch, NotchPrompter (OSS).

## Content Gap Matrix
| Topic | Type | Stage | Format | Priority | Effort |
|---|---|---|---|---|---|
| Compare vs NotchNook/Boring Notch/Alcove | comparison | consideration | /compare | high | low |
| Claude Code/Codex alerts | feature/how-to | awareness | /features/agent-alerts | high | medium |
| FAQ + FAQPage schema | FAQ | decision | on-page | high | low |
| Directory/Product Hunt/GitHub topics | off-site | awareness | listings | high | low |
| Teleprompter | feature | awareness | /features/teleprompter | medium | medium |
| Changelog | trust | retention | /changelog | medium | low |
| Voice + privacy | trust | decision | section or /privacy | medium | low |

## Minimal architecture
/ (with FAQ), /compare, /features/agent-alerts, /features/teleprompter, /changelog; optional /privacy. Add sitemap.xml and robots.txt (currently absent). Hub/spoke and cannibalization: n/a (single URL; keep one primary keyword per page).
