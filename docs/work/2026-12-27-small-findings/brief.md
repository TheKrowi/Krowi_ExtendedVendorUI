# Brief: The smaller findings of the audit
Asked by Krowi (2026-12-27: check the smaller findings and fix the real ones). Source: the audit of 2026-12-27.
Status: signed (agent, 2026-12-27)

## What you want and why
The audit listed smaller problems that were read in the code and not proven. Each is checked against the code, the game's own source and recorded test runs. The real ones are fixed; the others are left alone with the reason written down.

## Done when
1. Searching at a vendor asks the game for an item name that is not loaded yet, and shows the item once the name arrives and matches. Until then the item stays hidden. Evidence: `repro.lua`.
2. Searching hides a currency for sale whose name does not match, and shows one whose name does. Any entry without an item id is treated the same way. One without a name stays shown. Under every other filter a currency stays shown, as now. Evidence: `repro.lua`.
3. An empty search box under the Search filter shows every item, also one whose name is not loaded. Evidence: `repro.lua`.
4. The tooltip of a token in the banner and the bulk purchase question use the addon's translations, and those texts (the question, "Gold total", "Have", "Need") are in every locale file the repo has. Evidence: `repro.lua`.
5. A typed number of rows or columns is lowered to what fits on the whole screen, wherever the window stands. A grid that is already larger than that does not grow, and takes any smaller number as typed. The minimum stays 1 row and 2 columns, also on a screen that fits less. The presets in the menu and saved grids stay as they are. Evidence: `repro.lua`.
6. The question about hiding the options button names the Options entry of the game menu, not Interface, on every client and in every language that shows the path; the French text gets the path it lacks. Evidence: `repro.lua`.
7. `/kevutest` passes on Retail and Mists, without a Lua error of this addon.

## Root cause
- **Search:** `filters:ValidateSearch` (`Filters.lua`) reads `C_Item.GetItemInfo`, which returns nothing until the item's data is loaded, and does not wait for it as the sorts do. `BuildList` keeps every entry without an item id, which a currency is, without looking at the filter.
- **English texts:** literals in `Gui/TokenBanner/TokenMixin.lua` (`OnEnter`) and `Gui/BulkPurchase/BulkPurchaseMixin.lua` (`KEVU_BULK_CONFIRM`).
- **Large grids:** the prompts in `Gui/OptionsButton/OptionsButtonMixin.lua` take up to 99 each and write it as it is. 99 by 99 makes 9,801 item slots, now and at each login, in a window far larger than the screen. Dragging the corner is limited to the screen since #139.
- **Old path:** `ReplaceVarsWithMenu` fills `{interface}` with the word Interface; the game menu's entry has been Options (`GAMEMENU_OPTIONS`, in all five clients' source) since the settings window replaced it.

## Decisions
All decided by the session.
- **Limited stock in Bulk Purchase stays as it is.** Gold purchases count the stock in pieces, currency purchases in bundles. Blizzard's own split window does not limit by stock (live and classic `MerchantFrame.lua`), so the source does not say which is right, and only buying a bundled item with limited stock would. The game refuses a purchase beyond the stock, so the worst case is buying less at once than possible.
- **The repeated checks on every redraw stay.** `/kevutest` recorded 0.1 to 0.45 ms per item on the five clients (17 items in 3.3 ms on Retail, 31 in 7.1 ms on Mists).
- **The filter button on Classic needs nothing.** Its English text in the XML is replaced each time a vendor opens (`OnVendorOpened`), before the player sees it.
- **The missing translations of existing texts are their own item,** with every language, through CurseForge.
- **The typed limit uses the whole screen, not the window's place,** because the prompt also opens from the minimap icon with no vendor open, and a window moved to the right would otherwise refuse a grid that fits.
- **The prompt keeps saying 1-99 and 2-99.** The limit depends on the screen, and a second text for it would be one more to translate for a case few players meet.
- **The tooltip says "Gold total",** the name the banner's option already has, instead of "Total Gold Cost", so no English text is added for it.

Brief check: 2026-12-27, Sonnet, 50 cases, 1 conflict, 3 gaps: all four answered in checks 2, 4 and 5.

## Rollout
One pull request into `main`. It ships with the next release, which waits for Krowi's go.

## Undo
Revert the merge commit. No saved setting changes shape.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none. Bulk Purchase only gets another text.
- Taint: `Filters.lua` and the merchant window's size code are on the repo's list, so the taint review runs. Nothing new hooks or writes a Blizzard frame.
- The five clients: the changes are the same on all.
- Krowi_Vendorer and Transmog Loot Helper: `HideAll()` and the item slots do not change.

### Rules nothing enforces
The taint review before the merge.

## Needs you
None.

## Out of scope
Existing texts that lack a translation, the move to the shared options window, a release.