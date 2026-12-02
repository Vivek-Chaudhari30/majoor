# Sitemap findings: majoor.vercel.app (score 94/100)

- Single urlset at /sitemap.xml, declared in robots.txt, HTTP 200, valid XML. No index needed (13 URLs).
- 13 URLs, 13 unique, 0 duplicates; all 13 crawled with HTTP 200; 0 orphans, 0 uncrawled sitemap URLs, 0 redirects. Sitemap == crawl == ROUTES in site.ts.
- No priority/changefreq (good). lastmod present on all 13, valid W3C date.
- lastmod: all identical (2026-12-01). Matches git last-commit dates per page, so currently accurate, but it will look boilerplate. Low: keep per-page dates in ROUTES updated only on real content changes (changelog/ docs should differ over time).
- Quality gate: no location pages; N/A.
- Not verified: noindex on the 13 pages (crawl reported none flagged).
- Missing pages worth adding (when they exist): /features/assistant-tab or notch-tabs (Now playing, Notes, Timer, Keep awake), /features/dictation, /features/notch-alerts, /docs/push-to-talk-shortcut, /docs/openai-key, /compare/ more alternatives (e.g. Dynamic Island apps), /faq. Add to ROUTES in site.ts only when the page ships.
- Optional: sitemap_index.xml 404 is expected and harmless.
