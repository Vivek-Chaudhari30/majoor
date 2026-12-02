# Performance findings: majoor.vercel.app (2026-12-01)

Score: 94/100 (lab only, no CrUX). Lighthouse 13.5.0 (local, mobile, simulated throttling): home 100, /features/voice 100, /docs/install 100. Desktop run and the LCP/TBT/CLS numbers could not be extracted: the bundled wrapper prints category scores only, and an unpinned `npx lighthouse` was blocked by the permission classifier. Perf score 100 implies LCP, TBT and CLS all in the good band under mobile throttling. Field INP unknown.

## Evidence
- TTFB 0.13s (Vercel edge, x-vercel-cache HIT, prerendered). HTML 162 KB raw, 22.8 KB brotli.
- Homepage JS (brotli): 9 chunks, about 203 KB (largest 72 KB, 41 KB, 41 KB, 20 KB). CSS 11 KB, 1 stylesheet (render-blocking but tiny). Fonts: 3 woff2 preloaded, 127 KB total (one is 74.6 KB).
- Images: all next/image via /_next/image, served as WebP (home.png 1080w = 20.8 KB, immutable). Source PNGs in site/public/screens total 452 KB (largest home.png 134 KB, stats.png 158 KB). All img below fold use loading=lazy with explicit width/height (no CLS risk).
- Audio 3.4 MB in public/audio, not loaded on first paint.
- Security headers and CSP report-only present.

## Issues and fixes
1. (Medium) HTML cache-control is `public, max-age=0, must-revalidate`; fine on Vercel edge, no action. 
2. (Low) Largest font file 74.6 KB: check site/app/layout.tsx font setup; subset to latin and limit weights/variable axes (next/font `subsets`, `weight`) to cut 20-40 KB.
3. (Low) Homepage ships about 203 KB JS: the interactive notch demo (site/app/notch-demo.tsx) and spotify-player.tsx should be lazy-loaded below the fold (`next/dynamic`) or load the Spotify iframe only on click (facade, `loading="lazy"`). Protects INP and TBT as the page grows.
4. (Low) `sizes` and srcSet include 3840w for screenshots only 1320px wide; set `images.deviceSizes` in site/next.config.ts to cap at 1200-1920, avoiding useless variants.
5. (Low) Deployed CSP-Report-Only lacks `frame-src https://open.spotify.com` that source has: deploy is stale vs source; redeploy.
6. (Low) Audio in site/public/audio (3.4 MB m4a): ensure `preload="none"` on audio elements.
7. Add `@vercel/speed-insights` or web-vitals reporting to get real INP/LCP field data, since CrUX is unavailable.

Tooling caveat: no desktop run, no per-metric values.
