# Action plan for majoor.vercel.app (from the 2026-12-01 audit, score 86)

None of these items promises a ranking or citation result. Each one has a check that shows whether it worked.

## Quick wins (days 1–7)

| # | Task | Priority | Surface | Effort | Unblocks / depends on | Verify / falsify | Leading indicator |
|---|---|---|---|---|---|---|---|
| 1 | Add `images` to `openGraph` and `twitter` in `pageMetadata()` (`fixes/07-og-image-fix.md`) | Medium | Codebase | Low | Unblocks share cards for every launch post (#6) | The og:image curl loop prints 1 for all 13 pages | Links shared on X, Slack and HN show the card |
| 2 | Replace the 338 KiB `/icon.png` with a 64px PNG | Medium | Codebase | Low | None | `content-length` < 20 KB | Homepage transfer < 400 KiB in Lighthouse |
| 3 | Add a mobile nav menu to `SiteHeader` | Medium | Codebase | Low | None | At 375px, Features and Compare are one tap from the header | Mobile visits to inner pages (once analytics exist) |
| 4 | Soften the absolute claims on `/compare` and the homepage privacy card and FAQ (`fixes/05`) | Medium | Codebase | Low | Makes the compare pages safe to promote (#6) | grep finds no "only one here" or "nothing else" | No user corrections or complaints |
| 5 | Set the GitHub profile website and a Majoor bio, and pin the repo | Medium | Off-site | Low | Strengthens the Person `sameAs` | The profile shows the website link | The profile links to the site |
| 6 | List on AlternativeTo (as an alternative to Boring Notch and NotchNook) and Product Hunt | High | Off-site | Medium | Depends on #1 and #4. Best after the domain decision (#12) | The listings are live and link to the site | Referral visits; "majoor notch" queries return the listing |
| 7 | Add Content-Signal via `app/robots.txt/route.ts` (`fixes/03`) | Low | Codebase | Low | None | `agentic_check.py` `content-signal` passes | — |

## Strategic investments (weeks 2–8)

| # | Task | Priority | Surface | Effort | Unblocks / depends on | Verify / falsify | Leading indicator |
|---|---|---|---|---|---|---|---|
| 8 | Start a `/guides` section. Publish "Claude Code notifications on Mac (hooks vs the notch)" and "Codex CLI notification when done", each with a DIY hook snippet first and Majoor second | High | Codebase | Medium | Unblocks the agent-alert cluster (5 keyword rows) | Pages are indexed (`site:` search or GSC) | Appears for the "claude code notification" queries in the 30-day recheck |
| 9 | Give `/features/agent-alerts` (overview) and `/docs/claude-code-setup` (setup and troubleshooting) different titles and H1s | Low | Codebase | Low | Depends on #8 | The titles no longer share a lead phrase | — |
| 10 | Expand `/compare`: add Vibe Island, Alcove, MewNotch and Droppy, a license column and per-row "checked" dates. Add `/compare/vibe-island` | High | Codebase | Medium | Depends on #4. Verify competitor facts first | Every competitor claim has a source link and date | Appears for "notch apps" and "alternative" queries |
| 11 | Set real per-route `updated` dates in `ROUTES`, and add a `/docs` index | Low | Codebase | Low | None | The sitemap shows different lastmod dates; `/docs` returns 200 | — |
| 12 | **Decide on a custom domain** before any link building (301 from vercel.app; update canonicals, the sitemap, GitHub and `sameAs`) | High | Hosting/DNS | Medium | Unblocks #13 | All old URLs 301 in one hop to the new host | The new domain appears in the Common Crawl graph |
| 13 | Homebrew cask, an awesome-mac PR, and Show HN or r/macapps with a dated changelog | Medium | Off-site | Medium | Depends on #1, #6 and #12 | The PRs are merged and the posts are live | Referring domains > 0 in the next Common Crawl release |
| 14 | 10–20 s looping demo videos on the teleprompter, file shelf and agent alerts pages | Medium | Codebase | Medium | None | `<video>` with a poster on each page | Video results show the site's demos |
| 15 | Load the notch demo with `next/dynamic`, set AVIF image formats, and use `preload=none` on the audio | Low | Codebase | Medium | None | Mobile TBT stays under 100 ms across 3 Lighthouse runs | Lab LCP stays under 2.5 s across runs |
| 16 | Add a Google API key and verify Search Console | Medium | Off-site | Low | Unblocks field CWV and real query and position data | GSC shows impressions | First impressions for non-brand queries |

## 30-day recheck protocol (target 2026-12-31)

1. Re-run the 6 grounding queries exactly as written in `FULL-AUDIT-REPORT.md` §6. **Success:** Majoor appears for at least 2 of them, including at least one category or use-case query, and the brand query is no longer only Dutch results.
2. Run `curl` on og:image for all 13 pages. **Success:** 13/13.
3. Run the Rich Results Test on `/`, `/docs/install` and `/compare/notchnook`. **Success:** no errors.
4. Run `lighthouse_agentic.py` and `agentic_check.py`. **Success:** still 3/3, and `content-signal` passes.
5. Run `transport_check.py` and the certificate check. The certificate expires 2027-01-29; confirm that Vercel's auto-renewal happened.
6. Check AlternativeTo and Product Hunt. **Success:** both are live and link to the site.
7. If GSC is set up, record impressions for the "claude code notification" and "notch app" query groups as the baseline.
