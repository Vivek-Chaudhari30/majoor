# GEO Analysis: majoor.vercel.app

Date: 2026-11-30 · Scope: homepage (the site is one page) · Recheck: **2026-12-30**

## 1. GEO Readiness Score: 40/100

This is a weighted checklist score from this skill. It does not predict how often the site will be cited.

| Category | Weight | Score | Why |
|---|---|---|---|
| Citability | 25% | 40 | The feature lines are crisp and factual, but the body never says "Majoor is…" in plain words, there's no FAQ, and the passages are very short (about 520 words in total). |
| Structural readability | 20% | 50 | There's one H1 and the H2/H3 levels are clean. The headings are slogans ("Hold. Talk. Done."), not questions, and there are no tables. |
| Multi-modal | 15% | 55 | There are real screenshots with good alt text and an interactive notch demo. There's no video, and 2 of the 5 images have an empty alt. |
| Authority & brand | 20% | 15 | There's a single byline with no profile link. Nothing in schema, no `sameAs`, no mentions on other sites, 2 GitHub stars, and no LICENSE file. |
| Technical | 20% | 45 | The page is server-rendered (all the text is in the raw HTML). robots.txt, sitemap.xml and llms.txt all return 404, and there's no canonical and no JSON-LD. |

## 2. Platform readiness (qualitative, not measured)

There's no paid AI-visibility tool here, so no platform gets a number.
- **Google AI Overviews / AI Mode:** low. The page has to rank for category queries first. Today it doesn't show up even for brand queries.
- **ChatGPT Search / Perplexity:** low. Those platforms lean on Wikipedia, Reddit, Product Hunt and AlternativeTo, and Majoor isn't on any of them.
- **Bing Copilot:** unknown. There's no Bing Webmaster or IndexNow setup.

## 3. Search & Entity Grounding Check (WebSearch Proxy)

This is a snapshot from 2026-11-30. Results change by engine, session and location. **Recheck on 2026-12-30.**

| # | Query | Type | Appeared? | Domain cited? | What got cited instead |
|---|---|---|---|---|---|
| 1 | Majoor Mac notch app | brand | No | No | NotchNest, MacNotch (Setapp), NotchThings. The engine suggested "Majoor" might be a typo for MacNotch. |
| 2 | majoor.vercel.app super notch | brand | No | No | Product Hunt notch apps, boring.notch |
| 3 | best free open source notch app for Mac 2026 | category | No | No | Boring Notch, NotchDrop, Notchly, NotchDash (AlternativeTo, ifun.de) |
| 4 | Mac notch teleprompter under camera app | use-case | No | No | Notchie, CueNotch, NotchPrompter (MIT), PromptCam |
| 5 | push to talk voice assistant Mac notch … OpenAI key | use-case | No | No | **Sayonic**, and **sideOS.ai**, which also uses hold ⌃⌥ with your own key |
| 6 | dynamic island for MacBook notch music timer clipboard free | category | No | No | DynamicNotch, Perch, NotchNook, NotchBox |

**0/6.** The search engine doesn't seem to know the entity exists yet. Two things stand out:
- **Name collision risk.** Engines rewrite "Majoor" to "MacNotch". You need more pages on other sites that pair the exact name with "Majoor notch app for Mac".
- **Positioning collision.** sideOS.ai already describes itself as a notch assistant on hold Control + Option with bring-your-own-key. Majoor's voice pitch needs a feature that sets it apart: the free, MIT-licensed, all-in-one notch.

## 4. AI crawler access

robots.txt returns 404, so every bot is allowed by default. Each line below covers a separate capability:

| Crawler | Governs | Status |
|---|---|---|
| Googlebot | Google Search, AI Overviews, AI Mode | Allowed |
| OAI-SearchBot | Citations in ChatGPT Search | Allowed |
| Claude-SearchBot | Citations in Claude search | Allowed |
| PerplexityBot | Perplexity search | Allowed |
| Applebot | Siri, Spotlight, Safari | Allowed |
| GPTBot | OpenAI training only | Allowed |
| ClaudeBot | Anthropic training only | Allowed |
| Google-Extended | Gemini/Vertex training and grounding (not Search) | Allowed |
| Applebot-Extended | Apple Intelligence training only | Allowed |
| CCBot | Common Crawl training | Allowed |

Access works by accident. Ship a real `robots.txt` that names the sitemap, so the 404 page doesn't answer `/robots.txt`.

## 5. llms.txt

Missing (404). Google says this file has no effect on Search. It's optional and cheap, and might help other AI tools. It carries no weight in the score above.

## 6. Off-site entity consistency

| Surface | Finding | Problem |
|---|---|---|
| GitHub repo description | "Voice-first macOS **menu-bar** assistant" | It contradicts the site ("super notch"; the app has no menu-bar icon). AI answers may call it a menu-bar app. |
| GitHub license | `licenseInfo: null`, and the repo has no LICENSE file | The site says "MIT licensed", but GitHub shows no license, so the claim can't be checked. |
| GitHub topics | none | Search on GitHub and on other sites can't find it by topic (`macos`, `notch`, `dynamic-island`, `swiftui`, `teleprompter`). |
| Repo name | `my_majoor` | It doesn't match the brand "Majoor". |
| Product Hunt / Reddit / HN / AlternativeTo / YouTube / Wikidata | none found | These are the sources ChatGPT and Perplexity cite most for this category. |
| Byline "Built by Vivek Chaudhari" | no link, no Person entity | There's no author entity to connect the dots. |

## 7. Passage-level citability

**Facts that are already easy to quote:** "Your last 30 copies, pinning and click-to-paste", "One-click Join for Zoom, Meet and Teams", "macOS 14 or later · Apple Silicon & Intel · 3.4 MB", "roughly $0.05–$0.15 a day at light use".

**Accuracy problem (fix first):** the Free & open source card says **"Nothing leaves your Mac."** The voice section on the same page says voice uses your OpenAI key. Your audio goes to Whisper and your text goes to gpt-4o-mini. An AI answer that quotes the first line would state a false privacy claim about your app. Suggested rewrite:
> "MIT licensed. No account, no tracking. Voice requests go only to OpenAI, using your own key."

**Missing:** a self-contained "What is Majoor?" block. Right now the only definition is in the meta description.

## 8. Server-side rendering

Passes. Next.js prerenders the page, and all the headings and copy are in the raw HTML, so crawlers that don't run JavaScript (GPTBot, PerplexityBot) see everything. The interactive demo is extra and the content doesn't depend on it.

## 9. Top 5 highest-impact changes

| # | Change | Where | Effort | Unlocks | How we'd know it failed | Leading indicator |
|---|---|---|---|---|---|---|
| 1 | Fix "Nothing leaves your Mac" (see §7) | `site/app/page.tsx` | 5 min | Trust and accurate AI answers | AI answers still say "fully offline" | An assistant answers "does Majoor send data?" correctly |
| 2 | Add a LICENSE (MIT), fix the GitHub description to "notch", add topics | repo | 10 min | Makes the "MIT" claim true; GitHub ranks well for brand queries | `gh repo view` still shows `licenseInfo: null` | The repo shows up for "Majoor notch" |
| 3 | Launch on other sites: Show HN, r/macapps, Product Hunt, AlternativeTo listed as an alternative to boring.notch / NotchNook / Notchie, and a 60-second YouTube demo | other sites | 1–2 days | Every citation source in queries 3–6 | 0/6 again on 2026-12-30 | AlternativeTo/PH pages indexed; referral visits |
| 4 | `app/robots.ts` + `app/sitemap.ts` + canonical, then submit to Search Console and Bing (IndexNow) | `site/app/` | 30 min | Indexing of the brand page | `site:majoor.vercel.app` is still empty after 2 weeks | Search Console shows the page indexed |
| 5 | SoftwareApplication + Person JSON-LD with `sameAs` (ready in `fixes/02-software-schema.jsonld`) | `site/app/layout.tsx` | 30 min | Entity linking (site ↔ GitHub ↔ author) | Rich Results Test finds no item | The Knowledge panel or AI answer calls it "free macOS notch app" |

Order: do 1 and 2 first, since they're cheap and correct things. Do 4 before 3, so the traffic from the launch lands on an indexable page. Do 5 alongside 4.

## 10. Schema recommendations

- `SoftwareApplication` (ready in `fixes/02-software-schema.jsonld`). Add `softwareVersion: "1.5.1"` and `fileSize: "3.4MB"`, and only add `license` once the LICENSE file exists.
- `Person` for the author, with `sameAs` to the GitHub profile (and LinkedIn if you want it public).
- No `FAQPage`. Google dropped FAQ rich results in May 2026. A visible FAQ section is still worth having for citations.

## 11. Content reformatting suggestions

1. **Under the H1, add a definition sentence** (about 40 words):
   "Majoor is a free, open-source app for macOS 14+ that turns the MacBook notch into a control strip: now playing, clipboard history, notes, timers, next meeting, system stats, an under-camera teleprompter, and push-to-talk voice on ⌃⌥."
2. **Add a short FAQ** with question headings that match the queries above:
   - "Is Majoor free?"
   - "Does Majoor work on Macs without a notch?" (only answer this after you've checked)
   - "Does the teleprompter show up in Zoom or OBS?"
   - "What does voice cost, and what data leaves my Mac?"
   - "How is Majoor different from NotchNook or boring.notch?"
3. **Add a comparison table**: Majoor vs NotchNook vs boring.notch vs Notchie, covering price, license, teleprompter, voice and clipboard. Only use facts you've checked on each product's own page.
4. **Fill in the 2 empty `alt` attributes**, or mark those images as decorative on purpose.
5. **Show a "Last updated" or release date** next to `v1.5.1`.
