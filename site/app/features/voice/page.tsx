import Link from "next/link";
import { Callout, SubPage, Table } from "../../components";
import { SITE_URL, pageMetadata } from "../../site";

const PATH = "/features/voice";

export const metadata = pageMetadata({
  title: "Push-to-Talk Voice Assistant & Dictation for Mac",
  description:
    "Hold a shortcut (Control+Option by default), speak, release: Majoor opens apps, sets timers, answers questions or dictates into any app. Your own OpenAI key.",
  path: PATH,
});

const EXAMPLES: [string, string][] = [
  ["Open gmail.com in Safari", "Opens Gmail in Safari, not your default browser"],
  ["Focus for 50 minutes", "Starts a Pomodoro focus timer in the notch"],
  ["Remind me tomorrow at 9 to send the report", "Adds a to-do with a reminder at 9 AM"],
  ["Keep my Mac awake for 2 hours", "Turns on Keep Awake with a 2-hour limit"],
  ["Skip this song", "Next track in Spotify or Apple Music"],
  ["Join my call", "Opens the Zoom, Meet or Teams link of your next meeting"],
  ["Is Claude done?", "Reads out the status of your coding agents"],
  ["Start the prompter with my demo script", "Plays that note in the teleprompter"],
  ["Turn the volume down to 30 percent", "Sets volume, brightness, Wi-Fi or dark mode"],
  ["Quit Slack", "Quits, hides or switches apps; takes screenshots"],
  ["Run my Morning shortcut", "Runs an Apple Shortcut and reads out its result"],
  ["Find my resume PDF", "Spotlight search, then opens, reveals or shelves the file"],
  ["My name is Vivek", "Remembers it across restarts"],
];

export default function VoicePage() {
  return (
    <SubPage
      trail={[["/features", "Features"], [PATH, "Voice"]]}
      eyebrow="hold. talk. done."
      title="A push-to-talk voice assistant for your Mac."
      lead={
        <>
          Hold <kbd>⌃ Control</kbd> + <kbd>⌥ Option</kbd> (the default shortcut; you can change it), say what you want, and let go. Majoor opens apps and websites, runs the notch for
          you, answers short questions and remembers things you tell it. No wake word and no always-on microphone.
        </>
      }
      updated="Dec 5, 2026"
      schema={[
        {
          "@type": "WebPage",
          "@id": `${SITE_URL}${PATH}#webpage`,
          url: `${SITE_URL}${PATH}`,
          name: "Push-to-talk voice assistant for Mac",
          about: { "@id": `${SITE_URL}/#software` },
          dateModified: "2026-12-05",
        },
      ]}
    >
      <h2>How does push-to-talk voice work?</h2>
      <p>
        You hold a shortcut, speak and let go. OpenAI transcribes the recording, <code>gpt-4o-mini</code> picks an action or writes a short
        answer, Majoor does it and speaks a one-line reply. Step by step:
      </p>
      <ol>
        <li>
          Hold <kbd>⌃</kbd> <kbd>⌥</kbd>. The notch shows a live waveform while it listens.
        </li>
        <li>Speak, then release the keys.</li>
        <li>
          Your audio is transcribed by OpenAI&apos;s <code>gpt-4o-mini-transcribe</code>, and <code>gpt-4o-mini</code> picks the right action or
          writes a short answer.
        </li>
        <li>
          Majoor does it, and says a one-line reply in a natural voice (<code>gpt-4o-mini-tts</code>). A new <kbd>⌃</kbd> <kbd>⌥</kbd> press
          cuts the reply off.
        </li>
      </ol>
      <p>
        The microphone is only on while you hold the keys. Nothing listens in the background, so there is no wake word to trigger by
        accident.
      </p>

      <h2>Can I dictate into any text field?</h2>
      <p>
        Yes. Add <kbd>⇧ Shift</kbd> to the shortcut (<kbd>⌃</kbd> <kbd>⌥</kbd> <kbd>⇧</kbd> by default) and Majoor types what you say into the
        text field you&apos;re in, in any app. Dictation skips the model: your audio is transcribed and the words are pasted at the cursor, so
        nothing is opened or run. The notch shows &ldquo;Dictating…&rdquo; while you speak and the Voice list logs where the text went.
      </p>
      <p>
        You can press Shift at any point while you hold the shortcut. Dictation never types into password fields, and your clipboard is put
        back after the paste. It isn&apos;t available when your push-to-talk shortcut already uses Shift.
      </p>

      <h2>Things you can say</h2>
      <Table head={["You say", "Majoor does"]} rows={EXAMPLES.map(([s, d]) => [`“${s}”`, d])} />
      <p>
        Voice drives Majoor&apos;s own features too, so the notch updates as if you had clicked: timers and Pomodoro, Keep Awake, to-dos and
        notes, music, your next meeting, the clipboard (&ldquo;what did I just copy?&rdquo;), the{" "}
        <Link href="/features/teleprompter">teleprompter</Link> and your <Link href="/features/agent-alerts">coding agents</Link>.
      </p>
      <p>
        Risky commands ask first. Emptying the Trash or putting the Mac to sleep only happens after you say &ldquo;yes&rdquo;. Clipboard reads
        skip pinned clips and anything that looks like a password or API key.
      </p>

      <h2>How much does the voice assistant cost?</h2>
      <p>
        Voice uses your own OpenAI API key, so you pay OpenAI directly. At light personal use (around 30 requests a day) that is roughly{" "}
        <strong>$0.05–$0.15 a day</strong>. Short replies you hear often are cached on your Mac, so repeats play instantly and cost nothing.
      </p>
      <p>
        Everything else in Majoor, including music, the shelf, notes, timers, stats, agent alerts and the teleprompter, works without a key.
        Add a key during onboarding or later; the <Link href="/docs/install">install guide</Link> shows both ways.
      </p>

      <h2>What does Majoor send to OpenAI?</h2>
      <p>
        Only your voice requests, and only to OpenAI with your own key: the audio of each request, its transcript with recent turns, and the
        reply text. Nothing else in Majoor leaves your Mac. In detail:
      </p>
      <ul>
        <li>the recorded audio of the request (to transcribe it),</li>
        <li>the transcript and recent conversation turns (to decide what to do),</li>
        <li>the reply text (to speak it).</li>
      </ul>
      <p>
        OpenAI&apos;s API doesn&apos;t train on API data by default. Things you ask Majoor to remember are stored in{" "}
        <code>~/.majoor/memory.json</code>, readable only by your user. Full details are on the <Link href="/privacy">privacy page</Link>.
      </p>
      <Callout>
        No internet, no key, or an OpenAI error while speaking? Replies fall back to the best voice installed on your Mac (Premium or Enhanced).
        Transcription itself needs OpenAI, so with no key or no connection Majoor tells you it couldn&apos;t hear you and goes back to idle.
      </Callout>

      <h2>Pick a voice</h2>
      <p>
        The Assistant tab has a voice picker with 13 OpenAI voices (Marin and Cedar first) plus your Mac&apos;s own voice for offline use.
        Choosing one plays a short sample.
      </p>

      <h2>Questions</h2>
      <h3>Why Control + Option?</h3>
      <p>
        It&apos;s a modifier-only shortcut that almost no app uses, and you can hold it with one hand. Majoor needs Accessibility access to see
        it. If the shortcut stops working after an update, re-grant Accessibility in System Settings.
      </p>
      <h3>Can I use a different shortcut?</h3>
      <p>
        Yes. Open the notch, go to Assistant → Settings and pick ⌃⇧, ⌥⌘, ⌃⌘, Right ⌥, Right ⌘ or fn, or press Record… and hold any
        modifier-only chord. Test shortcut lights up while you hold it, without sending anything.
      </p>
      <h3>Can I see what I asked before?</h3>
      <p>
        Yes. Every request is logged locally in the Assistant tab (Voice): what you said, what Majoor did and what it replied. The log lives in{" "}
        <code>~/.majoor/voice-history.json</code>.
      </p>
      <h3>Is this like Siri?</h3>
      <p>
        It&apos;s narrower and faster for desk work: push-to-talk, tuned for opening things and running the notch, with a short spoken answer.
        It doesn&apos;t read your screen, email or messages.
      </p>
    </SubPage>
  );
}
