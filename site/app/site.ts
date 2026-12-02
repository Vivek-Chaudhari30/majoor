import type { Metadata } from "next";

export const SITE_URL = "https://majoor.vercel.app";
export const GITHUB_REPO = "Vivek-Chaudhari30/my_majoor";
export const GITHUB_URL = `https://github.com/${GITHUB_REPO}`;
export const AUTHOR = { name: "Vivek Chaudhari", url: "https://github.com/Vivek-Chaudhari30" };

// The one-sentence definition used at the top of pages, in llms.txt and in
// schema. Keep them in sync.
export const DEFINITION =
  "Majoor is a free, open-source notch app for macOS 14+: now playing, a file shelf, clipboard history, notes, timers, a teleprompter, live Claude Code and Codex agent status, and push-to-talk voice (hold ⌃⌥ by default).";

export type Release = {
  tag_name: string;
  name: string;
  html_url: string;
  published_at: string;
  body: string;
  assets: { name: string; browser_download_url: string; size: number }[];
};

async function gh<T>(path: string): Promise<T | null> {
  try {
    const res = await fetch(`https://api.github.com/repos/${GITHUB_REPO}${path}`, {
      next: { revalidate: 3600 },
      headers: { Accept: "application/vnd.github+json" },
    });
    if (!res.ok) return null;
    return (await res.json()) as T;
  } catch {
    return null;
  }
}

export const getLatestRelease = () => gh<Release>("/releases/latest");
export const getReleases = () => gh<Release[]>("/releases?per_page=30");

export function downloadInfo(release: Release | null) {
  const dmg = release?.assets.find((a) => a.name.toLowerCase().endsWith(".dmg"));
  const zip = release?.assets.find((a) => a.name.toLowerCase().endsWith(".zip"));
  const primary = dmg ?? zip;
  return {
    dmg,
    zip,
    primary,
    downloadUrl: primary?.browser_download_url ?? `${GITHUB_URL}/releases/latest`,
    version: release?.tag_name ?? "latest",
    releasesUrl: release?.html_url ?? `${GITHUB_URL}/releases`,
    releaseDate: release ? formatDate(release.published_at) : null,
  };
}

export function formatDate(iso: string) {
  return new Date(iso).toLocaleDateString("en-US", { year: "numeric", month: "short", day: "numeric", timeZone: "UTC" });
}

export function formatBytes(n: number) {
  if (n > 1024 * 1024) return `${(n / 1024 / 1024).toFixed(1)} MB`;
  return `${Math.round(n / 1024)} KB`;
}

// Per-page metadata with a canonical URL and matching Open Graph / Twitter
// tags. The social image comes from app/opengraph-image.png (inherited).
// A page that sets its own openGraph / twitter object replaces the inherited
// one, image included, so the card image is named here explicitly.
const OG_IMAGE = {
  url: "/opengraph-image.png",
  width: 1200,
  height: 630,
  type: "image/png",
  alt: "Majoor, the super notch for your Mac: a free MacBook notch app for music, timers, notes, teleprompter and voice.",
};

export function pageMetadata({ title, description, path }: { title: string; description: string; path: string }): Metadata {
  return {
    title,
    description,
    alternates: { canonical: path },
    openGraph: { type: "website", url: path, siteName: "Majoor", locale: "en_US", title, description, images: [OG_IMAGE] },
    twitter: { card: "summary_large_image", title, description, images: [{ url: "/twitter-image.png", alt: OG_IMAGE.alt }] },
  };
}

// Every indexable route, with the date its content last changed. The sitemap
// is built from this list; add a page here when it ships.
export const ROUTES: { path: string; updated: string }[] = [
  { path: "/", updated: "2026-12-02" },
  { path: "/features", updated: "2026-12-02" },
  { path: "/features/agent-alerts", updated: "2026-12-02" },
  { path: "/features/file-shelf", updated: "2026-12-02" },
  { path: "/features/teleprompter", updated: "2026-12-02" },
  { path: "/features/voice", updated: "2026-12-02" },
  { path: "/compare", updated: "2026-12-02" },
  { path: "/compare/notchnook", updated: "2026-12-01" },
  { path: "/compare/boring-notch", updated: "2026-12-02" },
  { path: "/docs/install", updated: "2026-12-02" },
  { path: "/docs/claude-code-setup", updated: "2026-12-02" },
  { path: "/privacy", updated: "2026-12-02" },
  { path: "/changelog", updated: "2026-12-02" },
];
