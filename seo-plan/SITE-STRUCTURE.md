# Site Structure

Template: SaaS, trimmed for a free app (no /pricing, /customers, /solutions by industry). Target 25–30 indexable URLs at 12 months, every one with unique intent.

```
/                                   Home: category + brand (notch app for Mac, free, open source)
├── /features                       Hub: all features, one section each, links to spokes
│   ├── /features/agent-alerts      Claude Code & Codex alerts in the notch   ← wedge
│   ├── /features/teleprompter      Notch teleprompter                         ← wedge
│   ├── /features/file-shelf        Drop files/links/text on the notch, AirDrop, Quick Look, auto-expiry
│   ├── /features/notch-alerts      AirPods, charging, downloads, meetings (publish with its release)
│   ├── /features/voice             Hold ⌃⌥ voice assistant (and its privacy)
│   ├── /features/now-playing       Music controls in the notch
│   └── /features/timer-notes       Timer, notes, keep awake, next meeting (one page; each too thin alone)
├── /compare                        Hub: Majoor vs notch apps table
│   ├── /compare/notchnook          "NotchNook alternative" / Majoor vs NotchNook
│   ├── /compare/boring-notch       Majoor vs Boring Notch
│   └── /compare/alcove             (Phase 3)
├── /docs                           Hub
│   ├── /docs/install               Download, Gatekeeper, permissions (Mic, Accessibility)
│   ├── /docs/claude-code-setup     Connect, what it writes to ~/.claude/settings.json, how to undo
│   ├── /docs/codex-setup           ~/.codex/hooks.json
│   ├── /docs/agent-usage-meter     Claude Code / Codex usage limits in the notch (opt-in statusline)
│   ├── /docs/openai-key            Key setup, cost (~$0.05–0.15/day), what is sent
│   └── /docs/troubleshooting       Hotkey not working (re-grant Accessibility), etc.
├── /guides                         Top-of-funnel how-tos (see CONTENT-CALENDAR.md)
├── /changelog                      One entry per release (from GitHub releases)
├── /privacy                        What stays local, what goes to OpenAI
└── /about                          Maintainer, why Majoor, license
```

## URL rules
- Lowercase, hyphens, no trailing slash (Next default), no dates in guide URLs.
- One primary keyword per URL. The home page owns "notch app for mac"; feature pages must not target it.
- `/features/*` and `/compare/*` get `BreadcrumbList`.

## Internal linking
- Home → every `/features/*` spoke + `/compare` + `/docs/install` (download CTA everywhere).
- Every feature page → its `/docs/*` setup page + `/compare` + download.
- Every guide → 1 feature page (contextual anchor, e.g. "get an alert when Claude Code finishes") + download.
- Compare pages → the feature pages that justify each "Majoor ✓" row.
- Footer: Features, Compare, Docs, Changelog, Privacy, GitHub.
- Anchors use descriptive text, never "click here".

## Sitemap (`site/app/sitemap.ts`)
- All indexable URLs above, `lastModified` from content/git date. No `priority`/`changefreq` (Google ignores them).
- Quality gate: no page enters the sitemap until it has ≥ 500 unique words (features/compare) or a full setup flow (docs). Location pages: not applicable.
- Reference sitemap in `robots.ts`. Submit in GSC and Bing Webmaster.

## Per-page schema
| Page | JSON-LD |
|---|---|
| `/` | SoftwareApplication, WebSite, Person (maintainer) |
| `/features/*` | SoftwareApplication (reference by `@id`), BreadcrumbList |
| `/compare/*` | BreadcrumbList (comparison table in plain HTML `<table>`) |
| `/docs/*`, `/guides/*` | TechArticle (author, dateModified), BreadcrumbList |
| `/changelog` | BlogPosting per entry or a plain page |
| `/about` | AboutPage + Person |
