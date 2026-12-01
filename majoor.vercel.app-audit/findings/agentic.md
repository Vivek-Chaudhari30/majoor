# Agentic audit: https://majoor.vercel.app (checked 2026-11-30)

- Lighthouse Agentic Browsing: unavailable. PSI returned HTTP 429 (daily quota) for mobile and desktop. Configure a Google API key and rerun.
- Agent-UX heuristic: 100/100, complete (separate from Lighthouse). 565 a11y nodes, 16 interactive (2 buttons, 14 links), 0 unnamed, 11 landmarks.
- Server rendering: pass (520 words without JS). Unknown URLs: real 404.

## Findings
- P1 (medium) robots.txt is 404: no Content-Signal (IETF draft, checked 2026-09-23), no sitemap pointer. Fix: fixes/03-robots-or-llms.txt.
- P2 (low) No sitemap.xml: add site/app/sitemap.ts.
- Opportunities (not defects): llms.txt (404), Markdown delivery, WebMCP (W3C CG draft; no forms on site), ai-catalog, /.well-known docs (none needed).

## Access policy
- Training: undeclared (default allow)
- Search: undeclared (default allow)
- User-triggered agents: undeclared (default allow)
No effect on ranking, citation or traffic is promised.
