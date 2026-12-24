### Added
- WoW Forever support
- With WoW Forever's gamepad interface on, Extended Vendor UI stays off and says why in the chat

### Changed
- Krowi_Util library updated to 2.8
- Krowi_Menu library updated to 2.2

### Added (24.1)
- Token Banner option Gold total: turn it off to see the gold you have instead of the total cost
- Token Banner option Hide currencies you have none of, for recipe vendors that list every profession's currency
- Gear filters for weapons and armor under every filter: Only usable items, Hide sub-optimal armor and Minimum quality
- Hide collected option Recipes my other characters know: hides recipes your other characters know once they have opened a vendor that sells them (Retail, WoW Forever)
- Complete Chinese (Simplified) translation

### Fixed (24.1)
- The token banner no longer keeps a currency from an earlier vendor, and no longer stops updating after an error
- The token banner's gold total now includes items that cost gold and a currency
- Hide collected, Housing now also hides decor you have placed
- Transmog Loot Helper's icons show on vendor items again and follow page, filter and search changes (Transmog Loot Helper 12.1.5-02 or later)

### Added (24.2)
- Sorting by name, gold price, token price or quality, and in reverse, at the end of the filter menu
- The repair buttons now say what they do when there is nothing to repair

### Changed (24.2)
- The token banner now shows the vendor's currencies in the order the vendor uses them

### Fixed (24.2)
- The notice shown when EllesmereUI's list mode is on now closes with its X button in combat too
- Opening a vendor in a raid, dungeon, delve or PvP match no longer gives an error with Remember search on
- Clicking a currency in the token banner no longer gives an error and opens the Currency tab (Mists Classic) or the PvP tab (TBC Anniversary)
- The message for hiding the options button shows its arrows again
- Hide collected, Illusions now hides the illusions you have (Retail, WoW Forever)
- Bulk Purchase no longer counts the reagent bag's free slots for items that do not go in it, so buying the maximum no longer ends with Inventory is full (Retail, WoW Forever)
- Bulk Purchase now counts the room left on stacks you already have (Mists Classic, TBC Anniversary, Classic Era)
- With Scrap, its button now sits next to the repair buttons inside the vendor window, and the repair button no longer stretches (Mists Classic, TBC Anniversary, Classic Era)

### Added (24.3)
- Hide collected option Other: hides any other item the game shows as Already known, such as spell books
- The Recipes filter, Hide collected Recipes and Recipes my other characters know on Mists Classic, TBC Anniversary and Classic Era

### Added (24.4)
- On a new install the options button (the gear next to the search box) glows until you first click it

### Changed (24.4)
- New installs start with 7 rows and 4 columns of items

### Fixed (24.4)
- Hide collected now also hides items whose tooltip says Already Known with a capital K

### Added (24.5)
- Mark collected items, under Collected items in the filter menu: items you already have stay in the list, marked in green, gray or a color you pick on the options page. With Already Known it is on by default and uses Already Known's color, as before 23.0

### Added (24.6)
- Gear options Minimum item level and Maximum item level in the filter menu: weapons and armor outside the range are hidden (Retail, WoW Forever, Mists Classic)
- German, French, Italian and Russian texts for the filter menu's Gear options

### Added (24.7)
- The vendor window can be moved: drag it by its background. Options, Window tab: Make Window Movable, Remember Window Position and Reset Position. With BlizzMove or MoveAny, those addons move the window and the remembered position still works
- A grip in the vendor window's bottom-right corner: drag it to add or remove columns and rows

### Changed (24.7)
- Krowi_PopupDialog library updated to 2.1

### Fixed (24.7)
- After setting custom rows, columns, housing quantity or an item level with the mouse, the next text box in a game window takes letters again (such as the box where you type DELETE)

### Fixed (24.8)
- With ElvUI, items in the vendor window show their icons again instead of a black square

### Fixed (24.9)
- Closing the vendor during a bulk purchase of several stacks stops the purchase, instead of buying another item at the next vendor you open
- The arrow keys in the bulk purchase window no longer go below the smallest or above the largest amount you can buy
- Buying a currency in bulk is no longer limited to 1 after a click on a unique item
- The vendor window no longer gives a blocked action error (MerchantFrame:SetSize) in combat when another addon has a button on it

### Changed (24.9)
- Krowi_Menu library updated to 2.3