# Schema audit loop 2 (live HTML of all 13 sitemap URLs), score 88/100

All 13 pages serve exactly one valid JSON-LD block, @context https://schema.org, no Microdata/RDFa, all JSON parses.
- Home: @graph WebSite, Person, SoftwareApplication (rich, offers 0 USD, 4 screenshots, downloadUrl 200), FAQPage (11 Q, Info only).
- 12 subpages: BreadcrumbList + WebPage / CollectionPage (/features) / TechArticle (2 docs) / ItemList+WebPage (/changelog). All have isPartOf, inLanguage, image.
- Image URLs (screens/home, stats, prompter, pill, opengraph-image) and the DMG return 200.

## Loop 1 comparison
Fixed: compare WebPage nodes; TechArticle datePublished/image/publisher; isPartOf; Person @id links; image URLs verified.
Still open: changelog ItemList depends on GitHub API (live OK); no aggregateRating (by design); FAQPage info.
Regressed: none.
New (minor): /compare WebPage name is "Compare"; compare pages lack `about`; `codeRepository` is not a SoftwareApplication property.

## TO CONFIRM
- datePublished 2026-12-01 (matches build date; confirm real first-publish date).
- aggregateRating / review: none exist, none added.

Fix: fixes/01-compare-webpage-about.jsonld
