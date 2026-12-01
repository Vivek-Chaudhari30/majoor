# SXO findings: majoor.vercel.app (v2 audit, 2026-12-01)

**SXO Gap Score: 66/100** (separate from SEO Health Score). Per page: homepage 62, /compare/notchnook 78, /compare/boring-notch 70, /features/agent-alerts 68, /features/teleprompter 64.

## Lead finding: page-type mismatches
| Page | Target query | SERP dominant (confidence) | Page type | Severity |
|---|---|---|---|---|
| /features/agent-alerts | claude code notification mac | Tutorial/how-to blogs, GitHub hooks repos (~75%) | Product feature page | HIGH |
| /compare/notchnook | notchnook alternative | Alternatives directories (AlternativeTo, Product Hunt), App Store, reviews (~70%) | 2-way comparison | MEDIUM |
| /compare/boring-notch | boring notch alternative | Directories (~85%) | 2-way comparison | MEDIUM |
| / | mac notch app | App listings + roundups (~60%) | Product landing | MEDIUM |
| /features/teleprompter | teleprompter mac notch | App Store / product pages (CueNotch, Notchie, NotchPrompter), reviews (~65%) | Product feature page | ALIGNED |

## SERP Features & Question Signals
| Feature | Observed |
|---|---|
| AI Overview | Not observable via WebSearch |
| Featured snippet | Not observable |
| PAA | Live box hidden. Question-mining fallback (live Google PAA box hidden in WebSearch), derived from SERP content: Does Claude Code notify on macOS by default? Why no notification in Warp/VS Code? Is NotchNook free? What is the best free NotchNook alternative? Does a notch teleprompter hide during screen share? |
| Video/Image | Not observable; listings use screenshots |
| Local pack | None |
| Discussions | Product Hunt comments, Hacker News |
| Related | Alcove, Droppy, Gojo, NotchNest, Crest, Notchie, CueNotch, NotchPrompter, terminal-notifier, osascript |

## User stories (signal cited)
1. Consideration: "As a NotchNook trial user, I want a free option with a file tray" (SERP: NotchNook $25/$3 mo, 48h trial; AlternativeTo lists free Droppy/Boring Notch).
2. Awareness: "As a Claude Code user in Warp, I want to know when it needs me" (SERP: guides say only Ghostty/Kitty/iTerm2 notify natively).
3. Decision: "As a creator, I want a teleprompter near the lens that hides from capture" (SERP: Notchie hides during screen share, CueNotch voice scrolling).
4. Consideration: "As a Mac user, I want to compare notch apps by price and features" (SERP: roundups, Setapp, Digital Trends).

## Findings
See sxo.json for SXO-01..08 with evidence and fixes. Summary: HIGH: tutorial on-ramp for agent-alerts (01), alternatives shortlist on NotchNook page (02), competitor frame + motion media on teleprompter (03). MEDIUM: homepage category H1/spec line (04), trust/authority and per-page dates (05), Boring Notch switching path (06). LOW: video and alt text (07), secondary setup CTA (08). No new FAQPage or HowTo schema is recommended; the pages already have visible Questions sections.

## What works
Verdict-first compare pages with honest "where X is better"; exact-query titles/H1s; mockups; Updated date; no thin pages.

## Persona scores (R/C/T/A out of 25 each)
Weakest first: buyer comparing CueNotch/Notchie 56; security-minded dev 62; alternatives shortlist evaluator 62; non-technical Mac user 62; roundup browser 65; Codex user 69; creator 72; Claude Code power user 74; NotchNook trial user 83. Trust is the weakest axis (not notarized, solo maintainer, no byline/testimonials).

## Cross-skill
/seo content for E-E-A-T (byline, proof); /seo schema for dateModified and SoftwareApplication on compare pages (no FAQ/HowTo).

## Limitations
WebSearch snippets only; no live SERP features, rankings, volumes or GSC; competitor claims unverified; raw HTML fetch, not rendered; persona scores heuristic.
