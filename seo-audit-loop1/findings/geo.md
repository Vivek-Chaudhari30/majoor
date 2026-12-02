# GEO / AI Search Readiness - https://majoor.vercel.app
Tested 2026-12-01. Heuristic checklist score, not a predicted citation rate.

## Scores
- GEO Readiness (heuristic): 74/100 - Citability 72 (x25), Structural readability 80 (x20), Multi-modal 70 (x15), Authority & brand 55 (x20), Technical accessibility 92 (x20)
- Citability score: 72/100

## AI crawler access (robots.txt, grouped UA block with Allow: /; valid)
| Bot | Governs | Status |
|---|---|---|
| OAI-SearchBot | ChatGPT Search | allowed |
| ChatGPT-User | user-triggered fetch | allowed |
| Claude-SearchBot / Claude-User | Claude search / fetch | allowed |
| PerplexityBot / Perplexity-User | Perplexity | allowed |
| GPTBot, ClaudeBot | training only | allowed (optional; policy choice) |
| Google-Extended, Applebot-Extended | Gemini training/grounding; Apple Intelligence training only | allowed (no effect on AIO / Siri discoverability) |
Googlebot/Bingbot covered by `*` Allow. Sitemap declared.

## llms.txt
Present at /llms.txt (200), well-formed: H1, blockquote summary, feature list, page links. No prompt-like directives found. No Google ranking weight; low-cost extra. Source: site/public/llms.txt. Minor: add dates/version (v1.6.0) and GitHub Releases link.

## Rendering
Next.js; content (headings, FAQ, features) present in server HTML/extracted_text. JSON-LD @graph: WebSite, Person, SoftwareApplication, FAQPage. No SSR/CSR gap found. RSL 1.0: not present (optional).

## Citability
Strengths: direct definitional opener ("free, open-source notch app for macOS 14+"), FAQ with question H3s, concrete facts (1 GB cap, 100 items, 30 copies, $0.05-0.15/day, macOS 14+, MIT), dedicated feature/compare/docs/changelog pages.
Gaps:
- Homepage feature cards are short fragments (10-20 words); few self-contained 40-130 word answer blocks with sources.
- No visible author/date/"last updated" byline on feature/docs pages; Person has only GitHub sameAs.
- Compare pages: claims about NotchNook/Boring Notch/Alcove need dated source citations (pricing e.g. NotchNook $25 license per third-party results).
- No third-party citations or benchmarks.

## Search & Entity Grounding Check (WebSearch Proxy) - NOT a Live Assistant Visibility Snapshot
Point-in-time: search/LLM answers vary by model, session, location; directional only. tested 2026-12-01, recheck_date 2026-12-31.
| query | type | appeared | domain_cited | sources_cited | factual_errors |
|---|---|---|---|---|---|
| Majoor macOS notch app | Brand | No | No | apps.apple.com (NotchNest, Halo, NotchThings), setapp.com/macnotch, github.com/monuk7735/mew-notch, producthunt macnotch | Answer said no app called "Majoor" exists; suggested misspelling |
| Majoor vs NotchNook Boring Notch | Brand | No | No | notchly.vercel.app, alternativeto.net, korben.info, producthunt | None observed (Majoor absent) |
| Vivek Chaudhari Vivek-Chaudhari30 my_majoor github | Brand | No | No | github.com/mayjor01, github.com/majorshs, gitlab.com topics | Returned unrelated namesakes (Mayjor01, MaJoRShS) |
| best macos notch app free open source | Category | No | No | sourceforge (topnotch, quakenotch), alternativeto.net, apps.apple.com, nate-greco.github.io/the-boring-site | Boring Notch, MewNotch, ComfyNotch named; Majoor absent |
| claude code notification mac notch permission prompt | Use-case | No | No | rawsun007.github.io/claude-notch, vibeisland.app, docsearch vibe-notch, alphasignal (coucou), dev.to, contextbolt | Competing notch apps (ClaudeNotch, Vibe Notch, Coucou) named; Majoor absent |
| macOS notch file shelf AirDrop drag app | Use-case | No | No | apps.apple.com (NotchBox, NotchDrop, NotchNest, Dropover), | Majoor absent |
Result: 0/6 appeared, 0/6 domain cited. Brand is not yet indexed/known; expected for a new site. Note the GitHub repo (4 stars) was readable directly and is consistent with the site.

## Off-Site Entity Matrix
| platform | url | links_to_site | name_match | facts_status | notes |
|---|---|---|---|---|---|
| GitHub repo | github.com/Vivek-Chaudhari30/my_majoor | yes (website=majoor.vercel.app) | yes | consistent (free, MIT, macOS 14+) | topics good; 4 stars |
| GitHub profile | github.com/Vivek-Chaudhari30 | not verified | yes | not verified | only sameAs declared |
| LinkedIn / X / YouTube / Product Hunt / Wikidata | none declared or found | n/a | n/a | n/a | absent |
| Directories (AlternativeTo, MacUpdate, Homebrew cask, Setapp) | not found in searches | n/a | n/a | n/a | absent; competitors listed |
fact_contradictions: none observed. Brand-name risk: "Majoor" is spelled/treated as typo by search ("Mayjor", "Major"); also near-namesake repos.

## Platform readiness (qualitative; no paid-tool data)
- Google AIO: technically ready (crawlable, schema, FAQ); low brand/link signals.
- ChatGPT Search / Perplexity / Claude: crawl access fine; not surfaced in the proxy queries; need third-party mentions.
- Bing Copilot: ensure Bing Webmaster/IndexNow submission.

## Top 5 changes
1. Off-Site Accounts, 1-2 h: list Majoor on AlternativeTo (as alternative to NotchNook/Boring Notch), Product Hunt, MacUpdate, Homebrew cask (brew install --cask majoor), awesome-mac / awesome-claude-code lists; use identical one-line description and link to majoor.vercel.app.
2. Off-Site Accounts, 1 h: set GitHub profile bio/website, add LinkedIn/X; then add them to sameAs in site/app/page.tsx (Person ~line 486) and site/app/site.ts.
3. Codebase, 2 h: add visible byline + "Last updated" dates on site/app/features/*, docs/*, compare/*; add dateModified to JSON-LD (page.tsx ~529) and Article/TechArticle for docs.
4. Codebase, 2-3 h: add 40-130 word self-contained answer blocks under question H2/H3s on features/agent-alerts and compare pages ("Which notch apps show Claude Code permission prompts?"), with dated citations for competitor facts; include the misspelling guard ("Majoor, not Major").
5. Off-Site, 2 h: post a Show HN / r/macapps / r/ClaudeAI thread and a short YouTube demo (YouTube and Reddit mentions correlate most with AI citations); link canonical domain.
Optional: update site/public/llms.txt with version/date; RSL not needed.
