# Brief: The settings in the shared options window
Asked by Krowi (2026-12-27: move the settings to the shared options window, in parallel with Vendorer; the colour option is the library's own work). Source: the audit of 2026-12-27.
Status: draft

## What you want and why
The settings are spread over four pages in the game's Settings window, the gear menu and the filter menu, and few are explained. They move to the window Krowi_AchievementFilter uses (Krowi_Options), as a tab of its own with search and an explanation beside each setting. The settings of the gear menu are there too, so every one can be found in one place. The gear and filter menus stay for quick changes.

## Done when
1. The minimap icon's right click, the addon's page in the game's Settings and `/kevu` open the window on the Extended Vendor UI tab.
2. Every setting of the four old pages and of the gear menu has a row there: grid (direction, rows, columns), window, options button, minimap icon, token banner, remembering the filter and search, Housing quantity (Retail), collected items with look and color, bulk purchase, profiles and plugins. Version, links and credits are there too.
3. Each row has an explanation, shows whether it differs from its default, and can be set back alone or per section.
4. A change in the window shows at an open vendor at once, and a change in the gear or filter menu shows in the open window.
5. A saved file from 24.9 opens with every setting as it was. No saved key changes name, place or shape.
6. Options that a plugin adds through `KrowiEVU.UtilApi.InjectOptions` still show, the ElvUI plugin's among them, without a change to the plugin.
7. The typed limit on rows and columns is the same in the window as in the gear menu.
8. While the addon steps aside (EllesmereUI's list mode, WoW Forever's gamepad interface) there is no tab, and the notices work as now.
9. With Krowi_AchievementFilter loaded both tabs work and Escape closes the window, in either load order.
10. The tests outside the game cover 2 to 7. `/kevutest` passes on Retail, Mists and WoW Forever with steps for the window.

## Decisions
Decided by the session, except the first.
- **Profiles: open, for Krowi.** Recommended: keep them, on one page with the two sets of today (options and filters), drawn by the library's `Profiles` element. Nobody loses a profile. Krowi dropped them for Vendorer, so the same could be chosen here; that would need a step that decides which profile each character keeps.
- **The rows are written for the library directly,** not as AceConfig tables behind an adapter as in Krowi_AchievementFilter, which had several hundred options to carry over. This addon has about 30.
- **Plugin options keep AceConfig's table format,** since the way to add them is public. A small reader turns the kinds a plugin can use (check box, slider, choice, button, text, color, description) into rows.
- **The window's own data (place, size, last section) goes into `KrowiEVU_Options.global.OptionsWindow`,** so no saved variable is added to the TOC.
- **The game's Settings keep one page** with the name, the version and a button that opens the window, as in Krowi_AchievementFilter. The window opens on top and leaves Settings open.
- **The filter menu's own choices (which categories, Hide collected, gear limits, sorting) stay in that menu.** They are filters a player changes per vendor, not settings.

## Rollout
1. Built on the library's branch with the colour option, tested, and shown to Krowi on Retail (look first).
2. After Krowi's OK: all suites, the reviews.
3. The library releases 2.3 (Krowi's go); the submodule moves to that release; merge.
4. The texts go to CurseForge in every language with the translations item. The addon's release waits for Krowi's go.

## Undo
Revert the merge commit: the old pages read the same saved keys. `global.OptionsWindow` stays behind unused.

## Areas of concern
- Data leaving the machine, money, live devices: none. Irreversible: none, no setting is migrated or removed.
- Taint: the window is the library's own frame. Opening it from Settings must not close Settings (`WowAddons.md`). The taint review runs.
- The five clients: the library is tested on all five; Titan is not on this addon's list.
- Krowi_Vendorer and Transmog Loot Helper: not touched.

### Rules nothing enforces
Look first, before the full suites. The submodule pointer goes on `main` only after the library's release.

## Needs you
- Keep the profiles here, or drop them as in Vendorer?
- The look of the tab, in the game.
- The release of Krowi_Options 2.3 with the colour option.

## Out of scope
The colour option itself, a settings store in Krowi_Util, new settings, issues 133 to 135.