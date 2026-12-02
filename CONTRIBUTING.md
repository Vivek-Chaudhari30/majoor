# Contributing to Majoor

Thanks for helping. Majoor is a one-person project, so bug reports with clear steps are as valuable as code.

## Reporting a bug or asking for a feature

- **Bug:** [open a bug report](https://github.com/Vivek-Chaudhari30/majoor/issues/new?template=bug_report.yml). Include your macOS version, Majoor version (bottom left of the Home tab), your Mac model, and whether it has a notch.
- **Idea:** [open a feature request](https://github.com/Vivek-Chaudhari30/majoor/issues/new?template=feature_request.yml). Say what you want to do, not only how.
- **Security problem:** don't open an issue. See [SECURITY.md](SECURITY.md).

Issues labelled [`good first issue`](https://github.com/Vivek-Chaudhari30/majoor/labels/good%20first%20issue) and [`quick win`](https://github.com/Vivek-Chaudhari30/majoor/labels/quick%20win) are small and self-contained.

## Building

You need macOS 14+, Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
brew install xcodegen
git clone https://github.com/Vivek-Chaudhari30/majoor.git
cd majoor
xcodegen
open Majoor.xcodeproj
```

Set your own team under **Signing & Capabilities**, then press ⌘R. The first run asks for Microphone and Accessibility. Re-grant Accessibility after a clean build, because the signed identity changes.

- `project.yml` is the source of truth. Never edit `Majoor.xcodeproj` by hand; run `xcodegen` again after adding, moving or removing files.
- [`CLAUDE.md`](CLAUDE.md) describes the architecture, every feature's moving parts, and the debug commands each one has.

## Testing without touching your real setup

- Run a test build under another bundle id (for example `PRODUCT_BUNDLE_IDENTIFIER=com.majoor.app.test`) so its settings stay apart.
- `MAJOOR_DIR=~/.majoor-test` points the app (and the agent hook script) at a scratch folder instead of `~/.majoor`.
- `MAJOOR_KEYCHAIN_SERVICE=<name>` (Debug builds) uses a separate Keychain item, so a test build never reads or removes your real OpenAI key.
- For the Agents tab, also set `MAJOOR_AGENT_HOME=<scratch home>` so the installer never edits your real `~/.claude` or `~/.codex`.
- Never let a test push-to-talk hold reach the voice pipeline: use **Test shortcut** or `MAJOOR_DRYRUN=1`.

## Voice tools and the eval harness

The tool schemas (`Majoor/Resources/Tools.json`) and the system prompt (`Majoor/Resources/SystemPrompt.txt`) are shared by the app and `evals/run_eval.py`.

If you add a voice tool or change how a phrase is routed, add a case to `evals/cases.json` (use `also_accept` when two routes are equally right) and run:

```bash
python3 evals/run_eval.py
```

It needs an OpenAI key (`$OPENAI_API_KEY`, `~/.majoor/config.json` or the Keychain item) and costs a few cents per run.

## Pull requests

1. Fork, then branch from `main` (`fix/…`, `feat/…`, `docs/…`).
2. Keep one change per PR, and explain what you tested on which Mac and macOS version.
3. Unhappy paths must never crash and must always return to idle (see "Failure modes" in `CLAUDE.md`).
4. Never commit an API key. `config.json` and `.env*` are gitignored; keep it that way.
5. If the change is visible, add a screenshot or a short clip.

By contributing you agree that your work is released under the [MIT License](LICENSE) and that you'll follow the [Code of Conduct](CODE_OF_CONDUCT.md).
