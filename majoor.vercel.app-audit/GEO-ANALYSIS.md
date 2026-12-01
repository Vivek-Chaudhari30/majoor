# GEO Analysis: majoor.vercel.app (re-check 2)

Date: 2026-12-01 · Score history: 40 (2026-11-30) → 61 (2026-12-01 a.m.) → **71** · Off-site recheck: **2026-12-30**

## 1. GEO Readiness Score: 71/100

This is a weighted checklist score from this skill. It does not predict how often the site will be cited.

| Category | Weight | Score | Evidence |
|---|---|---|---|
| Citability | 25% | 80 | "Majoor is a free, open-source notch app…" sits at word 32 of the homepage. There's a 9-question FAQ, and every feature has its own page (730–1,090 words each). All three accuracy issues from the last run are fixed. |
| Structure | 20% | 85 | 13 pages, each with one H1, its own canonical, a matching title and description, and BreadcrumbList schema. The comparison table has real rows. |
| Multi-modal | 15% | 60 | Screenshots plus the interactive demo. The only empty alt is the logo, which is decorative and fine. Still no video. |
| Authority & brand | 20% | 35 | The compare pages are dated ("Checked: Dec 1, 2026") and cite each product's own pages. Blank cells are explained instead of guessed. The changelog is dated. Still no mentions on other sites, and the repo has 4 stars. |
| Technical | 20% | 90 | All 13 sitemap URLs return 200 and are server-rendered. robots.txt names the AI search bots. llms.txt lists the new pages. The JSON-LD parses on every page. |

## 2. What changed since the last run

- **Fixed:** the NotchNook FAQ now says Majoor has a file shelf too. The voice answer names `gpt-4o-mini-transcribe` / `gpt-4o-mini` / `gpt-4o-mini-tts` and says the reply text goes to OpenAI. The definition sentence is above the fold. The file shelf and the Claude Code / Codex agent alerts each have a homepage card and their own page.
- **New pages:**
  - `/features` and 4 feature pages: agent-alerts, file-shelf, teleprompter, voice
  - `/compare`, `/compare/notchnook`, `/compare/boring-notch`
  - `/docs/install`, `/docs/claude-code-setup` (TechArticle)
  - `/privacy`
  - `/changelog` (ItemList)
- **Fact check of the compare page:** Boring Notch is GPL-3.0 (GitHub API) and runs on macOS 14 Sonoma or later (its README says so; building it from source needs 15.6). Both match the table. NotchNook "$25 lifetime or about $3/month" matches press coverage.

## 3. Search & Entity Grounding Check

Not re-run, because the pages went live today and the indexes can't have caught up. The baseline is still **0/6** (2026-11-30). **Rerun the same 6 queries on 2026-12-30.** These pages now target queries 3, 4 and 6 directly:
- `/compare` targets "best free open source notch app" (query 3)
- `/features/teleprompter` targets "notch teleprompter under camera" (query 4)
- `/features/agent-alerts` targets "Claude Code notifications Mac notch". No competitor showed up for that query.

## 4. AI crawler access

Same as the last run. Googlebot, OAI-SearchBot, Claude-SearchBot, PerplexityBot and Applebot (search) are all allowed. GPTBot, ClaudeBot, Google-Extended, Applebot-Extended and CCBot (training) are all allowed.

## 5. Remaining items

| # | Change | Where | Effort | How we'd know it failed | Leading indicator |
|---|---|---|---|---|---|
| 1 | Submit the sitemap to Google Search Console and Bing Webmaster (+ IndexNow) | other sites | 15 min | Under 10 of 13 URLs indexed by 2026-12-15 | GSC "Pages → Indexed" count |
| 2 | Launch on other sites. Lead with **Claude Code / Codex alerts in the notch**, which no competitor offers and which suits Show HN and r/ClaudeAI as well as r/macapps. Add Product Hunt, AlternativeTo (as an alternative to NotchNook / Boring Notch) and a 60-second YouTube demo. | other sites | 1–2 days | Still 0/6 on 2026-12-30 | Referral visits; AlternativeTo listing indexed |
| 3 | README `## Privacy` still lists only transcription and routing. Add: "Spoken replies: the reply text is sent to OpenAI's `gpt-4o-mini-tts`; short replies are cached locally." | `README.md` | 2 min | The README and /privacy disagree | — |
| 4 | Link each feature/docs page's `WebPage` to the app with `"about": {"@id": "https://majoor.vercel.app/#software"}` | page schema | 15 min | Rich Results Test shows unlinked entities | — |
| 5 | Re-check the compare table every time NotchNook or Boring Notch ships a release, and update "Checked:" | `/compare*` | 10 min/month | A competitor fact goes stale and an AI answer repeats it | The "Checked:" date is less than 60 days old |

Order: do 1 now, since the content is ready. Do 2 once GSC shows the pages indexed. 3 to 5 are small cleanups.
