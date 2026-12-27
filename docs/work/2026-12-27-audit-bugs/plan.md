# Plan: The five bugs of the audit
Brief: [brief.md](brief.md). Status: in progress

## Files that change
- `Gui/BulkPurchase/BulkPurchaseMixin.lua`: one currency branch for every client; `GetCurrencyRoom`.
- `Gui/FilterButton/FilterButtonMixin.lua`: `OnVendorOpened`, run by the same two hooks, picks the filter.
- `Gui/SearchBox/SearchBoxMixin.lua`: `KeepsSearch`, `SetPreviousFilter`; the `OnShow` hook only clears.
- `Filters.lua`: Search is not stored as `LastFilter`.
- `Options/General.lua`: `RefreshOptions` applies the profile's icon and options button.
- `Tests/Tests.lua`: the currency room, the kept search and a profile change.
- `_Packaging/Changelog.md`, `CLAUDE.md` (`LastFilter`), `.claude/rules/testing.md`.

## Order of work
1. `repro.lua`, failing (34 checks), committed before the fix.
2. The fixes, the changelog, the `/kevutest` steps.
3. Code review, taint review, `/kevutest` on Retail and Mists, merge. No release.

## Risks
- The filter button's hook must run before the search box's (`Gui/Files.xml` order; `ResetSetMerchantFilter` runs inside Blizzard's `OnShow`). `repro.lua` runs them in that order.

## Proof
- `lua51\lua.exe docs\work\2026-12-27-audit-bugs\repro.lua`: All passed. The older `repro.lua` files still pass.
- `.claude/tools/Run-GameTests.ps1 -Client Retail` and `-Client Classic`: no FAIL.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| Code review: a profile change shows the gear on the Buyback tab | `OptionsButtonMixin.lua` `ShowHide` (the option had it too); `/kevutest` buyback step | none: the check sits in the one function that shows the button |
| Taint review: no hazard; whether `SetMerchantFilter` refreshes the window inside the call is unproven (older than this change) | `/kevutest` notes `MerchantFrame.update`'s security around the call | the run's answer goes to `CLAUDE.md`, Taint-sensitive areas, if it does |