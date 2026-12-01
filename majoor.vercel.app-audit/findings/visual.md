# Visual findings: majoor.vercel.app

Score: 84/100. Browser sandboxed: yes.

## Issues
- [medium] Hero subtitle and version badge contrast below 4.5:1 (light theme): Sampled pixels: subtitle grey ~#88817A on cream ~#FBF1E4 is about 3.4:1; the v1.5.1 badge about 3.0:1. Fails WCAG 1.4.3 for normal text (subtitle is ~18px, not large). Fix: Darken muted text token to ~#6B645C or darker (>=4.5:1) and the badge text likewise.
- [low] Dark theme and notch demo interactions not measured: Tooling could not run custom DOM scripts, so dark-theme contrast, below-the-fold demo overflow, programmatic horizontal-scroll check and touch-target sizes were not measured. Screenshots show header controls (theme toggle ~ 30px, Download ~ 120x40 on mobile) look adequately sized. Fix: Manually verify dark theme contrast, scrollWidth==clientWidth at 320/375px, and that all demo controls are >=24x24 CSS px.
- [low] Notch demo menu bar text very small on mobile: Demo scales down at 375px: notch labels (Golden Hour, CPU/RAM) render around 6-7px effective. It is decorative but unreadable. Fix: Hide CPU/RAM readout or raise demo scale on narrow screens.

## What works
- Download CTA visible above the fold on mobile (375x812, y~800-900 of 1624px 2x capture, plus header button) and desktop (also in sticky-style header)
- H1 fully visible above the fold; clear value proposition
- No horizontal scroll evident at 375px; screenshot width exactly 2x viewport
- Primary buttons large (~215x52 CSS px mobile) well above 24px and near 48px guidance
- Mobile layout stacks CTAs cleanly; nav collapses to theme toggle + Download
- Notch demo scales to container at both viewports
- No console errors on render
