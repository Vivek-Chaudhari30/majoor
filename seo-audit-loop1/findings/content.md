# Content and On-Page findings: majoor.vercel.app
Scores: Content Quality 82/100, On-Page SEO 88/100. AI citation readiness 85.
E-E-A-T: Experience 78, Expertise 80, Authoritativeness 55, Trust 88.
content_quality.py (homepage): overall 87, filler 0, AI patterns 0, density 0.551, repetition 14 (other pages not cached as text).
metadata_template.py: 13 pages, 0 templated, no shared CTA phrases, site_risk none.
Fact consistency: no contradictions (1 GB/100 items/1 day, $0.05-0.15/day, 30 clips, macOS 14+, themes, voices, v1.6.0 match source and llms.txt). Gaps: dictation only in llms.txt; Control+Option hard-coded in voice title; Alcove unverified.

Findings (title | severity | file): see content.json for evidence and recommendations.
1. Dictation (Ctrl+Option+Shift) undocumented on site pages | medium | site/app/features/voice/page.tsx, features/page.tsx, page.tsx
2. No About/author E-E-A-T surface beyond homepage Person schema | medium | site/app/components.tsx, compare pages
3. Competitor claims (Alcove, NotchNook pricing) unsourced/undated | medium | site/app/compare/page.tsx, compare/notchnook/page.tsx
4. Voice title/description treat Ctrl+Option as fixed | low | site/app/features/voice/page.tsx
5. Feature coverage gaps (clipboard, notes/timers, alerts pages) | low | site/app/features/page.tsx
6. Image alt missing (home 1, others 2) | low | site/app/page.tsx
7. Identical lastmod on all routes | info | site/app/site.ts
8. Short titles on changelog/privacy | info | CSV
