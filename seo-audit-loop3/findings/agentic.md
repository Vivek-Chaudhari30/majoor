# Agentic readiness, loop 3 (https://majoor.vercel.app, checked 2026-12-02)

## Lighthouse Agentic Browsing
Not measured: PSI HTTP 429 (daily quota) on mobile and desktop, same as loop 2. No X/N fraction. Fix: add a Google API key (/seo google setup), rerun lighthouse_agentic.py --strategy both. Raw: raw/lh-agentic.json.

## Agent-UX heuristic (separate from Lighthouse): 100/100, complete
954 a11y nodes, 38 interactive (2 buttons, 36 links), 0 unnamed interactive, 0 div-onclick widgets, 0 unlabeled inputs. No change from loop 2.

### Hidden Spotify player
- Not in server HTML (no iframe) and not in the rendered a11y tree on load: app/spotify-player.tsx creates it lazily on the first play click.
- When created, the wrapper div has aria-hidden="true", opacity .001, pointer-events none, z-index -1, so it is not exposed as an unnamed iframe/control to the accessibility tree. No finding for agents.
- P3 note: the iframe is inside aria-hidden but still focusable by keyboard (Tab) and has no title. Optional: add title="Spotify player" and/or `inert` on the wrapper. Could not verify post-click tree (needs interaction).
- CSP frame-src/script-src allow only open.spotify.com; fine.

## Access policy (robots.txt, 2 groups)
- Training (GPTBot, ClaudeBot, Google-Extended, Applebot-Extended): allowed, no blocks. Content-Signal ai-train=yes.
- Search (OAI-SearchBot, Claude-SearchBot, PerplexityBot): allowed. search=yes.
- User-triggered (ChatGPT-User, Claude-User, Perplexity-User): allowed at root; vendor behavior varies (Claude-User honours, Perplexity-User generally ignores). ai-input=yes.
Content-Signal is declared in both groups, none outside a group (draft/preference only; checked 2026-09-23).

## Findings
- P0 pass: server-rendered, 1678 words without JS; robots.txt 200; deliberate AI groups; true 404s.
- P1 pass: llms.txt 200, 3594 bytes, Lighthouse rules pass (llms-full.txt 404, optional).
- P1 info (opportunity): no Markdown delivery (Accept: text/markdown returns HTML, /index.md 404, no rel=alternate).
- P2/P3 info (opportunity, drafts): no WebMCP (0 registerTool, 0 forms, no modelContext), no ai-catalog.json, api-catalog, oauth, agent-card, ucp (all 404). Site has no transactions; no action needed.
- Medium: Lighthouse fraction unmeasured (quota).

## Vs loop 2
No change: Agent-UX 100, Content-Signal still present, Markdown/WebMCP/well-known still absent, PSI still 429. New Spotify embed introduced no regression.

## Standards notes (vendor-matrix checked 2026-09-23)
WebMCP: W3C CG draft, not a standard. Content-Signal: Cloudflare policy + IETF draft, preference only. ai-catalog.json: draft. llms.txt: community proposal. Nothing here is a ranking or citation promise.
