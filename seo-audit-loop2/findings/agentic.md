# Agentic readiness, loop 2 (2026-12-02)

- Lighthouse Agentic Browsing: unavailable. PSI 429 daily quota on mobile and desktop. Not measured, no X/N.
- Agent-UX heuristic: 100 (complete). 3 buttons, 36 links, 0 unnamed interactive, 972 a11y nodes; new mobile details menu adds no problems. Same as loop 1.
- Server rendering: pass, 1674 words without JS. 404 probe returns real 404.
- robots.txt (static, site/public/robots.txt): 2 groups, 10 named AI agents, nothing blocked.
  - Training (GPTBot, ClaudeBot, Google-Extended, Applebot-Extended): allowed
  - Search (OAI-SearchBot, Claude-SearchBot, PerplexityBot): allowed
  - User-triggered (ChatGPT-User, Claude-User, Perplexity-User): allowed
- Content-Signal (draft/proposal, checked 2026-09-23): search=yes, ai-input=yes, ai-train=yes in both groups, valid. Loop 1 gap resolved. Preference only; Google says it does not act on it.
- llms.txt: pass, 200, 3594 bytes. llms-full.txt 404 (optional).
- Markdown delivery: absent (opportunity, not a defect).
- /.well-known: api-catalog, oauth-*, agent-card.json, ucp all 404; ai-catalog.json is a draft, absent. No action.
- WebMCP (W3C CG draft, checked 2026-09-23): none; 0 forms.

## Findings
- P3/medium: Lighthouse fraction still unmeasured; add a PSI API key.
- P3: Markdown delivery optional.
- Info: WebMCP / ai-catalog not needed.
