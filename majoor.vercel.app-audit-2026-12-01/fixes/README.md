# Ready-to-paste fix kit for majoor.vercel.app (2026-12-01)

Nothing here has been deployed. Apply the files in this order:

| # | File | Where it goes | Impact | Ready? |
|---|---|---|---|---|
| 1 | `07-og-image-fix.md` | `site/app/site.ts` `pageMetadata()` | Medium: share cards on 12 pages | Yes |
| 2 | `05-copy-and-offsite.md` | `site/app/page.tsx` (~line 415), `site/public/llms.txt`, GitHub profile, AlternativeTo / Product Hunt | Medium | Partly: see TO CONFIRM |
| 3 | `04-titles-and-descriptions.csv` | `pageMetadata()` calls for `/changelog` and `/privacy` | Low | Yes (optional) |
| 4 | `02-schema-01…06-*.jsonld` | Compare pages, features hub, agent-alerts breadcrumb pattern, home WebPage node | Low (graph hygiene; no rich-result change) | Yes |
| 5 | `03-robots-or-llms.txt` | Replaces `site/app/robots.ts` with an `app/robots.txt/route.ts` that returns this text (Next's `MetadataRoute.Robots` can't emit `Content-Signal`) | Low; a stated preference only, and Google does not act on it | Yes. It matches the policy in the `robots.ts` comment (training allowed). Change `ai-train=yes` if that policy changes. |

## Other quick code fixes (no file needed)

- **Favicon:** `app/icon.png` is 1024×1024 and 338 KiB, served `must-revalidate`. Replace it with a 64px PNG and keep a 180px `apple-icon.png`.
- **Mobile nav:** in `components.tsx` `SiteHeader`, every link is `hidden` below `md` or `sm`. Add a menu button with `aria-expanded`.
- **Sitemap dates:** `ROUTES` in `site.ts` hardcodes `2026-12-01` for every route. Set each route's real last-change date.
- **`/docs` 404:** add `app/docs/page.tsx` as an index, or redirect it to `/docs/install`.
- **Repo docs:** `CLAUDE.md` still says "Whisper (STT)" in the voice-loop line and mentions `/usr/bin/say` under Permissions. It's not on the site, but fix it so the old wording doesn't get copied back.

## TO CONFIRM (kept out of the live copy and JSON-LD)

- The v1.0.0 first-release date, for SoftwareApplication `datePublished`. The schema currently uses the v1.6.0 date.
- Competitor claims on `/compare*`:
  - NotchNook: $25 for 2 Macs, ~$3 a month, a 48-hour trial, a refund window, "a company behind it", and that it works on notch-less Macs.
  - Boring Notch: ~11.5k stars, GPL-3.0, "Notarized: No", and the cask skipping the first-launch warning.
  - Alcove: that it's paid, and its animations.
- "The only one here that shows agent status" on `/compare`. Alcove's feature list is unverified, so say "the only one we found".
- The X handle `Chaudhar1Vivek`. Add it to `sameAs` only once confirmed.
- Bing Webmaster and Search Console verification status.

## Verify after deploy

```bash
curl -s https://majoor.vercel.app/features/voice | grep og:image
curl -sI https://majoor.vercel.app/icon.png | grep -i content-length
curl -s -o /dev/null -w '%{http_code}\n' https://majoor.vercel.app/docs
"…/claude-seo" run agentic_check.py https://majoor.vercel.app --json   # content-signal → pass
```
Then run the Rich Results Test on `/`, `/docs/install` and `/compare/notchnook`.
