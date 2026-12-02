# SXO Findings (SXO Gap Score, separate from SEO Health Score)

Date 2026-12-01. Bounded: 3 WebSearch calls (3 of ~6 budget used; 2 more planned searches skipped, see Limitations). Homepage reused from raw/homepage.html.

## PRIMARY FINDING: page-type mismatch

| Page | Target keyword | SERP dominant type | Page type | Severity |
|---|---|---|---|---|
| / | "macOS notch app free open source" | Product/landing pages + GitHub repos (Atoll, DynamicNotch, NotchIsland, Boring Notch), App Store listings, directory pages (AlternativeTo, Product Hunt) ~75% | Product landing page (SoftwareApplication) | ALIGNED (MEDIUM on depth: 100+ competitor repos win on GitHub stars/README) |
| /compare, /compare/notchnook, /compare/boring-notch | "boring notch vs notchnook alternative" | Directory/alternatives lists (AlternativeTo dominates ~90%), Product Hunt alternatives; no head-to-head editorial | Comparison/alternatives page | ALIGNED on type; HIGH gap on trust: first-party vendor comparison vs third-party list, no user ratings/votes, Alcove + Droppy (named most-popular alternatives) must be covered |
| /features/agent-alerts | "Claude Code notification permission Mac notch" | Product pages/GitHub repos of niche competitors (Vibe Notch, Coder Island, ClaudeNotch, Nudge, Claude Visor, Notch So Good) + a how-to guide (vibeisland.app/guides/claude-code-notifications-mac) | Feature page w/ how-to flavor | MEDIUM: SERP mixes tool pages and how-to guides; page must serve both "which tool" and "how do I get notified". Crowded niche, many near-identical open-source rivals; differentiation (answer permissions from notch, Codex too, usage meter, quiet-when-looking) must lead. |

## SERP Features & Question Signals

| Feature | Observed (WebSearch only; live Google boxes not visible) |
|---|---|
| AI Overview | Not observable via WebSearch; assume present for "best notch app" style queries. Need extractable definition + comparison table (site has DEFINITION in site.ts) |
| Featured Snippet | Not observable; likely list/table for "best notch apps Mac" |
| PAA | Hidden. Question-mining fallback (live Google PAA box hidden in WebSearch): "Is NotchNook free?", "What is the best free notch app for Mac?", "Does Boring Notch work on Macs without a notch?", "Is Boring Notch open source?", "Why doesn't Claude Code notify me on permission prompts?", "How do I get Claude Code notifications on Mac?", "Does Claude Code notification work outside Ghostty/iTerm2?" |
| Video/Image packs | Likely for "notch app" (demo videos); site has only screens PNG + demo component |
| Local pack | None (no local intent) |
| Discussions/Forums | Product Hunt, DEV Community threads on Claude Code notifications; Reddit likely |
| Related searches | Atoll, DynamicNotch, Alcove, Droppy, NotchNook alternative, Vibe Notch, Claude Island, Mac without notch (floating island) |
| Other SERP entities | App Store listings (Halo, Perch), GitHub repos, SourceForge mirrors, AlternativeTo |

SERP consensus: homepage query = product/landing + repo (confidence ~75%); compare query = directory/alternatives (~90%); agent query = tool pages/repos (~70%) with how-to guide.

## User stories (signal-cited)
1. Awareness: "As a MacBook owner I want to know what a notch app does so I can decide if it's worth installing." Signal: results are descriptions like "Dynamic Island-style control center".
2. Consideration: "As someone who finds NotchNook paid, I want a free open-source option with equal features." Signal: AlternativeTo labels NotchNook "Paid and Proprietary", Boring Notch/Droppy "free, open source".
3. Consideration: "As a dev on a Mac without a notch (or external display) I want to know it still works." Signal: Atoll/DynamicNotch snippets explicitly say works on non-notched Macs.
4. Decision: "As a Claude Code user running in Terminal.app/VS Code I want permission prompts surfaced so agents don't stall." Signal: vibeisland guide says built-in notification fires only in Ghostty/Kitty/iTerm2; permission_prompt fires ~6 s late.
5. Decision: "As a security-conscious user I want to know hooks are safe and removable, and what leaves my Mac." Signal: results warn "check security of hobby projects"; Notchy needs unsigned Terminal workaround.

## Gap analysis (average across the three target page groups)
| Dimension | Score | Evidence |
|---|---|---|
| Page type | 13/15 | Right types; compare pages are first-party only |
| Content depth | 11/15 | Homepage + 4 feature pages; compare pages lack Alcove/Droppy/Atoll coverage in individual pages; no non-notch-Mac answer visible |
| UX signals | 11/15 | Hero 104px headline, FAQ, demo; no above-fold download+requirement line verified |
| Schema | 12/15 | SoftwareApplication, FAQPage, WebSite, Person on home; verify Product/ItemList on /compare, HowTo-ish on agent-alerts |
| Media | 9/15 | Static PNG screens with good alt; no video/GIF of agent approval, no OG-demo; image-pack gap |
| Authority | 6/15 | Domain is vercel.app subdomain, no third-party listings/reviews/stars shown, competitors are on AlternativeTo/Product Hunt/App Store |
| Freshness | 8/10 | Changelog, dated title (2026), GitHub release fetch |
**SXO Gap Score: 70/100**

## Personas (Relevance/Clarity/Trust/Action, 25 each)
| Persona | R | C | T | A | Total | Fix |
|---|---|---|---|---|---|---|
| Free-seeker leaving NotchNook | 23 | 21 | 15 | 20 | 79 | Add price/license row with link to LICENSE and GitHub stars badge near hero; table incl. Alcove |
| Claude Code/Codex developer | 22 | 18 | 14 | 18 | 72 | Add 20-30s video/GIF of Allow/Deny from notch; add "works in any terminal/VS Code/Claude app" claim and hooks-safety section (what is written to ~/.claude/settings.json, backup, disconnect) |
| Non-notch Mac / external display user | 12 | 8 | 12 | 10 | 42 | Homepage/FAQ: does it work without a notch? (CLAUDE.md says follows display under cursor; verify real behaviour and state it) |
| Casual "what is a notch app" beginner | 20 | 19 | 15 | 19 | 73 | One-paragraph explainer + 15s video above fold |
| Privacy-minded user | 18 | 17 | 16 | 15 | 66 | Dedicated "what leaves your Mac" box (only voice requests go to OpenAI) linking /privacy |
| Content creator (teleprompter) | 20 | 18 | 14 | 17 | 69 | Covered by /features/teleprompter; link from home hero chips |
Weakest first: non-notch user, privacy, creator, developer.

## Concrete page changes
1. site/app/page.tsx FAQS array (line ~428): add Q&As "Does Majoor work on a Mac without a notch?", "Is Majoor really free / what is the catch?", "Is Majoor an alternative to NotchNook, Boring Notch and Alcove?" Auto-mirrors into FAQPage JSON-LD. Question text should match mined PAA phrasing.
2. site/app/compare/page.tsx: add Droppy, Atoll, DynamicNotch rows (free/open-source alternatives named in SERP); add ItemList JSON-LD; add "last verified <date>" line to build trust against AlternativeTo.
3. site/app/compare/notchnook/page.tsx and boring-notch/page.tsx: lead with a 5-row verdict table (price, license, shelf, teleprompter, agent alerts) in the first screen; add an honest "where X is better" block (already in meta description; confirm it exists on page); add FAQ with "Is NotchNook free?" and "Is Boring Notch open source?".
4. site/app/features/agent-alerts/page.tsx: (a) H2 "Why Claude Code does not notify you in Terminal.app or VS Code" answering the how-to intent; (b) comparison line vs Vibe Notch / Coder Island / ClaudeNotch emphasising Codex support, answer-from-notch, unattended 30 s timeout, quiet-when-looking, usage meter; (c) "Safety" section on hooks (backup file, only commands containing /.majoor/bin/agent-hook removed on disconnect, local Unix socket 0600); (d) add HowTo or FAQPage schema and a video (poster + mp4) in site/public/screens; (e) link to /docs/claude-code-setup above the fold.
5. site/app/site.ts / page.tsx: add stars/release/version badge from existing getLatestRelease for trust; consider custom domain (authority gap).
6. Media: record short MP4/WebM for notch-demo.tsx content and agent approval; add VideoObject schema.
7. Off-site: submit to AlternativeTo (NotchNook/Boring Notch alternative lists), Product Hunt, awesome-macOS lists; these dominate the compare SERP and are the main authority lever.

Cross-skill: /seo schema for ItemList/HowTo/VideoObject; /seo content for E-E-A-T on compare pages.

## Limitations
Only 3 WebSearch calls run (no live Google PAA/AIO/snippet/video-pack visibility; no rank data; no SERP page fetches, so depth/schema of competitors inferred from snippets). /compare pages and agent-alerts source only grepped for metadata, not fully read; rendered agent-alerts HTML not in raw/. Scores are estimates. Competitor facts come from search snippets and are unverified. No browser sandbox issue (no render run).
