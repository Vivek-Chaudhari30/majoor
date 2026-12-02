import Link from "next/link";
import { Callout, SubPage, Table, faqLd } from "../../components";
import { AgentMockup } from "../../mockups";
import { SITE_URL, pageMetadata } from "../../site";

const PATH = "/features/agent-alerts";

export const metadata = pageMetadata({
  title: "Claude Code & Codex Notifications in Your Mac Notch",
  description:
    "See when Claude Code or Codex is working, done or needs you, right in the MacBook notch. Approve permission prompts and watch usage limits. Free.",
  path: PATH,
});

const FAQ: [string, string][] = [
  [
    "Does it slow Claude Code down?",
    "No. Status hooks send one short message and return. Measured on a Debug build, an answer from the notch reaches Claude in about 6 ms, and a hook with no Majoor running exits straight away."
  ],
  [
    "Can I keep answering prompts in the terminal?",
    "Yes. Claude's own dialog shows as usual. If you answer there, the notch card clears within about a tenth of a second. You can also turn notch answering off in the Agents tab and keep only the status view."
  ],
  [
    "Does it work with the Claude desktop app?",
    "Yes. Sessions from the Claude app, the terminal and editors all show up, and a Claude app session opens straight to its conversation."
  ],
  [
    "Is it free?",
    "Yes. Majoor is free and MIT licensed. Agent alerts need no API key. Only the optional voice assistant uses your own OpenAI key."
  ]
];

export default function AgentAlertsPage() {
  return (
    <SubPage
      trail={[["/features", "Features"], [PATH, "Agent alerts"]]}
      eyebrow="for people who code with agents"
      title="Claude Code and Codex, live in your notch."
      lead={
        <>
          Majoor shows every Claude Code and Codex session in the MacBook notch: <strong>working</strong>, <strong>needs you</strong> or{" "}
          <strong>done</strong>. When Claude Code asks for permission, you can allow or deny it from the notch without switching windows.
        </>
      }
      updated="Dec 2, 2026"
      schema={[
        faqLd(PATH, FAQ),
        {
          "@type": "WebPage",
          "@id": `${SITE_URL}${PATH}#webpage`,
          url: `${SITE_URL}${PATH}`,
          name: "Claude Code & Codex notifications in your Mac notch",
          about: { "@id": `${SITE_URL}/#software` },
          dateModified: "2026-12-02",
        },
      ]}
    >
      <div className="not-prose my-4">
        <AgentMockup />
      </div>
      <p>
        Setup is one click in the notch&apos;s Agents tab. The <Link href="/docs/claude-code-setup">setup guide</Link> lists exactly which
        hooks Majoor adds to Claude Code and Codex, and how to remove them.
      </p>

      <h2>Why not just use terminal notifications?</h2>
      <p>
        Terminal bells and system notifications are easy to miss and pile up in Notification Center, while the notch is always in view. Coding agents work in the background. You start a task in Claude Code or Codex, switch to something else, and come back ten minutes
        later to find it stopped on a permission prompt after thirty seconds. Or it finished long ago and you didn&apos;t notice.
      </p>
      <p>
        The notch is always in view and always empty. Majoor puts agent status there, so a glance tells you whether anything needs you.
      </p>

      <h2>What does Majoor show for Claude Code and Codex sessions?</h2>
      <p>
        A live status for every Claude Code and Codex session on your Mac: working, needs you, has a question, done or idle. The collapsed
        notch shows a badge when a session needs you or finishes, and the <strong>Agents</strong> tab lists every session, grouped by project.
        Each status has a fixed colour that never changes with the theme:
      </p>
      <Table
        head={["Status", "Colour", "Meaning"]}
        rows={[
          ["Working", "Blue", "The agent is running a task."],
          ["Needs you", "Amber", "A permission request is waiting. Allow or deny it from the card."],
          ["Has a question", "Amber", "Claude Code asked you something (AskUserQuestion). Pick an option or type an answer."],
          ["Done", "Green", "The turn finished. The card shows the first line of the agent's last reply."],
          ["Idle", "Grey", "Nothing happening. Done turns into Idle once you switch to that app."],
        ]}
      />
      <p>
        When the notch is closed, the right side shows small <strong>Needs you</strong> and <strong>Done</strong> badges. A new request
        bounces the badge and can play a sound. The oldest open request also drops down under the notch as a small banner with Allow and Deny
        buttons. The Home tab has an Agents card too, with requests first.
      </p>

      <h2>Can I approve Claude Code permission prompts from the notch?</h2>
      <p>
        Yes. It&apos;s on by default for Claude Code. When Claude asks to run a command, edit a file or use a tool, the request shows up in the notch
        about as fast as Claude&apos;s own dialog. You can:
      </p>
      <ul>
        <li>
          <strong>Allow</strong> it once (<kbd>Return</kbd> once you&apos;ve clicked into the panel).
        </li>
        <li>
          <strong>Always allow</strong> it for the session, using Claude&apos;s own suggested rule when there is one.
        </li>
        <li>
          <strong>Deny</strong> it (<kbd>Esc</kbd>), optionally with a typed reason that Claude reads.
        </li>
        <li>
          <strong>Answer a question</strong>: pick one or more of Claude&apos;s options, or type your own answer.
        </li>
      </ul>
      <p>
        Your terminal or the Claude app keeps working in parallel. Answer wherever is closer and the other one clears itself. The notch never
        takes keyboard focus on its own, so a <kbd>Return</kbd> you meant for another app can&apos;t approve anything.
      </p>
      <Callout>
        Unattended runs such as <code>claude -p</code> or SDK scripts only wait 30 seconds for an answer from the notch, with a countdown on
        the card, so a script never stalls for an hour because nobody was looking.
      </Callout>

      <h2>Can I see Claude Code and Codex usage limits?</h2>
      <p>
        Yes, for both. Turn on the usage meter and the Agents tab shows how much of your <strong>5-hour</strong> and <strong>weekly</strong> limits you&apos;ve
        used, with the reset time:
      </p>
      <ul>
        <li>
          <strong>Codex</strong>: read from the rate-limit lines Codex writes to its own session logs in <code>~/.codex/sessions</code>.
        </li>
        <li>
          <strong>Claude Code</strong> (Pro and Max plans): read from Claude Code&apos;s status line data after the first reply. Your own status
          line command keeps running.
        </li>
      </ul>
      <p>Majoor never reads Keychain tokens and never calls private endpoints to get these numbers.</p>

      <h2>Does it nag me when I&apos;m already in the terminal?</h2>
      <p>
        No. If the app the agent runs in (Terminal, iTerm, VS Code, the Claude app) is in front when a request or a Done arrives, Majoor skips the
        badge, the sound and the drop-down. The request is still answerable in the Agents tab. Clicking a session opens the app it runs in,
        and Claude desktop sessions open directly to that conversation.
      </p>

      <h2>How does the notch know what the agent is doing?</h2>
      <p>
        Clicking <strong>Connect</strong> in the Agents tab adds small hooks to <code>~/.claude/settings.json</code> and{" "}
        <code>~/.codex/hooks.json</code>. They merge with any hooks you already have, and Majoor saves a backup of each file first. Each hook
        sends one line of JSON to a local Unix socket that only your user can open. Nothing goes over the network. If Majoor isn&apos;t running,
        the hook exits at once and your agent carries on as normal. <strong>Disconnect</strong> removes only Majoor&apos;s lines.
      </p>
      <p>
        The full list of what gets written, and how to undo it, is in the <Link href="/docs/claude-code-setup">Claude Code and Codex setup guide</Link>.
      </p>

      <h2>Compared with single-purpose agent notifiers</h2>
      <p>
        There are small apps that only show Claude Code status in the notch. Majoor does that as one part of a full notch app, covers Codex
        as well, answers permission prompts and questions, and shows usage limits. Everything else, like the{" "}
        <Link href="/features/file-shelf">file shelf</Link>, timers, music and the <Link href="/features/teleprompter">teleprompter</Link>,
        comes in the same free download. See <Link href="/compare">how Majoor compares with other notch apps</Link>.
      </p>

      <h2>Questions</h2>
      <h3>Does it slow Claude Code down?</h3>
      <p>
        No. Status hooks send one short message and return. Measured on a Debug build, an answer from the notch reaches Claude in about 6 ms,
        and a hook with no Majoor running exits straight away.
      </p>
      <h3>Can I keep answering prompts in the terminal?</h3>
      <p>
        Yes. Claude&apos;s own dialog shows as usual. If you answer there, the notch card clears within about a tenth of a second. You can also
        turn notch answering off in the Agents tab and keep only the status view.
      </p>
      <h3>Does it work with the Claude desktop app?</h3>
      <p>Yes. Sessions from the Claude app, the terminal and editors all show up, and a Claude app session opens straight to its conversation.</p>
      <h3>Is it free?</h3>
      <p>
        Yes. Majoor is free and MIT licensed. Agent alerts need no API key. Only the optional <Link href="/features/voice">voice assistant</Link>{" "}
        uses your own OpenAI key.
      </p>
    </SubPage>
  );
}
