import Link from "next/link";
import { Callout, SubPage, Table } from "../../components";
import { AUTHOR, SITE_URL, pageMetadata } from "../../site";

export const metadata = pageMetadata({
  title: "Set Up Claude Code & Codex Hooks: Majoor Setup Guide",
  description:
    "Connect Claude Code and Codex to Majoor: exactly which hooks it writes, how to answer permission prompts from the notch, the usage meter, and how to undo it.",
  path: "/docs/claude-code-setup",
});

const schema = [
  {
    "@type": "TechArticle",
    "@id": `${SITE_URL}/docs/claude-code-setup#article`,
    headline: "Claude Code & Codex setup",
    description: "What Majoor writes to ~/.claude/settings.json and ~/.codex/hooks.json, answering from the notch, the usage meter, and disconnecting.",
    url: `${SITE_URL}/docs/claude-code-setup`,
    author: { "@type": "Person", name: AUTHOR.name, url: AUTHOR.url },
    datePublished: "2026-12-01",
    dateModified: "2026-12-01",
    inLanguage: "en",
    about: { "@id": `${SITE_URL}/#software` },
  },
];

export default function ClaudeCodeSetupPage() {
  return (
    <SubPage
      trail={[["/docs/claude-code-setup", "Claude Code & Codex setup"]]}
      eyebrow="docs"
      title="Set up the Claude Code & Codex hooks"
      lead="Open the notch's Agents tab and click Connect next to Claude Code or Codex. Majoor adds a few hooks to your agent's settings, keeps a backup, and shows every session's status in the notch. Disconnect removes only what it added."
      updated="Dec 1, 2026"
      schema={schema}
    >
      <p>
        This page is the technical detail. For what the feature does day to day, see{" "}
        <Link href="/features/agent-alerts">Claude Code &amp; Codex alerts</Link>.
      </p>

      <h2 id="connect">Connect</h2>
      <ol>
        <li>Hover the notch and open the <strong>Agents</strong> tab.</li>
        <li>Click the <strong>Claude Code</strong> chip, the <strong>Codex</strong> chip, or both.</li>
        <li>Start a new agent session. It shows up in the tab, grouped by project.</li>
      </ol>
      <p>Sessions that were already running before you connected don&apos;t load the new hooks. Restart them to see them.</p>

      <h2 id="what-is-written">Exactly what Majoor writes</h2>
      <p>
        Before changing a file, Majoor saves a copy next to it as <code>&lt;file&gt;.majoor-backup</code>. It always merges with your own
        hooks. Nothing you added is removed or reordered.
      </p>
      <Table
        head={["File", "Hook events added"]}
        rows={[
          [
            <code key="c">~/.claude/settings.json</code>,
            "SessionStart, UserPromptSubmit, PreToolUse (AskUserQuestion only), PermissionRequest, PostToolUse, Notification, Stop, SessionEnd",
          ],
          [
            <code key="x">~/.codex/hooks.json</code>,
            "SessionStart, UserPromptSubmit, PermissionRequest, PostToolUse, Stop, SessionEnd (Codex has no Notification hook)",
          ],
        ]}
      />
      <p>Every hook runs one small script:</p>
      <pre>
        <code>{`~/.majoor/bin/agent-hook <claude|codex> <event>`}</code>
      </pre>
      <p>
        The script sends one line of JSON to a local Unix socket, <code>~/.majoor/agent.sock</code>. The socket is owner-only (
        <code>0600</code>) and Majoor checks the connecting user. Nothing goes over the network. If Majoor isn&apos;t running, there&apos;s no
        socket, and the script exits 0 at once with no output, so your agent never slows down or fails because of it.
      </p>
      <p>
        Majoor never touches Codex&apos;s <code>notify</code> key. When Majoor updates, it upgrades its own hooks and script in place.
      </p>

      <h2 id="answer-from-notch">Answer permission prompts from the notch</h2>
      <p>
        This is on by default for Claude Code, with a switch in the Agents tab. When Claude asks to run a tool, the request drops down under
        the notch. You can:
      </p>
      <ul>
        <li><strong>Allow</strong> once.</li>
        <li><strong>Always allow</strong>, which adds Claude&apos;s own suggested rule (for Bash, the exact command) for this session.</li>
        <li><strong>Deny</strong>, optionally with a typed reason that Claude reads.</li>
        <li>Answer an <code>AskUserQuestion</code>: pick the options or type your own answer.</li>
      </ul>
      <p>
        <kbd>Return</kbd> allows and <kbd>Esc</kbd> denies, but only after you click into the notch panel. The panel never takes focus by
        itself, so a Return you meant for another app can&apos;t approve anything.
      </p>
      <Callout>
        Claude&apos;s own dialog in the terminal or the Claude app still shows at the same time, and answering there works as usual. Majoor
        then clears the card from the notch within about a tenth of a second.
      </Callout>
      <p>
        Unattended runs, like <code>claude -p</code> and SDK scripts, wait only 30 seconds for an answer from the notch, with a countdown on
        the card. Nobody else can answer them, and a script shouldn&apos;t stall for an hour.
      </p>

      <h2 id="usage-meter">Usage meter (opt-in)</h2>
      <p>The Agents tab can show your 5-hour and weekly limits.</p>
      <ul>
        <li>
          <strong>Claude Code</strong>: turning the meter on sets <code>statusLine</code> in <code>~/.claude/settings.json</code> to the Majoor
          script. It forwards the status data to Majoor and still runs your own status line command, which Majoor saves first. Limits appear on
          Pro and Max plans after the first reply. Turning it off, or disconnecting, restores your original status line.
        </li>
        <li>
          <strong>Codex</strong>: Majoor reads the latest rate-limit line from the newest session file in <code>~/.codex/sessions/</code>.
          Nothing is written.
        </li>
      </ul>
      <p>Majoor never reads Keychain tokens and never calls private endpoints for this.</p>

      <h2 id="disconnect">Disconnect</h2>
      <p>
        Click the chip again in the Agents tab. Majoor removes only the hook commands that point to <code>~/.majoor/bin/agent-hook</code> and
        restores your status line if the meter was on. Your own hooks stay as they were. The <code>.majoor-backup</code> file is still there if
        you want to compare.
      </p>

      <h2 id="faq">Common questions</h2>
      <h3>Does this send my code anywhere?</h3>
      <p>
        No. Hook data goes from the script to Majoor over the local socket and stays on your Mac. See <Link href="/privacy">privacy</Link>.
      </p>
      <h3>Does it work with the Claude desktop app?</h3>
      <p>
        Yes. Sessions from the terminal and from the Claude app both appear. Clicking a Claude app session opens it directly.
      </p>
      <h3>Will it show alerts while I&apos;m looking at the session?</h3>
      <p>
        No. If the app the session runs in is in front, Majoor skips the badge, sound and drop-down. The request is still answerable in the tab.
      </p>
    </SubPage>
  );
}
