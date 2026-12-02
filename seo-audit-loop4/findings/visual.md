# Visual audit, loop 4 (majoor.vercel.app)
Visual 91 (loop3 90), Images 93 (loop3 92).
Screenshots: /Users/vivek/Developer/CODES/my_majoor-1/seo-audit-loop4/screenshots/ (home, features, compare, docs-install; desktop and mobile ATF).
- Version badge hidden below 640px: confirmed, header is clean at 375px.
- Esc closes mobile menu: implemented in mobile-menu.tsx (onKeyDown, refocus summary); not run live.
- Agents section: two links side by side, py-1 gives ~31px targets.
- Fonts: only Geist preloaded; Caveat eyebrows render fine on features/compare ATF; CLS not measured.
- og:image/twitter:image present on 8 pages.
- Remaining: compare 'Open an issue' 21px; no aria-expanded on menu.
- Limitation: custom Playwright script blocked by the runtime allowlist, so DOM overflow, live menu test, dark mode and CLS were not measured. See visual.json.
