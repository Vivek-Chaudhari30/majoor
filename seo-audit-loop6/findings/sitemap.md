# Sitemap findings (loop 6) - score 98/100
- Live /sitemap.xml: valid XML, 13 unique URLs, all 200, no redirects, no priority/changefreq, lastmod on all 13, declared in robots.txt (robots allows all).
- Source (site/app/sitemap.ts from ROUTES) matches live output exactly; coverage: no orphans, nothing missing.
- lastmod vs git (main): every page's last commit is 2026-12-02, matching sitemap, including /docs/install, home, /compare, /privacy.
- Low: all 13 lastmod identical (1.0 share). Accurate now, but hand-maintained; derive per page from git.
- Delta vs loop5 (99): notchnook 12-01 -> 12-02 fixed; identical-lastmod share 0.92 -> 1.0 (-1).
- Location-page gates: N/A.
- Opportunities: /features/dictation, /features/notch-alerts, /docs/push-to-talk-shortcut, /docs/openai-key, /faq, more /compare pages.
