# Content / On-Page findings (loop 3)

Scores: Content Quality 86, On-Page SEO 93 (unchanged from loop 2).
content_quality.py (homepage): overall 86, filler 0, AI-pattern 0, density 0.514, repetition 14, no flags.
metadata_template.py: 13 pages, 0 templated, no shared CTA, site_risk none.
E-E-A-T: Experience 80, Expertise 82, Authoritativeness 55, Trust 89. AI citation readiness 86.
Fact contradictions: none.

## Spotify card removal
- public/llms.txt: only "controls for Spotify and Apple Music" (accurate); no card reference.
- NEW (low): site/app/privacy/page.tsx lines 91-92 still say "The Spotify player under the demo loads only when you click it". The separate player is gone; the hidden player (spotify-player.tsx) loads on first play press in the demo. Reword.
- Other mentions (page.tsx, features, voice, compare, install) are about supported apps, fine.

## vs loop 2
Fixed: FAQ/JSON-LD say "by default". Still open: no About/maintainer block, Alcove "Paid" unsourced, no pages for clipboard/alerts/stats, uniform lastmod, decorative-icon alt. Regressed: none.
No CSV needed.
