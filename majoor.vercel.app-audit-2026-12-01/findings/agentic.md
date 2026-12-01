# Agentic readiness: majoor.vercel.app (checked 2026-12-01)

## Lighthouse Agentic Browsing (local, PSI quota exhausted)
- 3/3 mobile, 3/3 desktop (Lighthouse 13.5.0, 2026-12-01). Counted: agent-accessibility-tree pass, cumulative-layout-shift pass, llms-txt pass. N/A: webmcp-form-coverage, webmcp-registered-tools, webmcp-schema-validity, ard-schema.
- Paths adding a counted audit: WebMCP form annotations (needs forms; site has none), ai-catalog.json (ard-schema, only if agent resources exist).

## Agent-UX heuristic (separate from Lighthouse; complete)
Home 100, /features/voice 100, /compare/notchnook 100. 0 unnamed interactive nodes, 0 div-onclick widgets.

## Checks
- Server-rendered: 1523 words without JS. robots.txt 200, named groups for 10 AI tokens, no root blocks. Live robots.txt has no Host line (the nonstandard Host: in site/app/robots.ts does not appear in the deployed file; re-check after next deploy).
- llms.txt: 200, 3477 bytes, passes. llms-full.txt 404 (optional). 404 handling correct.
- No Content-Signal, no Markdown delivery, no WebMCP, no ai-catalog.json (opportunities, not defects).

## Access policy (live robots.txt)
- Training (GPTBot, ClaudeBot, Google-Extended, Applebot-Extended, CCBot via *): allowed
- Search (OAI-SearchBot, Claude-SearchBot, PerplexityBot): allowed
- User-triggered (ChatGPT-User, Claude-User, Perplexity-User): allowed; vendor behaviour: Claude-User honours robots, ChatGPT-User may not apply, Perplexity-User generally ignores

## Findings
- P1 (info): No Content-Signal. Draft in fixes/03-robots-or-llms.txt matches the policy stated in robots.ts (search=yes, ai-input=yes, ai-train=yes). Not deployed.
- P2 (info): Host: line in robots.ts source is nonstandard; remove from source if it still emits.
- P3 opportunities: Markdown delivery, WebMCP, ai-catalog.json, llms-full.txt. Not needed now.

## Standards status (facts checked 2026-09-23 per vendor-matrix)
Content-Signal: Cloudflare policy + IETF draft, a preference, Google does not act on it. WebMCP: W3C CG draft, not a standard. ai-catalog.json (ARD): draft spec. No ranking, citation or traffic effects promised.

No Chromium sandbox warning appeared in stderr.
