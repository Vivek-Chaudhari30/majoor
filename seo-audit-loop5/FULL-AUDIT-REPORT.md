# SEO audit, loop 5: majoor.vercel.app (2026-12-02), with the final summary

**Health score: 92/100.** 13 pages crawled, crawl complete, 0 errors. Audited live with every earlier fix deployed.

## Where the site landed

| Category | Weight | Loop 1 | Loop 2 | Loop 3 | Loop 4 | Loop 5 |
|---|---|---|---|---|---|---|
| Technical | 22 | 91 | 92 | 94 | 94 | 94 |
| Content | 23 | 82 | 86 | 86 | 87 | 89 |
| On-page | 20 | 88 | 93 | 93 | 93 | 94 |
| Schema | 10 | 78 | 88 | 91 | 94 | 94 |
| Performance (lab) | 10 | 94 | 92 | 97 | 96 | 96 |
| AI search readiness | 10 | 74 | 77 | 78 | 80 | 82 |
| Images | 5 | 82 | 86 | 92 | 93 | 94 |
| **Weighted** | | **85** | **89** | **90** | **91** | **92** |

| Supporting check | Loop 1 | Loop 5 |
|---|---|---|
| Visual / mobile | 68 | 92 |
| Citability | 72 | 90 |
| SXO gap | 70 | 81 |
| Sitemap | 94 | 99 |
| Agent-UX | 100 | 100 |
| Backlinks | no data | no data |
| Grounding queries showing Majoor | 0/6 | 0/6 |

## Fixed after loop 5 (deployed)

- **FAQPage schema:** /features/agent-alerts, /compare/notchnook and /compare/boring-notch now mirror their visible "Questions" sections. `faqLd()` is in `components.tsx`.
- **Reverted `experimental.inlineCss`:** the stylesheet is 61 KB raw, not ~12 KB.
  - Homepage LCP dropped from 2655 to 2423 ms.
  - /docs/install LCP rose from 1373 to 2430 ms, and FCP rose on every page.
  - The net effect was negative.
- **Headings:** the /features spoke cards are now h3 under the question h2.
- **Lead answers:** the dictation lead opens with "Yes.", and the agent-alerts lead is no longer a fragment.
- **Dates:** /compare/notchnook is dated 2026-12-02 (FAQ added).

## What's left, by owner

### Off-site (you): the only real lever left

On-site scores are near their ceiling. Majoor still appears in 0 of 6 AI and search grounding queries, the domain isn't in Common Crawl, and no third party links to it.

1. List on AlternativeTo (as an alternative to Boring Notch, NotchNook and Alcove), Product Hunt and MacUpdate.
2. Publish a Homebrew cask, and open PRs to awesome-mac and awesome-swift.
3. Post a 30–60 s YouTube demo, then Show HN and r/macapps.
4. Create X and LinkedIn profiles, then add them and the YouTube channel to `sameAs` in `site/app/page.tsx`.
5. Consider a custom domain before link building (301 redirects from vercel.app).
6. Add a Google API key, so PSI, CrUX and the Lighthouse Agentic fraction can be measured.

### Code, needs competitor research first

- A Claude Code notch apps comparison: Vibe Island and the open-source Code Island, CodeIsland and open-vibe-island.
- More /compare rows: Droppy, NotchNest, ComfyNotch.
- A 3-way Boring Notch vs NotchNook vs Majoor page.
- A teleprompter rival table.

### Code, small or optional

- Homepage LCP: trim the notch demo's inline RSC payload (226 KB raw) by lazy-loading below-fold sections.
- A Codex limits FAQ in /docs/claude-code-setup.
- Pages for clipboard, notes and timers.
- `inert` and a title on the Spotify iframe after it loads (`spotify-player.tsx`).
- Enforce the CSP and add `object-src 'none'`.

### Accepted, no action

- The below-fold gallery image is lazy.
- CSP is report-only.
- The homepage canonical has no trailing slash.
- The home FAQPage gets no Google rich result since May 2026, but is harmless.
- `www.` certificate mismatch on vercel.app.
