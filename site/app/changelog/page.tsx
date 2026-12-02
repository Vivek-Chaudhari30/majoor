import { SubPage } from "../components";
import { GITHUB_URL, SITE_URL, formatDate, getReleases, pageMetadata, type Release } from "../site";

export const metadata = pageMetadata({
  title: "Majoor Changelog: Release Notes for Every Version",
  description:
    "Release notes for every Majoor version, the free notch app for Mac: file shelf, Claude Code approvals, natural voice, custom shortcuts and automatic updates.",
  path: "/changelog",
});

// Turns a GitHub release body (Markdown with some HTML) into a short plain
// text summary: no images, tags, headings or link syntax. Rendered as text.
function summarize(body: string): string[] {
  const lines = body
    .replace(/<[^>]*>/g, " ")
    .replace(/!\[[^\]]*\]\([^)]*\)/g, "")
    .replace(/\[([^\]]+)\]\([^)]*\)/g, "$1")
    .split(/\r?\n/)
    .map((l) =>
      l
        .replace(/^\s*#{1,6}\s+/, "")
        .replace(/^\s*>\s?/, "")
        .replace(/^\s*[-*]\s+/, "")
        .replace(/^\s*\d+\.\s+/, "")
        .replace(/\*\*|__|`/g, "")
        .replace(/\\/g, "")
        .replace(/\s+/g, " ")
        .trim(),
    )
    .filter((l) => l.length > 25 && !/^(install|what's new|what changed)/i.test(l));

  const out: string[] = [];
  let total = 0;
  for (const l of lines) {
    if (out.length >= 3 || total > 420) break;
    const text = l.length > 260 ? `${l.slice(0, 257).replace(/\s+\S*$/, "")}…` : l;
    out.push(text);
    total += text.length;
  }
  return out;
}

export default async function ChangelogPage() {
  const releases = (await getReleases()) ?? [];
  const latest: Release | undefined = releases[0];

  const schema = releases.length
    ? [
        {
          "@type": "ItemList",
          "@id": `${SITE_URL}/changelog#releases`,
          name: "Majoor releases",
          itemListElement: releases.map((r, i) => ({
            "@type": "ListItem",
            position: i + 1,
            name: r.name || r.tag_name,
            url: r.html_url,
          })),
        },
      ]
    : [];

  return (
    <SubPage
      trail={[["/changelog", "Changelog"]]}
      eyebrow="what's new"
      title="Changelog"
      lead={
        latest
          ? `The latest version is ${latest.tag_name}, released ${formatDate(latest.published_at)}. Majoor updates itself, so you get each release automatically.`
          : "Every Majoor release, newest first. Majoor updates itself, so you get each release automatically."
      }
      updated={latest ? formatDate(latest.published_at) : undefined}
      schema={schema}
    >
      {releases.length === 0 ? (
        <p>
          Release notes couldn&apos;t be loaded right now. See every release on <a href={`${GITHUB_URL}/releases`}>GitHub Releases</a>.
        </p>
      ) : (
        <>
          {releases.map((r) => (
            <section key={r.tag_name} aria-labelledby={`r-${r.tag_name}`}>
              <h2 id={`r-${r.tag_name}`}>{r.name || r.tag_name}</h2>
              <p className="text-[14px]">
                <time dateTime={r.published_at}>{formatDate(r.published_at)}</time> ·{" "}
                <a href={r.html_url} target="_blank" rel="noopener noreferrer">
                  Full notes and downloads
                </a>
              </p>
              {summarize(r.body ?? "").map((line, i) => (
                <p key={i}>{line}</p>
              ))}
            </section>
          ))}
          <p>
            Older notes and every download are on <a href={`${GITHUB_URL}/releases`}>GitHub Releases</a>.
          </p>
        </>
      )}
    </SubPage>
  );
}
