# Sitemap findings (loop 3) - score 95/100

Checks (all pass): valid XML urlset at /sitemap.xml (200, declared in robots.txt, no index needed); 13 URLs, 0 duplicates, all 200, 0 redirects, 0 orphans, 0 uncrawled, 0 missing from sitemap (crawl 13/13); no priority/changefreq; robots.txt static, allows all, declares sitemap; far below 50k/50MB. Live sitemap matches sitemap.ts/ROUTES.

## lastmod vs git
ok: / (12-02, commit 0c3f386), /features/voice, file-shelf, teleprompter, /compare, notchnook, boring-notch.
Stale (git 12-02, lastmod 12-01, from b1be6fd): /features, /features/agent-alerts (new title), /docs/claude-code-setup (new title) - substantive; /docs/install, /changelog, /privacy - minor edits.
Fix: set those three substantive ones to 2026-12-02 in ROUTES (site/app/site.ts).

## vs loop 2 (94)
Resolved: all-identical lastmod (now 11 pages at 12-01, home + /features/voice at 12-02). Remaining issue is the per-page staleness above. Opportunities unchanged: dictation, notch-alerts, push-to-talk-shortcut, openai-key, faq, more compare pages. Quality gates: no location pages.
