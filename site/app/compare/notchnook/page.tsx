import Link from "next/link";
import { Callout, SubPage, Table, faqLd } from "../../components";
import { pageMetadata } from "../../site";

export const metadata = pageMetadata({
  title: "NotchNook Alternative: Majoor vs NotchNook",
  description: "Majoor is a free, open-source NotchNook alternative with a file shelf, teleprompter, voice and Claude Code alerts. Where each app is better.",
  path: "/compare/notchnook",
});

const NN = "https://lo.cafe/notchnook";

const FAQ: [string, string][] = [
  [
    "Is Majoor a free NotchNook alternative?",
    "Yes. Majoor is free and open source under the MIT license, and it covers NotchNook's core: now playing, a file shelf with AirDrop and your calendar. It doesn't try to copy NotchNook's widgets one for one."
  ],
  [
    "Does Majoor have a file shelf like NotchNook?",
    "Yes, since v1.6.0. Drop files, folders, images, links or text on the notch, then drag them out again, AirDrop them or open them in Quick Look."
  ],
  [
    "Can I run both?",
    "Technically yes, but both want the same hover area at the top of the screen, so they'll fight over it. Quit one while you try the other."
  ],
  [
    "Does Majoor work on a Mac without a notch?",
    "Yes. Release builds are universal (Apple Silicon and Intel) and need macOS 14 or later. Without a notch, Majoor draws its own island at the top of the screen."
  ]
];

export default function VsNotchNook() {
  return (
    <SubPage
      trail={[
        ["/compare", "Compare"],
        ["/compare/notchnook", "Majoor vs NotchNook"],
      ]}
      eyebrow="notchnook alternative"
      title="Majoor vs NotchNook."
      lead={
        <>
          Short answer: NotchNook is a polished paid app ($25 lifetime or about $3 a month). Majoor is free and open source, has a file shelf too,
          and adds a teleprompter, a recording mode, live Claude Code / Codex status and push-to-talk voice. Pick NotchNook for maturity and
          support; pick Majoor for price, source code and the extra tools.
        </>
      }
      updated="Dec 2, 2026"
      schema={[faqLd("/compare/notchnook", FAQ)]}
    >
      <p>
        Both apps turn the MacBook notch into a panel that opens when you hover it. They overlap on the basics: music controls, a place to park
        files, and your calendar. They differ on price, on who builds them, and on what else lives in the notch.
      </p>

      <h2>At a glance</h2>
      <Table
        head={["", "Majoor", "NotchNook"]}
        rows={[
          ["Price", "Free, no account", "$25 lifetime (2 Macs) or ~$3/month, 48-hour trial"],
          ["Source code", "Open source, MIT", "Closed source"],
          ["Maker", "Solo open-source project", "lo.cafe"],
          ["File shelf", "Yes: AirDrop, Quick Look, auto-expiry, 1 GB / 100-item cap", "Yes: file tray with AirDrop"],
          ["Now playing", "Spotify and Apple Music, seekable", "Yes"],
          ["Calendar", "Next meeting with one-click Join", "Yes"],
          ["Widgets", "Built-in tabs (Home, Shelf, Stats, Agents, Notes, Prompter)", "Yes"],
          ["Clipboard history", "Last 30 copies, pinning", "—"],
          ["Notes, to-dos, reminders", "Yes", "—"],
          ["Timers & Pomodoro", "Yes", "—"],
          ["Teleprompter", "Under the camera, voice pacing", "—"],
          ["Hide from screen shares", "Recording mode", "—"],
          ["Claude Code / Codex", "Live status, answer permission prompts, usage meters", "—"],
          ["Voice", "Hold ⌃⌥, own OpenAI key", "—"],
          ["Macs without a notch", "Yes, draws its own island", "Yes"],
          ["Updates", "Automatic (Sparkle)", "Included with license"],
        ]}
      />
      <p className="text-[14px] text-fg/70">
        Checked: Dec 1, 2026. Source: <a href={NN}>lo.cafe/notchnook</a> and Majoor&apos;s <Link href="/features">feature list</Link>. &ldquo;—&rdquo;
        means NotchNook&apos;s own page doesn&apos;t list it.
      </p>

      <h2>Where NotchNook is better</h2>
      <ul>
        <li>
          <strong>Maturity and polish.</strong> NotchNook has been around longer, has a company behind it and has been reviewed widely. Majoor is
          newer and built by one person.
        </li>
        <li>
          <strong>Paid support.</strong> You&apos;re a customer, with a refund window and a developer whose job is the app.
        </li>
        <li>
          <strong>Install friction.</strong> Majoor is signed but not notarized yet, so the first launch needs a one-time Open Anyway in Privacy &amp; Security (see{" "}
          <Link href="/docs/install">install</Link>).
        </li>
      </ul>

      <h2>Where Majoor is better</h2>
      <ul>
        <li>
          <strong>Price.</strong> Free, with no trial, account or subscription. The only optional cost is voice, which uses your own OpenAI key
          (roughly $0.05–$0.15 a day at light use).
        </li>
        <li>
          <strong>Open source.</strong> The whole app is on GitHub under MIT. You can read it, build it in Xcode or change it.
        </li>
        <li>
          <strong>A bounded file shelf.</strong> Majoor&apos;s <Link href="/features/file-shelf">file shelf</Link> references files where they
          already are, copies only temporary ones, caps copies at 1 GB and 100 items, and clears items after a day by default (1 hour, 1 week or
          never are options).
        </li>
        <li>
          <strong>Coding agents.</strong> The <Link href="/features/agent-alerts">Agents tab</Link> shows every Claude Code and Codex session as
          working, needs you or done. Claude Code permission prompts drop out of the notch, and you can allow or deny them there.
        </li>
        <li>
          <strong>Creator tools.</strong> An <Link href="/features/teleprompter">under-camera teleprompter</Link> and a recording mode that hides
          the notch from Zoom, OBS and screen shares.
        </li>
        <li>
          <strong>Voice.</strong> <Link href="/features/voice">Hold ⌃⌥</Link> and ask: open an app, start a timer, add a note, skip a song.
        </li>
      </ul>

      <h2>Choose NotchNook if…</h2>
      <p>
        you want a proven, supported product, you mostly need music and a file tray, and $25 is fine. It&apos;s a good app and a safe pick.
      </p>

      <h2>Choose Majoor if…</h2>
      <p>
        you&apos;d rather not pay, you like open source, or you want more than music and files in the notch: a teleprompter, timers, notes,
        clipboard history, live system stats, voice, or a way to keep an eye on Claude Code and Codex while you work in another window.
      </p>

      <h2>Questions</h2>
      <h3>Is Majoor a free NotchNook alternative?</h3>
      <p>
        Yes. Majoor is free and open source under the MIT license, and it covers NotchNook&apos;s core: now playing, a file shelf with AirDrop and
        your calendar. It doesn&apos;t try to copy NotchNook&apos;s widgets one for one.
      </p>
      <h3>Does Majoor have a file shelf like NotchNook?</h3>
      <p>
        Yes, since v1.6.0. Drop files, folders, images, links or text on the notch, then drag them out again, AirDrop them or open them in Quick
        Look.
      </p>
      <h3>Can I run both?</h3>
      <p>
        Technically yes, but both want the same hover area at the top of the screen, so they&apos;ll fight over it. Quit one while you try the
        other.
      </p>
      <h3>Does Majoor work on a Mac without a notch?</h3>
      <p>
        Yes. Release builds are universal (Apple Silicon and Intel) and need macOS 14 or later. Without a notch, Majoor draws its own island at
        the top of the screen.
      </p>

      <Callout>
        NotchNook is a product of lo.cafe and is named here only to compare. Majoor isn&apos;t affiliated with it. Prices and features are from
        NotchNook&apos;s own page on Dec 1, 2026; check there for current details. See all apps on the <Link href="/compare">comparison page</Link>.
      </Callout>
    </SubPage>
  );
}
