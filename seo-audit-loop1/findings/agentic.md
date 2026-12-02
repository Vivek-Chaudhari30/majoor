# Agent-readiness findings: https://majoor.vercel.app (checked 2026-12-01)

## Lighthouse Agentic Browsing
Unavailable: PSI returned HTTP 429 (daily quota, no API key) for both mobile and desktop. No X/N fraction measured. Fix: configure a Google API key (/seo google setup) and rerun lighthouse_agentic.py. Local checks below cover the same areas.

## Agent-UX heuristic (separate from Lighthouse): 100/100, complete
927 a11y nodes, 38 interactive (2 buttons, 36 links), 0 unnamed interactive, 0 div-onclick widgets, 17 landmarks, no inputs without labels.

## Access policy (robots.txt, site/app/robots.ts)
- Training: GPTBot, ClaudeBot, Google-Extended, Applebot-Extended have named groups, root allowed (see raw/robots.txt for the exact rules)
- Search: OAI-SearchBot, Claude-SearchBot, PerplexityBot named groups, allowed
- User-triggered: ChatGPT-User, Claude-User, Perplexity-User named; Claude-User honours robots, ChatGPT-User may not apply, Perplexity-User and Google-Agent generally ignore it. Google-Agent falls to the * group.

## Findings
- P0: none. Server-rendered (1523 words without JS), robots 200 with deliberate AI groups, 404 returns real 404.
- P1 (pass): llms.txt valid (200, text/plain, 3477 bytes); llms-full.txt 404 (optional).
- P1 info: No Content-Signal line. Optional: add `Content-Signal` per group in site/app/robots.ts (Next's robots metadata has no field for it, so it needs a route handler or custom text response). Draft (Cloudflare policy + IETF draft), checked 2026-09-23; Google does not act on it.
- P1 info (opportunity): no Markdown delivery (Accept: text/markdown ignored; /index.md 404). Optional: add a rewrite in site/next.config.* for Accept: text/markdown with Vary: Accept, or a rel=alternate link. No consumer agent confirmed to request it.
- P2 info (opportunity): no WebMCP (0 registerTool, 0 forms, no navigator.modelContext). The site has no forms or transactions, so low value. W3C CG draft, WebKit opposes (checked 2026-09-23).
- P2/P3 n/a: /.well-known api-catalog, oauth-protected-resource, oauth-authorization-server, agent-card.json, ucp, ai-catalog.json all 404. Not needed: Majoor site operates no API/agent service. ai-catalog.json is a draft proposal.
- Note: Vary header on pages lists only Next RSC headers, no Accept; fine until Markdown is added.
