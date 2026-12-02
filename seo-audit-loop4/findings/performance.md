# Performance, loop 4 (lab, Lighthouse 13.5.0 mobile, sandboxed Chromium)

Score 96 (loop3: 97). Home runs 97/96/96; /features/voice 100; /docs/install 100.

| Page | LCP | TBT | CLS |
|---|---|---|---|
| / (3 runs) | 2586, 2727, 2655 ms (median 2655) | 0, 30, 3.5 ms | 0 |
| /features/voice | 1381 ms | 0 | 0.003 |
| /docs/install | 1373 ms | 0 | 0 |

Fonts preloaded on home: 1 woff2 (loop3: 3). Home LCP did not improve (2576 to 2655 median, within noise), so fonts were not the main cause; likely render-blocking CSS under throttling. Next: experimental.inlineCss, fallback-font metrics for the header text.
Sandbox: Lighthouse ran with the Chromium sandbox on; no --no-sandbox used. PSI keyless was rate limited, so no field data. Wrapper (lighthouse_agentic.py) scores: 96, 97, 97.
