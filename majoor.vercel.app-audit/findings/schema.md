# Schema audit: majoor.vercel.app

Score: 5/100. Detected: 0 JSON-LD, 0 Microdata, 0 RDFa (homepage.html).

## Findings
- High: No structured data. Add SoftwareApplication (fixes/02-software-schema.jsonld).
- Medium: No WebSite/Person entity (fixes/01-organization-schema.jsonld).
- Low: Do not add FAQPage (no Google SERP benefit since May 2026) or HowTo (deprecated).
- Note: SoftwareApplication rich results need aggregateRating or review; none exist, so none are emitted. Rich snippet eligibility is therefore limited; value is entity clarity.

## TO CONFIRM (omitted from fixes)
- softwareVersion: project.yml says 1.5.0 but README names v1.4.0 as latest release. Add the version once the released tag is confirmed (page fetches it dynamically from the GitHub API, so could be injected).
- aggregateRating / reviews / download counts: none exist.
- Logo/image URL for Organization/app (screenshot/image absolute URL).
- Direct .dmg downloadUrl (only releases/latest is verifiable).

## Next.js App Router
In site/app/page.tsx, inside the returned JSX:
<script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(data).replace(/</g, "\\u003c") }} />
Render one script per fix file (or merge into a @graph). Since page.tsx fetches the latest release, softwareVersion can be set from release.tag_name when available.
