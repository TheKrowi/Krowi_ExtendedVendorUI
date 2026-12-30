local addonName, addon = ...
if addon.NotLoaded then return end
local options = addon.Options

-- The option tables plugins write into through KrowiEVU.UtilApi.InjectOptions (Krowi_Util's Options/InjectOptions.lua), in
-- AceConfig's format. The addon's own settings are not in them: Options/Window/Sections.lua has those. What a plugin adds
-- under any of the four pages the addon had in the game's Settings up to 24.9 shows in the window's Plugins section
-- (Options/Window/Injected.lua).
for _, page in ipairs({'General', 'Profiles', 'Plugins', 'Credits'}) do
    options.OptionsTable.args[page] = {type = 'group', name = addon.Util.L[page], args = {}}
end
local function AddGroups(page, groups)
    for name, inner in next, groups do
        local group = {type = 'group', args = {}}
        for _, innerName in ipairs(inner) do
            group.args[innerName] = {type = 'group', inline = true, args = {}}
        end
        options.OptionsTable.args[page].args[name] = group
    end
end
AddGroups('General', {
    Info = {'General', 'Sources'},
    Icon = {'Minimap'},
    Options = {'OptionsButton'},
    BulkPurchase = {'BulkPurchaseGroup'},
    CollectedItems = {'MarkCollectedGroup'},
    Window = {'Movable'},
})
AddGroups('Credits', {SpecialThanks = {}, Donations = {}, Localizations = {}})

local function Redraw()
    options.Window.RedrawVendor()
    options.Window.RequestRefresh()
end

-- Another settings profile, a copy or a reset: everything the settings drive follows
local function OnProfileChanged()
    local profile = options.db.profile
    -- As addon.Icon:Load does at login; LibDBIcon keeps the position in the profile's own table
    profile.Minimap.hide = not profile.ShowMinimapIcon
    LibStub('LibDBIcon-1.0'):Refresh(addonName .. 'LDB', profile.Minimap)
    KrowiEVU_OptionsButton:ShowHide()
    KrowiEVU_OptionsButton:UpdateHighlight()
    if addon.Gui.WindowMover then -- The profile's remembered spot, or back to Blizzard's place without one
        addon.Gui.WindowMover.OnProfileChanged()
    end
    Redraw()
end
options.RefreshProfile = OnProfileChanged -- What /kevutest runs in place of a profile switch

tinsert(options.OptionsTables, {
    RegisterOptionsTable = function()
        addon.Filters:Load()
        for _, event in ipairs({'OnProfileChanged', 'OnProfileCopied', 'OnProfileReset'}) do
            addon.Filters.db.RegisterCallback(options.Window, event, Redraw) -- The filters hold nothing about the window's place
        end
    end,
    OnProfileChanged = OnProfileChanged,
    OnProfileCopied = OnProfileChanged,
    OnProfileReset = OnProfileChanged,
})