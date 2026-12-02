# Schema audit loop 5 (live, 13 pages)
Score 94/100. Same as loop 4; no regressions.
- Home: WebPage, WebSite, Person, SoftwareApplication, FAQPage (info: no SERP feature since 2026-05-07).
- 12 subpages: BreadcrumbList + CollectionPage/WebPage/TechArticle; ItemList on /compare and /changelog.
- All: 1 valid JSON-LD block, https://schema.org context, no http:// URLs.
- Warning: changelog ItemList depends on GitHub API at build time.
TO CONFIRM: article dates are build dates; aggregateRating/review (not invented); dmg fileSize.
Fixes: none.
