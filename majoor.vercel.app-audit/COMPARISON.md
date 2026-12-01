# Before vs after: majoor.vercel.app SEO

**Before:** the live site, audited 2026-11-30 21:26 (production deploy of 21:08).
**After:** a local production build of commit `2c97acb` ("Site: SEO fixes…"), branch `site-redesign`, checked 2026-11-30 21:45.

> **Not live yet.** Production (majoor.vercel.app) is still the 21:08 deploy. The live robots.txt, sitemap.xml and llms.txt still return 404, and the live page has no canonical or JSON-LD. Search engines see none of the gains below until it's deployed.

## Score

| Category | Weight | Before | After (projected) | Change |
|---|---:|---:|---:|---:|
| Technical SEO | 22% | 72 | 85 | +13 |
| Content Quality | 23% | 72 | 82 | +10 |
| On-Page SEO | 20% | 74 | 82 | +8 |
| Schema / Structured Data | 10% | 5 | 85 | +80 |
| Performance (CWV) | 10% | 88 | 88 | 0 |
| AI Search Readiness | 10% | 38 | 60 | +22 |
| Images | 5% | 80 | 82 | +2 |
| **Health score** | | **64** | **81** | **+17** |

## Fixed

| Finding (before) | After (evidence) |
|---|---|
| robots.txt 404 | `/robots.txt` 200. Allows all, names 10 AI crawlers, links the sitemap. |
| No sitemap | `/sitemap.xml` 200, 1 URL |
| No canonical | `<link rel="canonical" href="https://majoor.vercel.app">`, plus `index, follow` |
| Zero JSON-LD | 2 blocks: WebSite, Person, SoftwareApplication (macOS 14+, UtilitiesApplication, price 0, MIT, version, direct .dmg, image, screenshot) and FAQPage |
| No LICENSE (GitHub license: null) | `LICENSE` added. The GitHub API now reports **MIT License**. |
| "Nothing leaves your Mac" contradicted OpenAI voice | Now "Only voice requests leave your Mac", with an FAQ explaining Whisper and gpt-4o-mini |
| Title without category terms | "Majoor: Free MacBook Notch App with Music, Timers & Voice" (57 characters) |
| Square 1024×1024 OG with `summary_large_image` | 1200×630 OG and Twitter images, with alt text, `og:url`, `siteName` |
| No FAQ or comparison content | Visible FAQ: free?, Intel?, API key?, not notarized?, vs NotchNook |
| Permissions and notarization unexplained | Accessibility and Microphone covered on the page, notarization answered in the FAQ |
| Intel claim unbacked | FAQ explains universal builds and the drawn island on Intel. It still says "mainly tested on Apple Silicon". |
| No llms.txt | `/llms.txt` 200 |
| Thin page (493 words) | 815 words |
| page_checks.py: "no canonical" (Medium) | Gone |

## Still open

| Item | Severity | Note |
|---|---|---|
| **Deploy to production** | Critical (for any gain) | Run `vercel --prod` from `site/`, or merge to `main` if Git deploys are set up |
| Meta description is 182 characters | Medium | New issue from the longer copy. Trim to 160 or fewer, e.g. drop "clipboard history" and "next meeting". |
| Hero image `loading="lazy"`, no `sizes`, srcset up to 3840w | Medium | `priority` + `sizes` on `/screens/home.png` in `page.tsx` |
| Static assets `max-age=0` (/audio ~3.5 MB, /screens) | Medium | `headers()` in `next.config.ts` (still empty) |
| Security headers (CSP etc.) | Medium | Same file |
| GitHub description still "menu-bar assistant", no topics | Medium | Off-site, 2 minutes in repo settings |
| Claude Code / Codex agent alerts not on the page | Medium | 0 mentions. Low-competition queries are going unused. |
| Light-theme contrast (subtitle ~3.4:1, badge ~3.0:1) | Medium | globals.css unchanged |
| Zero off-site presence (Product Hunt, HN, AlternativeTo) | High (for AI visibility) | Unchanged |
| /compare and /features pages | Medium | Not started |
| FAQPage schema | Info | Google retired FAQ rich results on 2026-05-07, so no SERP feature. Harmless; keep it. |
| `softwareVersion` 1.5.0 vs latest release v1.5.1 | Low | Local build used a cached GitHub response. A fresh Vercel build refetches (revalidate 1h). Recheck after deploy. |

## Not re-measured

- Search & Entity Grounding queries: pointless before deploy and indexing. Recheck on 2026-12-30 as planned.
- Lighthouse and visual: the code paths affecting them didn't change, so the earlier figures stand.
- After scores are projections from verified on-page evidence, not live measurements.
