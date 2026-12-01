# Content Calendar (Dec 2026 – Nov 2027)

Cadence: solo maintainer → **2 pieces / month** after launch, plus a changelog entry per release. Quality over volume. Weeks are counted from 2026-12-07.

## Phase 1 (weeks 1–4): foundation pages
| Wk | Page | Target query | Notes |
|---|---|---|---|
| 1 | `/` update: add **Agents** and **File shelf** sections (v1.6.0), fix the FAQ (shelf, transcribe/TTS) | free open source notch app mac | Title, FAQ and schema already shipped |
| 2 | `/docs/install` | install majoor / notch app permissions | Gatekeeper + Accessibility re-grant |
| 3 | `/privacy` | — (trust) | Local vs OpenAI, key storage |
| 4 | `/changelog` (back-filled from GitHub releases) | majoor changelog | Freshness signal |

## Phase 2 (weeks 5–12): wedges + bottom of funnel
| Wk | Page | Target query |
|---|---|---|
| 5 | `/features/agent-alerts` (with the Agents release) | claude code notch, claude code notification mac |
| 6 | `/docs/claude-code-setup` | claude code hooks notification setup |
| 7 | `/compare` hub | notchnook vs boring notch vs alcove |
| 8 | `/compare/notchnook` | notchnook alternative free |
| 9 | `/features/teleprompter` + `/features/file-shelf` | notch teleprompter mac · notch file shelf mac |
| 10 | `/compare/boring-notch` | boring notch alternative |
| 11 | Guide: "Get notified when Claude Code needs permission on Mac" | claude code needs permission alert |
| 12 | `/docs/codex-setup` + guide "Codex CLI notification when done" | codex cli notification |

## Phase 3 (weeks 13–24): breadth
| Month | Pieces |
|---|---|
| Mar 2027 | `/features/voice`; guide "Open apps by voice on Mac with a hold-to-talk key"; `/features/notch-alerts` if released; guide "See your Claude Code usage limit without leaving your work" |
| Apr 2027 | `/features/now-playing`; `/features/timer-notes` |
| May 2027 | `/compare/alcove`; guide "Does a notch app work on Macs without a notch?" (after testing) |
| Jun 2027 | Guide "Use a teleprompter in Zoom / Meet without the audience seeing it" (verify screen-share behaviour first); `/docs/troubleshooting` |

## Phase 4 (months 7–12): authority
| Month | Pieces |
|---|---|
| Jul 2027 | Original data: "What Claude Code sessions spend time waiting on" (anonymised, opt-in, from your own usage only) |
| Aug 2027 | Engineering post: building a notch panel in SwiftUI (`NSPanel`, non-activating) for HN / dev audience |
| Sep 2027 | Engineering post: CGEventTap for modifier-only hotkeys |
| Oct 2027 | "Best free notch apps for Mac in 2027" (honest roundup, Majoor included and disclosed) |
| Nov 2027 | Refresh all compare pages + yearly recap |

## Every piece ships with
- One real screenshot or short video from the app (Experience signal).
- Author line + date modified.
- Link to its feature page and the download.
- A "how would we know it failed" check: if a page has < 50 impressions after 8 weeks, rewrite the title/H1 toward the query GSC actually shows.
