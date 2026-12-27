# Plan: The five bugs of the audit
Brief: [brief.md](brief.md). Status: done (merged by its pull request; ships in 24.10, not released)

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
- `.claude/tools/Run-GameTests.ps1 -Client Retail` and `-Client Classic`, 2026-12-27, on the build that merges: Retail 208 passed, 0 failed, 8 skipped (Macey Jinglepocket, gold only); Mists 189 passed, 0 failed, 5 skipped (Bario Matalli, a currency vendor: room for currency 81). No Lua error of this addon in BugGrabber on either.
- Not run: Forever, TBC and Classic Era; a shift-click on a currency that a vendor sells, and a currency with a cap, in game (`repro.lua` covers both; the room check read a currency without a cap).

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| Code review: a profile change shows the gear on the Buyback tab | `OptionsButtonMixin.lua` `ShowHide` (the option had it too); `/kevutest` buyback step | none: the check sits in the one function that shows the button |
| Taint review: no hazard; whether `SetMerchantFilter` refreshes the window inside the call is unproven (older than this change) | `/kevutest` notes `MerchantFrame.update`'s security around the call | measured on Retail: secure before and after, so the call does not refresh the window inside it; nothing to add to `CLAUDE.md` |