local _, addon = ...
if addon.NotLoaded then return end

local TEXTURE_SIZE = 14
local currency = KROWI_LIBMAN:GetLibrary('Krowi_Currency_2')

KrowiEVU_TokenMixin = {}

local function GetOptionsForLib()
	local options = addon.Options.db.profile.TokenBanner
	return {
		MoneyLabel = options.MoneyLabel,
		MoneyAbbreviate = options.MoneyAbbreviate,
		ThousandsSeparator = options.ThousandsSeparator,
		MoneyGoldOnly = options.MoneyGoldOnly,
		MoneyColored = options.MoneyColored,
		CurrencyAbbreviate = options.CurrencyAbbreviate,
		TextureSize = TEXTURE_SIZE
	}
end

function KrowiEVU_TokenMixin:OnEnter()
    GameTooltip:SetOwner(self, 'ANCHOR_RIGHT')
    if self.IsGold then
        GameTooltip:AddLine(addon.L['Gold total'])
    elseif self.IsCurrency or self.IsItem then
        GameTooltip:SetHyperlink(self.Link)
    end
    GameTooltip_AddBlankLineToTooltip(GameTooltip)
    GameTooltip:AddDoubleLine(addon.L['Have'], self.Have, 1, 1, 1, 1, 1, 1)
    GameTooltip:AddDoubleLine(addon.L['Need'], self.Need, 1, 1, 1, 1, 1, 1)
    GameTooltip:Show()
end

function KrowiEVU_TokenMixin:OnLeave()
    GameTooltip:Hide()
end

local bothFormat = '%s / %s'
local singleFormat = '%s'

function KrowiEVU_TokenMixin:Draw()
    if not self.Need or not self.Have then
        self:Hide()
        return
    end

    local text
    if self.IsGold and not addon.Options.db.profile.TokenBanner.GoldTotal then
       text = self.Have -- Only the gold the player has, as Blizzard's window shows it
    elseif addon.Options.db.profile.TokenBanner.Format == 'Both' then
       text = string.format(bothFormat, self.Have, self.Need)
    else
       text = string.format(singleFormat, addon.Options.db.profile.TokenBanner.Format == 'Need' and self.Need or self.Have)
    end

    if self.IconTexture then
        text = text .. ' |T' .. self.IconTexture .. ':' .. TEXTURE_SIZE .. ':' .. TEXTURE_SIZE .. ':2:0|t'
    end
    self.Text:SetText(text)
    self:SetWidth(self.Text:GetStringWidth())

    self:Show()
end

-- The tokens are pooled: clear what an earlier vendor left, so a cost without data never shows another one's text or icon
local function Reset(token)
    token.Need, token.Have, token.HaveAmount, token.IconTexture, token.Link = nil, nil, nil, nil, nil
end

-- The Set functions return whether the token has what it needs to be drawn
function KrowiEVU_TokenMixin:SetGold(value)
    Reset(self)
    self.IsGold = true
    self.IsCurrency = false
    self.IsItem = false

    self.Need, self.IconTexture = currency:FormatMoney(value, GetOptionsForLib())
    self.HaveAmount = GetMoney()
    self.Have = currency:FormatMoney(self.HaveAmount, GetOptionsForLib())
    return true
end

function KrowiEVU_TokenMixin:SetCurrency(texture, value, link)
    Reset(self)
    self.IsGold = false
    self.IsCurrency = true
    self.IsItem = false

	local options = GetOptionsForLib()
    self.Need, self.IconTexture = currency:FormatCurrency(value, options), texture or 'Interface\\Icons\\Inv_Misc_QuestionMark'
    self.Link = link

    local currencyInfo = C_CurrencyInfo.GetCurrencyInfoFromLink(link)
    if not currencyInfo and C_CurrencyInfo.GetCurrencyIDFromLink then -- Retail and WoW Forever only
        local currencyId = C_CurrencyInfo.GetCurrencyIDFromLink(link)
        currencyInfo = currencyId and C_CurrencyInfo.GetCurrencyInfo(currencyId)
    end
    if not currencyInfo then
        return false
    end

    self.HaveAmount = currencyInfo.quantity
    self.Have = currency:FormatCurrency(self.HaveAmount, options)
    return true
end

function KrowiEVU_TokenMixin:SetItem(texture, value, link)
    Reset(self)
    self.IsGold = false
    self.IsCurrency = false
    self.IsItem = true

	local options = GetOptionsForLib()
    self.Need, self.IconTexture = currency:FormatCurrency(value, options), texture or 'Interface\\Icons\\Inv_Misc_QuestionMark'
    self.Link = link

    local itemId = tonumber(link:match('item:(%d+)'))
    if not itemId then
        return false
    end

    self.HaveAmount = C_Item.GetItemCount(link, true, false, true, true)
    self.Have = currency:FormatCurrency(self.HaveAmount, options)
    return true
end

function KrowiEVU_TokenMixin:OnShow()
    -- print('Token shown', self.Have, self.Need)
end

-- Only the Mainline character frame has ToggleTokenFrame. Classic opens the tab its character window shows currencies on:
-- the Currency tab on Mists, the PvP tab with honor and arena points on TBC, none on Era
local function ToggleCurrencyTab()
    -- From addon code Blizzard refuses to show or hide the window in combat, after the tab is already switched, and says an
    -- interface action failed (taint review of 2026-10-29)
    if InCombatLockdown() then
        return
    end
    if addon.Util.IsModern then
        CharacterFrame:ToggleTokenFrame()
        return
    end
    if not (ToggleCharacter and CHARACTERFRAME_SUBFRAMES) then
        return
    end
    if tContains(CHARACTERFRAME_SUBFRAMES, 'TokenFrame') then
        local getCurrencyListSize = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyListSize or GetCurrencyListSize
        if getCurrencyListSize() > 0 then -- As Retail's ToggleTokenFrame
            ToggleCharacter('TokenFrame')
        end
    elseif tContains(CHARACTERFRAME_SUBFRAMES, 'PVPFrame') then
        ToggleCharacter('PVPFrame')
    end
end

function KrowiEVU_TokenMixin:OnClick()
    if IsModifiedClick("CHATLINK") then
        local linkedToChat = HandleModifiedItemClick(self.Link);
        if linkedToChat then return end
    end

    if self.IsCurrency then
        ToggleCurrencyTab()
    end
end