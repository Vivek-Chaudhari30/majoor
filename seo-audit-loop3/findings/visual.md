# Visual and Images audit, loop 3 (majoor.vercel.app)
Visual 90 (loop2 80), Images 92 (loop2 86).
- Spotify card removal: no gap. Hero order is CTAs, demo (708px tall), hint line, next section; sections tile with no blank band (checked 1920 and 375 after triggering scroll reveals).
- Hidden embed: 0 iframes in DOM on load (desktop and mobile), 60 Tab presses never hit an iframe; the player is injected on demand with aria-hidden. A11y tree has no stray iframe.
- Mobile menu live: details/summary aria-label "Menu" 40x40; items 206x41. Missing aria-expanded, Esc does not close. Version badge touches the wordmark at 375.
- Overflow: none on any page, either viewport. Base font 16px.
- Targets: only inline prose links and "Open an issue" (21px) are under 24px.
- Contrast: no failures light or dark outside mock UI in the notch demo.
- Images: alt present, width/height set, lazy below fold, next/image with sizes, og:image and twitter:image on all four pages.
- Note: captured with a local Chromium 1243 binary because the managed runtime's chromium 1255 is not installed (run /seo setup).
