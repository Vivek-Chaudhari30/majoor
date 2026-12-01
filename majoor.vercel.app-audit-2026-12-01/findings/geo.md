# GEO Findings - majoor.vercel.app (2026-12-01)

GEO Readiness Score (heuristic checklist, not a predicted citation rate): **74/100**
Citability 78 (x25%) | Structural readability 85 (x20%) | Multi-modal 55 (x15%) | Authority & brand 50 (x20%) | Technical accessibility 95 (x20%)

## AI crawler access (robots.txt)
| Bot | Governs | Status |
|---|---|---|
| OAI-SearchBot | ChatGPT Search | Allowed |
| ChatGPT-User | ChatGPT user-initiated fetch | Allowed |
| Claude-SearchBot | Claude search | Allowed |
| Claude-User | Claude user-initiated fetch | Allowed |
| PerplexityBot / Perplexity-User | Perplexity search / user fetch | Allowed |
| GPTBot, ClaudeBot | Training only (not search) | Allowed (a choice; not evidence about search citability) |
| Google-Extended | Gemini training/grounding; not Search or AIO | Allowed |
| Applebot-Extended | Apple Intelligence training only | Allowed |
| Googlebot/Bingbot | Search + AIO / Copilot | Allowed via `User-Agent: *` |
Sitemap declared. All 13 sitemap URLs 200, SSR (no CSR dependence). No AI-directive/hidden-text pages found (crawl `ai_directive_pages` empty).

## llms.txt
Present, well-formed (H1, blockquote summary, feature list, page list with descriptions, 14 links). No Google Search ranking weight; treat as a convenience index only.
Accuracy vs ground truth (repo README/CLAUDE.md, release v1.6.0 published 2026-12-01): **accurate**. It names gpt-4o-mini-transcribe, gpt-4o-mini, gpt-4o-mini-tts; no stale "Whisper" claims in llms.txt or site source (grep of site/app). Voice/privacy/FAQ pages agree.
Residual nits: (1) "Only voice requests ... are sent to OpenAI" omits that, in the voice path, recent conversation and remembered facts are also sent (privacy page says so; README says transcripts + chat history) - llms.txt wording is a simplification. (2) "Only voice requests leave your Mac" (homepage card) is slightly absolute: Sparkle update checks hit GitHub and the search_web tool opens Google in the browser; qualify as "no analytics or telemetry; only voice requests go to OpenAI". (3) Version is not stated in llms.txt (good, avoids staleness); README CLAUDE.md still says Whisper and 3 tools internally - repo docs, not site.

## Citability
Homepage extracted text ~1,250 words, 12 H2s, FAQPage JSON-LD (8 Q/A), SoftwareApplication+Offer (free), Person, WebSite. Definition-first lead, specific facts (30 clipboard copies, 1 GB/100 items, macOS 14+, provider/model names), named comparison pages. Gaps: few question-form H2/H3 on feature/docs pages, no dated "last updated"/version on feature pages (changelog carries dates), no third-party citations/statistics, few self-contained 130-170 word answer blocks outside FAQ.

## Search & Entity Grounding Check (WebSearch Proxy)
NOT a Live Assistant Visibility Snapshot. WebSearch only. Tested 2026-12-01; recheck 2026-12-31. Point-in-time disclaimer: LLM/AI-search answers are non-deterministic and vary by model, session and location; 6 queries are directional evidence only.
| query | type | appeared | domain_cited | sources_cited | factual_errors |
|---|---|---|---|---|---|
| Majoor | Brand | No | No | en.wikipedia.com/wiki/Majoor, nationaleberoepengids.nl, funda.nl (Majoor Makelaars), apcoworldwide.com, uva.nl, nyenrode.nl | Namesake collision: Dutch word for "major" rank, Dutch surname, Majoor Makelaars real estate |
| Majoor macOS notch app review | Brand | No | No | setapp.com (MacNotch), apps.apple.com (NotchNest, NotchThings), producthunt.com, digitaltrends.com | None about Majoor; engine said it found nothing on Majoor |
| best free open source notch app for Mac | Category | No | No | sourceforge.net, apps.apple.com, alternativeto.net, mac.softpedia.com (MewNotch), nate-greco.github.io (Boring Notch) | None observed; Boring Notch, MewNotch, DynamicNotch, NotchDrop named |
| NotchNook alternatives free open source macOS | Category | No | No | alternativeto.net (NotchNook, Boring Notch, Alcove, ComfyNotch...), producthunt.com | None observed; Boring Notch, Droppy, ComfyNotch named |
| Claude Code notification status in Mac notch permission prompts | Use-Case | No | No | sourceforge.net (vibe-notch), rawsun007.github.io/claude-notch, vibeisland.app, alphasignal.ai, pushary.com, formulae.brew.sh, dev.to | None observed; competitors Vibe Notch, ClaudeNotch, Notch Pilot, Coucou, Pushary Isle |
| Mac notch file shelf drag and drop AirDrop app free | Use-Case | No | No | apps.apple.com (NotchBox, Dropover, NotchDrop, Folder Hub) | None observed |
Read: 0/6 appearances; brand name is heavily ambiguous; the agent-status niche has several named competitors that Majoor is not yet listed alongside (directory/listing gap).

## Off-Site Entity Consistency Matrix
| platform | url | links_to_site | name_match | facts_status | notes |
|---|---|---|---|---|---|
| GitHub repo | github.com/Vivek-Chaudhari30/my_majoor | Yes (homepage field = https://majoor.vercel.app) | Yes ("Majoor" in description) | Consistent: MIT, macOS notch app, voice, file shelf, Claude Code/Codex | 4 stars; 18 topics; v1.6.0 release with DMG/ZIP/appcast. Repo slug "my_majoor" differs from brand "Majoor" |
| GitHub profile | github.com/Vivek-Chaudhari30 | No (blog empty) | Partial: display name "Vivek Chaudhari" | Bio "Busy Exploring tech" is generic, no mention of Majoor | Declared in Person sameAs; set website to site and pin repo |
| X | twitter_username Chaudhar1Vivek (from GitHub) | Unverified | Unknown | Not checked | Not in sameAs; TO CONFIRM it is the owner's and whether it links to site |
| Product Hunt, AlternativeTo, Homebrew cask, LinkedIn, YouTube, Reddit, Wikipedia/Wikidata | none found | - | - | - | No listings surfaced in searches; absence noted neutrally |
fact_contradictions: none found between site, llms.txt, GitHub description. Naming nit: "my_majoor" slug vs "Majoor".
Name ambiguity: "Majoor" returns Dutch rank/surname/real-estate results; always pair with "macOS notch app" in titles, descriptions, bios, and sameAs-linked profiles.

## Platform readiness (qualitative; no paid-tool data supplied, so no numeric scores)
Google AIO: crawlable, SSR, valid schema; no brand signal yet. ChatGPT Search / Claude search / Perplexity: bots allowed; entity not yet retrieved for any test query. Bing Copilot: sitemap present; verify Bing Webmaster submission/IndexNow (TO CONFIRM).

## Top 5 changes
1. Get listed where the category queries retrieve: AlternativeTo (as alternative to NotchNook/Boring Notch/Vibe Notch), Product Hunt, Homebrew cask, awesome-lists - Off-Site Accounts, 2-3 h.
2. Set GitHub profile website + bio mentioning Majoor; add social/profile URLs to Person sameAs once confirmed - Off-Site Accounts, 15 min.
3. Disambiguate the brand: use "Majoor for Mac"/"Majoor notch app" in title tags, H1 qualifiers, schema alternateName - Codebase, 30 min.
4. Soften "Only voice requests leave your Mac" to match privacy page; add a dated "Last updated / v1.6.0" line on feature pages - Codebase, 30 min.
5. Add 3-4 question-form H2s with 40-60 word direct answers on voice, agent-alerts and file-shelf pages (e.g., "Does Majoor work without an OpenAI key?") - Codebase, 1-2 h.

Browser sandbox: render not rerun; cached raw/ used (no sandbox warning observed).
