# Fix Kit: majoor.vercel.app

These files are ready to deploy once the TO CONFIRM items below are settled. Nothing here has been applied to `site/` yet.

| File | Goes to | Notes |
|---|---|---|
| `01-organization-schema.jsonld` | `site/app/page.tsx` as `<script type="application/ld+json">` | WebSite + Person (from the footer credit and GitHub profile) |
| `02-software-schema.jsonld` | same | SoftwareApplication. Add a LICENSE file to the repo before publishing `license`. |
| `03-robots-or-llms.txt` | `site/app/robots.ts` (or `site/public/robots.txt`), optional `site/public/llms.txt` | Uncomment the Sitemap line once `site/app/sitemap.ts` exists. Decide on `ai-train`. |
| `04-titles-and-descriptions.csv` | `metadata` in `site/app/layout.tsx` | The proposal leaves out Intel until it's confirmed |
| `05-copy-and-offsite.md` | `site/app/page.tsx` copy, GitHub repo settings, launch listings | |

## Deployment checklist

1. Add the `LICENSE` file (MIT) at the repo root.
2. Add `site/app/robots.ts`, `site/app/sitemap.ts`, and `alternates: { canonical: "/" }` to the metadata in `layout.tsx`.
3. Embed both JSON-LD files. Escape `<` as `<` in `JSON.stringify` output.
4. Apply the title and description, then the copy fixes.
5. Deploy, then verify:
   ```sh
   curl -sI https://majoor.vercel.app/robots.txt | head -1
   curl -sI https://majoor.vercel.app/sitemap.xml | head -1
   curl -s https://majoor.vercel.app/ | grep -o '<link rel="canonical"[^>]*>'
   curl -s https://majoor.vercel.app/ | grep -c 'application/ld+json'
   ```
6. Validate with https://validator.schema.org and submit the sitemap in Search Console.

## TO CONFIRM

- `softwareVersion`: project.yml `MARKETING_VERSION`, README v1.4.0 and the site badge v1.5.1 disagree. Either inject the version from the GitHub release `page.tsx` already fetches, or leave it out.
- Intel support: the footer says "Apple Silicon & Intel", but the README only says it was tested on a MacBook Air M2. The release build is universal according to CLAUDE.md, but it hasn't been tested on Intel.
- That "Join" supports Zoom, Meet and Teams (the README only says "one-click Join").
- The `ai-train` value in the robots.txt Content-Signal (the draft says `no`).
- An absolute logo or image URL for the JSON-LD, and a 1200×630 OG image.
- A direct `.dmg` `downloadUrl` (the current one is `/releases/latest`).
