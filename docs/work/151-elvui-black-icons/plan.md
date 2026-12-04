# Plan: With ElvUI, the vendor window's item icons are black
Brief: [brief.md](brief.md). Status: in progress

## Files that change
- `Tests/Tests.lua`: `CheckGrid` also checks that each filled slot's icon shows the texture the draw set (`button.texture`); it runs on every merchant-tab step, the `opened` step (the first draw) included.
- `Plugins/ElvUI.lua`: `ElvSkinItemSlot` moves out of `OnItemSlotUpdated`: the slots that exist are skinned at `OnFirstDraw` (before `DrawPage`'s draw loop), a slot created later at `OnItemSlotCreated`; `OnItemSlotUpdated` keeps `UpdateItemSlot`. `ElvSkinItemSlot` also takes ElvUI v16.04's crop step (`skins:HandleItemButtonCrop`, or the mask removed by hand with an older ElvUI on Retail).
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
- Reproduction (before the fix), Mists 5.5.4 (71089), ElvUI v16.00, commit 5b0bdb5, run of 2026-12-04 19:55:25: 216 passed, 1 failed. The `opened` step's icon check PASSED (4 slots): the window is drawn more than once while it opens, so the slots skinned after the first draw got their icons back before the check. The `grip-max` step FAILED: "icons: 22 of 31 filled slots lost their icon, slots 10-31", the slots the larger grid created and drew once; screenshot `H:\World of Warcraft\_classic_\Screenshots\WoWScrnShot_120426_195625.jpg` shows them as empty black squares with their names and prices, as in grilor's screenshot. The mechanism is proven; on Retail the first vendor after login evidently draws once (grilor's screenshot). Departure from the brief's evidence for Done when 1: the proof is the `grip-max` step (and every other step) as well as `opened`.
- Retail setup: ElvUI v16.04 (Tukui's release of 2026-12-02) installed by the session on Krowi's word ("you install it") and enabled for Krowi with `C_AddOns.EnableAddOn`; vendor Cousin Slowhands (17 items, 11x8 grid).
- Reproduction on Retail 12.1.7 (71263), before the first fix (commit 5b0bdb5): Krowi's screenshot in chat showed every icon black. The first icon check PASSED there (run 20:28:24, 199 passed): the textures were set but did not show. Second cause found: 12.1.7 masks the item button's icon (live `Blizzard_ItemButton/Shared/ItemButtonTemplate.xml:19`, `.lua:17-19`), and ElvUI's `StripTextures` empties that mask, which hides the icon for good; ElvUI v16.04 added `S:HandleItemButtonCrop(button)` to its own merchant skin (`Merchant.lua:96`) for it. Krowi's go for the extra step: "Go ahead" (2026-12-04). The check now also fails on an icon mask without a texture (commit after 754359b); with the first fix only, run 20:32:48: 180 passed, 20 failed, "icons: 17 of 17 filled slots lost their icon" on every step.
- After the fix, Mists, ElvUI v16.00, commit 754359b, run started 19:58: 217 passed, 0 failed; every step's icon check PASS, `grip-max` 31 of 31 (`H:\World of Warcraft\_classic_\Screenshots\WoWScrnShot_120426_195921.jpg`), no Lua error from this addon. The mask step does not apply there (no mask on Classic; ElvUI v16.00 has no `HandleItemButtonCrop`).
- After both fixes, Retail with ElvUI v16.04 and CanIMogIt, run 20:34:54: 199 passed, 1 failed; every step's icon check PASS (`H:\World of Warcraft\_retail_\Screenshots\WoWScrnShot_120426_203456.png`), no Lua error from this addon. The one FAIL, "tutorial arrow: MerchantItem2 at 205, 1019, the addon's slot 2 at 192, 1015", was there before the fix too (run 20:28:24): ElvUI places Blizzard's `MerchantItem2` its own way; a finding for the PR, not this fix.
- Every client without ElvUI, commit 5ce57cb, 2026-12-04: Retail (CanIMogIt) 181 passed, 0 failed (20:42:15); Mists 176/0 (20:46:25, ElvUI disabled again for Krowi); Anniversary 209/0 (20:49:39); Era 176/0 (20:53:20); Forever 176/0 (20:57:00). No Lua error from this addon in any run.
- Look: Krowi, "Looks ok to me" (2026-12-04), on https://claude.ai/artifact/SDXjBtTvPrm5QoNGEFrvJ4. Compared with the 23.0 ElvUI screenshots on Mists (`H:\World of Warcraft\_classic_\Screenshots\WoWScrnShot_102126_145327.jpg`, 2026-10-21): same slot frame, icon border, name, price, page controls and token banner. Retail has no older ElvUI screenshot left.
- Taint review (`krowi:taint-reviewer`): no findings, Retail 12.1.7 and the three Classic clones.
- `/code-review` (medium): a nit (the icon check compares a path-string texture with `GetTexture`, which may return a file id; no such vendor seen) and a pre-existing failure (the tutorial arrow check fails with ElvUI on Retail, before and after this change). Both listed in the PR, neither fixed here.

## Follow-ups
Check after: 2027-01-04 | Done when 6 | no new black-icon report on #151 or CurseForge since 24.8, or grilor confirms on #151