# Fact corrections (verified 2026-12-01)

These come from the lo.cafe/notchnook snapshot (`raw/ext/nn.html`, fetched 2026-12-01), the README, and `lipo` on `dist/Majoor-v1.6.0.zip`. Items marked TO CONFIRM need one more check before they're published.

## 1. NotchNook facts (High)

What NotchNook's own page says now:

| Fact | Site says | NotchNook page says |
|---|---|---|
| Editions | one app | **Pro** (rebuilt, Liquid Glass, AI agents) and **Classic** (the original) |
| Price | $25 lifetime or ~$3/month | Pro **$19 lifetime** (marked as the Black Friday half price, until Nov 30) or **$3/month**; Classic **$15 lifetime** or **$2/month** |
| Trial | 48 hours | 48 hours (Pro); "Try free" (Classic) |
| macOS | 14 or later / "—" | **macOS 14.6 or later** |
| Chips | not mentioned | Pro: **Apple silicon only**. Classic: Apple silicon **and Intel** |
| Claude Code / Codex | "—" | Pro: **"Approve Claude Code and Codex from the notch, without switching windows."** |
| Clipboard history | "—" | **Clipboard History** (Files section) |
| Calendar | Yes | "join buttons for Meet, Zoom, Teams and Webex" |

TO CONFIRM: the full Pro price after Black Friday. The snapshot only shows $19 as half price, which implies about $38, but the page doesn't state that.

Places to change:

- `site/app/compare/page.tsx:39`: the price cell. Suggested: `"From $15 lifetime (Classic) or $19+ (Pro); monthly plans; free trial"`.
- `site/app/compare/page.tsx:76`: the NotchNook paragraph. Mention Pro and Classic, the price, and that Pro approves Claude Code and Codex.
- `site/app/compare/page.tsx:100`: **remove "the only one here"**. Suggested: *"You run Claude Code or Codex: Majoor or NotchNook Pro both let you answer permission prompts from the notch. Majoor is free, shows every session as working / needs you / done, and adds usage meters."* Check NotchNook Pro's session list and usage meters before you claim Majoor is the only one with them.
- In the `/compare` table, set NotchNook to "Yes" for Claude Code / Codex (Pro) and Clipboard history, and change macOS to "14.6 or later".
- `site/app/compare/notchnook/page.tsx:24, 40, 107`: update the price, and drop "$25 is fine" from line 107.
- In the `/compare/notchnook` table, change Claude Code / Codex to "Yes (Pro: approve from the notch)" and Clipboard history to "Yes". Add a macOS row (14+ vs 14.6+) and an Intel row (Majoor: universal; NotchNook: Classic only).
- In "Where Majoor is better", move "Coding agents" from a unique advantage to a difference. Majoor's version is free and open source, covers Codex usage meters, and its Agents tab lists every session.
- `site/app/page.tsx:455`: the FAQ answer "NotchNook is a paid app ($25 lifetime…)". Update the price.
- Keep "Checked: Dec 1, 2026" only after making these changes. A date next to stale facts reads as careless.

## 2. First-launch instructions (Medium)

The README is correct. On macOS 15 Sequoia and later, right-click → Open no longer gets past Gatekeeper for apps that aren't notarized. Use **System Settings → Privacy & Security → Open Anyway**. Right-click → Open only works on macOS 14.

Places to change:

- `site/app/page.tsx:262`: `["Open once", "Open Majoor, then System Settings → Privacy & Security → Open Anyway. It's signed but not notarized yet."]`
- `site/app/page.tsx:451`: lead with Open Anyway, and add "(on macOS 14, right-click → Open also works)".
- `site/app/docs/install/page.tsx:32, 57, 129`: the same change.
- `site/app/compare/page.tsx:70`, `site/app/compare/notchnook/page.tsx:73`, `site/app/compare/boring-notch/page.tsx:45`: the same change.

## 3. Alcove (High, from cluster CL-4)

The `/compare` table is almost entirely "—" for Alcove. Verify its features and price on its own site and fill them in, or drop the column. A blank column next to filled-in ones looks like you're hiding something.

## 4. Voice cost (Medium)

"$0.05–$0.15 a day" appears in `page.tsx:246`, `features/voice/page.tsx:86`, `compare/notchnook/page.tsx:82`, `compare/boring-notch/page.tsx:129` and `docs/install/page.tsx:85`. TO CONFIRM: back it with one sentence of maths, such as requests per day × OpenAI's per-minute and per-token prices, with the date you checked them.

## 5. Intel (Low)

The release binary is universal: `lipo -archs` on the v1.6.0 build prints `x86_64 arm64`. The claim is accurate. If you can, add "tested on Intel" after testing on one Intel Mac, or keep the FAQ wording "mainly tested on Apple Silicon".
