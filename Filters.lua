local _, addon = ...
if addon.NotLoaded then return end
addon.Filters = {}
local filters = addon.Filters

_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_NEW_RANGE'] = 100
_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_PETS'] = 101
_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_MOUNTS'] = 102
_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_TOYS'] = 103
_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_TRANSMOG'] = 104
_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_RECIPES'] = 105
_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_TRANSMOG_SETS'] = 106
_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_ILLUSIONS'] = 107
_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_HOUSING'] = 108
_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_CUSTOM'] = 200
_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_SEARCH'] = 201

filters.ArmorTypes = {
	[0] = 'Generic',
	[1] = 'Cloth',
	[2] = 'Leather',
	[3] = 'Mail',
	[4] = 'Plate',
	[5] = 'Cosmetic',
	[6] = 'Shield',
}

filters.WeaponTypes = {
	[0] = 'OneHAxe',
	[1] = 'TwoHAxe',
	[2] = 'Bow',
	[3] = 'Gun',
	[4] = 'OneHMace',
	[5] = 'TwoHMace',
	[6] = 'Polearm',
	[7] = 'OneHSword',
	[8] = 'TwoHSword',
	[9] = addon.Util.IsMainline and 'Warglaives' or nil,
	[10] = 'Staff',
	[11] = 'Bearclaw',
	[12] = 'Catclaw',
	[13] = 'Fist',
	[14] = 'Generic',
	[15] = 'Dagger',
	[16] = 'Thrown',
	[18] = 'Crossbow',
	[19] = 'Wand',
	[20] = 'Fishingpole',
}

-- Create sorted index arrays for consistent ordering in UI
filters.ArmorIndices = {}
for index in next, filters.ArmorTypes do
	table.insert(filters.ArmorIndices, index)
end
table.sort(filters.ArmorIndices)

filters.WeaponIndices = {}
for index in next, filters.WeaponTypes do
	table.insert(filters.WeaponIndices, index)
end
table.sort(filters.WeaponIndices)

local defaults = {
	profile = {
		HideCollected = {
			Pets = false,
			Mounts = false,
			Toys = false,
			Transmog = false,
			TransmogSets = false,
			Illusions = false,
			Recipes = false,
			RecipesOtherCharacters = false,
			Housing = false,
			Other = false, -- Items in no category that the game marks Already known (#62)
		},
		Custom = {
			Pets = true,
			Mounts = true,
			Toys = true,
			Transmog = true,
			TransmogSets = true,
			Illusions = true,
			Recipes = true,
			Housing = true,
			Other = true,
			Armor = { --[[ Automatically generated ]] },
			Weapon = { --[[ Automatically generated ]] },
		},
		OnlyShow = {
			Armor = { --[[ Automatically generated ]] },
			Weapon = { --[[ Automatically generated ]] },
		},
		HousingQuantity = 1,
		Gear = { -- Weapons and armor, under every filter
			UsableOnly = false,
			HideSubOptimalArmor = false,
			MinQuality = 0, -- An Enum.ItemQuality value; 0 is off
			MinItemLevel = 0, -- 0 is off; Retail, WoW Forever and Mists only (#107)
			MaxItemLevel = 0, -- 0 is off
		},
		Sort = { -- The order of the list, at every vendor (#55)
			By = 'Vendor', -- One of filters.SortKeys
			Reverse = false,
		},
		MarkCollected = { -- Collected items stay in the list, marked (docs/work/2026-11-04-highlight-known)
			Enabled = nil, -- nil follows Already Known: on while it is loaded; the player's tick or untick is saved as a boolean
			Look = 'Color', -- One of filters.MarkLooks
			Color = { r = 0, g = 1, b = 0 }, -- For Look 'Custom'
		},
	}
}

for index, _ in next, filters.ArmorTypes do
	defaults.profile.Custom.Armor[index] = true
	defaults.profile.OnlyShow.Armor[index] = true
end
for index, _ in next, filters.WeaponTypes do
	defaults.profile.Custom.Weapon[index] = true
	defaults.profile.OnlyShow.Weapon[index] = true
end

-- [[ Active filter ]] --
-- The addon keeps the active filter itself. On Retail the server filter is set to the same value as well, so the server returns the same list as before.
local currentFilter
local listeners = {}

local function NotifyListeners(filter)
	for _, listener in next, listeners do
		listener(filter)
	end
end

function filters:GetFilter()
	if currentFilter then
		return currentFilter
	end
	if addon.Util.IsModern then
		return GetMerchantFilter()
	end
	return LE_LOOT_FILTER_ALL
end

function filters:SetFilter(filter)
	currentFilter = filter
	if addon.Util.IsModern then
		SetMerchantFilter(filter)
	end
	if filter and filter ~= _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_SEARCH'] then -- The search text is not saved, so Search is not remembered
		KrowiEVU_Filters = KrowiEVU_Filters or {}
		KrowiEVU_Filters.LastFilter = filter
	end
	NotifyListeners(filter)
end

-- Takes over the filter Blizzard's ResetSetMerchantFilter just set on Retail, without remembering it or telling the listeners, as before
function filters:SyncFilter()
	currentFilter = addon.Util.IsModern and GetMerchantFilter() or LE_LOOT_FILTER_ALL
end

function filters:RegisterListener(listener)
	tinsert(listeners, listener)
end

-- The vendor's real indices that pass the active filter and the gear options
function filters:BuildList(list)
	wipe(list)
	local lootFilter = self:GetFilter()
	self:PrepareGear()
	for i = 1, GetMerchantNumItems() do
		local itemId = GetMerchantItemID(i)
		local shown
		if itemId then
			shown = self:Validate(lootFilter, itemId, i) and self:ValidateGear(i, itemId)
		else -- A currency for sale: in no category, so only a search leaves it out
			shown = lootFilter ~= _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_SEARCH'] or self:ValidateSearch(nil, i)
		end
		if shown then
			tinsert(list, i)
		end
		if itemId then
			self.RecordRecipe(itemId)
		end
	end
	self:SortList(list)
	return list
end

-- [[ Sort ]] --
-- The order of the list after the filters (#55, Krowi's choices of 2026-10-29). Each key has a natural direction, which
-- Reverse flips: name A to Z, prices cheapest first, quality best first, the vendor's own order. An item without a value for
-- the key goes last either way, and ties keep the vendor's order.
filters.SortKeys = { 'Vendor', 'Name', 'GoldPrice', 'TokenPrice', 'Quality' }

local function GetCostKey(link)
	return link and (link:match('currency:%d+') or link:match('item:%d+'))
end

-- The tokens a vendor takes, as 'currency:<id>' or 'item:<id>', in the order they first appear in its full list: the token
-- banner's order and the Token price sort's. The full list, so a filter does not reorder the banner.
function filters:GetTokenOrder()
	local order = {}
	local seen = {}
	for index = 1, GetMerchantNumItems() do
		for costIndex = 1, GetMerchantItemCostInfo(index) or 0 do
			local _, _, link = GetMerchantItemCostItem(index, costIndex)
			local key = GetCostKey(link)
			if key and not seen[key] then
				seen[key] = true
				tinsert(order, key)
			end
		end
	end
	return order
end

local function GetSortValue(index, by)
	if by == 'TokenPrice' then
		local costs = {}
		for costIndex = 1, GetMerchantItemCostInfo(index) or 0 do
			local _, value, link = GetMerchantItemCostItem(index, costIndex)
			local key = GetCostKey(link)
			if key and value then
				costs[key] = (costs[key] or 0) + value
			end
		end
		return costs
	elseif by == 'Quality' then
		local itemId = GetMerchantItemID(index)
		return itemId and C_Item.GetItemQualityByID(itemId)
	end
	local info = addon.Gui.MerchantItemSlot.GetItemInfo(index)
	if by == 'Name' then
		return info and info.name
	end
	return info and info.price and info.price > 0 and info.price or nil -- GoldPrice: as the slot shows it, for its stack
end

-- -1 when a goes first, 1 when b does, 0 for a tie; nil goes last in both directions
local function CompareValues(a, b, reverse)
	if a == nil or b == nil then
		if a == b then
			return 0
		end
		return a == nil and 1 or -1
	end
	if a == b then
		return 0
	end
	return (a < b) ~= reverse and -1 or 1
end

local function CompareNames(a, b, reverse)
	if a == nil or b == nil then
		return CompareValues(a, b, reverse)
	end
	local result = strcmputf8i(a, b) -- Case-insensitive and in the client's alphabet
	if result == 0 then
		return 0
	end
	return (result < 0) ~= reverse and -1 or 1
end

-- Grouped by the first token in banner order that only one of the two costs, cheapest first among those that cost it; items
-- without a token cost last
local function CompareTokens(a, b, reverse, order)
	for _, key in ipairs(order) do
		local result = CompareValues(a[key], b[key], reverse)
		if result ~= 0 then
			return result
		end
	end
	return 0
end

function filters:SortList(list)
	local by, reverse = self.db.profile.Sort.By, self.db.profile.Sort.Reverse and true or false
	if by == 'Vendor' or not by then
		if reverse then
			for i = 1, math.floor(#list / 2) do
				list[i], list[#list - i + 1] = list[#list - i + 1], list[i]
			end
		end
		return
	end
	local values = {}
	local waiting
	for _, index in ipairs(list) do
		values[index] = GetSortValue(index, by)
		-- A name or quality is missing until the item's data has arrived: ask for it and sort again then, so the order settles
		-- as the window opens and not after a purchase, when a second click on the slot would buy another item (taint review
		-- of 2026-10-29). Only for data not cached yet, or an item without a quality would ask forever.
		local itemId = values[index] == nil and (by == 'Name' or by == 'Quality') and GetMerchantItemID(index)
		if itemId and not C_Item.IsItemDataCachedByID(itemId) then
			C_Item.RequestLoadItemDataByID(itemId)
			waiting = true
		end
	end
	if waiting then
		addon.Gui.MerchantItemSlot.WaitForItemInfo()
	end
	local order = by == 'TokenPrice' and self:GetTokenOrder()
	table.sort(list, function(a, b)
		local result
		if by == 'Name' then
			result = CompareNames(values[a], values[b], reverse)
		elseif by == 'Quality' then
			result = CompareValues(values[a], values[b], not reverse) -- Best first
		elseif by == 'TokenPrice' then
			result = CompareTokens(values[a], values[b], reverse, order)
		else
			result = CompareValues(values[a], values[b], reverse)
		end
		if result ~= 0 then
			return result < 0
		end
		return a < b
	end)
end

-- [[ Gear ]] --
-- The armor proficiency spells, best first, with the armor subclass each allows (Cloth 1, Leather 2, Mail 3, Plate 4)
local ARMOR_PROFICIENCIES = {
	{ Spell = 750, SubClass = 4 }, -- Plate Mail
	{ Spell = 8737, SubClass = 3 }, -- Mail
	{ Spell = 9077, SubClass = 2 }, -- Leather
}

local bestArmorSubClass
-- Once per list: the best armor the character can wear, or nil for cloth only, when the sub-optimal check has nothing to hide
function filters:PrepareGear()
	bestArmorSubClass = nil
	if not self.db.profile.Gear.HideSubOptimalArmor then
		return
	end
	for _, proficiency in ipairs(ARMOR_PROFICIENCIES) do
		if C_SpellBook.IsSpellKnown(proficiency.Spell) then
			bestArmorSubClass = proficiency.SubClass
			return
		end
	end
end

function filters:GetBestArmorSubClass()
	return bestArmorSubClass
end

-- The clients that show item levels to the player; Classic Era and TBC Anniversary have them in the data only (#107)
filters.ItemLevelShown = addon.Util.IsModern or addon.Util.IsMistsClassic

-- The item level the vendor sells (a vendor's link carries its upgrade and difficulty), or nil while it is not loaded
function filters.GetMerchantItemLevel(index)
	local link = GetMerchantItemLink(index)
	return link and C_Item.GetDetailedItemLevelInfo(link) or nil
end

local function IsItemLevelRangeOn(gear)
	return filters.ItemLevelShown and (gear.MinItemLevel > 0 or gear.MaxItemLevel > 0)
end

-- Outside the item level range; each bound is optional, 0 is off
function filters:IsOutsideItemLevelRange(index)
	local gear = self.db.profile.Gear
	if not IsItemLevelRangeOn(gear) then
		return false
	end
	local itemLevel = self.GetMerchantItemLevel(index)
	if not itemLevel then
		-- Kept for now; the list is built again when the item's data arrives, as for the sorts
		local itemId = GetMerchantItemID(index)
		if itemId then
			C_Item.RequestLoadItemDataByID(itemId)
		end
		addon.Gui.MerchantItemSlot.WaitForItemInfo()
		return false
	end
	return (gear.MinItemLevel > 0 and itemLevel < gear.MinItemLevel) or (gear.MaxItemLevel > 0 and itemLevel > gear.MaxItemLevel)
end

-- Writes one bound ('MinItemLevel' or 'MaxItemLevel'); the other moves along when the range would be inverted, then the list is built again
function filters:SetItemLevelBound(key, value)
	local gear = self.db.profile.Gear
	gear[key] = value
	if value > 0 then
		if key == 'MinItemLevel' and gear.MaxItemLevel > 0 and gear.MaxItemLevel < value then
			gear.MaxItemLevel = value
		elseif key == 'MaxItemLevel' and gear.MinItemLevel > value then
			gear.MinItemLevel = value
		end
	end
	self:SetFilter(self:GetFilter())
end

-- Weapons and armor only; an item whose data is not loaded yet stays in the list
function filters:ValidateGear(index, itemId)
	local gear = self.db.profile.Gear
	if not (gear.UsableOnly or gear.HideSubOptimalArmor or gear.MinQuality > 0 or IsItemLevelRangeOn(gear)) then
		return true
	end
	local _, _, _, equipLoc, _, classId, subClassId = C_Item.GetItemInfoInstant(itemId)
	if classId ~= Enum.ItemClass.Armor and classId ~= Enum.ItemClass.Weapon then
		return true
	end
	if gear.UsableOnly then
		local info = addon.Gui.MerchantItemSlot.GetItemInfo(index)
		if info and info.name and not info.isUsable then
			return false
		end
	end
	-- Cloth, leather and mail worn on the body; a cloak is cloth for everyone
	if bestArmorSubClass and classId == Enum.ItemClass.Armor and subClassId >= 1 and subClassId < bestArmorSubClass and equipLoc ~= 'INVTYPE_CLOAK' then
		return false
	end
	if gear.MinQuality > 0 then
		local quality = C_Item.GetItemQualityByID(itemId)
		if quality and quality < gear.MinQuality then
			return false
		end
	end
	if self:IsOutsideItemLevelRange(index) then
		return false
	end
	return true
end

function filters:Load()
	self.db = LibStub('AceDB-3.0'):New('KrowiEVU_Filters', defaults, true)
end

function filters:Validate(lootFilter, itemId, index)
	if lootFilter == _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_PETS'] then
		return self:ValidatePetsOnly(itemId)
    elseif lootFilter == _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_MOUNTS'] then
		return self:ValidateMountsOnly(itemId)
    elseif lootFilter == _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_TOYS'] then
		return self:ValidateToysOnly(itemId)
    elseif lootFilter == _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_TRANSMOG'] then
		return self:ValidateTransmogOnly(itemId)
    elseif lootFilter == _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_TRANSMOG_SETS'] then
		return self:ValidateTransmogSetOnly(itemId)
	elseif lootFilter == _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_ILLUSIONS'] then
		return self:ValidateIllusionOnly(itemId)
    elseif lootFilter == _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_RECIPES'] then
		return self:ValidateRecipesOnly(itemId)
    elseif lootFilter == _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_HOUSING'] then
		return self:ValidateHousingOnly(itemId)
    elseif lootFilter == _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_CUSTOM'] then
		return self:ValidateCustom(itemId)
    elseif lootFilter == _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_SEARCH'] then
		return self:ValidateSearch(itemId, index)
	else
		if self.IsPet(itemId) and addon.Filters.db.profile.HideCollected.Pets then
			return not self.IsPetCollected(itemId)
		end

		if self.IsMount(itemId) and addon.Filters.db.profile.HideCollected.Mounts then
			return not self.IsMountCollected(itemId)
		end

		if self.IsToy(itemId) and addon.Filters.db.profile.HideCollected.Toys then
			return not self.IsToyCollected(itemId)
		end

		if self.IsTransmog(itemId) and addon.Filters.db.profile.HideCollected.Transmog then
			return not self.IsTransmogCollected(itemId)
		end

		if self.IsTransmogSet(itemId) and addon.Filters.db.profile.HideCollected.TransmogSets then
			return not self.IsTransmogSetCollected(itemId)
		end

		if self.IsIllusion(itemId) and addon.Filters.db.profile.HideCollected.Illusions then
			return not self.IsIllusionCollected(itemId)
		end

		if self.IsRecipe(itemId) and self.IsRecipeHidden(itemId) then
			return false
		end

		if self.IsHousing(itemId) and addon.Filters.db.profile.HideCollected.Housing then
			return not self.IsHousingCollected(itemId)
		end

		if addon.Filters.db.profile.HideCollected.Other and self.IsOther(itemId) and self.IsKnown(itemId) then
			return false
		end
	end

	return true
end

-- [[ Already known ]] --
-- Whether the game marks an item Already known (filters.IsKnownLine) on its own tooltip, for Hide collected Recipes, Illusions
-- and Other (#62). Retail and Forever read C_TooltipInfo, the Classic clients, which have no C_TooltipInfo item getters, a
-- hidden tooltip of the addon's own. Both inline the item a recipe makes, whose lines must not count (GetNestedLines).
local canReadTooltipInfo = C_TooltipInfo and C_TooltipInfo.GetItemByID and true or false

-- No template: GameTooltipTemplate's OnLoad keeps Blizzard's shared ShoppingTooltip1 and 2 on the tooltip and its OnHide
-- hides and resets them (classic GameTooltipTemplate.lua:3-6, GameTooltip.lua GameTooltip_OnHide), from addon code (taint
-- review of 2026-11-04). Without one no Blizzard script runs, and the engine adds the lines as <name>TextLeft<n> itself.
local scanTooltip
local function GetScanTooltip()
	if not scanTooltip then
		scanTooltip = CreateFrame('GameTooltip', addon.Metadata.Prefix .. '_ScanTooltip')
		scanTooltip:AddFontStrings(scanTooltip:CreateFontString('$parentTextLeft1', nil, 'GameTooltipText'),
			scanTooltip:CreateFontString('$parentTextRight1', nil, 'GameTooltipText'))
	end
	scanTooltip:SetOwner(UIParent, 'ANCHOR_NONE') -- Never anchored, so never seen
	return scanTooltip
end

-- The item's tooltip as { Text, Type } lines (Type only where C_TooltipInfo is read), or nil when it cannot be read yet: item
-- data not cached (asked for, and the list is built again when it arrives, as the sorts do), a secret line (12.x) or a scan
-- that drew no line
function filters.GetTooltipLines(itemId)
	if not C_Item.IsItemDataCachedByID(itemId) then
		C_Item.RequestLoadItemDataByID(itemId)
		addon.Gui.MerchantItemSlot.WaitForItemInfo()
		return nil
	end
	local lines = {}
	if canReadTooltipInfo then
		local tooltipInfo = C_TooltipInfo.GetItemByID(itemId)
		if not tooltipInfo then
			return nil
		end
		for _, line in ipairs(tooltipInfo.lines) do
			if issecretvalue and issecretvalue(line.leftText) then
				return nil
			end
			tinsert(lines, { Text = line.leftText, Type = line.type })
		end
		return lines
	end
	local tooltip = GetScanTooltip()
	tooltip:ClearLines()
	tooltip:SetItemByID(itemId)
	local name = tooltip:GetName()
	for i = 1, tooltip:NumLines() do
		local fontString = _G[name .. 'TextLeft' .. i]
		tinsert(lines, { Text = fontString and fontString:GetText() })
	end
	tooltip:Hide() -- Shown by SetItemByID; it has no scripts, so this only keeps it out of the way
	if #lines == 0 then
		return nil -- Not taken for "not known": the recipe record keeps what it had (code review of 2026-11-04)
	end
	return lines
end

-- The lines of the item shown inside a tooltip (the item a recipe makes) as first and last index, or nil when there is none.
-- C_TooltipInfo starts it with a NestedBlock line and follows it with the recipe's own lines from its Use: Teaches you line
-- (ItemSpellTriggerLearn); the item made can have such a line too (a mount, a pet, a toy), so it ends before the last one
-- (/kevutest, Retail 12.1.5, 2026-11-04, Recipe: Loa's Gathering: ItemName, ItemBinding, NestedBlock, "\nLoa's Gathering",
-- its Use line, then the recipe's Teaches you line, reagents, Requires, Already known). The Classic clients start it with a
-- line break and end it with the tooltip (Already Known #19, TBC 2.5.5: "Already known", then "Use: Teaches you how to make
-- a Rage Potion.", then "\nRage Potion", its own lines to the end; /kevutest, Mists 5.5.4 and Era 1.15.9, 2026-11-04: the
-- same order, Requires and Teaches you above "\nWhitecrest Gumbo"). Without a Teaches you line after the NestedBlock line
-- the rest of the tooltip is left out, so a known item reads as not known and stays shown, never the other way round.
function filters.GetNestedLines(lines)
	local first
	for i = 2, #lines do
		local line = lines[i]
		if canReadTooltipInfo and line.Type == Enum.TooltipDataLineType.NestedBlock
			or not canReadTooltipInfo and line.Text and line.Text:sub(1, 1) == '\n' then
			first = i
			break
		end
	end
	if not first then
		return
	end
	if canReadTooltipInfo then
		for i = #lines, first + 1, -1 do
			if lines[i].Type == Enum.TooltipDataLineType.ItemSpellTriggerLearn then
				return first, i - 1
			end
		end
	end
	return first, #lines
end

-- The game writes Already known with more than one string (GlobalStrings.db2, 2026-11-18): ITEM_SPELL_KNOWN "Already known"
-- and ERR_COSMETIC_KNOWN (Retail only) "Already Known" (#126). A line counts when it is one of them, case ignored;
-- string.lower folds only ASCII, so other letters must match exactly, as before. USED, also "Already Known" in English, is
-- the trainer filter's label and may be a looser word in other languages, so it is left out (Krowi, 2026-11-18)
local knownTexts, knownLengths = {}, {}
for _, text in next, { ITEM_SPELL_KNOWN, ERR_COSMETIC_KNOWN } do
	if type(text) == 'string' then
		knownTexts[text:lower()] = true
		knownLengths[#text] = true -- string.lower keeps the length; most lines are skipped before a lower-cased copy is made
	end
end

function filters.IsKnownLine(text)
	if type(text) ~= 'string' or issecretvalue and issecretvalue(text) then -- A secret string errors when compared (12.x)
		return false
	end
	return knownLengths[#text] and knownTexts[text:lower()] or false
end

-- Known, and whether the tooltip could be read at all
function filters.IsKnown(itemId)
	local lines = filters.GetTooltipLines(itemId)
	if not lines then
		return false, false
	end
	local first, last = filters.GetNestedLines(lines)
	for i, line in ipairs(lines) do
		if filters.IsKnownLine(line.Text) and not (first and i >= first and i <= last) then
			return true, true
		end
	end
	return false, true
end

-- In none of the categories, as ValidateCustom ends: what Hide collected, Other and Custom, Other take
function filters.IsOther(itemId)
	return not (filters.IsPet(itemId) or filters.IsMount(itemId) or filters.IsToy(itemId) or filters.IsTransmog(itemId)
		or filters.IsTransmogSet(itemId) or filters.IsIllusion(itemId) or filters.IsRecipe(itemId) or filters.IsHousing(itemId))
end

-- [[ Mark collected ]] --
-- Whether an item is collected by its category's own check, the one Hide collected uses, in Validate's order; an item in no
-- category by the Already known line. Reads only, whatever the Hide collected switches say. The categories a client lacks
-- (pets, sets, illusions and housing on the Classic clients) return false from their Is<Category> there, so those items
-- count through the Already known line, as Other does.
function filters.IsCollected(itemId)
	if filters.IsPet(itemId) then
		return filters.IsPetCollected(itemId) and true or false
	elseif filters.IsMount(itemId) then
		return filters.IsMountCollected(itemId) and true or false
	elseif filters.IsToy(itemId) then
		return filters.IsToyCollected(itemId) and true or false
	elseif filters.IsTransmog(itemId) then
		return filters.IsTransmogCollected(itemId) and true or false
	elseif filters.IsTransmogSet(itemId) then
		return filters.IsTransmogSetCollected(itemId) and true or false
	elseif filters.IsIllusion(itemId) then
		return filters.IsIllusionCollected(itemId) and true or false
	elseif filters.IsRecipe(itemId) then
		return (filters.IsRecipeCollected(itemId))
	elseif filters.IsHousing(itemId) then
		return filters.IsHousingCollected(itemId) and true or false
	end
	return (filters.IsKnown(itemId))
end

-- The saved choice, or while there is none, on exactly when Already Known is loaded: its players saw its vendor tint on
-- the grid up to 22.2 (Krowi, 2026-11-25)
function filters:IsMarkCollectedOn()
	local enabled = self.db.profile.MarkCollected.Enabled
	if enabled == nil then
		return C_AddOns.IsAddOnLoaded('AlreadyKnown')
	end
	return enabled
end

-- How a collected item is marked (Krowi, 2026-11-25): Color tints it green, or in Already Known's own color and gray setting
-- while it is loaded; Gray is Blizzard's look for a known heirloom; Custom tints it in the player's color
filters.MarkLooks = {'Color', 'Gray', 'Custom'}

-- The mark's color and whether the icon turns gray, or nil for Gray. Already Known's settings are its global
-- AlreadyKnownSettings, read only; green and not gray are its defaults (AlreadyKnown.lua:24-31)
function filters:GetMarkColor()
	local markCollected = self.db.profile.MarkCollected
	if markCollected.Look == 'Gray' then
		return nil
	elseif markCollected.Look == 'Custom' then
		local color = markCollected.Color
		return color.r, color.g, color.b, false
	end
	local settings = C_AddOns.IsAddOnLoaded('AlreadyKnown') and _G['AlreadyKnownSettings']
	settings = type(settings) == 'table' and settings
	if settings and type(settings.r) == 'number' and type(settings.g) == 'number' and type(settings.b) == 'number' then
		return settings.r, settings.g, settings.b, settings.monochrome and true or false
	end
	return 0, 1, 0, false
end

if addon.Util.IsModern then -- Pets
	function filters:ValidatePetsOnly(itemId)
		if not self.IsPet(itemId) then
			return false
		end
		if addon.Filters.db.profile.HideCollected.Pets then
			return not self.IsPetCollected(itemId)
		end
		return true
	end

	function filters.IsPet(itemId)
		if itemId == 22200 or itemId == 22235 then -- Silver Shafted Arrow and Truesilver Shafted Arrow is classified as a pet but works differntly by adding a pet to another player, not yourself
			return false
		end
		local classId, subclassId = select(6, C_Item.GetItemInfoInstant(itemId))
		if classId ~= Enum.ItemClass.Miscellaneous or subclassId ~= Enum.ItemMiscellaneousSubclass.CompanionPet then
			return false
		end

		local name = C_PetJournal.GetPetInfoByItemID(itemId)
		return name ~= nil
	end

	function filters.IsPetCollected(itemId)
		return (C_PetJournal.GetNumCollectedInfo((select(13, C_PetJournal.GetPetInfoByItemID(itemId))))) ~= 0
	end
else
	function filters.IsPet(itemId)
		return false
	end

	function filters.IsPetCollected(itemId)
		return false
	end
end

do -- Mounts
	function filters:ValidateMountsOnly(itemId)
		if not self.IsMount(itemId) then
			return false
		end
		if addon.Filters.db.profile.HideCollected.Mounts then
			return not self.IsMountCollected(itemId)
		end
		return true
	end

	function filters.IsMount(itemId)
		if itemId == 37011 then -- Magic Broom is classified as a mount but can't be learned
			return false
		end
		local classId, subclassId = select(6, C_Item.GetItemInfoInstant(itemId))
		return classId == Enum.ItemClass.Miscellaneous and subclassId == Enum.ItemMiscellaneousSubclass.Mount
	end

	function filters.IsMountCollected(itemId)
		local mountId = C_MountJournal.GetMountFromItem(itemId)
		if mountId then
			return (select(11, C_MountJournal.GetMountInfoByID(mountId)))
		end
	end
end

do -- Toys
	function filters:ValidateToysOnly(itemId)
		if not self.IsToy(itemId) then
			return false
		end
		if addon.Filters.db.profile.HideCollected.Toys then
			return not self.IsToyCollected(itemId)
		end
		return true
	end

	function filters.IsToy(itemId)
		itemId = C_ToyBox.GetToyInfo(itemId)
		return itemId ~= nil
	end

	function filters.IsToyCollected(itemId)
		return PlayerHasToy(itemId)
	end
end

do -- Transmog
	function filters:ValidateTransmogOnly(itemId)
		if not self.IsTransmog(itemId) then
			return false
		end
		if addon.Filters.db.profile.HideCollected.Transmog and self.IsTransmogCollected(itemId) then
			return false
		end
		local classId, subClassId = select(6, C_Item.GetItemInfoInstant(itemId))
		if classId == Enum.ItemClass.Armor and addon.Filters.db.profile.OnlyShow.Armor[subClassId] ~= nil then
			return addon.Filters.db.profile.OnlyShow.Armor[subClassId]
		elseif classId == Enum.ItemClass.Weapon and addon.Filters.db.profile.OnlyShow.Weapon[subClassId] ~= nil then
			return addon.Filters.db.profile.OnlyShow.Weapon[subClassId]
		end
		return true
	end

	function filters.IsTransmog(itemId)
		itemId = C_TransmogCollection.GetItemInfo(itemId)
		return itemId ~= nil
	end

	function filters.IsTransmogCollected(itemId)
		return C_TransmogCollection.PlayerHasTransmog(itemId)
	end
end

if addon.Util.IsModern then -- Transmog Set
	function filters:ValidateTransmogSetOnly(itemId)
		if not self.IsTransmogSet(itemId) then
			return false
		end
		if addon.Filters.db.profile.HideCollected.TransmogSets then
			return not self.IsTransmogSetCollected(itemId)
		end
		return true
	end

	function filters.IsTransmogSet(itemId)
		local setId = C_Item.GetItemLearnTransmogSet(itemId)
		return setId ~= nil
	end

	function filters.IsTransmogSetCollected(itemId)
		local setId = C_Item.GetItemLearnTransmogSet(itemId)
		local setItems = C_Transmog.GetAllSetAppearancesByID(setId)
		if not setItems then
			return false
		end
		for _, setItem in next, setItems do
			if not filters.IsTransmogCollected(setItem.itemID) then
				return false
			end
		end
		return true
	end
else
	function filters.IsTransmogSet(itemId)
		return false
	end

	function filters.IsTransmogSetCollected(itemId)
		return false
	end
end

if addon.Util.IsModern then -- Illusion
	function filters:ValidateIllusionOnly(itemId)
		if not self.IsIllusion(itemId) then
			return false
		end
		if addon.Filters.db.profile.HideCollected.Illusions then
			return not self.IsIllusionCollected(itemId)
		end
		return true
	end

	function filters.IsIllusion(itemId)
		local classId, subclassId = select(6, C_Item.GetItemInfoInstant(itemId))
		return classId == Enum.ItemClass.Consumable and subclassId == Enum.ItemConsumableSubclass.Other
	end

	-- A collected illusion shows Blizzard's Already known line, as a known recipe does. No API maps an item to its illusion,
	-- and the line type this used to look for, RestrictedSpellKnown, does not exist (live and forever UI source, 2026-10-29).
	-- An unreadable tooltip (12.x secret text, data not loaded yet) keeps the item.
	function filters.IsIllusionCollected(itemId)
		return (filters.IsKnown(itemId))
	end
else
	function filters.IsIllusion(itemId)
		return false
	end

	function filters.IsIllusionCollected(itemId)
		return false
	end
end

do -- Recipes, on every client since #62
	function filters:ValidateRecipesOnly(itemId)
		if not self.IsRecipe(itemId) then
			return false
		end
		return not self.IsRecipeHidden(itemId)
	end

	-- A consumable that teaches is told by its line type, which only C_TooltipInfo gives: on the Classic clients a recipe is an
	-- item of class Recipe
	function filters.IsRecipe(itemId)
		local classId, subclassId = select(6, C_Item.GetItemInfoInstant(itemId))
		if classId == Enum.ItemClass.Recipe then
			return true
		end
		if canReadTooltipInfo and classId == Enum.ItemClass.Consumable and subclassId ~= Enum.ItemConsumableSubclass.Other then
			local tooltipInfo = C_TooltipInfo.GetItemByID(itemId)
			if tooltipInfo then
				for _, line in next, tooltipInfo.lines do
					if line.type == Enum.TooltipDataLineType.ItemSpellTriggerLearn then
						return true
					end
				end
			end
		end
		return false
	end

	-- Account wide, per character: the recipe items a vendor showed it that it knows, for Hide collected, Recipes my other
	-- characters know
	local characterKey
	local function GetKnownRecipes()
		characterKey = characterKey or (UnitName('player') .. '-' .. GetRealmName())
		addon.Filters.db.global.KnownRecipes = addon.Filters.db.global.KnownRecipes or {}
		return addon.Filters.db.global.KnownRecipes, characterKey
	end

	local function Record(itemId, known)
		if not C_Item.IsItemDataCachedByID(itemId) then
			return -- The tooltip may not be complete yet, and would clear a recipe this character knows
		end
		local knownRecipes, character = GetKnownRecipes()
		knownRecipes[character] = knownRecipes[character] or {}
		knownRecipes[character][itemId] = known or nil -- A dropped profession clears on the next visit
	end

	-- Also returns whether the tooltip could be read at all
	function filters.IsRecipeCollected(itemId)
		return filters.IsKnown(itemId)
	end

	function filters.IsRecipeKnownByOtherCharacter(itemId)
		local knownRecipes, character = GetKnownRecipes()
		for name, recipes in next, knownRecipes do
			if name ~= character and recipes[itemId] then
				return true
			end
		end
		return false
	end

	-- Hide collected, Recipes (this character) and Recipes my other characters know
	function filters.IsRecipeHidden(itemId)
		local hideCollected = addon.Filters.db.profile.HideCollected
		return (hideCollected.Recipes and filters.IsRecipeCollected(itemId))
			or (hideCollected.RecipesOtherCharacters and filters.IsRecipeKnownByOtherCharacter(itemId)) or false
	end

	-- Every recipe item a vendor shows is recorded once a visit, whatever the Hide collected options. Cleared when the window
	-- closes: Blizzard can draw a vendor before its MERCHANT_SHOW.
	local recorded = {}
	local recordFrame = CreateFrame('Frame')
	recordFrame:RegisterEvent('MERCHANT_CLOSED')
	recordFrame:SetScript('OnEvent', function()
		wipe(recorded)
	end)

	function filters.RecordRecipe(itemId)
		if recorded[itemId] or not C_Item.IsItemDataCachedByID(itemId) then
			return
		end
		recorded[itemId] = true
		if filters.IsRecipe(itemId) then
			local known, readable = filters.IsRecipeCollected(itemId)
			if readable then
				Record(itemId, known)
			end
		end
	end
end

if addon.Util.IsMainline then -- Housing
	function filters:ValidateHousingOnly(itemId)
		if not self.IsHousing(itemId) then
			return false
		end
		if addon.Filters.db.profile.HideCollected.Housing then
			return not self.IsHousingCollected(itemId)
		end
		return true
	end

	function filters.IsHousing(itemId)
		local classId = select(6, C_Item.GetItemInfoInstant(itemId))
		return classId == Enum.ItemClass.Housing
	end

	-- Owned anywhere: in storage, placed in a house or plot, or granted and not yet placed (live HousingCatalogUIDocumentation.lua:555-557)
	function filters.IsHousingCollected(itemId)
		local entryInfo = C_HousingCatalog.GetCatalogEntryInfoByItem(itemId)
		if entryInfo then
			local owned = (entryInfo.totalNumStored or 0) + (entryInfo.totalNumPlaced or 0) + (entryInfo.remainingRedeemable or 0)
			return owned >= addon.Filters.db.profile.HousingQuantity
		end
		return false
	end
else
	function filters.IsHousing(itemId)
		return false
	end

	function filters.IsHousingCollected(itemId)
		return false
	end
end

do -- Custom
	function filters:ValidateCustom(itemId)
		if self.IsPet(itemId) then
			if addon.Filters.db.profile.Custom.Pets then
				if addon.Filters.db.profile.HideCollected.Pets then
					return not self.IsPetCollected(itemId)
				end
				return true
			end
			return false
		end

		if self.IsMount(itemId) then
			if addon.Filters.db.profile.Custom.Mounts then
				if addon.Filters.db.profile.HideCollected.Mounts then
					return not self.IsMountCollected(itemId)
				end
				return true
			end
			return false
		end

		if self.IsToy(itemId) then
			if addon.Filters.db.profile.Custom.Toys then
				if addon.Filters.db.profile.HideCollected.Toys then
					return not self.IsToyCollected(itemId)
				end
				return true
			end
			return false
		end

		if self.IsTransmog(itemId) then
			if addon.Filters.db.profile.Custom.Transmog then
				if addon.Filters.db.profile.HideCollected.Transmog and self.IsTransmogCollected(itemId) then
					return false
				end
				local _, _, _, itemEquipLoc, _, classId, subClassId = C_Item.GetItemInfoInstant(itemId)
				if classId == Enum.ItemClass.Armor and addon.Filters.db.profile.Custom.Armor[subClassId] ~= nil then
					return addon.Filters.db.profile.Custom.Armor[subClassId]
				elseif classId == Enum.ItemClass.Weapon and addon.Filters.db.profile.Custom.Weapon[subClassId] ~= nil then
					return addon.Filters.db.profile.Custom.Weapon[subClassId]
				end
				return true
			end
			return false
		end

		if self.IsTransmogSet(itemId) then
			if addon.Filters.db.profile.Custom.TransmogSets then
				if addon.Filters.db.profile.HideCollected.TransmogSets then
					return not self.IsTransmogSetCollected(itemId)
				end
				return true
			end
			return false
		end

		if self.IsIllusion(itemId) then
			if addon.Filters.db.profile.Custom.Illusions then
				if addon.Filters.db.profile.HideCollected.Illusions then
					return not self.IsIllusionCollected(itemId)
				end
				return true
			end
			return false
		end

		if self.IsRecipe(itemId) then
			if addon.Filters.db.profile.Custom.Recipes then
				return not self.IsRecipeHidden(itemId)
			end
			return false
		end

		if self.IsHousing(itemId) then
			if addon.Filters.db.profile.Custom.Housing then
				if addon.Filters.db.profile.HideCollected.Housing then
					return not self.IsHousingCollected(itemId)
				end
				return true
			end
			return false
		end

		if not addon.Filters.db.profile.Custom.Other then
			return false
		end
		return not (addon.Filters.db.profile.HideCollected.Other and self.IsKnown(itemId))
	end
end

do -- Search
	-- The name a currency for sale is drawn with (MerchantItemSlot.lua, Draw)
	local function GetCurrencyName(index)
		local info = addon.Gui.MerchantItemSlot.GetItemInfo(index)
		if info and info.currencyID then
			return (CurrencyContainerUtil.GetCurrencyContainerInfo(info.currencyID, info.numAvailable, info.name, info.texture, nil))
		end
		return info and info.name
	end

	-- itemId is nil for a currency. An item whose name is not loaded stays out until it arrives and the list is built again, as
	-- for the sorts; a currency without a name stays in
	function filters:ValidateSearch(itemId, index)
		local text = KrowiEVU_SearchBox:GetText():lower()
		if text == '' then
			return true
		end
		local name
		if itemId then
			name = C_Item.GetItemInfo(itemId)
			if not name and not C_Item.IsItemDataCachedByID(itemId) then
				C_Item.RequestLoadItemDataByID(itemId)
				addon.Gui.MerchantItemSlot.WaitForItemInfo()
			end
		else
			name = GetCurrencyName(index)
		end
		if not name then
			return not itemId
		end
		return strfind(name:lower(), text, 1, true) ~= nil
	end
end