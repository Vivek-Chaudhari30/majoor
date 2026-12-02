# Performance (loop 2)
Score 92/100 (loop 1: 94). Lab only: Lighthouse 13.5.0 local mobile, 2026-12-02. PSI was rate-limited (no API key), no CrUX.

| Page | Perf |
|---|---|
| / | 84, then 98 on rerun (noisy) |
| /features/voice | 98 |
| /docs/install | 100 |

Actual LCP/TBT/CLS values could not be extracted. The wrapper prints only the category score and deletes the raw JSON, and no standalone lighthouse binary is installed. Supplying a Google API key for PSI would fix this.

Measured:
- TTFB 0.106 s (Vercel HIT). HTML 173 KB raw, 24 KB brotli.
- Home JS about 241 KB br (14 files; largest 72, 41, 41 KB). CSS 11.4 KB.
- Fonts: 3 woff2, 127 KB (74.6, 29.3, 23.1), all preloaded.
- Favicon /icon.png: 18,429 B (was 345,745 B), served live, declared 128x128. Resolved.
- Screens: home.png 134 KB, stats 158 KB, prompter 115 KB; served via next/image with 7 widths (640-2048, q75); fallback src is 2048w. Below-fold images lazy.
- Audio: 3 m4a at about 1.2 MB each (3.5 MB), outside the initial load.
- CSP now includes frame-src spotify (report-only).

Recommendations:
1. Medium: the homepage swing (84 to 98) points to hydration jitter. Defer notch-demo and spotify-player with next/dynamic or a facade, then re-measure.
2. Low: trim font weights; set images.deviceSizes; check the 173 KB HTML payload; confirm audio preload=none.
3. Low: add Speed Insights for field INP/LCP.
