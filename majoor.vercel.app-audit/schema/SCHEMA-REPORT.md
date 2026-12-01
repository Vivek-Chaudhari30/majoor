# Schema report: majoor.vercel.app (2026-11-30)

## Detection (live homepage)
- JSON-LD: 0 blocks. Microdata: none. RDFa: none.
- Open Graph and Twitter cards are present and complete (title, description, 1024×1024 image).
- No `<link rel="canonical">` (Technical, not schema, but pairs with `@id`s below).

The earlier audit's fixes (`fixes/01`, `fixes/02`) were never shipped.

## Validation results
| Schema | Type | Status | Issues |
|---|---|---|---|
| (none live) | n/a | ❌ | No structured data on the page |
| fixes/02-software-schema.jsonld | SoftwareApplication | ⚠️ | Claims `license: MIT`, but the repo has no LICENSE file and GitHub reports no license. Removed in the new file. `availability: InStock` is a physical-goods value, so it's dropped. |
| schema/generated-schema.json | WebSite + Person + SoftwareApplication (@graph) | ✅ | Valid JSON. Absolute URLs. Every fact checked against the repo and the live site. |

## Recommendations
1. **High: ship `schema/generated-schema.json`** in `site/app/page.tsx` as one `<script type="application/ld+json">` that is rendered on the server. Add `softwareVersion` from `release.tag_name` (minus the leading `v`) when the GitHub fetch succeeds. The live site shows v1.5.1. Leave it out when the fetch fails, because the current fallback is the string `"latest"`.
2. **Medium: add a canonical URL**: `alternates: { canonical: "/" }` in `layout.tsx` metadata (`metadataBase` is already set).
3. **Info: rich-result eligibility.** Google's software-app rich result needs `aggregateRating` or `review`, and Majoor has neither. Don't invent them. For now this markup adds entity clarity (the app, its author and the GitHub repo), not a star snippet.
4. Don't add FAQPage (no Google rich result since May 2026) or HowTo (deprecated). The "Up and running in a minute" steps don't need markup.

## How to tell it worked / failed
- Rich Results Test on the live URL detects "Software App". It will warn about missing rating/review; that's expected. Schema.org validator: 0 errors.
- Failure looks like this: the test finds nothing (the script isn't in the server HTML), or `softwareVersion` shows "latest".
- Leading indicator: Search Console → Enhancements shows a Software App item within about 2 weeks of a recrawl.

## TO CONFIRM (left out on purpose)
- **License**: add `"license": "<url>"` only after a LICENSE file is committed. The site says "open source" but the repo has no license.
- Ratings, reviews, download counts: none exist.
- A square logo URL for the Person/app (`/icon.svg` exists, but Google prefers a raster logo, 112px or larger).
