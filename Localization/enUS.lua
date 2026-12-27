local _, addon = ...
local L = addon.Localization.NewDefaultLocale()

KrowiEVU.PluginsApi:LoadPluginLocalization(L)

-- [[ Everything after this line is automatically generated from CurseForge and is not meant for manual edit - SOURCETOKEN - AUTOGENTOKEN ]] --

-- [[ Exported at 2026-12-04 08-10-13 ]] --
L["Are you sure you want to hide the options button?"] = [=[Are you sure you want to hide the options button?
The options button can be shown again via {gameMenu} {arrow} {interface} {arrow} {addOns} {arrow} {addonName} {arrow} {general} {arrow} {options}]=]
L["Arsenals"] = true
L["Both"] = true
L["Bulk Purchase"] = true
L["Bulk purchase confirmation"] = "Buy %d × %s?"
L["Buy"] = true
L["Collected items"] = true
L["Columns"] = true
L["Columns first"] = true
L["Custom"] = true
L["Custom color Desc"] = "Sets the color collected items are marked in when the look is Custom color."
L["Default filters"] = true
L["Deselect All"] = true
L["Direction"] = true
L["Enable bulk purchase"] = true
L["Enable bulk purchase Desc"] = "Shift-click a vendor item to open the bulk purchase window."
L["Ensembles"] = true
L["Enter housing quantity"] = "Enter housing quantity (1-999):"
L["Enter number of columns"] = "Enter number of columns (2-99):"
L["Enter number of rows"] = "Enter number of rows (1-99):"
L["Enter the maximum item level"] = "Enter the maximum item level (0 is off):"
L["Enter the minimum item level"] = "Enter the minimum item level (0 is off):"
L["Filters"] = true
L["ForeverGamepadNotLoaded"] = "Extended Vendor UI does not work with WoW Forever's gamepad interface, so it is not loaded. To use it, turn off the gamepad interface on the Gamepad page of the game options and type /reload."
L["ForeverGamepadReload"] = "WoW Forever's gamepad interface is on, which Extended Vendor UI does not work with. Type /reload to get Blizzard's vendor window."
L["Gear"] = true
L["Gold total"] = true
L["Have"] = true
L["Hide collected"] = true
L["Hide currencies you have none of"] = true
L["Hide sub-optimal armor"] = true
L["Housing"] = true
L["Housing Quantity"] = true
L["Icon Left click"] = "Open Merchant Window Options"
L["Icon Right click"] = "Open Options"
L["Illusions"] = "Illusions (experimental)"
L["Make Window Movable"] = true
L["Make Window Movable Desc"] = "Lets you drag the vendor window by its background to a place of your choice. Blizzard's other windows still open beside its old place."
L["Mark collected items"] = true
L["Mark collected items Desc"] = "Marks the collected items that the Hide collected options leave in the vendor list. On by default while Already Known is loaded."
L["Mark color"] = "Color"
L["Mark look"] = "Look"
L["Mark look Desc"] = "Sets how collected items are marked: in color (green, or Already Known's own color and gray setting while it is loaded), gray like a known heirloom, or in a color you pick."
L["MarkLook_Color"] = "Color"
L["MarkLook_Custom"] = "Custom color"
L["MarkLook_Gray"] = "Gray"
L["Max"] = true
L["Maximum item level"] = true
L["Maximum purchase"] = true
L["Minimum item level"] = true
L["Minimum quality"] = true
L["Mounts"] = true
L["Movable"] = true
L["Moved by other addon"] = "{addon} moves the vendor window. Its own settings decide whether it can be dragged."
L["Need"] = true
L["Nothing to repair"] = true
L["Only show"] = true
L["Only usable items"] = true
L["Options button"] = true
L["Options Desc"] = "Open the options that are also available from the options button in the merchant window."
L["Other"] = true
L["Partial stack"] = true
L["Pets"] = true
L["Plugin_CanIMogIt_Desc"] = [=[This plugin fixes the overlay icons on vendor items when different filters are applied.

There are no options.]=]
L["Plugin_CanIMogIt_Name"] = "Can I Mog It"
L["Plugin_EllesmereUI_Desc"] = [=[This plugin gives the vendor items EllesmereUI's merchant skin and item levels.

There are no options.]=]
L["Plugin_EllesmereUI_ListModeNotLoaded"] = [=[Extended Vendor UI does not work with EllesmereUI's merchant list mode, so it is not loaded.

To use Extended Vendor UI, turn off Show As List in EllesmereUI's merchant options.]=]
L["Plugin_EllesmereUI_Name"] = "EllesmereUI"
L["Plugin_ElvUI_Desc"] = [=[Each of the options below is controlled by ElvUI and is purely informational.

To change these, go to Game Menu -> ElvUI -> Skins and check the desired options. See each option below for what to check.
]=]
L["Plugin_ElvUI_Name"] = "ElvUI"
L["Plugin_ElvUI_SkinMerchant"] = "Skin Merchant"
L["Plugin_ElvUI_SkinMerchant_Desc"] = [=[Applies the ElvUI skin to the Merchant Frame.
-> Blizzard + Merchant Frame]=]
L["Plugin_ElvUI_SkinMiscFrames"] = "Skin Misc Frames"
L["Plugin_ElvUI_SkinMiscFrames_Desc"] = [=[Applies the ElvUI skin to the Filter Menu and Options Menu.
-> Blizzard + Misc Frames]=]
L["Plugin_ElvUI_SkinTooltip"] = "Skin Tooltip"
L["Plugin_ElvUI_SkinTooltip_Desc"] = [=[Applies the ElvUI skin to the Tooltips.
-> Blizzard + Tooltip]=]
L["Plugin_GW2UI_Desc"] = [=[This plugin gives the vendor items GW2 UI's merchant skin.

There are no options.]=]
L["Plugin_GW2UI_Name"] = "GW2 UI"
L["Plugin_Scrap_Desc"] = [=[This plugin keeps Scrap's button inside the vendor window, next to the repair buttons, on the Classic clients.

There are no options.]=]
L["Plugin_Scrap_Name"] = "Scrap"
L["Plugin_TransmogLootHelper_Desc"] = [=[This plugin keeps Transmog Loot Helper's overlay icons on the vendor items up to date when the page, filter or search changes. It needs Transmog Loot Helper 12.1.5-02 or later.

There are no options.]=]
L["Plugin_TransmogLootHelper_Name"] = "Transmog Loot Helper"
L["Recipes"] = true
L["Recipes my other characters know"] = true
L["Remember Window Position"] = true
L["Remember Window Position Desc"] = "Opens the vendor window where you last moved it, also after a reload or logout, on all your characters. Without it, a moved window stays there until the next reload. Turning it off puts the window back where Blizzard places it."
L["RememberFilter"] = "Remember filter"
L["RememberSearch"] = "Remember search"
L["RememberSearchBetweenVendors"] = "Remember search between vendors"
L["Repair all items with guild money"] = true
L["Reset Position"] = true
L["Reset Position Desc"] = "Puts the vendor window back where Blizzard places it."
L["Reset Position other addon"] = "{addon} keeps a window it moved this session where it is until you reload."
L["Resize grip"] = "Resize"
L["Resize grip Desc"] = "Drag to add or remove columns and rows."
L["Reverse order"] = true
L["Rows"] = true
L["Rows first"] = true
L["Select All"] = true
L["Set custom"] = true
L["Show Hide option"] = "Show '{hide}' option"
L["Show Hide option Desc"] = "Show the '{hide}' option in the {optionsButton} drop down."
L["Show options button"] = true
L["Show options button Desc"] = "Show / hide the options button in the merchant window."
L["Show purchase confirmation"] = true
L["Show purchase confirmation Desc"] = "Show a confirmation dialog when buying more than one stack."
L["Sort by"] = true
L["Sort_GoldPrice"] = "Gold price"
L["Sort_Quality"] = "Quality"
L["Sort_TokenPrice"] = "Token price"
L["Sort_Vendor"] = "Vendor order"
L["Stack"] = true
L["Stack purchase"] = true
L["Stack size"] = true
L["Token Banner"] = true
L["Token Format"] = true
L["Toys"] = true
L["Vendor has"] = true
L["Window"] = true
L["You can afford"] = true
L["You can fit"] = true