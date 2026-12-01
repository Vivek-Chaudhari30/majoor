# Performance findings: https://majoor.vercel.app

Score: 88/100 (Images sub-score 80). Lab only; no field data.

## Measurements
- Lighthouse 13.5.0 mobile performance: 98/100 (LAB, local, single run). LCP/CLS values not output by the tool.
- Field (CrUX): UNAVAILABLE. No Google API credentials; PSI keyless quota rate limited. INP cannot be assessed in lab.

## Findings
1. MEDIUM: Static assets use cache-control max-age=0, must-revalidate (audio 3.4MB, screens 450KB). Add long-lived immutable headers for /audio and /screens.
2. MEDIUM: next/image has no `sizes`; srcset requests 1920w/3840w from 1320px sources (src falls to w=3840). Add sizes, cap widths.
3. LOW: Audio object created on mount with preload=metadata; defer until interaction, lower bitrate (~1.2MB per track).
4. LOW: All images lazy; verify LCP element, add priority if it is an image.
5. INFO: No field data; set up API key.

## What works
98 Lighthouse, width/height set on images (no CLS), alt text, 3 preloaded woff2 fonts, audio not eagerly preloaded, small JS (8 scripts), ~450KB PNG total.
