local _, addon = ...
if addon.NotLoaded then return end

KrowiEVU_SearchBoxMixin = {}

local previousFilter, previousUnitName

local function RestorePreviousFilter()
    KrowiEVU_FilterButton:SetFilter(previousFilter)
end

function KrowiEVU_SearchBoxMixin:OnLoad()
    self.clearButton:SetScript('OnClick', function(selfFunc)
        SearchBoxTemplateClearButton_OnClick(selfFunc)
        if addon.Filters:GetFilter() == _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_SEARCH'] then
            RestorePreviousFilter()
        end
    end)
end

function KrowiEVU_SearchBoxMixin:OnTextChanged()
	SearchBoxTemplate_OnTextChanged(self)

	if self:HasFocus() then
        KrowiEVU_FilterButton:SetFilter(_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_SEARCH'])
	end
end

function KrowiEVU_SearchBoxMixin:ClearSearchBox()
    SearchBoxTemplate_ClearText(self)
end

function KrowiEVU_SearchBoxMixin:OnEditFocusGained()
    local filter = addon.Filters:GetFilter()
    if self:GetText() ~= '' or filter == _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_SEARCH'] then -- Search: the text was deleted by hand
        return
    end
    previousFilter = filter
end

addon.Filters:RegisterListener(function(filter)
	if not filter then
		return
	end
	if filter ~= _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_SEARCH'] then
        KrowiEVU_SearchBox:ClearSearchBox()
    end
end)

local function GetNpcName()
    local name = UnitName('npc')
    if issecretvalue and issecretvalue(name) then
        return nil -- Secret under unit identity restrictions (12.x), comparing it errors: counts as another vendor
    end
    return name
end

-- Whether the vendor window that opens keeps the search: at every vendor, or only at the one it was last open at
function KrowiEVU_SearchBoxMixin:KeepsSearch()
    local profile = addon.Options.db.profile
    if not profile.RememberSearch or self:GetText() == '' then
        return false
    end
    if profile.RememberSearchBetweenVendors then
        return true
    end
    local npcName = GetNpcName()
    return npcName ~= nil and npcName == previousUnitName
end

-- The filter that clearing the search goes back to
function KrowiEVU_SearchBoxMixin:SetPreviousFilter(filter)
    previousFilter = filter
end

-- After the filter button's hook, which sets the filter (FilterButtonMixin.lua, OnVendorOpened)
MerchantFrame:HookScript('OnShow', function()
    local keepsSearch = KrowiEVU_SearchBox:KeepsSearch()
    previousUnitName = GetNpcName()
    if not keepsSearch and KrowiEVU_SearchBox:GetText() ~= '' then
        KrowiEVU_SearchBox:ClearSearchBox()
    end
end)

-- MerchantFrame:HookScript('OnHide', function(self)
--     if addon.Options.db.profile.RememberSearch then
--         return
--     end
--     KrowiEVU_SearchBox:ClearSearchBox()
--     if GetMerchantFilter() == _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_SEARCH'] then
--         RestorePreviousFilter()
--     end
-- end)