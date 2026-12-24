# Brief: The vendor window no longer gives a blocked-action error in combat
Source: a player's error report (`ADDON_ACTION_BLOCKED`, `MerchantFrame:SetSize()`, 91 times in one session).
Status: done (signed by the agent, 2026-12-24)

## What you want and why
A player with this addon regularly gets the error "tried to call the protected function 'MerchantFrame:SetSize()'" at a vendor. The error should be gone, and the window should still get its right size.

## Done when
1. In combat, while the game has the vendor window protected, the addon does not try to resize it, on the merchant tab, on Buyback and after the token banner's update. Evidence: `repro.lua`.
2. A resize skipped that way is made once when combat ends, with the size that is right at that moment (the tab, rows and columns of then), also when the window was closed meanwhile. Evidence: `repro.lua`.
3. Everywhere else (out of combat, or in combat with a window that is not protected, which is every player without such an addon) the window is resized at once, as before. Evidence: `repro.lua`.
4. In game on Retail, in combat, with a secure button placed on the vendor window (once as its child, once only anchored to it): after a change of rows or columns during the fight, the released code gives the error, the new code gives no blocked action of any kind naming this addon, and the window has its right size after combat. Evidence: BugGrabber and the window's size, before the merge.
5. The addon's own in-game run finishes with no failed check (steps the vendor or client cannot show may be skipped). Evidence: `/kevutest` on Retail and Mists, before the merge; the other clients before the release.

## Root cause
- `merchantFrame.SetMerchantFrameSize` (`Gui/MerchantFrame.lua:103-110`) calls `MerchantFrame:SetSize` without looking at combat. It runs on every merchant refresh, from the post-hooks on `MerchantFrame_UpdateMerchantInfo` and `MerchantFrame_UpdateBuybackInfo`, from `MerchantItemsContainer.lua:192` (the reported trace) and from the token banner (`TokenBanner.lua:109`), so one fight at a vendor gives many errors.
- The game blocks `SetSize` only on a protected frame in combat. Blizzard's vendor window is not protected: its files name no protected or secure part (every branch in `wow-ui-source`), and `/kevutest`'s check "MerchantFrame is not protected" passed on Retail and Mists on 2026-12-23. A frame becomes protected when a secure frame is its child or is anchored to it, so another addon of the player's puts a secure button on the vendor window. Which one is not known; the fix does not depend on it.
- `Gui/WindowMover.lua:76-78` already has this check for moving the window; the resize never got it.

## Decisions
None for Krowi: nothing changes for a player without the error. Decided by the session:
- The check is `InCombatLockdown() and MerchantFrame:IsProtected()`, as in the window mover, not combat alone, which would stop the resize in combat for everyone.
- It sits in `SetMerchantFrameSize`, the one place all callers go through. Only the size waits: the item slots still redraw, so after a change of rows or columns in such a fight the items can stand outside the window until combat ends.
- The end of combat is `PLAYER_REGEN_ENABLED` on a frame of the addon's own, registered only while a resize is waiting. No new hook on a Blizzard frame.
- The waiting resize is also made on a closed window, so a vendor opened in the next fight normally starts with the right size. One closed on Buyback leaves Buyback's size; the next vendor's own resize then waits for the end of that fight.
- A resize made at once in the meantime does not cancel the waiting one: sizing twice to the same size changes nothing.

Brief check: 2026-12-24, Sonnet, 37 cases, 2 conflicts, 3 gaps: fixed in *Done when*, *Decisions* and *Rollout*

## Rollout
1. A pull request into `main`, merged by the session after the in-game checks of 4 and 5 on Retail and Mists and clean reviews; the other clients' runs come before the release.
2. The release, later and on Krowi's go. The fix fits 24.9, which is not released yet.

## Undo
Revert the PR's merge commit. Nothing is live for players until a release; a local client gets the old code back with `Deploy.ps1`.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none.
- Taint: one method call on `MerchantFrame` is made less often, and once from an event of the addon's own instead of a post-hook. Reviewed by `krowi:taint-reviewer`.
- Clients: the same code runs on all five.
- Other addons on the same frame: the reason for the error; the window mover's own check stays as it is.
- Blizzard API, saved variables, locales, embedded libraries, data snapshots: no change.
- Player-facing text: one changelog line.

### Rules nothing enforces
The reviews before the merge.

## Needs you
The PC for the in-game checks (4 and 5), which start a client.

## Out of scope
- Finding which other addon protects the window.
- The window's moved spot when it is opened in such a fight: it is put back at the next layout, as now.
- Letting go of a dragged window after combat started: https://github.com/TheKrowi/Krowi_ExtendedVendorUI/issues/159
