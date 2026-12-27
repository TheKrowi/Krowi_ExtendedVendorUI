# Brief: Bulk buying currencies, remembering a search and switching profiles work
Asked by Krowi. Source: the audit of 2026-12-27 (five bugs), approved on 2026-12-27: "Yes." to "May I fix all five now?". No release is approved.
Status: signed (agent, 2026-12-27)

## What you want and why
Five things a player notices are wrong:
1. On Mists and TBC, a shift-click on a currency that a vendor sells for an item gives an error, or takes the bag space of the item clicked before as its limit.
2. On Retail and Forever, bulk buying a capped currency offers the whole cap, not the room that is left.
3. Remember search does nothing unless Remember filter is on too.
4. With Remember filter on and Search used last, the filter says Search after a reload while the search box is empty and every item shows.
5. Another profile, or a copied or reset one, does not change the minimap icon or the options button at once.

## Done when
1. A currency's room is its cap minus what counts toward the cap, on every client, whatever was clicked before. No cap: no limit. At or over the cap, or with less room than one purchase: a shift-click does nothing and gives no error. A currency whose data the game does not give counts as without a cap. Evidence: `repro.lua`; `/kevutest`'s bulk purchase check reads a real currency on Retail and Mists.
2. "What counts toward the cap" is the total earned for a currency the game caps by total earned, else the amount owned. Evidence: `repro.lua`.
3. With Remember search on, a search that may be kept is active again when the vendor window opens, with Remember filter on or off: at the same vendor, or at any vendor with Remember search between vendors on. Clearing the search box afterwards shows the filter the window would have opened with. Evidence: `repro.lua`; `/kevutest`'s new step.
4. A search that may not be kept is cleared when the window opens, and the filter is the remembered one with Remember filter on, else the default. Evidence: `repro.lua`.
5. Remember filter remembers the last filter other than Search. A saved Search from an older version counts as no remembered filter, so the window opens with the default. Evidence: `repro.lua`.
6. Switching, copying or resetting a profile shows or hides the minimap icon and the options button at once, and the icon takes the profile's own position. Evidence: `repro.lua`; `/kevutest`'s new step.
7. `/kevutest` has no failed check and no Lua error on Retail and Mists. Evidence: the runs, before the merge; the other clients before the release.

## Root cause
- 1: `Gui/BulkPurchase/BulkPurchaseMixin.lua:175` sets `fit` and `stack` for a currency only when `IsModern`; `AltCurrencyHandling` (`:224`) then computes with nil, or with the last item's values. `C_CurrencyInfo.GetCurrencyInfoFromLink` exists on all five clients (`CurrencyInfoDocumentation.lua` in each `wow-ui-source` branch).
- 2: the same file, `:158-166`, takes `maxQuantity` as the room; the second branch (`:180`) subtracts `quantity`. Blizzard compares the cap with `totalEarned` when `useTotalEarnedForMaxQty` is set (live `CurrencyContainer.lua:22`).
- 3: `Gui/FilterButton/FilterButtonMixin.lua:374-390` sets the default filter on open when Remember filter is off. On Retail `SyncFilter` drops the Search filter and leaves the text; on Classic `SetFilter` All makes the search box clear itself.
- 4: `filters:SetFilter` (`Filters.lua:150`) saves Search as `LastFilter`, but the text is not saved.
- 5: `RefreshOptions` (`Options/General.lua:314`) passes the profile's own value to setters that stop when the value is unchanged. LibDBIcon also keeps the old profile's `Minimap` table.

## Decisions
None for Krowi: each setting does what its name says. Decided by the session:
- Search is no longer saved as the last filter, rather than saving the text too: Remember search is about the session ("the search box"), and a filter from before the search is what Remember filter promises.
- With both options on, a kept search wins over the remembered filter, as today.
- Fixing the profile switch does not redraw the grid of an open vendor window; the next draw takes the new rows and columns, as today.
- Copied and reset profiles take the same path as a switched one.
- The room is the total cap's only, as today; a weekly cap is not read. A currency sold per 5 with room for 12 offers 10. The room is worked out at the shift-click, not again at the purchase.
- A currency capped by its total earned always comes with that total (never nil in the API); no fallback is built.
- Picking another filter clears the search, as today, so there is nothing to keep. Another vendor while the window stays open is no opening: filter and search stay, as today.
- On Classic, opening with Remember filter off still stores All as the last filter, as today; on Retail it does not.
- A `/kevutest` check without a currency to read is a skip, and the unit test stands alone then.

Brief check: 2026-12-27, 46 cases, no conflicts, 8 gaps, all answered above.

## Rollout
1. A pull request into `main`, merged by the session after the review, the taint review and the in-game checks.
2. The release, later and on Krowi's go.

## Undo
Revert the pull request's merge commit; a local client gets the old code back with `Deploy.ps1`.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none. The in-game checks buy nothing.
- Taint: the open hooks (`ResetSetMerchantFilter` on Retail, `MerchantFrame:OnShow` on Classic) stay the same hooks and call the same addon functions; no new hook. On Retail `SetMerchantFilter` now also runs from the hook for a kept search, as it does for Remember filter. Taint review before the merge.
- Clients: all five; the Classic branch differs in the hook only.
- Blizzard API: `C_CurrencyInfo.GetCurrencyInfoFromLink` newly used on Mists, TBC and Era.
- Other addons: none use the changed functions; Krowi_Vendorer uses `HideAll()` only.
- Saved variables: no shape change. `KrowiEVU_Filters.LastFilter` no longer takes the value of Search. `Minimap.hide` is written on a profile change, as at login.
- Locales, embedded libraries, data snapshots: no change. Player-facing text: the changelog only.

### Rules nothing enforces
The taint review before the merge.

## Needs you
None now. The release asks later.

## Out of scope
- On Mists and TBC a cost in a currency still counts as nothing affordable (known debt in `CLAUDE.md`), so a shift-click on a currency sold for another currency does nothing there. It no longer gives an error.
- Everything else the audit found.
