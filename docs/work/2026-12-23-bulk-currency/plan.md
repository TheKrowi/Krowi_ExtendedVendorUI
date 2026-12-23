# Plan: A bulk purchase of a currency is not limited by the item clicked before
Brief: [brief.md](brief.md). Status: built, waiting for the in-game check of Done when 1

## Files that change
`Gui/BulkPurchase/BulkPurchaseMixin.lua`, `_Packaging/Changelog.md`

## Order of work
The fix was built in the review of 2026-12-23; the test came after it. A departure from test first, made good by running the test against `main` without the fix. Moved from `fix/2026-12-23-review-fixes` onto the newest `main`.

## Risks
The fix leaves something out that should show or open: the unchanged cases in `repro.lua` cover that.

## Proof
- `& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" docs\work\2026-12-23-bulk-currency\repro.lua`: every line PASS. On `main`: 1 of 5 fails.
- In game, 2026-12-23, on this build: `/kevutest` Retail 12.1.7 (71586) 195 passed, 0 failed, 7 skipped; Mists 5.5.4 (71317) 176 passed, 0 failed, 5 skipped; no Lua error from the addon.
- In game, not run yet: *Done when* 1, a currency clicked after a unique item. It needs a vendor that sells a currency.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| None from `/code-review` (medium, 2026-12-23) | - | none: nothing found |
| Taint review: nothing new | - | none: the field is on the addon's own table |