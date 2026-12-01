# Schema audit: majoor.vercel.app (2026-12-01)

Score: 84/100

13 pages crawled, 13 have valid JSON-LD (0 parse errors). Single consistent @id graph (#website, #person, #software), HTTPS context, absolute URLs, ISO dates, facts match visible content and GitHub release v1.6.0. Remaining gaps are graph-linking polish, not errors.

## Detected (all JSON-LD, no Microdata/RDFa)
- /: WebSite, Person, SoftwareApplication, FAQPage (@graph)
- /changelog: BreadcrumbList, ItemList
- /compare, /compare/*: BreadcrumbList only
- /docs/*: BreadcrumbList, TechArticle
- /features: BreadcrumbList, CollectionPage; /features/*: BreadcrumbList, WebPage
- /privacy: BreadcrumbList, WebPage

## What works
- Valid JSON-LD on all 13 sitemap URLs, https://schema.org context, no deprecated types (no HowTo)
- Rich SoftwareApplication: offers price 0 USD, license MIT, version 1.6.0, downloadUrl, screenshot x4, featureList, operatingSystem; matches visible page and release
- Consistent @id references (website.publisher/about, article.about -> #software, #person)
- BreadcrumbList on every non-home page, positions and absolute URLs correct, labels match visible
- TechArticle on both docs pages; CollectionPage and WebPage with dateModified elsewhere
- Changelog ItemList of 10 releases matches visible list; no invented ratings or reviews

## Findings
- [Low] Compare pages have only BreadcrumbList, no WebPage/about node: /compare, /compare/notchnook and /compare/boring-notch emit a bare BreadcrumbList. They are not tied to the #website/#software graph and there is no page entity. Fix: Add WebPage (CollectionPage for /compare) with isPartOf, about, breadcrumb @id link, mentions (name only for competitors). See fixes 01-03.
- [Low] BreadcrumbList nodes have no @id and are not linked from the page node: Feature, docs and privacy pages have both BreadcrumbList and WebPage/TechArticle, but the breadcrumb is not referenced via `breadcrumb`, so the graph is disconnected. Fix: Give each BreadcrumbList an @id (page#breadcrumb) and add `breadcrumb` to the page node. Pattern in fix 04, apply to file-shelf, teleprompter, voice, privacy, docs.
- [Low] /features hub lists children as anonymous WebPage objects: CollectionPage hasPart/mainEntity items duplicate url and name without @id, though child pages define #webpage ids. Fix: Reference children by @id (fix 05).
- [Info] Homepage has no WebPage node: Homepage graph is WebSite + Person + SoftwareApplication + FAQPage; no WebPage with primaryImageOfPage. Fix: Optional WebPage node (fix 06).
- [Low] TechArticle lacks datePublished, image and publisher: Docs TechArticles have headline, author, dateModified, about but no datePublished (recommended), image or publisher. dateModified 2026-12-01 matches visible 'Updated' stamps. Fix: Add datePublished only once the real first-publish date is confirmed (TO CONFIRM); add publisher {@id #person} and image (e.g. /screens/home.png).
- [Low] SoftwareApplication.datePublished = latest release date: datePublished 2026-12-01 equals the v1.6.0 release date (verified: GitHub published 2026-12-01T06:59Z), but the app existed since v1.0.0, so this understates initial publication. Also downloadUrl/installUrl and fileSize are hard-pinned to v1.6.0 (dmg is 4,935,447 bytes, about 4.7 MiB; '5MB' is acceptable rounding). Fix: Confirm v1.0.0 release date and use it for datePublished, or drop it in favour of dateModified. Keep downloadUrl generated from site.ts at release time.
- [Info] Existing FAQPage on homepage: 9-question FAQPage matches visible FAQ content. Google retired FAQ rich results on May 7 2026, so no SERP benefit; AI/GEO benefit is unconfirmed. No action needed. Fix: Leave as is; do not add FAQPage elsewhere.
- [Info] SoftwareApplication has no aggregateRating or review (correct): Google's software app rich result needs rating/review data. None is published and none exists to verify, so correctly omitted. Do not add ratings without real, visible user reviews. Fix: Do not invent ratings. If real reviews are collected later, add them visibly first.

## TO CONFIRM
- First-publish date of the app/docs (v1.0.0 release date) for datePublished
- Competitor URLs (NotchNook, Boring Notch) for mentions.url/sameAs
- Any author image or social profiles beyond GitHub for Person

## Fixes
See fixes/*.jsonld (verified-facts-only).
