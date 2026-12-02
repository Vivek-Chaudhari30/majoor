# Sitemap findings (loop 5) - score 99/100 (loop 4: 97)
- Discovery: robots.txt declares https://majoor.vercel.app/sitemap.xml; 200, valid urlset, 13 URLs, no duplicates, no priority/changefreq. Common alt paths 404 (fine).
- All 13 URLs return 200; all 13 page.tsx files in site/app are in the sitemap (no orphans, no missing).
- lastmod vs git: every page matches its last commit date (notchnook 2026-12-01, rest 2026-12-02). Loop 4's install/changelog staleness is resolved.
- Info: lastmod is hand-maintained in ROUTES; 12/13 identical date after a site-wide refresh, plausible.
- Quality gates: 13 pages, no location pages; not applicable.
- Opportunities: dictation, notch-alerts, push-to-talk, openai-key docs, FAQ, more compare pages.
