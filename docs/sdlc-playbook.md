# Krowi_ExtendedVendorUI playbook

Builds on: `Krowi_ClaudeKit/WowPlaybook.md`. This file only adds to it or makes it stricter; everything else comes from there. Signed in `docs/work/2026-11-30-way-of-working/brief.md` (Krowi, 2026-12-02).

## Project adaptation

- **Integration branch and remote:** as `WowPlaybook.md`. The repo also takes outside pull requests (the `StefanoVe` remote is a contributor's fork).
- **Work folder:** as `WowPlaybook.md`.
- **Follow-ups:** place `docs/work/*/plan.md`; format `Check after: YYYY-MM-DD | Done when N | evidence`, the outcome appended to the line; hook `own Krowi_ClaudeKit/hooks/Show-FollowUps.ps1`.
- **Areas of concern:** as `WowPlaybook.md`, plus:
  - the taint-sensitive areas listed in `CLAUDE.md`, *Taint-sensitive areas*;
  - the 5 clients of the one TOC (Retail, Mists Classic, TBC Anniversary, WoW Forever, Classic Era), which take different branches at runtime (`CLAUDE.md`, *Clients and loading*);
  - the addons that hook the vendor window: the skin plugins, Krowi_Vendorer (`KrowiEVU_MerchantItemsContainer`, `HideAll()`), Transmog Loot Helper.
- **Feedback loop:** as `WowPlaybook.md`, plus `/kevutest` through `.claude/tools/Run-GameTests.ps1` on the clients the change touches (`CLAUDE.md`, *Testing in game*).
- **Checks before a merge:** as `WowPlaybook.md`, plus the `krowi:taint-reviewer` agent after a change to any taint-sensitive area, checking the Classic branch as well as Retail.
- **Releases, test target and production:** as `WowPlaybook.md`, plus `.claude/release-gate.ps1`. `/kevutest` is part of the release (Krowi, 2026-10-21): the gate needs every client the TOC claims to have this checkout installed and a completed `/kevutest` run of the TOC version without failed checks since the last change to a shipped file, per skin setup. The preflight's library update counts as such a change, so the order is: preflight (libraries), deploy to every client, Krowi runs `/kevutest` on each and `/reload`s, preflight again until READY, then the dry run. When a client's servers are down, the gate's `$untested` table lets the release skip it until a date, on Krowi's word (2026-10-30). Upload stability: `--stability stable`; the release preflight also reads both lines in `CLAUDE.md` and fails when they disagree.
- **Standing permissions:** `gh` writes run without asking, merging the session's own PR included (Krowi, 2026-12-02); an outside contributor's PR is merged only on Krowi's word; the rule is in `CLAUDE.md`, *Git and release*, where `WowAddons.md` reads it.
- **Rules nothing enforces:** as `WowPlaybook.md`, plus:
  - the taint review before a self-merge (an instruction, like the kit's other merge checks);
  - `/kevutest` never sets a CVar (no check reads the test code);
  - outside pull requests are checked only when a session looks at them (no CI).
- **Instruction file, skills, backlog:** as `WowPlaybook.md`, plus the repo's tools in `.claude/tools/` and `CLAUDE.md` *Known debt* with its draft work items in `docs/work/2026-10-29-*`.

## Stricter rules

| Rule | What enforces it |
|---|---|
| `/kevutest` never sets a CVar (it would run every `CVAR_UPDATE` handler tainted). The rule's text is in `.claude/rules/testing.md`. | Nothing (listed above). |