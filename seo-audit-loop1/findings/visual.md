# Visual, mobile and image audit: https://majoor.vercel.app (2026-12-01)

Screenshots: `screenshots/{home,features,compare,docs}_{desktop,mobile}_atf.png` (1920x1080 / 375x812), plus `*_mobile_full.png`.
Browser sandbox: normal (no warning seen).

## Above the fold
- H1 "The super notch for your Mac." visible on desktop and mobile; primary CTA "Download for Mac" (dark filled, 178x41) is above the fold on both, with a secondary "Star on GitHub". Header also has a Download button. Clear. PASS.
- Hero uses text, no heavy image, so no LCP image risk.

## Mobile (375px)
- No horizontal scroll on home, features, compare, docs (scrollWidth 375). PASS. Only SVG decoration measured past the edge (clipped).
- Header nav (Features / Compare / Docs / GitHub) is `hidden` below `sm` and there is NO hamburger or alternative menu. On mobile, header offers only logo, version, theme toggle, Download. Primary nav is reachable only via the footer links (far down, ~12000px on home). Medium issue (components.tsx header nav uses `hidden ... sm:flex`; add a menu button or a compact nav row).
- Base font 16px. OK.

## Touch targets (WCAG 2.2 SC 2.5.8, 24px)
- Header: theme toggle 32x32, Download 123x41, logo 107x34: pass.
- Fail (<24px tall, inline links with no spacing exemption concerns): footer links (18px tall: Privacy, Changelog, File shelf, Compare, etc.), "Learn more about ..." card links (20px), "How agent alerts work" (23px), "More about the file shelf/teleprompter" (23px), "Everything you can say" (19px), "Full install guide" (19px), "or get the .zip" (20px), version chip (18px), "Source on GitHub" (20px). On features page inline links "privacy", "install guide", "how it compares" 22px. Note 2.5.8 exempts links inline in a sentence of text and targets with enough spacing (24px circle not intersecting); stacked footer links at 18px height with small gaps are the likely real failures. Fix: py-1.5 / min-h-6 (ideally 44px on mobile) on footer and card links.

## Contrast
- Coral accent text rgb(232,102,79) on cream background = 2.9:1 (needs 4.5:1 at 13-15px; 3:1 at 26px bold is borderline at 2.63). Affects "Learn more about ..." links, "How agent alerts work", the "for people who code with agents" heading. FAIL AA. Use a darker coral (about #B8402B, ~4.6:1) for text.
- Mockup chips ("1 needs you" 1.5:1, "1 done" 1.8:1, "Allow" 1.9:1, "Finder" 1.2:1) are inside the decorative notch demo (light text on a dark island, my background-walk misreads it): treat as false positives.
- Body text and headline contrast OK in light theme. Dark theme is class-toggled, not prefers-color-scheme, so not separately sampled.

## Images
- Total raster images: 5 screenshots in public/screens (PNG, 13-158 KB, 1320px wide) + app icon svg + og/twitter PNG (99 KB, 1200x630) + app/icon.png (346 KB for an icon: oversized).
- Served via next/image (`/_next/image?...&w=3840&q=75`): auto-converted to WebP/AVIF by Vercel when the browser accepts it. Format PASS. Note `w=3840` requested for a 508px slot on desktop (srcset picked at 2x/3x or sizes ignoring): check `sizes` in `page.tsx:174`; hero tiles show rendered 508px but srcset resolution 3840 is wasteful. Verify the Content-Type/bytes of that request.
- Alt text: all content images have descriptive alt; decorative icons use alt="" (footer 28px, 64px). Header + CTA icon repeated with the same alt text 2x: acceptable, could be alt="" for the CTA icon. PASS.
- width/height attributes present on every img (no CLS). PASS.
- Loading: all images are `loading="lazy"`, including the 34px header logo (above the fold). The hero has no raster image, so LCP not harmed, but the logo should be `priority`. The screenshots are far down (top>4700px), so lazy is right.
- og:image present: `/opengraph-image.png` 1200x630 with type/width/height/alt; twitter:image likewise. PASS. Same file used for both, fine.
- Not found: no WebP/AVIF source assets (Next handles it), no responsive screenshots for mobile (319px slot uses the same file).

## Priorities
1. Add mobile navigation (hamburger or visible link row).
2. Darken coral text color for AA contrast.
3. Increase footer/card link hit areas to >=24px (ideally 44px on mobile).
4. Mark header logo `priority` (remove lazy); shrink app/icon.png (346 KB).
5. Check `sizes` on feature screenshots so the optimizer does not serve 3840w.
