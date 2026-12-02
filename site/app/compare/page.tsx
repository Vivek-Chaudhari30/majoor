import Link from "next/link";
import { Callout, SubPage, Table } from "../components";
import { SITE_URL, pageMetadata } from "../site";

export const metadata = pageMetadata({
  title: "Best Notch Apps for Mac Compared (2026) | Majoor",
  description: "Majoor, NotchNook, Boring Notch and Alcove side by side: price, license, file shelf, music, teleprompter, voice and coding-agent alerts.",
  path: "/compare",
});

const NN = "https://lo.cafe/notchnook";
const BN = "https://github.com/TheBoredTeam/boring.notch";

export default function ComparePage() {
  return (
    <SubPage
      trail={[["/compare", "Compare"]]}
      eyebrow="side by side"
      title="Notch apps for Mac, compared."
      lead={
        <>
          Short answer: if you want a free notch app with the widest feature set, including a file shelf, a teleprompter, push-to-talk voice and
          Claude Code / Codex alerts, pick Majoor. If you want the most polished paid app, pick NotchNook. If you want a free, music-first app with
          a big community and system HUD replacements, pick Boring Notch.
        </>
      }
      updated="Dec 2, 2026"
      schema={[
        {
          "@type": "ItemList",
          "@id": `${SITE_URL}/compare#apps`,
          name: "Notch apps for Mac compared on this page",
          itemListElement: [
            ["Majoor", `${SITE_URL}/`],
            ["NotchNook", `${SITE_URL}/compare/notchnook`],
            ["Boring Notch", `${SITE_URL}/compare/boring-notch`],
            ["Alcove", null],
          ].map(([name, url], i) => ({ "@type": "ListItem", position: i + 1, name, ...(url ? { url } : {}) })),
        },
      ]}
    >
      <p>
        A notch app turns the black cut-out at the top of a MacBook screen into something useful. Hover it, and it opens into a small panel with
        music controls, files, timers or whatever the app offers. There are now several of them. This page compares the four people ask about most,
        based on each project&apos;s own site or README.
      </p>

      <h2>The table</h2>
      <Table
        head={["", "Majoor", "NotchNook", "Boring Notch", "Alcove"]}
        rows={[
          ["Price", "Free", "$25 lifetime or ~$3/month (48-hour trial)", "Free", "Paid"],
          ["Source code", "Open source (MIT)", "Closed", "Open source (GPL-3.0)", "Closed"],
          ["macOS", "14 or later", "—", "14 or later", "—"],
          ["Now playing", "Yes", "Yes", "Yes, with a visualizer", "—"],
          ["File shelf", "Yes, with AirDrop, Quick Look, auto-expiry and a 1 GB cap", "Yes, with AirDrop", "Yes, with AirDrop", "—"],
          ["Calendar / next meeting", "Next meeting with one-click Join", "Yes", "Yes", "—"],
          ["Clipboard history", "Yes (last 30 copies)", "—", "—", "—"],
          ["Notes, to-dos, reminders", "Yes", "—", "—", "—"],
          ["Timers & Pomodoro", "Yes", "—", "—", "—"],
          ["Teleprompter", "Yes, under the camera", "—", "—", "—"],
          ["Hide from screen shares", "Yes (Recording mode)", "—", "—", "—"],
          ["Claude Code / Codex alerts", "Yes, answer prompts from the notch", "—", "—", "—"],
          ["Voice assistant", "Push-to-talk (own OpenAI key)", "—", "—", "—"],
          ["System HUD replacement", "—", "—", "Yes (volume, brightness, backlight)", "—"],
          ["Camera mirror", "—", "—", "Yes", "—"],
          ["Macs without a notch", "Yes, draws its own island", "Yes", "—", "—"],
        ]}
      />
      <p className="text-[14px] text-fg/70">
        Checked: Dec 1, 2026. Sources: <a href={NN}>NotchNook site</a>, <a href={BN}>Boring Notch README</a>, Majoor&apos;s own{" "}
        <Link href="/features">feature list</Link>. &ldquo;—&rdquo; means we couldn&apos;t confirm it from the project&apos;s own pages, not that it
        is missing.
      </p>

      <h2>Majoor</h2>
      <p>
        Majoor is free and MIT licensed. It does the usual notch things (now playing, a <Link href="/features/file-shelf">file shelf</Link>, your
        next meeting) and adds tools you won&apos;t find together anywhere else: an{" "}
        <Link href="/features/teleprompter">under-camera teleprompter</Link>, a recording mode that hides the notch from screen shares,{" "}
        <Link href="/features/agent-alerts">live Claude Code and Codex status</Link> with permission prompts you can answer from the notch, and{" "}
        <Link href="/features/voice">push-to-talk voice</Link> on ⌃⌥. It&apos;s newer and maintained by one person, and it&apos;s signed but not
        notarized yet, so the first launch needs a one-time Open Anyway in Privacy &amp; Security.
      </p>

      <h2>NotchNook</h2>
      <p>
        NotchNook is the best-known paid notch app. It has a polished file tray with AirDrop, music controls, calendar and widgets, and it works on
        Macs without a notch. It costs $25 for a lifetime license (two Macs) or about $3 a month after a 48-hour trial.{" "}
        <Link href="/compare/notchnook">Read Majoor vs NotchNook</Link>.
      </p>

      <h2>Boring Notch</h2>
      <p>
        Boring Notch is free and open source (GPL-3.0) with a large community on GitHub. It&apos;s music-first, with a visualizer, and adds a
        calendar, a file shelf with AirDrop, replacements for the macOS volume and brightness HUDs, and a camera mirror. You can install it with
        Homebrew. <Link href="/compare/boring-notch">Read Majoor vs Boring Notch</Link>.
      </p>

      <h2>Alcove</h2>
      <p>
        Alcove is a paid notch app known for its Dynamic-Island-style animations. We haven&apos;t verified its full feature list, so it&apos;s
        mostly blank in the table above.
      </p>

      <h2>How to choose</h2>
      <ul>
        <li>
          <strong>You want it free and open source:</strong> Majoor or Boring Notch. Majoor has more tools; Boring Notch has the bigger community
          and HUD replacements.
        </li>
        <li>
          <strong>You run Claude Code or Codex:</strong> Majoor. It&apos;s the only one here that shows agent status and lets you allow or deny
          permission prompts from the notch.
        </li>
        <li>
          <strong>You record videos or present:</strong> Majoor, for the teleprompter and Recording mode.
        </li>
        <li>
          <strong>You want a mature, supported paid product:</strong> NotchNook.
        </li>
      </ul>

      <Callout>
        Product names belong to their owners and are used here only to compare. Majoor isn&apos;t affiliated with any of these apps. Spot
        something out of date? <a href="https://github.com/Vivek-Chaudhari30/my_majoor/issues">Open an issue</a> and we&apos;ll fix it.
      </Callout>
    </SubPage>
  );
}
