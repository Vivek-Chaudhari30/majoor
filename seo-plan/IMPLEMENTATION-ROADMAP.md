# Implementation Roadmap

## Progress check (2026-12-01, working tree, not committed or deployed yet)

Built in `site/app/`: `/features` hub plus `agent-alerts`, `file-shelf`, `teleprompter`, `voice`; `/compare` hub plus `notchnook`, `boring-notch`; `/docs/install`, `/docs/claude-code-setup`; `/changelog`; `/privacy`. That's 13 URLs with home. The sitemap comes from `ROUTES` in `site.ts` with real `lastModified` dates. Home now has Agents and Shelf sections, a corrected FAQ (shelf, transcribe/TTS) and `featureList` in the JSON-LD.

**Still open from Phases 1–2:**
- Domain decision (1.1). Do this before 2.6 listings.
- GSC + Bing Webmaster, submit sitemap (1.7). Do it the day this deploys.
- Download baseline (1.8).
- GitHub description + topics; confirm the Intel and Zoom/Meet/Teams claims.
- `/docs/codex-setup`, `/docs/agent-usage-meter`, `/features/now-playing`, `/features/timer-notes`.
- Per-route OG images (2.5), off-site listings (2.6), Show HN / communities (2.7).
- `/features/notch-alerts` once alerts ship in a tagged release.

**Before deploying,** check each new page against the quality gate: at least 500 unique words on feature and compare pages, a real screenshot, a "Checked: date" on every competitor fact, `BreadcrumbList`, and a canonical that matches its own path.

Each item lists effort, what it unblocks, how to verify it, and how we'd know it failed.

## Phase 1: Foundation (weeks 1–4)

| # | Task | Where | Effort | Unblocks | Verify / Falsify |
|---|---|---|---|---|---|
| 1.1 | **Decide domain** (stay on vercel.app or move) | Vercel | 1 h decision | Everything off-site | — |
| ✅ 1.2 | `robots.ts` + `sitemap.ts` | `site/app/` | 30 min | Indexing | `/robots.txt`, `/sitemap.xml` return 200 |
| ✅ 1.3 | `alternates: { canonical: "/" }` (per page later) | `site/app/layout.tsx` | 10 min | Duplicate safety | canonical in HTML |
| ✅ 1.4 | SoftwareApplication + WebSite + Person JSON-LD | `site/app/page.tsx` (from `audit/fixes/01,02`) | 1 h | Rich understanding, AI entities | Rich Results Test passes, no errors |
| ✅ 1.5 | New title/description | `layout.tsx` (from `audit/fixes/04`) | 10 min | CTR on category terms | GSC CTR on "notch app" queries after 4 wks |
| 1.6 | Trust fixes: ✅ privacy wording, ✅ LICENSE; **left:** GitHub description + topics, confirm Intel / Zoom-Meet-Teams claims, FAQ lines 468/476 | repo + `page.tsx` | 1 h | Comparison pages, outreach | No contradiction between site and README |
| 1.6b | **Add Agents tab + File shelf to `/`** (sections, screenshots, `featureList` in SoftwareApplication JSON-LD, llms.txt lines) | `page.tsx`, `public/llms.txt` | 0.5 day | Wedge pages, Show HN | Page text mentions "Claude Code" and "shelf"; GSC impressions for those terms |
| 1.7 | GSC + Bing Webmaster set up, sitemap submitted | — | 30 min | All KPIs | Sitemap "Success", pages indexed |
| 1.8 | Download tracking: record GitHub `download_count` weekly (script or Vercel Analytics on the CTA) | `scripts/` | 1 h | Download KPI | Baseline number stored |
| ✅ 1.9 | Visible FAQ section on `/` (no FAQPage markup needed) | `page.tsx` | 2 h | AI answers, PAA | — |
| 1.10 | `/docs/install`, `/privacy`, `/changelog` | `site/app/*/page.tsx` | 1 day | Internal linking | Indexed in GSC |

## Phase 2: Expansion (weeks 5–12)

| # | Task | Effort | Depends on | Verify / Falsify |
|---|---|---|---|---|
| 2.1 | Shared layout: header nav (Features, Compare, Docs) + footer links | 0.5 day | 1.10 | Every page reachable in ≤ 2 clicks |
| 2.2 | `/features/agent-alerts` + `/docs/claude-code-setup` + `/docs/codex-setup` + `/docs/agent-usage-meter` | 2 days | ✅ shipped in v1.6.0, start now | Top 10 for "claude code notch" within 8 wks, else rework |
| 2.3 | `/compare`, `/compare/notchnook`, `/compare/boring-notch` (see `seo-competitor-pages` skill) | 2 days | 1.6 | Impressions for "alternative" queries |
| 2.4 | `/features/teleprompter` + `/features/file-shelf` | 2 days | — | Impressions for "notch teleprompter" and "notch file shelf" |
| 2.4b | `/features/notch-alerts` | 1 day | Notch alerts in a tagged release | Impressions for "airpods battery notch" |
| 2.5 | Per-route `opengraph-image` | 0.5 day | 2.2–2.4 | Correct previews on X/Slack |
| 2.6 | Listings: Product Hunt launch, AlternativeTo (as alternative to NotchNook, Boring Notch, Alcove), Homebrew cask (`brew install --cask majoor`), MacUpdate, awesome-macos lists via PR | 2 days spread | 1.1, 1.6 | Referring domains ≥ 15 |
| 2.7 | Communities: Show HN (lead with agent alerts), r/macapps, r/ClaudeAI | 1 day | 2.2 | Download spike in GitHub stats |

## Phase 3: Scale (weeks 13–24)

| # | Task | Effort | Verify / Falsify |
|---|---|---|---|
| 3.1 | Remaining feature pages + guides (CONTENT-CALENDAR Phase 3) | ~2 pieces/mo | Each page ≥ 50 impressions by week 8 |
| 3.2 | Outreach to "best notch apps for Mac" roundup authors and Mac newsletters with a demo GIF | ongoing | 3–5 new roundup mentions |
| 3.3 | GEO: rerun the 6 audit grounding queries monthly; add quotable one-line definitions at the top of each feature page | 1 h/mo | Visibility ≥ 4/6 by month 6 |
| 3.4 | `llms.txt` + allow AI search bots in robots | 30 min | Bots fetch it (Vercel logs) |
| 3.5 | Performance check: Lighthouse per new route, CrUX once traffic qualifies | 1 h/mo | LCP < 2.5 s, INP < 200 ms, CLS < 0.1 |

## Phase 4: Authority (months 7–12)

| # | Task | Verify / Falsify |
|---|---|---|
| 4.1 | Engineering posts (SwiftUI notch panel, CGEventTap) pitched to HN / iOS Dev Weekly | Referring domains from dev sites |
| 4.2 | Original data post (opt-in, own usage) | Cited / linked by ≥ 3 sites |
| 4.3 | Quarterly compare-page fact refresh | No stale "Checked" date older than 90 days |
| 4.4 | Podcast/newsletter appearances on Mac or AI-coding shows | Branded search volume rises in GSC |
| 4.5 | Yearly content prune: merge or noindex pages with no impressions in 6 months | Indexed pages = useful pages |

## Resources
Solo maintainer, roughly **4–6 h/week**. Free tools: GSC, Bing Webmaster, Rich Results Test, Lighthouse, GitHub release API. Optional paid later: DataForSEO for real volumes once there's traffic to justify it.

## 30-day recheck (2026-12-30)
Rerun `/seo audit https://majoor.vercel.app` (or the new domain). Expect: robots + sitemap present, schema valid, health score ≥ 75, grounding queries ≥ 1/6.
