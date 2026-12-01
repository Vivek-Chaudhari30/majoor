# Sitemap findings (majoor.vercel.app)
Score: 88/100

| Check | Result |
|---|---|
| Valid XML, urlset, 200 | Pass |
| Declared in robots.txt | Pass |
| 13 URLs vs 13 crawled; uncrawled/orphans | Pass (0/0) |
| Status of every URL | Pass (13x 200, 0 redirects) |
| Canonical self-match, no noindex | Pass |
| Duplicates / cross-host / invalid loc | Pass |
| priority/changefreq | Pass (absent) |
| lastmod accuracy | Warn: all 13 = 2026-12-01 |
| Location page gate | N/A |

## Findings
- Low: identical lastmod. site/app/site.ts ROUTES hardcodes 2026-12-01 for every route. Use real per-page change dates (e.g. from git history). Effort: low.
- Info: homepage canonical has no trailing slash vs sitemap "/" (equivalent).
