# Plan: With ElvUI, the vendor window's item icons are black
Brief: [brief.md](brief.md). Status: in progress

## Files that change
- `Tests/Tests.lua`: `CheckGrid` also checks that each filled slot's icon shows the texture the draw set (`button.texture`); it runs on every merchant-tab step, the `opened` step (the first draw) included.
- `Plugins/ElvUI.lua`: `ElvSkinItemSlot` moves out of `OnItemSlotUpdated`: the slots that exist are skinned at `OnFirstDraw` (before `DrawPage`'s draw loop), a slot created later at `OnItemSlotCreated`; `OnItemSlotUpdated` keeps `UpdateItemSlot`.
- `_Packaging/Changelog.md`: `## 24.8`, Fixed line.

## Order of work
1. The icon check (done before the fix).
2. Reproduce: deploy the branch with the check only to Mists, Krowi ticks ElvUI on Krowi (Mirage Raceway), `/reload`, `Run-GameTests.ps1 -Client Classic -Vendor x,y` started before the vendor opens; expect the `opened` step's icon check to FAIL. The same on Retail once Krowi has installed and ticked ElvUI. Record both below.
3. The fix and the changelog line.
4. Deploy, `/reload`, the same runs: PASS. Then every client without ElvUI (Retail with CanIMogIt, Mists, Anniversary, Era, Forever).
5. `krowi:taint-reviewer` on the diff; `/code-review`.
6. Krowi's look at the Mists and Retail `opened` screenshots on an Artifact page.
7. PR `Closes #151`, merge.

## Risks
- ElvUI not initialised at `OnFirstDraw`: it skins at `PLAYER_LOGIN`, and the first draw needs an open vendor, so it always is; the Mists and Retail runs prove it.
- A slot created after the first draw (a larger grid) skinned twice or not at all: `elvSkinned` guards the double; the `grid` step makes new slots and checks them.
- The icon check flags another plugin: it would show in the no-ElvUI runs; then it is a finding, not a reason to loosen the check.

## Proof
- Reproduction (before the fix): _pending_
- After the fix: _pending_

## Follow-ups
Check after: 2027-01-04 | Done when 6 | no new black-icon report on #151 or CurseForge since 24.8, or grilor confirms on #151