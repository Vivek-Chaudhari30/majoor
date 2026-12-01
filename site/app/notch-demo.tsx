"use client";

import { useEffect, useRef, useState } from "react";

// A playable notch on a fake Mac screen. Hover (or tap) expands it into the
// real tabs; holding Ctrl+Option, or pressing the mic button, plays a voice
// request the way the app does it.

const TABS = ["Home", "Clipboard", "Stats", "Notes", "Prompter"] as const;
type Tab = (typeof TABS)[number];

const VOICE_SCRIPT = [
  { said: "Open Spotify", reply: "Opening Spotify" },
  { said: "Start a 25 minute focus timer", reply: "Timer set for 25 minutes" },
  { said: "What does API stand for?", reply: "Application Programming Interface" },
  { said: "Keep my Mac awake for an hour", reply: "Keeping it awake until 3:40" },
];

type Voice = { phase: "idle" } | { phase: "listening"; i: number } | { phase: "reply"; i: number };

export function NotchDemo() {
  const [open, setOpen] = useState(false);
  const [tab, setTab] = useState<Tab>("Home");
  const [voice, setVoice] = useState<Voice>({ phase: "idle" });
  const [now, setNow] = useState<Date | null>(null);
  const nextLine = useRef(0);
  const timers = useRef<number[]>([]);

  useEffect(() => {
    setNow(new Date());
    const id = window.setInterval(() => setNow(new Date()), 1000);
    return () => window.clearInterval(id);
  }, []);

  function clearTimers() {
    timers.current.forEach((t) => window.clearTimeout(t));
    timers.current = [];
  }

  function startVoice() {
    clearTimers();
    const i = nextLine.current % VOICE_SCRIPT.length;
    nextLine.current += 1;
    setOpen(false);
    setVoice({ phase: "listening", i });
    timers.current.push(window.setTimeout(() => setVoice({ phase: "reply", i }), 1900));
    timers.current.push(window.setTimeout(() => setVoice({ phase: "idle" }), 4400));
  }

  // Hold ⌃⌥ like the real app.
  useEffect(() => {
    function onKey(e: KeyboardEvent) {
      if (e.ctrlKey && e.altKey && !e.repeat && (e.key === "Control" || e.key === "Alt")) startVoice();
    }
    window.addEventListener("keydown", onKey);
    return () => {
      window.removeEventListener("keydown", onKey);
      clearTimers();
    };
  }, []);

  const talking = voice.phase !== "idle";
  const clock = now
    ? now.toLocaleTimeString([], { hour: "numeric", minute: "2-digit" })
    : "9:41";
  const day = now ? now.toLocaleDateString([], { weekday: "short", day: "numeric", month: "short" }) : "Mon 30 Nov";

  return (
    <div className="relative mx-auto w-full max-w-5xl">
      <div className="relative aspect-[16/10] w-full overflow-hidden rounded-[22px] bg-[#1d1530] shadow-[0_40px_80px_-30px_rgba(60,30,20,0.55),0_0_0_1px_rgba(0,0,0,0.06)] sm:rounded-[30px]">
        <Wallpaper />

        {/* menu bar */}
        <div className="absolute inset-x-0 top-0 flex h-7 items-center justify-between px-4 text-[11px] font-medium text-white/85 sm:h-8 sm:px-6 sm:text-[12px]">
          <div className="flex items-center gap-4">
            <AppleGlyph className="h-3.5 w-3.5" />
            <span className="font-semibold">Finder</span>
            <span className="hidden text-white/70 md:inline">File</span>
            <span className="hidden text-white/70 md:inline">Edit</span>
            <span className="hidden text-white/70 md:inline">View</span>
          </div>
          <div className="flex items-center gap-3 tabular-nums text-white/80">
            <span className="hidden sm:inline">{day}</span>
            <span suppressHydrationWarning>{clock}</span>
          </div>
        </div>

        {/* the notch */}
        <div
          className="absolute left-1/2 top-0 z-10 -translate-x-1/2"
          onMouseEnter={() => !talking && setOpen(true)}
          onMouseLeave={() => setOpen(false)}
          onClick={() => !talking && setOpen(true)}
        >
          <div
            className="overflow-hidden bg-black text-white shadow-[0_24px_50px_-18px_rgba(0,0,0,0.9)] transition-[width,height,border-radius] duration-500 [transition-timing-function:cubic-bezier(0.3,1.3,0.4,1)]"
            style={{
              width: open ? "min(560px, 86vw)" : talking ? "min(400px, 70vw)" : "min(300px, 58vw)",
              height: open ? 248 : talking ? 46 : 32,
              borderRadius: open ? "0 0 30px 30px" : "0 0 16px 16px",
            }}
          >
            {open ? (
              <Expanded tab={tab} setTab={setTab} />
            ) : talking ? (
              <VoiceWings voice={voice} />
            ) : (
              <CollapsedWings />
            )}
          </div>
        </div>

        {/* desktop widgets, purely decorative */}
        <div className="pointer-events-none absolute bottom-[26%] left-1/2 sm:bottom-[9%] -translate-x-1/2 text-center text-white">
          <div className="text-[13px] font-medium text-white/75 sm:text-base" suppressHydrationWarning>
            {day}
          </div>
          <div className="text-[44px] font-bold leading-none tracking-tight text-white/90 sm:text-[96px]" suppressHydrationWarning>
            {clock.replace(/\s?[AP]M/i, "")}
          </div>
        </div>

        {/* voice button */}
        <button
          type="button"
          onClick={startVoice}
          className="absolute bottom-4 right-4 flex items-center gap-2 rounded-full bg-white/15 px-3.5 py-2 text-[12px] font-medium text-white backdrop-blur-md transition hover:bg-white/25 active:scale-95 sm:bottom-6 sm:right-6"
        >
          <MicGlyph />
          <span>Try voice</span>
          <kbd className="hidden rounded-md bg-white/15 px-1.5 py-0.5 font-mono text-[10.5px] sm:inline">⌃⌥</kbd>
        </button>
      </div>

      <p className="mt-5 flex items-center justify-center gap-2 font-hand text-[22px] text-fg/55">
        <svg viewBox="0 0 40 30" className="h-6 w-8 -scale-y-100 text-fg/40" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden>
          <path d="M3 5c8 14 20 19 33 17M30 15l6 7-8 3" />
        </svg>
        Psst… hover the notch. Or hold ⌃⌥.
      </p>
    </div>
  );
}

// ----- notch states -----

function CollapsedWings() {
  return (
    <div className="flex h-full items-center justify-between px-3">
      <div className="h-4 w-4 rounded-[5px] bg-gradient-to-br from-orange-300 via-pink-500 to-violet-600" />
      <div className="flex h-3 items-end gap-[2px]">
        {[0, 0.25, 0.5, 0.12].map((d) => (
          <span key={d} className="eq-bar w-[2.5px] rounded-full bg-[#ff9d7a]" style={{ height: "100%", animationDelay: `${d}s` }} />
        ))}
      </div>
    </div>
  );
}

function VoiceWings({ voice }: { voice: Voice }) {
  const line = voice.phase === "idle" ? null : VOICE_SCRIPT[voice.i];
  return (
    <div className="flex h-full items-center gap-3 px-4">
      <div className="flex h-5 items-center gap-[3px]">
        {Array.from({ length: 9 }).map((_, i) => (
          <span
            key={i}
            className="eq-bar w-[3px] rounded-full"
            style={{
              height: "100%",
              animationDelay: `${(i % 4) * 0.13}s`,
              animationDuration: voice.phase === "listening" ? "0.6s" : "1.4s",
              background: voice.phase === "listening" ? "#ff8a70" : "#7ee0a1",
            }}
          />
        ))}
      </div>
      <span key={voice.phase} className="pop truncate text-[13px] font-medium">
        {voice.phase === "listening" ? `“${line?.said}”` : line?.reply}
      </span>
    </div>
  );
}

function Expanded({ tab, setTab }: { tab: Tab; setTab: (t: Tab) => void }) {
  return (
    <div className="flex h-full flex-col px-4 pb-4 pt-9 text-left sm:px-5">
      <div className="flex gap-1 overflow-x-auto">
        {TABS.map((t) => (
          <button
            key={t}
            type="button"
            onClick={(e) => {
              e.stopPropagation();
              setTab(t);
            }}
            className={`shrink-0 rounded-full px-2.5 py-1 text-[11px] font-medium transition ${
              t === tab ? "bg-white/15 text-white" : "text-white/45 hover:text-white/80"
            }`}
          >
            {t}
          </button>
        ))}
      </div>
      <div key={tab} className="pop mt-3 min-h-0 flex-1">
        {tab === "Home" && <HomeTab />}
        {tab === "Clipboard" && <ClipboardTab />}
        {tab === "Stats" && <StatsTab />}
        {tab === "Notes" && <NotesTab />}
        {tab === "Prompter" && <PrompterTab />}
      </div>
    </div>
  );
}

function Card({ children, className = "" }: { children: React.ReactNode; className?: string }) {
  return <div className={`rounded-2xl bg-white/[0.07] p-3 ${className}`}>{children}</div>;
}

function HomeTab() {
  return (
    <div className="grid h-full grid-cols-1 gap-2.5 sm:grid-cols-[1.35fr_1fr]">
      <Card className="flex items-center gap-3">
        <div className="h-14 w-14 shrink-0 rounded-xl bg-gradient-to-br from-orange-300 via-pink-500 to-violet-600" />
        <div className="min-w-0 flex-1">
          <div className="truncate text-[13px] font-semibold">Golden Hour Drive</div>
          <div className="truncate text-[11px] text-white/45">Spotify</div>
          <div className="mt-2 h-1 rounded-full bg-white/10">
            <div className="h-1 w-2/5 rounded-full bg-white/80" />
          </div>
          <div className="mt-2 flex gap-3 text-white/70">
            <span>⏮</span>
            <span>⏸</span>
            <span>⏭</span>
          </div>
        </div>
      </Card>
      <div className="hidden grid-cols-2 gap-2.5 sm:grid">
        <Card>
          <div className="text-[10px] text-white/45">In 8 min</div>
          <div className="truncate text-[12px] font-semibold">Design sync</div>
          <span className="mt-2 inline-block rounded-full bg-[#ff8a70] px-2.5 py-0.5 text-[10px] font-semibold text-black">Join</span>
        </Card>
        <Card>
          <div className="text-[10px] text-white/45">Focus</div>
          <div className="font-mono text-[20px] font-medium tabular-nums text-[#7ee0a1]">24:12</div>
        </Card>
        <Card className="col-span-2 flex items-center justify-between">
          <span className="text-[11px] text-white/70">☕ Keep awake</span>
          <span className="rounded-full bg-amber-400/20 px-2 py-0.5 text-[10px] text-amber-300">1h left</span>
        </Card>
      </div>
    </div>
  );
}

function ClipboardTab() {
  const items = [
    ["📌", "brew install xcodegen"],
    ["", "https://github.com/Vivek-Chaudhari30/my_majoor"],
    ["", "Meeting moved to Thursday 3pm"],
    ["", "#ff8a70"],
  ];
  return (
    <ul className="space-y-1.5">
      {items.map(([pin, t]) => (
        <li key={t} className="flex items-center justify-between rounded-xl bg-white/[0.07] px-3 py-2 text-[12px]">
          <span className="truncate text-white/85">{t}</span>
          <span className="ml-2 shrink-0 text-[10px] text-white/40">{pin || "⌘V"}</span>
        </li>
      ))}
    </ul>
  );
}

function StatsTab() {
  const rows: [string, number, string][] = [
    ["CPU", 34, "#ff8a70"],
    ["Memory", 61, "#ffc46b"],
    ["GPU", 18, "#7ee0a1"],
    ["Battery", 88, "#8fb8ff"],
  ];
  return (
    <div className="grid grid-cols-2 gap-2.5">
      {rows.map(([k, v, c]) => (
        <Card key={k}>
          <div className="flex items-baseline justify-between">
            <span className="text-[11px] text-white/50">{k}</span>
            <span className="font-mono text-[15px] tabular-nums">{v}%</span>
          </div>
          <div className="mt-2 h-1.5 rounded-full bg-white/10">
            <div className="h-1.5 rounded-full" style={{ width: `${v}%`, background: c }} />
          </div>
        </Card>
      ))}
    </div>
  );
}

function NotesTab() {
  return (
    <Card className="h-full text-[12px] leading-relaxed text-white/80">
      <div className="mb-1 text-[11px] font-semibold text-white">Today</div>
      <p>☐ Ship the new site</p>
      <p>☑ Reply to the design review</p>
      <p>☐ Record the launch video — use the prompter</p>
    </Card>
  );
}

function PrompterTab() {
  return (
    <div className="h-full overflow-hidden text-[14px] leading-relaxed">
      <p className="text-white/30">Hey everyone, welcome back.</p>
      <p>Today I turned my notch into the most</p>
      <p>useful part of my screen.</p>
      <p className="italic text-[#ff9d7a]">[smile, look at the camera]</p>
      <p className="text-white/45">Let&apos;s start with the teleprompter…</p>
    </div>
  );
}

// ----- art -----

function Wallpaper() {
  return (
    <svg viewBox="0 0 1600 1000" preserveAspectRatio="xMidYMid slice" className="absolute inset-0 h-full w-full" aria-hidden>
      <defs>
        <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="#3b2a6b" />
          <stop offset="0.55" stopColor="#c0587a" />
          <stop offset="1" stopColor="#ffb07a" />
        </linearGradient>
        <radialGradient id="sun" cx="0.5" cy="0.62" r="0.35">
          <stop offset="0" stopColor="#ffe2b8" stopOpacity="0.95" />
          <stop offset="1" stopColor="#ffe2b8" stopOpacity="0" />
        </radialGradient>
      </defs>
      <rect width="1600" height="1000" fill="url(#sky)" />
      <rect width="1600" height="1000" fill="url(#sun)" />
      <path d="M0 640 C 260 560, 420 700, 700 620 S 1180 520, 1600 610 V1000 H0Z" fill="#8e3f6b" opacity="0.85" />
      <path d="M0 740 C 300 660, 560 800, 860 720 S 1320 650, 1600 730 V1000 H0Z" fill="#5d2a5e" opacity="0.92" />
      <path d="M0 850 C 340 780, 620 900, 980 830 S 1400 790, 1600 840 V1000 H0Z" fill="#2f1840" />
    </svg>
  );
}

function AppleGlyph({ className = "" }: { className?: string }) {
  return (
    <svg viewBox="0 0 24 24" className={className} fill="currentColor" aria-hidden>
      <path d="M16.37 12.6c-.02-2.2 1.8-3.26 1.88-3.31-1.03-1.5-2.62-1.7-3.18-1.73-1.35-.14-2.64.8-3.33.8-.69 0-1.74-.78-2.86-.76-1.47.02-2.83.86-3.59 2.17-1.53 2.65-.39 6.58 1.1 8.73.73 1.05 1.6 2.23 2.73 2.19 1.1-.04 1.51-.71 2.84-.71 1.32 0 1.7.71 2.85.69 1.18-.02 1.93-1.07 2.65-2.13.84-1.22 1.18-2.4 1.2-2.46-.03-.01-2.3-.88-2.29-3.48ZM14.2 6.13c.6-.73 1.01-1.75.9-2.76-.87.04-1.92.58-2.54 1.31-.56.64-1.05 1.67-.92 2.66.97.08 1.96-.49 2.56-1.21Z" />
    </svg>
  );
}

function MicGlyph() {
  return (
    <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden>
      <rect x="9" y="3" width="6" height="11" rx="3" />
      <path d="M5 11a7 7 0 0 0 14 0M12 18v3" />
    </svg>
  );
}
