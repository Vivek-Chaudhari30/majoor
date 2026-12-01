# Fix: restore social images on the 12 inner pages

**Evidence (live, 2026-12-01):** `/` has `og:image`. `/features/voice`, `/compare/notchnook` and `/privacy` have `og:title`, `og:description` and `og:url`, but no `og:image` or `twitter:image`.

**Cause:** in `site/app/site.ts`, `pageMetadata()` returns its own `openGraph` and `twitter` objects. Next.js merges metadata shallowly, so a page's `openGraph` object replaces the inherited one. That drops the image that `app/opengraph-image.png` supplies. The code comment there ("The social image comes from app/opengraph-image.png (inherited)") is wrong.

**Fix** (`site/app/site.ts`, `pageMetadata`):

```ts
const SOCIAL_IMAGE = {
  url: "/opengraph-image.png",
  width: 1200,
  height: 630,
  alt: "Majoor, the super notch for your Mac: a free MacBook notch app for music, timers, notes, teleprompter and voice.",
};

export function pageMetadata({ title, description, path }: { title: string; description: string; path: string }): Metadata {
  return {
    title,
    description,
    alternates: { canonical: path },
    openGraph: { type: "website", url: path, siteName: "Majoor", locale: "en_US", title, description, images: [SOCIAL_IMAGE] },
    twitter: { card: "summary_large_image", title, description, images: [SOCIAL_IMAGE.url] },
  };
}
```

`/opengraph-image.png` is served from `app/` with a hashed query string. If the bare path returns 404 in production, copy the image to `public/og.png` and point `url` at `/og.png`.

**Verify:**
```bash
for p in / /changelog /compare /compare/boring-notch /compare/notchnook /docs/install /docs/claude-code-setup /features /features/agent-alerts /features/file-shelf /features/teleprompter /features/voice /privacy; do
  printf "%-28s " "$p"; curl -s "https://majoor.vercel.app$p" | grep -c 'property="og:image"'
done   # every line should print 1
```
