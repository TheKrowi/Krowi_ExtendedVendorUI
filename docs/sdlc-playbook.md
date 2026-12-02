# Krowi_ExtendedVendorUI playbook

Builds on: `krowi:process-issue` (the kit's adaptation of the global `ai-native-sdlc` skill). This file only adds to it or makes it stricter; everything else comes from there. Signed in `docs/work/2026-11-30-way-of-working/brief.md` (Krowi, 2026-12-02).

## Project adaptation

- **Integration branch and remote:** as `krowi:process-issue`. The repo also takes outside pull requests (the `StefanoVe` remote is a contributor's fork).
- **Work folder and follow-ups:** as `krowi:process-issue`.
- **Areas of concern:** as `krowi:process-issue`, plus:
  - the taint-sensitive areas listed in `CLAUDE.md`, *Taint-sensitive areas*;
  - the 5 clients of the one TOC (Retail, Mists Classic, TBC Anniversary, WoW Forever, Classic Era), which take different branches at runtime (`CLAUDE.md`, *Clients and loading*);
  - the addons that hook the vendor window: the skin plugins, Krowi_Vendorer (`KrowiEVU_MerchantItemsContainer`, `HideAll()`), Transmog Loot Helper.
- **Feedback loop:** as `krowi:process-issue`, plus `/kevutest` through `.claude/tools/Run-GameTests.ps1` on the clients the change touches (`CLAUDE.md`, *Testing in game*).
- **Checks before a merge:** as `krowi:process-issue`, plus the `krowi:taint-reviewer` agent after a change to any taint-sensitive area, checking the Classic branch as well as Retail.
- **Releases, test target and production:** as `krowi:process-issue`, plus `.claude/release-gate.ps1`. `/kevutest` is part of the release (Krowi, 2026-10-21): the gate needs every client the TOC claims to have this checkout installed and a completed `/kevutest` run of the TOC version without failed checks since the last change to a shipped file, per skin setup. The preflight's library update counts as such a change, so the order is: preflight (libraries), deploy to every client, Krowi runs `/kevutest` on each and `/reload`s, preflight again until READY, then the dry run. When a client's servers are down, the gate's `$untested` table lets the release skip it until a date, on Krowi's word: 24.2 and 24.3 went out without a WoW Forever run because its servers were offline until 2026-11-04 (Krowi's decision of 2026-10-30). The gate's name and `--stability stable` also stay in `CLAUDE.md`, where the release preflight reads them.
- **Standing permissions:** `gh` writes except merging run without asking (Krowi, 2026-12-02, D2-A of the brief above); the rule is in `CLAUDE.md`, *Git and release*, where `WowAddons.md` reads it.
- **Rules nothing enforces:** as `krowi:process-issue`, plus:
  - the taint review before a self-merge (an instruction, like the kit's other merge checks);
  - `/kevutest` never sets a CVar (no check reads the test code);
  - outside pull requests are checked only when a session looks at them (no CI).
- **Instruction file, skills, backlog:** as `krowi:process-issue`, plus the repo's tools in `.claude/tools/` and `CLAUDE.md` *Known debt* with its draft work items in `docs/work/2026-10-29-*`.

## Stricter rules

| Rule | What enforces it |
|---|---|
| `/kevutest` never sets a CVar (it would run every `CVAR_UPDATE` handler tainted). The rule's text is in `.claude/rules/testing.md`. | Nothing (listed above). |