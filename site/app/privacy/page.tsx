import Link from "next/link";
import { Callout, SubPage, Table } from "../components";
import { GITHUB_URL, SITE_URL, pageMetadata } from "../site";

export const metadata = pageMetadata({
  title: "Majoor Privacy Policy: What Stays on Your Mac",
  description:
    "Majoor keeps your clipboard, notes, shelf and agent data on your Mac. Only voice requests go to OpenAI, with your own key. No analytics, no account.",
  path: "/privacy",
});

const schema = [
  {
    "@type": "WebPage",
    "@id": `${SITE_URL}/privacy#webpage`,
    url: `${SITE_URL}/privacy`,
    name: "Majoor privacy",
    description: "What Majoor keeps on your Mac and what it sends to OpenAI when you use voice.",
    dateModified: "2026-12-02",
    inLanguage: "en",
    isPartOf: { "@id": `${SITE_URL}/#website` },
    about: { "@id": `${SITE_URL}/#software` },
  },
];

export default function PrivacyPage() {
  return (
    <SubPage
      trail={[["/privacy", "Privacy"]]}
      eyebrow="the short version"
      title="Privacy"
      lead="Majoor has no account, no analytics and no telemetry. Only voice requests leave your Mac: when you hold ⌃⌥, the audio, the transcript and the spoken reply go to OpenAI with your own API key. Everything else stays local."
      updated="Dec 2, 2026"
      schema={schema}
    >
      <h2 id="openai">What goes to OpenAI (voice only)</h2>
      <p>
        Nothing is sent unless you use <Link href="/features/voice">push-to-talk voice</Link> and have added your own OpenAI key. Each
        request uses three OpenAI models:
      </p>
      <Table
        head={["Step", "Model", "What is sent"]}
        rows={[
          ["Speech to text", <code key="t">gpt-4o-mini-transcribe</code>, "The audio you recorded while holding ⌃⌥. The file isn't kept on disk after the request."],
          ["Deciding what to do", <code key="m">gpt-4o-mini</code>, "The transcript and the recent conversation, plus facts you asked Majoor to remember."],
          ["Speaking the reply", <code key="s">gpt-4o-mini-tts</code>, "The text of the reply Majoor is about to say."],
        ]}
      />
      <p>
        Short replies you hear often are cached on your Mac in <code>~/Library/Caches/Majoor/tts/</code>, so repeats aren&apos;t sent again.
        With no key, no internet, or the Mac voice picked, replies are spoken by macOS on your Mac and nothing goes to OpenAI for that step.
      </p>
      <p>
        OpenAI&apos;s API policy is not to train on API data by default. Your key lives in your Mac&apos;s login Keychain, encrypted, and only Majoor can read it without
        asking you. It&apos;s never in the source code or in a plain-text file.
      </p>

      <h2 id="local">What stays on your Mac</h2>
      <ul>
        <li>
          <strong>Clipboard history.</strong> Stored locally. When you ask voice to read your clipboard, Majoor skips anything that looks like
          a key or password.
        </li>
        <li><strong>Notes, to-dos and reminders</strong> in <code>~/.majoor/</code>.</li>
        <li>
          <strong><Link href="/features/file-shelf">File shelf</Link></strong> items. Files are referenced where they are, or copied into{" "}
          <code>~/Library/Application Support/Majoor/Shelf/</code>, and expire on the schedule you pick.
        </li>
        <li><strong>Calendar</strong> events for Next meeting, read through macOS.</li>
        <li><strong>System stats</strong> (CPU, memory, GPU, network, disk, battery).</li>
        <li><strong>Teleprompter voice pacing</strong>, which runs on-device.</li>
        <li>
          <strong><Link href="/features/agent-alerts">Claude Code and Codex events</Link></strong>, sent from a hook script to Majoor over a
          local Unix socket. Nothing goes over the network.
        </li>
        <li><strong>Memory</strong> (<code>~/.majoor/memory.json</code>, owner-only) and <strong>voice history</strong> (<code>~/.majoor/voice-history.json</code>).</li>
      </ul>

      <h2 id="network">Other network requests</h2>
      <ul>
        <li>
          <strong>Update checks.</strong> Once a day Majoor downloads the update feed (<code>appcast.xml</code>) from GitHub Releases. Updates
          are signed and verified before they install.
        </li>
        <li><strong>Album artwork</strong> may be fetched by your music app, not by a Majoor server. There is no Majoor server.</li>
      </ul>

      <h2 id="website">This website</h2>
      <p>
        majoor.vercel.app is hosted on Vercel. It sets no cookies and runs no analytics. It reads the latest release from the GitHub API on the
        server, so your browser doesn&apos;t contact GitHub until you click Download. Vercel keeps standard server logs. The notch demo&apos;s
        Now Playing can play a Spotify track: Spotify&apos;s player loads only when you press play there, and from then on it&apos;s
        Spotify&apos;s player, with Spotify&apos;s own cookies and privacy policy.
      </p>

      <Callout>
        Don&apos;t take our word for it: all of the source is on <a href={GITHUB_URL}>GitHub</a> under the MIT license. Questions or concerns?
        Open an issue there. To remove everything Majoor stored, see{" "}
        <Link href="/docs/install#uninstall">uninstall</Link>.
      </Callout>
    </SubPage>
  );
}
