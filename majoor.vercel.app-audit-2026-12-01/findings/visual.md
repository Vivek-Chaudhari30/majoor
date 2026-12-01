# Visual audit: majoor.vercel.app

Score: 84/100. Pages: /, /features/voice, /compare/notchnook. Desktop 1920x1080 and mobile 375x812 (2x capture).
Sandbox: analyze_visual.py reported `sandbox: true`, so rendering was sandboxed. Light theme was captured. Dark theme was not captured.

## What works
- Above the fold is clear: "The super notch for your Mac." H1, a "Free, open-source notch app for macOS" pill, and a one-line feature summary.
- Download CTA: dark primary "Download for Mac" button plus a header CTA on desktop. On mobile it sits at about y=560-610 CSS px, above the 812px fold, with a "Download" button in the header.
- Version and trust line under the CTA: v1.6.0, macOS 14+, Apple Silicon and Intel, MIT.
- No horizontal scroll, overlap or text overflow on any page. Viewport meta is present. Base font is 16px.
- Mobile CTAs are large (about 215x52 CSS px).
- Sub-pages have breadcrumbs, a clear H1, a dated lead paragraph and a compare table that is readable on desktop.
- Hero mockup shows the actual product (notch over a macOS desktop).

## Findings
1. Mobile header has no navigation menu (Medium). Features, Compare, Docs and GitHub links disappear below desktop width, with no hamburger. Only the logo, theme toggle and Download remain. Mobile users can't reach the Features and Compare pages from the header.
2. Small footprint of the theme toggle and version chip (Low). The theme toggle icon is about 15-20 CSS px visually. Confirm its hit area is at least 24x24 (WCAG 2.5.8) and aim for 44px. I could not measure it directly because no scriptable browser was available.
3. Hero meta line is small (Low). The "v1.6.0 · released ... · MIT licensed" line is about 13px on desktop at mid-grey on cream. There is a missing space before "macOS" ("2026· macOS"). Check contrast is at least 4.5:1.
4. Compare table on mobile (Low, unverified). I did not screenshot it below the fold. Verify the table scrolls inside its own container and the page itself doesn't scroll sideways.
5. The tool's `cta_visible:false` is a false negative. The screenshots show the CTA clearly visible, so ignore it.
6. Dark theme not verified (Low). A toggle exists. Check contrast of the pink highlight and the mid-grey body text in dark mode.

## Mobile
No hamburger (finding 1). Text is legible. The hero keeps the H1 at 3 lines and the CTA above the fold.
