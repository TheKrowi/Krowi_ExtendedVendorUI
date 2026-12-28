# Plan: Every text in every language
Brief: [brief.md](brief.md). Status: building

## Files that change
- `Localization/`: new `esES`, `esMX`, `koKR`, `ptBR`, `zhTW`; the missing texts in `deDE`, `frFR`, `itIT`, `ruRU`, `zhCN`; `Files.xml`.
- `CLAUDE.md` (Localization), `_Packaging/Changelog.md`, `_Packaging/Description.md` (the languages line; `README.md` follows at the release).
- `check-locales.lua` here.

## Order of work
1. Words per language from the files the repo has and from Krowi_AchievementFilter's.
2. The texts, then `check-locales.lua`.
3. A blind translation back into English, its doubts settled.
4. Pull request after the options window is merged, then the export to CurseForge.

## Risks
- A look change of the options window before its merge changes a text: `check-locales.lua` shows a language that lacks it.
- An English client never runs the other files: the syntax check and `check-locales.lua`, which runs each file, stand in for the game.

## Proof
`<kit>\tools\lua51\lua.exe docs\work\2026-12-28-all-languages\check-locales.lua`: 1530 checked, 0 failed.

## Texts that were wrong
| Language | Text | What was wrong |
|---|---|---|
| deDE | Ensembles, Options button | typing errors |
| deDE | Arsenals, RememberFilter, Default filters | singular; "Remembered filter"; two words |
| deDE | Show Hide option Desc | said a list named like the button |
| deDE, frFR, itIT, ruRU | Icon Left click, Icon Right click | another window: quick layout options, French the achievement window |
| ruRU | Direction, Both, Custom, Set custom | "Pointwise", "Together", "Miscellaneous", "Install custom" |
| ruRU | Deselect All, Default filters, Illusions, Options button, Only show | typing errors, no "experimental", lower case |
| ruRU | Ensembles, Housing Quantity, Enter housing quantity, Enter number of rows | "Multitude"; a number of homes; another word for rows than elsewhere |
| ruRU | Plugin_ElvUI_Desc, the Show options | said the options are "excellently informed"; "showing of the settings" |
| zhCN | Ensembles, Need, RememberSearchBetweenVendors | "Furniture"; "not owned"; "Save search history" |

## Follow-ups
None before the merge. After it: the export to CurseForge (Done when 4).

## Review findings
The blind translation back (2026-12-28, Sonnet) covered 816 lines: every new or changed line, except Mexican Spanish, which follows the Spanish of Spain, and the plugin names. It marked 27.

| Finding | Fixed in | Lesson |
|---|---|---|
| zhTW: the word for plugin also means cheat program | the text says 插件 | none: one language |
| A missing article or particle around a filled-in name (frFR, itIT, esES, esMX, ptBR, koKR) | the texts | none: wording |
| "Gives the items the item levels" (all) | the texts say the levels are shown | none: wording |
| Decorations called ornaments (ruRU) | the texts, two older ones too | none: one language |
| Smaller wording (frFR, itIT, esES, ptBR, koKR, zhTW) | the texts | none: wording |
| ruRU "шкурка" for skin | kept: the translator's word in the ElvUI texts | none: taste |
| deDE "Optionen-Schaltfläche" | kept: the translator's word | none: taste |
| zhTW "一疊" for Stack | kept: it is a button that takes one stack | none: right in its place |
