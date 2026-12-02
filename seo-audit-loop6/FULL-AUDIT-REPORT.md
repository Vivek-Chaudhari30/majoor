# SEO audit, loop 6: majoor.vercel.app (2026-12-02)

**Health score: 93/100** (loop 5: 92). This loop audited the live site after the new install guide shipped: four first-launch screenshots and download steps. 13 pages, crawl complete, 0 errors.

| Category | Weight | Loop 1 | Loop 5 | Loop 6 |
|---|---|---|---|---|
| Technical | 22 | 91 | 94 | 94 |
| Content | 23 | 82 | 89 | 90 |
| On-page | 20 | 88 | 94 | 95 |
| Schema | 10 | 78 | 94 | 93 |
| Performance (lab, sandboxed) | 10 | 94 | 96 | 97 |
| AI search readiness | 10 | 74 | 82 | 84 |
| Images | 5 | 82 | 94 | 95 |
| **Weighted** | | **85** | **92** | **93** |

| Supporting check | Loop 6 |
|---|---|
| Visual | 92 |
| Citability | 91 |
| SXO gap | 83 |
| Sitemap | 98 |
| Agent-UX | 100 |
| Backlinks | no data |
| Grounding queries showing Majoor | 0/6 |

## /docs/install, as reviewed

- **SXO:** 80/100. Both the first-time-user and "is this safe?" personas scored 76.
- **Citability:** 88.
- **Screenshots:** served as WebP through next/image, about 90 KB in total. They have width and height set, so CLS is 0, plus descriptive alt text. They're lazy-loaded below the fold and match the text.
- **Page speed:** the install page scores 100 in Lighthouse, with LCP around 1.4–1.5 s.

## Fixed after loop 6 (deployed, not re-audited)

- **Install guide:**
  - New title: "Install Majoor on Mac: First Launch & Open Anyway Steps".
  - The description names "Not Opened" and Open Anyway.
  - The step-2 H2 now quotes "“Majoor” Not Opened". Its lead covers the exact macOS wordings, including "unidentified developer", and explains why the warning appears.
  - Step 1 says where the Download button is.
  - TechArticle `image` is now the first screenshot.
  - The screenshots' `sizes` attribute was tightened.
- **Download path:**
  - "First launch needs one extra click" plus a link to `/docs/install#first-open`, placed under the hero CTA, the homepage's final CTA, and the shared download block on every subpage.
- **Homepage LCP:** removed the 0.9 s opacity/blur entrance animation from the hero H1, which was the LCP element at 2.58 s lab.
- **Repo rename** (`my_majoor` → `majoor`): updated the site (`GITHUB_REPO`, compare and install links, llms.txt, the notch demo), `Majoor/Info.plist` `SUFeedURL`, `scripts/release.sh` and `scripts/release-install.md`.

## Still open

- **Off-site, the main lever:** AlternativeTo, Product Hunt, MacUpdate, a Homebrew cask, a YouTube demo, Show HN and r/macapps, and social profiles added to `sameAs`. Also a custom domain and a Google API key.
- **Competitor-research pages:** a Claude Code notch apps compare page (Vibe Island and the open-source rivals), more /compare rows, and a teleprompter rival table.
- **Optional:**
  - Lazy-load the notch demo (the inline RSC payload is about 226 KB).
  - Add `images.minimumCacheTTL`. Don't make /install immutable, because those screenshots are re-captured under the same names.
  - Add a Codex limits FAQ.
  - Set `inert` and a title on the Spotify iframe.
