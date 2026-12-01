import type { MetadataRoute } from "next";
import { ROUTES, SITE_URL } from "./site";

// Built from ROUTES in site.ts. lastModified is the date the page's content
// last changed, not the build time, so crawlers can trust it.
export default function sitemap(): MetadataRoute.Sitemap {
  return ROUTES.map(({ path, updated }) => ({
    url: `${SITE_URL}${path === "/" ? "/" : path}`,
    lastModified: updated,
  }));
}
