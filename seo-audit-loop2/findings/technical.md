# Technical SEO, loop 2 (majoor.vercel.app) - Score 92/100

Checks: transport_check.py, page_checks.py (45 checks: 0 Critical/High, 1 Medium), sitemap_discovery (valid, 13 URLs), robots valid, crawl 13/13 200.

## Comparison with loop 1
- Fixed: x-powered-by header (poweredByHeader:false).
- Still open: first image lazy-loaded (Medium, site/app/page.tsx); CSP report-only/unsafe-inline/no object-src (site/next.config.ts); www cert (moot); identical sitemap lastmod (site/app/sitemap.ts); canonical no trailing slash (site/app/layout.tsx).
- Regressed: none.
- New: Spotify iframe (frame-src open.spotify.com) - make sure lazy/facade (site/app/components.tsx); robots.ts replaced by public/robots.txt (live OK).

Details in technical.json.
