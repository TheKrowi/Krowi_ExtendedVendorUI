# Plan: The vendor window no longer gives a blocked-action error in combat
Brief: [brief.md](brief.md). Status: built, waiting for the in-game checks of Done when 4 and 5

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
- In game, not run yet: Done when 4 and 5. The secure button leaves the window protected until a `/reload`, so `/kevutest` runs before it or after a reload.
- Combat next to a vendor in a city: a toy that puts down a dummy to attack. The Brokers Time check of 2026-12-23 got into combat that way in Ironforge; its last tries typed `/use item:201933`, `/target Black Dragon's Challenge Dummy`, `/startattack`, `/cast Judgment` (199830 Tuskarr Training Dummy and 88375 Turnip Punching Bag were used too). Not tried yet with the vendor window open: read `InCombatLockdown()` and `MerchantFrame:IsShown()` in the same line as each result.
- `/kevutest` runs on a build that also holds the bulk-currency fix, when that is merged first.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| None from `/code-review` (medium, 2026-12-24) | - | none: nothing found |
| Taint review: no new taint | - | none: the same call, made less often |
| Taint review: a window closed on Buyback keeps that size for the next fight | brief, *Decisions* | none: corrected after that fight |
| Taint review: `StopMovingOrSizing` in the window mover is unguarded (older code) | not here | backlog: https://github.com/TheKrowi/Krowi_ExtendedVendorUI/issues/159 |
