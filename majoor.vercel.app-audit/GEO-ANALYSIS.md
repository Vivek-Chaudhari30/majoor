# GEO Analysis: majoor.vercel.app (re-check)

Date: 2026-12-01 · Previous run: 2026-11-30 (40/100) · Off-site recheck: **2026-12-30**

## 1. GEO Readiness Score: 61/100 (up from 40)

This is a weighted checklist score from this skill. It does not predict how often the site will be cited.

| Category | Weight | Before | Now | What changed |
|---|---|---|---|---|
| Citability | 25% | 40 | 60 | Added a 5-question FAQ with self-contained answers. Fixed the false "Nothing leaves your Mac". Still missing: a "Majoor is…" sentence near the top. Two answers are now out of date (see §7). |
| Structure | 20% | 50 | 70 | Question-style H3s in the FAQ. The other headings are still slogans. |
| Multi-modal | 15% | 55 | 60 | All 5 images now have alt text. Still no video. |
| Authority & brand | 20% | 15 | 30 | MIT LICENSE added, GitHub description fixed, 18 topics, Person + SoftwareApplication schema linking the site, repo and author. Still no mentions on other sites (4 stars). |
| Technical | 20% | 45 | 85 | robots.txt, sitemap.xml, canonical, JSON-LD graph and llms.txt are all live. Page is still server-rendered. |

## 2. Platform readiness (qualitative, not measured)

Nothing on the page blocks Google AIO/AI Mode, ChatGPT Search, Perplexity or Claude anymore. What's left is mostly **indexing and mentions on other sites**, not page work.

## 3. Search & Entity Grounding Check (WebSearch Proxy)

Not re-run. The fixes went live a few hours ago, so the indexes can't have picked them up yet. The 2026-11-30 baseline stands: **0/6** queries surfaced Majoor (details in the previous report, in git history). **Rerun the same 6 queries on 2026-12-30.**

## 4. AI crawler access (live robots.txt)

| Crawler | Governs | Status |
|---|---|---|
| Googlebot | Google Search, AI Overviews, AI Mode | Allowed (`*`) |
| OAI-SearchBot | Citations in ChatGPT Search | Allowed (named) |
| Claude-SearchBot | Citations in Claude search | Allowed (named) |
| PerplexityBot | Perplexity search | Allowed (named) |
| Applebot | Siri, Spotlight, Safari | Allowed (`*`) |
| GPTBot / ClaudeBot | Training only | Allowed (named) |
| Google-Extended | Gemini/Vertex training and grounding (not Search) | Allowed (named) |
| Applebot-Extended | Apple Intelligence training only | Allowed (named) |
| CCBot | Common Crawl training | Allowed (`*`) |

The robots.txt also has a `Host:` line. Only Yandex reads it and it does nothing harmful, so you can drop it.

## 5. llms.txt

Present and well-formed. Google ignores it, so it isn't scored. It has one stale line (see §7).

## 6. Off-site entity consistency

| Surface | Now |
|---|---|
| GitHub description | Fixed: "Free, open-source notch app for macOS…". It mentions **file shelf** and **Claude Code / Codex agent status**. |
| GitHub license / topics | MIT ✓ · 18 topics ✓ |
| Releases | v1.6.0 "File shelf & instant agent approvals" (latest). The schema `downloadUrl` returns 200 ✓ |
| Site vs repo | ✗ **The site doesn't mention the file shelf or the agents tab.** The repo leads with them. AI answers built from the site will say Majoor has no shelf. |
| Product Hunt / Reddit / HN / AlternativeTo / YouTube | Still none. This is now the biggest gap. |

## 7. Accuracy problems (fix first)

1. **The FAQ contradicts v1.6.0.** `site/app/page.tsx:476` says "NotchNook has a file shelf for dragging files into the notch, **which Majoor doesn't have**." v1.6.0 ships a file shelf. This line is in the visible FAQ and in the FAQPage JSON-LD, which are the exact passages AI answers quote.
   Suggested: "NotchNook is a paid app. Majoor is free and open source, has a file shelf too, and adds an under-camera teleprompter, a recording mode that hides from screen shares, live system stats, push-to-talk voice and live Claude Code / Codex agent status."
2. **The voice/privacy answers are behind the app.** The app now uses `gpt-4o-mini-transcribe` + `gpt-4o-mini` + **`gpt-4o-mini-tts`**, so the spoken reply text also goes to OpenAI. Three places still say "Whisper + gpt-4o-mini":
   - `site/app/page.tsx:468`
   - `site/public/llms.txt:16`
   - README `## Privacy`, which covers only transcription and routing
   "Only voice requests are sent to OpenAI" is still true in spirit, but name all three models and mention the reply text.

## 8. Server-side rendering

Passes. The FAQ and JSON-LD are in the raw HTML.

## 9. Top 5 remaining changes

| # | Change | Where | Effort | How we'd know it failed | Leading indicator |
|---|---|---|---|---|---|
| 1 | Fix the stale shelf FAQ answer (§7.1) | `site/app/page.tsx:476` | 5 min | An AI answer says "Majoor has no file shelf" | Ask an assistant "does Majoor have a file shelf?" after reindexing |
| 2 | Add **File shelf** and **Agents (Claude Code / Codex)** feature cards | `site/app/page.tsx` | 30 min | The site and repo still describe different products | The site text mentions shelf/agents |
| 3 | Update the voice model / TTS wording (§7.2) | page.tsx, llms.txt, README | 10 min | The privacy answer still names only Whisper | — |
| 4 | Submit to Google Search Console + Bing (IndexNow) | other sites | 15 min | `site:majoor.vercel.app` is still empty on 2026-12-15 | GSC shows the page indexed |
| 5 | Launch on other sites: Show HN, r/macapps, Product Hunt, AlternativeTo (alternative to NotchNook / boring.notch / Notchie), 60-second YouTube demo. Lead with "free + agents tab", which sets it apart from sideOS/Sayonic. | other sites | 1–2 days | Still 0/6 on 2026-12-30 | Referral visits, AlternativeTo page indexed |

Order: do 1 to 3 before 4, so the first crawl sees accurate copy. Do 4 before 5.

## 10. Schema notes

- The `@graph` (WebSite, Person, SoftwareApplication, FAQPage) parses fine. `softwareVersion` comes from the latest release, which is good.
- FAQPage is informational only: Google retired FAQ rich results on 2026-05-07. Keep it, but fix answer 5 there too (it's generated from the same data).
- Optional: add `fileSize` and `datePublished`/`dateModified` from the release.

## 11. Copy suggestions

1. Put a definition right under the H1: "Majoor is a free, open-source notch app for macOS 14+: now playing, a file shelf, clipboard history, notes, timers, a teleprompter, live coding-agent status, and push-to-talk voice on ⌃⌥."
2. Add a sixth FAQ: "Can Majoor show my Claude Code or Codex sessions?" This is a unique feature and no competitor ranks for it.
3. Show the release date next to `v1.6.0`.
