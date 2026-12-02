# Agentic readiness, loop 4 (checked 2026-12-02)
- Lighthouse Agentic Browsing: not measured. PSI HTTP 429 (daily quota) on mobile and desktop. No X/N. Fix: Google API key (/seo google setup).
- Agent-UX heuristic: 100, complete (958 a11y nodes, 39 interactive, 0 unnamed, 2 buttons, 37 links, 17 landmarks). Mobile menu Esc change causes no regression.
- Server rendering: pass (1683 words without JS). robots.txt 200, 2 groups, 10 named AI groups, nothing blocked at root. 404 probe returns real 404.
- Content-Signal (Cloudflare draft, checked 2026-09-23): search=yes, ai-input=yes, ai-train=yes. Present, no issues.
- llms.txt: pass (200, text/plain, 3594 bytes); llms-full.txt 404 (optional).
- Markdown delivery: none (Accept: text/markdown returns HTML, /index.md 404). Opportunity, no confirmed consumer.
- WebMCP (W3C CG draft): 0 registerTool, 0 forms, not registered. /.well-known docs (api-catalog etc.) 404/NA. Opportunity only; site has no transactions.
## Access policy
- Training (GPTBot, ClaudeBot, Google-Extended, Applebot-Extended): allowed, ai-train=yes
- Search (OAI-SearchBot, Claude-SearchBot, PerplexityBot): allowed
- User-triggered (ChatGPT-User, Claude-User, Perplexity-User): allowed
## Findings
- P2 Lighthouse fraction unmeasured (PSI 429).
- P3 Spotify iframe: optional inert + title (carried from loop 3; not re-verified at runtime).
- P3 No Markdown delivery (optional).
- Info: no WebMCP / ai-catalog / well-known (drafts, no action).
## Vs loop 3
No change: Agent-UX 100, Content-Signal present, PSI still 429.
