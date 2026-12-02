# Technical SEO, loop 3 (https://majoor.vercel.app): score 94/100
Pass: crawlability, indexability, URL structure, mobile, SSR, structured data, TLS/HSTS. Security mostly (CSP report-only, accepted).
Hidden Spotify embed: no iframe or spotify strings in initial HTML; script/iframe injected only on first Play (site/app/spotify-player.tsx), so no LCP/CLS/INP load impact, no cookies before click. CSP report-only already allows open.spotify.com for script-src and frame-src.
Open (all Low): CSP unsafe-inline/no object-src (site/next.config.ts); www cert mismatch (moot); sitemap lastmod near-uniform (site/app/sitemap.ts); canonical no trailing slash (site/app/layout.tsx).
Accepted: lazy gallery image (page_checks Medium).
Fixed: loop2 L2-6 Spotify iframe concern. Regressed: none. New: none negative.
