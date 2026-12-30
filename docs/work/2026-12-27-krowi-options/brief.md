# Brief: The settings in the shared options window
Asked by Krowi (2026-12-27: move the settings to the shared options window, in parallel with Vendorer; the colour option is the library's own work). Source: the audit of 2026-12-27.
Status: signed (agent, 2026-12-28)

## What you want and why
The settings are spread over four pages in the game's Settings window and the gear menu, and few are explained. They move to the window Krowi_AchievementFilter uses (Krowi_Options), as a tab of its own with search and an explanation beside each setting, so every setting is found in one place. The gear and filter menus stay as they are, for quick changes. What the player picks per vendor in the filter menu (category, Hide collected, gear limits, sorting) is a filter, not a setting, and stays there alone.

## Done when
1. The minimap icon's and the addon compartment's right click, the button on the addon's page in the game's Settings, and `/kevu` open the window on the Extended Vendor UI tab; already open there, it stays open. The left click opens the gear menu, as now.
2. Every setting of the four old pages and of the gear menu has a row there: grid (direction, rows, columns), window, options button, minimap icon, token banner, remembering the filter and search, Housing quantity (Retail only), collected items with look and color, bulk purchase, profiles and plugins. Version, links and credits are there too.
3. Each row of a setting of the addon has an explanation, shows whether it differs from its default, and can be set back alone or with its section. The default is the one in `Options/Defaults.lua` and `Filters.lua`. Buttons, texts, profiles and plugin rows have no default, and a section's Defaults leaves them alone; the remembered window spot has its own Reset Position button.
4. A change in the window shows at an open vendor at once. A change in the gear menu, of Mark collected items in the filter menu, by the resize grip or by a profile switch shows in the window at once when it is open on this tab.
5. A saved file from 24.9 opens with every setting as it was, a grid larger than the screen included. No saved key changes name, place or shape.
6. Options a plugin adds through `KrowiEVU.UtilApi.InjectOptions` still work without a change to the plugin, the ElvUI plugin's among them: a read-only one shows and can't be changed, a hidden one stays hidden, and they keep their order. The two kinds the window can't draw are named under *Decisions*. The built-in plugins always add themselves, so the section is never empty.
7. Rows and columns are sliders from 1 and 2 up to what fits on the screen, or to the saved size when that is larger: the same limit as a typed number in the gear menu.
8. While the addon steps aside at load (EllesmereUI's list mode, WoW Forever's gamepad interface) there is no tab, no page in Settings and no `/kevu`, and the icon shows the notice as now. The gamepad interface switched on or off later changes nothing until a reload, as now.
9. With Krowi_AchievementFilter loaded both tabs work, in either load order. Escape closes an enlarged picture first, then the window, and leaves the game's Settings open.
10. No text sends the player to a page that no longer holds the setting: the question about hiding the options button names the new place, in every language the addon ships. (The icon's tooltip says "Open Options", which stays true.)
11. Every text this adds is translated in all six locale files in this change.
12. Tests outside the game cover 2 to 7, 10 and 11. What needs the game is checked by hand once on Retail: 8, and 9 in both load orders. `/kevutest` has steps for 1, 4, 7 and 9 and passes on Retail, Mists and WoW Forever; Era and Anniversary run it before the release, as every release does.

## Decisions
Decided by the session, except the first.
- **Profiles: open, for Krowi.** Built as kept: both sets of today (options and filters) on one page, drawn by the library's `Profiles` element, and nobody loses one. Krowi dropped them for Vendorer. Should they go here too, that is a brief of its own, because it needs a step that decides which profile each character keeps; this one stays as written.
- **The rows are written for the library directly,** not as AceConfig tables behind an adapter as in Krowi_AchievementFilter, which had several hundred options to carry over. This addon has about 30.
- **Plugin options keep AceConfig's table format,** since the way to add them is public. A small reader turns check box, slider, choice, button, text box, color, description and header into rows, and a group into a heading with its rows. Kinds the window can't draw (multiselect, key binding) are left out. Hidden, disabled, order, confirm and validate are followed, and hidden and disabled are asked again after every change in the window. A plugin row without a description shows none. Krowi_Util's `Options/Options.lua` stays loaded, because the public functions write into its tables. The tables are read each time the section is drawn, so a late or repeated addition shows; an option added to one of the four old pages shows in the Plugins section under that page's name.
- **The dropdowns keep their saved words** (`Rows`, `Icon`, `1k`, ...). The rule that a dropdown saves a number is for new ones; changing these would rewrite saved files.
- **A fresh install's 7 by 4 grid shows as changed,** and the section's Defaults gives 5 by 2, as a profile reset does now.
- **The window's own data (place, size, last section) goes into `KrowiEVU_Options.global.OptionsWindow`,** so no saved variable is added to the TOC. Place and size are shared with the other Krowi tabs by the library (the newest change wins); the last section is this tab's own.
- **The game's Settings keep one page** with the name, the version and a button that opens the window, as in Krowi_AchievementFilter. The window opens on top and leaves Settings open.
- **AceConfig, AceGUI and AceDBOptions leave the addon,** since nothing here uses them any more. AceDB stays, with the saved settings.
- **The same as Krowi_AchievementFilter's options** (compared 2026-12-30, on Krowi's request): the headings Settings profile and Filters profile with its explanation, Other addons before Profiles, and About last with the version, the links and the credits, which were on the overview and in Credits. One setting that errors no longer stops the others of its section from resetting. The gear's first-time glow follows a profile change. Kept different: a profile change applies at once here and needs a reload there; a remembered window place is part of the profile here and account-wide there; this window has no change list, New marks or pictures.
- **New and reset profiles** get 5 rows by 2 columns, not the 7 by 4 of a new install (Krowi, 2026-11-18). Krowi_AchievementFilter gives them what a new install gets (Krowi, 2026-12-11). Kept as it is; asked again 2026-12-30, open.
- **In combat** the window opens and settings can be changed, as in Krowi_AchievementFilter: nothing in it is protected. The vendor redraws as the gear menu makes it do now.

Brief check: 2026-12-28, Sonnet, 64 cases, 5 conflicts, 18 gaps: answered in *Done when* and *Decisions*; run again on the new text, 71 cases, 3 conflicts, 5 gaps: answered the same way.

## Rollout
1. Built on the library's branch with the colour option, tested outside the game, and shown to Krowi on Retail (look first). No deploy while another session measures Krowi_AchievementFilter: the newer library files here would be used by it too.
2. After Krowi's OK: all suites, the reviews.
3. The library releases 2.3 (Krowi's go); the submodule moves to that release; merge.
4. The texts go to CurseForge with the translations item, which also adds the languages the addon does not ship yet. The addon's release waits for Krowi's go.

## Undo
Revert the merge commit: the old pages read the same saved keys. `global.OptionsWindow` stays behind unused.

## Areas of concern
- Data leaving the machine, money, live devices: none. Irreversible: none, no setting is migrated or removed.
- Taint: the window is the library's own frame. Opening it from Settings must not close Settings (`WowAddons.md`). The taint review runs.
- The five clients: the page in Settings and the library exist on all five.
- Krowi_Vendorer and Transmog Loot Helper: not touched.

### Rules nothing enforces
Look first, before the full suites. The submodule pointer goes on `main` only after the library's release.

## Needs you
- Keep the profiles here, or drop them as in Vendorer? Asked with the look.
- The look of the tab, in the game.
- The release of Krowi_Options 2.3 with the colour option.

## Out of scope
The colour option itself, a settings store in Krowi_Util, new settings, issues 133 to 135, languages the addon does not ship yet.