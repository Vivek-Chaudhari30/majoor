# Action Plan: majoor.vercel.app

Health score today: **64/100**. Every task lists where the work happens (surface), its effort, what it depends on or unblocks, a check for whether it worked, and an early signal to watch.

## Quick wins (days 1–7)

| # | Task | Priority | Surface | Effort | Depends on / unblocks | Verify / falsify | Leading indicator |
|---|---|---|---|---|---|---|---|
| 1 | Add `site/app/robots.ts` + `site/app/sitemap.ts` | High | Codebase | Low | Unblocks Search Console sitemap submission | `curl -I /robots.txt /sitemap.xml` returns 200 | GSC "Sitemap: Success", 1 URL discovered |
| 2 | `alternates.canonical: "/"` in `layout.tsx` | Medium | Codebase | Low | — | `<link rel="canonical" href="https://majoor.vercel.app/">` in HTML | GSC "user-declared canonical" = "Google-selected canonical" |
| 3 | Add MIT `LICENSE` to the repo | High | Codebase | Low | Unblocks `license` in JSON-LD and the "open source" claim | GitHub sidebar shows "MIT license" | GitHub API `licenseInfo` not null |
| 4 | Embed `fixes/01` + `fixes/02` JSON-LD in `page.tsx` | High | Codebase | Low | Depends on #3. Resolve the softwareVersion TO CONFIRM item first. | Schema Markup Validator shows 0 errors | GSC Enhancements picks up the entity |
| 5 | Fix GitHub description ("menu-bar" → notch), add topics, update README version | Medium | Off-site | Low | Entity consistency for #4 | Repo description matches the site title concept | Repo appears for "notch app" GitHub topic search |
| 6 | Reword "Nothing leaves your Mac" (`page.tsx:421`) | High | Codebase | Low | Trust prerequisite for launch listings | No absolute privacy claim on the page | Fewer privacy questions in issues and comments |
| 7 | New title and description from `fixes/04` | Medium | Codebase | Low | — | View source shows the new `<title>` | GSC impressions for "notch app" queries start appearing |
| 8 | `priority` + `sizes` on hero screenshot; cap widths | Medium | Codebase | Low | — | No 3840w requests in DevTools | Lab LCP stays below 2.5s |
| 9 | Immutable cache headers for `/audio/*`, `/screens/*` | Medium | Codebase | Low | — | `curl -I` shows `max-age=31536000, immutable` | Repeat-visit transfer size drops |

## Strategic investments (weeks 2–8)

| # | Task | Priority | Surface | Effort | Depends on / unblocks | Verify / falsify | Leading indicator |
|---|---|---|---|---|---|---|---|
| 10 | Visible FAQ section on `/`: free/license, non-notch Macs, permissions, OpenAI and privacy, macOS version, updates, `~/.claude` changes and undo | High | Codebase | Low | Raises citability. No FAQPage schema (FAQ rich results retired 2026-05-07). | Each answer works as a standalone passage | Page cited in AI answers for "is Majoor free / safe" |
| 11 | "Requirements and permissions" strip under the hero (macOS 14+, size, MIT, Accessibility/Mic rationale) | Medium | Codebase | Low | Supports launch conversions | Visible without scrolling on 1280×800 | Download clicks per visit (needs analytics) |
| 12 | `/compare` page: Majoor vs NotchNook, Boring Notch, Alcove | High | Codebase | Medium | Depends on #1 (add to sitemap) | Indexed in GSC | Impressions for "notchnook alternative" |
| 13 | `/features/agent-alerts` (Claude Code and Codex) | High | Codebase | Medium | Low-competition queries | Indexed | Impressions for "claude code notification mac" |
| 14 | Launch: Show HN, r/macapps, Product Hunt; AlternativeTo listing as an alternative to NotchNook and Boring Notch; a 60s YouTube demo | High | Off-site | Medium | Depends on #3, #5, #6 (trust first) | Listings live and linking to the site | Referring domains > 0; brand queries in GSC |
| 15 | Notarize the release build | High | Codebase/release | Medium | Removes the install-friction trust gap | `spctl -a -vv` accepts the app; drop the "not notarized" copy | Fewer "can't open" issues |
| 16 | Security headers (CSP Report-Only first) in `next.config.ts` | Medium | Codebase | Medium | — | securityheaders.com grade A | No CSP violation reports after a week |
| 17 | 1200×630 OG image; fix light-theme contrast (≥4.5:1) | Low | Codebase | Low | — | Card validators show a large image; contrast checker passes | Higher share CTR |
| 18 | `/changelog` from GitHub releases; optional `/features/teleprompter`, `/privacy` | Medium | Codebase | Medium | Freshness signal | Pages in sitemap | Impressions for "notch teleprompter mac" |
| 19 | Set up Search Console (+ optional PSI API key) | High | Hosting/DNS | Low | Unblocks field data and indexation checks in the next audit | Property verified | Coverage report populated |
| 20 | Consider a custom domain | Low | Hosting/DNS | Medium | Long-term brand equity; do it before link building scales | 308 from vercel.app to the new domain, canonical updated | — |

## 30-day recheck protocol: **2026-12-30**

1. Re-run the 6 grounding queries: "Majoor Mac app notch", "Majoor notch island macOS open source", "free open source notch app for Mac", "Mac notch music timer teleprompter app", "dynamic island for Mac free", `"Majoor" Vivek-Chaudhari30 my_majoor`. **Success:** Majoor or its GitHub repo appears for at least 2 of the 3 brand queries.
2. Run `curl -I` on `/robots.txt`, `/sitemap.xml` and `/`. **Success:** all return 200, and the canonical tag is present.
3. Paste the homepage into the Schema Markup Validator. **Success:** SoftwareApplication, WebSite and Person show 0 errors.
4. Search Console. **Success:** the homepage is indexed with the declared canonical, and there are impressions for at least one non-brand query.
5. GitHub API `licenseInfo`. **Success:** it returns MIT.
6. Re-run `/seo audit` with a PSI API key to get the agentic fraction and lab LCP and CLS. **Target health score:** ≥ 78.
