import Image from "next/image";
import Link from "next/link";
import { Callout, SubPage, Table } from "../../components";
import { SITE_URL, pageMetadata } from "../../site";

const PATH = "/features/teleprompter";

export const metadata = pageMetadata({
  title: "Free Notch Teleprompter for Mac (Under the Camera)",
  description:
    "Scroll your script right under the MacBook camera so your eyes stay on the lens. Voice pacing, stage directions, and a recording mode hidden from Zoom and OBS.",
  path: PATH,
});

export default function TeleprompterPage() {
  return (
    <SubPage
      trail={[["/features", "Features"], [PATH, "Teleprompter"]]}
      eyebrow="for creators and presenters"
      title="A teleprompter right under your camera."
      lead={
        <>
          Majoor scrolls any note in the MacBook notch, a few millimetres from the camera, so you can read your script while looking at the
          lens. Voice pacing scrolls only while you talk, and recording mode hides the notch from screen shares.
        </>
      }
      updated="Dec 2, 2026"
      schema={[
        {
          "@type": "WebPage",
          "@id": `${SITE_URL}${PATH}#webpage`,
          url: `${SITE_URL}${PATH}`,
          name: "Free notch teleprompter for Mac",
          about: { "@id": `${SITE_URL}/#software` },
          primaryImageOfPage: `${SITE_URL}/screens/prompter.png`,
          dateModified: "2026-12-02",
        },
      ]}
    >
      <figure className="not-prose my-4">
        <div className="overflow-hidden rounded-[28px] bg-surface p-3 sm:p-4">
          <Image
            src="/screens/prompter.png"
            alt="Majoor's Prompter tab: a list of scripts with speed, text size, font and voice pacing controls, plus the Record button for recording mode"
            width={1320}
            height={1000}
            sizes="(min-width: 896px) 864px, 100vw"
            priority
            className="h-auto w-full rounded-[18px]"
          />
        </div>
        <figcaption className="mt-3 px-2 text-[14.5px] text-fg/75">The Prompter tab: pick a script, set speed, size and font, then press play.</figcaption>
      </figure>

      <h2>Why put a teleprompter under the camera?</h2>
      <p>
        On a video call or a recording, reading from a window in the middle of the screen makes your eyes drift down and away. On a MacBook the
        camera sits inside the notch. Text that scrolls in the notch is as close to the lens as text can get, so you read and keep eye contact
        at the same time. No glass rig, no second monitor, no phone app.
      </p>

      <h2>How do I use the notch teleprompter?</h2>
      <p>Write the script as a note, press play, and read it as it scrolls under the camera:</p>
      <ol>
        <li>Write your script as a note in the Notes tab, or paste it in.</li>
        <li>
          Press <strong>▶</strong> on the note, or open the <strong>Prompter</strong> tab and pick it.
        </li>
        <li>A 3-2-1 countdown starts, then the text scrolls under the camera.</li>
        <li>Adjust speed, size and font while it runs. Jump back or restart from the keyboard.</li>
      </ol>
      <p>
        You can also start it by voice: hold <kbd>⌃</kbd> <kbd>⌥</kbd> and say &ldquo;start the prompter with my demo script&rdquo;. See{" "}
        <Link href="/features/voice">push-to-talk voice</Link>.
      </p>

      <h2>Features</h2>
      <Table
        head={["Feature", "What it does"]}
        rows={[
          ["3-2-1 countdown", "Gives you a moment to settle before the text moves."],
          ["Voice pacing", "Scrolls only while you're talking and pauses when you stop. Uses an on-device mic level check; no audio leaves your Mac."],
          ["Stage directions", "Text in [brackets] shows in orange italics, so cues like [smile] or [show the demo] stand out."],
          ["Speed, size, font", "Change them live while the script runs."],
          ["Keyboard shortcuts", "Pause, jump back and restart without touching the mouse."],
          ["Music controls", "The strip keeps play and pause within reach if music is part of your setup."],
        ]}
      />

      <h2>Can Majoor hide from screen shares and recordings?</h2>
      <p>
        Yes. Recording mode gets Majoor out of your shot. It doesn&apos;t record anything itself; you keep using QuickTime, OBS, Loom, Zoom or
        whatever you like. Turn it on from the <strong>Record</strong> button in the Prompter tab and Majoor:
      </p>
      <ul>
        <li>hides the notch from screen sharing and screen recordings, so viewers don&apos;t see your script,</li>
        <li>puts a take timer on the closed notch, with <strong>↺</strong> to start a new take and rewind the script,</li>
        <li>shows voice replies on the notch instead of speaking them, so nothing ends up on your audio track,</li>
        <li>silences notch alerts and hides your <Link href="/features/file-shelf">file shelf</Link>.</li>
      </ul>
      <figure className="not-prose my-6">
        <Image
          src="/screens/recording.png"
          alt="Majoor's notch header with recording mode on: a Take 1 timer and a new-take button"
          width={1320}
          height={64}
          sizes="(min-width: 896px) 864px, 100vw"
          className="h-auto w-full rounded-xl"
        />
      </figure>
      <Callout>
        Hiding works with apps that respect macOS&apos;s window sharing setting, which includes Zoom, OBS, QuickTime and the built-in screenshot
        tools. The notch is still visible to you on your own screen.
      </Callout>

      <h2>Who it&apos;s for</h2>
      <ul>
        <li>YouTubers and course creators recording talking-head videos on a MacBook</li>
        <li>Anyone giving a talk or demo over Zoom, Meet or Teams who wants notes without looking away</li>
        <li>Job interviews and sales calls where you want key points in view</li>
        <li>Podcasters reading ad copy or intros</li>
      </ul>

      <h2>Questions</h2>
      <h3>Is the teleprompter free?</h3>
      <p>
        Yes. It&apos;s part of Majoor, which is free and MIT licensed, with no account. It needs no API key. Several notch teleprompters are
        paid apps that only do this one thing; Majoor&apos;s comes with the rest of the notch.
      </p>
      <h3>Does it work on an external monitor or a Mac without a notch?</h3>
      <p>
        Majoor follows the display your pointer is on. On a screen without a notch it draws its own island at the top, so the prompter sits at
        the top centre, close to where most webcams are mounted.
      </p>
      <h3>Is my voice sent anywhere when voice pacing is on?</h3>
      <p>
        No. Voice pacing only measures how loud the mic is, on your Mac. See <Link href="/privacy">privacy</Link>.
      </p>
    </SubPage>
  );
}
