import Link from "next/link";
import { Callout, SubPage, Table } from "../../components";
import { ShelfMockup } from "../../mockups";
import { SITE_URL, pageMetadata } from "../../site";

const PATH = "/features/file-shelf";

export const metadata = pageMetadata({
  title: "Notch File Shelf for Mac: Drop, AirDrop, Drag Out",
  description:
    "Drop files, images, links or text on the MacBook notch, then drag them out, AirDrop them or Quick Look them. Capped at 1 GB, auto-expires. Free.",
  path: PATH,
});

export default function FileShelfPage() {
  return (
    <SubPage
      trail={[["/features", "Features"], [PATH, "File shelf"]]}
      eyebrow="a parking spot for files"
      title="A file shelf in your notch."
      lead={
        <>
          Drag anything onto the MacBook notch to park it: files, folders, images, links or text. Drag it back out where you need it, AirDrop
          it, or open it in Quick Look. Items expire on their own, and the shelf never grows past 1 GB.
        </>
      }
      updated="Dec 2, 2026"
      schema={[
        {
          "@type": "WebPage",
          "@id": `${SITE_URL}${PATH}#webpage`,
          url: `${SITE_URL}${PATH}`,
          name: "Notch file shelf for Mac",
          about: { "@id": `${SITE_URL}/#software` },
          dateModified: "2026-12-02",
        },
      ]}
    >
      <div className="not-prose my-4">
        <ShelfMockup />
      </div>

      <h2>What is a notch file shelf for?</h2>
      <p>
        Moving a file between two apps often means two windows side by side, or a desktop full of things you meant to put away. A shelf is a
        middle step: drop the file on the notch, go find the place it belongs, and drag it out there. The notch is reachable from every app,
        every Space and full-screen windows, so the shelf is always one move away.
      </p>

      <h2>What can I drop on the shelf?</h2>
      <p>
        Files, folders, images, links and text, from Finder, a browser or almost any app. Start dragging and move toward the top of the screen:
        the drop zone around the notch is generous, and the shelf opens as soon as your drag gets close. In detail:
      </p>
      <ul>
        <li>Files and folders from Finder or any app</li>
        <li>Images dragged out of Safari, Preview or Photos</li>
        <li>Links from Safari or Chrome (kept as links, not as <code>.webloc</code> files)</li>
        <li>Selected text from any app (up to 100,000 characters)</li>
      </ul>

      <h2>How do I drag, AirDrop or Quick Look items?</h2>
      <p>
        Like Finder icons: click to select, drag a tile (or the whole selection) out to copy it anywhere, and use the right-click menu or the
        header bar for AirDrop, Share or Quick Look. The Shelf tab sits right after Home:
      </p>
      <Table
        head={["Action", "How"]}
        rows={[
          ["Select", "Click. ⌘-click toggles, ⇧-click extends, ⌘A selects all."],
          ["Drag out", "Drag the selection into any app. It sends real files and URLs, so Finder, Mail, Slack and browsers all accept it."],
          ["Quick Look", "Press Space, or right-click → Quick Look."],
          ["AirDrop", "One click from the header or the right-click menu. Text goes as a .txt file. “AirDrop all” sends everything."],
          ["Share", "The standard macOS share sheet: Messages, Mail, Notes and more."],
          ["Copy / Reveal", "⌘C copies. Reveal in Finder shows where the original lives."],
          ["Remove", "Press ⌫, or Clear to empty the shelf."],
        ]}
      />
      <p>
        Dragging out always copies. A file you parked from a folder is never moved out of that folder by accident. The notch stays open while
        you drag out or while Quick Look is up.
      </p>

      <h2>How much disk space does the shelf use?</h2>
      <p>
        Very little: copies are capped at <strong>1 GB</strong>, the shelf holds at most <strong>100 items</strong>, and items expire after{" "}
        <strong>1 day</strong> by default. Some notch shelves copy every file you drop and keep it forever, which quietly eats disk space.
        Majoor&apos;s shelf is built to stay small:
      </p>
      <ul>
        <li>
          <strong>No copy when it isn&apos;t needed.</strong> Files already somewhere stable on disk are referenced, not copied, and the
          reference follows renames.
        </li>
        <li>
          <strong>Copies only for temporary files</strong>, such as screenshots in a temp folder, images dragged from a browser, or files that
          an app hands over only during the drag.
        </li>
        <li>
          <strong>1 GB hard cap</strong> on copied files. The oldest copies go first, and a single file bigger than the cap is refused.
        </li>
        <li>
          <strong>100 items at most.</strong>
        </li>
        <li>
          <strong>Expiry</strong>: 1 hour, 1 day (default), 1 week or never, from the clock menu in the Shelf tab.
        </li>
      </ul>
      <p>
        On launch Majoor drops expired items and items whose originals were deleted, and cleans up any leftover copies and thumbnails. There is
        no background polling: one timer fires when the next item is due.
      </p>

      <Callout>
        <strong>Recording mode hides the shelf.</strong> When you share your screen or record with Majoor&apos;s{" "}
        <Link href="/features/teleprompter">recording mode</Link> on, the shelf contents are hidden until you choose &ldquo;Show anyway&rdquo;.
      </Callout>

      <h2>When the notch is closed</h2>
      <p>
        While the shelf has items, the closed notch shows a small tray icon with a count on the right side, so you know something is waiting.
      </p>

      <h2>Questions</h2>
      <h3>Where are shelf files stored?</h3>
      <p>
        Copies live in <code>~/Library/Application Support/Majoor/Shelf/</code> and thumbnails in <code>~/Library/Caches/Majoor/Shelf/</code>.
        Nothing on the shelf is uploaded anywhere. See <Link href="/privacy">privacy</Link>.
      </p>
      <h3>Does it work on Macs without a notch?</h3>
      <p>
        Yes. On Macs without a notch, Majoor draws its own island at the top of the screen and the shelf works the same way. See the{" "}
        <Link href="/docs/install">install guide</Link>.
      </p>
      <h3>How is it different from NotchNook&apos;s shelf?</h3>
      <p>
        Both let you drop files on the notch and AirDrop them. Majoor is free and open source, caps its storage, and comes with agent alerts,
        a teleprompter and voice. NotchNook is paid and more mature. Details in <Link href="/compare/notchnook">Majoor vs NotchNook</Link>.
      </p>
    </SubPage>
  );
}
