local _, addon = ...
if addon.NotLoaded then return end

local isModern = addon.Util.IsModern

KrowiEVU_FilterButtonMixin = {}

-- Lookup table for loot filter text labels
local lootFilterTextMap = {}

local function InitializeLootFilterTextMap()
	lootFilterTextMap[LE_LOOT_FILTER_ALL] = addon.L['All']
	lootFilterTextMap[LE_LOOT_FILTER_BOE] = addon.L['Bind on Equip']
	lootFilterTextMap[LE_LOOT_FILTER_CLASS] = addon.L['All Specs']
	lootFilterTextMap[_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_SEARCH']] = addon.L['Search']
	lootFilterTextMap[_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_PETS']] = addon.L['Pets']
	lootFilterTextMap[_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_MOUNTS']] = addon.L['Mounts']
	lootFilterTextMap[_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_TOYS']] = addon.L['Toys']
	lootFilterTextMap[_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_TRANSMOG']] = addon.L['Appearances']
	lootFilterTextMap[_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_TRANSMOG_SETS']] = addon.L['Appearance Sets']
	lootFilterTextMap[_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_ILLUSIONS']] = addon.L['Illusions']
	lootFilterTextMap[_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_RECIPES']] = addon.L['Recipes']
	lootFilterTextMap[_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_HOUSING']] = addon.L['Housing']
	lootFilterTextMap[_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_CUSTOM']] = addon.L['Custom']
end

local function GetLootFilterText(lootFilter)
	if not next(lootFilterTextMap) then
		InitializeLootFilterTextMap()
	end
	return lootFilterTextMap[lootFilter]
end

-- Mixin Implementation

function KrowiEVU_FilterButtonMixin:OnLoad()
	-- Call parent mixin OnLoad if Modern
	if isModern then
		WowStyle1DropdownMixin.OnLoad(self)
	end

	self:SetFrameLevel(self:GetParent():GetFrameLevel() + 7)

	local config = {
		uniqueTag = 'KEVU_FILTERS',
		modern = isModern, -- Blizzard's menus on WoW Forever too
		callbacks = addon.MenuBuilder.BindCallbacks(self, {
			OnCheckboxSelect = 'OnCheckboxSelect',
			KeyEqualsText = 'KeyEqualsText',
			OnRadioSelect = 'OnRadioSelect',
			OnAllSelect = 'OnAllSelect',
		}),
		translations = addon.Util.L
	}

	-- Initialize MenuBuilder
	local menuBuilder = addon.MenuBuilder:New(config)
	self.menuBuilder = menuBuilder

	-- Set CreateMenu function directly on the instance
	menuBuilder.CreateMenu = function(mb)
		self:CreateMenu(mb:GetMenu())
	end

	-- Modern needs SetupMenuForModern
	if isModern then
		menuBuilder:SetupMenuForModern(self)
		self:OverrideText(GetLootFilterText(addon.Filters:GetFilter()))
	end
end

function KrowiEVU_FilterButtonMixin:OnMouseDown()
	if isModern then
		WowStyle1DropdownMixin.OnMouseDown(self)
	else
		PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
		UIMenuButtonStretchMixin.OnMouseDown(self)
		-- Show menu with horizontal and vertical offset
		self.menuBuilder:Show(self, 96, 15)
	end
end

function KrowiEVU_FilterButtonMixin:SetFilter(value)
	addon.Filters:SetFilter(value)
	if isModern then
		self:OverrideText(GetLootFilterText(value))
	else
		self:SetText(GetLootFilterText(value))
	end
end

-- Callbacks

function KrowiEVU_FilterButtonMixin:OnCheckboxSelect(filters, keys)
	addon.Util.WriteNestedKeys(filters, keys, not addon.Util.ReadNestedKeys(filters, keys))
	addon.Filters:SetFilter(addon.Filters:GetFilter())
end

function KrowiEVU_FilterButtonMixin:KeyEqualsText(filters, keys, value)
	return addon.Filters:GetFilter() == value
end

function KrowiEVU_FilterButtonMixin:OnRadioSelect(filters, keys, value)
	self:SetFilter(value)
end

function KrowiEVU_FilterButtonMixin:OnAllSelect(filters, keys, value)
	for index, _ in next, addon.Filters[keys .. 'Types'] do
		addon.Util.WriteNestedKeys(filters, {keys, index}, value)
	end
	addon.Filters:SetFilter(addon.Filters:GetFilter())
end

-- Menu Helpers

function KrowiEVU_FilterButtonMixin:CreateRadio(menu, text, filter)
	self.menuBuilder:CreateRadio(menu, text, _, _, filter)
end

function KrowiEVU_FilterButtonMixin:CreateSubmenuRadio(menu, text, filter)
	return self.menuBuilder:CreateSubmenuRadio(
		menu,
		text,
		function() return self.menuBuilder:KeyEqualsText(_, _, filter) end,
		function() self.menuBuilder:OnRadioSelect(_, _, filter) end
	)
end

function KrowiEVU_FilterButtonMixin:CreateCheckbox(menu, text, keys)
	self.menuBuilder:CreateCheckbox(menu, text, addon.Filters.db.profile, keys)
end

function KrowiEVU_FilterButtonMixin:CreateSelectDeselectAllButtons(menu, filters, filterType)
	self.menuBuilder:CreateSelectDeselectAllButtons(menu, filters, filterType)
end

-- One bound of the item level range ('MinItemLevel' or 'MaxItemLevel'): Off, the value when one is set, and Set custom with
-- the number box the options button uses for custom rows (#107)
function KrowiEVU_FilterButtonMixin:CreateItemLevelSubmenu(menu, text, prompt, key)
	local mb = self.menuBuilder
	local submenu = mb:CreateSubmenuButton(menu, text)
	mb:CreateCustomRadio(submenu, OFF, -- Blizzard's Off of its settings (Krowi, 2026-11-27)
		function()
			return addon.Filters.db.profile.Gear[key] == 0
		end,
		function()
			addon.Filters:SetItemLevelBound(key, 0)
		end
	)
	local value = addon.Filters.db.profile.Gear[key]
	if value > 0 then
		mb:CreateCustomRadio(submenu, tostring(value),
			function()
				return addon.Filters.db.profile.Gear[key] == value
			end,
			function()
				addon.Filters:SetItemLevelBound(key, value)
			end
		)
	end
	mb:CreateDivider(submenu)
	mb:CreateButtonAndAdd(submenu, addon.L['Set custom'], function()
		LibStub('Krowi_PopupDialog_2').ShowNumericInput({
			Text = prompt,
			Min = 0,
			Max = 9999,
			Default = addon.Filters.db.profile.Gear[key],
			Callback = function(newValue)
				addon.Filters:SetItemLevelBound(key, newValue)
			end
		})
	end)
	mb:AddChildMenu(menu, submenu)
end

-- Menu Creation

function KrowiEVU_FilterButtonMixin:CreateMenu(menu)
	local mb = self.menuBuilder

	mb:CreateTitle(menu, addon.L['Default filters'])

	-- Class/Spec filters (Mainline only)
	if isModern then
		local className = UnitClass('player')
		local classButton = mb:CreateSubmenuButton(menu, className)
		local sex = UnitSex('player')
		local numSpecs = GetNumSpecializations()

		for i = 1, numSpecs do
			local _, name = C_SpecializationInfo.GetSpecializationInfo(i, nil, nil, nil, sex)
			local filter = LE_LOOT_FILTER_SPEC1 + i - 1
			self:CreateRadio(classButton, name, filter)
		end
		self:CreateRadio(classButton, addon.L['All Specs'], LE_LOOT_FILTER_CLASS)
		mb:AddChildMenu(menu, classButton)

		self:CreateRadio(menu, addon.L['Bind on Equip'], LE_LOOT_FILTER_BOE)
	end

	self:CreateRadio(menu, addon.L['All'], LE_LOOT_FILTER_ALL)

	mb:CreateDivider(menu)

	self:CreateRadio(menu, addon.L['Search'], _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_SEARCH'])

	mb:CreateDivider(menu)

	-- Only show section
	mb:CreateTitle(menu, addon.L['Only show'])

	if isModern then
		self:CreateRadio(menu, addon.L['Pets'], _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_PETS'])
	end
	self:CreateRadio(menu, addon.L['Mounts'], _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_MOUNTS'])
	self:CreateRadio(menu, addon.L['Toys'], _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_TOYS'])

	-- Appearances submenu with armor/weapon filters
	local appearances = self:CreateSubmenuRadio(menu, addon.L['Appearances'], _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_TRANSMOG'])
	mb:CreateTitle(appearances, C_Item.GetItemClassInfo(4)) -- Armor
	for _, index in ipairs(addon.Filters.ArmorIndices) do
		local text = C_Item.GetItemSubClassInfo(4, index)
		self:CreateCheckbox(appearances, text, {'OnlyShow', 'Armor', index})
	end
	mb:CreateDivider(appearances)
	self:CreateSelectDeselectAllButtons(appearances, addon.Filters.db.profile.OnlyShow, 'Armor')
	mb:CreateDivider(appearances)
	mb:CreateTitle(appearances, C_Item.GetItemClassInfo(2)) -- Weapons
	for _, index in ipairs(addon.Filters.WeaponIndices) do
		local text = C_Item.GetItemSubClassInfo(2, index)
		self:CreateCheckbox(appearances, text, {'OnlyShow', 'Weapon', index})
	end
	mb:CreateDivider(appearances)
	self:CreateSelectDeselectAllButtons(appearances, addon.Filters.db.profile.OnlyShow, 'Weapon')
	mb:AddChildMenu(menu, appearances)

	if isModern then
		self:CreateRadio(menu, addon.L['Appearance Sets'], _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_TRANSMOG_SETS'])
		self:CreateRadio(menu, addon.L['Illusions'], _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_ILLUSIONS'])
	end
	self:CreateRadio(menu, addon.L['Recipes'], _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_RECIPES'])
	if addon.Util.IsMainline then -- No housing on WoW Forever
		self:CreateRadio(menu, addon.L['Housing'], _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_HOUSING'])
	end

	-- Custom filter section
	local custom = self:CreateSubmenuRadio(menu, addon.L['Custom'], _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_CUSTOM'])
	if isModern then
		self:CreateCheckbox(custom, addon.L['Pets'], {'Custom', 'Pets'})
	end
	self:CreateCheckbox(custom, addon.L['Mounts'], {'Custom', 'Mounts'})
	self:CreateCheckbox(custom, addon.L['Toys'], {'Custom', 'Toys'})

	-- Custom Appearances submenu
	local customAppearances = mb:CreateSubmenuButton(custom, addon.L['Appearances'])
	mb:CreateTitle(customAppearances, C_Item.GetItemClassInfo(4)) -- Armor
	for _, index in ipairs(addon.Filters.ArmorIndices) do
		local text = C_Item.GetItemSubClassInfo(4, index)
		self:CreateCheckbox(customAppearances, text, {'Custom', 'Armor', index})
	end
	mb:CreateDivider(customAppearances)
	self:CreateSelectDeselectAllButtons(customAppearances, addon.Filters.db.profile.Custom, 'Armor')
	mb:CreateDivider(customAppearances)
	mb:CreateTitle(customAppearances, C_Item.GetItemClassInfo(2)) -- Weapons
	for _, index in ipairs(addon.Filters.WeaponIndices) do
		local text = C_Item.GetItemSubClassInfo(2, index)
		self:CreateCheckbox(customAppearances, text, {'Custom', 'Weapon', index})
	end
	mb:CreateDivider(customAppearances)
	self:CreateSelectDeselectAllButtons(customAppearances, addon.Filters.db.profile.Custom, 'Weapon')
	mb:AddChildMenu(custom, customAppearances)

	if isModern then
		self:CreateCheckbox(custom, addon.L['Appearance Sets'], {'Custom', 'TransmogSets'})
		self:CreateCheckbox(custom, addon.L['Illusions'], {'Custom', 'Illusions'})
	end
	self:CreateCheckbox(custom, addon.L['Recipes'], {'Custom', 'Recipes'})
	if addon.Util.IsMainline then
		self:CreateCheckbox(custom, addon.L['Housing'], {'Custom', 'Housing'})
	end
	self:CreateCheckbox(custom, addon.L['Other'], {'Custom', 'Other'})
	mb:AddChildMenu(menu, custom)

	mb:CreateDivider(menu)

	-- Hide collected section
	mb:CreateTitle(menu, addon.L['Hide collected'])
	if isModern then
		self:CreateCheckbox(menu, addon.L['Pets'], {'HideCollected', 'Pets'})
	end
	self:CreateCheckbox(menu, addon.L['Mounts'], {'HideCollected', 'Mounts'})
	self:CreateCheckbox(menu, addon.L['Toys'], {'HideCollected', 'Toys'})
	self:CreateCheckbox(menu, addon.L['Appearances'], {'HideCollected', 'Transmog'})
	if isModern then
		self:CreateCheckbox(menu, addon.L['Appearance Sets'], {'HideCollected', 'TransmogSets'})
		self:CreateCheckbox(menu, addon.L['Illusions'], {'HideCollected', 'Illusions'})
	end
	self:CreateCheckbox(menu, addon.L['Recipes'], {'HideCollected', 'Recipes'})
	self:CreateCheckbox(menu, addon.L['Recipes my other characters know'], {'HideCollected', 'RecipesOtherCharacters'})
	if addon.Util.IsMainline then
		self:CreateCheckbox(menu, addon.L['Housing'], {'HideCollected', 'Housing'})
	end
	self:CreateCheckbox(menu, addon.L['Other'], {'HideCollected', 'Other'}) -- Items in no category that the game marks Already known (#62)
	-- Collected items the options above leave in the list, marked; nil until the first click follows Already Known. The custom
	-- color is picked in the options window (Krowi_Menu has no color swatch)
	mb:CreateDivider(menu)
	mb:CreateTitle(menu, addon.L['Collected items'])
	mb:CreateCustomCheckbox(menu, addon.L['Mark collected items'],
		function()
			return addon.Filters:IsMarkCollectedOn()
		end,
		function()
			addon.Filters.db.profile.MarkCollected.Enabled = not addon.Filters:IsMarkCollectedOn()
			addon.Filters:SetFilter(addon.Filters:GetFilter())
			addon.Options.Window.RequestRefresh()
		end
	)
	for _, look in ipairs(addon.Filters.MarkLooks) do
		mb:CreateCustomRadio(menu, addon.L['MarkLook_' .. look],
			function()
				return addon.Filters.db.profile.MarkCollected.Look == look
			end,
			function()
				addon.Filters.db.profile.MarkCollected.Look = look
				addon.Filters:SetFilter(addon.Filters:GetFilter())
				addon.Options.Window.RequestRefresh()
			end
		)
	end

	mb:CreateDivider(menu)

	-- Gear section: weapons and armor, under every filter
	mb:CreateTitle(menu, addon.L['Gear'])
	self:CreateCheckbox(menu, addon.L['Only usable items'], {'Gear', 'UsableOnly'})
	self:CreateCheckbox(menu, addon.L['Hide sub-optimal armor'], {'Gear', 'HideSubOptimalArmor'})
	local minQuality = mb:CreateSubmenuButton(menu, addon.L['Minimum quality'])
	for _, quality in ipairs({0, 2, 3, 4}) do -- None, Uncommon, Rare, Epic
		mb:CreateCustomRadio(minQuality, quality == 0 and NONE or _G['ITEM_QUALITY' .. quality .. '_DESC'],
			function()
				return addon.Filters.db.profile.Gear.MinQuality == quality
			end,
			function()
				addon.Filters.db.profile.Gear.MinQuality = quality
				addon.Filters:SetFilter(addon.Filters:GetFilter())
			end
		)
	end
	mb:AddChildMenu(menu, minQuality)
	if addon.Filters.ItemLevelShown then -- Not on Classic Era and TBC Anniversary, which show no item levels (#107)
		self:CreateItemLevelSubmenu(menu, addon.L['Minimum item level'], addon.L['Enter the minimum item level'], 'MinItemLevel')
		self:CreateItemLevelSubmenu(menu, addon.L['Maximum item level'], addon.L['Enter the maximum item level'], 'MaxItemLevel')
	end

	mb:CreateDivider(menu)

	-- Sort section: the order of the list after the filters (#55)
	mb:CreateTitle(menu, addon.L['Sort by'])
	for _, by in ipairs(addon.Filters.SortKeys) do
		mb:CreateCustomRadio(menu, addon.L['Sort_' .. by],
			function()
				return addon.Filters.db.profile.Sort.By == by
			end,
			function()
				addon.Filters.db.profile.Sort.By = by
				addon.Filters:SetFilter(addon.Filters:GetFilter())
			end
		)
	end
	self:CreateCheckbox(menu, addon.L['Reverse order'], {'Sort', 'Reverse'})
end

-- The filter a vendor window opens with: a search that is kept, else the remembered filter, else the default one.
-- Runs before the search box's own OnShow hook, which clears a search that is not kept
function KrowiEVU_FilterButtonMixin:OnVendorOpened()
	local search = _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_SEARCH']
	local keepSearch = addon.Filters:GetFilter() == search and KrowiEVU_SearchBox:KeepsSearch()
	local lastFilter = addon.Options.db.profile.RememberFilter and KrowiEVU_Filters and KrowiEVU_Filters.LastFilter
	if lastFilter == search then -- Saved by 24.9 and older
		lastFilter = nil
	end
	local filter = lastFilter or (isModern and GetMerchantFilter() or LE_LOOT_FILTER_ALL)
	KrowiEVU_SearchBox:SetPreviousFilter(filter)
	if keepSearch then
		addon.Filters:SetFilter(search)
	elseif lastFilter or not isModern then
		addon.Filters:SetFilter(filter)
	else
		addon.Filters:SyncFilter()
	end
	local text = GetLootFilterText(addon.Filters:GetFilter())
	if isModern then
		self:OverrideText(text)
	else
		self:SetText(text)
	end
end

-- Hooks

if isModern then
	hooksecurefunc('ResetSetMerchantFilter', function()
		KrowiEVU_FilterButton:OnVendorOpened()
	end)
else
	MerchantFrame:HookScript('OnShow', function()
		KrowiEVU_FilterButton:OnVendorOpened()
	end)
end