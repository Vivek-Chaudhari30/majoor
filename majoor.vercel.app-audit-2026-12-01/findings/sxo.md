# SXO Findings: majoor.vercel.app

**SXO Gap Score: 71/100** (separate from SEO Health Score)
Page Type 12/15, Content Depth 11/15, UX 11/15, Schema 10/15, Media 9/15, Authority 6/15, Freshness 8/10.

## Lead finding: mismatch by intent
| Query | SERP dominant type | Majoor page | Severity |
|---|---|---|---|
| macbook notch app | Editorial roundups + App Store/GitHub (~60%) | Homepage (product) / /compare (roundup) | MEDIUM |
| boring notch alternative | Aggregator lists, AlternativeTo (~85%) | /compare/boring-notch | MEDIUM (type ok, off-site listing missing) |
| notchnook alternative free | AlternativeTo lists | /compare/notchnook | MEDIUM |
| mac teleprompter notch | Product pages/App Store/GitHub (~75%) | /features/teleprompter | ALIGNED |
| claude code notifications mac | How-to tutorials (~80%) | /features/agent-alerts (product) | HIGH, no tutorial page |

## SERP Features & Question Signals
| Feature | Observation |
|---|---|
| AI Overview | Not observable via WebSearch |
| Featured snippet | Likely steps/list for hooks queries (unverified) |
| PAA | Hidden. Question-mining fallback (live Google PAA box hidden in WebSearch): free NotchNook alternative? Boring Notch macOS requirement? How to get Claude Code notifications on Mac? Why no notification in VS Code terminal? Is notch teleprompter visible in Zoom/OBS? Do notch apps work without a notch? |
| Video/Image | Not observed; Product Hunt and App Store listings present |
| Local | None |
| Discussions | Product Hunt, HN, DEV |
| Related | "X alternatives" patterns |

Competitors seen: Boring Notch, NotchNook, Alcove, Crest, NotchThings, MacNotch, Droppy, CueNotch, NotchPrompter, Notchie, NotchPrompt, vibeisland, code-notify.

## What works
Intent-matched pages and exact-phrase titles; /compare "Best Notch Apps (2026)" hub; clean crawl (13/13 200, no dup/thin); SoftwareApplication, FAQPage, TechArticle, BreadcrumbList; descriptive screenshot alts; llms.txt, sitemap lastmod.

## Findings
1. HIGH: No how-to page for "claude code notifications mac" (M). Create /guides/claude-code-notifications-mac with DIY hook snippet then Majoor.
2. HIGH: AlternativeTo owns alternatives SERPs; submit Majoor, add "Alternative" to boring-notch title (S).
3. MEDIUM: Homepage vs roundup SERP; expand /compare to 8-10 apps with updated date; pitch editorial (M).
4. MEDIUM: Teleprompter page needs video proof, Zoom/OBS/Loom table, competitor framing (M).
5. MEDIUM: No video on homepage or feature pages (M).
6. MEDIUM: Thin authority signals (stars, downloads, quotes) (S).
7. LOW: Compare pages lack visible verified date/dateModified (S).
8. LOW: Add ItemList on /compare and visible FAQ schema (S).
9. LOW: Compatibility (notch-less Macs, macOS 14) near CTA (S).

## User stories (signal)
Awareness: owner wants useful notch apps (roundup SERP). Consideration: Boring/NotchNook user wants free alternative (AlternativeTo free vs paid); creator wants teleprompter hidden from screen share (NotchPrompt results); Claude Code user wants done/approval alerts ("Stop babysitting" tutorials). Decision: cautious user wants permissions/privacy clarity (tutorials stress permissions).

## Personas (Relevance/Clarity/Trust/Action, 25 each; weakest first)
Content creator 69; Privacy-cautious 71; Claude Code dev 76; Switcher 77; Power user 79; Free seeker 81. Weakest axis everywhere: Trust (14-18).

## Limitations
WebSearch only (no live PAA/AI Overview/positions); no volume data; body of non-home pages judged from crawl metadata; no GSC data.

Related: /seo schema for ItemList/HowTo; /seo content for E-E-A-T.
