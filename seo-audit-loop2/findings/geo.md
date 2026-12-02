# GEO findings, loop 2 (2026-12-02)
GEO readiness 77/100 (was 74); citability 78 (was 72). Heuristic checklist, not a citation rate.
Dimensions: citability 78, structure 83, multimodal 70, authority/brand 55, technical 93.

## Crawler access
robots.txt (site/public/robots.txt) explicitly allows OAI-SearchBot, Claude-SearchBot, PerplexityBot (AI search), plus GPTBot, ClaudeBot, Google-Extended, Applebot-Extended (training/grounding), and the user-triggered agents. Content-Signal all yes. Sitemap declared. Homepage is SSR (is_spa false).
llms.txt: present, well-formed, factual.

## Citability changes
+ Dictation H2 on /features/voice is a self-contained answer. + 12 homepage FAQs in FAQPage. + One question H2 on agent-alerts (others remain statements). Bylines: dateModified present in schema; visible bylines not confirmed everywhere.

## Search & Entity Grounding Check (WebSearch Proxy), 2026-12-02, recheck 2027-01-01
Directional only; varies by model/session/location. 0/6 queries surface majoor.vercel.app or the repo; two brand queries state that no Majoor app was found (no factual errors beyond non-existence). Query 3 replaced with "Majoor notch app open source github my_majoor" (no personal name). Sources mirror loop 1: apps.apple.com, alternativeto, sourceforge, rawsun007 claude-notch, vibeisland, dev.to. See geo.json for per-query detail.

## Off-site entity matrix
GitHub repo (links to site, consistent), GitHub profile (unverified), LinkedIn/X/YouTube/PH/AlternativeTo/directories: absent. No contradictions. Unchanged vs loop 1.

## Top 5
1. Directory listings (AlternativeTo, PH, MacUpdate, Homebrew cask) - Off-Site
2. Social profiles + sameAs - Off-Site/Codebase
3. YouTube demo + Show HN/Reddit - Off-Site
4. More question H2s with direct answers - Codebase
5. Visible byline + updated date everywhere - Codebase
