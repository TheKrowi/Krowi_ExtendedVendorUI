# Brief: With ElvUI, the vendor window's item icons are black
Asked by grilor (player, reporter of [#151](https://github.com/TheKrowi/Krowi_ExtendedVendorUI/issues/151)). Source: issue #151.
Status: signed (Krowi, 2026-12-04)

## What you want and why
On Retail with ElvUI (its merchant skin on), grilor opens a vendor and every item in the grid shows a black square where the icon should be: names, prices and quality borders are there, the pictures are not. No Lua error. Their [second screenshot](https://github.com/user-attachments/assets/2344e92b-6e37-4403-a24d-b12769ad6f07) shows it right after logging in (the chat shows the login messages); the [first](https://github.com/user-attachments/assets/2131bfca-c48e-4933-8043-87b27132f9be) is Blizzard's own window with the addon off, where the icons show. The player wants the icons back.

## Done when
1. With ElvUI's merchant skin on, the first vendor opened after a `/reload` shows every item's icon in the grid on Mists Classic (ElvUI v16.00 is installed there). Evidence: `/kevutest` started before opening the vendor, its `opened` step's new icon check PASS and its screenshot, with ElvUI in the run's plugins.
2. The same on Retail, with ElvUI installed there (decision 1). Evidence: as 1, on Retail.
3. A permanent check: `/kevutest`'s grid check also compares each filled slot's icon with the vendor's item texture, on every step, so any skin or plugin that blanks an icon fails the run. Evidence: the check FAILs on Mists with ElvUI before the fix (the reproduction, recorded in `plan.md`) and PASSes after it.
4. Without ElvUI nothing changes: `/kevutest` green on Retail (CanIMogIt), Mists, Anniversary, Era and Forever, no new or bumped `Read-GameErrors.ps1` row.
5. The ElvUI look on the grid is unchanged apart from the icons: Krowi's look at the Mists screenshot.
6. After the merge: grilor confirms on #151, or 30 days pass without a new report (follow-up, after the release).

## Root cause
`Plugins/ElvUI.lua:269-275` skins a slot (`ElvSkinItemSlot`, `:63-107`) in `OnItemSlotUpdated`, which `Gui/MerchantItemsContainer.lua:173-174` calls right **after** `merchantItemSlot.Draw` has drawn it. The skin's first step on the item button, `button:StripTextures()` (`Plugins/ElvUI.lua:81`), clears every texture region of the button, the item icon included: ElvUI v16 `Game/Shared/General/Toolkit.lua:441-447, 468-473` (`StripRegion` calls `SetTexture()` and `SetAtlas('')` on each). So the icon the draw just set is wiped and stays empty until the slot is drawn again. The skin runs once per slot per session (`elvSkinned`, `:62-67`), so it hits the first vendor opened after login or `/reload`, and the icons come back on the next redraw (a page change, a filter change, a bag update). ElvUI's own skin does the same steps on `MerchantItemN`, but it skins them at login, before anything is drawn in them; the GW2_UI plugin already does it that way (`Plugins/GW2_UI.lua:107-137`: pending slots skinned at `OnFirstDraw`, before the draw loop).

Every client where the plugin skins (Retail, Mists, Anniversary, Era; it returns on Forever, `Plugins/ElvUI.lua:2-4`). A regression of 23.0: caused by [#93](https://github.com/TheKrowi/Krowi_ExtendedVendorUI/pull/93) (commit `f5ff95b`). Reproduced on Mists (`plan.md`, Proof).

**Second cause, Retail only, found in the build (added 2026-12-04, Krowi's go: "Go ahead").** Retail 12.1.7 (2026-12-02) gives every item button a mask on its icon (live `Blizzard_ItemButton/Shared/ItemButtonTemplate.xml:19`, applied in `ItemButtonTemplate.lua:17-19`). The same `button:StripTextures()` empties that mask too, and an empty mask hides the icon for good, whatever is drawn after. This is why grilor's icons stay black on Retail. ElvUI v16.04 (2026-12-02) added `S:HandleItemButtonCrop(button)` to its own merchant skin (`ElvUI/Game/Shared/Skins/Merchant.lua:96`), which takes the mask off the icon and the normal and pushed textures. The plugin takes the same step: ElvUI's function where it has one, else the mask removed by hand on Retail. Reproduced on Retail (`plan.md`, Proof).

## Decisions
**1. Where to prove the fix.** ElvUI is installed on Mists (v16.00, off on every character) but not on Retail, where grilor plays.
- *Mists only (recommended):* you tick ElvUI at character select on Krowi (Mirage Raceway) once; I run `/kevutest` there before and after the fix, then you untick it. Costs you two clicks. The plugin's code is the same on every client, so Mists proves the mechanism; Retail with ElvUI stays unchecked in game.
- *Mists and Retail:* also install ElvUI on Retail through your addon client and tick it. Proves it on grilor's own client; costs you the install and leaves ElvUI on Retail for later skin checks.
- Without a decision: I cannot reproduce it at all and the fix ships proven by reading only.
- Answer: Mists and Retail (Krowi, 2026-12-04).

**Decided by the session**
- The fix follows the GW2_UI plugin: every slot that exists is skinned at `OnFirstDraw`, which `DrawPage` calls before its draw loop, and a slot created after that is skinned when it is created (`OnItemSlotCreated`); `OnItemSlotUpdated` keeps only the per-draw price placement and the Classic quality colors. Reason: the skin then runs before any icon is drawn, as ElvUI's own does, and ElvUI is initialised by the first vendor (it skins at `PLAYER_LOGIN`), which `OnFirstDraw` already relies on. The public plugin methods keep their signatures.
- No restore of the icon after the strip (setting `button.icon` again from `button.texture`): it would miss the other textures the draw sets on the button (quest icon, quality overlay) and leave the order wrong.

## Rollout
1. Branch `fix/151-elvui-black-icons` in its own worktree, work folder `docs/work/151-elvui-black-icons/`.
2. Test first: the icon check in `/kevutest`, deployed to Mists and Retail, run with ElvUI on: FAIL recorded in `plan.md`.
3. The fix in `Plugins/ElvUI.lua`, a changelog line under a new `## 24.8` header (no date until release day).
4. `/kevutest` on Mists and Retail with ElvUI (PASS), then every client without it; taint review; `/code-review`.
5. Krowi's look at the Mists screenshot (published on an Artifact page).
6. PR `Closes #151`, merge by the session.
7. **Gated:** the release (24.8) only on Krowi's go through `krowi:release`.

## Undo
- Steps 1-4: delete the branch and worktree; deploying `main` puts the old build back in each client.
- Step 6: revert the merge commit on `main`.
- Step 7: a release is not undone on the hosts; a follow-up release reverts it.

## Areas of concern
- Data leaving the machine: none (no new network or saved data; the screenshot goes on a private Artifact page).
- Money: none (no purchase in the test; `/kevutest` never buys).
- Live devices: the game clients, driven by the kit under its guards; one client at a time.
- Irreversible: none before the release.
- Taint: the plugin only calls ElvUI's skin methods on the addon's own slots, as today, earlier in time; no Blizzard frame, function or hook changes. The taint review runs anyway (`Plugins/` is a taint-sensitive area).
- Every client: Retail, Mists, Anniversary, Era take the plugin; Forever does not (unchanged). Classic also runs `SkinClassicItemSlot` at creation (unchanged), before the moved skin.
- Blizzard API changes: none.
- Other addons on the same frames: ElvUI (this fix), CanIMogIt, Transmog Loot Helper, EllesmereUI and GW2_UI draw on the same slots after each draw (unchanged); the new icon check covers them all.
- Saved variables, locales, embedded libraries, data snapshots: none.
- Player-facing text: one changelog line.

### Rules nothing enforces
- The taint review before the self-merge.
- `/kevutest` never sets a CVar (the new check only reads textures).

## Needs you
- Ticking ElvUI at character select on Krowi (Mists), and unticking it after the runs.
- Installing ElvUI on Retail and ticking it on the Retail test character.
- The look at the Mists screenshot (step 5).
- The release go for 24.8 (step 7).

The signature covers: the branch and worktree, the files above (`Plugins/ElvUI.lua`, `Tests/Tests.lua`, `_Packaging/Changelog.md`, this work folder), deploying to every client and running `/kevutest` there, pushing the branch, the PR and its merge, and the closing comment on #151.

## Out of scope
- A reply to grilor before the fix ships (the closing routine answers on #151).
- ElvUI skins on WoW Forever (still not supported).
- The other skin plugins, unless the new icon check fails for them.