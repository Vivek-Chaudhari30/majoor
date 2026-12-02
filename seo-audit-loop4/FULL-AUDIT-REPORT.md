# SEO audit, round 2 loop 2 (loop 4): majoor.vercel.app (2026-12-02)

**Health score: 91/100.** History: loop 1 85, loop 2 89, loop 3 90, loop 4 91. Audited live after the loop-3 fixes. 13 pages crawled, crawl complete, 0 errors.

| Category | Weight | Loop 3 | Loop 4 |
|---|---|---|---|
| Technical | 22 | 94 | 94 |
| Content | 23 | 86 | 87 |
| On-page | 20 | 93 | 93 |
| Schema | 10 | 91 | 94 |
| Performance (lab, median of 3, sandboxed) | 10 | 97 | 96 |
| AI search readiness | 10 | 78 | 80 |
| Images | 5 | 92 | 93 |

Other scores, loop 3 → loop 4:

| Check | Loop 3 | Loop 4 |
|---|---|---|
| Visual | 90 | 91 |
| Citability | 80 | 84 |
| SXO | 79 | 81 |
| Sitemap | 95 | 97 |
| Agent-UX | 100 | 100 |

Backlinks still have insufficient data. Majoor appeared in 0 of 6 grounding queries.

Homepage lab LCP is 2.65 s (header text). Removing the font preloads didn't move it, but it did speed up subpages (1.52 s → 1.38 s).

## Fixed after loop 4 (deployed, not yet re-audited)

- **CSS inlined** (`experimental.inlineCss`, ~12 KB of Tailwind). This removes the render-blocking stylesheet request that holds up homepage LCP.
- **Answer-first leads:** 10 question headings now open with a direct answer, with the numbers first and no trailing colons.
  - agent-alerts: "Why not…", "What does Majoor show…", "Can I approve…", "Can I see usage limits…", "Does it nag me…"
  - file-shelf: drop, drag/AirDrop, disk space (1 GB, 100 items, 1 day)
  - voice: how it works, what's sent to OpenAI
  - teleprompter: how to use it, screen-share hiding (the figure now sits after the answer)
- **/features lead answer:** trimmed to ~45 words.
- **Real dates:** /docs/install, /changelog and /features/teleprompter are now dated 2026-12-02.

## Left open

- **Off-site work** is the main gap: AlternativeTo, Product Hunt, MacUpdate, a Homebrew cask, a YouTube demo, Show HN, r/macapps, and social profiles added to `sameAs`.
- **FAQPage schema** on agent-alerts and the compare pages: Google shows no FAQ rich results now, so it's low value. The visible Q&A already exists.
- **Competitor-research pages:** a Claude Code notch apps comparison, more /compare rows, and a teleprompter comparison.
- **Spotify embed iframe:** add `inert` and a title after load (P3), in `spotify-player.tsx`.
- **PSI / CrUX:** need a Google API key.
