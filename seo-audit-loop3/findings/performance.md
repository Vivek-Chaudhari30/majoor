# Performance (loop 3) - score 97 (loop 2: 92)

Lighthouse 13.5.0 local, mobile, 2026-12-02. Chrome ran with --no-sandbox (no browser sandbox). Lab only; no CrUX.

| Page | Score | LCP | TBT | CLS |
|---|---|---|---|---|
| / (3 runs) | 97, 97, 97 (median 97) | 2576 / 2580 / 2575 ms | 0 | 0 |
| /features/voice | 100 | 1526 ms | 0 | 0 |
| /docs/install | 100 | 1522 ms | 2 ms | 0 |

Home: FCP 1.01 s, SI 1.15 s, 19 requests, 370 KB, TTFB 0.16 s. LCP is the header "Majoor" text (not an image), just over 2.5 s under simulation. Breakdown: TTFB 192 ms + render delay 155 ms. Render-blocking CSS (11.7 KB) and 3 woff2 files (123 KB) drive the rest.

## Spotify hidden embed
- Not loaded on first paint: 0 requests to open.spotify.com or Spotify CDNs, 0 bytes, 0 ms TBT. Third-parties insight is empty.
- Code confirms it: `site/app/spotify-player.tsx` `start()` only runs from `spotify.play()`, called from `site/app/notch-demo.tsx` on a play press.
- Cost once played (static curl, brotli): iframe-api script 1.3 KB, embed HTML 10 KB, 18 embed-cdn JS files about 2.1 MB, plus streaming and cookies (not measured; no interaction run).
- Loop 2's 84-vs-98 variance did not reproduce (97 x3), so the Spotify change is not hurting.

## Fixes
1. LCP margin (`site/app/layout.tsx`, `site/next.config.*`): fewer font weights, consider inlining CSS, to get under 2.5 s with headroom.
2. Optional: warm the embed on pointerenter of the play button in `notch-demo.tsx`, never on load.
3. Keep CSP frame-src/script-src for open.spotify.com when it moves from report-only to enforced.
4. Minor: `prefetch={false}` on distant Links (3 `_rsc` fetches); add Speed Insights for field data.
