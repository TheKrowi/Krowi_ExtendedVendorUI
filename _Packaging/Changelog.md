# Changelog
All notable changes to this project will be documented in this file.

## 24.10
### Added
- An options window for all settings, shared with the other Krowi addons: an overview, a search box, an explanation with each setting, and a button that puts a section back to its defaults. It opens with /kevu, a right click on the minimap icon, or the button in the game's Options
- The options of Token Banner, Housing Quantity and the number of rows and columns are in the options window too, not only in the gear menu
- Spanish (Spain and Mexico), Korean, Portuguese (Brazil) and Chinese (Traditional) translations
- The missing texts in German, French, Italian, Russian and Chinese (Simplified)

### Fixed
- Shift-clicking a currency at a vendor no longer gives an error, or uses the bag space of the item clicked before (Mists Classic, TBC Anniversary)
- Bulk Purchase offers only what still fits under a currency's cap, instead of the whole cap (Retail, WoW Forever)
- Remember search works without Remember filter
- The filter no longer says Search with an empty search box after a reload
- Switching, copying or resetting a profile shows or hides the minimap icon and the options button at once
- Search finds items whose name the game had not loaded yet, and leaves out currencies for sale that do not match
- A typed number of rows or columns is limited to what fits on the screen
- The token tooltip and the bulk purchase question show in your language
- The question about hiding the options button names the place where you can show it again

## 24.9 - 2026-12-24
### Fixed
- Closing the vendor during a bulk purchase of several stacks stops the purchase, instead of buying another item at the next vendor you open
- The arrow keys in the bulk purchase window no longer go below the smallest or above the largest amount you can buy
- Buying a currency in bulk is no longer limited to 1 after a click on a unique item
- The vendor window no longer gives a blocked action error (MerchantFrame:SetSize) in combat when another addon has a button on it

### Changed
- Krowi_Menu library updated to 2.3

## 24.8 - 2026-12-04
### Fixed
- With ElvUI, items in the vendor window show their icons again instead of a black square

## 24.7 - 2026-12-04
### Added
- The vendor window can be moved: drag it by its background. Options, Window tab: Make Window Movable, Remember Window Position and Reset Position. With BlizzMove or MoveAny, those addons move the window and the remembered position still works
- A grip in the vendor window's bottom-right corner: drag it to add or remove columns and rows

### Changed
- Krowi_PopupDialog library updated to 2.1

### Fixed
- After setting custom rows, columns, housing quantity or an item level with the mouse, the next text box in a game window takes letters again (such as the box where you type DELETE)

## 24.6 - 2026-11-27
### Added
- Gear options Minimum item level and Maximum item level in the filter menu: weapons and armor outside the range are hidden (Retail, WoW Forever, Mists Classic)
- German, French, Italian and Russian texts for the filter menu's Gear options

## 24.5 - 2026-11-25
### Added
- Mark collected items, under Collected items in the filter menu: items you already have stay in the list, marked in green, gray or a color you pick on the options page. With Already Known it is on by default and uses Already Known's color, as before 23.0

## 24.4 - 2026-11-18
### Added
- On a new install the options button (the gear next to the search box) glows until you first click it

### Changed
- New installs start with 7 rows and 4 columns of items

### Fixed
- Hide collected now also hides items whose tooltip says Already Known with a capital K

## 24.3 - 2026-11-04
### Added
- Hide collected option Other: hides any other item the game shows as Already known, such as spell books
- The Recipes filter, Hide collected Recipes and Recipes my other characters know on Mists Classic, TBC Anniversary and Classic Era

## 24.2 - 2026-10-30
### Added
- Sorting by name, gold price, token price or quality, and in reverse, at the end of the filter menu
- The repair buttons now say what they do when there is nothing to repair

### Changed
- The token banner now shows the vendor's currencies in the order the vendor uses them

### Fixed
- The notice shown when EllesmereUI's list mode is on now closes with its X button in combat too
- Opening a vendor in a raid, dungeon, delve or PvP match no longer gives an error with Remember search on
- Clicking a currency in the token banner no longer gives an error and opens the Currency tab (Mists Classic) or the PvP tab (TBC Anniversary)
- The message for hiding the options button shows its arrows again
- Hide collected, Illusions now hides the illusions you have (Retail, WoW Forever)
- Bulk Purchase no longer counts the reagent bag's free slots for items that do not go in it, so buying the maximum no longer ends with Inventory is full (Retail, WoW Forever)
- Bulk Purchase now counts the room left on stacks you already have (Mists Classic, TBC Anniversary, Classic Era)
- With Scrap, its button now sits next to the repair buttons inside the vendor window, and the repair button no longer stretches (Mists Classic, TBC Anniversary, Classic Era)

## 24.1 - 2026-10-24
### Added
- Token Banner option Gold total: turn it off to see the gold you have instead of the total cost
- Token Banner option Hide currencies you have none of, for recipe vendors that list every profession's currency
- Gear filters for weapons and armor under every filter: Only usable items, Hide sub-optimal armor and Minimum quality
- Hide collected option Recipes my other characters know: hides recipes your other characters know once they have opened a vendor that sells them (Retail, WoW Forever)
- Complete Chinese (Simplified) translation

### Fixed
- The token banner no longer keeps a currency from an earlier vendor, and no longer stops updating after an error
- The token banner's gold total now includes items that cost gold and a currency
- Hide collected, Housing now also hides decor you have placed
- Transmog Loot Helper's icons show on vendor items again and follow page, filter and search changes (Transmog Loot Helper 12.1.5-02 or later)

## 24.0 - 2026-10-22
### Added
- WoW Forever support
- With WoW Forever's gamepad interface on, Extended Vendor UI stays off and says why in the chat

### Changed
- Krowi_Util library updated to 2.8
- Krowi_Menu library updated to 2.2

## 23.0 - 2026-10-21
### Changed
- Other addons that read the vendor's items, like Auctionator, Zygor and TSM, now see all of them, not only the ones the filter shows
- Krowi_Util library updated to 2.7

### Fixed
- Auctionator's prices in an item's tooltip belong to that item again while a filter is active
- The warning for non-refundable items now checks the item you clicked while a filter is active
- The token banner's gold total is right again while a filter is active (Classic)
- With Bulk Purchase on, shift-clicking an item into chat links it once and ctrl-clicking it opens the dressing room once
- Can I Mog It icons now update after changing the filter, the search, the page or Can I Mog It's own options
- Slots added by raising the rows or columns now get Can I Mog It icons without a reload
- The Can I Mog It plugin shows its name instead of a code in German, French, Italian and Russian
- EllesmereUI's merchant skin and item levels now show on every item, not only the first 12 (Retail)
- With EllesmereUI's merchant list mode on, Extended Vendor UI no longer covers EllesmereUI's list: it stays off and says why (Retail)
- The item grid now also updates where Blizzard turns its own merchant filter off (Retail)
- The vendor no longer shows an empty page after adding rows or columns while on a later page

## 22.2 - 2026-10-16
### Changed
- Support for WoW 12.1.5, TBC Anniversary 2.5.6 and Classic Era 1.15.9

## 22.1 - 2026-06-28
### Added
- Updated/expanded zhCN translations

### Fixed
- Recipe filter now also detects consumable items that teach recipes (e.g. some items classified as Consumable rather than Recipe)
- Hovering over an item slot no longer errors when the item index is missing from the cache

## 22.0 - 2026-06-03
### Added
- Bulk Purchase: buy multiple stacks of a vendor item at once
  - Shows how many you can afford, how many fit in your bags, and how many the vendor has in stock
  - Option to show a confirmation dialog before completing the purchase
  - Can be enabled/disabled in options

## 21.3 - 2026-02-20
### Fixed
- Recipe filtering should once again work

## 21.2 - 2026-02-13
### Added
- Clicking tokens now opens the currency window and can be linked in chat

## 21.1 - 2026-02-08
### Added
- Option to only show needed, have or both (have/need) for tokens in the token banner

## 21.0 - 2026-01-14
### Changed
- Support for WoW 12.0.0 (Midnight)
- Library rework changes integrated (dev note: this change affects all addons and is a preparation for a better unified system for long term support)

## 20.2 - 2026-01-10
### Fixed
- Localization issues

## 20.1 - 2026-01-10
### Changed
- Filter menus now display armor and weapon types in consistent sorted order

### Mists Classic
- Warglaives filter now properly excluded

### TBC Classic
- Support added
- Warglaives filter now properly excluded

### WoW Classic
- Warglaives filter now properly excluded

## 20.0 - 2026-01-09
### Added
- Support for WoW 12.0.0 (Midnight)

### Changed
- Columns menu presets now start at 2 (removed 1-column preset)

### Fixed
- Token Banner now uses `C_MerchantFrame.GetItemInfo` instead of deprecated `GetMerchantItemInfo` for better compatibility

### Mists Classic
- Added `C_MerchantFrame.GetItemInfo` polyfill for Classic versions that lack this API
- Housing Quantity menu is now hidden

### WoW Classic
- Added `C_MerchantFrame.GetItemInfo` polyfill for Classic versions that lack this API
- Housing Quantity menu is now hidden

## 19.1 - 2026-01-02
### Added
- ElvUI skinning support for Token Banner and merchant insets

### Fixed
- Merchant frame size now properly resets when viewing buyback tab

## 19.0 - 2026-01-02
### Added
- Full ElvUI support
- **Token Banner**: New UI component displaying player currencies and money
  - Customizable display options for money formatting (labels, abbreviation, separators, colors)
  - Customizable display options for currency formatting
  - Options menu integration for easy configuration
- Numeric input dialog functionality to Krowi_PopupDialog library
- Custom input option for Rows, Columns, and Housing Quantity settings with preset values
- Visual indication for custom values in menus showing "Custom (x)" format

### Changed
- Rows menu now uses presets (1, 2, 5, 10) with custom input dialog for values 1-99
- Columns menu now uses presets (1, 2, 5, 10) with custom input dialog for values 1-99
- Housing Quantity menu now uses presets (1, 2, 5, 10) with custom input dialog for values 1-999

## 18.0 - 2025-12-30
### Added
- Remember search option: Keep search text when reopening the same vendor
- Remember search between vendors option: Keep search text across different vendors
- Options button positioned next to search box for quick access

### Changed
- Search functionality with "Search" filter option to search for items by name
- Improved UI element positioning and sizing logic for search box and options button
- Updated filter button to use localized strings instead of global strings
- Enhanced search box behavior with proper filter restoration

### Fixed
- Search box now properly clears when switching between non-search filters
- Options button and search box visibility when switching between merchant info and buyback modes
- Filter button positioning adjustments based on column count

## 17.0 - 2025-12-29
### Changed
- Menu generation and handling (dev note: for classic user this should be an invisible change; for mainline users this should reflect in modern looking drop down menus)

## 16.3 - 2025-12-27
### Fixed
- Pop up dialogs should work again

## 16.2 - 2025-12-25
### Mists Classic
- Removed The Merchant Window now remembers your last selected filter between vendor visits; Can be toggled in the options

### WoW Classic
- Removed The Merchant Window now remembers your last selected filter between vendor visits; Can be toggled in the options

## 16.1 - 2025-12-25
### Fixed
- Removed rogue print

## 16.0 - 2025-12-23
### Added
- The Merchant Window now remembers your last selected filter between vendor visits; Can be toggled in the options

## 15.2 - 2025-12-08
### Fixed
- Missing reference

## 15.1 - 2025-12-08
### Changed
- Packaging

## 15.0 - 2025-12-03
### Added
- Filter Housing items with an option to select when housing items are considered collected based on quantity (1-10)

## 14.4 - 2025-11-24
### Added
- Credits

## 14.3 - 2025-11-03
### Fixed
- Links in the pop up window should once again be full length

## 14.2 - 2025-07-05
### Fixed
- Removed unwanted print statements to the chat window

## 14.1 - 2025-07-05
### Mists Classic
- Resolved an ElvUI compatibility issue

### WoW Classic
- Disabled recipe filtering

## 14.0 - 2025-07-02
### Mists Classic
- Added support
- Removed pet filtering option

### Cata Classic
- Removed support

## 13.3 - 2025-05-25
### Cata Classic
- Disabled pet filtering

### WoW Classic
- Disabled pet filtering

## 13.2 - 2025-05-20
### Cata Classic
- Disabled recipe filtering

### WoW Classic
- Disabled recipe filtering

## 13.1 - 2025-05-15
### Added
- Added Russian translation

### Fixed
- The 3 new extra tokens should now also align to the right of the window

## 13.0 - 2025-04-22
### Added
- Illusions can now also be filtered

## 12.1 - 2025-03-31
### Fixed
- Compatibility issue with TSM

## 12.0 - 2025-03-01
### Added
- Transmog sets likes ensembles and arsenals can now also filtered
- Addon category

## 11.1 - 2025-02-14
### Cata Classic
- Silver Shafted Arrow and Truesilver Shafted Arrow are no longer considered pets

## 11.0 - 2025-01-18
### Cata Classic
- First port from retail

### WoW Classic
- First port from retail

## 10.1 - 2025-01-02
### Fixed
- Some text localizations

## 10.0 - 2025-01-02
### Added
- More filters for transmogs

### Fixed
- Items considered mounts should once again behave

## 9.1 - 2024-12-23
### Fixed
- Removed unwanted recipe ids printed to the chat window

## 9.0 - 2024-12-18
### Added
- Show the hide button option in the options button
- Recipes filters

## 8.6 - 2024-10-27
### Fixed
- Removed unwanted item ids printed to the chat window

## 8.5 - 2024-10-27
### Added
- Italian localization

### Fixed
- Dorothy (alliance) and Chub (horde) no longer classify the Magic Broom as a mount

## 8.4 - 2024-10-26
### Fixed
- Vendor items should once again have the correct name, icon and price when filters are applied

## 8.3 - 2024-09-07
### Added
- Simplified Chinese localization and missing French text

## 8.2 - 2024-09-07
### Fixed
- The options button should (finally) remember to stay hidden

## 8.1 - 2024-08-15
### Fixed
- Library bug

## 8.0 - 2024-07-24
### Fixed
- Several bugs due to The War Within changes

## 7.0 - 2024-04-04
### Added
- Transmog filters

## 6.3 - 2024-03-23
### Fixed
- NPCs that have items with incorrect data should no longer throw errors

## 6.2 - 2024-01-06
### Added
- CIMI compatibility

### Fixed
- Alt currencies should now have the correct tooltip
- Check if an item is a pet is now more reliable

## 6.1 - 2023-11-20
### Fixed
- Any potential errors that would occur when using both KAF and KEVU

## 6.0 - 2023-11-20
### Added
- Hide collected pets filter
- Hide collected mounts filter
- Hide collected toys filter
- Custom filter to show a combination of items
- Search field

### Fixed
- Sell All Junk Items button now stays on the left side of the window
- Auctionator compatibility
- Torghast should no longer throw errors
- Extra currency slot is now also anchored to the right of the window

## 5.1 - 2023-09-06
### Fixed
- Removed the not existing UndoFrame

## 5.0 - 2023-09-04
### Changed
- Optimized exports
- Updated Util lib

## 4.0 - 2023-08-15
### Added
- Implemented proper handling of profile change, copy and reset

## 3.0 - 2023-08-14
### Added
- Left clicking the minimap icon or addon compartment record now opens the options for the vendor window

### Changed
- Renamed the addon from Krowi's Merchant Frame Extended to Krowi's Extended Vendor UI

## 2.1 - 2023-08-11
### Changed
- Updated Util lib

## 2.0 - 2023-08-09
### Added
- Now uses the Addon compartment (minimap button is still available for those who use it)
- Introduced Profiles

### Changed
- Lots of backend code is now shared between all my addons

## 1.0 - 2023-07-22
### Added
- First release
- Adjust the Merchant Window's number of rows and columns and the direction the items should be shown
- Options can now be changed from the full options menu
- The options button can now be hidden