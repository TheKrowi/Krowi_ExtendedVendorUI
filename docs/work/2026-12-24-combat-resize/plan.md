# Plan: The vendor window no longer gives a blocked-action error in combat
Brief: [brief.md](brief.md). Status: done

## Files that change
`Gui/MerchantFrame.lua`, `_Packaging/Changelog.md`

## Order of work
1. `repro.lua` on the unfixed code: 3 of 10 checks fail (two blocked calls, no resize after combat).
2. The check in `SetMerchantFrameSize` and the waiting resize.
3. Reviews, then the in-game checks, then the merge.

## Risks
- `IsProtected()` could be false in a case where the game still blocks `SetSize`, and the error would stay: Done when 4 tests both a child and an anchored secure button.
- The resize could stop for players without the error: the unchanged cases in `repro.lua` and `/kevutest` cover that.

## Proof
- `& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" docs\work\2026-12-24-combat-resize\repro.lua`: every line PASS.
- In game, *Done when* 4, Retail 12.1.7 (71586), 2026-12-24, at a vendor in Ironforge, in combat (`InCombatLockdown()` true) with `MerchantFrame:IsProtected()` true, rows changed from 11 to 9 and Buyback and Merchant clicked during the fight. Without the fix (the code of `main`): 5 times `ADDON_ACTION_BLOCKED` for `MerchantFrame:SetSize()` with the secure button as a child, and 5 times with it only anchored; the window stayed 1338x734. With the fix: no blocked action in either case, 1338x734 during the fight and 1338x630 after it. One more run was thrown away, because the dummy was gone and there was no combat.
- In game, *Done when* 5, 2026-12-24, on this build with the bulk-currency fix: `/kevutest` Retail 195 passed, 0 failed, 7 skipped; Mists 5.5.4 (71317) 176 passed, 0 failed, 5 skipped. No Lua error from this build in BugGrabber.
- Combat next to a vendor in a city: a toy that puts down a dummy, `/use item:199830` (Tuskarr Training Dummy) or `/use item:88375` (Turnip Punching Bag), a click on the ground in front of the character, `/target <its name>`, `/cast Judgment`. Behind the character nothing hits ("You are facing the wrong way"). The dummy is gone after some minutes, so read `InCombatLockdown()` with every result.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| None from `/code-review` (medium, 2026-12-24) | - | none: nothing found |
| Taint review: no new taint | - | none: the same call, made less often |
| Taint review: a window closed on Buyback keeps that size for the next fight | brief, *Decisions* | none: corrected after that fight |
| Taint review: `StopMovingOrSizing` in the window mover is unguarded (older code) | not here | backlog: https://github.com/TheKrowi/Krowi_ExtendedVendorUI/issues/159 |
