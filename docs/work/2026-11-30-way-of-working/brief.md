# Brief: Krowi_ExtendedVendorUI's layer of the way of working
Asked by Krowi (maintainer). Source: idea (session of 2026-11-30, "make the process in this repo more autonomous").
Status: done (2026-12-02; signed by Krowi 2026-12-02, merged in #145, `d985c8d`)

Builds on the global `ai-native-sdlc` skill (`claude-global`) and the kit's `krowi:process-issue` as merged in `Krowi_ClaudeKit` #33 (`5a7a934`, 2026-12-02).

This brief holds only this repo's layer. The global skill and the kit apply as they stand; where they already say something (the gate mapping, the plan gate per class, small work, self-merge, the look gate, game clients one at a time, `krowi:release`, the guard), this brief does not repeat it. The layer goes in a short `docs/sdlc-playbook.md`, the pattern Krowi chose for every repo on 2026-11-30 (relayed by CG-NWOW): a "Builds on:" line, `## Project adaptation` with the fixed items, `## Stricter rules`. Lifecycle facts move into it from `CLAUDE.md`, not copied; `CLAUDE.md` keeps the rest. Two lines are lifecycle facts the release preflight (`Check-ReleaseReady.ps1`) reads only from `CLAUDE.md`: the `.claude\release-gate.ps1` name and `--stability stable`. They stay there, and the playbook points to them, until a later kit brief makes the tools read the playbook (claude-global D3-B, deferred by the kit brief's LEAN scope). `Gate log: enrolled` leaves `CLAUDE.md`: under the kit brief new work keeps no gate log.

## What you want and why

You sign once and the agent carries the work to done, coming back only at the moments under *Needs you*. Follow-ups come back on their date instead of when you happen to remember them.

Why, for this repo: every session starts by hand, nothing runs on a schedule (no Task Scheduler entry, no CI), and the follow-ups after a release (errors, player reports) are noticed only when you look.

## This repo's layer

`docs/sdlc-playbook.md`, in the global template's shape. The kit's *Adaptation* now has every section, so an item says "as `krowi:process-issue`" and adds only this repo's facts:

- **Builds on:** `krowi:process-issue`; adds only, never loosens.
- **Project adaptation:**
  - Integration branch and remote: as `krowi:process-issue`; the repo also takes outside pull requests.
  - Work folder and follow-ups: as `krowi:process-issue`.
  - Areas of concern: as `krowi:process-issue`, plus the taint-sensitive areas (moved from `CLAUDE.md`), the 5 clients of the one TOC, and the addons that hook the vendor window (skins, Krowi_Vendorer, Transmog Loot Helper).
  - Feedback loop: as `krowi:process-issue`, plus `/kevutest` (`.claude/tools/Run-GameTests.ps1`) on the clients the change touches.
  - Checks before a merge: as `krowi:process-issue`, plus `krowi:taint-reviewer` where the diff touches a taint-sensitive area.
  - Releases, test target and production: as `krowi:process-issue`, plus `.claude/release-gate.ps1` (a passing `/kevutest` on all 5 clients since the last shipped change); its name and `--stability stable` stay in `CLAUDE.md`, where the preflight reads them.
  - Standing permissions: `gh` writes except merging run without asking (D2-A, 2026-12-02): view, comment, close, label, a PR against this repo; a reporter's issue gets a comment only from the closing routine or when Krowi asks; comments and reviews on an outside contributor's pull request still ask.
  - Rules nothing enforces: as `krowi:process-issue`, plus the taint review before a self-merge (an instruction), no CVar in `/kevutest` (no check reads the test code), and outside pull requests checked only when a session looks (no CI).
  - Instruction file, skills, backlog: as `krowi:process-issue`, plus `.claude/tools/` and `CLAUDE.md` *Known debt* with its `docs/work/2026-10-29-*` drafts.
- **Stricter rules:** `/kevutest` never sets a CVar (an instruction; the rule's text stays in the path rule `.claude/rules/testing.md`).

## Done when

1. **`docs/sdlc-playbook.md` holds this repo's layer** as listed above, and the lifecycle facts it took over are gone from `CLAUDE.md` (no copies); the two release-preflight lines stay in `CLAUDE.md` and `Gate log: enrolled` is gone. Shown by: the merged pull request, and the release preflight still finding the gate and printing `Upload stability: stable (from CLAUDE.md)`.
2. **The 24.7 work carries a follow-up:** `docs/work/138-139-move-resize/plan.md` gets `Check after: <24.7 release + 14 days> | Done when: no new Lua error from WindowMover or ResizeGrip, no player report of it | evidence: Read-GameErrors.ps1, Get-ProjectFeedback.ps1`. Shown by: the line in the merged pull request. *After the merge:* the kit's SessionStart hook lists it once its date has passed (follow-up).
3. **The `.claude/settings.json` rewrite is settled (D4).** Shown by: the same pull request, or its revert.

## Decisions

| # | Question | Recommend | Alternative | Answer |
|---|---|---|---|---|
| D2 | `gh` writes without asking | **A.** Krowi_AchievementFilter's rule (its `CLAUDE.md`): every `gh` call except merging runs without asking (view, comment, close, label, create a PR against this repo); a reporter's issue gets a comment only from the closing routine (once the fix is on `main`: closed as completed, one line naming the commit and the version it ships in) or when Krowi asks. Plus: comments and reviews on an outside contributor's pull request still ask. | B. Krowi_AchievementFilter's rule exactly. C. Keep asking for every `gh` write. | **A** (Krowi, 2026-12-02: "D2A") |
| D3 | The unattended runs: a daily `krowi:status` job, later the release test pass on 5 clients | A brief of their own, after the next kit brief has built the unattended profile (`KROWI_UNATTENDED`, per-job allow files, the guard failing closed, a deploy marker); the status job first, the test pass after 2 clean weeks of it | Keep the daily job in this brief and let this brief wait for the next kit brief | **Separate brief** (Krowi, 2026-11-30: "D3 separate") |
| D4 | The uncommitted rewrite of `.claude/settings.json` in the main checkout (re-indented, plus a `Read-GameTests.ps1` allow rule) | Commit it with item 1: the allow rule is used, and the format is Claude Code's settings writer | Drop it and add the rule again later | **Commit it with item 1** (Krowi, 2026-11-30: "D4 recommended") |

D1 (the plan gate) is the kit brief's K2. D5 (self-merge) is answered and recorded in `gates.md`; the kit brief's K3 carries it out.

## Rollout

1. One pull request: `docs/sdlc-playbook.md`, `CLAUDE.md`, the follow-up line, D4. Merging it asks you (harness class).

## Undo

Revert the pull request. Nothing reaches players.

## Areas of concern

- **Data leaving the machine:** only the pull request on the public repo: `docs/sdlc-playbook.md`, `CLAUDE.md`, a work folder line, `.claude/settings.json` (an allow rule for a repo tool; no secrets, no paths beyond the repo's own).
- **Money, live devices, anything irreversible:** none; no game client starts, the merge reverts.
- **Taint, clients, saved variables, localization, other addons:** none; no addon file changes.

### Rules nothing enforces

Only those this work relies on; the repo's lasting ones go into the playbook (above).

| Rule | Why nothing enforces it |
|---|---|
| Lifecycle facts are moved out of `CLAUDE.md`, not copied | No check compares the two files; the pull request's diff shows it. |

## Needs you

1. Your signature (D2, D3 and D4 are answered).
2. Your OK on `plan.md` before the build (harness work, the kit's stricter rule).
3. The merge of the pull request (harness class: the guard asks at `gh pr merge`).

Your signature covers: this worktree, its branch, commits, pushing the branch and opening the pull request.

## Out of scope

- addon code, and the test-gating handoff (headless tests, the Bulk Purchase loop risk), a code track of its own;
- the unattended runs (D3);
- the global skill and the kit;
- CI;
- releasing 24.7.