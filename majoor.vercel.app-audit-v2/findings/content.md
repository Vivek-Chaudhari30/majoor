# Content Quality / E-E-A-T (v2, 2026-12-01)

Score 74 (baseline 72). E-E-A-T 62 (Exp 66, Expertise 62, Authority 50, Trust 72). AI citation readiness 78.

Method: curl of 13 pages (raw/pages/), repo README/CLAUDE.md/project.yml, live lo.cafe/notchnook and Boring Notch GitHub README+API. content_quality.py and metadata_template.py not run; crawl-summary shows 0 duplicate/missing titles or descriptions. /features/notch-alerts is 404.

## What works
- Every page opens with a short-answer paragraph, tables and FAQs: highly citable
- Privacy page now accurate and specific (baseline contradiction resolved)
- Compare pages carry 'where they are better' sections, disclaimers, dated check stamps and source links
- Version, notarization and shelf-cap facts match repo (v1.6.0, CURRENT_PROJECT_VERSION 9, unnotarized)
- Docs pages describe exact hooks written and how to undo, strong experience signal
- No thin or duplicate-metadata pages across 13 URLs

## Fact contradictions
- [high] NotchNook has no Claude Code/Codex support; Majoor 'only one here' vs lo.cafe: NotchNook Pro approves Claude Code and Codex from the notch
- [high] NotchNook: no clipboard, notes, timers, camera mirror vs lo.cafe lists Clipboard History, notes, to-dos, timers, camera mirror
- [high] NotchNook $25 lifetime / ~$3 month, macOS 14+ vs lo.cafe: Pro $19 (BF) lifetime/$3 mo, Classic $15/$2, macOS 14.6+, Pro Apple silicon only
- [medium] First launch: right-click -> Open vs README: Open Anyway in Privacy & Security (right-click works on Sonoma only)
- [low] Apple Silicon & Intel universal vs Only CLAUDE.md asserts universal; no Intel test evidence

## Findings
### C1 [high] Competitor table is materially stale/wrong for NotchNook: it now ships Pro and Classic, and Pro lists Claude Code and Codex approvals
Evidence: lo.cafe/notchnook (fetched 2026-12-01): 'AI Agents: Approve Claude Code and Codex from the notch'; Pro has Pomodoro and to-dos; both tiers have camera mirror, clipboard history, notes, timers; join buttons for Meet, Zoom, Teams, Webex. Site marks NotchNook '-' for Claude Code/Codex, clipboard, notes, timers, camera mirror, and /compare says Majoor is 'the only one here' that shows agent status and allows/denies prompts. 'Checked: Dec 1, 2026' stamp makes the error worse.
Fix: Re-check every cell against lo.cafe/notchnook and fix: NotchNook has agent approvals, clipboard history, notes, timers, camera mirror. Delete 'only one here' on /compare and the 'Claude Code/Codex: -' row claims on /compare and /compare/notchnook. Reframe the differentiator honestly (free, MIT, usage meters, answer-from-notch details, teleprompter, Recording mode, voice) and name where NotchNook now matches.

### C2 [high] NotchNook price, platform and trial facts out of date or incomplete
Evidence: Site: '$25 lifetime (2 Macs) or ~$3/month, 48-hour trial', macOS '14 or later'. Official page: Pro $19 lifetime (Black Friday, to Nov 30) / $3 month, Pro Apple silicon only; Classic $15 lifetime / $2 month, runs on Intel; macOS 14.6 or later; 7-day refund; 2 Macs and 48 h trial confirmed. 'Maker: lo.cafe' is OK (lo-fi cafe, LLC).
Fix: Say 'NotchNook has Pro and Classic tiers; prices change, see lo.cafe', give current figures with the date, correct macOS to 14.6+, and note Pro is Apple silicon only. Prefer a range plus link over hard numbers that go stale.

### C3 [medium] Boring Notch claims mostly verified; two small gaps
Evidence: Verified via GitHub API/README on 2026-12-01: GPL-3.0, ~11,521 stars ('about 11.5k' OK), macOS 14 Sonoma+, shelf with AirDrop, calendar, mirror, HUD replacement, Homebrew cask bypasses the warning, no Apple Developer account (unnotarized, README confirms). README lists clipboard manager only as commented-out/extension and a 'macOS 15.6 or later' line appears elsewhere in README (contributor requirement, check context). Voice, teleprompter, timers marked '-' are not contradicted.
Fix: Keep, but add the exact README section cited and re-verify the macOS line; keep the star count dated ('about 11.5k as of Dec 2026').

### C4 [medium] Unverifiable claims and an uncited cost figure
Evidence: 'roughly $0.05-$0.15 a day at light use' (voice cost) has no basis shown; Alcove column is almost empty ('we haven't verified'); 'has been reviewed widely' / 'a company behind it' for NotchNook are assertions without a source.
Fix: Show the arithmetic for the voice cost (tokens/minutes x OpenAI list price, with date) or soften to 'a few cents per request'. Either verify Alcove from its site or drop the column. Cite or remove 'reviewed widely'.

### C5 [medium] Install guidance inconsistent with README on first launch
Evidence: Home step 2, /docs/install step 2 and compare pages say 'right-click -> Open'. README: on current macOS use System Settings -> Privacy & Security -> Open Anyway; right-click Open works only on macOS 14 Sonoma. Install page mentions Open Anyway only in troubleshooting. Notarization (not notarized, signed) is otherwise consistent across home, install, compare, FAQ and README.
Fix: Lead with Open Anyway for macOS 15+ and give right-click Open as the Sonoma path on home, install and compare pages.

### C6 [medium] Intel/universal claim is repeated on every page but never evidenced
Evidence: 'Apple Silicon & Intel', 'Release builds are universal' appears in sitewide CTA, home FAQ, install, features, notchnook compare. Only CLAUDE.md states the Release build is universal; baseline noted README tested on M2 only. Site 4.7 MB size is plausible for universal but untested claim on Intel.
Fix: Verify with `lipo -archs` on the released app and say 'universal binary, tested on Apple silicon; Intel reports welcome' unless an Intel test exists. Add the check to release.sh.

### C7 [medium] E-E-A-T: no author/about page, no first-hand evidence, claim-heavy comparisons
Evidence: Only attribution is footer 'Built by Vivek Chaudhari' (link) on every page; no bio, no dated testing notes, no benchmark/screenshot of own testing, no GitHub star/issue proof beyond a link. Comparison pages are written by the vendor of one party; the neutrality disclosure is good ('Majoor isn't affiliated', 'Where X is better').
Fix: Add a short /about (who, why built, contact, GitHub profile, how comparisons are tested and updated) and add Person sameAs. Add real screenshots/short clips and a 'tested on macOS X, Mac model Y' line to comparisons and the agent docs. Link a public corrections process (issue template).

### C8 [low] Thin/duplicate content: no thin pages, but heavy boilerplate and near-duplicate sections
Evidence: All 13 pages 548-1523 words (feature pages 800-1090, compare 770-880, privacy 548); no duplicate titles/descriptions in crawl; every page repeats an identical CTA/footer block (~80 words). Feature pages restate shelf caps (1 GB/100 items/1 day) and the voice-key note across home, features, compare x3, which is consistent but repetitive. /features/notch-alerts returns 404 (page not built; not in sitemap), so Notch Alerts has no dedicated page though it is a headline feature.
Fix: Keep boilerplate out of extracted body copy or reduce it. Vary compare-page FAQs. Build /features/notch-alerts (Bluetooth, charging, downloads, meetings) or leave no links to it.

### C9 [low] Changelog and versioning: consistent version, stale early entries
Evidence: v1.6.0 on every page matches project.yml MARKETING_VERSION 1.6.0 and gh release (2026-12-01). Changelog still describes 'Iconic orb', 'menu bar' state and a 520x480 window for v1.1-v1.2 (accurate historically, but conflicts with 'notch-only, no menu bar' unless dated). Five releases dated Nov 30-Dec 1 and every page 'Updated Dec 1, 2026' with no per-page change history.
Fix: Mark old entries 'since replaced'. Keep per-page dateModified honest (only when content changes).

### C10 [low] Privacy page is now consistent and strong; one residual wording check
Evidence: Baseline contradiction (Nothing leaves your Mac vs OpenAI voice) is fixed: privacy page states audio, transcript and reply go to OpenAI with user's key, caches TTS, local socket, update check to GitHub, Vercel logs. Claim 'file isn't kept on disk after the request' and 'OpenAI policy is not to train on API data by default' are unreferenced.
Fix: Link OpenAI's data-usage policy page and confirm the temp-WAV deletion in code; mention that Recents voice history is stored locally in voice-history.json (already listed).
