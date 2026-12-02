# Schema audit: majoor.vercel.app (13 pages)

Score: 78/100. Schema is JSON-LD only, https context, absolute URLs, ISO dates, `<` escaped. No parse errors found.

## Detected
- Home: @graph WebSite, Person, SoftwareApplication, FAQPage (all @id-linked)
- All 12 subpages: BreadcrumbList (valid, absolute URLs) in a @graph
- /changelog: + ItemList of GitHub releases; /features: + CollectionPage; features/{voice,file-shelf,agent-alerts,teleprompter}, /privacy: + WebPage; docs/install, docs/claude-code-setup: + TechArticle
- /compare, /compare/boring-notch, /compare/notchnook: BreadcrumbList only

## Validation
- SoftwareApplication: PASS for required (name, offers). Google software-app rich result also needs aggregateRating or review: absent, correctly NOT invented (no rich result eligibility; still useful for entity understanding).
- WebSite: PASS. Optional: no SearchAction (correct, no site search).
- Person: PASS (thin).
- BreadcrumbList: PASS on 12 pages. Home has none (fine).
- FAQPage: Info only. Google retired FAQ rich results for all sites on 2026-05-07; no SERP benefit, AI/GEO benefit unconfirmed. Harmless, do not expand; optional to remove.
- TechArticle (2 docs): WARN no datePublished (only dateModified), no image, no publisher, no mainEntityOfPage.
- WebPage nodes (feature pages, privacy): WARN missing isPartOf, inLanguage, name on some; minor.
- ItemList (changelog): items use `url` on ListItem, valid. Only emitted when the GitHub API call succeeds (revalidate 3600): if rate-limited the schema silently vanishes. Info.
- SoftwareApplication: fileSize "NMB" and softwareVersion/datePublished are dynamic from GitHub; "datePublished" is valid. `releaseNotes` URL OK. image/screenshot depend on /screens/*.png existing (verify 200).
- license: MIT confirmed by /LICENSE.

## Missing opportunities
1. WebPage schema on /compare, /compare/boring-notch, /compare/notchnook (fix 01).
2. Link Person -> software and docs author/publisher via @id (fixes 02, 03).
3. Cross-page references: sub-page nodes reference `#software` and `#website` by @id but those nodes only exist on the home page; fine for Google but add `isPartOf` for the entity graph.
4. No Organization: not needed for a solo OSS project; Person publisher is accurate.
5. Not recommended: HowTo (deprecated), new FAQPage, Review/AggregateRating (no verified data), VideoObject (no video confirmed).

## TO CONFIRM
- datePublished for the two docs pages (first-publish date unknown)
- Any aggregateRating/review (none exists; do not add)
- Exact page title for the notchnook WebPage (copy from page metadata)
- Existence of /screens/*.png and opengraph-image.png at the cited URLs

## Fixes (output_dir/fixes)
01-compare-webpage-schema.jsonld (boring-notch; clone for notchnook/compare index), 02-person-schema.jsonld, 03-techarticle-additions.jsonld (install; clone for claude-code-setup)

Browser sandbox: no rendering done; raw crawl reused.
