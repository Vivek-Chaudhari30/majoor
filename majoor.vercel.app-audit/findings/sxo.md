# SXO Findings: majoor.vercel.app

**SXO Gap Score: 48/100** (Page type 10/15, Depth 7/15, UX 10/15, Schema 0/15, Media 7/15, Authority 7/15, Freshness 7/10)

**Mismatch: MEDIUM.** SERPs for 'mac notch app' / 'dynamic island for mac' are mixed (App Store listings, GitHub repos, news reviews, Product Hunt); 'free NotchNook alternative' is comparison/directory-led (AlternativeTo, Product Hunt, App Store). A product landing page is a valid but under-served type; it lacks comparison and head-term wording.

## SERP Features & Question Signals
| Feature | Observed |
|---|---|
| AI Overview | Not observable via WebSearch |
| Featured snippet | Not observable |
| PAA | Question-mining fallback (live Google PAA box hidden in WebSearch): free NotchNook alternative? open-source Dynamic Island for Mac? works without a notch? macOS version? |
| Video/Image | Not observable; Product Hunt/App Store screenshots dominate |
| Discussions | Product Hunt |
| Local | None |

Competitors seen: NotchNook (paid, $25), Boring Notch, Atoll, DynamicNotch, Droppy, Alcove, NotchNest.

## User stories
1. Awareness: As a MacBook owner I want an iPhone-style Dynamic Island (signal: TechRadar/T3 coverage).
2. Consideration: As a NotchNook-shopper I want a free alternative with feature parity (signal: AlternativeTo results).
3. Consideration: As a privacy user I want open source and clear permissions (signal: GitHub/Boring Notch results).
4. Decision: As a developer I want Claude Code alerts in the notch (unique; not on page).

## Personas (of 100)
MacBook owner 68; Developer 52; Privacy/OSS 55; NotchNook comparer 38. Weakest first: comparer, developer, privacy.

## Findings
### [HIGH] No FAQ/comparison content: SERPs for alternative queries are comparison/listicle-led
Queries like 'free NotchNook alternative' return AlternativeTo, Product Hunt, App Store and listicles. The page has no comparison table, FAQ, or NotchNook/Boring Notch/Atoll mention, so it cannot capture comparison intent.
- Recommendation: Add a 'Majoor vs NotchNook / Boring Notch / Atoll' table section (price, open source, voice, teleprompter) and a 6-8 question FAQ. Submit to AlternativeTo and Product Hunt.
- Effort: M | Surface: site/homepage | Verify: Page contains 'NotchNook' and a comparison table plus FAQ; AlternativeTo listing exists

### [MEDIUM] Page-type mismatch (MEDIUM): product landing page vs mixed SERP of App Store pages, GitHub repos, news and reviews
SERP for 'mac notch app / dynamic island for mac' is mixed: App Store listings (about 4), GitHub (DynamicNotch), news/reviews (TechRadar, MacStories, iMore, T3), Product Hunt. A landing page fits the product-page share but there is no head-term wording; title says 'super notch' not 'Dynamic Island for Mac'.
- Recommendation: Reword title/H1/meta to include 'Dynamic Island for Mac' and 'notch app', e.g. 'Majoor: free open-source notch app (Dynamic Island) for Mac'. Add a short intro sentence naming the terms.
- Effort: S | Surface: site/layout metadata | Verify: Title and H1/intro contain 'notch app' and 'Dynamic Island'

### [HIGH] No structured data
Zero JSON-LD found. No SoftwareApplication schema, so no rich result eligibility for price/OS/rating.
- Recommendation: Add SoftwareApplication JSON-LD (operatingSystem macOS 14+, offers price 0, downloadUrl, license MIT, softwareVersion) plus FAQPage after adding FAQ.
- Effort: S | Surface: site/layout | Verify: Rich Results Test validates SoftwareApplication

### [MEDIUM] Missing canonical, Open Graph and Twitter tags
Parser found no canonical and no og tags; weak social/link previews and duplicate-URL risk.
- Recommendation: Add canonical, og:title/description/image (1200x630), twitter:card in Next metadata.
- Effort: S | Surface: site/layout metadata | Verify: View-source shows canonical and og:image

### [HIGH] Trust gap: notarization, unsigned-style install friction and permissions rationale
Install step says 'signed but not notarized yet' with right-click Open. Accessibility and Microphone are named but not explained (why Accessibility, what is never recorded). This is a top abandonment point for privacy-minded users.
- Recommendation: Add a 'Permissions and privacy' section: why each permission, what leaves the Mac (only audio to OpenAI when you hold the key), screenshot of the Gatekeeper prompt. Notarize the build and drop the caveat.
- Effort: M | Surface: site/homepage + release | Verify: Page has permissions section; spctl assess accepts the DMG

### [MEDIUM] Open-source proof is thin and above-the-fold lacks requirements
'MIT licensed' appears only in feature card/footer; GitHub link is nav text. Requirements (macOS 14+, Apple Silicon & Intel, 3.4 MB) appear only at page bottom. No stars count, license badge, changelog or privacy statement link.
- Recommendation: Move 'Free - Open source (MIT) - macOS 14+ - 3.4 MB' under hero CTA; add GitHub stars badge and link to LICENSE and release notes.
- Effort: S | Surface: site/hero | Verify: Hero shows requirements and GitHub badge

### [MEDIUM] Hero lacks a real product image/video; screenshots lazy-loaded below fold and thin alt coverage
Only 3 content screenshots (home, stats, pill), all loading=lazy; no demo video or GIF; two decorative images have empty alt. Competitors show video/App Store screenshots. Interactive demo is JS-only, invisible in no-JS render.
- Recommendation: Add short autoplay muted demo video/poster in hero, eager-load first screenshot, add alt text to icon images, add a Claude Code agent-alerts screenshot.
- Effort: M | Surface: site/hero | Verify: LCP image eager; hero has video; alts non-empty

### [MEDIUM] Claude Code / Codex agent alerts feature not mentioned on page
The app ships Agent Alerts (Done / Needs you), a differentiator for developers, but the page copy has no mention, so developer-persona queries ('claude code notification mac') cannot match.
- Recommendation: Add a feature card and short section 'Know when Claude Code or Codex needs you' with screenshot and the hook-install transparency note (merges, backup).
- Effort: M | Surface: site/homepage | Verify: Page contains 'Claude Code' section and image

### [LOW] Voice cost/OpenAI dependency clarity
'Uses your own OpenAI key, $0.05-$0.15/day' is good but sits low on page; 'Free' badge may mislead and 'Nothing leaves your Mac' conflicts with cloud voice.
- Recommendation: Reconcile claim: 'Everything local except voice requests sent to OpenAI'. Mention voice is optional near hero.
- Effort: S | Surface: site/copy | Verify: Claim reworded; voice marked optional

### [MEDIUM] Thin single-page content and no internal pages for long-tail queries
About 493 words, no internal links, one URL targeting all queries (notch music player, teleprompter, clipboard, keep awake).
- Recommendation: Create 2-3 pages: /notch-music-player-mac, /mac-teleprompter-notch, /notchnook-alternative with unique copy; add sitemap entries.
- Effort: L | Surface: site/new pages | Verify: Pages indexed in Search Console

### [LOW] Freshness signals weak
Version v1.5.1 visible but no dated changelog or 'updated' signal.
- Recommendation: Link release notes and show release date next to version.
- Effort: S | Surface: site/nav | Verify: Release date visible

## Limitations
No live Google SERP/PAA/AI Overview access (WebSearch only); no traffic or CTR data; personas heuristic; rendered from cached HTML only.
