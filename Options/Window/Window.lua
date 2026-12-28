local _, addon = ...
if addon.NotLoaded then return end
local options = addon.Options
local window = options.Window
local L = addon.L

-- The addon's tab in the options window every Krowi addon shares (Krowi_Options). Krowi_Util's Options.lua stays loaded for
-- the saved settings and the tables plugins write into; its Open is replaced here.

local sections = {}
for _, section in ipairs(window.Sections) do
    sections[section.Id] = section
end

local function GetElements(section)
    local elements = section.Elements
    if type(elements) == 'function' then
        return elements()
    end
    return elements
end

-- [[ Overview ]] --
local function Link(name, url)
    return {
        Kind = 'Link', Text = name, Detail = url,
        OnClick = function() LibStub('Krowi_PopupDialog_2').ShowExternalLink(url) end,
    }
end

local function OverviewElements()
    local elements = {}
    for _, group in ipairs(window.Groups) do
        local cards = {}
        for _, id in ipairs(group.Sections) do
            local section = sections[id]
            tinsert(cards, {Name = section.Name, Text = section.Text, Icon = section.Icon, OnClick = function() window.Tab:Open(id) end})
        end
        tinsert(elements, {Kind = 'Header', Text = group.Name})
        tinsert(elements, {Kind = 'Cards', Cards = cards})
    end
    tinsert(elements, {Kind = 'Header', Text = addon.Util.L['Info']})
    tinsert(elements, {Kind = 'Note', Text = addon.Util.L['Version'] .. ': ' .. addon.Metadata.Version})
    tinsert(elements, {Kind = 'Note', Text = addon.Util.L['Author'] .. ': ' .. addon.Metadata.Author})
    tinsert(elements, Link(addon.Util.L['CurseForge'], addon.Metadata.CurseForge))
    tinsert(elements, Link(addon.Util.L['Wago'], addon.Metadata.Wago))
    tinsert(elements, Link(addon.Util.L['Discord'], addon.Util.Constants.DiscordInviteLink))
    return elements
end

-- [[ Defaults ]] --
local function EachChanged(id, func)
    for _, element in ipairs(GetElements(sections[id])) do
        local option = element.Option
        if option and not option:IsHidden() and option:IsChanged() then
            func(option)
        end
    end
end

local function ChangedCount(id)
    local count = 0
    EachChanged(id, function() count = count + 1 end)
    return count
end

local function ResetSection(id)
    EachChanged(id, function(option) option:Reset() end)
    return false -- No setting needs a reload
end

-- [[ The tab ]] --
-- Escape closes the window. Krowi_AchievementFilter closes it itself since 105.0, which moved its options here, and its
-- enlarged pictures first, so the window is not listed a second time next to that.
local function ClosedByAchievementFilter()
    if not KrowiAF_SpecialFrame then
        return false
    end
    local version = C_AddOns.GetAddOnMetadata('Krowi_AchievementFilter', 'Version') or ''
    return (tonumber(version:match('^%d+')) or 0) >= 105
end

local function OnCreated(frame)
    local name = frame:GetName()
    if not ClosedByAchievementFilter() and not tContains(UISpecialFrames, name) then
        tinsert(UISpecialFrames, name)
    end
end

-- What the window saves for this tab; nothing before the saved settings load
local function GetSaved()
    local global = options.db and options.db.global
    if global then
        global.OptionsWindow = global.OptionsWindow or {}
        return global.OptionsWindow
    end
end

local optionsLib = KROWI_LIBMAN:GetLibrary('Krowi_Options_2')
window.Tab = optionsLib.CreateWindow({
    TabName = 'Extended Vendor UI',
    Saved = GetSaved,
    Groups = window.Groups,
    SectionName = function(id)
        return sections[id] and sections[id].Name or optionsLib.GetStrings().Overview
    end,
    Landing = function()
        local last = GetSaved().LastSection
        return sections[last] and last or 'overview'
    end,
    GetElements = function(id)
        return sections[id] and GetElements(sections[id]) or OverviewElements()
    end,
    GetHelp = function(id)
        local section = sections[id]
        return section and {Title = section.Name, Blocks = {{Text = section.Text}}} or nil
    end,
    ResetSection = ResetSection,
    ChangedCount = ChangedCount,
    OnCreated = OnCreated,
})

-- Called with and without self; a section's id opens that section
function options.Open(_, id)
    window.Tab:Open((sections[id] or id == 'overview') and id or nil)
    window.Tab:GetFrame():Raise() -- Already open, it may lie behind the game's Settings
end

-- A setting changed outside the window: the gear and filter menus, the resize grip, a profile. On the next frame, so a
-- change the window makes itself is through before its rows are read again.
local refreshPending
function window.RequestRefresh()
    if refreshPending or not window.Tab:IsShown() then
        return
    end
    refreshPending = true
    C_Timer.After(0, function()
        refreshPending = nil
        window.Tab:Refresh()
    end)
end

SLASH_KEVU1 = '/kevu'
SlashCmdList.KEVU = function(msg)
    options:Open((msg or ''):lower():match('^%s*(%S+)'))
end