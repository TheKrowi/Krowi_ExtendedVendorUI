# Plan: the vendor window's drag ends when combat starts (#159)
Status: building

The brief, the decisions, the test addon and the proof of the timing are with the library's side: [Krowi_Util `docs/work/2026-12-28-drag-combat`](https://github.com/TheKrowi/Krowi_Util/tree/feature/2026-12-28-drag-combat/docs/work/2026-12-28-drag-combat). This folder holds only what is this repo's own.

## What changes
- `Gui/WindowMover.lua`: the drag starts and stops through Krowi_Util's `Drag`; what happens after a drag (`FinishDrag`) is one function for the mouse-up and for the start of combat.
- `Libs/Krowi_Util`: the library's branch while it is tested; **moves to the 2.9 release before the merge**.

## Proof
- `/kevutest` with this branch, 2026-12-29: Retail 226 passed, 0 failed, 4 skipped; Mists 5.5.4 197 passed, 0 failed, 5 skipped (what the vendor does not sell or do); no Lua error from the addon.
- The probe's `/kdp merchant` in a real fight on Retail, 2026-12-29: `main`'s `WindowMover.lua` blocked on `MerchantFrame:StopMovingOrSizing()`; this branch: nothing blocked, spot kept. On Mists only the probe's own window was tested in a fight, with the same result (the library's plan).

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| Taint review 2026-12-28 (both repos): no new taint path; its other findings are in the library's plan | nothing here | none |