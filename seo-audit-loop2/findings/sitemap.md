# Sitemap findings (loop 2)
Score: 94/100 (loop 1: 94, unchanged)

| Check | Result |
|---|---|
| sitemap.xml valid, HTTP 200, urlset | Pass |
| robots.txt declares sitemap (static public/robots.txt, live copy matches) | Pass |
| 13 URLs, 13 unique, 0 duplicates, all 200, 0 redirects | Pass |
| Sitemap vs crawl: 13 = 13, no orphans, no uncrawled | Pass |
| priority/changefreq absent | Pass |
| lastmod valid on all 13 | Pass |
| lastmod identical (all 2026-12-01) | Low |
| Common alt paths (sitemap_index, wp-sitemap) 404 | Expected |

Notes
- Working tree has uncommitted page edits dated 12-02; bump `updated` in ROUTES for changed pages at deploy so lastmod diverges truthfully.
- Opportunities unchanged from loop 1: /features/dictation, /features/notch-alerts, /docs/push-to-talk-shortcut, /docs/openai-key, /faq, more /compare pages.
