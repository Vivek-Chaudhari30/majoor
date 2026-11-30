import Image from "next/image";

const GITHUB_REPO = "Vivek-Chaudhari30/my_majoor";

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

  return (
    <div className="relative min-h-screen overflow-x-hidden">
      {/* ambient glow */}
      <div
        aria-hidden
        className="pointer-events-none absolute inset-x-0 top-0 -z-10 mx-auto h-[820px] max-w-6xl blur-3xl"
        style={{
          background:
            "radial-gradient(55% 55% at 50% 10%, rgba(0,194,255,0.22) 0%, rgba(0,102,255,0.10) 45%, transparent 80%)",
        }}
      />

      {/* nav */}
      <header className="sticky top-0 z-20 border-b border-white/[0.06] bg-[#06060a]/70 backdrop-blur-xl">
        <div className="mx-auto flex h-14 w-full max-w-6xl items-center justify-between px-4 sm:px-6">
          <a href="#" className="flex items-center gap-2.5">
            <Image src="/icon.svg" alt="" width={24} height={24} />
            <span className="text-[15px] font-semibold tracking-tight">Majoor</span>
          </a>
          <nav className="flex items-center gap-1 text-sm text-white/65">
            <a href="#features" className="hidden rounded-md px-3 py-1.5 hover:text-white sm:block">
              Features
            </a>
            <a href="#install" className="hidden rounded-md px-3 py-1.5 hover:text-white sm:block">
              Install
            </a>
            <a
              href={`https://github.com/${GITHUB_REPO}`}
              target="_blank"
              rel="noopener noreferrer"
              className="rounded-md px-3 py-1.5 hover:text-white"
            >
              GitHub
            </a>
            <a
              href={downloadUrl}
              className="ml-1 rounded-full bg-white px-3.5 py-1.5 text-[13px] font-medium text-black hover:bg-white/90"
            >
              Download
            </a>
          </nav>
        </div>
      </header>

      <main className="mx-auto w-full max-w-6xl px-4 sm:px-6">
        {/* hero */}
        <section className="flex flex-col items-center pt-16 text-center sm:pt-24">
          <a
            href={release?.html_url ?? `https://github.com/${GITHUB_REPO}/releases`}
            target="_blank"
            rel="noopener noreferrer"
            className="mb-8 inline-flex items-center gap-2 rounded-full border border-white/10 bg-white/[0.04] px-3 py-1 text-xs text-white/70 hover:bg-white/[0.07]"
          >
            <span className="h-1.5 w-1.5 rounded-full bg-cyan-400" />
            {version}{" "}— teleprompter &amp; recording mode
            <span className="text-white/40">→</span>
          </a>

          <h1 className="max-w-3xl text-[44px] font-semibold leading-[1.05] tracking-[-0.03em] sm:text-7xl">
            Your notch,{" "}
            <span className="bg-gradient-to-r from-cyan-300 via-sky-400 to-blue-500 bg-clip-text text-transparent">
              put to work.
            </span>
          </h1>

          <p className="mt-6 max-w-xl text-pretty text-base leading-7 text-white/60 sm:text-lg">
            Music, clipboard history, notes, timers, your next meeting, live CPU and RAM, and a teleprompter — all in the notch you
            already stare at. Plus a voice assistant on <Kbd>⌃</Kbd>
            <Kbd>⌥</Kbd>.
          </p>

          <div className="mt-9 flex flex-col items-center gap-3 sm:flex-row">
            <a
              href={downloadUrl}
              className="inline-flex h-12 items-center gap-2.5 rounded-full bg-gradient-to-b from-cyan-400 to-blue-600 px-7 text-[15px] font-semibold text-white shadow-[0_12px_40px_-12px_rgba(0,170,255,0.8),inset_0_1px_0_rgba(255,255,255,0.25)] transition-transform hover:scale-[1.02] active:scale-[0.99]"
            >
              <AppleIcon />
              Download for macOS
            </a>
            <a
              href={`https://github.com/${GITHUB_REPO}`}
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex h-12 items-center gap-2 rounded-full border border-white/12 px-6 text-[15px] font-medium text-white/85 hover:bg-white/[0.05]"
            >
              <GitHubIcon />
              Star on GitHub
            </a>
          </div>

          <p className="mt-4 text-xs text-white/40">
            Free &amp; open source · macOS 14+ · Apple Silicon &amp; Intel
            {primary && ` · ${formatBytes(primary.size)} ${dmg ? "DMG" : "zip"}`}
          </p>

          <NotchMockup />
        </section>

        {/* features */}
        <section id="features" className="scroll-mt-20 pt-28">
          <SectionHeading
            eyebrow="The notch island"
            title="Hover the notch. Everything's there."
            body="The pill expands into Home, Clipboard and Stats on one side of the notch and Notes, Prompter and Record on the other, and follows whichever display your cursor is on. No API key, nothing leaves your Mac."
          />
          <div className="mt-12 grid grid-cols-1 gap-px overflow-hidden rounded-3xl border border-white/[0.08] bg-white/[0.08] sm:grid-cols-2 lg:grid-cols-3">
            {NOTCH_FEATURES.map((f) => (
              <div key={f.title} className="bg-[#0a0a10] p-6 transition-colors hover:bg-[#0e0e16]">
                <div className="mb-4 flex h-9 w-9 items-center justify-center rounded-xl border border-white/10 bg-white/[0.04] text-cyan-300">
                  {f.icon}
                </div>
                <h3 className="text-[15px] font-semibold">{f.title}</h3>
                <p className="mt-1.5 text-[13.5px] leading-relaxed text-white/55">{f.body}</p>
              </div>
            ))}
          </div>
        </section>

        {/* real screenshots */}
        <section className="pt-20">
          <div className="grid gap-6 lg:grid-cols-2">
            {SCREENS.map((sc) => (
              <figure key={sc.src} className="flex flex-col gap-3">
                <div className="overflow-hidden rounded-3xl border border-white/[0.08] bg-white/[0.02] p-3 sm:p-4">
                  <Image src={sc.src} alt={sc.alt} width={sc.w} height={sc.h} className="h-auto w-full" />
                </div>
                <figcaption className="px-1 text-[13.5px] text-white/55">
                  <span className="font-medium text-white/85">{sc.title}.</span> {sc.caption}
                </figcaption>
              </figure>
            ))}
          </div>
          <figure className="mx-auto mt-8 flex max-w-xl flex-col items-center gap-3">
            <Image src="/screens/pill.png" alt="Closed notch showing the song playing and CPU / RAM" width={908} height={64} className="h-auto w-full" />
            <figcaption className="text-center text-[13.5px] text-white/55">
              <span className="font-medium text-white/85">Always show CPU and RAM.</span> One switch puts a live readout on the closed notch.
            </figcaption>
          </figure>
        </section>

        {/* teleprompter spotlight */}
        <section className="pt-28">
          <div className="grid items-center gap-10 rounded-3xl border border-white/[0.08] bg-gradient-to-b from-white/[0.04] to-transparent p-6 sm:p-10 lg:grid-cols-2">
            <div>
              <p className="text-xs font-medium uppercase tracking-[0.18em] text-cyan-300/80">For creators</p>
              <h2 className="mt-3 text-3xl font-semibold tracking-tight sm:text-4xl">
                A teleprompter right under your camera.
              </h2>
              <p className="mt-4 text-[15px] leading-relaxed text-white/60">
                Play any note as scrolling text in the notch, so your eyes stay on the lens. Turn on voice pacing and
                it only scrolls while you talk. Recording mode hides the notch from screen shares and recordings and
                times your take.
              </p>
              <ul className="mt-6 space-y-2 text-[14px] text-white/70">
                {[
                  "3-2-1 countdown, speed, size and font controls",
                  "[Stage directions] in orange italics",
                  "Voice pacing checks mic level on-device only",
                  "Invisible to Zoom, Meet, QuickTime and OBS",
                ].map((t) => (
                  <li key={t} className="flex gap-2.5">
                    <Check />
                    {t}
                  </li>
                ))}
              </ul>
            </div>
            <PrompterMockup />
          </div>
        </section>

        {/* voice */}
        <section className="pt-28">
          <SectionHeading
            eyebrow="Voice"
            title="Hold ⌃⌥ and just say it."
            body="Push-to-talk, no wake word, no always-on mic. Majoor opens what you asked for, answers your question, or remembers what you told it."
          />
          <div className="mx-auto mt-12 max-w-3xl overflow-hidden rounded-2xl border border-white/[0.08] bg-white/[0.02]">
            <ul className="divide-y divide-white/[0.06] text-[14px]">
              {EXAMPLES.map(([said, did]) => (
                <li key={said} className="flex flex-col gap-1 px-5 py-3.5 sm:flex-row sm:items-center sm:justify-between">
                  <span className="text-white/90">“{said}”</span>
                  <span className="font-mono text-[12.5px] text-white/45">{did}</span>
                </li>
              ))}
            </ul>
          </div>
          <p className="mt-4 text-center text-xs text-white/40">
            Voice uses your own OpenAI key · roughly $0.05–$0.15 a day at light use
          </p>
        </section>

        {/* install */}
        <section id="install" className="scroll-mt-20 pt-28">
          <SectionHeading eyebrow="Install" title="Up and running in a minute." />
          <ol className="mx-auto mt-12 grid max-w-4xl gap-4 sm:grid-cols-3">
            {[
              ["Download", "Grab the DMG, open it, and drag Majoor into Applications."],
              ["Open once", "Right-click Majoor → Open → confirm. It's signed but not notarized yet."],
              ["Grant access", "Onboarding walks you through Microphone and Accessibility. Add a key for voice."],
            ].map(([t, b], i) => (
              <li key={t} className="rounded-2xl border border-white/[0.08] bg-white/[0.02] p-6">
                <span className="font-mono text-xs text-cyan-300">0{i + 1}</span>
                <h3 className="mt-2 text-[15px] font-semibold">{t}</h3>
                <p className="mt-1.5 text-[13.5px] leading-relaxed text-white/55">{b}</p>
              </li>
            ))}
          </ol>
        </section>

        {/* final cta */}
        <section className="flex flex-col items-center py-28 text-center">
          <Image src="/icon.svg" alt="" width={72} height={72} className="drop-shadow-[0_16px_40px_rgba(0,180,255,0.4)]" />
          <h2 className="mt-6 text-3xl font-semibold tracking-tight sm:text-4xl">Give your notch a job.</h2>
          <a
            href={downloadUrl}
            className="mt-8 inline-flex h-12 items-center gap-2.5 rounded-full bg-white px-7 text-[15px] font-semibold text-black hover:bg-white/90"
          >
            <AppleIcon />
            Download {version}
          </a>
          {dmg && zip && (
            <a href={zip.browser_download_url} className="mt-3 text-xs text-white/40 underline-offset-2 hover:text-white/70 hover:underline">
              or get the .zip
            </a>
          )}
        </section>
      </main>

      <footer className="border-t border-white/[0.06]">
        <div className="mx-auto flex w-full max-w-6xl flex-col items-center justify-between gap-3 px-4 py-8 text-sm text-white/45 sm:flex-row sm:px-6">
          <span>
            Built by{" "}
            <a href="https://github.com/Vivek-Chaudhari30" target="_blank" rel="noopener noreferrer" className="text-white/70 hover:text-cyan-300">
              Vivek Chaudhari
            </a>{" "}
            · MIT
          </span>
          <div className="flex gap-5">
            <a href={`https://github.com/${GITHUB_REPO}/releases`} target="_blank" rel="noopener noreferrer" className="hover:text-white">
              Releases
            </a>
            <a href={`https://github.com/${GITHUB_REPO}#privacy`} target="_blank" rel="noopener noreferrer" className="hover:text-white">
              Privacy
            </a>
            <a href={`https://github.com/${GITHUB_REPO}`} target="_blank" rel="noopener noreferrer" className="hover:text-white">
              Source
            </a>
          </div>
        </div>
      </footer>
    </div>
  );
}

// ----- mockups -----

function NotchMockup() {
  return (
    <div className="relative mt-16 w-full max-w-4xl sm:mt-20">
      {/* screen */}
      <div className="relative overflow-hidden rounded-t-[22px] border border-b-0 border-white/10 bg-gradient-to-br from-[#1b2a4a] via-[#2a1f4d] to-[#0d3b4f] px-3 pt-0 pb-14 sm:pb-24">
        {/* menu bar */}
        <div className="flex h-7 items-center justify-between px-2 text-[11px] text-white/70">
          <span className="font-semibold"></span>
          <span className="hidden sm:inline">Sun 1:14</span>
        </div>
        {/* expanded island */}
        <div className="relative mx-auto -mt-7 w-full max-w-[520px] rounded-b-[28px] bg-black px-4 pt-3 pb-4 text-left shadow-[0_30px_60px_-20px_rgba(0,0,0,0.8)] sm:px-5">
          <div className="flex items-center justify-between">
            <div className="flex gap-1">
              {["Home", "Clipboard", "Stats", "Notes", "Prompter"].map((t, i) => (
                <span
                  key={t}
                  className={`rounded-full px-2.5 py-1 text-[10.5px] ${i === 0 ? "bg-white/12 text-white" : "text-white/45"}`}
                >
                  {t}
                </span>
              ))}
            </div>
            <span className="orb-breathe h-2.5 w-2.5 rounded-full bg-[radial-gradient(circle_at_40%_35%,#7fe3ff,#00c2ff_45%,#0066ff)] shadow-[0_0_10px_#00c2ff]" />
          </div>

          <div className="mt-3 grid grid-cols-1 gap-2.5 sm:grid-cols-[1.4fr_1fr]">
            {/* now playing */}
            <div className="flex items-center gap-3 rounded-2xl bg-white/[0.06] p-2.5">
              <div className="h-11 w-11 shrink-0 rounded-lg bg-gradient-to-br from-orange-400 via-pink-500 to-violet-600" />
              <div className="min-w-0 flex-1">
                <div className="truncate text-[12px] font-medium text-white">Midnight Drive</div>
                <div className="truncate text-[10.5px] text-white/45">Spotify</div>
                <div className="mt-1.5 h-1 rounded-full bg-white/10">
                  <div className="h-1 w-2/5 rounded-full bg-white/70" />
                </div>
              </div>
              <div className="flex h-5 items-end gap-[3px]">
                {[0, 0.2, 0.4, 0.1].map((d) => (
                  <span key={d} className="eq-bar w-[3px] rounded-full bg-cyan-300" style={{ height: "100%", animationDelay: `${d}s` }} />
                ))}
              </div>
            </div>
            {/* meeting + timer */}
            <div className="grid grid-cols-2 gap-2.5">
              <div className="rounded-2xl bg-white/[0.06] p-2.5">
                <div className="text-[10px] text-white/45">In 8 min</div>
                <div className="truncate text-[11.5px] font-medium text-white">Design sync</div>
                <span className="mt-1.5 inline-block rounded-full bg-blue-500 px-2 py-0.5 text-[9.5px] font-medium text-white">Join</span>
              </div>
              <div className="rounded-2xl bg-white/[0.06] p-2.5">
                <div className="text-[10px] text-white/45">Focus</div>
                <div className="font-mono text-[17px] font-medium tabular-nums text-emerald-300">24:12</div>
              </div>
            </div>
          </div>

          <div className="mt-2.5 flex flex-wrap gap-1.5">
            <Chip on>Keep awake · 1h</Chip>
            <Chip>Recording mode</Chip>
          </div>
        </div>
      </div>
      {/* fade into page */}
      <div aria-hidden className="pointer-events-none absolute inset-x-0 bottom-0 h-32 bg-gradient-to-b from-transparent to-[#06060a]" />
    </div>
  );
}

function PrompterMockup() {
  return (
    <div className="relative mx-auto w-full max-w-md">
      <div className="mx-auto w-[88%] rounded-b-[26px] bg-black px-5 pt-4 pb-5 shadow-[0_30px_60px_-20px_rgba(0,0,0,0.9)] ring-1 ring-white/10">
        <div className="mx-auto mb-3 h-1.5 w-1.5 rounded-full bg-white/20" title="camera" />
        <div className="relative h-36 overflow-hidden text-[15px] leading-relaxed">
          <p className="text-white/30">Hey everyone, welcome back.</p>
          <p className="text-white">Today I want to show you how I turned my notch</p>
          <p className="text-white">into the most useful part of my screen.</p>
          <p className="italic text-orange-400">[smile, look at camera]</p>
          <p className="text-white/50">Let&apos;s start with the teleprompter…</p>
          <div aria-hidden className="pointer-events-none absolute inset-x-0 bottom-0 h-10 bg-gradient-to-b from-transparent to-black" />
        </div>
        <div className="mt-3 flex items-center justify-between text-[10.5px] text-white/45">
          <span className="flex items-center gap-1.5">
            <span className="h-1.5 w-1.5 rounded-full bg-red-500" /> REC 02:41
          </span>
          <span>Voice pacing · on</span>
        </div>
      </div>
    </div>
  );
}

// ----- shared bits -----

function SectionHeading({ eyebrow, title, body }: { eyebrow: string; title: string; body?: string }) {
  return (
    <div className="mx-auto max-w-2xl text-center">
      <p className="text-xs font-medium uppercase tracking-[0.18em] text-cyan-300/80">{eyebrow}</p>
      <h2 className="mt-3 text-3xl font-semibold tracking-tight sm:text-4xl">{title}</h2>
      {body && <p className="mt-4 text-[15px] leading-relaxed text-white/55">{body}</p>}
    </div>
  );
}

function Chip({ children, on }: { children: React.ReactNode; on?: boolean }) {
  return (
    <span
      className={`rounded-full px-2.5 py-1 text-[10px] ${on ? "bg-amber-400/15 text-amber-300" : "bg-white/[0.06] text-white/50"}`}
    >
      {children}
    </span>
  );
}

function Kbd({ children }: { children: React.ReactNode }) {
  return (
    <kbd className="mx-0.5 inline-flex h-[1.5em] min-w-[1.5em] items-center justify-center rounded-md border border-white/15 bg-white/[0.07] px-1.5 font-mono text-[0.8em] text-white/90">
      {children}
    </kbd>
  );
}

function Check() {
  return (
    <svg viewBox="0 0 20 20" className="mt-0.5 h-4 w-4 shrink-0 text-cyan-300" fill="currentColor" aria-hidden>
      <path d="M16.7 5.3a1 1 0 0 1 0 1.4l-8 8a1 1 0 0 1-1.4 0l-4-4a1 1 0 1 1 1.4-1.4L8 12.6l7.3-7.3a1 1 0 0 1 1.4 0Z" />
    </svg>
  );
}

function AppleIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-[18px] w-[18px]" fill="currentColor" aria-hidden>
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

const ico = (d: string) => (
  <svg viewBox="0 0 24 24" className="h-[18px] w-[18px]" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden>
    <path d={d} />
  </svg>
);

const NOTCH_FEATURES = [
  { title: "Now playing", body: "Spotify and Apple Music with artwork, seekable progress and playback controls.", icon: ico("M9 18V5l12-2v13M9 18a3 3 0 1 1-6 0 3 3 0 0 1 6 0Zm12-2a3 3 0 1 1-6 0 3 3 0 0 1 6 0Z") },
  { title: "Keep awake", body: "Stop sleep for a while or forever, keep the screen on, or stay up while an app runs.", icon: ico("M17 8h1a4 4 0 0 1 0 8h-1M3 8h14v9a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4V8Zm3-6v2m4-2v2m4-2v2") },
  { title: "Clipboard history", body: "Last 30 copies, pinning and click-to-paste. Skips password managers.", icon: ico("M9 4h6a1 1 0 0 1 1 1v1H8V5a1 1 0 0 1 1-1Zm-3 2h12v14a1 1 0 0 1-1 1H7a1 1 0 0 1-1-1V6Z") },
  { title: "Quick notes", body: "A searchable scratchpad in the notch, saved locally on your Mac.", icon: ico("M4 20h4L19 9l-4-4L4 16v4Zm9-13 4 4") },
  { title: "Timer & Pomodoro", body: "Countdowns and focus cycles with a chime and a green flash on the pill.", icon: ico("M12 8v5l3 2M12 21a8 8 0 1 0 0-16 8 8 0 0 0 0 16ZM9 2h6") },
  { title: "Next meeting", body: "Your next Calendar event with a one-click Join for Zoom, Meet and Teams.", icon: ico("M8 2v4m8-4v4M3 10h18M5 4h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2Z") },
  { title: "System stats", body: "Live CPU, memory pressure, GPU, network, disk and battery, plus an optional CPU / RAM readout on the closed notch.", icon: ico("M3 12h4l3-8 4 16 3-8h4") },
  { title: "Teleprompter", body: "Notes scroll right under the camera, with optional voice pacing.", icon: ico("M4 6h16M4 10h16M4 14h10M4 18h7") },
  { title: "Recording mode", body: "Hide the notch from captures, show your script, time the take.", icon: ico("M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6Zm0 6a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z") },
];

const SCREENS = [
  { src: "/screens/home.png", w: 1320, h: 754, title: "Home", alt: "Home tab with now playing, next meeting, timer and Keep Awake", caption: "Now playing, your next meeting, timers and Keep Awake in one glance." },
  { src: "/screens/stats.png", w: 1320, h: 850, title: "Stats", alt: "Stats tab with live CPU, memory, GPU, network, disk and battery", caption: "Live CPU per core, memory pressure, GPU, network, disk and battery health." },
];

const EXAMPLES: [string, string][] = [
  ["Open gmail.com in Safari", "→ Safari opens Gmail"],
  ["What does API stand for?", "→ “Application Programming Interface.”"],
  ["Toggle dark mode", "→ theme flips"],
  ["My name is Vivek", "→ remembered, across reboots"],
  ["Lock my Mac", "→ screen locks"],
];
