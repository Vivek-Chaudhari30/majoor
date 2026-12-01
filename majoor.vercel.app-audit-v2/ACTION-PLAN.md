# Action Plan: majoor.vercel.app (2026-12-01)

The health score is **83/100**, up from 64 on 2026-11-30. The technical groundwork is done. What's left is accuracy, matching what searchers want, and off-site authority.

## Quick wins (this week)

| # | Task | Priority | Surface | Effort | Depends on / unblocks | Verify / falsify | Leading indicator |
|---|---|---|---|---|---|---|---|
| 1 | Correct NotchNook facts; remove "the only one here" (`fixes/01` §1) | High | Codebase | Low | Unblocks launch posts: a false competitor claim is the first thing a commenter on Show HN or Reddit will point out | `curl /compare \| grep -c 'only one here'` returns 0; no `$25` on the compare pages | No "this is wrong" issues or comments |
| 2 | First-launch copy: Open Anyway (`fixes/01` §2) | High | Codebase | Low | Fewer people giving up at install | `grep -c 'Open Anyway' /docs/install` ≥ 1, and right-click appears only as the macOS 14 note | Fewer "can't open" GitHub issues |
| 3 | Verify Alcove, or drop its column | High | Codebase | Low | Unblocks `/compare/alcove` (#10) | No "—"-only column | — |
| 4 | `priority` on the first visible screenshot; add missing alts | Low | Codebase | Low | — | No `loading="lazy"` on the first image; 0 `<img>` without alt | Lab LCP stays below 2.5 s |
| 5 | Agent-alerts covers notifications, the setup docs cover setup; link them both ways | Medium | Codebase | Low | Fixes CL-2 cannibalization | Titles and H1s don't share "Claude Code & Codex" as their main term | GSC: each page ranks for its own query |
| 6 | GitHub profile: site link, bio mention, pin the repo; add X and LinkedIn to Person `sameAs` | Medium | Off-site + codebase | Low | Entity consistency for #11 | The profile page links to majoor.vercel.app | — |
| 7a | Mobile header menu (Features / Compare / Docs); darker light-theme text accent (`#b8412c`) | Medium | Codebase | Low | Phone users can reach the new pages | At 375px the menu opens all three; contrast ≥ 4.5:1 | Mobile pages per session |
| 7 | Submit the sitemap to Search Console and Bing Webmaster | High | Hosting | Low | Unblocks field data and indexation checks | Both report "Success", 13 URLs | Indexed count reaches 13 |

## Strategic (weeks 2–8)

| # | Task | Priority | Surface | Effort | Depends on / unblocks | Verify / falsify | Leading indicator |
|---|---|---|---|---|---|---|---|
| 8 | Agent-alerts: a "why Claude Code's own notifications aren't enough" section, plus a link to the hook setup | High | Codebase | Medium | Matches the tutorial-led results for "claude code notification mac" | The section answers the DIY question in its first 60 words | Impressions for "claude code notification mac" |
| 9 | Compare pages: an "other alternatives" table (Alcove, Boring Notch, Droppy, NotchNest…) | High | Codebase | Medium | Depends on #1 and #3 | Each competitor row cites its own site, with a date | Impressions for "notchnook alternative" |
| 10 | `/compare/alcove`; a teleprompter comparison with CueNotch, Notchie and NotchPrompter | Medium | Codebase | Medium | Depends on #3 | Indexed | "alcove alternative" impressions |
| 11 | Launch: AlternativeTo, Product Hunt, awesome-macos PR, Show HN, r/macapps | High | Off-site | Medium | Depends on #1 and #2 (accuracy first) | Listings live and linking to the site | Referring domains above 0; brand queries in GSC |
| 12 | 60–90 s demo video on the homepage, agent-alerts and teleprompter pages | Medium | Off-site + codebase | Medium | Raises the multi-modal score (50) | Video embedded with a transcript | YouTube views; time on page |
| 13 | Homepage: a category subhead ("Free notch app for macOS") and a spec line; contextual links from features to docs and compare | Medium | Codebase | Low | SXO-04, CL-1 | The H1 or subhead contains "notch app" | "mac notch app" impressions |
| 14 | `/about` with an author bio and tested-on notes; give each page its own "Updated" date and `dateModified` | Medium | Codebase | Low | E-E-A-T | `/about` in the sitemap; dates differ per page | — |
| 15 | Enforce the CSP after a week of clean reports, using nonces or hashes instead of `'unsafe-inline'` | Medium | Codebase | Medium | — | A `content-security-policy` header (not Report-Only) | No violation reports |
| 16 | Notarize the release build | High | Release | Medium | Removes the first-launch step entirely | `spctl -a -vv` accepts the app | Fewer install issues |
| 17 | Custom domain | Low | Hosting/DNS | Medium | Brand equity; do it before link building scales | 308 from vercel.app to the new domain, canonicals updated | — |

## 30-day recheck: 2026-12-30

1. Re-run the 6 grounding queries. **Success:** Majoor or its repo appears for at least 2 of the 3 brand queries.
2. Search Console. **Success:** all 13 URLs are indexed with their declared canonicals, and there are impressions for at least 3 non-brand queries.
3. Re-check NotchNook and Alcove on their own sites, and update the "Checked" dates only if the facts still match.
4. Re-run `/seo audit` with a PSI API key, so there are field and lab metrics and an agentic fraction. **Target:** health ≥ 88.
