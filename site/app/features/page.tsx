import Link from "next/link";
import { SubPage } from "../components";
import { SITE_URL, pageMetadata } from "../site";

export const metadata = pageMetadata({
  title: "Majoor Features: Everything Your Mac Notch Can Do",
  description:
    "Every Majoor feature: Claude Code and Codex alerts, file shelf, teleprompter, push-to-talk voice, music, clipboard history, timers, notes and system stats.",
  path: "/features",
});

const SPOKES: { href: string; title: string; body: string }[] = [
  {
    href: "/features/agent-alerts",
    title: "Claude Code & Codex alerts",
    body: "See which agent sessions are working, done or need you. Allow, deny or answer Claude Code from the notch, and watch your 5-hour and weekly limits.",
  },
  {
    href: "/features/file-shelf",
    title: "File shelf",
    body: "Drop files, images, links or text on the notch. Drag them out, AirDrop or Quick Look them. Capped at 1 GB, expires after a day by default.",
  },
  {
    href: "/features/teleprompter",
    title: "Teleprompter & recording mode",
    body: "Scripts scroll right under the camera, with voice pacing. Recording mode hides the notch from Zoom, OBS and screen recordings.",
  },
  {
    href: "/features/voice",
    title: "Push-to-talk voice & dictation",
    body: "Hold ⌃⌥ and say it: open apps and sites, set timers, add to-dos, skip songs, join your meeting. Add ⇧ to type with your voice in any app. Uses your own OpenAI key.",
  },
];

const MORE: [string, string][] = [
  ["Now playing", "Album art, seekable progress and play, pause, next and previous for Spotify and Apple Music. Radio stream titles show too."],
  ["Clipboard history", "Your last 30 copies in the Assistant tab (Clipboard), with pinning and click-to-paste. Password-manager and concealed copies are skipped."],
  ["Quick notes", "A searchable scratchpad. Press ▶ on any note to play it in the teleprompter."],
  ["To-dos & reminders", "Tick items off and pick Remind me in 15 minutes up to tomorrow 9 AM. When it's due, an alert drops out of the notch with Done and Snooze."],
  ["Timers & Pomodoro", "Countdowns and focus cycles with a chime and a Time's up alert."],
  ["Next meeting", "Your next calendar event with one-click Join for Zoom, Google Meet, Microsoft Teams, Webex, Whereby and FaceTime links."],
  ["Keep awake", "Stop your Mac from sleeping for a while, forever, or while a specific app is running, with or without keeping the screen on."],
  ["Live system stats", "CPU per core, memory pressure, GPU, network, disk and battery health. One switch puts CPU and RAM on the closed notch."],
  ["Automatic updates", "Majoor checks once a day, downloads quietly and verifies the signature. Update now installs and relaunches."],
  ["Three themes", "Graphite, Coral or Sky accents. The island itself always stays black, like the real notch."],
];

export default function FeaturesPage() {
  return (
    <SubPage
      trail={[["/features", "Features"]]}
      eyebrow="everything in one notch"
      title="Everything Majoor does."
      lead={
        <>
          Majoor turns the MacBook notch into a small island of tools. Hover it and it opens into tabs: Home, Shelf, Assistant, Stats, Agents,
          Notes and Prompter. Everything below is in the same free download.
        </>
      }
      updated="Dec 2, 2026"
      schema={[
        {
          "@type": "CollectionPage",
          "@id": `${SITE_URL}/features#webpage`,
          url: `${SITE_URL}/features`,
          name: "Majoor features",
          about: { "@id": `${SITE_URL}/#software` },
          hasPart: SPOKES.map((s) => ({ "@type": "WebPage", "@id": `${SITE_URL}${s.href}#webpage`, url: `${SITE_URL}${s.href}`, name: s.title })),
        },
      ]}
    >
      <h2>What can you do with the MacBook notch?</h2>
      <p>
        With Majoor, the notch becomes a hover panel for everyday tools: music controls, a file shelf, clipboard history, notes and to-dos,
        timers, your next meeting, system stats, an under-camera teleprompter, Claude Code and Codex status, and push-to-talk voice.
      </p>
      <ul className="not-prose mt-6 grid gap-4 sm:grid-cols-2">
        {SPOKES.map((s) => (
          <li key={s.href}>
            <Link href={s.href} className="group flex h-full flex-col rounded-[24px] bg-surface p-6 transition-transform hover:-translate-y-0.5">
              <h3 className="text-[21px] font-bold tracking-tight">{s.title}</h3>
              <p className="mt-2 flex-1 text-[15px] leading-relaxed text-fg/80">{s.body}</p>
              <span className="mt-4 text-[14px] font-semibold text-accent">Read more →</span>
            </Link>
          </li>
        ))}
      </ul>

      <h2>Everything else in the notch</h2>
      <dl className="not-prose mt-6 grid gap-x-8 gap-y-6 sm:grid-cols-2">
        {MORE.map(([t, b]) => (
          <div key={t}>
            <dt className="text-[17px] font-bold tracking-tight">{t}</dt>
            <dd className="mt-1 text-[15px] leading-relaxed text-fg/80">{b}</dd>
          </div>
        ))}
      </dl>

      <h2>Built to stay out of the way</h2>
      <p>
        Majoor has no Dock icon and no menu-bar icon. It lives only in the notch, follows the display your pointer is on, and stays black when
        closed so it looks like part of the screen. Features that sample data, like system stats, only run while you look at them. The notch
        utilities need no account and no API key, and they don&apos;t send anything off your Mac. Only the optional voice assistant talks to
        OpenAI, with your own key. See <Link href="/privacy">privacy</Link>.
      </p>

      <h2>Requirements</h2>
      <ul>
        <li>macOS 14 Sonoma or later</li>
        <li>Apple Silicon or Intel (universal build). Macs without a notch get a drawn island at the top of the screen.</li>
        <li>Microphone and Accessibility access for voice and the push-to-talk shortcut (⌃⌥ by default). Everything else asks only when you first use it.</li>
      </ul>
      <p>
        New to Majoor? Start with the <Link href="/docs/install">install guide</Link>, or see{" "}
        <Link href="/compare">how it compares with NotchNook and Boring Notch</Link>.
      </p>
    </SubPage>
  );
}
