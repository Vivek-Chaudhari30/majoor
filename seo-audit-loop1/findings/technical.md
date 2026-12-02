# Technical SEO - majoor.vercel.app
Score: 91/100. Crawlability, indexability, URL structure, mobile, structured data, SSR all pass.

Medium
- First content image lazy-loaded (site/app/page.tsx:174; home.png requested at w=3840). Add `priority` to the true LCP image (likely pill.png, line 185).

Low
- CSP report-only, unsafe-inline, no object-src (site/next.config.ts).
- www sibling not covered by cert (moot on vercel.app).
- x-powered-by exposed (poweredByHeader:false).
- Sitemap lastmod identical for all URLs (site/app/sitemap.ts); use real dates.
- Homepage canonical lacks trailing slash vs sitemap "/" (equivalent).

Passes: robots + AI crawlers allowed, valid sitemap 13/13 crawled, no redirect chains/broken links/duplicates, 308 one-hop HTTPS, TLS1.3, HSTS preload, security headers, title/description/H1/canonical/OG/JSON-LD valid, prerendered HTML, IndexNow not implemented (optional).
