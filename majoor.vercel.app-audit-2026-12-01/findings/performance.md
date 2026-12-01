# Performance findings (LAB DATA ONLY)

Source: local Lighthouse 13.5.0 (claude-seo wrapper), 2026-12-01. PSI quota exhausted (429, not retried); no CrUX/field data exists. INP cannot be measured in lab; TBT is a proxy only.

Score: 88/100 (judgement from lab runs).

| Page | Form | Perf | LCP | TBT (INP proxy) | CLS | Weight |
|---|---|---|---|---|---|---|
| Home run 1 | mobile | 100 | 1.7 s | 30 ms | 0 | 683 KiB |
| Home run 2 | mobile | 92 | 2.6 s | 270 ms | 0 | |
| Home run 3 | mobile | 95 | 2.3 s | 190 ms | 0 | |
| Home (wrapper cold run) | mobile | 61 | n/a | n/a | n/a | outlier |
| Home | desktop | 100 | 0.4 s | 0 | 0 | 719 KiB |
| /features | mobile | 98 | 2.3 s | 0 | 0 | 700 KiB |
| /compare/notchnook | mobile | 98 | 2.4 s | 50 ms | 0 | |

TTFB 60-160 ms. LCP element is the header wordmark text; LCP breakdown TTFB 136 ms + render delay 253 ms.

## What works
- CLS 0 everywhere; dimensions on images.
- Fast edge TTFB; text LCP; 3 preloaded woff2 fonts, font-display passes.
- next/image with srcset, lazy screenshots; static assets immutable 1 y; JS brotli.
- Audio not fetched on load (preload=metadata in chunk); 3 files 1.1-1.2 MB each, immutable, Range supported.

## Findings
1. Medium: /icon.png is 338 KiB (1024x1024), must-revalidate, half of initial weight. Ship small icons + icon.svg.
2. Medium: Mobile TBT 30-270 ms and LCP up to 2.6 s from notch-demo hydration (70+40+19 KiB JS, 26 KiB unused, 14 KiB legacy). Lazy-load demo with next/dynamic, modern browserslist.
3. Low: 11 KiB CSS render-blocking (~140 ms); consider inlineCss.
4. Low: audio 3.4 MB; use preload=none until gesture, re-encode lower bitrate.
5. Info: set images.formats avif/webp; fallback src is w=3840.
6. Info: /docs returns 404 (index missing).

Caveats: lab variance high; deployed build may differ from local site/ source.
