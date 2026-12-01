# Cluster & Keyword Gap Findings

Data: keyword-discovery.json (unmeasured) + 4 WebSearches. Volume, difficulty, position are null (no measured source).

## Keyword Opportunity Table

| keyword | cluster | intent | est_difficulty | opportunity | serp_features | action | target_url |
|---|---|---|---|---|---|---|---|
| notch app for mac | Category | Commercial | high | medium | Roundups (MacObserver, MacUpdate), App Store listings, AlternativeTo | Keep homepage as the category page; add 'free, open source' proof | https://majoor.vercel.app/ |
| best notch apps for mac | Compare | Commercial | high | medium | Listicles, App Store | Hub /compare targets this; add dated update line and verified Alcove row | https://majoor.vercel.app/compare |
| macbook notch app free | Category | Commercial | medium | high | App Store, AlternativeTo, GitHub | Lead homepage/compare with free + open source; add GitHub link as proof | https://majoor.vercel.app/ |
| free open source notch app mac | Category | Commercial | medium | high | GitHub repos, AlternativeTo | Add open-source section/license/GitHub link on homepage | https://majoor.vercel.app/ |
| notchnook alternative | Compare | Commercial | medium | high | AlternativeTo, Product Hunt, SourceForge | Own this with the spoke; add price/license/feature table with sources | https://majoor.vercel.app/compare/notchnook |
| notchnook vs majoor | Compare | Commercial | low | high | none expected | Keep H1/title on 'Majoor vs NotchNook' | https://majoor.vercel.app/compare/notchnook |
| boring notch alternative | Compare | Commercial | medium | medium | GitHub, AlternativeTo | Add 'alternative' phrasing to H2 and meta | https://majoor.vercel.app/compare/boring-notch |
| majoor vs boring notch | Compare | Commercial | low | medium | none expected | Keep | https://majoor.vercel.app/compare/boring-notch |
| alcove vs notchnook / alcove alternative | Compare | Commercial | medium | high | AlternativeTo, reviews (iMore, TechRadar) | No Alcove spoke: verify facts, then add /compare/alcove | https://majoor.vercel.app/compare |
| claude code notifications mac | Agents | Informational/Commercial | medium | high | DEV posts, vendor guides (vibeisland.app), GitHub notch repos | Strengthen with working-hook screenshot and allow/deny demo | https://majoor.vercel.app/features/agent-alerts |
| claude code permission prompt notification | Agents | Informational | medium | high | Blog posts, docs | Answer directly in docs page; link from agent-alerts | https://majoor.vercel.app/docs/claude-code-setup |
| codex notifications mac | Agents | Informational | low | high | vendor guide, few | Add Codex-specific section/H2 (hooks.json, no Notification hook) | https://majoor.vercel.app/features/agent-alerts |
| claude code notch | Agents | Commercial | medium | high | GitHub (Vibe Notch, ClaudeNotch, Coucou) | Differentiate: answer from notch, usage meter, free | https://majoor.vercel.app/features/agent-alerts |
| approve claude code from notch | Agents | Commercial | low | medium | GitHub repos | Include in agent-alerts H2 and docs | https://majoor.vercel.app/features/agent-alerts |
| mac notch file shelf / drag and drop shelf | Shelf | Commercial | medium | medium | App Store, Droppy, Yoink | Add comparison to Yoink/Droppy; show AirDrop and expiry | https://majoor.vercel.app/features/file-shelf |
| mac notch teleprompter | Teleprompter | Commercial | low | high | few dedicated pages | Add demo gif and use-case (Zoom eye contact) | https://majoor.vercel.app/features/teleprompter |
| free teleprompter app mac | Teleprompter | Commercial | high | medium | App Store, Teleprompter Premium | Position as free/under-camera | https://majoor.vercel.app/features/teleprompter |
| mac push to talk voice assistant | Voice | Commercial | medium | medium | Apps, YouTube | Clarify OpenAI key/cost and privacy | https://majoor.vercel.app/features/voice |
| voice control mac open apps hotkey | Voice | Informational | high | low | Apple docs | Lower priority | https://majoor.vercel.app/features/voice |
| how to use macbook notch | Informational | Informational | medium | medium | Listicles, Apple forums, PAA | New guide: make the notch useful | https://majoor.vercel.app/features |
| how to install majoor / permissions accessibility | Docs | Navigational/Informational | low | medium | none | Keep; add troubleshooting for hotkey permission | https://majoor.vercel.app/docs/install |
| majoor changelog / release notes | Brand | Navigational | low | low | none | Keep | https://majoor.vercel.app/changelog |
| is majoor safe / privacy | Brand | Informational | low | medium | none | Link from install and voice | https://majoor.vercel.app/privacy |

search_volume, difficulty_score, current_position = null for all rows.

## PAA / Questions (question-mining fallback)

| question | source_type | intent | stage | answered_on_site | target | format |
|---|---|---|---|---|---|---|
| What is the best notch app for Mac? | autocomplete_or_forum | Commercial | Consideration | partial | https://majoor.vercel.app/compare | list + table |
| How do I make the MacBook notch useful? | autocomplete_or_forum | Informational | Awareness | partial | https://majoor.vercel.app/features | guide |
| Is there a free alternative to NotchNook? | inferred_question | Commercial | Consideration | yes | https://majoor.vercel.app/compare/notchnook | comparison table |
| Is Boring Notch safe / how does it compare? | inferred_question | Commercial | Consideration | yes | https://majoor.vercel.app/compare/boring-notch | comparison table |
| Does Alcove cost money? | inferred_question | Commercial | Consideration | partial (unverified) | https://majoor.vercel.app/compare | table row |
| How do I get Claude Code permission notifications on Mac? | inferred_question | Informational | Consideration | yes | https://majoor.vercel.app/docs/claude-code-setup | step list |
| Can I approve Claude Code prompts from the notch? | inferred_question | Commercial | Consideration | yes | https://majoor.vercel.app/features/agent-alerts | feature page |
| Does Codex support notifications/hooks? | inferred_question | Informational | Consideration | partial | https://majoor.vercel.app/features/agent-alerts | section |
| How do I use the MacBook notch as a file shelf / AirDrop? | inferred_question | Informational | Consideration | yes | https://majoor.vercel.app/features/file-shelf | feature page |
| Do I need an OpenAI key for voice? | inferred_question | Informational | Decision | yes | https://majoor.vercel.app/features/voice | short answer |
| Why do I need Accessibility permission? | inferred_question | Informational | Decision | yes | https://majoor.vercel.app/docs/install | docs |
| Does Majoor work on Macs without a notch? | inferred_question | Informational | Decision | unknown | https://majoor.vercel.app/docs/install | short answer |
| Why does the MacBook have a notch? | autocomplete_or_forum | Informational | Awareness | no | None | skip, low relevance |

## Competitor Snapshot

Selection: Organic and roundup results for 'best notch app for Mac', 'NotchNook alternative free', 'Alcove Mac notch app'; plus site's own /compare claims. Verified only via search snippets, not deep fetches.

- **NotchNook**: Paid (one-time ~US$25 per iMore headline/older article; SourceForge listing says free, conflicting). Most-cited 'best' in roundups (MacObserver, MacUpdate). Has shelf/tray, widgets, music. Heavy third-party coverage.
- **Boring Notch**: Free, open source, GitHub. Music, shelf, calendar. Named by AlternativeTo as free option. No known coding-agent alerts or teleprompter (unverified).
- **Alcove**: Paid one-time, proprietary (AlternativeTo); Dynamic-Island animations, live activities, HUDs, lock screen, AirPods/battery. Homebrew cask 1.2.5, macOS 14+. Majoor's /compare admits Alcove unverified.
- **Majoor (target)**: 13 pages, 12 identical sitewide outlinks, unique titles, BreadcrumbList on all inner pages, no competitor-style third-party reviews found. Unique: Claude Code/Codex answer-from-notch, teleprompter, voice, free + open source.

Agent-notch niche has GitHub projects: Vibe Notch, ClaudeNotch, Notch So Good, Coucou, plus vendor guide vibeisland.app. Majoor needs a differentiator vs these on agent-alerts.

## Content Gap Matrix

| topic | type | stage | why | format | priority | effort |
|---|---|---|---|---|---|---|
| Alcove comparison (verified) | Competitor/commercial | Consideration | Alcove is a named competitor on /compare with unverified claims; accuracy and a dedicated spoke capture 'alcove alternative' | Spoke page /compare/alcove with sourced table | high | low |
| Third-party proof (GitHub stars, license, reviews, demo video) | E-E-A-T | Consideration | Roundups dominate SERPs; no external citations of Majoor found | Homepage proof block + GitHub link + submit to AlternativeTo/Product Hunt/MacUpdate | high | medium |
| Claude Code vs Codex hook behaviour and troubleshooting | Informational depth | Consideration | Competes with DIY hook blogs and GitHub notch apps; docs and feature page overlap in titles | Docs troubleshooting section; separate intent: feature=why, docs=how | high | medium |
| How to use / make the MacBook notch useful | Top-of-funnel | Awareness | Large question set (hide, use, customize) with no matching page | Guide /guides/make-notch-useful | medium | medium |
| Notch for Macs without a notch / compatibility | Pre-purchase objection | Decision | Unanswered question on site (unverified) | Section in /docs/install | medium | low |
| Teleprompter use-case page (Zoom/recording) | Use case | Consideration | Low competition niche | Extend /features/teleprompter with demo and use cases | medium | low |
| Voice cost/privacy (OpenAI key, what is sent) | Trust | Decision | Bring-your-own-key friction | Section in /features/voice linking /privacy | medium | low |
| Shelf vs Yoink/Droppy | Competitor | Consideration | Shelf SERP is standalone apps | Comparison section in /features/file-shelf | low | low |

## Hub/Spoke and Cannibalization

- **CL-1 (medium) Hub-and-spoke structure is sound but link evidence is sitewide-only**: Crawl shows every page has exactly 12 outlinks and 12 inlinks (identical nav/footer set); source grep shows few contextual links (e.g. /compare/notchnook 2, /docs/claude-code-setup 2). Fix: Add contextual links: features spokes to /docs/install and relevant /compare spoke; docs/claude-code-setup <-> /features/agent-alerts; each compare spoke to the matching feature page and back to /compare hub with descriptive anchors.
- **CL-2 (medium) Cannibalization: /docs/claude-code-setup vs /features/agent-alerts**: keyword-discovery flags 'claude code', 'claude code codex', 'code codex' in both H1 and title. Fix: Split intent: agent-alerts = product/benefit ('Claude Code & Codex notifications in your notch'), docs = how-to ('Set up hooks'). Make docs title lead with 'Setup', cross-link both, and keep the primary query on agent-alerts.
- **CL-3 (low) /compare hub vs /compare/* spokes: low risk, keep roles distinct**: 'notch apps' shared by /compare and /compare/boring-notch; 'majoor vs' shared by both spokes; 'free notch' by boring-notch and teleprompter. Fix: Hub targets 'best notch apps for mac' (multi-product); spokes target 'X alternative' / 'majoor vs X'. Don't repeat the full table in spokes; link to hub. Keep teleprompter off 'free notch' generic phrasing.
- **CL-4 (high) Alcove covered with unverified claims and no spoke**: /compare says 'We haven't verified its full feature list'; search shows Alcove is a well-covered paid competitor. Fix: Verify against tryalcove.com, correct the table, then add /compare/alcove and link from hub.
- **CL-5 (medium) Weak external authority and unmeasured metrics**: No Majoor results in notch roundups; volume, difficulty and position all null (no GSC/DataForSEO). Fix: Connect GSC after indexing; pursue listings on AlternativeTo, Product Hunt, MacUpdate, awesome-lists. Note existing FAQPage on homepage; do not add FAQPage/HowTo elsewhere.
- **CL-6 (low) Informational top-of-funnel gap**: Mined questions (how to use/hide/customize MacBook notch) have no page. Fix: One guide under /guides linking to /features and /compare, targeting 'how to use macbook notch'.
- **CL-7 (low) Discovery keywords are on-site n-gram noise in places**: 'code and codex', 'talk voice', 'majoor vs' arose from n-grams; autocomplete gave mostly iPhone-notch noise. Fix: Treat n-gram clusters as vocabulary, not demand; validate with GSC.