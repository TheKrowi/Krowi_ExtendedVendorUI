local _, addon = ...
if addon.NotLoaded then return end
local options = addon.Options
local L = addon.L

-- The one page the addon keeps in the game's Settings: its name, its version and the way into the options window. The
-- window opens above Settings, which stays open: closing it from an addon runs Blizzard's commit and key binding save
-- tainted (Krowi_ClaudeKit WowAddons.md, WoW facts that bite).
local page = CreateFrame('Frame')

local title = page:CreateFontString(nil, 'ARTWORK', 'GameFontNormalHuge')
title:SetPoint('TOPLEFT', 16, -16)
title:SetText(addon.Metadata.Title)

local version = page:CreateFontString(nil, 'ARTWORK', 'GameFontDisableSmall')
version:SetPoint('TOPLEFT', title, 'BOTTOMLEFT', 0, -6)
version:SetText(addon.Util.L['Version'] .. ' ' .. addon.Metadata.Version)

local text = page:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
text:SetPoint('TOPLEFT', version, 'BOTTOMLEFT', 0, -20)
text:SetPoint('RIGHT', -16, 0)
text:SetJustifyH('LEFT')
text:SetText(L['Settings page text'])

local button = CreateFrame('Button', nil, page, 'UIPanelButtonNoTooltipTemplate')
button:SetSize(180, 26)
button:SetPoint('TOPLEFT', text, 'BOTTOMLEFT', 0, -16)
button:SetText(L['Open options'])
button:SetScript('OnClick', function()
    options:Open()
end)

local ways = page:CreateFontString(nil, 'ARTWORK', 'GameFontDisable')
ways:SetPoint('TOPLEFT', button, 'BOTTOMLEFT', 0, -16)
ways:SetPoint('RIGHT', -16, 0)
ways:SetJustifyH('LEFT')
ways:SetText(L['Settings page ways'])

local category = Settings.RegisterCanvasLayoutCategory(page, addon.Metadata.Title)
Settings.RegisterAddOnCategory(category)