# GEO findings: majoor.vercel.app (2026-11-30)
Heuristic GEO readiness: 38/100 (citability 45, structure 50, multimodal 55, authority/brand 15, technical 40). Not a citation prediction.

## Crawler access
robots.txt 404: all bots implicitly allowed (OAI-SearchBot, Claude-SearchBot, PerplexityBot for search; GPTBot/ClaudeBot/Google-Extended/Applebot-Extended/CCBot are training/grounding only). llms.txt 404, sitemap.xml 404, no RSL, no JSON-LD. Page is server-rendered (text in raw HTML).

## Search & Entity Grounding Check (WebSearch Proxy), 2026-11-30, recheck 2026-12-30
Point-in-time; varies by model/session/location.
| Query | Type | Appeared | Domain cited |
|---|---|---|---|
| Majoor Mac app notch | brand | No | No (NotchNest, MacRumors) |
| Majoor notch island macOS open source | brand | No | No (Atoll, boring.notch, PH) |
| free open source notch app for Mac | category | No | No (MewNotch, boring.notch) |
| Mac notch music timer teleprompter app | use-case | No | No (CueNotch, NotchThings, Textream) |
| dynamic island for Mac free | category | No | No (DynamicNotch, SuperIsland, Atoll) |
| "Majoor" Vivek-Chaudhari30 my_majoor | brand | No | No |
0/6 hits. GitHub repo is live (200, 2 stars, homepage -> site) but not surfaced.

## Off-site entity matrix
GitHub: links to site yes; description "menu-bar assistant" contradicts notch-only; license null; README v1.4.0 vs site v1.5.1. Product Hunt/Reddit/HN/YouTube/Wikidata: none found. No "Majoor"-named product collision found; category is crowded.

## Top changes
1. Add LICENSE (5 min, Codebase). 2. SoftwareApplication JSON-LD (30 min, Codebase). 3. Product Hunt/Show HN/r/macapps/YouTube/AlternativeTo (1-2 d, Off-Site). 4. Fix GitHub description/README version (10 min, Off-Site). 5. robots/sitemap/llms.txt + FAQ and "What is Majoor" definition (2 h, Codebase).
