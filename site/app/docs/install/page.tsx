import Link from "next/link";
import { Callout, SubPage, Table } from "../../components";
import { AUTHOR, SITE_URL, pageMetadata } from "../../site";

export const metadata = pageMetadata({
  title: "Install Majoor on your Mac: Setup & Permissions",
  description:
    "How to install Majoor on macOS 14+: download the DMG, open it the first time, grant Microphone and Accessibility, add an OpenAI key for voice, and update.",
  path: "/docs/install",
});

const schema = [
  {
    "@type": "TechArticle",
    "@id": `${SITE_URL}/docs/install#article`,
    headline: "Install Majoor on your Mac",
    description: "Download, first launch, permissions, OpenAI key, updates, troubleshooting and uninstall for Majoor on macOS 14+.",
    url: `${SITE_URL}/docs/install`,
    author: { "@type": "Person", name: AUTHOR.name, url: AUTHOR.url },
    datePublished: "2026-12-01",
    dateModified: "2026-12-02",
    inLanguage: "en",
    about: { "@id": `${SITE_URL}/#software` },
  },
];

export default function InstallPage() {
  return (
    <SubPage
      trail={[["/docs/install", "Install"]]}
      eyebrow="docs"
      title="Install Majoor on your Mac"
      lead="Download the DMG, drag Majoor into Applications, open it once with right-click → Open, and let onboarding ask for Microphone and Accessibility. It takes about a minute on macOS 14 or later."
      updated="Dec 2, 2026"
      schema={schema}
    >
      <h2 id="requirements">Requirements</h2>
      <ul>
        <li>macOS 14 Sonoma or later.</li>
        <li>Apple Silicon or Intel. Release builds are universal.</li>
        <li>A notch is optional. On Macs without one, Majoor draws its own island at the top of the screen.</li>
        <li>An OpenAI API key, only if you want push-to-talk voice. Everything else works without one.</li>
      </ul>

      <h2 id="download">1. Download and install</h2>
      <ol>
        <li>Click <strong>Download for Mac</strong> on this page. You get <code>Majoor-vX.Y.Z.dmg</code> from GitHub Releases. A <code>.zip</code> is there too.</li>
        <li>Open the DMG and drag <strong>Majoor</strong> into <strong>Applications</strong>.</li>
        <li>Eject the DMG. You can delete it afterwards.</li>
      </ol>

      <h2 id="first-open">2. Open it the first time</h2>
      <p>
        Majoor is code-signed but not notarized by Apple yet, so macOS warns you on the first launch. You confirm once and it opens normally
        after that.
      </p>
      <ol>
        <li>In Applications, <strong>right-click</strong> Majoor and choose <strong>Open</strong>.</li>
        <li>Click <strong>Open</strong> in the dialog.</li>
      </ol>
      <p>
        If macOS says the app &ldquo;can&apos;t be opened&rdquo;, go to <strong>System Settings → Privacy &amp; Security</strong>, scroll down
        and click <strong>Open Anyway</strong>. All of the source is on GitHub if you&apos;d rather read it or build it yourself in Xcode.
      </p>

      <h2 id="permissions">3. Grant permissions</h2>
      <p>Onboarding asks for the first two. The others are asked only when you first use the feature that needs them.</p>
      <Table
        head={["Permission", "Why Majoor needs it", "When it's asked"]}
        rows={[
          ["Microphone", "Records your voice while you hold ⌃⌥.", "Onboarding"],
          ["Accessibility", "Detects the ⌃⌥ hotkey with a system event tap. Without it the hotkey silently does nothing.", "Onboarding"],
          ["Automation (Spotify, Music)", "Reads the current song and sends play, pause and skip.", "First time you use music controls"],
          ["Calendar", "Shows your next meeting with a Join button.", "First time you use Next meeting"],
          ["Bluetooth", "AirPods and headphone connect alerts.", "Only if you turn those alerts on"],
          ["Downloads folder", "Download-finished alerts.", "Only if you turn those alerts on"],
        ]}
      />
      <Callout>
        Reinstalled or updated by hand and the hotkey stopped working? macOS ties Accessibility to the app&apos;s signature. Open{" "}
        <strong>System Settings → Privacy &amp; Security → Accessibility</strong>, remove Majoor, add it again and switch it on.
      </Callout>

      <h2 id="openai-key">4. Add an OpenAI key (voice only)</h2>
      <p>
        <Link href="/features/voice">Push-to-talk voice</Link> uses your own OpenAI key. You pay OpenAI directly, roughly $0.05–$0.15 a day
        at light use. Onboarding has a field for it. To set it by hand:
      </p>
      <pre>
        <code>{`mkdir -p ~/.majoor
cat > ~/.majoor/config.json <<'EOF'
{ "openai_api_key": "sk-..." }
EOF
chmod 600 ~/.majoor/config.json`}</code>
      </pre>
      <p>
        Then hold <kbd>⌃ Control</kbd> + <kbd>⌥ Option</kbd>, speak, and release. What is sent to OpenAI, and what never leaves your Mac, is on
        the <Link href="/privacy">privacy page</Link>.
      </p>

      <h2 id="launch-at-login">5. Launch at Login</h2>
      <p>
        Majoor has no Dock or menu-bar icon. Everything lives in the notch. Hover the notch to open it, then use the buttons at the bottom of the{" "}
        <strong>Home</strong> tab: <strong>Launch at Login</strong> starts Majoor with your Mac, and <strong>Quit</strong> closes it.
      </p>

      <h2 id="updates">Updates</h2>
      <p>
        Majoor updates itself with Sparkle. It checks once a day, downloads a new version quietly and verifies its signature. When it&apos;s
        ready, an <strong>Update now</strong> button appears in the Home tab. If you ignore it, the update installs the next time Majoor quits.
        Click the version label at the bottom left of Home to check right away. What changed in each version is in the{" "}
        <Link href="/changelog">changelog</Link>.
      </p>

      <h2 id="no-notch">Macs without a notch</h2>
      <p>
        Intel Macs, older MacBooks and external displays have no notch. Majoor draws a black island at the top center of the screen, as tall
        as the menu bar, and it works the same way. The island follows the display your pointer is on.
      </p>

      <h2 id="troubleshooting">Troubleshooting</h2>
      <h3>Holding ⌃⌥ does nothing</h3>
      <p>Accessibility isn&apos;t granted, or it was granted to an older copy. Re-grant it as described above, then quit and reopen Majoor.</p>
      <h3>The hotkey works but voice says something went wrong</h3>
      <p>
        Check that <code>~/.majoor/config.json</code> holds a valid key, or that <code>OPENAI_API_KEY</code> is set. Also check your OpenAI
        account has billing set up. Voice needs a key and an internet connection to transcribe; without them Majoor says it couldn&apos;t hear you and goes back to idle.
      </p>
      <h3>&ldquo;Majoor can&apos;t be opened&rdquo;</h3>
      <p>Use right-click → Open, or <strong>Open Anyway</strong> in System Settings → Privacy &amp; Security.</p>
      <h3>No song shows in Now playing</h3>
      <p>Allow Automation for Spotify or Music in System Settings → Privacy &amp; Security → Automation.</p>

      <h2 id="uninstall">Uninstall</h2>
      <ol>
        <li>Open the notch and click <strong>Quit</strong> in the Home tab.</li>
        <li>Drag Majoor from Applications to the Trash.</li>
        <li>
          Optional: delete your data with <code>rm -rf ~/.majoor ~/Library/Application\ Support/Majoor</code> (notes, memory,
          shelf copies, settings). If you connected Claude Code or Codex, click Disconnect in the Agents tab first. See{" "}
          <Link href="/docs/claude-code-setup">Claude Code &amp; Codex setup</Link>.
        </li>
      </ol>
    </SubPage>
  );
}
