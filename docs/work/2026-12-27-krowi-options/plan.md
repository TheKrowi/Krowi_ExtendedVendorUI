# Plan: the settings in the shared options window
Brief: [brief.md](brief.md). Status: building

The agent's working file. No gate unless a layer adds one.

## Files that change
- `Libs/Krowi_Options` (new submodule), `Libs/Files.xml`; AceConfig, AceGUI and AceDBOptions removed
- `Options/General.lua`, `Profiles.lua`, `Plugins.lua`, `Credits.lua` replaced by `Options/Tables.lua` (the tables plugins write into, profile changes)
- `Options/Window/`: `Option.lua` (a row over a saved value), `Injected.lua` (plugin tables as rows), `Sections.lua`, `Window.lua` (the tab, `/kevu`), `SettingsPage.lua` (the page in the game's Settings)
- `Gui/OptionsButton/OptionsButtonMixin.lua`, `Gui/FilterButton/FilterButtonMixin.lua`: the window follows the menus; the hide question names the window
- `Localization/*.lua`: the new texts in six languages; `Media/ui-backarrow.tga` removed with the text that showed it
- `Tests/Tests.lua`, `window-test.lua` here, `CLAUDE.md`, `.claude/rules/`, `_Packaging/Changelog.md`

## Order of work
1. Option rows, plugin rows, sections, window, Settings page, texts
2. `window-test.lua` outside the game
3. Code review and taint review
4. Look check on Retail with screenshots, then Krowi's OK
5. `/kevutest` on Retail, Mists and Forever; Escape and both load orders by hand
6. Pull request; merge once Krowi_Options 2.3 is released and the submodule points at that release

## Risks
- The library's commit is on an unmerged branch: the pointer moves to the release before the merge
- Another addon's older or newer copy of the library serves the window: both load orders are checked in the game
- The two `repro.lua` files of 2026-12-27 load files this removes; they prove their own commits, not this one

## Proof
- `lua51\lua.exe docs\work\2026-12-27-krowi-options\window-test.lua`: 0 failed
- `/kevutest` on each client: 0 failed, no Lua errors

## Follow-ups
- The translations branch (`feature/2026-12-28-all-languages`) takes this branch's text changes of 2026-12-30: `Section Credits` became `Section About`, `Section Profiles` changed, and `Section Profiles Help`, `About`, `Filters profile`, `Other addons` and `Settings profile` are new, so its five new locale files need them
- `/kevutest` with the renamed `about` step runs with the full tests, after Krowi's look

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| Code review: a filters profile switch moved the vendor window back | `Options/Tables.lua` | none: one mistake |
| Code review: a token banner change left the window at the old height | `Options/Window/Sections.lua` (redraws as the gear menu does) | none: one mistake |
| Code review: plugin rows: nearest `disabled`, former inline groups, a value not in the list, confirm on every type, transparency, `pattern`, `plugins`, negative order and ties by name | `Options/Tables.lua`, `Options/Window/Injected.lua` | `window-test.lua` checks each |
| Code review: Escape left the window open next to Achievement Filter before 105.0 | `Options/Window/Window.lua` | none: version-bound |
| Taint review: nothing blocking; Blizzard's stack split window can close from more places | accepted, as on main | `CLAUDE.md`, Taint-sensitive areas |
| Taint review: the window may stay behind the game's Settings when already open | `Options/Window/Window.lua` (Raise) | none: one spot |
| Taint review: Escape with Settings, this window and the vendor open may close all of them | nothing: on Retail (2026-12-28, with Achievement Filter) one Escape closes the vendor, the bags and this window, and one closes the game's Settings with this window, as the game does with its own windows; no error, and the next Escape opens the game menu | none: checked |