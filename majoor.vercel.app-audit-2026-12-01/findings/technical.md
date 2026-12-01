# Technical SEO findings - majoor.vercel.app (2026-12-01)

Score: 90/100. No Critical or High issues.

## What works
- robots.txt valid (200), Allow: / for all, explicit Allow for 10 AI/search bots, Sitemap declared
- sitemap.xml validated by sitemap_discovery.py (urlset, HTTP 200, 13 URLs, all crawled, 0 orphans)
- Crawl: 13 pages, all 200, 0 redirect chains, 0 broken internal links, no duplicate titles/descriptions/H1s
- Every page has single H1, title 31-57 chars, meta description 136-159 chars, self-canonical, meta robots index,follow, viewport, lang=en
- All pages 497-1466 words (none thin); static server-rendered HTML (title, H1, JSON-LD in raw source, no Playwright needed)
- Schema: SoftwareApplication/WebSite/FAQPage/Person on home; BreadcrumbList + TechArticle/CollectionPage/ItemList/WebPage on inner pages
- TLS 1.3 verified, cert valid 58 days (expires 2027-01-29); HSTS max-age 63072000 includeSubDomains preload; http->https single 308
- nosniff, X-Frame-Options DENY, strict-origin-when-cross-origin, Permissions-Policy present
- Clean lowercase hyphenated URLs; /changelog/ 308s to /changelog; unknown path returns real 404; images have alt and width/height
- page_checks.py (45 checks) on all 13 pages: 0 Critical/High; 12 Medium/Low only

## Findings
### [Medium] Hero screenshot on homepage is lazy-loaded with no priority
- Evidence: page_checks first-image-lazy-loaded on /: loading="lazy" on /_next/image?url=%2Fscreens%2Fhome.png (1320x754); src fallback is w=3840. Likely LCP element; lazy loading delays it. Lab LCP not measured (PSI quota exhausted).
- Fix: Add priority (or loading="eager" + fetchpriority="high") to the hero next/image; keep sizes so the srcset picks a small variant. (effort S; homepage)
- Verify: page_checks.py --file homepage.html: first-image-lazy-loaded absent

### [Medium] 12 of 13 pages have no og:image
- Evidence: page_checks missing-og-image on all pages except / (og:title present, og:image absent): features, 4 feature pages, compare x3, docs x2, privacy, changelog.
- Fix: Add a default openGraph/twitter image in site/app/layout.tsx metadata (or opengraph-image.tsx per segment) so inner pages inherit it. (effort S; all inner pages)
- Verify: page_checks.py: no missing-og-image finding

### [Low] Header logo (34px icon.svg) is lazy-loaded on inner pages
- Evidence: first-image-lazy-loaded on 11 inner pages evidences /icon.svg, a 34x34 header logo, so likely a tool false positive for LCP, but an above-the-fold image should still be eager.
- Fix: Set loading="eager" (or priority) on the header logo in the shared header component. (effort S; shared header)
- Verify: page_checks.py first-image-lazy-loaded cleared

### [Low] Canonical on homepage omits trailing slash / differs from crawl URL
- Evidence: Homepage canonical is https://majoor.vercel.app (no slash); crawler flagged canonical != URL for / only. Tool treats it as self-referencing (canonical_status=self). Sitemap lists https://majoor.vercel.app/.
- Fix: Harmless, but align canonical, og:url and sitemap to https://majoor.vercel.app/ for consistency. (effort S; homepage, layout.tsx)
- Verify: canonical equals sitemap loc

### [Low] Sitemap lastmod identical (2026-12-01) for all 13 URLs
- Evidence: sitemap.xml: every <lastmod> is 2026-12-01, which suggests build date, not content change date; search engines may discount lastmod.
- Fix: Set lastmod from real per-page change dates in site/app/sitemap.ts (e.g. changelog entries, git dates). (effort M; sitemap.ts)
- Verify: sitemap lastmod values vary per page

### [Low] CSP is report-only, not enforced
- Evidence: transport_check csp-report-only: only report-only policy sent; 'unsafe-inline' in script-src; no object-src.
- Fix: Promote to enforcing CSP with nonces (Next.js middleware) after reviewing reports; add object-src 'none'. (effort M; next.config.ts headers)
- Verify: transport_check.py csp.present true

### [Info] www.majoor.vercel.app has no valid certificate
- Evidence: transport_check tls-sibling-not-covered: cert is *.vercel.app and does not cover www.majoor.vercel.app (hostname mismatch). Irrelevant on a vercel.app subdomain, not a real www alias.
- Fix: No action unless a custom domain is adopted; then configure apex+www redirect on Vercel. (effort S; DNS/Vercel)
- Verify: n/a until custom domain

### [Info] No custom domain: site lives on a shared vercel.app subdomain
- Evidence: Host majoor.vercel.app; wildcard cert *.vercel.app. Authority/branding and any reputation sit on a shared suffix.
- Fix: Consider a dedicated domain; 301 vercel.app to it and update canonical/sitemap/robots. (effort M; hosting)
- Verify: canonical host is custom domain

## Not checked
- Lab/field CWV (PSI quota exhausted, no CrUX).
- IndexNow not verified.
- Browser sandbox: no rendering performed (static HTML, no Playwright).
