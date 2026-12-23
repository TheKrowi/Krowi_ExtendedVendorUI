# Brief: A bulk purchase buys only what was asked
Asked by Krowi. Source: a review of the addons on 2026-12-23, asked for together with its fixes.
Status: done, signed (agent, 2026-12-23)

## What you want and why
A bulk purchase went on by position after the vendor closed, so it could buy another item at the next vendor. The arrow keys could move the amount below one or above the maximum.

## Done when
1. A purchase stops when its vendor closes or the item at that position changes. Evidence: `repro.lua`; in game, an order of 400 stopped at 60.
2. A purchase nobody interrupts, with enough stock, money and room, buys the exact amount. Evidence: `repro.lua`; in game, 90 of 90.
3. The arrow keys stop at one purchase and at the maximum, for gold and for other currencies. Evidence: `repro.lua`; in game on Mists, 1 and 3.
4. `/kevutest` has no failed check on Retail and Mists.

## Root cause
`Gui/BulkPurchase/BulkPurchaseMixin.lua`: `RunPurchaseLoop` bought `itemIndex` every half second without checking the vendor or the item; `Left_Click` and `Right_Click` changed the amount without limits, though only the buttons were disabled there.

## Decisions
None for Krowi: each fix makes the addon do what its own text already says. Decided by the session, because each keeps the change small or does what the game already does:
- A fix merges when it ran in game; a part of it that could not be reached there is proven by its test alone, and *Done when* says so.
- Stock, money or bag space running out during a purchase: as before, the game refuses the rest. Exact amounts are promised only when nothing runs out.
- A second purchase started during a run: as before, both run, each under the same guard.
- The window does not open when the maximum is zero or one, so the arrows always have room.
- Paid in another currency, the bag room counts for whole purchases only, so the arrows and the Max button never land between two; room for less than one purchase opens no window. After a unique item it can still be too low (*Out of scope*).
- A `/kevutest` run counts when it completes without a failed check; steps skipped for what a vendor does not sell are fine.

Brief check: 2026-12-23, Sonnet, 23 cases, 1 conflicts, 6 gaps: each fixed in the text or answered under *Decisions*. Run again on the revised text: 27 cases, 0 conflicts, 4 gaps: behaviour this work does not touch (*Out of scope*)

## Rollout
1. A pull request into `main`, merged by the session once the review is clean.
2. The release, later and on Krowi's go.

## Undo
Revert the PR's merge commit on `main`. Nothing is live for players until a release; a local client gets the old code back with `Deploy.ps1`.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none in the rollout.
- Money: the changes can only buy less than before. `MERCHANT_CLOSED` is heard on a frame of the addon's own. The clients that did not run in game (TBC Anniversary, WoW Forever, Classic Era) use the same lines and functions Mists and Retail use.
- Every client the TOC claims, other addons on the same frames, saved variables, locales, data snapshots: checked, no change beyond what is named above; no text shown in game changes.

### Rules nothing enforces
The review before the merge.

## Needs you
None now. The release is asked for when it is next.

## Out of scope
- What this work leaves as it was: the bulk window itself when the vendor changes before Buy is pressed.
- The currency limit after a unique item (`92dc50d` on `fix/2026-12-23-review-fixes`): not tested in game, no vendor at hand sold both.
- The release.