# Schema report: majoor.vercel.app (re-run 3, 2026-12-01)

## Detection
| Page | Canonical | JSON-LD |
|---|---|---|
| `/` | ✅ | WebSite, Person, SoftwareApplication, FAQPage (@graph) |
| `/compare` | ✅ | BreadcrumbList |
| `/compare/notchnook` | ✅ | BreadcrumbList (3 levels) |
| `/compare/boring-notch` | ✅ | BreadcrumbList (3 levels) |
| `/changelog` | ✅ | BreadcrumbList, ItemList (10 releases → GitHub tags) |

Every block parses, has `@context`, and uses absolute URLs. No Microdata or RDFa.

## Since the last run
- ✅ The NotchNook FAQ answer is fixed: it now says Majoor has a file shelf with AirDrop. The AirDrop code is in `Features/Shelf/` and in tag v1.6.0.
- ✅ The SoftwareApplication description now mentions the file shelf and agent status.
- ✅ NotchNook price "$25 lifetime or ~$3/month, 48-hour trial, two Macs" matches lo.cafe/notchnook and recent press (checked 2026-12-01).

## Findings
| Priority | Finding |
|---|---|
| Medium | The `/compare` and `/changelog` pages are live, but locally they're **untracked**, and `page.tsx`, `layout.tsx`, `robots.ts`, `sitemap.ts` and `llms.txt` have uncommitted changes. Commit them, or the next git-triggered deploy could remove the pages and their schema. |
| Low | Compare pages: optionally add a `WebPage` node with `about: {"@id": "https://majoor.vercel.app/#software"}` to tie each page to the app entity. Don't add Review or AggregateRating: a self-written comparison isn't a review. |
| Low | The NotchNook price is a third-party fact that will change. Recheck it every quarter (homepage FAQ and `/compare`). |
| Info | Changelog `ItemList`: Google only shows carousels for a few types (course, movie, recipe, restaurant), so this brings no rich result. It's harmless; keep it. |
| Info | FAQPage: no Google rich result since May 2026. Keep it as is. |
| Info | No rating or review, so no star snippet. Expected. |

## Verify
- Rich Results Test on `/` → "Software App" detected (a warning about the missing rating is expected). Run it on `/compare/notchnook` → "Breadcrumbs" with 3 items.
- Failure signs: `softwareVersion` is missing after a deploy, or `/compare` returns 404 after the next push.
- Leading indicator: Search Console → Enhancements → Breadcrumbs shows 4 valid pages.
