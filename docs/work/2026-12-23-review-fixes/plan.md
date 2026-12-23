# Plan: A bulk purchase buys only what was asked
Brief: [brief.md](brief.md). Status: done

## Files that change
`Gui/BulkPurchase/BulkPurchaseMixin.lua`, `_Packaging/Changelog.md`

## Order of work
The fixes were built and tested in game first; the test and this folder were added before the merge. A departure from test first, made good by running the test against `main` without the fixes.

## Risks
A guard that stops too early would sell, buy or show less than asked: the uninterrupted cases in the proof cover that.

## Proof
- `& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" docs\work\2026-12-23-review-fixes\repro.lua`: every line PASS. On `main` before the fixes: 9 of 11 fail.
- In game: 2026-12-23, on the build that merges: `/kevutest` Retail 195 passed, 0 failed, 7 skipped; Mists 176 passed, 0 failed; a bulk purchase of 500 bought 500. On the build before the review's fix: an order of 400 stopped at 60 when the vendor closed, 90 bought 90, the arrows stopped at 1 and 3. No vendor at hand sold bundles for another currency, so the rounded maximum is proven by `repro.lua` only.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| Paid in another currency, the arrows could land between two whole purchases when bag space sets the maximum | `AltCurrencyHandling` | `repro.lua` covers it |
| Older: on Mists and TBC a cost in a currency counts as nothing affordable, so shift-click does nothing | not touched here | `CLAUDE.md`, *Known debt* |