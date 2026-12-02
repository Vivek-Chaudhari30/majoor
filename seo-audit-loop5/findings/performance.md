# Performance, loop 5 (lab, Lighthouse 13.5.0 mobile, simulated throttling, Chromium sandbox ON)
Score 96/100 (loop4: 96). No field data (no CrUX/PSI).

| Page | Score | LCP ms | TBT ms | CLS | FCP ms |
|---|---|---|---|---|---|
| / (3 runs) | 97, 97, 98 | 2582, 2423, 2283 (median 2423; loop4 2655) | 0, 0, 3 | 0 | ~1530 (loop4 1026) |
| /features/voice | 100 | 1825 (was 1381) | 0 | 0.003 | 958 |
| /docs/install | 97 | 2430 (was 1373) | 0 | 0 | 1530 |

LCP element (home): header logo text span "Majoor". Breakdown: TTFB 123 ms, load delay 0, render delay 108 ms; server response 45 ms. Render-blocking insight is now empty. Critical chain: HTML (40 KB br) then two woff2 files (75 KB + 23 KB) at 223 ms.

HTML: home is 357,266 bytes uncompressed (67.5 KB gzip), of which inline CSS 60.8 KB and inline RSC scripts 226 KB. Loop4 raw capture was 172,717 bytes (capture may differ).

Verdict: inlineCss helped home LCP median (-232 ms) but pushed FCP up about 500 ms and made subpages slower (install LCP +1 s, voice +0.4 s). Net mixed; subpage regression is the concern.

Next fixes
1. site/next.config.ts: the inlined CSS is ~61 KB, not 12 KB; fix the comment, trim CSS or revert inlineCss if subpage regression persists (re-measure; lab variance is large).
2. site/app/page.tsx: cut the 226 KB inline RSC payload by lazy-loading the notch demo and below-fold sections.
3. site/app/layout.tsx: drop preload for Caveat and Geist_Mono, restrict weights, keep adjustFontFallback so header text paints on a fallback font.
4. Add Vercel Speed Insights for real-user LCP/INP.

Sandbox: all runs used default Chrome sandbox (no --no-sandbox). The lighthouse_agentic.py --json output has only the category score, so metrics came from npx lighthouse@13.5.0.
