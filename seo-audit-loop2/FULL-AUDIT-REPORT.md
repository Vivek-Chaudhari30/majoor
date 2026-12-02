# SEO audit, loop 2: majoor.vercel.app (2026-12-02)

**Health score: 89/100** (loop 1: 85). It was measured on the live site after the loop-1 fixes were deployed to production. 13 pages crawled, crawl complete, 0 errors.

| Category | Weight | Loop 1 | Loop 2 |
|---|---|---|---|
| Technical SEO | 22 | 91 | 92 |
| Content quality | 23 | 82 | 86 |
| On-page SEO | 20 | 88 | 93 |
| Schema | 10 | 78 | 88 |
| Performance (lab) | 10 | 94 | 92* |
| AI search readiness | 10 | 74 | 77 |
| Images | 5 | 82 | 86 |

\*Lab noise. The homepage scored 84 and then 98 on back-to-back Lighthouse runs.

Other scores, loop 1 → loop 2:
- Visual/mobile: 68 → 80
- SXO gap: 70 → 77
- Citability: 72 → 78
- Sitemap: 94 → 94
- Agent-UX: 100 → 100

Backlinks are still "insufficient data". Grounding check: Majoor appeared in 0 of 6 queries in both loops. That needs off-site work.

## Fixed after loop 2 (deployed, not yet re-audited)

- **og:image regression:** subpages emitted no `og:image` / `twitter:image`. `pageMetadata()` now names the card image, and every page serves it.
- **Last touch targets under 24px:** footer GitHub and author links, breadcrumb links, "or get the .zip" and the "How agent alerts work →" style links.
- **"Default" wording:** the shortcut is now described as "Control+Option by default" in the homepage FAQ, the site definition and the SoftwareApplication feature list. The voice meta description is now 157 characters.
- **Hero:** now says "works on Macs without a notch". This is verified against /docs/install#no-notch.
- **Schema:**
  - The auto WebPage takes its name from the H1 (e.g. "Notch apps for Mac, compared").
  - Removed `codeRepository`, which isn't valid on SoftwareApplication.
- **Sitemap lastmod:** `/` and `/features/voice` now show 2026-12-02. That's when they actually changed; the other pages stay at 2026-12-01.

## Left open on purpose

- **Gallery image is lazy:** it's below the fold, so `priority` would slow the real LCP.
- **Notch demo is not lazy-loaded:** it's the hero content, so deferring it would hurt LCP and CLS.
- **CSP is report-only with `unsafe-inline`:** tightening it needs nonces, which is a separate change.
- **New compare rows and pages (Droppy, Atoll, Vibe Island, a Codex setup doc, a teleprompter comparison):** competitor facts must be checked on the vendors' own sites first.
- **Off-site work (biggest lever):**
  - AlternativeTo, Product Hunt, MacUpdate, a Homebrew cask, awesome-mac.
  - Show HN and r/macapps posts, a YouTube demo.
  - Social profiles added to `sameAs`.
  - A custom domain.
  - A Google API key so PSI, CrUX and the Lighthouse Agentic fraction can be measured.
