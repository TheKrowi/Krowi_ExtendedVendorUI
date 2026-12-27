# Plan: The smaller findings of the audit
Brief: [brief.md](brief.md). Status: building

## Files that change
- `Filters.lua`: `ValidateSearch` waits for a missing name and matches a currency by the name it is drawn with; `BuildList` asks it for entries without an item id.
- `Gui/MerchantFrame.lua`: `ClampTypedGrid`. `Gui/OptionsButton/OptionsButtonMixin.lua`: both prompts use it; the path names Options.
- `Gui/TokenBanner/TokenMixin.lua`, `Gui/BulkPurchase/BulkPurchaseMixin.lua`: translated texts. `Localization/`: those texts in all six files, the path in the French question.
- `Tests/Tests.lua` (the search step), `.claude/rules/testing.md`, `_Packaging/Changelog.md`.

## Order of work
1. `repro.lua`, failing (27 checks), committed before the fix.
2. The fixes, the changelog, the `/kevutest` checks.
3. Code review, taint review, `/kevutest` on Retail and Mists, merge. No release.

## Risks
- A list built again on each arriving name: `WaitForItemInfo` waits for one event at a time and only while a name is missing and not cached, as the sorts do.

## Proof
- `lua51\lua.exe docs\work\2026-12-27-small-findings\repro.lua`: All passed. `docs/work/2026-12-27-audit-bugs/repro.lua` still passes.
- `/kevutest`: not run yet.

## Follow-ups
- The new texts go to CurseForge with the translations item (`krowi:localization`).

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| Code review: the tooltip's texts had no German, French or Italian translation, and one no Russian | `Localization/`, `repro.lua` checks them per file | using an existing key does not mean it is translated: check every locale file |
| Taint review: no blocking hazard; a name arriving under a search can move an item and close Blizzard's split window, as the sorts already can | `CLAUDE.md`, *Taint-sensitive areas* (the accepted limit names it) | none: the same accepted limit with one more trigger |
| Taint review: an item whose data never loads is asked for again on each rebuild, at most once per event until the vendor closes; the sorts do the same | not changed | none: no such vendor item is known |