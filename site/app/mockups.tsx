// Static HTML drawings of notch panels that have no screenshot yet. They are
// decorative (aria-hidden): every fact they show is also in the page text.

export function AgentMockup() {
  return (
    <div aria-hidden className="relative mx-auto w-full max-w-md select-none">
      <div className="mx-auto w-[94%] rounded-b-[30px] bg-black px-5 pb-5 pt-4 text-white shadow-[0_40px_60px_-25px_rgba(0,0,0,0.7)]">
        <div className="flex items-center justify-between text-[11px] font-semibold text-white/50">
          <span>Agents</span>
          <span className="flex gap-1.5">
            <span className="rounded-full bg-amber-400/20 px-2 py-0.5 text-amber-300">1 needs you</span>
            <span className="rounded-full bg-emerald-400/20 px-2 py-0.5 text-emerald-300">1 done</span>
          </span>
        </div>
        <div className="mt-3 rounded-2xl bg-white/[0.07] p-3.5">
          <div className="flex items-center gap-2 text-[12px]">
            <span className="h-2 w-2 rounded-full bg-amber-400" />
            <span className="font-semibold">Claude Code · my-app</span>
            <span className="ml-auto text-white/40">now</span>
          </div>
          <p className="mt-2 text-[13px] text-white/80">Allow Bash?</p>
          <p className="mt-1 truncate rounded-lg bg-black/60 px-2 py-1 font-mono text-[11.5px] text-white/70">npm run test -- --watch=false</p>
          <div className="mt-3 flex gap-1.5 whitespace-nowrap text-[11.5px] font-semibold sm:gap-2 sm:text-[12px]">
            <span className="rounded-lg bg-emerald-500 px-2.5 py-1.5 text-black">Allow ⏎</span>
            <span className="rounded-lg bg-white/10 px-2.5 py-1.5">Always</span>
            <span className="rounded-lg bg-red-500/80 px-2.5 py-1.5">Deny ⎋</span>
          </div>
        </div>
        <div className="mt-2 flex items-center gap-2 rounded-2xl bg-white/[0.04] px-3.5 py-2.5 text-[12px]">
          <span className="h-2 w-2 rounded-full bg-emerald-400" />
          <span className="font-semibold">Codex · api</span>
          <span className="truncate text-white/50">Done: all 42 tests pass</span>
        </div>
        <div className="mt-3 grid grid-cols-2 gap-2 text-[10.5px] text-white/50">
          <Meter label="5-hour" pct={38} />
          <Meter label="Week" pct={61} />
        </div>
      </div>
    </div>
  );
}

function Meter({ label, pct }: { label: string; pct: number }) {
  return (
    <div>
      <div className="flex justify-between">
        <span>{label}</span>
        <span>{pct}%</span>
      </div>
      <div className="mt-1 h-1.5 rounded-full bg-white/10">
        <div className="h-full rounded-full bg-sky-400" style={{ width: `${pct}%` }} />
      </div>
    </div>
  );
}

export function ShelfMockup() {
  const items = [
    ["PDF", "Invoice-Nov.pdf", "bg-red-400/80"],
    ["PNG", "Screenshot 09.41", "bg-sky-400/80"],
    ["URL", "github.com/…", "bg-violet-400/80"],
    ["TXT", "Meeting notes", "bg-amber-300/80"],
    ["DIR", "Design assets", "bg-emerald-400/80"],
  ];
  return (
    <div aria-hidden className="relative mx-auto w-full max-w-md select-none">
      <div className="mx-auto w-[94%] rounded-b-[30px] bg-black px-5 pb-5 pt-4 text-white shadow-[0_40px_60px_-25px_rgba(0,0,0,0.7)]">
        <div className="flex items-center justify-between text-[11px] font-semibold text-white/50">
          <span>Shelf · 5 items</span>
          <span className="flex gap-2">
            <span className="rounded-full bg-white/10 px-2 py-0.5">AirDrop all</span>
            <span className="rounded-full bg-white/10 px-2 py-0.5">1 day ◷</span>
          </span>
        </div>
        <div className="mt-3 grid grid-cols-5 gap-2">
          {items.map(([kind, name, color], i) => (
            <div key={name} className={`flex flex-col items-center gap-1.5 rounded-xl p-1.5 ${i === 1 ? "bg-white/15 ring-1 ring-white/30" : ""}`}>
              <span className={`flex h-11 w-9 items-end justify-center rounded-md pb-1 text-[9px] font-bold text-black ${color}`}>{kind}</span>
              <span className="w-full truncate text-center text-[9.5px] text-white/70">{name}</span>
            </div>
          ))}
        </div>
        <div className="mt-3 rounded-xl border border-dashed border-white/20 py-2.5 text-center text-[11.5px] text-white/45">Drop files, links or text here</div>
      </div>
    </div>
  );
}
