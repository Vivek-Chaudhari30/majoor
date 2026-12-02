# Sitemap audit (loop 4) - score 97/100

- sitemap.xml: 200, valid urlset, 13 URLs, no duplicates, all 13 return 200 (spot-checked) and match ROUTES/sitemap.ts. Declared in robots.txt (Allow: /, AI bots named). No index needed (13 << 50k). No priority/changefreq. Common alt paths 404 (expected).
- Coverage: all 13 app pages are listed; none missing, no orphans.
- lastmod: 13/13 valid W3C dates; 10x 2026-12-02, 3x 2026-12-01 (not uniform).
- lastmod vs change dates: loop3 stale items /features, /features/agent-alerts, /docs/claude-code-setup, /privacy are now fixed. Still stale (low): /docs/install and /changelog (12-01 vs last commit 12-02, minor edits). Uncommitted edits all sit on pages already at 12-02.
- Delta vs loop3: 95 -> 97; no new issues.
- Opportunities: /features/dictation, /features/notch-alerts, /docs/push-to-talk-shortcut, /docs/openai-key, /faq, more /compare pages.
