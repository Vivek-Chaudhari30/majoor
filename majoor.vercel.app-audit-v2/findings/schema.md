# Schema audit: majoor.vercel.app (2026-12-01)

Score: 88/100 (baseline 2026-11-30: 5, no JSON-LD).

## Detection
All 13 crawled pages have one JSON-LD block, all valid JSON, @context https://schema.org, @graph.
- Home: WebSite, Person, SoftwareApplication, FAQPage (@ids #website, #person, #software, #faq)
- /changelog: BreadcrumbList + ItemList (10 releases)
- /features: BreadcrumbList + CollectionPage; feature pages: BreadcrumbList + WebPage
- /docs/*: BreadcrumbList + TechArticle
- /compare, /compare/*: BreadcrumbList only
- /privacy: BreadcrumbList + WebPage

## Validation
- SoftwareApplication: softwareVersion 1.6.0 = latest release v1.6.0 (gh api, published 2026-12-01). DMG downloadUrl returns 200, size 4.9 MB vs "5MB". Offer 0 USD matches "free". Screenshots/images 200. Pass.
- BreadcrumbList on all 12 subpages: pass.
- @id consistency: pass, but #software/#website/#person defined only on home (SCH-01).
- Schema matches visible content (features, FAQ, version text): pass.

## Findings
See schema.json (SCH-01..08). No critical or high issues. Main gaps: cross-page @id only resolvable on home, static version/dates that may drift, no real ratings (do not fabricate), compare pages lack a WebPage node. FAQPage is Info only: no Google SERP benefit since 2026-05-07; leave as is.

## TO CONFIRM
aggregateRating/reviews; extra Person sameAs profiles.

## Fixes
No .jsonld fix files: nothing broken enough to require a patch.
