# Backlinks (Tier 0: Common Crawl + verification)

**Health score: INSUFFICIENT DATA** (fewer than 4 factors have data).

| Metric | Value | Source |
|---|---|---|
| majoor.vercel.app in CC graph | No (in_crawl false) | CC cc-main-2026-sep-oct-nov (0.50) |
| vercel.app (shared) PR rank 313, HC rank 740, 183,591 hosts | Context only, not majoor's | CC (0.50) |
| GitHub repo | 4 stars, 0 forks, homepage field = site | GitHub API (0.95) |
| Homepage outbound | GitHub profile, repo, v1.6.0 dmg/zip/tag only | Parsed (0.95) |
| README links to site | Yes | Parsed (0.95) |

## Limitations
- vercel.app is a shared domain; domain-level CC metrics reflect vercel.app as a whole, not this site.
- Absence from CC likely means new/small host; it does not prove zero links.
- No referring domains, anchors, spam, velocity or geo data at Tier 0. No backlink list supplied, so verify_backlinks.py was not run.

## Findings
1. High: shared vercel.app domain limits authority. Move to custom domain with 301s before link building. Effort Medium.
2. Medium: no measurable profile; add Moz/Bing/DataForSEO key. Effort Low.
3. Medium: no third-party listings evident; submit to awesome-mac, AlternativeTo, Product Hunt, Show HN, Homebrew cask. Effort Medium.
4. Low (positive): site and repo link reciprocally.
5. Low: outbound links only to GitHub; no risk.

See backlinks.json for verify_checks.
