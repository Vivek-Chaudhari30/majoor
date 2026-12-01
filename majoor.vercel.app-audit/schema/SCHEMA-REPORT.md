# Schema report: majoor.vercel.app (re-run 2026-12-01)

## Detection (live homepage)
- JSON-LD: 1 block, a `@graph` of WebSite, Person, SoftwareApplication and FAQPage. It's in the server-rendered HTML.
- Microdata / RDFa: none (fine, JSON-LD is preferred).
- Canonical: `https://majoor.vercel.app` ✅ (new since the last run).

## Validation results
| Entity | Status | Notes |
|---|---|---|
| WebSite `#website` | ✅ | Absolute URLs; `publisher` and `about` resolve to nodes in the graph |
| Person `#person` | ✅ | |
| SoftwareApplication `#software` | ✅ | `softwareVersion` 1.6.0 and the `.dmg` downloadUrl both come from the GitHub release. `license: MIT` is now true (LICENSE committed). All screenshot URLs return 200. |
| FAQPage `#faq` | ⚠️ Info + one factual error | The answers match the visible FAQ. No Google rich result since May 7, 2026, so it does no harm but brings no SERP benefit. **The NotchNook answer says "NotchNook has a file shelf … which Majoor doesn't have," but the Shelf shipped in v1.6.0** (`Features/Shelf/`, a commit included in tag v1.6.0). |

## Recommendations
1. **High: fix the NotchNook answer** in `site/app/page.tsx:476`. That one string feeds both the visible FAQ and the JSON-LD, so a single edit fixes both. Check: the live page no longer contains "which Majoor doesn't have".
2. **Medium: add the Shelf to the SoftwareApplication `description`** (and to the features grid if it isn't there yet), so the entity matches v1.6.0.
3. **Info:** leave FAQPage as it is (removing it isn't needed). Don't add HowTo.
4. **Info:** no `aggregateRating` or `review`, so no star snippet. That's expected; don't make ratings up.

## Verify
- Rich Results Test → detects "Software App" (a warning about the missing rating is expected). Schema.org validator → 0 errors.
- Failure looks like this: `softwareVersion` is missing after a deploy (the GitHub API fetch failed at build or revalidate time).
- Leading indicator: Search Console → Enhancements → Software App item after a recrawl.
