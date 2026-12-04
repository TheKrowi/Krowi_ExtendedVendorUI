# Plan: Krowi_ExtendedVendorUI's layer of the way of working
Brief: [brief.md](brief.md). Status: done (2026-12-02, with the brief; approved by Krowi 2026-12-02: "plan ok"; the follow-up below is checked on 2026-12-16)

## Departures from the signed brief (need your OK with this plan)

1. **The list of taint-sensitive files stays in `CLAUDE.md`.** The brief says it moves. But it is code knowledge every session needs while editing (`CLAUDE.md` always loads; the playbook loads only with `krowi:process-issue`), and the same paragraph holds the taint case law. Only the lifecycle sentence moves: "run `krowi:taint-reviewer` after changing any of them, and check the Classic branch as well as Retail". The playbook points to `CLAUDE.md` *Taint-sensitive areas* for the list.
2. **The `gh` writes permission (D2-A) is a line in `CLAUDE.md`, and the playbook points to it.** `WowAddons.md:114` says a repo's `gh` writes rule is read from its `CLAUDE.md`, "without such a line, ask first". In the playbook alone, sessions would keep asking. This is the same case as the two release-preflight lines. Told KIT-NWOW, so `WowAddons.md` can name the playbook later.
3. **The 24.7 follow-up gets a fixed date, 2026-12-16 (14 days from today).** 24.7 is not released yet (newest tag 24.6), and the SessionStart hook needs a real `YYYY-MM-DD`. If 24.7 has not been out 14 days on that date, the check records `not yet` with a new date, as the follow-up rules intend.

## Files that change

- `docs/sdlc-playbook.md` (new): the global template's shape, *Builds on* `krowi:process-issue`, the nine items as in the brief, with the three pointers above, and *Stricter rules*.
- `CLAUDE.md`, *Taint-sensitive areas*: the "Run the `krowi:taint-reviewer` agent ..." sentence leaves (into the playbook's *Checks before a merge*); the list and case law stay.
- `CLAUDE.md`, *Git and release*:
  - The `Gate log: enrolled` bullet goes.
  - In the `main` bullet, "Branch new work from `main` and open PRs against it" goes (the kit says it); the history stays.
  - The `/kevutest`-in-the-release bullet (order of preflight, deploy, `/kevutest`, preflight) moves to the playbook's *Releases*. A short line naming `.claude/release-gate.ps1` stays, because the preflight fails a release when `CLAUDE.md` names the gate and the file is gone (`Check-ReleaseReady.ps1:293-301`).
  - The `--stability stable` bullet stays as it is.
  - New bullet: the D2-A `gh` writes rule.
- `CLAUDE.md`, *Testing in game*: unchanged (how to run the tools); the playbook's *Feedback loop* points to it.
- `docs/work/138-139-move-resize/plan.md`: a `## Follow-ups` section with one follow-up dated 2026-12-16: 24.7 released at least 14 days, no new Lua error from WindowMover or ResizeGrip, no player report of it (evidence: `Read-GameErrors.ps1`, `Get-ProjectFeedback.ps1`).
- `.claude/settings.json`: the main checkout's rewrite (D4): keys reordered, 2-space indent, plus two allow rules for `.claude\tools\Read-GameTests.ps1` (bare and with arguments). Compared with `diff -w` on 2026-12-02: nothing else differs.

## Order of work

1. Write `docs/sdlc-playbook.md`.
2. Edit `CLAUDE.md` (the moves above), then read both files side by side to check that no lifecycle fact is in both.
3. Add the follow-up to `docs/work/138-139-move-resize/plan.md`.
4. Copy the main checkout's `.claude/settings.json` into this worktree (D4).
5. Run the proof below; commit by explicit path, one commit per step; push the branch; open the PR.
6. `/code-review` on the diff; fix or list the findings in the PR.
7. Merge comes back to you (the guard asks at `gh pr merge`, harness).
8. After the merge, in the main checkout: check that its uncommitted `.claude/settings.json` matches `main`'s apart from the final newline the review removed (`git diff -w`, nothing else), restore it, `git pull --ff-only`. Then remove this worktree from a later session.

## Risks

- **A release-tool line lost in the move:** the proof runs the preflight's two `CLAUDE.md` checks.
- **Writing `.claude/settings.json` with allow rules may be refused** (the classifier treats a session adding allow rules as self-modification). If so, I stop and you apply the file through `/permissions`, or copy it yourself; the rest of the PR goes on.
- **The main checkout's uncommitted copy blocks the pull after the merge:** step 8 compares hashes first and restores only an identical file.
- **Krowi_AchievementFilter or the kit change the pattern meanwhile:** I re-read the kit's `process-issue` before step 1.

## Proof

- Done when 1:
  - `Select-String CLAUDE.md -Pattern 'release-gate\.ps1'` and `-Pattern '--stability (stable|beta|alpha)'` each find one line. Those are the preflight's own two patterns.
  - `Select-String CLAUDE.md -Pattern 'Gate log: enrolled'` finds none.
  - A side-by-side read shows no lifecycle fact in both files.
  - The plugin's hooks pass on every edit.
- Done when 2: the line is in `docs/work/138-139-move-resize/plan.md` in the exact `Check after:` format. On 2026-12-16 the SessionStart hook lists it (follow-up).
- Done when 3: `git diff main -- .claude/settings.json` shows only the reorder and the two allow rules.

## Follow-ups

Check after: 2026-12-16 | Done when 2 | the kit's SessionStart hook lists the 138-139 line in a session started on or after that date | proven 2026-12-02 (hook run against the main checkout at d985c8d with its frozen clock: KROWI_TODAY=2026-12-15 lists nothing, 2026-12-16 lists the 138-139 line)