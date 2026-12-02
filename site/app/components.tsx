import Image from "next/image";
import Link from "next/link";
import { MobileMenu } from "./mobile-menu";
import { ThemeToggle } from "./theme-toggle";
import { AUTHOR, GITHUB_URL, SITE_URL, downloadInfo, formatBytes, getLatestRelease } from "./site";

// ----- shared chrome -----

export function SiteHeader({ downloadUrl, version, releasesUrl }: { downloadUrl: string; version: string; releasesUrl: string }) {
  return (
    <header className="sticky top-0 z-30 bg-bg/80 backdrop-blur-xl">
      <div className="mx-auto flex h-[72px] w-full max-w-6xl items-center justify-between px-4 sm:px-6">
        <div className="flex items-center gap-2.5">
          <Link href="/" className="flex items-center gap-2.5">
            <Image src="/icon.svg" alt="Majoor app icon: a black notch pill glowing cyan to violet" width={34} height={34} priority className="rounded-[9px] shadow-[0_4px_10px_-4px_rgba(0,0,0,0.4)]" />
            <span className="text-[19px] font-bold tracking-tight">Majoor</span>
          </Link>
          <a href={releasesUrl} target="_blank" rel="noopener noreferrer" className="-mt-3 hidden min-h-6 items-center rounded-md sm:inline-flex border border-fg/15 px-1.5 text-[10.5px] font-semibold text-fg/70 hover:text-fg">
            {version}
          </a>
        </div>
        <nav aria-label="Main" className="flex items-center gap-1 text-[14px] font-semibold">
          <Link href="/features" className="hidden rounded-xl px-3 py-2 hover:bg-fg/[0.06] md:block">Features</Link>
          <Link href="/compare" className="hidden rounded-xl px-3 py-2 hover:bg-fg/[0.06] md:block">Compare</Link>
          <Link href="/docs/install" className="hidden rounded-xl px-3 py-2 hover:bg-fg/[0.06] lg:block">Docs</Link>
          <a href={GITHUB_URL} target="_blank" rel="noopener noreferrer" className="hidden items-center gap-1.5 rounded-xl px-3 py-2 hover:bg-fg/[0.06] sm:flex">
            <GitHubIcon /> GitHub
          </a>
          <ThemeToggle />
          <MobileMenu />
          <a href={downloadUrl} className="btn-soft ml-1 flex items-center gap-2 rounded-xl px-4 py-2.5">
            <AppleIcon className="h-4 w-4" />
            <span className="hidden sm:inline">Download for Mac</span>
            <span className="sm:hidden">Download</span>
          </a>
        </nav>
      </div>
    </header>
  );
}

const FOOTER_LINKS: { title: string; links: [string, string][] }[] = [
  {
    title: "Features",
    links: [
      ["/features/agent-alerts", "Claude Code & Codex alerts"],
      ["/features/file-shelf", "File shelf"],
      ["/features/teleprompter", "Notch teleprompter"],
      ["/features/voice", "Push-to-talk voice"],
      ["/features", "All features"],
    ],
  },
  {
    title: "Compare",
    links: [
      ["/compare", "Notch apps compared"],
      ["/compare/notchnook", "Majoor vs NotchNook"],
      ["/compare/boring-notch", "Majoor vs Boring Notch"],
    ],
  },
  {
    title: "Docs",
    links: [
      ["/docs/install", "Install & permissions"],
      ["/docs/claude-code-setup", "Claude Code & Codex setup"],
      ["/privacy", "Privacy"],
      ["/changelog", "Changelog"],
    ],
  },
];

export function SiteFooter() {
  return (
    <footer className="relative mt-32 border-t border-fg/10 pt-14">
      <div className="mx-auto grid w-full max-w-6xl gap-10 px-4 sm:grid-cols-[1.3fr_1fr_1fr_1fr] sm:px-6">
        <div>
          <Link href="/" className="flex items-center gap-2.5">
            <Image src="/icon.svg" alt="" width={28} height={28} className="rounded-[7px]" />
            <span className="text-[17px] font-bold tracking-tight">Majoor</span>
          </Link>
          <p className="mt-3 max-w-xs text-[13.5px] leading-relaxed text-fg/70">
            A free, open-source notch app for macOS 14+. Built by{" "}
            <a href={AUTHOR.url} target="_blank" rel="noopener noreferrer" className="inline-block py-1 font-semibold text-fg hover:underline">
              {AUTHOR.name}
            </a>
            . MIT licensed.
          </p>
          <a href={GITHUB_URL} target="_blank" rel="noopener noreferrer" className="mt-3 inline-flex items-center gap-1.5 py-1.5 text-[13.5px] font-semibold text-fg/80 hover:text-fg">
            <GitHubIcon /> Source on GitHub
          </a>
        </div>
        {FOOTER_LINKS.map((col) => (
          <nav key={col.title} aria-label={col.title}>
            <h2 className="text-[13px] font-bold uppercase tracking-wider text-fg/70">{col.title}</h2>
            <ul className="mt-2 flex flex-col text-[14px]">
              {col.links.map(([href, label]) => (
                <li key={href}>
                  <Link href={href} className="inline-block py-1.5 text-fg/80 hover:text-fg hover:underline">
                    {label}
                  </Link>
                </li>
              ))}
            </ul>
          </nav>
        ))}
      </div>
      <div
        aria-hidden
        className="pointer-events-none mt-10 select-none overflow-hidden text-center text-[25vw] font-bold leading-[0.78] tracking-[-0.06em] text-fg/[0.06] xl:text-[320px]"
        style={{ maskImage: "linear-gradient(to bottom, black 30%, transparent 95%)" }}
      >
        Majoor
      </div>
    </footer>
  );
}

export function JsonLd({ data }: { data: object }) {
  return <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(data).replace(/</g, "\\u003c") }} />;
}

export function breadcrumbLd(trail: [string, string][]) {
  return {
    "@type": "BreadcrumbList",
    itemListElement: [["/", "Home"], ...trail].map(([path, name], i) => ({
      "@type": "ListItem",
      position: i + 1,
      name,
      item: `${SITE_URL}${path === "/" ? "/" : path}`,
    })),
  };
}

// FAQPage for a page's visible "Questions" section. The answers must be the
// same text the page shows (plain text, no markup).
export function faqLd(path: string, qa: [string, string][]) {
  return {
    "@type": "FAQPage",
    "@id": `${SITE_URL}${path}#faq`,
    mainEntity: qa.map(([q, a]) => ({ "@type": "Question", name: q, acceptedAnswer: { "@type": "Answer", text: a } })),
  };
}

// Fills in what every page-level node should carry (site, author, language,
// image) so pages only state what's specific to them, and gives pages that
// have no page node of their own a plain WebPage.
const PAGE_TYPES = ["WebPage", "CollectionPage", "TechArticle", "AboutPage"];
const PERSON_REF = { "@type": "Person", "@id": `${SITE_URL}/#person`, name: AUTHOR.name, url: AUTHOR.url };

function pageSchema(trail: [string, string][], schema: object[], title: React.ReactNode): object[] {
  const [path, crumb] = trail[trail.length - 1];
  const name = typeof title === "string" ? title.replace(/\.$/, "") : crumb;
  const url = `${SITE_URL}${path}`;
  const common = {
    isPartOf: { "@id": `${SITE_URL}/#website` },
    inLanguage: "en",
    image: `${SITE_URL}/opengraph-image.png`,
  };
  const nodes = schema as Record<string, unknown>[];
  const out = nodes.map((n) => {
    if (!PAGE_TYPES.includes(n["@type"] as string)) return n;
    const node: Record<string, unknown> = { ...common, ...n };
    if (n["@type"] === "TechArticle") {
      node.author = PERSON_REF;
      node.publisher = node.publisher ?? PERSON_REF;
      node.mainEntityOfPage = node.mainEntityOfPage ?? url;
    }
    return node;
  });
  if (!nodes.some((n) => PAGE_TYPES.includes(n["@type"] as string))) {
    out.push({ "@type": "WebPage", "@id": `${url}#webpage`, url, name, about: { "@id": `${SITE_URL}/#software` }, ...common });
  }
  return out;
}

// Layout for every page except the home page: header, breadcrumbs, a hero
// with a one-line answer, the page body, a download block and the footer.
// `trail` is the breadcrumb path after Home, ending with this page.
export async function SubPage({
  trail,
  eyebrow,
  title,
  lead,
  children,
  schema = [],
  updated,
}: {
  trail: [string, string][];
  eyebrow: string;
  title: React.ReactNode;
  lead: React.ReactNode;
  children: React.ReactNode;
  schema?: object[];
  updated?: string;
}) {
  const release = await getLatestRelease();
  const d = downloadInfo(release);
  return (
    <div className="relative min-h-screen overflow-x-clip">
      <JsonLd data={{ "@context": "https://schema.org", "@graph": [breadcrumbLd(trail), ...pageSchema(trail, schema, title)] }} />
      <SiteHeader downloadUrl={d.downloadUrl} version={d.version} releasesUrl={d.releasesUrl} />
      <main className="mx-auto w-full max-w-4xl px-4 sm:px-6">
        <nav aria-label="Breadcrumb" className="pt-8 text-[13.5px] text-fg/70">
          <ol className="flex flex-wrap items-center gap-1.5">
            <li>
              <Link href="/" className="inline-block py-1 hover:text-fg hover:underline">Home</Link>
            </li>
            {trail.map(([href, name], i) => (
              <li key={href} className="flex items-center gap-1.5">
                <span aria-hidden>/</span>
                {i === trail.length - 1 ? (
                  <span aria-current="page" className="font-semibold text-fg">{name}</span>
                ) : (
                  <Link href={href} className="inline-block py-1 hover:text-fg hover:underline">{name}</Link>
                )}
              </li>
            ))}
          </ol>
        </nav>
        <div className="pt-10 sm:pt-14">
          <p className="font-hand text-[26px] text-accent">{eyebrow}</p>
          <h1 className="mt-1 text-balance text-[40px] font-bold leading-[1.02] tracking-[-0.04em] sm:text-[60px]">{title}</h1>
          <p className="mt-6 max-w-2xl text-pretty text-[18px] leading-relaxed text-fg/80">{lead}</p>
          {updated && (
            <p className="mt-4 text-[13px] text-fg/65">
              Updated {updated} · By{" "}
              <a href={AUTHOR.url} target="_blank" rel="noopener noreferrer" className="font-semibold text-fg/80 hover:underline">
                {AUTHOR.name}
              </a>
              , who builds Majoor
            </p>
          )}
        </div>
        <div className="prose-majoor mt-12">{children}</div>
        <DownloadBlock downloadUrl={d.downloadUrl} size={d.primary ? formatBytes(d.primary.size) : null} version={d.version} date={d.releaseDate} />
      </main>
      <SiteFooter />
    </div>
  );
}

export function DownloadBlock({ downloadUrl, size, version, date }: { downloadUrl: string; size: string | null; version: string; date: string | null }) {
  return (
    <section className="mt-20 flex flex-col items-center rounded-[32px] bg-surface px-6 py-12 text-center">
      <Image src="/icon.svg" alt="" width={64} height={64} className="rounded-[16px] shadow-[0_18px_30px_-14px_rgba(0,0,0,0.45)]" />
      <h2 className="mt-6 text-[30px] font-bold tracking-[-0.03em] sm:text-[40px]">Give your notch a job.</h2>
      <p className="mt-2 text-[15px] text-fg/75">Free, open source, no account. Updates itself.</p>
      <a href={downloadUrl} className="btn-ink mt-7 inline-flex h-[52px] items-center gap-2.5 rounded-2xl px-6 text-[16px] font-semibold">
        <AppleIcon className="h-[18px] w-[18px]" />
        Download Majoor for Mac
      </a>
      <p className="mt-3 text-[13px] text-fg/70">
        First launch needs one extra click in System Settings.{" "}
        <Link href="/docs/install#first-open" className="inline-block py-1 font-semibold text-fg/85 underline underline-offset-2 hover:text-fg">
          See the 2-minute install guide
        </Link>
      </p>
      <p className="mt-4 text-[13px] font-medium text-fg/70">
        {version}
        {date && ` · released ${date}`} · macOS 14 or later · Apple Silicon &amp; Intel{size && ` · ${size}`}
      </p>
    </section>
  );
}

// A small table that works on phones: it scrolls inside its own box.
export function Table({ head, rows }: { head: string[]; rows: React.ReactNode[][] }) {
  return (
    <div className="not-prose my-8 overflow-x-auto rounded-2xl border border-fg/10">
      <table className="w-full min-w-[520px] border-collapse text-left text-[14.5px]">
        <thead className="bg-surface">
          <tr>
            {head.map((h) => (
              <th key={h} scope="col" className="px-4 py-3 font-bold">{h}</th>
            ))}
          </tr>
        </thead>
        <tbody>
          {rows.map((r, i) => (
            <tr key={i} className="border-t border-fg/10 align-top">
              {r.map((c, j) =>
                j === 0 ? (
                  <th key={j} scope="row" className="px-4 py-3 font-semibold">{c}</th>
                ) : (
                  <td key={j} className="px-4 py-3 text-fg/80">{c}</td>
                ),
              )}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

export function Callout({ children }: { children: React.ReactNode }) {
  return <div className="not-prose my-8 rounded-2xl bg-surface px-6 py-5 text-[15.5px] leading-relaxed text-fg/85">{children}</div>;
}

// ----- icons -----

export function AppleIcon({ className = "" }: { className?: string }) {
  return (
    <svg viewBox="0 0 24 24" className={className} fill="currentColor" aria-hidden>
      <path d="M16.37 12.6c-.02-2.2 1.8-3.26 1.88-3.31-1.03-1.5-2.62-1.7-3.18-1.73-1.35-.14-2.64.8-3.33.8-.69 0-1.74-.78-2.86-.76-1.47.02-2.83.86-3.59 2.17-1.53 2.65-.39 6.58 1.1 8.73.73 1.05 1.6 2.23 2.73 2.19 1.1-.04 1.51-.71 2.84-.71 1.32 0 1.7.71 2.85.69 1.18-.02 1.93-1.07 2.65-2.13.84-1.22 1.18-2.4 1.2-2.46-.03-.01-2.3-.88-2.29-3.48ZM14.2 6.13c.6-.73 1.01-1.75.9-2.76-.87.04-1.92.58-2.54 1.31-.56.64-1.05 1.67-.92 2.66.97.08 1.96-.49 2.56-1.21Z" />
    </svg>
  );
}

export function GitHubIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-4 w-4" fill="currentColor" aria-hidden>
      <path d="M12 2C6.48 2 2 6.58 2 12.25c0 4.53 2.87 8.37 6.84 9.73.5.1.68-.22.68-.49v-1.7c-2.78.62-3.37-1.37-3.37-1.37-.46-1.18-1.11-1.5-1.11-1.5-.91-.64.07-.62.07-.62 1 .07 1.53 1.06 1.53 1.06.9 1.57 2.35 1.12 2.92.85.09-.66.35-1.12.63-1.37-2.22-.26-4.56-1.14-4.56-5.07 0-1.12.39-2.04 1.03-2.76-.1-.26-.45-1.3.1-2.71 0 0 .84-.28 2.75 1.05A9.3 9.3 0 0 1 12 6.84c.85 0 1.71.12 2.51.34 1.91-1.33 2.75-1.05 2.75-1.05.55 1.41.2 2.45.1 2.71.64.72 1.03 1.64 1.03 2.76 0 3.94-2.34 4.8-4.57 5.06.36.32.68.94.68 1.9v2.82c0 .27.18.6.69.49A10.2 10.2 0 0 0 22 12.25C22 6.58 17.52 2 12 2Z" />
    </svg>
  );
}
