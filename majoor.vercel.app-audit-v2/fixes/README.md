# Fix checklist: majoor.vercel.app (audit 2026-12-01)

1. [ ] Apply `01-compare-corrections.md` §1: NotchNook facts and the "only one here" sentence.
2. [ ] Apply §2: first-launch copy (Open Anyway).
3. [ ] Verify Alcove, or drop its column (§3).
4. [ ] Add `priority` to the first visible screenshot on `/`, and add alt text to the images that have none (technical T-02 and T-05).
5. [ ] Give each Claude Code page its own target. `/features/agent-alerts` covers notifications and approvals; `/docs/claude-code-setup` covers setup. Link them to each other (cluster CL-2).
6. [ ] Add contextual links: each feature page → `/docs/install` and its matching compare page (cluster CL-1).
7. [ ] After a week of clean CSP reports, switch to an enforcing CSP and replace `'unsafe-inline'` with nonces or hashes (technical T-01).
8. [ ] On your GitHub profile, put the site in the blog field, mention Majoor in the bio, and pin the repo.
9. [ ] Submit `sitemap.xml` in Search Console and in Bing Webmaster Tools.
10. [ ] List Majoor on AlternativeTo (as an alternative to NotchNook and Boring Notch), Product Hunt and awesome-macos. Post a Show HN.

To verify after deploying:

```sh
curl -s https://majoor.vercel.app/compare | grep -c 'only one here'          # expect 0
curl -s https://majoor.vercel.app/compare/notchnook | grep -c '\$25'          # expect 0
curl -s https://majoor.vercel.app/docs/install | grep -c 'Open Anyway'        # expect >= 1
```
