# Keyword Clusters and Gaps: majoor.vercel.app

Data source: WebSearch (10 queries, no autocomplete). Volume, difficulty score and current position are null; est_difficulty and opportunity are qualitative.

## Keyword Opportunity Table

| # | Keyword | Cluster | Intent | Est. difficulty | Opportunity | SERP features | Action | Target URL |
|---|---|---|---|---|---|---|---|---|
| 1 | claude code notifications mac | Agent alerts | informational/commercial | medium | high | blog/dev guides, vendor guide (vibeisland), PyPI/GitHub tools | Optimize existing page; add a hooks-vs-notch explainer section | /features/agent-alerts |
| 2 | claude code notification when done | Agent alerts | informational | medium | high | dev.to/blog how-tos, gists | Add 'how to get notified' guide targeting the how-to query | /blog/claude-code-notifications-mac (new) or /docs/claude-code-setup |
| 3 | codex cli notification mac | Agent alerts | informational | low-medium | high | OpenAI community threads, GitHub issues, vendor guide | New how-to page covering notify key vs hooks vs Majoor | /docs/codex-setup (new) |
| 4 | claude code stop hook notification | Agent alerts | informational | low-medium | medium | blogs, docs, gists | Add hook snippet + explanation to setup doc | /docs/claude-code-setup |
| 5 | claude code permission prompt notification | Agent alerts | informational | low | medium | dev.to posts | Section on PermissionRequest hook and answer-from-notch | /features/agent-alerts |
| 6 | vibe island alternative | Agent alerts / comparison | commercial | low-medium | medium | vendor pages; no neutral comparison seen | New comparison page (notch-based agent monitor, free/open source) | /compare/vibe-island (new) |
| 7 | notch app for mac | Notch apps (head) | commercial | high | medium | App Store listings dominate, Setapp, review sites | Keep homepage as target; strengthen with comparison hub links | / |
| 8 | best notch apps for mac | Notch apps (head) | commercial | high | medium | listicles (MacObserver, MacUpdate), AlternativeTo | Refresh hub with dated criteria table and honest pros/cons | /compare |
| 9 | free macbook notch app | Notch apps (head) | commercial | medium | high | App Store, GitHub, listicles | Lead with free/MIT in title and hub copy | / |
| 10 | open source macos notch app | Notch apps (head) | commercial | medium | high | GitHub repos (Atoll, DynamicNotch, NotchIsland, Boring Notch) | Add 'open source notch apps compared' section; license column (MIT vs GPL) | /compare |
| 11 | boring notch alternative | Comparison | commercial | medium | high | AlternativeTo pages, GitHub forks, Product Hunt | Retitle/H1 with 'alternative' phrasing; keep honest | /compare/boring-notch |
| 12 | notchnook alternative free | Comparison | commercial | medium | high | AlternativeTo, MacUpdate and MacObserver affiliate comparisons | Already targeted; add pricing table (NotchNook paid) and screenshots | /compare/notchnook |
| 13 | alcove alternative mac | Comparison | commercial | medium | medium | AlternativeTo (Alcove top alt for most apps) | New comparison page | /compare/alcove (new) |
| 14 | notchnook vs alcove vs boring notch | Comparison | commercial | medium | medium | AlternativeTo, MacUpdate, MacObserver | Add three-way table on hub; do not make a separate page yet | /compare |
| 15 | atoll vs boring notch (open source notch apps) | Comparison | commercial | low-medium | low-medium | GitHub repos only | Cover Atoll/DynamicNotch in hub table | /compare |
| 16 | notch teleprompter mac | Teleprompter | commercial | medium | high | App Store (Notchie, CueNotch), NotchPrompter (MIT), Korben, heise | Add free vs paid/screen-share visibility comparison and demo | /features/teleprompter |
| 17 | free teleprompter mac under camera | Teleprompter | informational/commercial | medium | high | App Store, Product Hunt, GitHub | Use eye-contact framing; add 'how to use for Zoom/recording' steps | /features/teleprompter |
| 18 | push to talk voice assistant mac | Voice | commercial | medium | medium | Apple Voice Control docs, dictation apps, OpenClaw docs | Clarify 'open apps/URLs by voice' vs dictation; mention BYO OpenAI key | /features/voice |
| 19 | open apps by voice mac | Voice | informational | medium | medium | Apple Voice Control support pages | Add Voice Control vs Majoor explainer to voice page | /features/voice |
| 20 | macbook notch file shelf airdrop | File shelf | informational/commercial | medium | high | NotchDrop, NotchNook, NotchBox, DropNotch, Dropover | Add comparison snippet vs NotchDrop/Dropover | /features/file-shelf |
| 21 | notch clipboard history mac | Utilities | commercial | medium | medium | NotchNest, NotchThings listings | Add clipboard/notes feature section or page | /features (new /features/clipboard) |
| 22 | notch timer pomodoro mac | Utilities | commercial | medium | low-medium | NotchNest, NotchThings | Fold into features hub; low priority | /features |
| 23 | how to install unsigned mac app permissions accessibility majoor | Docs / branded | navigational/informational | low | medium | none observed | Keep install doc; add troubleshooting FAQ (Gatekeeper, Accessibility re-grant) | /docs/install |

Other fields (search_volume, difficulty_score, current_position = null; current_ranking = unchecked) are in cluster.json.

## PAA / Questions

Live Google PAA boxes are hidden from WebSearch. All questions are a question-mining fallback (how/what/is/does searches, forum/community titles seen in SERPs, plus keyword_discover.py inferred_question output). None is a verified live_serp_paa.

| Question | source_type | Intent | Stage | On site | Target | Format |
|---|---|---|---|---|---|---|
| How do I get notified when Claude Code finishes a task on Mac? | autocomplete_or_forum | informational | awareness | yes | /features/agent-alerts | how-to/list |
| Does Claude Code show a desktop notification in Terminal.app? | autocomplete_or_forum | informational | awareness | partial | /docs/claude-code-setup | short answer |
| How do I make Codex CLI send a notification when it is done? | autocomplete_or_forum | informational | awareness | partial | /docs/codex-setup (new) | how-to/code snippet |
| What is the best free notch app for Mac? | inferred_question | commercial | consideration | yes | /compare | list |
| Is Boring Notch free? | inferred_question | commercial | consideration | yes | /compare/boring-notch | short answer |
| Is NotchNook free or paid? | inferred_question | commercial | consideration | yes | /compare/notchnook | short answer (NotchNook reported $25 license or $3/mo) |
| What is the best Alcove alternative? | inferred_question | commercial | consideration | no | /compare/alcove (new) | list |
| Does a notch teleprompter show up in Zoom/Loom screen share? | autocomplete_or_forum | informational | consideration | partial | /features/teleprompter | short answer/forum |
| What is the best free teleprompter for Mac? | inferred_question | commercial | consideration | partial | /features/teleprompter | list |
| Can I open apps on Mac with my voice using push-to-talk? | inferred_question | informational | awareness | yes | /features/voice | short answer |
| How do I AirDrop files from the MacBook notch? | autocomplete_or_forum | informational | consideration | yes | /features/file-shelf | how-to |
| Does Majoor work on Macs without a notch? | inferred_question | informational | decision | unverified | /docs/install | short answer |
| Is Majoor safe / what data does it send to OpenAI? | inferred_question | informational | decision | yes | /privacy | short answer |
| Why does the hotkey stop working after reinstall (Accessibility)? | inferred_question | informational | retention | yes | /docs/install | troubleshooting |

## Competitor Snapshot

Selection: Organic and listing results repeatedly surfacing across 'notch app for mac', 'Boring Notch alternative', 'NotchNook vs Boring Notch vs Alcove', and agent-notification queries (WebSearch; first-party sites not fetched, claims come from SERP snippets and are unverified).

| Dimension | NotchNook | Boring Notch | Vibe Island | Majoor |
|---|---|---|---|---|
| landing/comparison pages | Wins third-party listicles (MacObserver, MacUpdate, Digital Trends); owns 'best notch app' framing | Listed on AlternativeTo/Product Hunt/Korben; many GitHub forks dilute branded results | Publishes per-agent guides (claude-code-notifications-mac, codex-notifications-mac) that rank for the agent-notification queries | 13 pages: hub + 2 comparisons + 4 features + 2 docs + changelog + privacy |
| depth/guides | Little first-party guide content seen; coverage is affiliate-style | Music-centric; no agent/voice/teleprompter | Vendor how-to guides = direct competitor to Majoor's Agent alerts | 700-1000 words per page; no blog or per-agent guides yet |
| proof (reviews/listings) | n/a | n/a | n/a | n/a |
| schema | n/a | n/a | n/a | SoftwareApplication and FAQPage present on site (per source) |
| tools/assets | File tray + AirDrop, calendar, media | Music visualizer and controls | Session monitor, jump back to terminal tab | Unique mix: notch + agent alerts + voice + teleprompter + file shelf |
| pricing clarity | Reported $25 license or $3/mo (third-party, unverified) | Free | Not verified | Free, MIT |

Takeaway: Majoor's differentiator is Claude Code/Codex agent alerts plus free/MIT. Vibe Island is the only SERP competitor with dedicated how-to guides in that niche; the notch-app head terms are dominated by App Store listings and AlternativeTo/listicles that are hard to outrank.

## Content Gap Matrix

| Topic | Gap type | Stage | Why | Format | Priority | Effort |
|---|---|---|---|---|---|---|
| Codex CLI notification how-to (notify key, hooks, Majoor) | missing page | awareness | Codex notification queries answered by forums and a vendor guide; Majoor covers Codex only inside a combined doc | How-to doc with config snippets | high | low |
| Claude Code notifications on Mac (hooks vs notch) | depth gap | awareness | Vendor and dev.to guides own the query; Majoor's page is a feature page, not a how-to | Guide + code snippets, link to features/agent-alerts | high | low |
| Majoor vs Vibe Island | missing comparison | consideration | Closest functional competitor for agent alerts; no neutral comparison exists | Comparison page with table | high | medium |
| Majoor vs Alcove / alternatives to Alcove | missing comparison | consideration | Alcove is AlternativeTo's top alternative for most notch apps | Comparison page | medium | medium |
| Open-source notch apps compared (Atoll, DynamicNotch, NotchIsland, Boring Notch, Majoor) | missing page / hub depth | consideration | Open-source intent is served only by GitHub repos; license differences (MIT vs GPL) are a clear angle | Section or page on /compare with license column | high | medium |
| Teleprompter vs Notchie / NotchPrompter / CueNotch | depth gap | consideration | Paid ($29.99 reported) and free competitors; screen-share visibility is a key question | Comparison table + demo clip on teleprompter page | medium | low |
| Voice assistant vs Apple Voice Control and dictation apps | depth gap | awareness | SERP is Apple support and dictation tools; clarify what Majoor does (open apps/URLs, search) | FAQ + comparison block on voice page | medium | low |
| Clipboard history and notes in the notch | missing page | consideration | Competitors (NotchNest, NotchThings) advertise these; Majoor has History/Notes but no dedicated page | Feature page | medium | medium |
| Install troubleshooting (Accessibility re-grant, Gatekeeper, notch-less Macs) | FAQ gap | decision/retention | Reduces drop-off; supports FAQ rich results | FAQ expansion on docs/install | medium | low |
| Third-party proof (AlternativeTo, Product Hunt, GitHub topics, listicle outreach) | off-site authority | consideration | Head terms are won by listings and listicles, not first-party pages | Submissions/outreach | high | medium |
| Blog / guides section | structural | awareness | Needed to host agent how-tos; site currently has docs only | Add /blog or /guides | medium | medium |

## Hub/Spoke
- Hub /features/agent-alerts: /docs/claude-code-setup, /docs/codex-setup (new), /guides/claude-code-notifications-mac (new), /compare/vibe-island (new)
- Hub /compare: /compare/boring-notch, /compare/notchnook, /compare/alcove (new)
- Hub /features: /features/voice, /features/file-shelf, /features/teleprompter, /features/clipboard (new)

## Cannibalization
- Agent-alert queries are split between /features/agent-alerts and /docs/claude-code-setup (both match title/H1 on 'claude code'; keyword_discover flagged it). Assign: features page = 'claude code notifications mac' (commercial/overview), docs page = 'claude code setup/hooks' (how-to). Differentiate titles and H1s.
- 'free notch' appears in titles of /compare/boring-notch and /features/teleprompter; make teleprompter title lead with 'teleprompter' and boring-notch lead with 'alternative'.
- 'mac notch'/'notch apps' appears in /features and /compare titles; /compare = 'best notch apps', /features = capabilities.
