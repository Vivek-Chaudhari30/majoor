# Agent readiness: https://majoor.vercel.app (checked 2026-12-01)

Lighthouse Agentic Browsing: unavailable. PSI returned HTTP 429 (quota exceeded, no API key) for mobile and desktop. Not scored. Run Lighthouse locally or add a key.
Agent-UX heuristic: 100/100 (complete). 927 a11y nodes, 38 interactive (2 buttons, 36 links), 0 unnamed interactive, 17 landmarks, 0 div-onclick widgets. Separate from Lighthouse.

## What works
- Server-rendered: 1523 words without JS.
- Download CTA "Download for Mac" is a real named anchor to the GitHub release .dmg.
- robots.txt: `*` allow, plus explicit Allow groups for GPTBot, OAI-SearchBot, ChatGPT-User, ClaudeBot, Claude-SearchBot, Claude-User, PerplexityBot, Perplexity-User, Google-Extended, Applebot-Extended. Sitemap declared.
- llms.txt: 200, text/plain, 3477 bytes, passes Lighthouse rules. llms-full.txt 404 (optional).
- Unknown URLs return a real 404.

## Access policy
- Training (GPTBot, ClaudeBot, Google-Extended, Applebot-Extended): allowed.
- Search (OAI-SearchBot, Claude-SearchBot, PerplexityBot): allowed.
- User-triggered (ChatGPT-User, Claude-User, Perplexity-User): allowed; Claude-User honours robots, Perplexity-User generally ignores it, ChatGPT-User may not apply.

## Findings
- P2 (opportunity) No Content-Signal line. Draft/proposal (Cloudflare, checked 2026-09-23); a preference only, Google does not act on it. Training is currently fully allowed; if that is not intended, add e.g. `Content-Signal: search=yes, ai-input=yes, ai-train=no`.
- P3 (opportunity) No Markdown delivery: Accept: text/markdown returns HTML, /index.md is 404, no alternate link.
- P3 (opportunity) No WebMCP (W3C CG draft, checked 2026-09-23). Site has no forms, so little to expose; none needed.
- P3 No /.well-known documents (api-catalog, oauth, ai-catalog.json draft, agent-card, ucp): all 404, not applicable for a static download site.

No P0/P1 defects. No ranking, citation or traffic effects are promised.
Browser sandbox: not reported as disabled.
