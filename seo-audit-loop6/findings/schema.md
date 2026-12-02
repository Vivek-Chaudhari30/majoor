# Schema audit, loop 6 (live, 13 pages) - score 93/100

Detection: every page has exactly 1 JSON-LD block (@graph), valid JSON, @context https://schema.org, absolute URLs, ISO dates. No Microdata/RDFa.
Types: home = WebPage, WebSite, Person, SoftwareApplication, FAQPage; /features = CollectionPage; feature/compare pages = WebPage (+FAQPage on agent-alerts, notchnook, boring-notch); /compare, /changelog = ItemList; /docs/* = TechArticle; all subpages BreadcrumbList.

## /docs/install
TechArticle still accurate: dateModified 2026-12-02 (matches page.tsx), datePublished 2026-12-01, description matches the rewritten content, author/publisher/about @id references resolve. image = opengraph-image.png (HTTP 200): valid but generic; could point at /install/1-drag-to-applications.png (200, 1280x856), optional, minor.
HowTo markup: not worth it. Google retired HowTo rich results (Sept 2023); no SERP or reliable AI benefit. Keep TechArticle; the step screenshots with descriptive alt text on the page do the real work. No fix emitted.

## Findings
- Warning: Changelog ItemList depends on GitHub API at build time (unchanged).
- Info: FAQPage on 4 pages, no SERP feature since 2026-05-07; harmless, benefit unconfirmed. Loop5 recorded home only, so confirm the other 3 were not added expecting rich results.
- Info: fileSize "5MB" vs dmg 5,658,988 bytes: fine.

## TO CONFIRM
Editorial dates (build dates), aggregateRating/review (none, correctly absent).

## vs loop5 (94)
No regressions; -1 for FAQPage spread. No fixes needed, fixes/ left empty.
