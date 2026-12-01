# Majoor SEO Strategy (SaaS template, adapted for a free open-source Mac app)

Date: 2026-11-30 · Baseline: `majoor.vercel.app-audit/` (health 64.3/100, 1 URL, 0/6 grounding-query visibility)

## 1. Discovery

| Item | Answer |
|---|---|
| Product | Majoor: notch-island utilities + push-to-talk voice assistant for macOS 14+ |
| Model | Free, MIT, open source. No pricing page, no trial, no signup. Voice uses the user's own OpenAI key |
| "Conversion" | DMG download (GitHub release asset), secondarily GitHub star |
| Audiences | (1) Mac users looking for a free "Dynamic Island for Mac" / notch app; (2) developers running Claude Code / Codex who want "done / needs you" alerts; (3) creators who want a notch teleprompter |
| Site | Next.js on Vercel (`site/`), one page, server-rendered, Lighthouse mobile 98 |
| Budget | Assumed $0 tooling, solo maintainer. Plan avoids paid tools; GSC + Bing Webmaster are free |

**First principle (THINK):** Majoor will not out-rank NotchNook or Boring Notch on "notch app for mac" from one page on a `vercel.app` subdomain. The winnable ground is where it's different: **free + open source**, **Claude Code / Codex alerts in the notch** (low competition, few single-purpose rivals) and the **notch teleprompter**. Go narrow, then broad.

## 2. Positioning by search cluster

| Cluster | Role | Primary page | Why winnable |
|---|---|---|---|
| Agent alerts (claude code notch / notification) | **Wedge**: highest opportunity | `/features/agent-alerts` | Low difficulty. Rivals (Vibe Island, ClaudeNotch) do only this one thing |
| Comparison (NotchNook / Boring Notch / Alcove alternative) | Bottom of funnel | `/compare` + 2 vs-pages | Searchers have already decided to install something. "Free + OSS" is the hook |
| Teleprompter (notch teleprompter mac) | Secondary wedge | `/features/teleprompter` | Rivals mostly paid (Notchie) |
| Category (free/open source notch app mac) | Head term | `/` | Hard. Needs off-site proof (directories, GitHub topics, Product Hunt) |
| Voice (hold key voice assistant mac) | Differentiator | `/features/voice` | Few direct competitors in the notch space |
| Brand (majoor, super notch) | Navigational | `/` | Name collides with "majoor" (Dutch/Afrikaans military rank), so entity signals matter |

## 3. Critical early decision: the domain

`majoor.vercel.app` is a subdomain of a shared host. Authority built there stays with that hostname. **Decide before Phase 2** whether to move to an own domain (for example `majoor.app` or `getmajoor.com`; availability not checked). If you move:
- 308 every path from `majoor.vercel.app` to the new domain (Vercel domain redirect), update `metadataBase`, canonical, sitemap, `SUFeedURL` stays on GitHub (unaffected).
- Do it **before** directory listings and backlinks, so they point at the final URL.
- Falsify: the GSC "Change of address" tool can't be used for vercel.app (you can't verify the parent). Watch impressions move in the new GSC property within ~4 weeks.

If you stay on vercel.app, everything below still applies; you accept a lower ceiling on head terms.

## 4. Technical foundation (detail in IMPLEMENTATION-ROADMAP.md)

- `site/app/robots.ts`, `site/app/sitemap.ts`, `alternates.canonical` per page (Next metadata API).
- JSON-LD: `SoftwareApplication` (operatingSystem "macOS 14+", `offers.price` 0, `applicationCategory` "UtilitiesApplication", `downloadUrl`, `softwareVersion` from the release), `WebSite`, `Person` (maintainer) on `/`; `BreadcrumbList` on subpages; `TechArticle` on guides; `BlogPosting` on changelog/blog. Starting points: `majoor.vercel.app-audit/fixes/01`, `02`.
- **No HowTo schema** (deprecated). **No new FAQPage markup for SERP benefit** (Google retired FAQ rich results on 2026-05-07). Visible FAQ content is still worth having for users and AI answers.
- Core Web Vitals targets (field, p75): LCP < 2.5 s, INP < 200 ms, CLS < 0.1. Lab is 98 today. Guard it: each new page must not lazy-load its LCP image (`priority` on hero image), and the notch demo/audio stay deferred.
- AI search: allow OAI-SearchBot, Claude-SearchBot, PerplexityBot in robots; optional `llms.txt` (Google ignores it; cheap). Keep every page's facts in server-rendered HTML (already true).
- Per-page OG images via `opengraph-image.tsx` per route.

## 5. Trust and E-E-A-T (fix before promotion)

These came up in the audit and block credibility on comparison pages:
1. **"Nothing leaves your Mac" contradicts the README** (voice audio goes to OpenAI). Reword to "Notch features run locally. Voice is sent to OpenAI with your own key." Add a `/privacy` page.
2. **Add a LICENSE (MIT) file** to the repo. The site and README already say MIT.
3. Fix the GitHub repo description ("menu-bar" → notch) and add topics: `macos`, `notch`, `dynamic-island`, `swiftui`, `claude-code`, `teleprompter`.
4. Confirm or drop "Apple Silicon & Intel" and "Zoom, Meet and Teams" claims.
5. Maintainer identity: a short "Built by …" with GitHub link + `Person` schema (Experience/Expertise signals).

## 6. KPI targets

Baselines are from the 2026-11-30 audit. Numbers are directional targets for a new, solo-maintained free tool (no volume data was measured).

| Metric | Baseline | 3 mo | 6 mo | 12 mo |
|---|---|---|---|---|
| Organic clicks / mo (GSC) | unknown (GSC not set up) | 300 | 1,500 | 5,000 |
| Queries in top 10 | 0 measured | 10 (agent-alert + brand) | 40 | 120 |
| Indexed pages | 1 (no sitemap) | 8 | 15 | 25–30 |
| Referring domains (Common Crawl/free tools) | ~0 | 15 | 40 | 100 |
| DMG downloads / mo (GitHub API `download_count`) | record now | +50% | 2× | 5× |
| Grounding-query visibility (6 audit queries) | 0/6 | 2/6 | 4/6 | 5/6 |
| CWV (field, when CrUX has data) | lab 98 | all "good" | all "good" | all "good" |

**Leading indicator to watch weekly:** GSC impressions for queries containing "claude code" or "notch". They move weeks before clicks do.

## 7. Risks

| Risk | Mitigation |
|---|---|
| Agent-alerts pages go live before the feature ships (it's uncommitted on `site-redesign`) | Publish `/features/agent-alerts` only with the release that contains it |
| Comparison pages with wrong competitor facts | Each fact gets a source + "checked on" date; recheck quarterly |
| Undocumented `claude://` route or Claude hook format changes | Docs say "tested with Claude Code vX"; changelog notes breakages |
| Thin pages (feature pages that just repeat the home page) | Each feature page needs ≥ 500 unique words, a screenshot/video, setup steps, and an FAQ |
| Domain move late | Decide in Phase 1 |
