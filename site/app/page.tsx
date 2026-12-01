import Image from "next/image";
import { NotchDemo } from "./notch-demo";
import { Reveal } from "./reveal";
import { ThemeToggle } from "./theme-toggle";

const GITHUB_REPO = "Vivek-Chaudhari30/my_majoor";
const SITE_URL = "https://majoor.vercel.app";

type Release = {
  tag_name: string;
  name: string;
  html_url: string;
  assets: { name: string; browser_download_url: string; size: number }[];
};

async function getLatestRelease(): Promise<Release | null> {
  try {
    const res = await fetch(`https://api.github.com/repos/${GITHUB_REPO}/releases/latest`, {
      next: { revalidate: 3600 },
      headers: { Accept: "application/vnd.github+json" },
    });
    if (!res.ok) return null;
    return (await res.json()) as Release;
  } catch {
    return null;
  }
}

function formatBytes(n: number) {
  if (n > 1024 * 1024) return `${(n / 1024 / 1024).toFixed(1)} MB`;
  return `${Math.round(n / 1024)} KB`;
}

export default async function Home() {
  const release = await getLatestRelease();
  const dmg = release?.assets.find((a) => a.name.toLowerCase().endsWith(".dmg"));
  const zip = release?.assets.find((a) => a.name.toLowerCase().endsWith(".zip"));
  const primary = dmg ?? zip;
  const downloadUrl = primary?.browser_download_url ?? `https://github.com/${GITHUB_REPO}/releases/latest`;
  const version = release?.tag_name ?? "latest";
  const releasesUrl = release?.html_url ?? `https://github.com/${GITHUB_REPO}/releases`;
  const jsonLd = buildJsonLd({ downloadUrl, softwareVersion: release?.tag_name.replace(/^v/, "") });

  return (
    <div className="relative min-h-screen overflow-x-clip">
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd).replace(/</g, "\\u003c") }}
      />
      {/* nav */}
      <header className="sticky top-0 z-30 bg-bg/80 backdrop-blur-xl">
        <div className="mx-auto flex h-[72px] w-full max-w-6xl items-center justify-between px-4 sm:px-6">
          <div className="flex items-center gap-2.5">
            <a href="#" className="flex items-center gap-2.5">
              <Image src="/icon.svg" alt="Majoor app icon: a black notch pill glowing cyan to violet" width={34} height={34} className="rounded-[9px] shadow-[0_4px_10px_-4px_rgba(0,0,0,0.4)]" />
              <span className="text-[19px] font-bold tracking-tight">Majoor</span>
            </a>
            <a
              href={releasesUrl}
              target="_blank"
              rel="noopener noreferrer"
              className="-mt-3 rounded-md border border-fg/15 px-1.5 text-[10.5px] font-semibold text-fg/50 hover:text-fg"
            >
              {version}
            </a>
          </div>
          <nav className="flex items-center gap-1 text-[14px] font-semibold">
            <a href="#features" className="hidden items-center gap-1.5 rounded-xl px-3 py-2 hover:bg-fg/[0.06] md:flex">
              <SparkIcon /> Features
            </a>
            <a href="#voice" className="hidden items-center gap-1.5 rounded-xl px-3 py-2 hover:bg-fg/[0.06] md:flex">
              <MicIcon /> Voice
            </a>
            <a
              href={`https://github.com/${GITHUB_REPO}`}
              target="_blank"
              rel="noopener noreferrer"
              className="hidden items-center gap-1.5 rounded-xl px-3 py-2 hover:bg-fg/[0.06] sm:flex"
            >
              <GitHubIcon /> GitHub
            </a>
            <ThemeToggle />
            <a href={downloadUrl} className="btn-soft ml-1 flex items-center gap-2 rounded-xl px-4 py-2.5">
              <AppleIcon className="h-4 w-4" />
              <span className="hidden sm:inline">Download for Mac</span>
              <span className="sm:hidden">Download</span>
            </a>
          </nav>
        </div>
      </header>

      <main>
        {/* hero */}
        <section className="mx-auto flex w-full max-w-6xl flex-col items-center px-4 pt-14 text-center sm:px-6 sm:pt-20">
          <h1 className="rise text-[52px] font-bold leading-[0.98] tracking-[-0.045em] sm:text-[84px] lg:text-[104px]">
            The <span className="marker">super notch</span>
            <br />
            for your Mac.
          </h1>
          <p className="rise mt-7 max-w-xl text-pretty text-[17px] font-medium leading-relaxed text-fg/55 sm:text-[19px]" style={{ animationDelay: "0.12s" }}>
            Music, timers, notes and a teleprompter up top. Hold ⌃⌥ and just tell it what to do.
          </p>

          <div className="rise mt-9 flex flex-col items-center gap-3 sm:flex-row" style={{ animationDelay: "0.22s" }}>
            <a href={downloadUrl} className="btn-ink inline-flex h-[52px] items-center gap-2.5 rounded-2xl px-6 text-[16px] font-semibold">
              <AppleIcon className="h-[18px] w-[18px]" />
              Download for Mac
            </a>
            <a
              href={`https://github.com/${GITHUB_REPO}`}
              target="_blank"
              rel="noopener noreferrer"
              className="btn-soft inline-flex h-[52px] items-center gap-2.5 rounded-2xl px-5 text-[16px] font-semibold"
            >
              <StarIcon />
              Star on GitHub
              <span className="rounded-lg bg-ink px-2 py-0.5 text-[12.5px] font-bold text-ink-fg">Free</span>
            </a>
          </div>

          <div className="rise mt-16 w-full sm:mt-20" style={{ animationDelay: "0.35s" }}>
            <NotchDemo />
          </div>
        </section>

        {/* feature grid */}
        <section id="features" className="mx-auto w-full max-w-6xl scroll-mt-24 px-4 pt-28 sm:px-6 sm:pt-36">
          <Reveal className="mx-auto max-w-3xl text-center">
            <h2 className="text-[40px] font-bold leading-[1.02] tracking-[-0.04em] sm:text-[64px]">
              Everything you need.
              <br />
              <span className="text-fg/35">Right where you look.</span>
            </h2>
          </Reveal>

          <ul className="mt-20 grid grid-cols-2 gap-x-6 gap-y-16 sm:grid-cols-3 lg:grid-cols-4">
            {FEATURES.map((f, i) => (
              <Reveal as="li" key={f.title.join(" ")} delay={(i % 4) * 70} className="group flex flex-col items-center text-center">
                <div className="mb-5 flex h-14 items-center justify-center text-fg transition-transform duration-300 group-hover:-translate-y-1 group-hover:scale-110">
                  {f.icon}
                </div>
                <h3 className="text-[19px] font-bold leading-[1.2] tracking-tight sm:text-[22px]">
                  {f.title[0]}
                  <br />
                  {f.circle ? <Circled>{f.title[1]}</Circled> : f.title[1]}
                </h3>
                <p className="mt-2 max-w-[220px] text-[13.5px] leading-snug text-fg/50">{f.body}</p>
              </Reveal>
            ))}
          </ul>
        </section>

        {/* real screenshots */}
        <section className="mx-auto w-full max-w-6xl px-4 pt-32 sm:px-6 sm:pt-40">
          <Reveal className="mx-auto max-w-3xl text-center">
            <p className="font-hand text-[26px] text-accent">no mockups here</p>
            <h2 className="mt-1 text-[40px] font-bold leading-[1.02] tracking-[-0.04em] sm:text-[64px]">The real thing.</h2>
          </Reveal>
          <div className="mt-14 grid gap-6 lg:grid-cols-2">
            {SCREENS.map((sc, i) => (
              <Reveal key={sc.src} delay={i * 120}>
                <figure className="group">
                  <div className="overflow-hidden rounded-[28px] bg-surface p-3 transition-transform duration-500 group-hover:-translate-y-1 sm:p-4">
                    <Image src={sc.src} alt={sc.alt} width={sc.w} height={sc.h} className="h-auto w-full rounded-[18px]" />
                  </div>
                  <figcaption className="mt-4 px-2 text-[15px] text-fg/55">
                    <span className="font-bold text-fg">{sc.title}.</span> {sc.caption}
                  </figcaption>
                </figure>
              </Reveal>
            ))}
          </div>
          <Reveal className="mx-auto mt-14 max-w-xl">
            <figure className="flex flex-col items-center gap-4">
              <Image src="/screens/pill.png" alt="Majoor's closed notch on a MacBook, showing the song that's playing on the left and live CPU and RAM usage on the right" width={908} height={64} className="float h-auto w-full" />
              <figcaption className="text-center text-[15px] text-fg/55">
                <span className="font-bold text-fg">Always show CPU and RAM.</span> One switch puts a live readout on the closed notch.
              </figcaption>
            </figure>
          </Reveal>
        </section>

        {/* teleprompter spotlight */}
        <section className="mx-auto w-full max-w-6xl px-4 pt-32 sm:px-6 sm:pt-40">
          <Reveal>
            <div className="grid items-center gap-12 overflow-hidden rounded-[36px] bg-surface p-8 sm:p-14 lg:grid-cols-[1.05fr_1fr]">
              <div>
                <p className="font-hand text-[26px] text-accent">for creators</p>
                <h2 className="mt-1 text-[36px] font-bold leading-[1.02] tracking-[-0.04em] sm:text-[52px]">
                  A teleprompter, right under your <span className="marker">camera.</span>
                </h2>
                <p className="mt-5 text-[16px] leading-relaxed text-fg/60">
                  Any note scrolls in the notch so your eyes stay on the lens. Voice pacing only scrolls while you talk. Recording mode
                  hides the notch from screen shares and times your take.
                </p>
                <ul className="mt-7 grid gap-3 text-[15px] font-semibold sm:grid-cols-2">
                  {["3-2-1 countdown", "[Stage directions] in color", "On-device voice pacing", "Invisible to Zoom & OBS"].map((t) => (
                    <li key={t} className="flex items-center gap-2.5">
                      <span className="flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-ink text-ink-fg">
                        <Check />
                      </span>
                      {t}
                    </li>
                  ))}
                </ul>
              </div>
              <PrompterMockup />
            </div>
          </Reveal>
        </section>

        {/* voice */}
        <section id="voice" className="mx-auto w-full max-w-6xl scroll-mt-24 px-4 pt-32 sm:px-6 sm:pt-40">
          <Reveal className="mx-auto max-w-3xl text-center">
            <div className="mb-8 flex items-center justify-center gap-3">
              <Keycap label="control" glyph="⌃" />
              <span className="text-3xl font-bold text-fg/25">+</span>
              <Keycap label="option" glyph="⌥" />
            </div>
            <h2 className="text-[40px] font-bold leading-[1.02] tracking-[-0.04em] sm:text-[64px]">
              Hold. Talk. <span className="text-fg/35">Done.</span>
            </h2>
            <p className="mx-auto mt-5 max-w-xl text-[17px] leading-relaxed text-fg/55">
              Push-to-talk, no wake word, no always-on mic. Majoor opens what you asked for, answers your question, or remembers what you
              told it.
            </p>
          </Reveal>

          <div className="mx-auto mt-14 flex max-w-2xl flex-col gap-4">
            {EXAMPLES.map(([said, did], i) => (
              <Reveal key={said} delay={i * 60} className={`flex flex-col gap-1.5 ${i % 2 ? "items-end" : "items-start"}`}>
                <span className="rounded-[22px] bg-ink px-5 py-3 text-[16px] font-semibold text-ink-fg">“{said}”</span>
                <span className="px-3 font-hand text-[21px] text-fg/50">{did}</span>
              </Reveal>
            ))}
          </div>
          <p className="mt-10 text-center text-[13px] text-fg/40">Voice uses your own OpenAI key · roughly $0.05–$0.15 a day at light use</p>
        </section>

        {/* install */}
        <section className="mx-auto w-full max-w-6xl px-4 pt-32 sm:px-6 sm:pt-40">
          <Reveal className="text-center">
            <h2 className="text-[40px] font-bold leading-[1.02] tracking-[-0.04em] sm:text-[64px]">Up and running in a minute.</h2>
          </Reveal>
          <ol className="mx-auto mt-14 grid max-w-5xl gap-5 sm:grid-cols-3">
            {[
              ["Download", "Grab the DMG, open it, and drag Majoor into Applications."],
              ["Open once", "Right-click Majoor → Open → confirm. It's signed but not notarized yet."],
              ["Grant access", "Onboarding walks you through Microphone and Accessibility. Add a key for voice."],
            ].map(([t, b], i) => (
              <Reveal as="li" key={t} delay={i * 100} className="rounded-[28px] bg-surface p-7">
                <span className="flex h-10 w-10 items-center justify-center rounded-2xl bg-ink text-[17px] font-bold text-ink-fg">{i + 1}</span>
                <h3 className="mt-5 text-[21px] font-bold tracking-tight">{t}</h3>
                <p className="mt-2 text-[15px] leading-relaxed text-fg/55">{b}</p>
              </Reveal>
            ))}
          </ol>
        </section>

        {/* faq */}
        <section id="faq" className="mx-auto w-full max-w-6xl scroll-mt-24 px-4 pt-32 sm:px-6 sm:pt-40">
          <Reveal className="mx-auto max-w-3xl text-center">
            <p className="font-hand text-[26px] text-accent">fair questions</p>
            <h2 className="mt-1 text-[40px] font-bold leading-[1.02] tracking-[-0.04em] sm:text-[64px]">Asked and answered.</h2>
          </Reveal>
          <div className="mx-auto mt-14 flex max-w-3xl flex-col gap-3">
            {FAQS.map((f, i) => (
              <Reveal key={f.q} delay={i * 60}>
                <details className="group rounded-[24px] bg-surface px-6 py-5 sm:px-7" open={i === 0}>
                  <summary className="flex cursor-pointer list-none items-center justify-between gap-4 text-[18px] font-bold tracking-tight [&::-webkit-details-marker]:hidden">
                    <h3>{f.q}</h3>
                    <span aria-hidden className="text-[22px] leading-none text-fg/40 transition-transform duration-300 group-open:rotate-45">+</span>
                  </summary>
                  <p className="mt-3 text-[15px] leading-relaxed text-fg/60">{f.a}</p>
                </details>
              </Reveal>
            ))}
          </div>
        </section>

        {/* final cta */}
        <section className="flex flex-col items-center px-4 pb-20 pt-32 text-center sm:pt-40">
          <Reveal className="flex flex-col items-center">
            <Image src="/icon.svg" alt="Majoor app icon: a black notch pill glowing cyan to violet" width={88} height={88} className="float rounded-[22px] shadow-[0_24px_40px_-16px_rgba(0,0,0,0.45)]" />
            <h2 className="mt-8 text-[40px] font-bold leading-[1.02] tracking-[-0.04em] sm:text-[64px]">Give your notch a job.</h2>
            <a href={downloadUrl} className="btn-ink mt-9 inline-flex h-[52px] items-center gap-2.5 rounded-2xl px-6 text-[16px] font-semibold">
              <AppleIcon className="h-[18px] w-[18px]" />
              Download for Mac
            </a>
            <p className="mt-4 flex items-center gap-1.5 text-[13px] font-medium text-fg/40">
              <LaptopIcon /> macOS 14 or later · Apple Silicon &amp; Intel
              {primary && ` · ${formatBytes(primary.size)}`}
            </p>
            {dmg && zip && (
              <a href={zip.browser_download_url} className="mt-2 text-[13px] text-fg/40 underline-offset-2 hover:text-fg/70 hover:underline">
                or get the .zip
              </a>
            )}
          </Reveal>
        </section>
      </main>

      <footer className="relative">
        <div className="mx-auto flex w-full max-w-6xl flex-col items-center gap-5 px-4 sm:px-6">
          <div className="flex gap-2">
            {[
              [`https://github.com/${GITHUB_REPO}`, "Source", <GitHubIcon key="g" />],
              [`https://github.com/${GITHUB_REPO}/releases`, "Releases", <TagIcon key="r" />],
              [`https://github.com/${GITHUB_REPO}#privacy`, "Privacy", <LockIcon key="p" />],
            ].map(([href, label, icon]) => (
              <a
                key={label as string}
                href={href as string}
                target="_blank"
                rel="noopener noreferrer"
                aria-label={label as string}
                title={label as string}
                className="btn-soft flex h-9 w-9 items-center justify-center rounded-xl text-fg/60 hover:text-fg"
              >
                {icon}
              </a>
            ))}
          </div>
          <p className="text-[13px] text-fg/45">
            Built by{" "}
            <a href="https://github.com/Vivek-Chaudhari30" target="_blank" rel="noopener noreferrer" className="font-semibold text-fg/70 hover:text-fg">
              Vivek Chaudhari
            </a>{" "}
            · MIT licensed
          </p>
        </div>
        <div
          aria-hidden
          className="pointer-events-none mt-6 select-none overflow-hidden text-center text-[25vw] font-bold leading-[0.78] tracking-[-0.06em] text-fg/[0.06] xl:text-[320px]"
          style={{ maskImage: "linear-gradient(to bottom, black 30%, transparent 95%)" }}
        >
          Majoor
        </div>
      </footer>
    </div>
  );
}

// ----- pieces -----

function PrompterMockup() {
  return (
    <div className="relative mx-auto w-full max-w-md">
      <div className="mx-auto w-[92%] rounded-b-[30px] bg-black px-6 pb-6 pt-4 text-white shadow-[0_40px_60px_-25px_rgba(0,0,0,0.7)]">
        <div className="mx-auto mb-4 h-2 w-2 rounded-full bg-white/20 ring-2 ring-white/5" title="camera" />
        <div className="relative h-40 overflow-hidden text-[17px] font-medium leading-relaxed">
          <p className="text-white/30">Hey everyone, welcome back.</p>
          <p>Today I want to show you how I turned</p>
          <p>my notch into the best part of my screen.</p>
          <p className="italic text-[#ff9d7a]">[smile, look at camera]</p>
          <p className="text-white/50">Let&apos;s start with the teleprompter…</p>
          <div aria-hidden className="pointer-events-none absolute inset-x-0 bottom-0 h-12 bg-gradient-to-b from-transparent to-black" />
        </div>
        <div className="mt-4 flex items-center justify-between text-[11.5px] text-white/45">
          <span className="flex items-center gap-1.5">
            <span className="h-2 w-2 animate-pulse rounded-full bg-red-500" /> REC 02:41
          </span>
          <span>Voice pacing · on</span>
        </div>
      </div>
    </div>
  );
}

function Keycap({ label, glyph }: { label: string; glyph: string }) {
  return (
    <span className="flex h-20 w-20 flex-col items-start justify-between rounded-2xl bg-surface p-2.5 text-left shadow-[inset_0_-4px_0_rgba(0,0,0,0.08),0_10px_20px_-10px_rgba(0,0,0,0.3)] sm:h-24 sm:w-24">
      <span className="self-end text-[22px] font-semibold leading-none">{glyph}</span>
      <span className="text-[12px] font-medium text-fg/55">{label}</span>
    </span>
  );
}

function Circled({ children }: { children: React.ReactNode }) {
  return (
    <span className="relative inline-block">
      {children}
      <svg viewBox="0 0 220 70" preserveAspectRatio="none" className="scribble pointer-events-none absolute -inset-x-3 -inset-y-2 h-[calc(100%+16px)] w-[calc(100%+24px)] text-accent" aria-hidden>
        <path d="M120 8C60 4 10 14 8 34c-2 22 60 30 120 28 52-2 86-12 84-30C210 12 150 2 96 10" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" />
      </svg>
    </span>
  );
}

// ----- icons -----

function bigIcon(d: string) {
  return (
    <svg viewBox="0 0 24 24" className="h-12 w-12" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round" aria-hidden>
      <path d={d} />
    </svg>
  );
}

function smallIcon(d: string, cls = "h-[18px] w-[18px]") {
  return (
    <svg viewBox="0 0 24 24" className={cls} fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden>
      <path d={d} />
    </svg>
  );
}

const SparkIcon = () => smallIcon("M12 3v4m0 10v4M3 12h4m10 0h4M6 6l2.5 2.5m7 7L18 18M6 18l2.5-2.5m7-7L18 6");
const MicIcon = () => smallIcon("M12 3a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0V6a3 3 0 0 1 3-3Zm-7 8a7 7 0 0 0 14 0M12 18v3");
const StarIcon = () => smallIcon("m12 3 2.8 5.7 6.2.9-4.5 4.4 1.1 6.2L12 17.3 6.4 20.2l1.1-6.2L3 9.6l6.2-.9L12 3Z");
const TagIcon = () => smallIcon("M3 12V4a1 1 0 0 1 1-1h8l9 9-9 9-9-9Zm5-4h.01", "h-4 w-4");
const LockIcon = () => smallIcon("M6 11h12v10H6V11Zm2 0V7a4 4 0 0 1 8 0v4", "h-4 w-4");
const LaptopIcon = () => smallIcon("M4 6h16v10H4V6Zm-2 13h20", "h-4 w-4");
const Check = () => smallIcon("m5 12 5 5 9-10", "h-3.5 w-3.5");

function AppleIcon({ className = "" }: { className?: string }) {
  return (
    <svg viewBox="0 0 24 24" className={className} fill="currentColor" aria-hidden>
      <path d="M16.37 12.6c-.02-2.2 1.8-3.26 1.88-3.31-1.03-1.5-2.62-1.7-3.18-1.73-1.35-.14-2.64.8-3.33.8-.69 0-1.74-.78-2.86-.76-1.47.02-2.83.86-3.59 2.17-1.53 2.65-.39 6.58 1.1 8.73.73 1.05 1.6 2.23 2.73 2.19 1.1-.04 1.51-.71 2.84-.71 1.32 0 1.7.71 2.85.69 1.18-.02 1.93-1.07 2.65-2.13.84-1.22 1.18-2.4 1.2-2.46-.03-.01-2.3-.88-2.29-3.48ZM14.2 6.13c.6-.73 1.01-1.75.9-2.76-.87.04-1.92.58-2.54 1.31-.56.64-1.05 1.67-.92 2.66.97.08 1.96-.49 2.56-1.21Z" />
    </svg>
  );
}

function GitHubIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-4 w-4" fill="currentColor" aria-hidden>
      <path d="M12 2C6.48 2 2 6.58 2 12.25c0 4.53 2.87 8.37 6.84 9.73.5.1.68-.22.68-.49v-1.7c-2.78.62-3.37-1.37-3.37-1.37-.46-1.18-1.11-1.5-1.11-1.5-.91-.64.07-.62.07-.62 1 .07 1.53 1.06 1.53 1.06.9 1.57 2.35 1.12 2.92.85.09-.66.35-1.12.63-1.37-2.22-.26-4.56-1.14-4.56-5.07 0-1.12.39-2.04 1.03-2.76-.1-.26-.45-1.3.1-2.71 0 0 .84-.28 2.75 1.05A9.3 9.3 0 0 1 12 6.84c.85 0 1.71.12 2.51.34 1.91-1.33 2.75-1.05 2.75-1.05.55 1.41.2 2.45.1 2.71.64.72 1.03 1.64 1.03 2.76 0 3.94-2.34 4.8-4.57 5.06.36.32.68.94.68 1.9v2.82c0 .27.18.6.69.49A10.2 10.2 0 0 0 22 12.25C22 6.58 17.52 2 12 2Z" />
    </svg>
  );
}

// ----- content -----

type Feature = { title: [string, string]; body: string; icon: React.ReactNode; circle?: boolean };

const FEATURES: Feature[] = [
  { title: ["Now", "playing"], body: "Artwork, seekable progress and controls for Spotify and Apple Music.", icon: bigIcon("M9 18V5l12-2v13M9 18a3 3 0 1 1-6 0 3 3 0 0 1 6 0Zm12-2a3 3 0 1 1-6 0 3 3 0 0 1 6 0Z") },
  { title: ["Clipboard", "history"], body: "Your last 30 copies, pinning and click-to-paste.", icon: bigIcon("M9 4h6a1 1 0 0 1 1 1v1H8V5a1 1 0 0 1 1-1Zm-3 2h12v14a1 1 0 0 1-1 1H7a1 1 0 0 1-1-1V6Zm3 6h6m-6 4h4") },
  { title: ["Keep", "awake"], body: "For a while, forever, or while an app is running.", icon: bigIcon("M17 8h1a4 4 0 0 1 0 8h-1M3 8h14v9a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4V8Zm3-6v2m4-2v2m4-2v2") },
  { title: ["Quick", "notes"], body: "A searchable scratchpad with to-dos and reminders.", icon: bigIcon("M4 20h4L19 9l-4-4L4 16v4Zm9-13 4 4") },
  { title: ["Timers &", "Pomodoro"], body: "Countdowns and focus cycles with a chime.", icon: bigIcon("M12 8v5l3 2M12 21a8 8 0 1 0 0-16 8 8 0 0 0 0 16ZM9 2h6") },
  { title: ["Next", "meeting"], body: "One-click Join for Zoom, Meet and Teams.", icon: bigIcon("M8 2v4m8-4v4M3 10h18M5 4h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2Zm3 10h3") },
  { title: ["Live system", "stats"], body: "CPU, memory, GPU, network, disk and battery.", icon: bigIcon("M3 12h4l3-8 4 16 3-8h4") },
  { title: ["Under-camera", "teleprompter"], body: "Scripts scroll right below the lens.", icon: bigIcon("M4 6h16M4 10h16M4 14h10M4 18h7") },
  { title: ["Recording", "mode"], body: "Hidden from screen shares, with a take timer.", icon: bigIcon("M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6Zm0 6a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z") },
  { title: ["Push-to-talk", "voice"], body: "Hold ⌃⌥ (or a shortcut you pick), ask, and it gets done.", icon: bigIcon("M12 3a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0V6a3 3 0 0 1 3-3Zm-7 8a7 7 0 0 0 14 0M12 18v3") },
  { title: ["Three", "themes"], body: "Graphite, Coral and Sky accents.", icon: bigIcon("M12 21a9 9 0 1 1 9-9c0 2-1.5 3-3 3h-2a2 2 0 0 0-1 3.7c.6.4.4 2.3-3 2.3ZM7.5 11.5h.01M10 7.5h.01M15 7.5h.01") },
  { title: ["Free &", "open source"], body: "MIT licensed. Only voice requests leave your Mac.", icon: bigIcon("M13 2 4 14h7l-1 8 9-12h-7l1-8Z"), circle: true },
];

const SCREENS = [
  { src: "/screens/home.png", w: 1320, h: 754, title: "Home", alt: "Majoor's expanded notch on the Home tab: now playing with album art and controls, the next meeting with a Join button, a timer and the Keep Awake switch", caption: "Now playing, your next meeting, timers and Keep Awake in one glance." },
  { src: "/screens/stats.png", w: 1320, h: 850, title: "Stats", alt: "Majoor's expanded notch on the Stats tab: live per-core CPU, memory pressure, GPU, network, disk and battery health", caption: "Live CPU per core, memory pressure, GPU, network, disk and battery health." },
];

// Shown on the page and mirrored into the FAQPage JSON-LD, so keep them plain text.
const FAQS: { q: string; a: string }[] = [
  {
    q: "Is Majoor really free?",
    a: "Yes. Majoor is free and open source under the MIT license. There's no paid tier, no trial and no account. The only thing that can cost money is voice, which uses your own OpenAI key.",
  },
  {
    q: "Does it work on Intel Macs?",
    a: "Yes. Release builds are universal (Apple Silicon and Intel) and need macOS 14 or later. Intel Macs don't have a notch, so Majoor draws its own island at the top of the screen, as tall as the menu bar. It's mainly tested on an Apple Silicon MacBook Air with a notch.",
  },
  {
    q: "Does voice need an API key?",
    a: "Only voice does. Hold ⌃⌥ uses your own OpenAI key: Whisper turns speech into text and gpt-4o-mini decides what to do. You pay OpenAI directly, roughly $0.05–$0.15 a day at light use. Music, clipboard, notes, timers, stats and the teleprompter all work without a key, and only voice requests are sent to OpenAI.",
  },
  {
    q: "Is it safe to install? It's not notarized.",
    a: "Majoor is code-signed but not notarized by Apple yet, so macOS warns you the first time. Right-click Majoor → Open → confirm once (or click Open Anyway in System Settings → Privacy & Security). All of the source is on GitHub, so you can read it or build it yourself in Xcode. It asks for Microphone access for voice and Accessibility access for the ⌃⌥ shortcut.",
  },
  {
    q: "How is it different from NotchNook?",
    a: "NotchNook is a paid app. Majoor is free and open source, and adds an under-camera teleprompter, a recording mode that hides from screen shares, live system stats and push-to-talk voice. NotchNook has a file shelf for dragging files into the notch, which Majoor doesn't have.",
  },
];

function buildJsonLd({ downloadUrl, softwareVersion }: { downloadUrl: string; softwareVersion?: string }) {
  return {
    "@context": "https://schema.org",
    "@graph": [
      {
        "@type": "WebSite",
        "@id": `${SITE_URL}/#website`,
        url: `${SITE_URL}/`,
        name: "Majoor",
        description: "Majoor is the super notch for your Mac: a free, open-source MacBook notch app.",
        inLanguage: "en",
        publisher: { "@id": `${SITE_URL}/#person` },
        about: { "@id": `${SITE_URL}/#software` },
      },
      {
        "@type": "Person",
        "@id": `${SITE_URL}/#person`,
        name: "Vivek Chaudhari",
        url: "https://github.com/Vivek-Chaudhari30",
        sameAs: ["https://github.com/Vivek-Chaudhari30"],
      },
      {
        "@type": "SoftwareApplication",
        "@id": `${SITE_URL}/#software`,
        name: "Majoor",
        url: `${SITE_URL}/`,
        description:
          "A free MacBook notch app for macOS with now playing, keep awake, clipboard history, quick notes, timers and Pomodoro, next meeting, live system stats, an under-camera teleprompter and recording mode, plus push-to-talk voice on Control+Option.",
        applicationCategory: "UtilitiesApplication",
        operatingSystem: "macOS 14.0 or later",
        ...(softwareVersion ? { softwareVersion } : {}),
        downloadUrl,
        image: `${SITE_URL}/screens/home.png`,
        screenshot: [`${SITE_URL}/screens/home.png`, `${SITE_URL}/screens/stats.png`, `${SITE_URL}/screens/pill.png`],
        license: "https://opensource.org/licenses/MIT",
        isAccessibleForFree: true,
        offers: { "@type": "Offer", price: "0", priceCurrency: "USD" },
        author: { "@id": `${SITE_URL}/#person` },
        sameAs: [`https://github.com/${GITHUB_REPO}`],
      },
      {
        "@type": "FAQPage",
        "@id": `${SITE_URL}/#faq`,
        mainEntity: FAQS.map((f) => ({
          "@type": "Question",
          name: f.q,
          acceptedAnswer: { "@type": "Answer", text: f.a },
        })),
      },
    ],
  };
}

const EXAMPLES: [string, string][] = [
  ["Open gmail.com in Safari", "→ Safari opens Gmail"],
  ["What does API stand for?", "→ “Application Programming Interface.”"],
  ["Toggle dark mode", "→ theme flips"],
  ["My name is Vivek", "→ remembered, across reboots"],
  ["Lock my Mac", "→ screen locks"],
];
