# SXO findings (loop 6)
SXO Gap Score: 83/100 (loop5: 81). No new WebSearch; SERP reused from loop5. Raw/source read only; rankings, AIO, off-site unverified.

## Mismatch
Homepage, /compare/*, /features, /features/agent-alerts: ALIGNED (unchanged). /docs/install: ALIGNED (tutorial/doc; "install majoor mac" intent is docs + download, no competing type).

## Dimensions (site-level)
Page type 14, Depth 14 (+1 install guide), UX 14 (+1 FAQ/safety/guide), Schema 14, Media 10 (+1 four install screenshots with descriptive alt; still 0 video), Authority 8, Freshness 10 = 84 rounded to 83 (video + off-site still open).

## /docs/install score: 80/100
Type 14, Depth 14, UX 12, Schema 10 (TechArticle only; no HowTo/BreadcrumbList verified in page file), Media 13, Authority 9, Freshness 8 (dateModified 2026-12-02; no version stamp).
Strengths: requirements first, 4 annotated screenshots, "click Done not Move to Trash" callout, one-hour Open Anyway expiry, Terminal xattr alternative, GitHub source link, Keychain note, uninstall, troubleshooting anchor to #first-open.
Gaps: (1) Step 1 says "Click Download for Mac on this page" but the only button is the DownloadBlock at the page bottom; put a download button + version/size under the lead. (2) No HowTo JSON-LD for the 3-step install/first-open (add with the 4 images). (3) No FAQ for "is it safe/why not notarized" on this page (home has it). (4) Four screenshots are Sequoia/Tahoe-specific; no OS-version note for macOS 14 users.

## Personas (R/C/T/A, 25 each)
- First-time Mac user (install): Relevance 22, Clarity 19 (jargon: Gatekeeper, xattr, Accessibility; screenshots help), Trust 17, Action 18 = 76. Fix: top-of-page Download button; a "what you'll see" summary of the 3 dialogs; keep Terminal path collapsed as optional.
- Cautious "is this safe?": R 21, C 20, T 18 (open source, signed, Keychain, privacy link; but "not notarized" + Terminal quarantine removal reads as a red flag, no checksum/VirusTotal, no explicit "what Accessibility can/can't do"), A 17 = 76. Fix: short "Why macOS warns you" paragraph before the steps (not notarized = no paid Apple fee yet, signed by team, source on GitHub), SHA-256 on the release, plain-language Accessibility/Microphone statement, link /privacy at step 2.
- Existing personas (loop5 set) unchanged except Claude Code user and Mac power user +1 Trust from FAQ.

## Homepage Download -> install guide path: WEAK-MEDIUM
- Hero and final-CTA button link straight to the DMG asset (GitHub). Microcopy under hero lists version/OS/MIT but nothing about the one-time block or the guide. A first-time user downloads, double-clicks, hits "Not Opened" with no context.
- Guide link ("Full install guide and troubleshooting") sits only in the mid-page "Up and running" section (~step 3 of 3 cards) and in FAQ + header "Docs" (labelled Docs, not Install) + footer. Not adjacent to either Download button.
- Recommend: add under hero buttons "First launch needs one extra click. See the 2-minute install guide" -> /docs/install#first-open; same under final CTA; rename header Docs to Install if possible; consider a post-download hint (no landing page exists). Also /compare + /features pages use DownloadBlock with no guide link; add the same line to DownloadBlock (one edit covers every SubPage).

## Recommendations status vs loop5
done: install guide, FAQ "Is it safe to install?", setup_link, internal links to /docs/install from home, features, voice, shelf, privacy, both compares.
open: compare_faq_schema, agent_alerts_faqpage, video/VideoObject (0 video), features_itemlist, offsite listings (unverifiable), agent_alerts_video_howto_schema.
new: install_howto_schema, install_top_download_button, install_safety_explainer, home_download_microcopy_guide_link, downloadblock_guide_link.

## Question signals
Question-mining fallback (live Google PAA box hidden in WebSearch); reused from loop4/5. Add install-intent: "Is Majoor safe?", "Why is Majoor not opened / blocked on Mac?", "How do I open an unnotarized Mac app?".

## Limitations
Source-level review; no new SERP; screenshot visual quality not rendered; DownloadBlock bottom placement inferred from components.tsx; rankings/AIO/off-site not verified.
