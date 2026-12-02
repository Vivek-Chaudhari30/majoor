# Security policy

## Supported versions

Only the [latest release](https://github.com/Vivek-Chaudhari30/majoor/releases/latest) gets fixes. Majoor updates itself (Sparkle), so most people are on it within a day.

## Reporting a vulnerability

Please don't open a public issue. Report it privately:

1. **Preferred:** [Report a vulnerability](https://github.com/Vivek-Chaudhari30/majoor/security/advisories/new) (Security tab → Report a vulnerability).
2. If that isn't available, use the contact links on the maintainer's [GitHub profile](https://github.com/Vivek-Chaudhari30).

Include the Majoor and macOS versions, what an attacker could do, and steps to reproduce. You'll get a reply within a few days. Once a fix ships, you're credited in the release notes unless you'd rather not be.

## What's in scope

Majoor is a non-sandboxed app with Accessibility access, so these areas matter most:

- **Coding-agent bridge:** the Unix socket `~/.majoor/agent.sock` (owner-only, peer uid checked) and the hook script `~/.majoor/bin/agent-hook`, which can answer Claude Code permission prompts. Anything that lets another user or process approve a request is serious.
- **OpenAI key:** stored in the login Keychain (service `com.majoor.app`). Anything that leaks it, or writes it to disk in plain text.
- **Text control:** reading the selection and pasting text. Majoor must never read or type into secure (password) fields.
- **Clipboard and voice history:** stored locally in `~/.majoor/` and `~/Library/Application Support/Majoor/`.
- **Updates:** the Sparkle feed and EdDSA signature check.

Out of scope: problems that need an attacker who already runs code as your user with Full Disk Access, and the first-launch Gatekeeper prompt (the app isn't notarized yet; see the README).
