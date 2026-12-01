# GEO / AI Search Readiness - majoor.vercel.app (2026-12-01)
Heuristic checklist score: 64/100 (baseline 38 on 2026-11-30). Not a citation-rate prediction.

| Dimension | Weight | Score |
|---|---|---|
| Citability | 25 | 78 |
| Structural readability | 20 | 82 |
| Multi-modal | 15 | 50 |
| Authority & brand | 20 | 30 |
| Technical accessibility | 20 | 92 |

## AI crawler access (robots.txt)
Explicit Allow for: OAI-SearchBot, ChatGPT-User, Claude-SearchBot, Claude-User, PerplexityBot, Perplexity-User (search/retrieval: all allowed). Training/grounding bots also allowed: GPTBot, ClaudeBot, Google-Extended (Gemini training/grounding only, not Search/AIO), Applebot-Extended (Apple Intelligence training only). CCBot and cohere-ai fall under the `*` allow. Googlebot/Bingbot/Applebot: allowed via `*`. Sitemap declared. No RSL 1.0 file (optional, low priority). Crawl: 13/13 pages 200, no AI-directive text found (ai_directive_pages empty).

## llms.txt
Present (HTTP 200), well formed: H1, blockquote summary, feature list, install and no-notch notes, and a Pages section linking all 13 canonical URLs including the 12 new pages, plus GitHub. Strong. Nits: no "Optional" section, no version/date line, no link to the GitHub releases page. No Google Search ranking weight; helpful only to agents that read it.

## Passage citability (new pages)
Pages 500-1,470 words, one H1 each, H2s are mostly claim/question style, FAQ blocks use question H3s with 23-56 word answers (good extractable length; below the ~130-170 word heuristic but direct). Comparison pages open with "At a glance" and "Where X is better / Where Majoor is better" (balanced, citable). Gaps: first paragraphs are short (6-9 words) lead-ins; no cited statistics or dated benchmarks; competitor facts (prices) need visible "checked on" dates; each page has only a 2-image set with 2 missing alt.

## Search & Entity Grounding Check (WebSearch Proxy)
Point-in-time; answers vary by model, session, location. Site deployed ~1 day ago, so lag expected. recheck_date: 2026-12-30.

| # | query | type | appeared | domain_cited | sources_cited | factual_errors |
|---|---|---|---|---|---|---|
| 1 | Majoor Mac app notch | brand | No | No | apps.apple.com (NotchNest, Halo, NotchThings), macrumors.com | none about Majoor; engine said no app called Majoor exists |
| 2 | Majoor notch island macOS open source | brand | No | No | github.com Atoll forks, producthunt.com, softpedia | none; "could not confirm Majoor exists" |
| 3 | free open source notch app for Mac | category | No | No | mew-notch, boring.notch, ComfyNotch, softpedia, sourceforge | n/a |
| 4 | Mac notch music timer teleprompter app | use-case | No | No | CueNotch, NotchThings, NotchNest (apps.apple.com), setapp | n/a; engine said no single app does all three (Majoor does) |
| 5 | dynamic island for Mac free | category | No | No | Atoll, DynamicNotch, SuperIsland, techradar, t3 | n/a |
| 6 | "Majoor" Vivek-Chaudhari30 my_majoor | brand | No | No | unrelated Vivek/Chaudhary profiles | none; no match |

Result: 0/6, same as baseline (brand still not found), expected at day 1. No misinformation about the brand, so no entity-confusion yet. Opportunity: query 4 is a gap Majoor uniquely fills; the compete set for 3 and 5 is GitHub repos, Product Hunt, softpedia/sourceforge and App Store pages, all absent for Majoor.

## Off-Site Entity Consistency Matrix
| platform | url | links_to_site | name_match | facts_status | notes |
|---|---|---|---|---|---|
| GitHub repo | github.com/Vivek-Chaudhari30/my_majoor | Yes (homepage = site) | Yes (Majoor) | Consistent: MIT, voice + shelf + agents description, 18 topics | Latest release v1.6.0 "File shelf & instant agent approvals"; 4 stars. Repo name `my_majoor` differs from brand "Majoor" (minor name split) |
| GitHub profile | github.com/Vivek-Chaudhari30 | No (blog empty) | "Vivek Chaudhari" matches | Bio "Busy Exploring tech" says nothing about Majoor | Add site link and pin repo |
| X | @Chaudhar1Vivek (from GitHub) | Unknown | Unverified | Not in schema sameAs | Link or drop |
| LinkedIn / YouTube / Reddit / HN / Product Hunt / AlternativeTo / softpedia / Wikidata | none found | n/a | n/a | n/a | No presence |
| Site JSON-LD Person | sameAs = GitHub only | n/a | Yes | n/a | SoftwareApplication has no sameAs to the repo release page |

fact_contradictions: none found (version, licence, macOS 14+, features agree across llms.txt, JSON-LD, GitHub). Note possible drift risk: README/CLAUDE.md claims should be re-verified at each release.

## Platform readiness (qualitative, no paid-tool data)
- Google AIO: good technical base (SSR, schema, sitemap); needs indexing and links.
- ChatGPT Search / Bing Copilot: crawlers allowed; not yet indexed for brand; Bing Webmaster submission/IndexNow would help.
- Perplexity: allowed; relies on live web, so third-party mentions (Reddit, GitHub lists) matter.
- Claude search: allowed; same dependency.

## Top 5 changes
1. Off-site: submit to AlternativeTo, Product Hunt, awesome-macos/awesome-notch GitHub lists, MacUpdate/softpedia; post Show HN / r/macapps / r/ClaudeAI (no vote-asking). Effort 3-4 h. Off-Site Accounts.
2. Off-site: GitHub profile: add site as blog, bio line mentioning Majoor, pin repo; add repo social preview; link to site in README top. Effort 20 min. Off-Site Accounts.
3. Codebase: expand Person/SoftwareApplication sameAs (GitHub repo, X, LinkedIn once they exist), add `downloadUrl`, `softwareVersion`, `codeRepository`. Effort 30 min. Codebase/CMS.
4. Off-Site: 60-90 s YouTube demo (notch + teleprompter + agent approvals), embed on home; YouTube is the strongest mention correlate. Effort 3-5 h. Off-Site / Codebase.
5. Codebase: add dated stats and "last verified" dates on compare pages, extend first paragraphs to a 40-60 word direct answer, fix 2 missing alts per page, add llms.txt Optional section and releases link. Effort 1-2 h. Codebase/CMS.

Register in Bing Webmaster Tools and Google Search Console; recheck all six queries on 2026-12-30.
