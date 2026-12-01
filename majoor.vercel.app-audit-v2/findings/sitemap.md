# Sitemap findings

Score: 96/100

## What works
- Valid urlset, HTTP 200, 1340 bytes, 13 URLs, 0 duplicates, 0 invalid locs, 0 cross-host
- Declared in robots.txt (Sitemap: https://majoor.vercel.app/sitemap.xml), absolute HTTPS URL
- Sitemap and crawl match exactly: 13 crawled = 13 in sitemap; no orphans, no uncrawled sitemap URLs
- All 13 URLs return 200 with no redirect hops; no noindex seen (robots_meta none)
- Canonical on every page equals its sitemap loc (apart from root slash normalization)
- lastmod is valid W3C date and sourced from per-route data, not build time (earlier issue fixed)
- No deprecated priority/changefreq
- Trailing-slash variant /features/ 308-redirects to the canonical form
- Well under 50k URL / 50MB limits; no index needed

## Findings
- **SM-1 [low] All 13 lastmod values identical (2026-12-01)**
  - Evidence: lastmod_identical_share=1.0. Source site/app/site.ts ROUTES has hand-set `updated` per route (not build time), so it is now a real date; all are 2026-12-01 because every page was added/rewritten that day.
  - Fix: Keep the per-route `updated` values and bump only the route whose content changed. Do not revert to new Date() at build time. Values will diversify naturally.
- **SM-2 [info] Homepage loc uses trailing slash, page canonical does not**
  - Evidence: sitemap loc https://majoor.vercel.app/ vs canonical https://majoor.vercel.app. Equivalent per URL normalization (root path is always /), so no real mismatch. All other 12 locs match canonicals exactly.
  - Fix: None required. Optionally emit the same form in both places.
- **SM-3 [info] Manual lastmod needs a maintenance habit**
  - Evidence: ROUTES.updated is edited by hand; it can go stale or be bumped without real change.
  - Fix: Add a note in the release checklist, or derive from git log date per page file.
- **SM-4 [info] No priority/changefreq tags**
  - Evidence: Sitemap only has loc and lastmod.
  - Fix: None, this is correct.

## Quality gates
No location pages; gates not triggered.
