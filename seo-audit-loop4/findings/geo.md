# GEO findings (loop 4, 2026-12-02)

AI Search Readiness 80/100 (was 78); Citability 84/100 (was 80). Heuristic only.

Dimensions: citability 84, structural_readability 88, multimodal 70, authority_brand 56, technical_accessibility 93

## Crawlers
All AI search, user and training bots explicitly allowed, plus Content-Signal. Unchanged.

## llms.txt
Present, 200, well formed, 14 page links. Unchanged.

## Citability
/features 'What can you do with the MacBook notch?' lead is ~85 words, self-contained, entity named; good, trim to ~60 for ideal.

Needs tightening:
- agent-alerts / What does Majoor show for Claude Code and Codex sessions? (24w): lead is generic; add statuses (working, needs you, done, idle) and the two agents
- agent-alerts / Can I approve Claude Code permission prompts from the notch? (38w): starts 'This is on by default'; open with 'Yes.' and name Allow/Always allow/Deny
- agent-alerts / Can I see Claude Code and Codex usage limits? (23w): opens 'Turn on the usage meter'; open with 'Yes' and say opt-in, Pro/Max for Claude
- agent-alerts / How does the notch know what the agent is doing? (73w): too long, split hooks vs socket
- file-shelf / How do I drag, AirDrop or Quick Look items? (12w): lead is 'The Shelf tab sits right after Home. Tiles work like Finder icons:' (list follows, no answer); state the actions in one sentence
- file-shelf / What can I drop on the shelf? (31w): ends in a colon; name types (files, folders, images, links, text) in the sentence
- file-shelf / How much disk space does the shelf use? (24w): put the numbers first: 1 GB cap, 100 items, 1 day default expiry
- voice / How does push-to-talk voice work? (25w): leads with privacy, not the mechanism; say hold chord, speak, release, Whisper STT then gpt-4o-mini
- voice / What does Majoor send to OpenAI? (10w): ends in colon before list; fold 'audio, transcript, reply text' into the lead
- teleprompter / How do I use the notch teleprompter? (22w): lead is the voice-start tip; give the Prompter tab steps first
- teleprompter / Is my voice sent anywhere when voice pacing is on? (15w): fine, but add 'on-device' and 'no audio stored'

Still non-question H2s: When the notch is closed; Pick a voice; Things you can say; Features; Who it's for; Compared with single-purpose agent notifiers; Questions

## Search & Entity Grounding Check (WebSearch Proxy), recheck 2027-01-01
0/6 queries show Majoor; no domain cited. Same as loop 3.
| query | appeared | notable sources |
|-|-|-|
| Majoor macOS notch app | No | apps.apple.com (NotchNest, Halo, NotchThings, NotchVinyl), setapp.com/apps/macnotch, github.com/monuk7735/mew-notch, producthunt.com macnotch |
| Majoor vs NotchNook Boring Notch | No | notchly.vercel.app, alternativeto.net, macupdate.com, korben.info |
| Majoor notch app open source github my_majoor | No | github.com/monuk7735/mew-notch, github.com boring.notch forks, NotchDrop, Notchy, NotchBar, gh.r-mj.com |
| best macos notch app free open source | No | sourceforge.net, alternativeto.net, apps.apple.com, mac.softpedia.com |
| claude code notification mac notch permission prompt | No | rawsun007.github.io/claude-notch, vibeisland.app, alphasignal.ai (Coucou), dev.to |
| macOS notch file shelf AirDrop drag app | No | apps.apple.com (NotchBox, NotchDrop, NotchNest, Dropover, Folder Hub) |

## Off-site entity
GitHub repo consistent but unindexed; no LinkedIn/X/YouTube/PH/AlternativeTo/MacUpdate/Homebrew. No contradictions.

## Top changes
1. List on AlternativeTo, Product Hunt, MacUpdate, Homebrew cask (Off-Site, 2-3h) - still the biggest gap, 0/6
2. YouTube demo + Show HN / r/macapps; create X/LinkedIn and add to sameAs (Off-Site, 3-4h)
3. Rewrite the 11 weak lead answers listed in citability_detail to 40-60 words, answer-first, no trailing colons (Codebase, 1h)
4. Convert remaining statement H2s (Pick a voice, When the notch is closed, Who it's for) to questions (Codebase, 30m)
5. Add dated Updated/byline to agent-alerts, file-shelf, voice, teleprompter, compare and docs pages as on /features (Codebase, 30m)