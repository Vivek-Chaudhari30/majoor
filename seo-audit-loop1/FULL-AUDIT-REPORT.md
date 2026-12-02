# SEO audit, loop 1: majoor.vercel.app (2026-12-01)

**Health score: 85/100** (weighted). 13 pages crawled, crawl complete, 0 errors. Audited the live site (the audit scripts refuse localhost).

| Category | Weight | Score |
|---|---|---|
| Technical SEO | 22 | 91 |
| Content quality | 23 | 82 |
| On-page SEO | 20 | 88 |
| Schema | 10 | 78 |
| Performance (lab) | 10 | 94 |
| AI search readiness | 10 | 74 |
| Images | 5 | 82 |

Also measured: sitemap 94, visual/mobile 68, SXO gap 70, agent-UX heuristic 100. Backlinks: insufficient data (no Moz/Bing key; not in Common Crawl yet).

Specialist reports are in `findings/` (technical, content, schema, sitemap, performance, visual, geo, agentic, cluster, sxo, backlinks). Fix snippets are in `fixes/`.

## Fixed in code after loop 1

- Mobile header had no page links below 768px → added a menu (`site/app/mobile-menu.tsx`).
- Coral accent text was 2.9:1 → `--accent` is now #b0402a (5.2:1 on the background, 4.7:1 on the surface colour).
- Touch targets under 24px: footer links, version chip and "Learn more" links were enlarged.
- Header logo is now `priority` (it's above the fold). `app/icon.png` went from 346 KB to 18 KB (1024px → 128px).
- `poweredByHeader: false`. `images.deviceSizes` stops at 2048, so there are no more 3840w variants.
- robots.txt is now a static file with `Content-Signal: search=yes, ai-input=yes, ai-train=yes`. The access policy is unchanged.
- Schema:
  - Every subpage node now gets `isPartOf`, `inLanguage` and `image`.
  - TechArticles get `datePublished`, `publisher`, `mainEntityOfPage` and the Person `@id`.
  - The compare and changelog pages now have a WebPage node.
- Content:
  - Dictation (⌃⌥⇧) is now documented on /features/voice, /features and the homepage, with a homepage FAQ.
  - Added an "alternatives" FAQ.
  - The voice title no longer hard-codes ⌃⌥.
  - Every subpage now has a byline ("Updated … · By Vivek Chaudhari").
- Cannibalization: retitled /docs/claude-code-setup as a setup guide. /features/agent-alerts now links to it above the fold and asks "Why not just use terminal notifications?".
- Titles: changelog and privacy titles lengthened (`fixes/04-titles-and-descriptions.csv`).

## Not done in code (needs you, or unverified facts)

- **Off-site:**
  - List Majoor on AlternativeTo, Product Hunt and MacUpdate.
  - Add a Homebrew cask and open PRs to awesome-mac.
  - Post to Show HN and r/macapps.
  - Fill in the GitHub profile and add the social profiles to `sameAs`.
- **Custom domain:** pick one before any link building.
- **New pages:**
  - /compare/vibe-island, /docs/codex-setup and a "Claude Code notifications on Mac" guide.
  - These need competitor facts checked against the vendors' own sites first.
- **Short demo videos:** with VideoObject schema.
- **Google API key:** add one for PSI, CrUX and GSC. PSI hit its 429 quota, so the Lighthouse Agentic fraction wasn't measured.
