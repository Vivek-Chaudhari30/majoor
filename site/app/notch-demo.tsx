"use client";

import { useCallback, useEffect, useLayoutEffect, useRef, useState } from "react";

// A working copy of Majoor's notch island on a fake Mac screen, drawn at the
// app's own sizes (660pt expanded, 308pt cards) and scaled to fit. Hover the
// notch (or tap it) to expand; the music really plays, the timer really
// counts, and ⌃⌥ / "Try voice" runs a voice request that acts on the demo.

// ---------- data ----------

type Track = { src: string; title: string; artist: string; art: string };

const TRACKS: Track[] = [
  { src: "/audio/golden-hour-drive.m4a", title: "Golden Hour Drive", artist: "Majoor Sessions", art: "linear-gradient(135deg,#ffb36b 0%,#f0627a 55%,#7a3bd1 100%)" },
  { src: "/audio/paper-lanterns.m4a", title: "Paper Lanterns", artist: "Majoor Sessions", art: "linear-gradient(135deg,#ffe29a 0%,#f7a35c 45%,#c4513b 100%)" },
  { src: "/audio/night-shift.m4a", title: "Night Shift", artist: "Majoor Sessions", art: "linear-gradient(135deg,#6ee7f9 0%,#3b6fd1 50%,#1d1b4f 100%)" },
];

const THEMES = {
  graphite: { name: "Graphite", accent: "#ECEBE8", tint: "#1F1E1C", wave: ["#F8F7F4", "#A3A19F"] },
  coral: { name: "Coral", accent: "#E2664B", tint: "#470A01", wave: ["#FFA28C", "#B1432C"] },
  sky: { name: "Sky", accent: "#4C93C9", tint: "#01263F", wave: ["#8EC4F1", "#3071A1"] },
} as const;
type ThemeKey = keyof typeof THEMES;
const ON_ACCENT = "#1F1E1C";

type Tab = "Home" | "Assistant" | "Stats" | "Notes" | "Prompter";
const LEFT_TABS: Tab[] = ["Home", "Assistant", "Stats"];
const RIGHT_TABS: Tab[] = ["Notes", "Prompter"];

type VoicePhase = "idle" | "listening" | "thinking" | "speaking";
type VoiceLine = { said: string; reply: string; act: "next" | "timer" | "awake" | "toggle" };
const VOICE_SCRIPT: VoiceLine[] = [
  { said: "Play the next song", reply: "Playing the next song", act: "next" },
  { said: "Start a 25 minute focus timer", reply: "Timer set for 25 minutes", act: "timer" },
  { said: "Keep my Mac awake for an hour", reply: "Keeping your Mac awake for 1 hour", act: "awake" },
  { said: "Pause the music", reply: "Done", act: "toggle" },
];

const SCRIPT = `Hey everyone, welcome back.
Today I want to show you how I turned my notch into the most useful part of my screen.
[smile, look at the camera]
It plays my music, runs my timers and keeps my notes.
And when I need it, it becomes a teleprompter.
Right under the camera, so I never look away.
[pause]
Let's get into it.`;

// Design sizes, in the app's points.
const NOTCH_W = 190;
const BAND_H = 34;
const EXPANDED_W = 660;
// Width of the pretend display, in points (a 14" MacBook Pro is 1512).
// Drawing everything against it keeps the notch at its real proportions.
const SCREEN_PT = 1440;

// ---------- component ----------

export function NotchDemo() {
  const wrapRef = useRef<HTMLDivElement>(null);
  const [width, setWidth] = useState(1000);
  const [open, setOpen] = useState(false);
  const [seen, setSeen] = useState(false);
  const [tab, setTab] = useState<Tab>("Home");
  const [theme, setTheme] = useState<ThemeKey>("coral");
  const [now, setNow] = useState<number | null>(null);
  const closeTimer = useRef<number | null>(null);

  // music
  const audioRef = useRef<HTMLAudioElement | null>(null);
  const [trackIdx, setTrackIdx] = useState(0);
  const [playing, setPlaying] = useState(false);
  const [time, setTime] = useState(0);
  const [duration, setDuration] = useState(0);

  // features
  const [timerEnd, setTimerEnd] = useState<number | null>(null);
  const [timerLabel, setTimerLabel] = useState("");
  const [timerDone, setTimerDone] = useState(false);
  const [awakeUntil, setAwakeUntil] = useState<number | "forever" | null>(null);
  const [showStats, setShowStats] = useState(true);
  const [recording, setRecording] = useState(false);
  const [prompting, setPrompting] = useState(false);
  const [voice, setVoice] = useState<{ phase: VoicePhase; line: VoiceLine | null }>({ phase: "idle", line: null });
  const [history, setHistory] = useState<{ said: string; when: string }[]>([
    { said: "Open gmail.com in Safari", when: "9:12" },
    { said: "What does API stand for?", when: "8:40" },
    { said: "Toggle dark mode", when: "Yesterday" },
  ]);
  const voiceIdx = useRef(0);
  const voiceTimers = useRef<number[]>([]);

  // ----- layout: draw at design size, scale to the container -----
  useLayoutEffect(() => {
    const el = wrapRef.current;
    if (!el) return;
    const ro = new ResizeObserver(([e]) => setWidth(e.contentRect.width));
    ro.observe(el);
    return () => ro.disconnect();
  }, []);
  // Phones are too narrow for true proportions, so they get a zoomed-in
  // view of the top of the screen instead.
  const narrow = width < 640;
  const scale = narrow ? Math.max(0.42, (width * 0.99) / EXPANDED_W) : width / SCREEN_PT;
  const screenH = narrow ? Math.max(width * 0.56, (BAND_H + 470) * scale + 70) : width * 0.64;

  // ----- clock -----
  useEffect(() => {
    setNow(Date.now());
    const id = window.setInterval(() => setNow(Date.now()), 1000);
    return () => window.clearInterval(id);
  }, []);

  // timer finishing, keep-awake running out
  useEffect(() => {
    if (timerEnd && now && now >= timerEnd) {
      setTimerEnd(null);
      setTimerDone(true);
      window.setTimeout(() => setTimerDone(false), 3500);
    }
    if (typeof awakeUntil === "number" && now && now >= awakeUntil) setAwakeUntil(null);
  }, [now, timerEnd, awakeUntil]);

  // ----- audio -----
  useEffect(() => {
    const a = new Audio(TRACKS[0].src);
    a.preload = "metadata";
    a.volume = 0.75;
    audioRef.current = a;
    const onTime = () => setTime(a.currentTime);
    const onMeta = () => setDuration(a.duration || 0);
    const onPlay = () => setPlaying(true);
    const onPause = () => setPlaying(false);
    a.addEventListener("timeupdate", onTime);
    a.addEventListener("loadedmetadata", onMeta);
    a.addEventListener("play", onPlay);
    a.addEventListener("pause", onPause);
    return () => {
      a.pause();
      a.removeEventListener("timeupdate", onTime);
      a.removeEventListener("loadedmetadata", onMeta);
      a.removeEventListener("play", onPlay);
      a.removeEventListener("pause", onPause);
    };
  }, []);

  const loadTrack = useCallback((i: number, autoplay: boolean) => {
    const a = audioRef.current;
    if (!a) return;
    const idx = (i + TRACKS.length) % TRACKS.length;
    setTrackIdx(idx);
    setTime(0);
    a.src = TRACKS[idx].src;
    a.load();
    if (autoplay) a.play().catch(() => {});
  }, []);

  // Auto-advance at the end of a song, but stop after the last one so the
  // demo never keeps playing on its own.
  useEffect(() => {
    const a = audioRef.current;
    if (!a) return;
    const onEnded = () => loadTrack(trackIdx + 1, trackIdx + 1 < TRACKS.length);
    a.addEventListener("ended", onEnded);
    return () => a.removeEventListener("ended", onEnded);
  }, [trackIdx, loadTrack]);

  // Never play in a background tab.
  useEffect(() => {
    const onHide = () => {
      if (document.hidden) audioRef.current?.pause();
    };
    document.addEventListener("visibilitychange", onHide);
    window.addEventListener("pagehide", onHide);
    return () => {
      document.removeEventListener("visibilitychange", onHide);
      window.removeEventListener("pagehide", onHide);
    };
  }, []);

  const togglePlay = useCallback(() => {
    const a = audioRef.current;
    if (!a) return;
    if (a.paused) a.play().catch(() => {});
    else a.pause();
  }, []);
  const next = useCallback(() => loadTrack(trackIdx + 1, true), [trackIdx, loadTrack]);
  const prev = useCallback(() => {
    const a = audioRef.current;
    if (a && a.currentTime > 3) {
      a.currentTime = 0;
      return;
    }
    loadTrack(trackIdx - 1, playing);
  }, [trackIdx, loadTrack, playing]);
  const seek = useCallback((frac: number) => {
    const a = audioRef.current;
    if (!a || !a.duration) return;
    a.currentTime = Math.min(1, Math.max(0, frac)) * a.duration;
    setTime(a.currentTime);
  }, []);

  // ----- actions -----
  const startTimer = useCallback((mins: number, label = `${mins}m`) => {
    setTimerEnd(Date.now() + mins * 60_000);
    setTimerLabel(label);
    setTimerDone(false);
  }, []);
  const startAwake = useCallback((mins: number | "forever") => {
    setAwakeUntil(mins === "forever" ? "forever" : Date.now() + mins * 60_000);
  }, []);

  // ----- voice -----
  const runVoice = useCallback(() => {
    voiceTimers.current.forEach((t) => window.clearTimeout(t));
    voiceTimers.current = [];
    const line = VOICE_SCRIPT[voiceIdx.current % VOICE_SCRIPT.length];
    voiceIdx.current += 1;
    setOpen(false);
    setVoice({ phase: "listening", line });
    const at = (ms: number, f: () => void) => voiceTimers.current.push(window.setTimeout(f, ms));
    at(1700, () => setVoice({ phase: "thinking", line }));
    at(2400, () => {
      if (line.act === "next") next();
      if (line.act === "timer") startTimer(25);
      if (line.act === "awake") startAwake(60);
      if (line.act === "toggle") togglePlay();
      setVoice({ phase: "speaking", line });
      const d = new Date();
      setHistory((h) => [{ said: line.said, when: d.toLocaleTimeString([], { hour: "numeric", minute: "2-digit" }) }, ...h].slice(0, 6));
    });
    at(5200, () => setVoice({ phase: "idle", line: null }));
  }, [next, startTimer, startAwake, togglePlay]);

  // Hold ⌃⌥ like the real app.
  useEffect(() => {
    function onKey(e: KeyboardEvent) {
      if (e.ctrlKey && e.altKey && !e.repeat && (e.key === "Control" || e.key === "Alt")) runVoice();
    }
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [runVoice]);
  useEffect(() => () => voiceTimers.current.forEach((t) => window.clearTimeout(t)), []);

  // ----- hover / tap -----
  const islandRef = useRef<HTMLDivElement>(null);
  function enter() {
    if (closeTimer.current) window.clearTimeout(closeTimer.current);
    if (voice.phase === "idle") {
      setOpen(true);
      setSeen(true);
    }
  }
  function leave() {
    closeTimer.current = window.setTimeout(() => setOpen(false), 280);
  }
  // Tap outside closes it on touch screens.
  useEffect(() => {
    function onDown(e: PointerEvent) {
      if (islandRef.current && !islandRef.current.contains(e.target as Node)) setOpen(false);
    }
    document.addEventListener("pointerdown", onDown);
    return () => document.removeEventListener("pointerdown", onDown);
  }, []);

  const T = THEMES[theme];
  const track = TRACKS[trackIdx];
  const talking = voice.phase !== "idle";
  const clockDate = now ? new Date(now) : null;
  const clock = clockDate ? clockDate.toLocaleTimeString([], { hour: "numeric", minute: "2-digit" }) : "9:41 AM";
  const day = clockDate ? clockDate.toLocaleDateString([], { weekday: "short", month: "short", day: "numeric" }) : "Mon Nov 30";
  const timerLeft = timerEnd && now ? Math.max(0, Math.ceil((timerEnd - now) / 1000)) : 0;
  const awakeLeft = typeof awakeUntil === "number" && now ? Math.max(0, awakeUntil - now) : null;
  const stats = useStats(now);

  const collapsedW = prompting ? 470 : talking ? 440 : NOTCH_W + 2 * 116;
  const islandW = open ? EXPANDED_W : collapsedW;
  // Room either side of the collapsed island, for the menu bar items.
  const side = (width - collapsedW * scale) / 2;

  return (
    <div ref={wrapRef} className="relative mx-auto w-full max-w-6xl">
      <div
        className="relative w-full select-none overflow-hidden rounded-[22px] bg-[#1d1530] shadow-[0_40px_80px_-30px_rgba(60,30,20,0.55),0_0_0_1px_rgba(0,0,0,0.06)] sm:rounded-[30px]"
        style={{ height: screenH }}
      >
        <Wallpaper />

        {/* menu bar, sized like the real one relative to the notch */}
        <div
          className="absolute inset-x-0 top-0 flex items-center justify-between bg-black/10 font-medium text-white/90 backdrop-blur-sm"
          style={{ height: BAND_H * scale, fontSize: Math.max(10, 13 * scale), paddingInline: 18 * scale }}
        >
          <div className="flex items-center" style={{ gap: 18 * scale }}>
            <AppleGlyph size={14 * scale} />
            <span className="font-semibold">Finder</span>
            {side > 300 * scale && (
              <>
                <span className="text-white/75">File</span>
                <span className="text-white/75">Edit</span>
                <span className="text-white/75">View</span>
                <span className="text-white/75">Go</span>
                <span className="text-white/75">Window</span>
                <span className="text-white/75">Help</span>
              </>
            )}
          </div>
          <div className="flex items-center tabular-nums text-white/85" style={{ gap: 14 * scale }}>
            {side > 240 * scale && <span suppressHydrationWarning>{day}</span>}
            <span suppressHydrationWarning>{clock}</span>
          </div>
        </div>

        {/* the island, at app size, scaled */}
        <div className="absolute left-1/2 top-0 z-10" style={{ transform: `translateX(-50%) scale(${scale})`, transformOrigin: "top center" }}>
          <div
            ref={islandRef}
            onMouseEnter={enter}
            onMouseLeave={leave}
            onClick={() => !open && enter()}
            className="relative cursor-pointer text-left text-white"
            style={{ fontFamily: 'ui-rounded, "SF Pro Rounded", var(--font-geist-sans), system-ui, sans-serif' }}
          >
            <div
              className={`relative overflow-hidden ${!seen && !talking ? "notch-hint" : ""}`}
              style={{
                width: islandW,
                borderRadius: open ? "0 0 24px 24px" : "0 0 12px 12px",
                background: open ? `linear-gradient(to bottom, #000 35%, color-mix(in srgb, ${T.tint} 55%, #000) 100%)` : "#000",
                boxShadow: open ? "0 18px 40px -8px rgba(0,0,0,0.55)" : "0 6px 16px -8px rgba(0,0,0,0.6)",
                outline: timerDone ? "2px solid #59d98c" : "2px solid transparent",
                outlineOffset: -2,
                transition: "width 420ms cubic-bezier(0.3,1.25,0.4,1), border-radius 300ms, box-shadow 300ms, outline-color 250ms",
              }}
            >
              {/* top band */}
              <div className="flex items-center" style={{ height: BAND_H, paddingInline: open ? 16 : 12 }}>
                {open ? (
                  <>
                    <div className="flex flex-1 items-center gap-1">
                      {LEFT_TABS.map((t) => (
                        <TabButton key={t} t={t} active={tab === t} accent={T.accent} onClick={() => setTab(t)} />
                      ))}
                    </div>
                    <div style={{ width: NOTCH_W - 40 }} />
                    <div className="flex flex-1 items-center justify-end gap-1">
                      {RIGHT_TABS.map((t) => (
                        <TabButton key={t} t={t} active={tab === t} accent={T.accent} onClick={() => setTab(t)} />
                      ))}
                    </div>
                  </>
                ) : (
                  <>
                    <div className="flex min-w-0 flex-1 items-center gap-2">
                      {talking ? (
                        <Waveform phase={voice.phase} colors={T.wave} />
                      ) : (
                        <>
                          <span className="h-[20px] w-[20px] shrink-0 rounded-[5px]" style={{ background: track.art }} />
                          <span className="truncate text-[12.5px] font-semibold">{track.title}</span>
                          {playing && <Eq />}
                        </>
                      )}
                    </div>
                    <div className="flex shrink-0 items-center justify-center" style={{ width: NOTCH_W - 30 }}>
                      <span className="h-[7px] w-[7px] rounded-full bg-[#0d0f14] ring-1 ring-[#1c2230]" title="camera" />
                    </div>
                    <div className="flex min-w-0 flex-1 items-center justify-end gap-2.5 text-[11.5px] font-semibold">
                      {talking ? (
                        <span key={voice.phase} className="pop truncate text-white/95">
                          {voice.phase === "listening" ? "Listening…" : voice.phase === "thinking" ? "Thinking…" : voice.line?.reply}
                        </span>
                      ) : (
                        <>
                          {recording && <span className="h-2 w-2 shrink-0 animate-pulse rounded-full bg-red-500" title="Recording mode" />}
                          {timerEnd && <span className="font-mono tabular-nums text-[#7ee0a1]">{fmt(timerLeft)}</span>}
                          {awakeUntil && <Icon name="cup" className="h-[14px] w-[14px] shrink-0 text-[#f5a25d]" />}
                          {showStats && !timerEnd && !awakeUntil && (
                            <span className="whitespace-nowrap font-mono text-[10.5px] text-white/55">
                              CPU <span className="text-white">{stats.cpu}%</span> RAM <span className="text-white">{stats.ram}G</span>
                            </span>
                          )}
                        </>
                      )}
                    </div>
                  </>
                )}
              </div>

              {/* prompter hangs under the notch while it runs */}
              {!open && prompting && (
                <div className="relative mx-4 mb-3 h-[92px] overflow-hidden text-[15px] font-medium leading-[1.55]">
                  <div className="prompter-scroll">
                    {[...SCRIPT.split("\n"), ...SCRIPT.split("\n")].map((l, i) => (
                      <p key={i} className={l.startsWith("[") ? "italic text-[#ff9d7a]" : ""}>
                        {l}
                      </p>
                    ))}
                  </div>
                  <div className="pointer-events-none absolute inset-x-0 top-0 h-5 bg-gradient-to-b from-black to-transparent" />
                  <div className="pointer-events-none absolute inset-x-0 bottom-0 h-7 bg-gradient-to-t from-black to-transparent" />
                </div>
              )}

              {/* expanded content */}
              {open && (
                <div key={tab} className="drop px-4 pb-4 pt-1.5" onClick={(e) => e.stopPropagation()}>
                  {tab === "Home" && (
                    <div className="flex flex-col gap-2.5">
                      <div className="grid grid-cols-2 gap-3">
                        <div className="flex flex-col gap-3">
                          <Card>
                            <NowPlaying
                              track={track}
                              playing={playing}
                              time={time}
                              duration={duration}
                              onToggle={togglePlay}
                              onNext={next}
                              onPrev={prev}
                              onSeek={seek}
                            />
                          </Card>
                          <Card>
                            <div className="flex items-center gap-2.5">
                              <Icon name="calendar" className="h-4 w-4 text-white/55" />
                              <div className="min-w-0 flex-1">
                                <div className="truncate text-[12.5px] font-semibold">Design review</div>
                                <div className="text-[11px] text-white/50">in 12 min · Zoom</div>
                              </div>
                              <span className="rounded-full bg-[#4C93C9] px-3 py-1 text-[11px] font-bold text-white">Join</span>
                            </div>
                          </Card>
                          <div className="flex flex-col gap-1.5 px-1">
                            <div className="text-[10.5px] font-semibold uppercase tracking-wider text-white/35">Agents</div>
                            <div className="flex items-center gap-2 rounded-xl bg-white/[0.06] px-2.5 py-2 text-[11.5px]">
                              <span className="h-2 w-2 rounded-full bg-[#59d98c]" />
                              <span className="font-semibold">Claude Code</span>
                              <span className="text-white/50">is done</span>
                              <span className="ml-auto rounded-full bg-white/10 px-2 py-0.5 text-[10px] font-semibold">Open</span>
                            </div>
                          </div>
                        </div>
                        <div className="flex flex-col gap-3">
                          <Card>
                            <TimerCard left={timerEnd ? timerLeft : null} label={timerLabel} onStart={startTimer} onStop={() => setTimerEnd(null)} />
                          </Card>
                          <Card>
                            <AwakeCard
                              on={!!awakeUntil}
                              left={awakeUntil === "forever" ? "forever" : awakeLeft}
                              onToggle={() => (awakeUntil ? setAwakeUntil(null) : startAwake("forever"))}
                              onStart={startAwake}
                            />
                          </Card>
                        </div>
                      </div>
                      {/* Home actions bar */}
                      <div className="flex items-center gap-1.5 px-1">
                        <Chip active={recording} accent={T.accent} onClick={() => setRecording((r) => !r)} icon="record">
                          Recording
                        </Chip>
                        <Chip icon="power" accent={T.accent} active>
                          Launch at login
                        </Chip>
                        <Chip icon="sparkles" accent={T.accent}>
                          Onboarding
                        </Chip>
                        <div className="ml-auto flex items-center gap-1.5">
                          {(Object.keys(THEMES) as ThemeKey[]).map((k) => (
                            <button
                              key={k}
                              type="button"
                              title={THEMES[k].name}
                              aria-label={`${THEMES[k].name} theme`}
                              onClick={() => setTheme(k)}
                              className="h-[15px] w-[15px] rounded-full transition hover:scale-110"
                              style={{
                                background: THEMES[k].accent,
                                boxShadow: theme === k ? `0 0 0 2px #000, 0 0 0 3.5px ${THEMES[k].accent}` : "none",
                              }}
                            />
                          ))}
                          <span className="ml-1 text-[10.5px] font-semibold text-white/40">v1.5.0</span>
                        </div>
                      </div>
                    </div>
                  )}

                  {tab === "Assistant" && <AssistantTab history={history} />}
                  {tab === "Stats" && <StatsTab stats={stats} show={showStats} onShow={() => setShowStats((s) => !s)} accent={T.accent} />}
                  {tab === "Notes" && <NotesTab accent={T.accent} />}
                  {tab === "Prompter" && (
                    <PrompterTab
                      running={prompting}
                      accent={T.accent}
                      recording={recording}
                      onRecording={() => setRecording((r) => !r)}
                      onStart={() => {
                        setPrompting(true);
                        setOpen(false);
                      }}
                      onStop={() => setPrompting(false)}
                    />
                  )}
                </div>
              )}
            </div>
          </div>
        </div>

        {/* desktop clock, decorative */}
        <div className="pointer-events-none absolute left-1/2 -translate-x-1/2 text-center text-white" style={{ bottom: Math.max(28, screenH * 0.08) }}>
          <div className="font-medium text-white/75" style={{ fontSize: Math.max(12, 17 * scale) }} suppressHydrationWarning>
            {day}
          </div>
          <div className="font-bold leading-none tracking-tight text-white/90" style={{ fontSize: Math.max(40, 84 * scale) }} suppressHydrationWarning>
            {clock.replace(/\s?[AP]M/i, "")}
          </div>
        </div>

        {/* voice button */}
        <button
          type="button"
          onClick={runVoice}
          className="absolute bottom-4 right-4 flex items-center gap-2 rounded-full bg-white/15 px-3.5 py-2 text-[12px] font-semibold text-white backdrop-blur-md transition hover:bg-white/25 active:scale-95 sm:bottom-6 sm:right-6"
        >
          <Icon name="mic" className="h-4 w-4" />
          <span>Try voice</span>
          <kbd className="hidden rounded-md bg-white/15 px-1.5 py-0.5 font-mono text-[10.5px] sm:inline">⌃⌥</kbd>
        </button>
      </div>

      <p className="mt-5 flex flex-wrap items-center justify-center gap-x-2 text-center font-hand text-[22px] text-fg/55">
        <svg viewBox="0 0 40 30" className="h-6 w-8 -scale-y-100 text-fg/40" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden>
          <path d="M3 5c8 14 20 19 33 17M30 15l6 7-8 3" />
        </svg>
        Psst… hover the notch. Play a song, start a timer, or hold ⌃⌥.
      </p>
    </div>
  );
}

// ---------- pieces ----------

function Card({ children }: { children: React.ReactNode }) {
  return <div className="rounded-[14px] bg-white/[0.06] p-3">{children}</div>;
}

function TabButton({ t, active, accent, onClick }: { t: Tab; active: boolean; accent: string; onClick: () => void }) {
  const icon = { Home: "grid", Assistant: "mic", Stats: "gauge", Notes: "note", Prompter: "lines" }[t];
  return (
    <button
      type="button"
      onClick={(e) => {
        e.stopPropagation();
        onClick();
      }}
      className="flex items-center gap-1 rounded-full px-[9px] py-1 text-[11px] font-semibold transition-colors"
      style={{ background: active ? accent : "rgba(255,255,255,0.08)", color: active ? ON_ACCENT : "rgba(255,255,255,0.7)" }}
    >
      <Icon name={icon} className="h-[11px] w-[11px]" />
      {t}
    </button>
  );
}

function Chip({
  children,
  icon,
  active,
  accent,
  onClick,
}: {
  children: React.ReactNode;
  icon: string;
  active?: boolean;
  accent: string;
  onClick?: () => void;
}) {
  return (
    <button
      type="button"
      onClick={onClick}
      className="flex items-center gap-1 rounded-full px-2.5 py-[5px] text-[10.5px] font-semibold transition active:scale-95"
      style={{ background: active ? accent : "rgba(255,255,255,0.08)", color: active ? ON_ACCENT : "rgba(255,255,255,0.7)" }}
    >
      <Icon name={icon} className="h-[10px] w-[10px]" />
      {children}
    </button>
  );
}

function NowPlaying({
  track,
  playing,
  time,
  duration,
  onToggle,
  onNext,
  onPrev,
  onSeek,
}: {
  track: Track;
  playing: boolean;
  time: number;
  duration: number;
  onToggle: () => void;
  onNext: () => void;
  onPrev: () => void;
  onSeek: (f: number) => void;
}) {
  const frac = duration ? Math.min(1, time / duration) : 0;
  return (
    <div className="flex items-center gap-3">
      <div className="relative h-[60px] w-[60px] shrink-0 overflow-hidden rounded-[10px] shadow-[0_6px_14px_-6px_rgba(0,0,0,0.8)]" style={{ background: track.art }}>
        <span className="absolute bottom-1 left-1.5 text-[8px] font-black uppercase leading-none tracking-wide text-white/85">{track.title.split(" ")[0]}</span>
      </div>
      <div className="min-w-0 flex-1">
        <div className="truncate text-[13.5px] font-bold">{track.title}</div>
        <div className="truncate text-[11.5px] text-white/50">{track.artist}</div>
        <div
          role="slider"
          aria-label="Seek"
          aria-valuemin={0}
          aria-valuemax={Math.round(duration)}
          aria-valuenow={Math.round(time)}
          tabIndex={0}
          className="group relative mt-2 h-3 cursor-pointer"
          onClick={(e) => {
            const r = e.currentTarget.getBoundingClientRect();
            onSeek((e.clientX - r.left) / r.width);
          }}
          onKeyDown={(e) => {
            if (!duration) return;
            if (e.key === "ArrowRight") onSeek((time + 5) / duration);
            if (e.key === "ArrowLeft") onSeek((time - 5) / duration);
          }}
        >
          <div className="absolute inset-x-0 top-1/2 h-1 -translate-y-1/2 rounded-full bg-white/15 transition-all group-hover:h-1.5">
            <div className="h-full rounded-full bg-white" style={{ width: `${frac * 100}%` }} />
          </div>
        </div>
        <div className="flex justify-between font-mono text-[10px] tabular-nums text-white/50">
          <span>{fmt(time)}</span>
          <span>{duration ? fmt(duration) : "--:--"}</span>
        </div>
      </div>
      <div className="flex items-center gap-0.5">
        <IconButton label="Previous" onClick={onPrev}>
          <Icon name="back" className="h-[15px] w-[15px]" fill />
        </IconButton>
        <IconButton label={playing ? "Pause" : "Play"} onClick={onToggle} big>
          <Icon name={playing ? "pause" : "play"} className="h-[18px] w-[18px]" fill />
        </IconButton>
        <IconButton label="Next" onClick={onNext}>
          <Icon name="forward" className="h-[15px] w-[15px]" fill />
        </IconButton>
      </div>
    </div>
  );
}

function IconButton({ children, label, onClick, big }: { children: React.ReactNode; label: string; onClick: () => void; big?: boolean }) {
  return (
    <button
      type="button"
      aria-label={label}
      title={label}
      onClick={onClick}
      className={`flex items-center justify-center rounded-full text-white transition hover:bg-white/10 active:scale-90 ${big ? "h-9 w-9" : "h-7 w-7"}`}
    >
      {children}
    </button>
  );
}

function TimerCard({
  left,
  label,
  onStart,
  onStop,
}: {
  left: number | null;
  label: string;
  onStart: (m: number, label?: string) => void;
  onStop: () => void;
}) {
  return (
    <div>
      <div className="mb-2 text-[13px] font-bold">Timer</div>
      {left !== null ? (
        <div className="flex items-center justify-between">
          <div>
            <div className="font-mono text-[30px] font-medium leading-none tabular-nums text-[#7ee0a1]">{fmt(left)}</div>
            <div className="mt-1 text-[10.5px] text-white/45">{label === "Pomodoro" ? "Pomodoro · focus" : `${label} timer`}</div>
          </div>
          <button type="button" onClick={onStop} className="rounded-full bg-white/10 px-3 py-1.5 text-[11px] font-semibold hover:bg-white/15 active:scale-95">
            Stop
          </button>
        </div>
      ) : (
        <div className="grid grid-cols-3 gap-1.5">
          {[5, 10, 15, 25, 45, 60].map((m) => (
            <button key={m} type="button" onClick={() => onStart(m)} className="rounded-full bg-white/[0.08] py-1.5 text-[11.5px] font-bold hover:bg-white/[0.14] active:scale-95">
              {m}m
            </button>
          ))}
          <button
            type="button"
            onClick={() => onStart(25, "Pomodoro")}
            className="col-span-3 rounded-full bg-white/[0.08] py-1.5 text-[11.5px] font-bold text-[#7ee0a1] hover:bg-white/[0.14] active:scale-95"
          >
            Pomodoro
          </button>
        </div>
      )}
    </div>
  );
}

function AwakeCard({
  on,
  left,
  onToggle,
  onStart,
}: {
  on: boolean;
  left: number | "forever" | null;
  onToggle: () => void;
  onStart: (m: number | "forever") => void;
}) {
  return (
    <div>
      <div className="mb-2 flex items-center gap-2">
        <Icon name="cup" className="h-[15px] w-[15px] text-[#f5a25d]" />
        <span className="text-[13px] font-bold">Keep Awake</span>
        <button
          type="button"
          role="switch"
          aria-checked={on}
          aria-label="Keep awake"
          onClick={onToggle}
          className="relative ml-auto h-[18px] w-[32px] rounded-full transition-colors"
          style={{ background: on ? "#59d98c" : "rgba(255,255,255,0.15)" }}
        >
          <span className="absolute top-[2px] h-[14px] w-[14px] rounded-full bg-white transition-all" style={{ left: on ? 16 : 2 }} />
        </button>
      </div>
      <div className="grid grid-cols-6 gap-1">
        {([15, 30, 60, 120, 240, "forever"] as const).map((m) => (
          <button key={m} type="button" onClick={() => onStart(m)} className="rounded-full bg-white/[0.08] py-1 text-[10.5px] font-bold hover:bg-white/[0.14] active:scale-95">
            {m === "forever" ? "∞" : m >= 60 ? `${m / 60}h` : `${m}m`}
          </button>
        ))}
      </div>
      <div className="mt-2 text-[10.5px] text-white/45">
        {!on ? "Off" : left === "forever" ? "On until you turn it off" : `On · ${fmt(Math.ceil((left ?? 0) / 1000))} left`}
      </div>
    </div>
  );
}

function AssistantTab({ history }: { history: { said: string; when: string }[] }) {
  const clips = ["brew install xcodegen", "https://github.com/Vivek-Chaudhari30/my_majoor", "Meeting moved to Thursday 3pm", "#E2664B"];
  const [copied, setCopied] = useState<string | null>(null);
  return (
    <div className="grid grid-cols-2 gap-3">
      <Card>
        <div className="mb-2 flex items-center gap-1.5 text-[13px] font-bold">
          <Icon name="mic" className="h-3.5 w-3.5" /> Voice
        </div>
        <ul className="space-y-1">
          {history.map((h, i) => (
            <li key={`${h.said}-${i}`} className={`flex items-center justify-between rounded-lg px-2 py-1.5 text-[11.5px] ${i === 0 ? "bg-white/[0.07]" : ""}`}>
              <span className="truncate">“{h.said}”</span>
              <span className="ml-2 shrink-0 text-[10px] text-white/40">{h.when}</span>
            </li>
          ))}
        </ul>
      </Card>
      <Card>
        <div className="mb-2 flex items-center gap-1.5 text-[13px] font-bold">
          <Icon name="clipboard" className="h-3.5 w-3.5" /> Clipboard
        </div>
        <ul className="space-y-1">
          {clips.map((c, i) => (
            <li key={c}>
              <button
                type="button"
                onClick={() => {
                  navigator.clipboard?.writeText(c).catch(() => {});
                  setCopied(c);
                  window.setTimeout(() => setCopied(null), 1200);
                }}
                className="flex w-full items-center justify-between rounded-lg px-2 py-1.5 text-left text-[11.5px] hover:bg-white/[0.08]"
              >
                <span className="truncate">{c}</span>
                <span className="ml-2 shrink-0 text-[10px] text-white/40">{copied === c ? "Copied ✓" : i === 0 ? "📌" : "⌘V"}</span>
              </button>
            </li>
          ))}
        </ul>
      </Card>
    </div>
  );
}

function StatsTab({ stats, show, onShow, accent }: { stats: Stats; show: boolean; onShow: () => void; accent: string }) {
  const tiles: [string, string, number, string][] = [
    ["CPU", `${stats.cpu}%`, stats.cpu, "#ff8a70"],
    ["Memory", `${stats.ram} / 32G`, (stats.ram / 32) * 100, "#ffc46b"],
    ["GPU", `${stats.gpu}%`, stats.gpu, "#7ee0a1"],
    ["Network", `↓ ${stats.down} MB/s`, stats.down * 8, "#8fb8ff"],
    ["Disk", "412 / 994G", 41, "#c9a4ff"],
    ["Battery", "88% · 6h 10m", 88, "#59d98c"],
  ];
  return (
    <div>
      <div className="grid grid-cols-3 gap-2.5">
        {tiles.map(([k, v, pct, c]) => (
          <Card key={k}>
            <div className="text-[11px] font-semibold text-white/50">{k}</div>
            <div className="mt-0.5 font-mono text-[15px] tabular-nums">{v}</div>
            <div className="mt-2 h-1.5 rounded-full bg-white/10">
              <div className="h-1.5 rounded-full transition-all duration-700" style={{ width: `${Math.min(100, pct)}%`, background: c }} />
            </div>
          </Card>
        ))}
      </div>
      <div className="mt-2.5 flex items-center gap-2 px-1">
        <Chip icon="gauge" accent={accent} active={show} onClick={onShow}>
          Show CPU &amp; RAM in notch
        </Chip>
        <div className="ml-auto flex h-6 items-end gap-[3px]">
          {stats.cores.map((c, i) => (
            <span key={i} className="w-[5px] rounded-sm bg-[#ff8a70] transition-all duration-700" style={{ height: `${c}%`, opacity: 0.45 + c / 200 }} />
          ))}
        </div>
      </div>
    </div>
  );
}

function NotesTab({ accent }: { accent: string }) {
  const [todos, setTodos] = useState([
    { t: "Ship the new site", done: false },
    { t: "Reply to the design review", done: true },
    { t: "Record the launch video", done: false },
  ]);
  const [draft, setDraft] = useState("");
  const [note, setNote] = useState("Launch plan\n• Product Hunt on Tuesday\n• Tagline: the super notch for your Mac\n• Demo video with the prompter");
  return (
    <div className="grid grid-cols-2 gap-3">
      <Card>
        <div className="mb-2 text-[13px] font-bold">To-dos</div>
        <ul className="space-y-1">
          {todos.map((td, i) => (
            <li key={i}>
              <button
                type="button"
                onClick={() => setTodos((ts) => ts.map((x, j) => (j === i ? { ...x, done: !x.done } : x)))}
                className="flex w-full items-center gap-2 rounded-lg px-1.5 py-1 text-left text-[12px] hover:bg-white/[0.06]"
              >
                <span
                  className="flex h-[15px] w-[15px] shrink-0 items-center justify-center rounded-[5px] border"
                  style={{ borderColor: td.done ? accent : "rgba(255,255,255,0.3)", background: td.done ? accent : "transparent" }}
                >
                  {td.done && <Icon name="check" className="h-2.5 w-2.5" style={{ color: ON_ACCENT }} />}
                </span>
                <span className={td.done ? "text-white/40 line-through" : ""}>{td.t}</span>
              </button>
            </li>
          ))}
        </ul>
        <form
          className="mt-1.5"
          onSubmit={(e) => {
            e.preventDefault();
            if (!draft.trim()) return;
            setTodos((ts) => [...ts, { t: draft.trim(), done: false }]);
            setDraft("");
          }}
        >
          <input
            value={draft}
            onChange={(e) => setDraft(e.target.value)}
            placeholder="+ Add a to-do"
            aria-label="Add a to-do"
            className="w-full rounded-lg bg-white/[0.06] px-2 py-1.5 text-[11.5px] text-white outline-none placeholder:text-white/35 focus:bg-white/[0.1]"
          />
        </form>
      </Card>
      <Card>
        <div className="mb-2 text-[13px] font-bold">Notes</div>
        <textarea
          value={note}
          onChange={(e) => setNote(e.target.value)}
          aria-label="Notes"
          className="h-[118px] w-full resize-none bg-transparent text-[12px] leading-relaxed text-white/85 outline-none"
        />
      </Card>
    </div>
  );
}

function PrompterTab({
  running,
  accent,
  recording,
  onRecording,
  onStart,
  onStop,
}: {
  running: boolean;
  accent: string;
  recording: boolean;
  onRecording: () => void;
  onStart: () => void;
  onStop: () => void;
}) {
  return (
    <Card>
      <div className="flex items-start gap-4">
        <div className="min-w-0 flex-1">
          <div className="mb-1.5 text-[13px] font-bold">Teleprompter</div>
          <div className="h-[104px] overflow-hidden text-[12px] leading-relaxed text-white/75">
            {SCRIPT.split("\n").map((l, i) => (
              <p key={i} className={l.startsWith("[") ? "italic text-[#ff9d7a]" : ""}>
                {l}
              </p>
            ))}
          </div>
        </div>
        <div className="flex w-[170px] shrink-0 flex-col gap-1.5">
          <button
            type="button"
            onClick={running ? onStop : onStart}
            className="rounded-full py-2 text-[12px] font-bold transition active:scale-95"
            style={{ background: running ? "rgba(255,255,255,0.12)" : accent, color: running ? "#fff" : ON_ACCENT }}
          >
            {running ? "Stop prompter" : "▶ Start prompter"}
          </button>
          <button
            type="button"
            onClick={onRecording}
            className="flex items-center justify-center gap-1.5 rounded-full bg-white/[0.08] py-2 text-[11.5px] font-semibold hover:bg-white/[0.14]"
          >
            <span className={`h-2 w-2 rounded-full ${recording ? "animate-pulse bg-red-500" : "bg-white/40"}`} />
            Recording mode {recording ? "on" : "off"}
          </button>
          <div className="px-1 text-[10px] leading-snug text-white/40">Scrolls under the notch, right below your camera.</div>
        </div>
      </div>
    </Card>
  );
}

function Eq() {
  return (
    <span className="ml-auto flex h-3 shrink-0 items-end gap-[2px]">
      {[0, 0.25, 0.5, 0.12].map((d) => (
        <span key={d} className="eq-bar w-[2.5px] rounded-full bg-[#ff9d7a]" style={{ height: "100%", animationDelay: `${d}s` }} />
      ))}
    </span>
  );
}

function Waveform({ phase, colors }: { phase: VoicePhase; colors: readonly [string, string] }) {
  return (
    <span className="flex h-[18px] items-center gap-[3px]">
      {Array.from({ length: 11 }).map((_, i) => (
        <span
          key={i}
          className="eq-bar w-[3px] rounded-full"
          style={{
            height: "100%",
            animationDelay: `${(i % 5) * 0.11}s`,
            animationDuration: phase === "listening" ? "0.55s" : phase === "thinking" ? "1.6s" : "1s",
            background: phase === "speaking" ? "#7ee0a1" : `linear-gradient(${colors[0]}, ${colors[1]})`,
          }}
        />
      ))}
    </span>
  );
}

// ---------- helpers ----------

function fmt(s: number) {
  if (!isFinite(s) || s < 0) s = 0;
  s = Math.floor(s);
  const h = Math.floor(s / 3600);
  const m = Math.floor((s % 3600) / 60);
  const sec = s % 60;
  return h ? `${h}:${String(m).padStart(2, "0")}:${String(sec).padStart(2, "0")}` : `${m}:${String(sec).padStart(2, "0")}`;
}

type Stats = { cpu: number; ram: number; gpu: number; down: number; cores: number[] };

// Gently wandering numbers so the stats feel live. Changes once per clock tick.
function useStats(now: number | null): Stats {
  const [stats, setStats] = useState<Stats>({ cpu: 14, ram: 19.4, gpu: 9, down: 2.4, cores: [30, 22, 41, 18, 12, 9, 26, 15] });
  useEffect(() => {
    if (!now) return;
    const walk = (v: number, lo: number, hi: number, step: number) => Math.min(hi, Math.max(lo, v + (Math.random() - 0.5) * step));
    setStats((r) => ({
      cpu: Math.round(walk(r.cpu, 6, 48, 9)),
      ram: Math.round(walk(r.ram, 17.5, 22, 0.5) * 10) / 10,
      gpu: Math.round(walk(r.gpu, 3, 35, 7)),
      down: Math.round(walk(r.down, 0.2, 9, 1.6) * 10) / 10,
      cores: r.cores.map((c) => Math.round(walk(c, 4, 95, 22))),
    }));
  }, [now]);
  return stats;
}

const PATHS: Record<string, string> = {
  grid: "M4 4h6v6H4V4Zm10 0h6v6h-6V4ZM4 14h6v6H4v-6Zm10 0h6v6h-6v-6Z",
  history: "M3 12a9 9 0 1 0 3-6.7M3 4v4h4M12 8v4l3 2",
  gauge: "M12 21a9 9 0 1 1 0-18 9 9 0 0 1 0 18Zm0-9 4-4M7 15h.01M12 6h.01M17 15h.01",
  note: "M5 4h14v16H5V4Zm3 5h8m-8 4h8m-8 4h5",
  lines: "M4 6h16M4 10h16M4 14h10M4 18h7",
  calendar: "M8 2v4m8-4v4M3 10h18M5 4h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2Z",
  cup: "M17 8h1a4 4 0 0 1 0 8h-1M3 8h14v9a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4V8Zm3-6v2m4-2v2m4-2v2",
  mic: "M12 3a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0V6a3 3 0 0 1 3-3Zm-7 8a7 7 0 0 0 14 0M12 18v3",
  clipboard: "M9 4h6a1 1 0 0 1 1 1v1H8V5a1 1 0 0 1 1-1Zm-3 2h12v14a1 1 0 0 1-1 1H7a1 1 0 0 1-1-1V6Z",
  record: "M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6Zm0 6a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z",
  power: "M12 3v8m6.4-4.4a8 8 0 1 1-12.8 0",
  sparkles: "M12 3l1.8 4.7L18.5 9.5l-4.7 1.8L12 16l-1.8-4.7L5.5 9.5l4.7-1.8L12 3Zm7 11 .9 2.1L22 17l-2.1.9L19 20l-.9-2.1L16 17l2.1-.9L19 14Z",
  check: "m5 12 5 5 9-10",
  play: "M7 4.5v15a1 1 0 0 0 1.5.86l12-7.5a1 1 0 0 0 0-1.72l-12-7.5A1 1 0 0 0 7 4.5Z",
  pause: "M6 4h4v16H6V4Zm8 0h4v16h-4V4Z",
  forward: "M3 5.5v13a1 1 0 0 0 1.5.86L12 15v3.5a1 1 0 0 0 1.5.86l9-6.5a1 1 0 0 0 0-1.72l-9-6.5A1 1 0 0 0 12 5.5V9L4.5 4.64A1 1 0 0 0 3 5.5Z",
  back: "M21 5.5v13a1 1 0 0 1-1.5.86L12 15v3.5a1 1 0 0 1-1.5.86l-9-6.5a1 1 0 0 1 0-1.72l9-6.5A1 1 0 0 1 12 5.5V9l7.5-4.36A1 1 0 0 1 21 5.5Z",
};

function Icon({ name, className = "", fill, style }: { name: string; className?: string; fill?: boolean; style?: React.CSSProperties }) {
  return (
    <svg
      viewBox="0 0 24 24"
      className={className}
      style={style}
      fill={fill ? "currentColor" : "none"}
      stroke={fill ? "none" : "currentColor"}
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden
    >
      <path d={PATHS[name]} />
    </svg>
  );
}

function Wallpaper() {
  return (
    <svg viewBox="0 0 1600 1000" preserveAspectRatio="xMidYMid slice" className="absolute inset-0 h-full w-full" aria-hidden>
      <defs>
        <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="#2c2158" />
          <stop offset="0.55" stopColor="#b9557a" />
          <stop offset="1" stopColor="#ffb07a" />
        </linearGradient>
        <radialGradient id="sun" cx="0.5" cy="0.66" r="0.35">
          <stop offset="0" stopColor="#ffe2b8" stopOpacity="0.9" />
          <stop offset="1" stopColor="#ffe2b8" stopOpacity="0" />
        </radialGradient>
      </defs>
      <rect width="1600" height="1000" fill="url(#sky)" />
      <rect width="1600" height="1000" fill="url(#sun)" />
      <path d="M0 660 C 260 580, 420 720, 700 640 S 1180 540, 1600 630 V1000 H0Z" fill="#8e3f6b" opacity="0.85" />
      <path d="M0 760 C 300 680, 560 820, 860 740 S 1320 670, 1600 750 V1000 H0Z" fill="#5d2a5e" opacity="0.92" />
      <path d="M0 870 C 340 800, 620 920, 980 850 S 1400 810, 1600 860 V1000 H0Z" fill="#2f1840" />
    </svg>
  );
}

function AppleGlyph({ size }: { size: number }) {
  return (
    <svg viewBox="0 0 24 24" width={size} height={size} fill="currentColor" aria-hidden>
      <path d="M16.37 12.6c-.02-2.2 1.8-3.26 1.88-3.31-1.03-1.5-2.62-1.7-3.18-1.73-1.35-.14-2.64.8-3.33.8-.69 0-1.74-.78-2.86-.76-1.47.02-2.83.86-3.59 2.17-1.53 2.65-.39 6.58 1.1 8.73.73 1.05 1.6 2.23 2.73 2.19 1.1-.04 1.51-.71 2.84-.71 1.32 0 1.7.71 2.85.69 1.18-.02 1.93-1.07 2.65-2.13.84-1.22 1.18-2.4 1.2-2.46-.03-.01-2.3-.88-2.29-3.48ZM14.2 6.13c.6-.73 1.01-1.75.9-2.76-.87.04-1.92.58-2.54 1.31-.56.64-1.05 1.67-.92 2.66.97.08 1.96-.49 2.56-1.21Z" />
    </svg>
  );
}
