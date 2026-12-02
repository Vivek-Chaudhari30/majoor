# Backlinks (loop 3) - Tier 0, free sources only

Health score: **INSUFFICIENT DATA** (0 factors scored; no referring-domain, anchor, toxicity or velocity source).

| Metric | Value | Source |
|---|---|---|
| Common Crawl presence | Absent (no PageRank / harmonic centrality) | CC release cc-main-2026-sep-oct-nov, cached 2026-12-01 (domain-level, confidence 0.50) |
| Homepage outbound | github.com only: profile x2, repo x4, release tag, dmg x3, zip (v1.6.0) | Parsed raw HTML and live fetch (0.95) |

## Spotify embed
- No open.spotify.com href, iframe or script in the served HTML; "Spotify" appears only as plain text.
- `site/app/spotify-player.tsx` injects the Spotify iframe API and a hidden iframe at runtime. CSP allows open.spotify.com.
- Verdict: not a backlink. As an outbound reference it is weak, JS-only and invisible, with no anchor. Crawlers reading raw HTML will not see it.

## Changes vs loop 2
No change in Common Crawl or the homepage outbound set. 0 new backlinks.

## Priorities
- High: no authority or referring-domain data. Add a Moz key, or rely on manual checks.
- High: earn first third-party links (Product Hunt, Show HN, r/macapps, AlternativeTo, awesome-mac, Homebrew cask).
- Medium: only GitHub outbound.
