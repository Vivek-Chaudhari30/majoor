# SEO Audit: majoor.vercel.app

**Date:** 2026-11-30 · **Business type:** software product (free, open-source macOS app) · **SEO Health Score: 64 / 100**

## 1. Executive verdict

The site is technically sound and fast. It is HTTPS-only with HSTS preload, fully server-rendered, Lighthouse mobile 98, and has a clean accessibility tree. But it is close to invisible to search. There is no robots.txt, no sitemap, no canonical and no structured data. The single 493-word page doesn't use the words people search for ("notch app", "macOS", "NotchNook alternative"). Majoor appeared in **0 of 6** brand and category search tests. Off-site, there's nothing beyond a GitHub repo with 2 stars.

**Biggest lever:** making Majoor a recognisable entity. That means JSON-LD, a LICENSE file, consistent GitHub metadata and launch listings, plus a comparison or FAQ surface for the "free NotchNook alternative" queries, where a free, open-source app has a natural advantage.

**Top 3 blockers**
1. No crawl or index signals: robots.txt, sitemap.xml and rel=canonical are all missing.
2. Zero structured data, and the GitHub repo has **no LICENSE file**, although both the site and the README say MIT.
3. A trust contradiction. The page says "Nothing leaves your Mac", but voice requests go to OpenAI. The build is also not notarized, and the permissions aren't explained.

## 2. Coverage and data limitations

| Item | Value |
|---|---|
| Pages crawled / HTML pages | 1 / 1 (crawl complete, 0 errors; the site has one URL) |
| Sitemap URLs | 0 (no sitemap at any common path) |
| robots.txt | 404 (crawling allowed by default) |
| Tools used | render_page, crawl_site, transport_check, page_checks, content_quality, metadata_template, local Lighthouse 13.5 (lab), accessibility-tree heuristic, Playwright screenshots (sandboxed), Common Crawl graph, WebSearch |
| Unavailable | GSC, GA4, CrUX field data, PageSpeed Insights (HTTP 429 keyless quota), Lighthouse Agentic Browsing fraction, DataForSEO, Moz, Bing Webmaster |
| Caveats | Keyword metrics are qualitative. Contrast figures are pixel-sampled estimates. The audit covers the deployed site, and branch `site-redesign` may differ. |

## 3. Weighted score breakdown

| Category | Weight | Score | Weighted | Takeaway |
|---|---:|---:|---:|---|
| Technical SEO | 22% | 72 | 15.8 | Strong transport and rendering. Missing robots, sitemap, canonical and security headers. |
| Content Quality | 23% | 72 | 16.6 | Specific, filler-free copy, but thin E-E-A-T, a privacy contradiction, no FAQ or comparison content. |
| On-Page SEO | 20% | 74 | 14.8 | Title and description fit, but lack category terms. Generic H2s. Square OG image. |
| Schema / Structured Data | 10% | 5 | 0.5 | Nothing present. |
| Performance (CWV) | 10% | 88 | 8.8 | Lab 98. No field data. Assets sent with `max-age=0`. |
| AI Search Readiness | 10% | 38 | 3.8 | Crawlable, but no entity footprint, no license, 0/6 grounding. |
| Images | 5% | 80 | 4.0 | Good alt text and dimensions. Oversized srcset (3840w from 1320px sources). Light-theme contrast. |
| **Total** | | | **64.3** | |

## 4. Keyword opportunities and questions

Data source: WebSearch (no paid tool or GSC). Volume and difficulty are unmeasured; difficulty is inferred from the search results. Majoor ranked in none of these.

| Keyword | Intent | Difficulty | Opportunity | Target |
|---|---|---|---|---|
| free notch app for mac | Commercial | Medium | **High** | / |
| open source notch app mac | Commercial | Medium | **High** | / |
| NotchNook alternative free | Commercial | Medium | **High** | /compare (new) |
| boring notch alternative | Commercial | Low | **High** | /compare (new) |
| notch teleprompter mac | Commercial | Medium | **High** | /features/teleprompter (new) |
| claude code notification mac | Info/Commercial | Medium | **High** | /features/agent-alerts (new) |
| claude code notch | Commercial | Low | **High** | /features/agent-alerts (new) |
| best notch app for mac | Commercial | High | Medium | / |
| macbook notch dynamic island app | Commercial | High | Medium | / |
| alcove alternative mac | Commercial | Low | Medium | /compare (new) |
| notchnook vs alcove vs boring notch | Commercial | Medium | Medium | /compare (new) |
| free teleprompter mac | Commercial | Medium | Medium | /features/teleprompter (new) |
| mac notch timer pomodoro | Commercial | Medium | Medium | / or /features |
| codex cli notification when done | Informational | Low | Medium | /features/agent-alerts (new) |
| claude code needs permission alert | Informational | Low | Medium | /features/agent-alerts (new) |
| mac voice assistant hold key open apps | Commercial | Low | Medium | / (voice section) |
| notch app for mac without notch | Informational | Low | Medium | / (FAQ) |
| super notch | Branded | Low | Medium | / |
| majoor mac app download | Navigational | Low | Medium | / |
| mac notch now playing music controls | Commercial | High | Low | / |
| keep mac awake menu bar notch | Commercial | High | Low | / |

**Questions the page doesn't answer.** These came from question-mining, since search results hide Google's live "People also ask" box. Is it free and open source (with a real license)? Does it work on a Mac without a notch? Does it alert me when Claude Code finishes or needs permission? What does it change in `~/.claude/settings.json`, and can I undo it? Is the teleprompter hidden in screen share? Does it need an OpenAI key, and what is sent? Which permissions does it need, and why? Which macOS versions? How does it update? Full list: `findings/cluster.md`.

## 5. Competitors and content gaps

| | Majoor | NotchNook | Boring Notch | Alcove |
|---|---|---|---|---|
| Price | Free, MIT (per README) | Paid (~$25 lifetime / $3/mo, press figures) | Free, open source | Paid |
| Web surface | 1 URL | Site + press | GitHub + site | Site + press |
| Third-party proof | None observed | iMore, MacStories, Product Hunt | Trendshift, AlternativeTo, press | Press |
| Distinctive | Interactive demo, teleprompter, agent alerts, voice, timers, recording | Shelf / file tray | Music-first | Animations |

**Gap matrix (minimal architecture, no content farm)**

| Gap | Format | Priority | Effort |
|---|---|---|---|
| Majoor vs NotchNook / Boring Notch / Alcove | `/compare` page with a table | High | Low |
| Agent alerts for Claude Code and Codex | `/features/agent-alerts` | High | Medium |
| FAQ (free? license? non-notch Macs? permissions? privacy?) | Visible FAQ section on `/` (no FAQPage schema) | High | Low |
| Teleprompter | `/features/teleprompter` | Medium | Medium |
| Release history | `/changelog` | Medium | Low |
| Privacy and voice data | `/privacy` or a section on `/` | Medium | Low |
| Off-site listings | AlternativeTo, Product Hunt, GitHub topics | High | Medium |

## 6. AI and agent readiness, search grounding and off-site entity

- **Crawlers:** no robots.txt, so every bot is implicitly allowed, including GPTBot, OAI-SearchBot, ClaudeBot/Claude-SearchBot and PerplexityBot. No Content-Signal policy is declared. No llms.txt.
- **Agent UX heuristic:** 100/100. 16 interactive controls, all named. 11 landmarks. The page is server-rendered (520 words without JS) and returns real 404s. The Lighthouse Agentic Browsing fraction couldn't be measured (PSI HTTP 429).
- **Citability:** 45/100. There's no self-contained "What is Majoor?" definition passage and no FAQ answers.

**Search & Entity Grounding Check (WebSearch Proxy), 2026-11-30. Recheck 2026-12-30.**
This is a one-off snapshot, and what assistants answer varies by model and session.

| Query | Type | Majoor appeared? | Sources that appeared instead |
|---|---|---|---|
| Majoor Mac app notch | Brand | No | App Store (NotchNest), MacRumors |
| Majoor notch island macOS open source | Brand | No | Atoll forks, Product Hunt, boring.notch |
| free open source notch app for Mac | Category | No | MewNotch, SourceForge, boring.notch, AlternativeTo |
| Mac notch music timer teleprompter app | Use case | No | CueNotch, NotchThings, NotchNest, Textream |
| dynamic island for Mac free | Category | No | TechRadar, Product Hunt, T3, AlternativeTo |
| "Majoor" Vivek-Chaudhari30 my_majoor | Brand | No | Unrelated profiles |

**Off-site entity consistency**

| Surface | Links to site | Facts | Issue |
|---|---|---|---|
| GitHub repo `Vivek-Chaudhari30/my_majoor` | Yes (homepage field) | **Contradicts site** | Description says "menu-bar assistant", but the app is notch-only. No LICENSE file (GitHub license: null). The README header says v1.4.0 while the site badge says v1.5.1. |
| Product Hunt / HN / Reddit / AlternativeTo / YouTube | None found | n/a | No presence |

## 7. Top copy-paste fixes (full files in `fixes/`)

**1. robots + sitemap + canonical.** Create `site/app/robots.ts`, `site/app/sitemap.ts`, and set the canonical in `site/app/layout.tsx`:
```ts
// site/app/robots.ts
import type { MetadataRoute } from "next";
export default function robots(): MetadataRoute.Robots {
  return { rules: { userAgent: "*", allow: "/" }, sitemap: "https://majoor.vercel.app/sitemap.xml" };
}
// site/app/sitemap.ts
import type { MetadataRoute } from "next";
export default function sitemap(): MetadataRoute.Sitemap {
  return [{ url: "https://majoor.vercel.app/", lastModified: new Date() }];
}
// site/app/layout.tsx → metadata
alternates: { canonical: "/" },
```

**2. JSON-LD.** In `site/app/page.tsx`, render `fixes/01-organization-schema.jsonld` and `fixes/02-software-schema.jsonld`:
```tsx
<script type="application/ld+json"
  dangerouslySetInnerHTML={{ __html: JSON.stringify(schema).replace(/</g, "\\u003c") }} />
```
Add a LICENSE file first, so the `license: MIT` property is true.

**3. Title and description** (`fixes/04-titles-and-descriptions.csv`):
- Title: `Majoor: Notch App for Mac with Music, Timers & Voice` (52 characters)
- Description: `Free, open-source notch app for macOS 14+: now playing, timers, notes, teleprompter and push-to-talk voice (hold Ctrl+Option). MIT licensed.`

**4. Privacy claim** (`site/app/page.tsx:421`). Replace "MIT licensed. Nothing leaves your Mac." with wording like "MIT licensed. Everything stays on your Mac, except voice requests, which go to OpenAI with your own key." The exact wording is in `fixes/05-copy-and-offsite.md`.

**5. Off-site.** Add an MIT `LICENSE` file. Change the GitHub description to something like "The super notch for your Mac: music, timers, notes, teleprompter and a hold-⌃⌥ voice assistant. Free and open source." Add the topics `macos`, `notch`, `dynamic-island`, `swiftui`. Update the README version.

## 8. Category findings

### Technical SEO (72)
- **Medium:** no robots.txt (404). Add `site/app/robots.ts`.
- **Medium:** no XML sitemap. Add `site/app/sitemap.ts` and submit it in Search Console.
- **Medium:** no `rel=canonical`. Add `alternates.canonical`.
- **Medium:** only HSTS is sent. Add CSP (start as Report-Only, because the inline theme script needs a hash or nonce), X-Content-Type-Options, frame-ancestors, Referrer-Policy and Permissions-Policy via `headers()` in `site/next.config.ts`.
- **Low:** only one indexable URL. Low: the site is on a `vercel.app` subdomain (a custom domain is a long-term option).
- *Works:* TLS 1.3, HSTS 2y preload, a single 308 redirect from http, real 404s with noindex, full SSR, `metadataBase` set.

### Content Quality (72)
- **High:** "Nothing leaves your Mac" contradicts sending voice to OpenAI (README Privacy section).
- **High:** no FAQ or comparison content, while the "alternative" search results are full of comparisons and listicles.
- **High:** trust gap. "Signed but not notarized yet" (page.tsx:242), and the Accessibility and Microphone permissions aren't explained.
- **Medium:** thin E-E-A-T. The only maker info is a "Built by Vivek Chaudhari" link. No bio, support or issues link, or changelog.
- **Medium:** Agent Alerts for Claude Code and Codex, a strong low-competition hook, isn't mentioned.
- **Medium:** macOS 14+, the licence and file size sit near the bottom. Move them under the hero call to action.
- **To confirm:** the footer's "Apple Silicon & Intel" claim, and "Join for Zoom, Meet and Teams". Neither is backed by the README.
- *Works:* specific copy with no filler (content_quality 79, AI-pattern hits 0), honest install steps, a voice cost figure that matches the README, real screenshots.

### On-Page SEO (74)
- **Medium:** the title and description lack category terms. "Super notch" is a coined phrase nobody searches for yet.
- **Low:** generic H2s with no "macOS" or "notch app". The OG image is 1024×1024 while the card type is `summary_large_image` (use 1200×630). Every link is outbound to GitHub, and the footer anchors are icon-only.

### Schema (5)
- **High:** no structured data. Add SoftwareApplication (macOS 14+, price 0, UtilitiesApplication), WebSite and Person.
- **Info:** without ratings or reviews, Google's software rich result won't show. The value here is making the entity clear. Don't add FAQPage or HowTo.

### Performance (88)
- Lab: local Lighthouse mobile 98 (one run). Field: unavailable (no CrUX key, PSI rate-limited). INP can't be asserted.
- **Medium:** `/audio` (3 × ~1.2 MB AAC) and `/screens` are sent with `cache-control: max-age=0, must-revalidate`. Add immutable caching via `headers()`.
- **Low:** the demo creates an `Audio` element on mount (metadata preload only). Defer it until first interaction.

### Images (80)
- **Medium:** next/image has no `sizes`, so the srcset requests 1920w and 3840w versions of 1320px sources. Add `sizes`, and `priority` on the hero screenshot (`/screens/home.png` is currently lazy).
- **Medium:** light-theme contrast. The hero subtitle is about 3.4:1 and the version badge about 3.0:1, against the 4.5:1 minimum.
- **Low:** the demo's menu-bar text is about 6–7px on mobile. Dark-theme contrast and small touch targets weren't verified.
- *Works:* width and height on every image, good alt text, decorative icons use `alt=""`.

### AI Search Readiness (38)
- **High:** no LICENSE in the repo, despite the "free and open source" claims.
- **High:** no off-site entity footprint.
- **Medium:** GitHub description and README disagree with the site. Weak passage-level citability: add a "What is Majoor?" paragraph.
- **Info:** llms.txt, Markdown delivery and WebMCP are optional opportunities. Drafts are in `fixes/03`.

### Supplementary
- **Backlinks:** majoor.vercel.app isn't in the Common Crawl host graph (cc-main-2026-sep-oct-nov). The only known inbound link is the GitHub repo's homepage field. Moz and Bing aren't configured.
- **SXO:** gap score 48/100. The page-type mismatch is MEDIUM: results are a mix of App Store pages, GitHub repos, reviews and Product Hunt, and comparison pages lead the "alternative" queries. Persona scores: MacBook owner 68, open-source/privacy user 55, Claude Code developer 52, NotchNook comparer 38.
- **Visual:** 84/100, sandboxed render. Download CTA above the fold on 375px and desktop. No horizontal scroll. CTA buttons about 215×52px. Screenshots are in `screenshots/`.

Per-agent detail: `findings/*.md`. Structured data: `audit-data.json` (validated).
