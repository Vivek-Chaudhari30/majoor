# Performance audit: majoor.vercel.app (2026-12-01)

Data: LAB ONLY (local Lighthouse 13.5.0, mobile, performance category). No PSI key or CrUX credentials, so field LCP/INP/CLS at p75 are UNAVAILABLE. INP cannot be measured in lab (TBT only); no CWV pass/fail verdict is possible from field data.

## Scores (lab, mobile)
- /  99 (baseline 88 on 2026-11-30)
- /features 100
- /compare/notchnook 100

## Evidence
- TTFB ~0.12s (Vercel edge, x-vercel-cache HIT). HTML 162 KB raw / ~30 KB compressed (/features 51 KB, /compare/notchnook 58 KB raw).
- Cache: /screens/home.png, /audio/*.m4a, /_next/static/* (css) and /_next/image variants all `public, max-age=31536000, immutable` (baseline max-age=0 fixed). HTML is max-age=0, must-revalidate (correct).
- JS: 9 chunks, ~206 KB compressed total, all non-blocking (script preload fetchPriority=low). One CSS file 57.7 KB (render-blocking, normal for Next).
- Fonts: next/font self-hosted, 3 woff2 preloaded (Geist, Geist Mono, Caveat), no third-party font requests.
- Images: next/image with width/height, srcset and sizes; /_next/image serves WebP (home.png 133 KB PNG -> ~23 KB WebP at w=1200). Source PNGs: home 134 KB, stats 158 KB, prompter 115 KB.
- Audio: three m4a ~1.2 MB each (3.6 MB), immutable cache; not loaded on first paint (verify preload=none).
- /_next/static/chunks/x returned 404 with max-age=0 (expected for a fake path).

## Findings
1. Low: All page images, including above-the-fold ones, render with loading="lazy" (home.png is in the gallery, but the first visible screenshot and pill.png are lazy too). Lighthouse still scores 99, but if an image is the LCP element, add `priority` to the first visible one to remove lazy-load delay.
2. Low: Audio files are 1.2 MB each. Confirm `preload="none"`; consider re-encoding at lower bitrate.
3. Low: Homepage CSS 57.7 KB and ~206 KB JS; fine now, watch growth.
4. Info: Missing field data. Add a PSI key / CrUX access to verify p75 LCP, INP, CLS.

## What works
Immutable caching on all static assets, WebP/AVIF resizing, dimensions set (CLS safe), self-hosted preloaded fonts, low TTFB, no third-party scripts (CSP default-src 'self').
