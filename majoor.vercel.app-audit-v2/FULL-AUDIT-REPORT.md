# SEO Audit: majoor.vercel.app

**Date:** 2026-12-01 · **Baseline:** 2026-11-30 (64/100) · **Pages:** 13 crawled, 13 in sitemap, all 200 · **Business type:** free, open-source macOS app (software product)

## Health score: 83 / 100 (was 64)

| Category | Weight | 2026-11-30 | 2026-12-01 | Change |
|---|---:|---:|---:|---:|
| Technical SEO | 22% | 72 | 90 | +18 |
| Content Quality | 23% | 72 | 74 | +2 |
| On-Page SEO | 20% | 74 | 86 | +12 |
| Schema / Structured Data | 10% | 5 | 88 | +83 |
| Performance (lab) | 10% | 88 | 99 | +11 |
| AI Search Readiness | 10% | 38 | 64 | +26 |
| Images | 5% | 80 | 85 | +5 |
| **Health** | | **64.3** | **83.4** | **+19** |

Separate scores that aren't part of the health score: Sitemap 96, Visual/Mobile 84, SXO Gap 66, Cluster 68. Backlinks can't be scored because there's no data source. The agent-readiness heuristic is 100/100, but the Lighthouse Agentic fraction was unavailable.

On-Page and Images have no dedicated sub-agent. I set those two scores from the technical, cluster, SXO and performance evidence.

## What changed since the baseline

- robots.txt, sitemap.xml (13 URLs, matching the crawl exactly) and llms.txt (13 pages) are live. Every page has a self-referencing canonical.
- There is valid JSON-LD on all 13 pages:
  - The homepage has WebSite, Person, SoftwareApplication and FAQPage.
  - The docs pages are TechArticle, and the changelog is an ItemList.
  - All subpages have a BreadcrumbList.
  - `softwareVersion` is 1.6.0, which matches the GitHub release.
- Headers: HSTS, nosniff, X-Frame-Options DENY, Referrer-Policy, Permissions-Policy and a Report-Only CSP. `/audio`, `/screens` and `/_next` are cached for a year as immutable.
- The site grew from one 493-word page to 13 pages of 500–1,500 words. Titles and descriptions are unique, and the homepage description is now 147 characters.
- The privacy contradiction is fixed. A `/privacy` page now says what goes to OpenAI.
- The GitHub repo has an MIT license, a notch-app description, 18 topics and a homepage link.
- Lab Lighthouse (mobile) scores 99 on `/`, and 100 on `/features` and `/compare/notchnook`.

## Top issues

### High

1. **The competitor pages are wrong about NotchNook (content C1 and C2).**
   - NotchNook's own page (snapshot in `raw/ext/nn.html`) now lists Pro and Classic editions. Pro says "Approve Claude Code and Codex from the notch". Clipboard History is listed under Files.
   - Pricing: Pro is $19 lifetime (the Black Friday price) or $3/month, and Classic is $15 or $2/month.
   - Requirements: macOS 14.6 or later, and Pro runs on Apple silicon only.
   - `/compare` says Majoor is "the only one here" that can answer agent prompts, and that is now false. The "Checked: Dec 1" stamp sits right next to the stale facts.
   - Line-by-line fixes are in `fixes/01-compare-corrections.md`.
2. **Alcove is in the table with no verified data (cluster CL-4).** Its column is almost all "—". Verify it or drop it.
3. **Page type doesn't match what searchers want (SXO-01 to SXO-03).**
   - "claude code notification mac" mostly returns tutorials and hook snippets, but `/features/agent-alerts` is a product page with no do-it-yourself path.
   - "notchnook alternative" mostly returns directory listings, but `/compare/notchnook` compares only two apps.
   - The teleprompter page doesn't compare itself with CueNotch, Notchie or NotchPrompter.
4. **No off-site presence (GEO-1, GEO-2, bl-1).**
   - The brand was found in 0 of 6 grounding queries, which is expected one day after deploy.
   - The cited sources in those results were GitHub, Product Hunt, the App Store, Softpedia and SourceForge. Majoor isn't listed on any of them.

### Medium

5. **First-launch instructions say "right-click → Open" on the homepage, install, compare and FAQ pages (C5).** On macOS 15 and later that no longer gets past Gatekeeper. The README correctly says Open Anyway in Privacy & Security.
6. **The CSP is Report-Only and allows `'unsafe-inline'` (T-01).**
7. **Keyword cannibalization (CL-2):** `/docs/claude-code-setup` and `/features/agent-alerts` share the same title and H1 terms.
8. **Internal links come only from the site-wide navigation (CL-1).** Every page has exactly 12 inlinks and 12 outlinks, and there are few links in the body text.
9. **The homepage H1, "The super notch for your Mac.", doesn't name the category (SXO-04).** Add a plain subhead such as "free notch app for macOS" and a spec line.
10. **E-E-A-T (C7, SXO-05):**
    - The only author signal is the footer credit. There's no `/about` page and no tested-on evidence in the comparisons.
    - Every page shows the same "Updated" date.
11. **The voice cost figure "$0.05–$0.15 a day" has no basis shown (C4).**
12. **Person `sameAs` lists only GitHub (GEO-3).** The GitHub profile doesn't link back to the site.
13. **There's no navigation in the mobile header (V2).** At 375px, Features, Compare and Docs are hidden and there's no menu button. Phone users reach those pages only through the footer, about 11,600px down the homepage.
14. **Light-theme accent text fails contrast (V1).** `#e8664f` on `#fbf1e4` measures 2.6–3.0:1 on the eyebrows, "Learn more →", "Read more →" and "Right where you look.". Use a darker text accent (about `#b8412c`, around 4.6:1) and keep `#e8664f` for fills. The dark theme passes.

### Low / Info

- The first visible screenshot is still `loading="lazy"`. `sizes` is present now; add `priority` (T-02).
- About 1–2 images per page have no alt text (T-05, GEO-5).
- The 404 page has conflicting robots metas and reuses the homepage title (T-03).
- All 13 `lastmod` values are today, because every page is new (SM-1). Bump them per page from now on.
- `about` points to `#software`, which is defined only on the homepage (SCH-01). The release-derived values in the schema are static (SCH-04).
- The audio files are about 1.2 MB each. They're cached now, so consider a lower bitrate.
- Mobile touch targets of 18–23px (Learn more, footer links, breadcrumb, version badge); the compare table has no scroll cue on mobile; the footer watermark should be `aria-hidden`; `/docs` returns 404 (V3–V6).
- The existing FAQPage schema is Info only. Google retired FAQ rich results on 2026-05-07. Keep it, and don't add more.
- The Content-Signal line, Markdown delivery and `/.well-known` files are optional for a download site.

## Verified by the orchestrator

- **NotchNook claims:** quoted directly from the saved lo.cafe page. C1 and C2 stand.
- **Intel:** `lipo -archs` on the v1.6.0 release binary prints `x86_64 arm64`, so the "Apple Silicon & Intel" claim is accurate. I downgraded C6 to Low. The remaining gap is that the README documents testing on an M2 only.
- **Install copy:** the README says Open Anyway, with right-click working only on macOS 14. C5 stands.
- **GEO-3:** the schema already has `softwareVersion` and a direct `.dmg` `downloadUrl`. Only the `sameAs` and `codeRepository` part of that finding stands.

## Keyword map (summary)

The cluster agent wrote 23 rows to `findings/cluster.md`. Volumes are null because nothing measured them.

| Intent | Target URL | Status |
|---|---|---|
| notch app for mac, best notch apps for mac | `/`, `/compare` | Covered; the H1 should name the category |
| notchnook alternative, notchnook vs majoor | `/compare/notchnook` | Covered; the facts need correcting |
| boring notch alternative | `/compare/boring-notch` | Covered |
| alcove alternative | none | Gap: verify, then add `/compare/alcove` |
| claude code notifications mac, codex notifications | `/features/agent-alerts` | Covered; needs a DIY or hook section |
| claude code notch setup | `/docs/claude-code-setup` | Covered; overlaps agent-alerts |
| mac notch teleprompter | `/features/teleprompter` | Covered; needs a competitor comparison |
| notch file shelf | `/features/file-shelf` | Covered |
| how to use the macbook notch | none | Low-priority informational gap |

## Limitations

- There are no GSC, GA4 or CrUX credentials, so there's no field LCP, INP or CLS, and no indexation data.
- PSI hit its keyless quota (HTTP 429), so performance comes from local lab Lighthouse.
- SERP evidence comes from WebSearch snippets. The grounding queries ran one day after deploy.
- Contrast and tap targets were measured with Playwright. Screenshots are in `screenshots/`, covering 3 pages × 4 viewports, plus dark theme.

## 30-day recheck: 2026-12-30

See `ACTION-PLAN.md`.
