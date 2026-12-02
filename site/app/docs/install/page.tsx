import Image from "next/image";
import Link from "next/link";
import { Callout, SubPage, Table } from "../../components";
import { AUTHOR, SITE_URL, pageMetadata } from "../../site";

export const metadata = pageMetadata({
  title: "Install Majoor on Mac: First Launch & Open Anyway Steps",
  description:
    "How to install Majoor on macOS 14+: download the DMG, get past “Majoor” Not Opened with Open Anyway, grant Microphone and Accessibility, and add an OpenAI key.",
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
    image: `${SITE_URL}/install/1-drag-to-applications.png`,
    about: { "@id": `${SITE_URL}/#software` },
  },
];

export default function InstallPage() {
  return (
    <SubPage
      trail={[["/docs/install", "Install"]]}
      eyebrow="docs"
      title="Install Majoor on your Mac"
      lead="Download the DMG, drag Majoor into Applications, allow it once in System Settings → Privacy & Security, and let onboarding ask for Microphone and Accessibility. It takes about two minutes on macOS 14 or later. No API key needed to start."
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
        <li>Click <strong>Download for Mac</strong> (top right, or at the bottom of this page). You get <code>Majoor-vX.Y.Z.dmg</code> from GitHub Releases.</li>
        <li>Open the DMG from your Downloads folder and drag <strong>Majoor</strong> onto <strong>Applications</strong>.</li>
        <li>Eject the DMG. You can delete it afterwards.</li>
      </ol>
      <Shot src="/install/1-drag-to-applications.png" width={1280} height={856} max={640} alt="The Majoor disk image window: drag the Majoor icon onto the Applications folder" />

      <h2 id="first-open">2. Open it the first time: &ldquo;Majoor&rdquo; Not Opened (one-time step)</h2>
      <p>
        If macOS says <strong>&ldquo;Majoor&rdquo; Not Opened</strong>, that Apple could not verify it is free of malware, or (on older
        versions) that it can&apos;t be opened because it&apos;s from an unidentified developer, that&apos;s expected: Majoor is free and open
        source but isn&apos;t notarized by Apple yet, so macOS blocks the very first launch. You allow it once with <strong>Open Anyway</strong>{" "}
        in Privacy &amp; Security, and it opens normally after that, including every automatic update.
      </p>
      <ol>
        <li>
          Open <strong>Majoor</strong> from Applications. macOS shows <strong>&ldquo;Majoor&rdquo; Not Opened</strong>. Click{" "}
          <strong>Done</strong>, not Move to Trash.
          <Shot src="/install/2-not-opened-click-done.png" width={580} height={596} max={290} alt="macOS dialog: “Majoor” Not Opened, with the Done button circled" />
        </li>
        <li>
          Open <strong>System Settings → Privacy &amp; Security</strong> and scroll down to <strong>Security</strong>. Next to{" "}
          &ldquo;Majoor was blocked to protect your Mac&rdquo;, click <strong>Open Anyway</strong>.
          <Shot src="/install/3-privacy-security-open-anyway.png" width={1010} height={650} max={505} alt="System Settings, Privacy & Security: “Majoor” was blocked to protect your Mac, with the Open Anyway button circled" />
        </li>
        <li>
          macOS asks once more. Click <strong>Open Anyway</strong>, then confirm with your password or Touch ID.
          <Shot src="/install/4-confirm-open-anyway.png" width={580} height={760} max={290} alt="macOS dialog: Open “Majoor”?, with the Open Anyway button circled" />
        </li>
      </ol>
      <Callout>
        <strong>Careful:</strong> in the last dialog the blue, highlighted button is <strong>Move to Trash</strong>. Click the grey{" "}
        <strong>Open Anyway</strong> button. The Open Anyway button in Settings only shows up for about an hour after you tried to open the app,
        so if you don&apos;t see it, open Majoor again and go back to Settings.
      </Callout>
      <p>
        Prefer Terminal? This does the same thing in one line:{" "}
        <code>xattr -dr com.apple.quarantine /Applications/Majoor.app</code>, then open Majoor normally. Right-click → Open no longer skips this
        check on macOS 15 and later. All of the source is on{" "}
        <a href="https://github.com/Vivek-Chaudhari30/majoor" target="_blank" rel="noopener noreferrer">GitHub</a> if you&apos;d rather read
        it or build it yourself in Xcode.
      </p>
      <p>
        Majoor has no Dock icon. Once it&apos;s open, the onboarding window appears and the notch at the top of your screen comes alive.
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

      <h2 id="openai-key">4. Add an OpenAI key (optional, voice only)</h2>
      <p>
        You don&apos;t need a key to use Majoor. The file shelf, timer, notes, now playing, alerts, teleprompter and agent status all work
        without one. On the key step of onboarding, click <strong>Skip, no voice for now</strong> and add a key any time later.
      </p>
      <p>
        <Link href="/features/voice">Push-to-talk voice</Link> uses your own OpenAI key. You pay OpenAI directly, roughly $0.05–$0.15 a day
        at light use. Onboarding has a field for it, and you can add or change it later in the notch under Assistant → Settings → Replies.
        Majoor keeps the key in your Mac&apos;s login Keychain. To set it by hand instead, write it to a file; Majoor moves it into the
        Keychain and deletes the file the next time it starts:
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
        Open Assistant → Settings in the notch and check that the OpenAI key row says it&apos;s in the Keychain (click Change to paste a new
        one), or that <code>OPENAI_API_KEY</code> is set. Also check your OpenAI
        account has billing set up. Voice needs a key and an internet connection to transcribe; without them Majoor says it couldn&apos;t hear you and goes back to idle.
      </p>
      <h3>&ldquo;Majoor can&apos;t be opened&rdquo;</h3>
      <p>
        That&apos;s the one-time Gatekeeper check. Follow <a href="#first-open">step 2</a>: click Done, then <strong>Open Anyway</strong> in
        System Settings → Privacy &amp; Security.
      </p>
      <h3>No song shows in Now playing</h3>
      <p>Allow Automation for Spotify or Music in System Settings → Privacy &amp; Security → Automation.</p>

      <h2 id="uninstall">Uninstall</h2>
      <ol>
        <li>Open the notch and click <strong>Quit</strong> in the Home tab.</li>
        <li>Drag Majoor from Applications to the Trash.</li>
        <li>
          Optional: delete your data with <code>rm -rf ~/.majoor ~/Library/Application\ Support/Majoor</code> (notes, memory,
          shelf copies, settings). To remove your OpenAI key too, open Keychain Access and delete <em>Majoor OpenAI API key</em>. If you connected Claude Code or Codex, click Disconnect in the Agents tab first. See{" "}
          <Link href="/docs/claude-code-setup">Claude Code &amp; Codex setup</Link>.
        </li>
      </ol>
    </SubPage>
  );
}

function Shot({ src, width, height, max, alt }: { src: string; width: number; height: number; max: number; alt: string }) {
  return (
    <figure className="not-prose my-5">
      <Image
        src={src}
        alt={alt}
        width={width}
        height={height}
        sizes={`(min-width: ${max + 64}px) ${max}px, calc(100vw - 32px)`}
        style={{ maxWidth: max }}
        className={max > 300 ? "h-auto w-full rounded-xl border border-fg/10 shadow-[0_12px_30px_-18px_rgba(0,0,0,0.45)]" : "h-auto w-full"}
      />
    </figure>
  );
}
