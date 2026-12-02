# Performance, loop 6 (lab, Lighthouse 13.5.0 mobile, sandbox ON)

Score: 97/100 (loop5: 96). No field data.

| Page | Runs (perf) | LCP | TBT | CLS | LCP element |
|---|---|---|---|---|---|
| / | 97,97,97 | 2581/2583/2587 ms (median 2583, marginal fail) | 73/5/0 | 0 | h1.rise hero headline |
| /docs/install | 100,100 | 1527/1380 ms | 8/2 | 0 | intro paragraph (text) |
| /features/voice | 100 | 1678 ms | 1 | 0.003 | n/a |

## Vs loop5
Home FCP 1530 to ~1010 ms (inline CSS revert helped), install LCP 2430 to ~1450 ms, install score 97 to 100. Home LCP 2423 to 2583 ms (just over 2.5 s): LCP is the h1 with the `.rise` 0.9 s opacity/blur entrance animation, about 1.5 s after FCP.

## Install screenshots
All four go through next/image: webp via /_next/image, loading=lazy, width/height set (no CLS), sizes 640/290/505/290px. Transfer 21+19+24+26 = ~90 KB (PNG sources 70-133 KB). None is an LCP candidate. Lighthouse image-delivery 0.5: images 1 and 3 fetched at w=1200/1080 for 662/623 css px (~29 KB waste). /_next/image responses are `max-age=0, must-revalidate`.

## Fixes
1. Drop the `.rise` animation on the hero h1: site/app/page.tsx, site/app/globals.css (line 88).
2. site/app/docs/install/page.tsx Shot(): use `sizes={`(min-width: 768px) ${max}px, 100vw`}` and tune deviceSizes in site/next.config.ts.
3. site/next.config.ts: images.minimumCacheTTL = 1 year; add `/install/:path*` to the immutable headers.
4. Lazy-load the notch demo in site/app/page.tsx (HTML ~357 KB).
5. Add Vercel Speed Insights.

Sandbox: ON for all runs, no warnings.
