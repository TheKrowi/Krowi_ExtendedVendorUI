# Brief: A bulk purchase of a currency is not limited by the item clicked before
Asked by Krowi. Source: the review of 2026-12-23, asked for together with its fixes; split off from [2026-12-23-review-fixes](../2026-12-23-review-fixes/brief.md).
Status: done, signed (agent, 2026-12-23)

## What you want and why
After a Shift-click on a unique item, a Shift-click on a currency the vendor sells is limited to 1: it buys one at once instead of opening the bulk purchase window.

## Done when
1. A currency clicked after a unique item gets the same maximum as when it is clicked first. Evidence: `repro.lua`; in game on Retail, before the merge (2026-12-24: with a stand-in currency link, see `plan.md`).
2. On Retail and WoW Forever, which check for unique items, a unique item is still limited to 1, also when a currency was clicked before it. Evidence: `repro.lua`.
3. The addon's own in-game run has no failed check. Evidence: `/kevutest` on Retail and Mists, before the merge; the other clients before the release.

## Root cause
`Gui/BulkPurchase/BulkPurchaseMixin.lua`, `OnModifiedClick`: `self.itemID` is set only for an item link and never cleared, while `AltCurrencyHandling` limits the purchase to 1 whenever `self.itemID` is a unique item. A currency click therefore reads the item of the click before.

## Decisions
None for Krowi: the window does what its text already says. Decided by the session: the field is cleared at the start of each click, so every path starts without the last item, rather than only in the currency path.

More decided by the session:
- A unique item whose link the game has not loaded yet is bought at once in the vendor's own amount, as before: the limit is not reached there.
- Every click sets the window's values anew, as before; clearing the item changes nothing for a window that is already open, since only a click reads it.

Brief check: 2026-12-23, Sonnet, 23 cases, 2 conflicts, 4 gaps: fixed in *Done when*, *Rollout* and *Areas of concern*, or answered above

## Rollout
1. A pull request into `main`, merged by the session after the in-game checks of 1 and 3 and a clean review.
2. The release, later and on Krowi's go.

## Undo
Revert the PR's merge commit. Nothing is live for players until a release; a local client gets the old code back with `Deploy.ps1`.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none in the rollout. The in-game check bought nothing: the purchase calls were replaced for it.
- Clients: only those that run Retail's interface (Retail, WoW Forever) check for unique items, so only they had the fault.
- Taint, Blizzard API, other addons, saved variables, locales, embedded libraries, data snapshots: no change.

### Rules nothing enforces
The review before the merge.

## Needs you
None.

## Out of scope
What a bulk purchase of a currency costs or how its maximum is worked out.