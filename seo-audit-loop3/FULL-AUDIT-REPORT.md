# SEO audit, round 2 loop 1 (loop 3): majoor.vercel.app (2026-12-02)

**Health score: 90/100** (loop 2: 89). Audited live after the Spotify card was removed (commit 0c3f386 was deployed first). 13 pages, crawl complete, 0 errors.

| Category | Weight | Loop 2 | Loop 3 |
|---|---|---|---|
| Technical | 22 | 92 | 94 |
| Content | 23 | 86 | 86 |
| On-page | 20 | 93 | 93 |
| Schema | 10 | 88 | 91 |
| Performance (lab, median of 3) | 10 | 92 | 97 |
| AI search readiness | 10 | 77 | 78 |
| Images | 5 | 86 | 92 |

Other scores:

| | Loop 2 | Loop 3 |
|---|---|---|
| Visual | 80 | 90 |
| SXO | 77 | 79 |
| Citability | 78 | 80 |
| Sitemap | 94 | 95 |
| Agent-UX | 100 | 100 |

**Spotify card removal:** the hidden player sends 0 requests and adds no iframe or a11y node until Play is pressed in the notch demo. There is no layout gap and no SEO or performance cost. Nothing on the site still mentions the separate card except the privacy page, which is now reworded.

Note: the performance agent ran Chrome with `--no-sandbox` for Lighthouse.

## Fixed after loop 3

- **Question headings:** 16 feature-page H2s are now questions, for answer-engine citability (agent-alerts, file-shelf, voice, teleprompter).
- **/features:** opens with "What can you do with the MacBook notch?" and a direct answer. The shortcut is described as "⌃⌥ by default".
- **Homepage:** has a WebPage node, and the Agents section now links to the setup guide.
- **Schema:**
  - /compare has an ItemList of the compared apps.
  - The /features `hasPart` items have `@id`.
- **Boring Notch page:** retitled "Boring Notch Alternative: Majoor vs Boring Notch", matching the NotchNook page.
- **Privacy wording:** updated for the hidden player.
- **Real dates:** 8 changed pages now show 2026-12-02 in the sitemap, the "Updated" line and `dateModified`.
- **Fonts:** Geist Mono and Caveat are no longer preloaded, so they don't compete with the hero text (LCP was 2.58 s).
- **Mobile header:** Esc closes the menu, and the version badge is hidden below 640px (it touched the wordmark).

## Still open

- **Off-site:** AlternativeTo, Product Hunt, Homebrew, social profiles in `sameAs`. Majoor appears in 0 of 6 grounding queries.
- **New pages that need competitor research:**
  - A Claude Code notch apps comparison (Vibe Island and the open-source rivals).
  - More /compare rows.
  - A teleprompter comparison.
- **Spotify embed iframe (P3):** it could get `inert` and a title after it loads. That code is `site/app/spotify-player.tsx`, owned by the session that built it.
- **Measurement:** a Google API key would allow PSI, CrUX and the Lighthouse Agentic fraction.
