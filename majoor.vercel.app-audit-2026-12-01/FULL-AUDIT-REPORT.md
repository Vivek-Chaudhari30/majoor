# SEO audit of majoor.vercel.app (2026-12-01)

## 1. Executive verdict

**SEO Health Score: 86/100** (86.2). Business type: a software product, a free, open-source (MIT) macOS notch app.

The site itself is in very good shape. There are 13 server-rendered pages, all indexable, with unique metadata, valid JSON-LD on every page, and zero CLS. The site went from 64 on 2026-11-30 to 82 after the first fixes, and to 86 now that the feature, compare and docs pages exist. What holds it back is no longer on the site but off it. Majoor appeared in **0 of 6** search and grounding queries, the brand name collides with the Dutch word *majoor*, and there are no third-party listings.

**Biggest lever:** get listed where these queries are answered: AlternativeTo, Product Hunt, Homebrew and awesome-mac. Then publish the Claude Code and Codex notification how-to guides, which match the intent best and are where a commercial competitor ranks today.

**Top 3 blockers**
1. The brand is invisible in search and AI answers, and the name is ambiguous. This is off-site.
2. 12 of 13 pages ship without `og:image` or `twitter:image`, so links shared to X, Slack or iMessage show no card. Cause: `site/app/site.ts:69`.
3. The best-fit intent has no how-to page. "Claude Code notifications mac" SERPs are about 80% tutorials, and Vibe Island ranks with vendor guides.

## 2. Coverage and data limitations

| Item | Value |
|---|---|
| Pages crawled | 13 (crawl complete, 0 errors, not truncated) |
| HTML pages | 13 |
| Sitemap URLs | 13, matching the crawl exactly |
| Tools used | render_page, crawl_site, sitemap_discovery, transport_check, page_checks (45 checks × 13 pages), content_quality, metadata_template, **local Lighthouse 13.5.0**, lighthouse_agentic, agentic_check, agent_ux_check, Playwright screenshots (sandboxed), Common Crawl web graph, WebSearch |
| Unavailable | **PSI** (anonymous quota exhausted, HTTP 429), **CrUX** field data, **GSC**, **GA4**, DataForSEO, Moz, Bing Webmaster |
| Consequence | Performance numbers are lab-only, and mobile LCP varied 1.7 to 2.6 s between runs. Keyword volumes and rankings are `null`. Visibility is a WebSearch proxy. Backlinks are Tier 0. |

## 3. Weighted score breakdown

| Category | Weight | Score | Points | Takeaway |
|---|---:|---:|---:|---|
| Technical SEO | 22% | 90 | 19.8 | Clean: TLS 1.3, HSTS preload, one-hop HTTPS, 0 broken links, everything server-rendered |
| Content Quality | 23% | 87 | 20.0 | Specific and consistent. Some competitor claims are unverified, and authorship is thin |
| On-Page SEO | 20% | 84 | 16.8 | Metadata is excellent. og:image is missing on inner pages and there is no mobile nav |
| Schema / Structured Data | 10% | 84 | 8.4 | Valid on all 13 pages. Only graph-hygiene items remain |
| Performance (CWV, lab) | 10% | 88 | 8.8 | CLS 0, desktop LCP 0.4 s, mobile LCP 1.7 to 2.6 s. The favicon is 338 KiB |
| AI Search Readiness | 10% | 83 | 8.3 | Agentic 3/3 and llms.txt current, but 0/6 grounding appearances |
| Images | 5% | 82 | 4.1 | Good alt text and sizing. Heavy favicon, no AVIF, no video |
| **Total** | | | **86.2** | |

AI Search Readiness = 0.6 × GEO (74) + 0.4 × Agentic (96).

## 4. Keyword opportunities and questions

Source: WebSearch only, with no autocomplete and no paid tool. Volume, difficulty and position are unmeasured. Full table: `findings/cluster.json`.

| Keyword | Intent | Difficulty (SERP-inferred) | Opportunity | Target | Action |
|---|---|---|---|---|---|
| claude code notifications mac | info/commercial | medium | high | /features/agent-alerts | Add a section on hooks vs the notch |
| claude code notification when done | info | medium | high | new guide | How-to guide |
| codex cli notification mac | info | low-medium | high | /docs/codex-setup (new) | New how-to (notify key vs hooks vs Majoor) |
| claude code stop hook notification | info | low-medium | medium | /docs/claude-code-setup | Add a hook snippet |
| claude code permission prompt notification | info | low | medium | /features/agent-alerts | Section on PermissionRequest and answer-from-notch |
| vibe island alternative | commercial | low-medium | medium | /compare/vibe-island (new) | Comparison page |
| free macbook notch app | commercial | medium | high | / | Lead with free and MIT |
| open source macos notch app | commercial | medium | high | /compare | Add a license column and an open-source section |
| boring notch alternative | commercial | medium | high | /compare/boring-notch | Put "Alternative" in the title or H1 |
| notchnook alternative free | commercial | medium | high | /compare/notchnook | Pricing table (claims TO CONFIRM) |
| notch app for mac | commercial | high | medium | / | Link to the compare hub |
| best notch apps for mac | commercial | high | medium | /compare | Dated criteria table |
| alcove alternative mac | commercial | medium | medium | /compare/alcove (new) | Comparison page |
| notchnook vs alcove vs boring notch | commercial | medium | medium | /compare | Three-way table on the hub |
| notch teleprompter mac | commercial | medium | high | /features/teleprompter | Demo video plus a screen-share visibility note |
| free teleprompter mac under camera | info/commercial | medium | high | /features/teleprompter | Eye-contact framing and Zoom how-to |
| macbook notch file shelf airdrop | info/commercial | medium | high | /features/file-shelf | Comparison vs NotchDrop and Dropover |
| push to talk voice assistant mac | commercial | medium | medium | /features/voice | Clarify voice commands vs dictation |
| open apps by voice mac | info | medium | medium | /features/voice | Explainer vs Voice Control |
| notch clipboard history mac | commercial | medium | medium | /features/clipboard (new) | Feature page |
| notch timer pomodoro mac | commercial | medium | low-medium | /features | Fold into the hub |
| atoll vs boring notch | commercial | low-medium | low-medium | /compare | Add to the hub table |
| install unsigned mac app accessibility | nav/info | low | medium | /docs/install | Troubleshooting FAQ |

**Questions** (question-mining fallback; live Google PAA boxes were hidden in WebSearch): 14 found. 8 are answered on the site, 4 partly, 1 not at all ("best Alcove alternative"), and 1 is unverified ("works on Macs without a notch?"). The `/docs/install` and `llms.txt` copy do state notch-less support. See `findings/cluster.json`.

## 5. Competitor snapshot and content gaps

| | NotchNook | The Boring Notch | Vibe Island |
|---|---|---|---|
| Model | Paid, closed (price TO CONFIRM) | Free, open source | Commercial notch agent monitor |
| Where it wins | Third-party listicles (MacObserver, MacUpdate, Digital Trends) | AlternativeTo, Product Hunt, GitHub forks | Vendor guides that rank for Claude Code and Codex notification queries |
| Majoor's edge | Free, more features | Agent alerts, voice, teleprompter, shelf | Free, open source, does much more than agent monitoring |

**High-priority gaps:**
- Codex CLI notification how-to (low effort)
- Claude Code notifications guide, hooks vs the notch (low effort)
- Majoor vs Vibe Island
- An open-source notch apps comparison
- Third-party listings

**Medium-priority gaps:**
- Majoor vs Alcove
- Teleprompter comparison
- Voice vs Voice Control
- A clipboard page
- Install troubleshooting FAQ
- A `/guides` section

## 6. AI and agentic readiness

- **Crawlers:** all 10 named AI bots are allowed: training (GPTBot, ClaudeBot, Google-Extended, Applebot-Extended), search (OAI-SearchBot, Claude-SearchBot, PerplexityBot) and user-triggered (ChatGPT-User, Claude-User, Perplexity-User). `robots.txt` has no `Content-Signal` yet (draft in the fix kit).
- **Lighthouse Agentic Browsing:** **3/3 mobile, 3/3 desktop.** This was a local Lighthouse 13.5.0 run on 2026-12-01. Accessibility tree, CLS and llms-txt passed. The WebMCP and ARD audits don't apply.
- **Agent-UX heuristic** (a local 0–100 score, separate from Lighthouse): 100 on `/`, `/features/voice` and `/compare/notchnook`.
- **llms.txt:** 200, valid, and current. It names gpt-4o-mini-transcribe, gpt-4o-mini and gpt-4o-mini-tts, and no longer says "Whisper".
- **Citability:** 78 (heuristic).

**Search and entity grounding check (WebSearch proxy).** Tested 2026-12-01, recheck 2026-12-31. These are point-in-time, directional results.

| Query | Type | Majoor appeared | Domain cited | Sources that appeared |
|---|---|---|---|---|
| Majoor | Brand | No | No | Dutch Wikipedia "Majoor", nationaleberoepengids.nl, funda.nl |
| Majoor macOS notch app review | Brand | No | No | setapp.com, apps.apple.com, producthunt.com |
| best free open source notch app for Mac | Category | No | No | sourceforge.net, apps.apple.com, alternativeto.net |
| NotchNook alternatives free open source macOS | Category | No | No | alternativeto.net, producthunt.com |
| Claude Code notification status in Mac notch permission prompts | Use case | No | No | sourceforge.net, rawsun007.github.io, vibeisland.app |
| Mac notch file shelf drag and drop AirDrop app free | Use case | No | No | apps.apple.com |

No factual errors about Majoor were observed.

**Off-site entity consistency**

| Profile | Links to the site | Facts |
|---|---|---|
| GitHub repo `Vivek-Chaudhari30/my_majoor` | Yes (homepage field and README) | Consistent: MIT, v1.6.0, 4 stars. The slug `my_majoor` differs from the brand |
| GitHub profile | **No** (website field empty) | Generic bio |
| X `Chaudhar1Vivek` | Unknown | TO CONFIRM |
| AlternativeTo, Product Hunt, Homebrew, LinkedIn, YouTube, Wikidata | None found | |

No contradictions between the site, llms.txt and GitHub.

## 7. Top copy-paste fixes

1. **og:image on all pages.** In `site/app/site.ts` `pageMetadata()`, add `images: [SOCIAL_IMAGE]` to `openGraph` and `twitter`. Full snippet: `fixes/07-og-image-fix.md`.
2. **Soften the privacy and absolute wording.** Change the homepage card to "MIT licensed. No account, no analytics. Only voice requests go to OpenAI, using your own key." On `/compare`, say "the only one we found that shows agent status". See `fixes/05-copy-and-offsite.md`.
3. **Off-site.** Set the GitHub profile website to `https://majoor.vercel.app`, add a bio that mentions Majoor, and pin the repo. Submit the AlternativeTo and Product Hunt blurb from `fixes/05-copy-and-offsite.md`.
4. **Content-Signal.** Use `fixes/03-robots-or-llms.txt` (`search=yes, ai-input=yes, ai-train=yes`, matching your stated policy), served from `app/robots.txt/route.ts`.
5. **Schema graph hygiene.** Page nodes for the compare and features hubs: `fixes/02-schema-0*.jsonld`.

## 8. Findings by category

### Technical SEO (90)
**What works**
- `robots.txt` and the sitemap (13 URLs, all 200, self-canonical, index,follow).
- No redirect chains and 0 broken links.
- TLS 1.3, certificate valid to 2027-01-29.
- HSTS 2 years with includeSubDomains and preload. HTTP goes to HTTPS in one 308 hop.
- nosniff, X-Frame-Options DENY, a referrer policy and a permissions policy are set.
- Everything is server-rendered. The live `robots.txt` no longer emits the `Host:` line.

**Findings**
- *Low:* the homepage hero image is lazy-loaded. It isn't the measured LCP element (that's the wordmark text), so the impact is small. Add `priority` anyway.
- *Low:* all 13 `lastmod` dates are 2026-12-01, from the one constant in `ROUTES`.
- *Low:* the CSP is report-only, with `unsafe-inline` and no `object-src`.
- *Low:* the header logo is lazy-loaded on inner pages.
- *Info:* the homepage canonical has no trailing slash. It's equivalent.
- *Info:* the shared `vercel.app` subdomain, and `www.` doesn't resolve over TLS.

### Content Quality (87)
**What works**
- E-E-A-T: Trust 92, Expertise 82, Experience 78, Authoritativeness 62.
- No filler, no templated metadata, no thin pages (548 to 1523 words).
- Facts agree across all pages: v1.6.0, 4.7 MB, macOS 14+, the shelf caps, 30 clips, $0.05 to $0.15 a day, and the model names.
- Compare pages cite sources and carry "Checked Dec 1" dates.

**Findings**
- *Medium:* unverifiable absolutes on `/compare`: "the only one here that shows agent status" and "tools you won't find together anywhere else". The same page says Alcove is unverified.
- *Medium:* competitor claims are TO CONFIRM (see `fixes/README.md`).
- *Medium:* thin authorship. There's only a "Built by Vivek Chaudhari" footer, no About page, and no third-party quotes.
- *Low:* "Only voice requests leave your Mac" and "and nothing else" are slightly absolute. Voice also sends recent conversation and remembered facts, and the app checks GitHub for updates. `/privacy` is precise; align the homepage and FAQ with it.
- *Low:* every page shows "Updated Dec 1, 2026".
- *Low:* old changelog entries mention the menu bar and orb. They're dated and accurate, and a one-line note would be enough.

### On-Page SEO (84)
**What works**
- Unique titles (31 to 57 chars) and descriptions (136 to 159 chars) on all 13 pages.
- One H1 per page, intent-matched titles, and full header and footer cross-linking.

**Findings**
- *Medium:* **no `og:image` or `twitter:image` on 12 of 13 pages.** The root cause is the shallow metadata merge in `site.ts:69`.
- *Medium:* **the mobile header hides every nav link** (`hidden md:block` and similar) and has no menu button. The footer links still exist.
- *Low:* keyword overlap between `/features/agent-alerts` and `/docs/claude-code-setup` titles, and "Free Notch" leads two titles.
- *Low:* `/docs` returns 404 and has no hub page.

### Schema / Structured Data (84)
**What works**
- Valid JSON-LD on all 13 pages, using WebSite, Person, SoftwareApplication, FAQPage, TechArticle, CollectionPage, ItemList and BreadcrumbList.
- A consistent `@id` graph, with facts that match the release (1.6.0, 0 USD, MIT).
- No invented ratings.

**Findings** (all Low or Info)
- Compare pages have only a breadcrumb, with no page node.
- Breadcrumbs have no `@id` and aren't linked from the page node.
- The features hub uses anonymous WebPage children.
- TechArticles lack `datePublished`, `image` and `publisher`.
- SoftwareApplication `datePublished` is the latest release date, and `downloadUrl` is pinned to v1.6.0; both need updating at each release.
- *Info:* the FAQPage is valid but gives no SERP benefit since Google retired FAQ rich results on 2026-05-07. Leave it as is.

### Performance (88, lab only)

| Run | Perf | LCP | TBT (INP proxy) | CLS |
|---|---|---|---|---|
| Home mobile (3 runs) | 92 to 100 | 1.7 to 2.6 s | 30 to 270 ms | 0 |
| Home desktop | 100 | 0.4 s | 0 | 0 |
| /features mobile | 98 | 2.3 s | 0 | 0 |
| /compare/notchnook mobile | 98 | 2.4 s | 50 ms | 0 |

**What works**
- CLS is 0 everywhere.
- Three preloaded woff2 fonts.
- Immutable caching and brotli.
- The audio isn't fetched on load (`preload="metadata"`).

**Findings**
- *Medium:* the notch demo's hydration JS (70, 40 and 19 KiB chunks) drives the mobile TBT spikes. Load it with `next/dynamic` and use a modern browserslist.
- *Low:* render-blocking CSS, about 140 ms.
- *Low:* the three audio files total 3.4 MB. Set `preload=none` until the first gesture and re-encode them.
- *Info:* `/docs` returns 404.

### AI Search Readiness (83)
See section 6. The *High* finding is 0/6 grounding appearances combined with the name ambiguity.

### Images (82)
**What works**
- Descriptive alt text on content images; decorative icons use `alt=""` deliberately.
- width and height on every image, served through next/image with srcset.

**Findings**
- *Medium:* `/icon.png` is 338 KiB, 1024×1024, and served `must-revalidate`. That's about half the homepage's initial ~683 KiB.
- *Low:* no AVIF or WebP `images.formats` setting.
- *Low:* no video demos on the feature pages.

### Supplementary
- **Backlinks (Tier 0):** the site isn't in the Common Crawl graph yet. The vercel.app domain-level metrics belong to the shared domain, not Majoor. The site and repo link to each other. *High:* decide on a custom domain before building links, because a later move means 301s and re-earning signals.
- **SXO (71):** the page types match search intent for the alternative and teleprompter queries. **High:** there's no tutorial page for Claude Code notifications. Trust is the weakest axis for all 6 personas.
- **Visual (84):** the CTA is above the fold on desktop and mobile, with no horizontal scroll. *Medium:* there's no mobile nav. *Low:* the theme toggle's hit area may be under 24×24, and the hero meta line is missing a space ("2026· macOS"). Dark theme was not checked.

## Changes since the 2026-11-30 audit

| | 2026-11-30 | After first fixes | Now |
|---|---:|---:|---:|
| Health score | 64 | 82 | **86** |
| Pages | 1 | 1 | 13 |
| Agentic (Lighthouse) | 2/2 | 3/3 | 3/3 |

Fixed since the 2026-11-30 audit: `robots.txt`, the sitemap, canonicals, JSON-LD and LICENSE. New since then: 12 indexable pages, a current `llms.txt`, and voice and privacy copy that matches v1.5.2+.
