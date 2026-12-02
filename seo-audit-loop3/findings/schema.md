# Schema audit loop 3 (live, 13 pages) - score 91/100
All 13 pages serve one valid JSON-LD block (Home: WebSite, Person, SoftwareApplication, FAQPage; subpages: BreadcrumbList + WebPage/CollectionPage/TechArticle/ItemList). No errors.
## vs loop 2
- Fixed: compare WebPage name; codeRepository removed.
- Still open: home WebPage node (optional), changelog ItemList GitHub dependency, FAQPage (info), no aggregateRating (by design).
- Regressed: none. New (minor): dateModified 2026-12-02 on feature/privacy pages; features hasPart items without @id.
## TO CONFIRM
datePublished 2026-12-01 / dateModified 2026-12-02 match build dates; fileSize "5MB"; no ratings invented.
## Fix
fixes/01-home-webpage.jsonld (optional home WebPage node; add to home @graph).
