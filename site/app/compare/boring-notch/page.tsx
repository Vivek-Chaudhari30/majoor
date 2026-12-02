import Link from "next/link";
import { Callout, SubPage, Table, faqLd } from "../../components";
import { pageMetadata } from "../../site";

export const metadata = pageMetadata({
  title: "Boring Notch Alternative: Majoor vs Boring Notch",
  description: "Two free, open-source notch apps for Mac. Boring Notch is music-first with HUD replacements; Majoor adds a teleprompter, voice and Claude Code alerts.",
  path: "/compare/boring-notch",
});

const BN = "https://github.com/TheBoredTeam/boring.notch";

const FAQ: [string, string][] = [
  [
    "Are both apps really free?",
    "Yes. Both are free and open source. Majoor's voice feature calls OpenAI with your own key, which costs roughly $0.05–$0.15 a day at light use; nothing else in Majoor costs money."
  ],
  [
    "Which one is safer to install?",
    "Neither is notarized by Apple, so macOS warns you the first time for both. Both publish their full source on GitHub, so you can read it or build it yourself. Majoor's first-launch steps are on the install page."
  ],
  [
    "Can I run them side by side?",
    "Not usefully. Both want the notch and the hover area under it. Quit one while you try the other."
  ],
  [
    "Does Majoor replace the volume and brightness HUD?",
    "No. If that matters to you, Boring Notch does it."
  ]
];

export default function VsBoringNotch() {
  return (
    <SubPage
      trail={[
        ["/compare", "Compare"],
        ["/compare/boring-notch", "Majoor vs Boring Notch"],
      ]}
      eyebrow="free vs free"
      title="Majoor vs Boring Notch."
      lead={
        <>
          Short answer: both are free and open source. Boring Notch is music-first, replaces the macOS volume and brightness HUDs, and has a much
          bigger community. Majoor packs in more tools: clipboard history, notes, timers, a teleprompter, push-to-talk voice and live Claude Code /
          Codex status.
        </>
      }
      updated="Dec 2, 2026"
      schema={[faqLd("/compare/boring-notch", FAQ)]}
    >
      <p>
        If you&apos;ve decided you want a free notch app, these are the two you&apos;ll probably end up choosing between. They share the same
        idea, hover the notch and it opens, and both have music controls, a calendar and a file shelf with AirDrop. The rest is different.
      </p>

      <h2>At a glance</h2>
      <Table
        head={["", "Majoor", "Boring Notch"]}
        rows={[
          ["Price", "Free", "Free"],
          ["License", "MIT", "GPL-3.0"],
          ["Community", "New, solo maintainer", "Large (about 11.5k GitHub stars)"],
          ["macOS to run", "14 or later", "14 Sonoma or later"],
          ["Install", "DMG, then automatic updates", "DMG or Homebrew cask"],
          ["Notarized", "No (signed, right-click → Open once)", "No (README explains the first-launch warning)"],
          ["Now playing", "Spotify and Apple Music, seekable", "Yes, with a visualizer"],
          ["File shelf", "AirDrop, Quick Look, auto-expiry, 1 GB / 100-item cap", "Yes, with AirDrop"],
          ["Calendar", "Next meeting with one-click Join", "Calendar integration"],
          ["System HUD replacement", "—", "Volume, brightness, keyboard backlight"],
          ["Camera mirror", "—", "Yes"],
          ["Clipboard history", "Last 30 copies, pinning", "—"],
          ["Notes, to-dos, reminders", "Yes", "—"],
          ["Timers & Pomodoro", "Yes", "—"],
          ["Teleprompter", "Under the camera, voice pacing", "—"],
          ["Hide from screen shares", "Recording mode", "—"],
          ["Claude Code / Codex", "Live status, answer prompts, usage meters", "—"],
          ["Voice", "Hold ⌃⌥ (own OpenAI key)", "—"],
          ["Live system stats", "CPU, memory, GPU, network, disk, battery", "Battery and charging"],
        ]}
      />
      <p className="text-[14px] text-fg/70">
        Checked: Dec 1, 2026. Source: <a href={BN}>Boring Notch on GitHub</a> (README and repository details) and Majoor&apos;s{" "}
        <Link href="/features">feature list</Link>. &ldquo;—&rdquo; means the README doesn&apos;t list it.
      </p>

      <h2>Where Boring Notch is better</h2>
      <ul>
        <li>
          <strong>Community.</strong> Thousands of stars, many contributors and a lot of eyes on bugs. Majoor is one person&apos;s project.
        </li>
        <li>
          <strong>HUD replacement.</strong> It swaps the stock macOS volume, brightness and keyboard backlight pop-ups for notch versions. Majoor
          doesn&apos;t.
        </li>
        <li>
          <strong>Camera mirror.</strong> A quick look at yourself before a call.
        </li>
        <li>
          <strong>Music visuals.</strong> A visualizer next to the track, if music is the main reason you want a notch app.
        </li>
        <li>
          <strong>Homebrew.</strong> <code>brew install --cask</code> works, and the cask skips the first-launch warning.
        </li>
      </ul>

      <h2>Where Majoor is better</h2>
      <ul>
        <li>
          <strong>More tools in one place.</strong> Clipboard history, quick notes with to-dos and reminders, timers and Pomodoro, keep awake, and
          live CPU, memory, GPU, network and disk stats.
        </li>
        <li>
          <strong>Coding agents.</strong> The <Link href="/features/agent-alerts">Agents tab</Link> shows Claude Code and Codex sessions as
          working, needs you or done, lets you allow or deny Claude Code permission prompts from the notch, and shows 5-hour and weekly usage
          meters.
        </li>
        <li>
          <strong>Creator tools.</strong> An <Link href="/features/teleprompter">under-camera teleprompter</Link> and a recording mode that hides
          the notch from screen shares.
        </li>
        <li>
          <strong>Voice.</strong> <Link href="/features/voice">Hold ⌃⌥</Link> and say what you want. It uses your own OpenAI key; everything else
          works without one.
        </li>
        <li>
          <strong>A shelf that cleans up.</strong> The <Link href="/features/file-shelf">file shelf</Link> caps copies at 1 GB and 100 items and
          clears items after a day by default.
        </li>
        <li>
          <strong>Permissive license.</strong> MIT instead of GPL-3.0, if you plan to reuse code.
        </li>
      </ul>

      <h2>Choose Boring Notch if…</h2>
      <p>
        music is the main thing, you want the stock volume and brightness pop-ups replaced, or you prefer a project with a large community and
        Homebrew install.
      </p>

      <h2>Choose Majoor if…</h2>
      <p>
        you want the notch to do more than music: notes, timers, clipboard, a teleprompter, voice, or a live view of Claude Code and Codex while
        they work.
      </p>

      <h2>Questions</h2>
      <h3>Are both apps really free?</h3>
      <p>
        Yes. Both are free and open source. Majoor&apos;s voice feature calls OpenAI with your own key, which costs roughly $0.05–$0.15 a day at
        light use; nothing else in Majoor costs money.
      </p>
      <h3>Which one is safer to install?</h3>
      <p>
        Neither is notarized by Apple, so macOS warns you the first time for both. Both publish their full source on GitHub, so you can read it or
        build it yourself. Majoor&apos;s first-launch steps are on the <Link href="/docs/install">install page</Link>.
      </p>
      <h3>Can I run them side by side?</h3>
      <p>Not usefully. Both want the notch and the hover area under it. Quit one while you try the other.</p>
      <h3>Does Majoor replace the volume and brightness HUD?</h3>
      <p>No. If that matters to you, Boring Notch does it.</p>

      <Callout>
        Boring Notch is a project of TheBoredTeam and is named here only to compare. Majoor isn&apos;t affiliated with it. Details are from its
        GitHub README on Dec 1, 2026. See all apps on the <Link href="/compare">comparison page</Link>.
      </Callout>
    </SubPage>
  );
}
