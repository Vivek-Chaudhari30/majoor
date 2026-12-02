import Image from "next/image";
import Link from "next/link";
import { AppleIcon, JsonLd, SiteFooter, SiteHeader } from "./components";
import { AgentMockup, ShelfMockup } from "./mockups";
import { NotchDemo } from "./notch-demo";
import { Reveal } from "./reveal";
import { DEFINITION, GITHUB_REPO, SITE_URL, downloadInfo, formatBytes, getLatestRelease, type Release } from "./site";

export default async function Home() {
  const release = await getLatestRelease();
  const { dmg, zip, primary, downloadUrl, version, releasesUrl, releaseDate } = downloadInfo(release);
  const jsonLd = buildJsonLd({ downloadUrl, release, size: primary?.size });

  return (
    <div className="relative min-h-screen overflow-x-clip">
      <JsonLd data={jsonLd} />
      <SiteHeader downloadUrl={downloadUrl} version={version} releasesUrl={releasesUrl} />

      <main>
        {/* hero */}
        <section className="mx-auto flex w-full max-w-6xl flex-col items-center px-4 pt-14 text-center sm:px-6 sm:pt-20">
          <p className="rise mb-5 rounded-full bg-surface px-4 py-1.5 text-[13.5px] font-semibold text-fg/80">Free, open-source notch app for macOS</p>
          <h1 className="text-[52px] font-bold leading-[0.98] tracking-[-0.045em] sm:text-[84px] lg:text-[104px]">
            The <span className="marker">super notch</span>
            <br />
            for your Mac.
          </h1>
          <p className="rise mt-7 max-w-2xl text-pretty text-[17px] font-medium leading-relaxed text-fg/75 sm:text-[19px]" style={{ animationDelay: "0.12s" }}>
            {DEFINITION}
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
          <p className="rise mt-6 text-[13px] font-medium text-fg/70" style={{ animationDelay: "0.28s" }}>
            {version}
            {releaseDate && ` · released ${releaseDate}`} · macOS 14+ · Apple Silicon &amp; Intel · works on Macs without a notch · MIT licensed
          </p>
          <p className="rise mt-1 text-[13px] text-fg/70" style={{ animationDelay: "0.3s" }}>
            First launch needs one extra click.{" "}
            <Link href="/docs/install#first-open" className="inline-block py-1 font-semibold text-fg/85 underline underline-offset-2 hover:text-fg">
              2-minute install guide
            </Link>
          </p>

          <div className="rise mt-16 w-full sm:mt-20" style={{ animationDelay: "0.35s" }}>
            <NotchDemo version={version} />
          </div>
        </section>

        {/* feature grid */}
        <section id="features" className="mx-auto w-full max-w-6xl scroll-mt-24 px-4 pt-28 sm:px-6 sm:pt-36">
          <Reveal className="mx-auto max-w-3xl text-center">
            <h2 className="text-[40px] font-bold leading-[1.02] tracking-[-0.04em] sm:text-[64px]">
              Everything you need.
              <br />
              <span className="text-fg/50">Right where you look.</span>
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
                <p className="mt-2 max-w-[220px] text-[13.5px] leading-snug text-fg/70">{f.body}</p>
                {f.href && (
                  <Link href={f.href} className="mt-1 inline-block py-1 text-[13px] font-semibold text-accent hover:underline">
                    Learn more<span className="sr-only"> about {f.title.join(" ").replace("&", "and")}</span> →
                  </Link>
                )}
              </Reveal>
            ))}
          </ul>
          <p className="mt-16 text-center">
            <Link href="/features" className="btn-soft inline-flex items-center rounded-2xl px-5 py-3 text-[15px] font-semibold">
              See every feature →
            </Link>
          </p>
        </section>

        {/* agents spotlight */}
        <section className="mx-auto w-full max-w-6xl px-4 pt-32 sm:px-6 sm:pt-40">
          <Reveal>
            <div className="grid items-center gap-12 overflow-hidden rounded-[36px] bg-surface p-8 sm:p-14 lg:grid-cols-[1.05fr_1fr]">
              <div>
                <p className="font-hand text-[26px] text-accent">for people who code with agents</p>
                <h2 className="mt-1 text-[36px] font-bold leading-[1.02] tracking-[-0.04em] sm:text-[52px]">
                  Claude Code and Codex, <span className="marker">in your notch.</span>
                </h2>
                <p className="mt-5 text-[16px] leading-relaxed text-fg/75">
                  See every agent session at a glance: working, needs you or done. Allow, deny or answer Claude Code&apos;s permission prompts right
                  from the notch, and keep an eye on your 5-hour and weekly usage limits.
                </p>
                <ul className="mt-7 grid gap-3 text-[15px] font-semibold sm:grid-cols-2">
                  {["Allow ⏎ · Deny ⎋ from the notch", "Answer Claude's questions", "5-hour & weekly limits", "Quiet when you're already looking"].map((t) => (
                    <li key={t} className="flex items-center gap-2.5">
                      <span className="flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-ink text-ink-fg">
                        <Check />
                      </span>
                      {t}
                    </li>
                  ))}
                </ul>
                <div className="mt-7 flex flex-wrap gap-x-6 gap-y-1">
                  <Link href="/features/agent-alerts" className="inline-block py-1 text-[15px] font-semibold text-accent hover:underline">
                    How agent alerts work →
                  </Link>
                  <Link href="/docs/claude-code-setup" className="inline-block py-1 text-[15px] font-semibold text-accent hover:underline">
                    Set up the hooks →
                  </Link>
                </div>
              </div>
              <AgentMockup />
            </div>
          </Reveal>
        </section>

        {/* shelf spotlight */}
        <section className="mx-auto w-full max-w-6xl px-4 pt-32 sm:px-6 sm:pt-40">
          <Reveal>
            <div className="grid items-center gap-12 overflow-hidden rounded-[36px] bg-surface p-8 sm:p-14 lg:grid-cols-[1fr_1.05fr]">
              <ShelfMockup />
              <div className="lg:order-first">
                <p className="font-hand text-[26px] text-accent">a parking spot for files</p>
                <h2 className="mt-1 text-[36px] font-bold leading-[1.02] tracking-[-0.04em] sm:text-[52px]">
                  Drop it on the <span className="marker">notch.</span>
                </h2>
                <p className="mt-5 text-[16px] leading-relaxed text-fg/75">
                  Park files, images, links or text in the notch, then drag them out wherever they belong, AirDrop them or Quick Look them. Files you
                  already have are only referenced, so the shelf stays under 1 GB and clears itself after a day.
                </p>
                <ul className="mt-7 grid gap-3 text-[15px] font-semibold sm:grid-cols-2">
                  {["Drag out to any app", "One-click AirDrop", "Space for Quick Look", "1 GB cap, auto-expiry"].map((t) => (
                    <li key={t} className="flex items-center gap-2.5">
                      <span className="flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-ink text-ink-fg">
                        <Check />
                      </span>
                      {t}
                    </li>
                  ))}
                </ul>
                <Link href="/features/file-shelf" className="mt-7 inline-block py-1 text-[15px] font-semibold text-accent hover:underline">
                  More about the file shelf →
                </Link>
              </div>
            </div>
          </Reveal>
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
                    <Image src={sc.src} alt={sc.alt} width={sc.w} height={sc.h} sizes="(min-width: 1024px) 560px, 100vw" className="h-auto w-full rounded-[18px]" />
                  </div>
                  <figcaption className="mt-4 px-2 text-[15px] text-fg/70">
                    <span className="font-bold text-fg">{sc.title}.</span> {sc.caption}
                  </figcaption>
                </figure>
              </Reveal>
            ))}
          </div>
          <Reveal className="mx-auto mt-14 max-w-xl">
            <figure className="flex flex-col items-center gap-4">
              <Image src="/screens/pill.png" alt="Majoor's closed notch on a MacBook, showing the song that's playing on the left and live CPU and RAM usage on the right" width={908} height={64} sizes="(min-width: 640px) 576px, 100vw" className="float h-auto w-full" />
              <figcaption className="text-center text-[15px] text-fg/70">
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
                <p className="mt-5 text-[16px] leading-relaxed text-fg/70">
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
                <Link href="/features/teleprompter" className="mt-7 inline-block py-1 text-[15px] font-semibold text-accent hover:underline">
                  More about the teleprompter →
                </Link>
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
              Hold. Talk. <span className="text-fg/50">Done.</span>
            </h2>
            <p className="mx-auto mt-5 max-w-xl text-[17px] leading-relaxed text-fg/70">
              Push-to-talk, no wake word, no always-on mic. Majoor opens what you asked for, answers your question, or remembers what you
              told it. Add ⇧ Shift and it types your words into any text field instead.
            </p>
          </Reveal>

          <div className="mx-auto mt-14 flex max-w-2xl flex-col gap-4">
            {EXAMPLES.map(([said, did], i) => (
              <Reveal key={said} delay={i * 60} className={`flex flex-col gap-1.5 ${i % 2 ? "items-end" : "items-start"}`}>
                <span className="rounded-[22px] bg-ink px-5 py-3 text-[16px] font-semibold text-ink-fg">“{said}”</span>
                <span className="px-3 font-hand text-[21px] text-fg/70">{did}</span>
              </Reveal>
            ))}
          </div>
          <p className="mt-10 text-center text-[13px] text-fg/70">Voice uses your own OpenAI key · roughly $0.05–$0.15 a day at light use</p>
          <p className="mt-3 text-center">
            <Link href="/features/voice" className="inline-block py-1 text-[15px] font-semibold text-accent hover:underline">
              Everything you can say →
            </Link>
          </p>
        </section>

        {/* install */}
        <section className="mx-auto w-full max-w-6xl px-4 pt-32 sm:px-6 sm:pt-40">
          <Reveal className="text-center">
            <h2 className="text-[40px] font-bold leading-[1.02] tracking-[-0.04em] sm:text-[64px]">Up and running in a minute.</h2>
          </Reveal>
          <ol className="mx-auto mt-14 grid max-w-5xl gap-5 sm:grid-cols-3">
            {[
              ["Download", "Grab the DMG, open it, and drag Majoor into Applications."],
              ["Allow it once", "macOS blocks the first launch (not notarized yet). Click Done, then Open Anyway in System Settings → Privacy & Security."],
              ["Grant access", "Onboarding walks you through Microphone and Accessibility. Add a key for voice, or skip it."],
            ].map(([t, b], i) => (
              <Reveal as="li" key={t} delay={i * 100} className="rounded-[28px] bg-surface p-7">
                <span className="flex h-10 w-10 items-center justify-center rounded-2xl bg-ink text-[17px] font-bold text-ink-fg">{i + 1}</span>
                <h3 className="mt-5 text-[21px] font-bold tracking-tight">{t}</h3>
                <p className="mt-2 text-[15px] leading-relaxed text-fg/70">{b}</p>
              </Reveal>
            ))}
          </ol>
          <p className="mt-8 text-center">
            <Link href="/docs/install" className="inline-block py-1 text-[15px] font-semibold text-accent hover:underline">
              Full install guide and troubleshooting →
            </Link>
          </p>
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
                    <span aria-hidden className="text-[22px] leading-none text-fg/70 transition-transform duration-300 group-open:rotate-45">+</span>
                  </summary>
                  <p className="mt-3 text-[15px] leading-relaxed text-fg/70">{f.a}</p>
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
            <p className="mt-4 flex items-center gap-1.5 text-[13px] font-medium text-fg/70">
              <LaptopIcon /> macOS 14 or later · Apple Silicon &amp; Intel
              {primary && ` · ${formatBytes(primary.size)}`}
            </p>
            {dmg && zip && (
              <a href={zip.browser_download_url} className="mt-1 inline-block py-1.5 text-[13px] text-fg/70 underline-offset-2 hover:text-fg hover:underline">
                or get the .zip
              </a>
            )}
            <Link href="/docs/install#first-open" className="mt-1 inline-block py-1.5 text-[13px] font-semibold text-fg/80 underline underline-offset-2 hover:text-fg">
              First launch needs one extra click: see the install guide
            </Link>
          </Reveal>
        </section>
      </main>

      <SiteFooter />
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
      <span className="text-[12px] font-medium text-fg/70">{label}</span>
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

const StarIcon = () => smallIcon("m12 3 2.8 5.7 6.2.9-4.5 4.4 1.1 6.2L12 17.3 6.4 20.2l1.1-6.2L3 9.6l6.2-.9L12 3Z");
const LaptopIcon = () => smallIcon("M4 6h16v10H4V6Zm-2 13h20", "h-4 w-4");
const Check = () => smallIcon("m5 12 5 5 9-10", "h-3.5 w-3.5");

// ----- content -----

type Feature = { title: [string, string]; body: string; icon: React.ReactNode; circle?: boolean; href?: string };

const FEATURES: Feature[] = [
  { title: ["Claude Code", "& Codex"], body: "Agent status in the notch. Approve prompts and watch usage limits.", icon: bigIcon("m8 9-3 3 3 3m8-6 3 3-3 3m-5 4 2-14"), href: "/features/agent-alerts" },
  { title: ["File", "shelf"], body: "Drop files, links or text on the notch. Drag out, AirDrop, Quick Look.", icon: bigIcon("M3 7h18M5 7v12a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V7M9 11h6M7 3h10l2 4H5l2-4Z"), href: "/features/file-shelf" },
  { title: ["Now", "playing"], body: "Artwork, seekable progress and controls for Spotify and Apple Music.", icon: bigIcon("M9 18V5l12-2v13M9 18a3 3 0 1 1-6 0 3 3 0 0 1 6 0Zm12-2a3 3 0 1 1-6 0 3 3 0 0 1 6 0Z") },
  { title: ["Clipboard", "history"], body: "Your last 30 copies, pinning and click-to-paste.", icon: bigIcon("M9 4h6a1 1 0 0 1 1 1v1H8V5a1 1 0 0 1 1-1Zm-3 2h12v14a1 1 0 0 1-1 1H7a1 1 0 0 1-1-1V6Zm3 6h6m-6 4h4") },
  { title: ["Keep", "awake"], body: "For a while, forever, or while an app is running.", icon: bigIcon("M17 8h1a4 4 0 0 1 0 8h-1M3 8h14v9a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4V8Zm3-6v2m4-2v2m4-2v2") },
  { title: ["Notes &", "to-dos"], body: "A searchable scratchpad, plus to-dos with reminders that drop out of the notch.", icon: bigIcon("M4 20h4L19 9l-4-4L4 16v4Zm9-13 4 4") },
  { title: ["Timers &", "Pomodoro"], body: "Countdowns and focus cycles with a chime.", icon: bigIcon("M12 8v5l3 2M12 21a8 8 0 1 0 0-16 8 8 0 0 0 0 16ZM9 2h6") },
  { title: ["Next", "meeting"], body: "One-click Join for Zoom, Meet, Teams and Webex.", icon: bigIcon("M8 2v4m8-4v4M3 10h18M5 4h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2Zm3 10h3") },
  { title: ["Live system", "stats"], body: "CPU, memory, GPU, network, disk and battery.", icon: bigIcon("M3 12h4l3-8 4 16 3-8h4") },
  { title: ["Under-camera", "teleprompter"], body: "Scripts scroll right below the lens.", icon: bigIcon("M4 6h16M4 10h16M4 14h10M4 18h7"), href: "/features/teleprompter" },
  { title: ["Recording", "mode"], body: "Hidden from screen shares, with a take timer.", icon: bigIcon("M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6Zm0 6a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z") },
  { title: ["Push-to-talk", "voice"], body: "Hold ⌃⌥ (or a shortcut you pick), ask, and it gets done.", icon: bigIcon("M12 3a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0V6a3 3 0 0 1 3-3Zm-7 8a7 7 0 0 0 14 0M12 18v3"), href: "/features/voice" },
  { title: ["Updates", "itself"], body: "Checks daily, verifies the signature, one click to install.", icon: bigIcon("M20 11a8 8 0 1 0-2.3 5.7M20 4v7h-7") },
  { title: ["Three", "themes"], body: "Graphite, Coral and Sky accents.", icon: bigIcon("M12 21a9 9 0 1 1 9-9c0 2-1.5 3-3 3h-2a2 2 0 0 0-1 3.7c.6.4.4 2.3-3 2.3ZM7.5 11.5h.01M10 7.5h.01M15 7.5h.01") },
  { title: ["No Dock,", "no menu bar"], body: "Majoor lives only in the notch, on every display.", icon: bigIcon("M3 5h18v12H3V5Zm6 0v1a3 3 0 0 0 6 0V5M8 21h8") },
  { title: ["Free &", "open source"], body: "MIT licensed. Only voice requests leave your Mac.", icon: bigIcon("M13 2 4 14h7l-1 8 9-12h-7l1-8Z"), circle: true },
];

const SCREENS = [
  { src: "/screens/home.png", w: 1320, h: 754, title: "Home", alt: "Majoor's expanded notch on the Home tab: now playing with album art and controls, the next meeting with a Join button, a timer and the Keep Awake switch", caption: "Now playing, your next meeting, timers and Keep Awake in one glance." },
  { src: "/screens/stats.png", w: 1320, h: 850, title: "Stats", alt: "Majoor's expanded notch on the Stats tab: live per-core CPU, memory pressure, GPU, network, disk and battery health", caption: "Live CPU per core, memory pressure, GPU, network, disk and battery health." },
];

// Shown on the page and mirrored into the FAQPage JSON-LD, so keep them plain text.
const FAQS: { q: string; a: string }[] = [
  {
    q: "What is Majoor?",
    a: "Majoor is a free, open-source notch app for macOS 14 and later. It turns the MacBook notch into a small island with now playing, a file shelf, clipboard history, notes and to-dos, timers, your next meeting, live system stats, an under-camera teleprompter, live Claude Code and Codex agent status, and a push-to-talk voice assistant (Control+Option by default). It has no Dock or menu-bar icon.",
  },
  {
    q: "Is Majoor really free?",
    a: "Yes. Majoor is free and open source under the MIT license. There's no paid tier, no trial and no account. The only thing that can cost money is voice, which uses your own OpenAI key.",
  },
  {
    q: "Can Majoor show my Claude Code or Codex sessions?",
    a: "Yes. The Agents tab shows every Claude Code and Codex session as working, needs you or done. Claude Code permission prompts and questions appear in the notch, where you can allow, always allow, deny with a reason or type an answer, while Claude's own prompt stays up too. An optional meter shows your 5-hour and weekly usage limits. Connecting adds hooks to ~/.claude/settings.json and ~/.codex/hooks.json (with a backup), and Disconnect removes them.",
  },
  {
    q: "Does Majoor have a file shelf?",
    a: "Yes, since v1.6.0. Drop files, folders, images, links or text on the notch, then drag them out, AirDrop them, share them or open them in Quick Look. Files you already have are referenced instead of copied, copies are capped at 1 GB and 100 items, and items expire after a day by default.",
  },
  {
    q: "Does it work on Intel Macs or Macs without a notch?",
    a: "Yes. Release builds are universal (Apple Silicon and Intel) and need macOS 14 or later. On Macs and displays without a notch, Majoor draws its own island at the top of the screen, as tall as the menu bar. It's mainly tested on an Apple Silicon MacBook Air with a notch.",
  },
  {
    q: "Does voice need an API key, and what is sent to OpenAI?",
    a: "Only voice needs a key. Holding the push-to-talk shortcut (Control+Option by default) uses your own OpenAI key: gpt-4o-mini-transcribe turns your speech into text, gpt-4o-mini decides what to do, and gpt-4o-mini-tts speaks the short reply. So the audio of the request, the transcript and the reply text go to OpenAI, and nothing else. You pay OpenAI directly, roughly $0.05 to $0.15 a day at light use. Music, the shelf, clipboard, notes, timers, stats, agent alerts and the teleprompter all work without a key.",
  },
  {
    q: "Is it safe to install? It's not notarized.",
    a: "Majoor is code-signed but not notarized by Apple yet, so macOS warns you the first time. Click Done on the warning, then Open Anyway in System Settings → Privacy & Security and confirm. You only do this once; the install guide has screenshots of every step. All of the source is on GitHub, so you can read it or build it yourself in Xcode. It asks for Microphone access for voice and Accessibility access for the push-to-talk shortcut.",
  },
  {
    q: "How is it different from NotchNook?",
    a: "NotchNook is a paid app ($25 lifetime or a monthly plan). Majoor is free and open source, has a file shelf with AirDrop too, and adds an under-camera teleprompter, a recording mode that hides from screen shares, live system stats, push-to-talk voice and live Claude Code and Codex agent status. NotchNook is older and more polished.",
  },
  {
    q: "Can Majoor type what I say (dictation)?",
    a: "Yes. Hold the push-to-talk shortcut plus Shift (Control+Option+Shift by default) and Majoor types your words into the text field you're in, in any app. Dictation only transcribes and pastes, so nothing is opened or run, and it never types into password fields. It uses the same OpenAI key as voice.",
  },
  {
    q: "What are the alternatives to Majoor?",
    a: "The best-known notch apps are NotchNook (paid), Boring Notch (free and open source) and Alcove (paid). Majoor is free and open source like Boring Notch, and adds live Claude Code and Codex status, an under-camera teleprompter and push-to-talk voice. The compare page lists the differences side by side.",
  },
  {
    q: "Does Majoor update itself?",
    a: "Yes. Since v1.5.0 Majoor checks for a new version once a day, downloads it quietly and verifies its signature. An Update now button appears in the Home tab; otherwise the update installs the next time Majoor quits.",
  },
];

function buildJsonLd({ downloadUrl, release, size }: { downloadUrl: string; release: Release | null; size?: number }) {
  return {
    "@context": "https://schema.org",
    "@graph": [
      {
        "@type": "WebPage",
        "@id": `${SITE_URL}/#webpage`,
        url: `${SITE_URL}/`,
        name: "Majoor: Free MacBook Notch App with Music, Timers & Voice",
        isPartOf: { "@id": `${SITE_URL}/#website` },
        about: { "@id": `${SITE_URL}/#software` },
        inLanguage: "en",
        dateModified: "2026-12-02",
      },
      {
        "@type": "WebSite",
        "@id": `${SITE_URL}/#website`,
        url: `${SITE_URL}/`,
        name: "Majoor",
        description: DEFINITION,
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
        alternateName: "Majoor notch app",
        url: `${SITE_URL}/`,
        description: DEFINITION,
        applicationCategory: "UtilitiesApplication",
        applicationSubCategory: "Notch app",
        operatingSystem: "macOS 14.0 or later",
        processorRequirements: "Apple Silicon or Intel (universal)",
        featureList: [
          "Claude Code and Codex agent status, permission prompts and usage limits",
          "File shelf with drag out, AirDrop and Quick Look",
          "Now playing for Spotify and Apple Music",
          "Clipboard history",
          "Quick notes, to-dos and reminders",
          "Timers and Pomodoro",
          "Next meeting with one-click Join",
          "Keep awake",
          "Live system stats",
          "Under-camera teleprompter with voice pacing",
          "Recording mode hidden from screen sharing",
          "Push-to-talk voice assistant (Control+Option by default)",
          "Automatic updates",
        ],
        ...(release
          ? {
              softwareVersion: release.tag_name.replace(/^v/, ""),
              datePublished: release.published_at.slice(0, 10),
              releaseNotes: release.html_url,
            }
          : {}),
        ...(size ? { fileSize: `${Math.round(size / 1024 / 1024)}MB` } : {}),
        downloadUrl,
        installUrl: downloadUrl,
        image: `${SITE_URL}/screens/home.png`,
        screenshot: [`${SITE_URL}/screens/home.png`, `${SITE_URL}/screens/stats.png`, `${SITE_URL}/screens/prompter.png`, `${SITE_URL}/screens/pill.png`],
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
