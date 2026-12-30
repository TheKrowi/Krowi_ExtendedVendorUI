local addonName, addon = ...
if addon.NotLoaded then return end
local window = addon.Options.Window
local NewOption = window.NewOption
local L = addon.L

-- The sections of the options window, named and ordered as Krowi_AchievementFilter's where both have one. Each has an Id,
-- a Name, a Text (its card on the overview, and its help without a Help of its own), the Icon of its card and its
-- Elements: a list, or a function where they can change. The files in Gui/ and Filters.lua load after this one, so what
-- they define is read inside functions only.

-- [[ What a changed setting updates ]] --
-- As after a change in the gear menu; with the vendor closed only the slots are made, and its next opening draws them
function window.RedrawVendor()
    if MerchantFrame:IsShown() then
        addon.Gui.OptionsButton.UpdateView()
    else
        addon.Gui.MerchantItemsContainer:LoadMaxNumItemSlots()
    end
end
local RedrawVendor = window.RedrawVendor

-- On the next frame, once for the many ticks of a dragged color
local function RedrawItems()
    addon.Gui.MerchantItemsContainer:RequestUpdate()
end

-- [[ Rows ]] --
local function Setting(fields)
    fields.Db = fields.Db or 'Options'
    return {Kind = 'Option', Option = NewOption(fields)}
end

local function Header(text)
    return {Kind = 'Header', Text = text}
end

-- [[ Grid ]] --
-- As many as fit on the screen, or as many as there are when that is more: the limit of a number typed in the gear menu
local function GetMaxGrid()
    return addon.Gui.MerchantFrame.ClampTypedGrid(99, 99)
end

local grid = {
    Header(L['Grid']),
    Setting{
        Type = 'select', Path = {'Direction'}, Changed = RedrawVendor,
        Label = L['Direction'], Description = L['Direction Desc'],
        Values = {{'Rows', L['Rows first']}, {'Columns', L['Columns first']}},
    },
    Setting{
        Type = 'range', Path = {'NumRows'}, Changed = RedrawVendor,
        Label = L['Rows'], Description = L['Rows Desc'],
        Range = function()
            local _, maxRows = GetMaxGrid()
            return 1, maxRows, 1
        end,
    },
    Setting{
        Type = 'range', Path = {'NumColumns'}, Changed = RedrawVendor,
        Label = L['Columns'], Description = L['Columns Desc'],
        Range = function()
            return 2, (GetMaxGrid()), 1
        end,
    },
}

-- [[ Window ]] --
-- Krowi_AchievementFilter's Window > Movable settings (#138, Gui/WindowMover.lua). While BlizzMove or MoveAny moves the
-- window it does the dragging; remembering and resetting the spot still work.
local function GetOtherMover()
    return addon.Gui.WindowMover.GetOtherMover()
end

local rememberPosition = Setting{
    Type = 'toggle', Path = {'Window', 'RememberPosition'},
    Label = L['Remember Window Position'], Description = L['Remember Window Position Desc'],
}
function rememberPosition.Option:Set(value) -- The window mover saves it, with the spot of this session
    addon.Gui.WindowMover.SetRememberPosition(value)
end

local windowElements = {
    Header(L['Window']),
    Setting{
        Type = 'toggle', Path = {'Window', 'Movable'},
        Label = L['Make Window Movable'],
        Description = function()
            local otherMover = GetOtherMover()
            if otherMover then
                return L['Moved by other addon']:K_ReplaceVars{addon = otherMover}
            end
            return L['Make Window Movable Desc']
        end,
        Disabled = function() return GetOtherMover() ~= nil end,
    },
    rememberPosition,
    {Kind = 'Option', Option = NewOption{
        Type = 'execute', Id = 'Window.ResetPosition',
        Label = L['Reset Position'],
        Description = function()
            local otherMover = GetOtherMover()
            if otherMover then
                return L['Reset Position Desc'] .. '\n\n' .. L['Reset Position other addon']:K_ReplaceVars{addon = otherMover}
            end
            return L['Reset Position Desc']
        end,
        Set = function() addon.Gui.WindowMover.Reset() end,
    }},
}

-- [[ Filter and search ]] --
local rememberSearch = Setting{
    Type = 'toggle', Path = {'RememberSearch'},
    Label = L['RememberSearch'], Description = L['RememberSearch Desc'],
}

-- A box and not a slider: 1 to 999. The gear menu asks for the same number
local housingQuantity = Setting{
    Type = 'input', Db = 'Filters', Path = {'HousingQuantity'}, Changed = RedrawItems,
    Label = L['Housing Quantity'], Description = L['Housing Quantity Desc'],
    Hidden = not addon.Util.IsMainline,
}
local SetHousingQuantity = housingQuantity.Option.Set
function housingQuantity.Option:Set(value)
    value = tonumber(value)
    if value then -- Anything else than a number leaves it as it is
        SetHousingQuantity(self, math.min(math.max(math.floor(value), 1), 999))
    end
end

local filter = {
    Header(L['Filter and search']),
    Setting{
        Type = 'toggle', Path = {'RememberFilter'},
        Label = L['RememberFilter'], Description = L['RememberFilter Desc'],
    },
    rememberSearch,
    Setting{
        Type = 'toggle', Path = {'RememberSearchBetweenVendors'}, Parent = rememberSearch.Option,
        Label = L['RememberSearchBetweenVendors'], Description = L['RememberSearchBetweenVendors Desc'],
    },
    housingQuantity,
}

-- [[ Collected items ]] --
-- Saved in KrowiEVU_Filters, next to Hide collected; the filter menu writes the same values
local markCollected = Setting{
    Type = 'toggle', Db = 'Filters', Path = {'MarkCollected', 'Enabled'}, Changed = RedrawItems,
    Label = L['Mark collected items'], Description = L['Mark collected items Desc'],
}
function markCollected.Option:Get()
    return (addon.Filters:IsMarkCollectedOn())
end
function markCollected.Option:GetDefault() -- Without a saved choice it follows Already Known (Filters.lua)
    return true, (C_AddOns.IsAddOnLoaded('AlreadyKnown'))
end
function markCollected.Option:Reset()
    addon.Filters.db.profile.MarkCollected.Enabled = nil
    RedrawItems()
end

local collected = {
    Header(L['Collected items']),
    markCollected,
    Setting{
        Type = 'select', Db = 'Filters', Path = {'MarkCollected', 'Look'}, Changed = RedrawItems, Parent = markCollected.Option,
        Label = L['Mark look'], Description = L['Mark look Desc'],
        Values = {{'Color', L['MarkLook_Color']}, {'Gray', L['MarkLook_Gray']}, {'Custom', L['MarkLook_Custom']}},
    },
    {Kind = 'Option', Option = window.NewColor{
        Db = 'Filters', Path = {'MarkCollected', 'Color'}, Changed = RedrawItems, Parent = markCollected.Option,
        Label = L['Mark color'], Description = L['Custom color Desc'],
        Disabled = function() return addon.Filters.db.profile.MarkCollected.Look ~= 'Custom' end,
    }},
}

-- [[ Bulk purchase ]] --
local bulkPurchaseEnabled = Setting{
    Type = 'toggle', Path = {'BulkPurchase', 'Enabled'},
    Label = L['Enable bulk purchase'], Description = L['Enable bulk purchase Desc'],
}

local bulkPurchase = {
    Header(L['Bulk Purchase']),
    bulkPurchaseEnabled,
    Setting{
        Type = 'toggle', Path = {'BulkPurchase', 'ShowConfirm'}, Parent = bulkPurchaseEnabled.Option,
        Label = L['Show purchase confirmation'], Description = L['Show purchase confirmation Desc'],
    },
}

-- [[ Token banner ]] --
-- The names and choices of Krowi_Currency's own menu, which the gear menu shows
local currencyL = addon.CurrencyLib.L
local abbreviations = {{'None', currencyL['None']}, {'1k', currencyL['1k']}, {'1m', currencyL['1m']}}

local function Token(fields)
    fields.Path = {'TokenBanner', fields.Key}
    fields.Changed = RedrawVendor
    return Setting(fields)
end

local tokenBanner = {
    Header(L['Token Banner']),
    Token{
        Type = 'select', Key = 'Format',
        Label = L['Token Format'], Description = L['Token Format Desc'],
        Values = {{'Need', L['Need']}, {'Have', L['Have']}, {'Both', L['Both']}},
    },
    Header(currencyL['Money Options']),
    Token{
        Type = 'select', Key = 'MoneyLabel',
        Label = currencyL['Money Label'], Description = L['Money Label Desc'],
        Values = {{'None', currencyL['None']}, {'Text', currencyL['Text']}, {'Icon', currencyL['Icon']}},
    },
    Token{
        Type = 'select', Key = 'MoneyAbbreviate',
        Label = currencyL['Money Abbreviate'], Description = L['Money Abbreviate Desc'],
        Values = abbreviations,
    },
    Token{
        Type = 'select', Key = 'ThousandsSeparator',
        Label = currencyL['Thousands Separator'], Description = L['Thousands Separator Desc'],
        Values = {{'Space', currencyL['Space']}, {'Period', currencyL['Period']}, {'Comma', currencyL['Comma']}},
    },
    Token{
        Type = 'toggle', Key = 'MoneyGoldOnly',
        Label = currencyL['Money Gold Only'], Description = L['Money Gold Only Desc'],
    },
    Token{
        Type = 'toggle', Key = 'MoneyColored',
        Label = currencyL['Money Colored'], Description = L['Money Colored Desc'],
    },
    Token{
        Type = 'toggle', Key = 'GoldTotal',
        Label = L['Gold total'], Description = L['Gold total Desc'],
    },
    Header(currencyL['Currency Options']),
    Token{
        Type = 'select', Key = 'CurrencyAbbreviate',
        Label = currencyL['Currency Abbreviate'], Description = L['Currency Abbreviate Desc'],
        Values = abbreviations,
    },
    Token{
        Type = 'toggle', Key = 'HideNone',
        Label = L['Hide currencies you have none of'], Description = L['Hide currencies you have none of Desc'],
    },
}

-- [[ Buttons ]] --
local showOptionsButton = Setting{
    Type = 'toggle', Path = {'ShowOptionsButton'},
    Label = L['Show options button'], Description = L['Show options button Desc'],
    Changed = function() KrowiEVU_OptionsButton:ShowHide() end,
}

local buttons = {
    Header(L['Buttons']),
    showOptionsButton,
    Setting{
        Type = 'toggle', Path = {'ShowHideOption'}, Parent = showOptionsButton.Option,
        Label = L['Show Hide option']:K_ReplaceVars(addon.Util.L['Hide']),
        Description = L['Show Hide option Desc']:K_ReplaceVars{hide = addon.Util.L['Hide'], optionsButton = L['Options button']},
    },
    Setting{
        Type = 'toggle', Path = {'ShowMinimapIcon'},
        Label = addon.Util.L['Show minimap icon'], Description = addon.Util.L['Show minimap icon Desc'],
        Changed = function(value)
            if value then
                addon.Icon:Show(addonName .. 'LDB')
            else
                addon.Icon:Hide(addonName .. 'LDB')
            end
        end,
    },
}

-- [[ Profiles ]] --
-- Drawn by the library, which asks before a copy, a delete and a reset
local function ProfileSet(name)
    local function Db()
        return addon[name].db
    end
    return {Kind = 'Profiles', Profiles = {
        Id = 'Profiles.' .. name,
        List = function() return (Db():GetProfiles()) end,
        Current = function() return Db():GetCurrentProfile() end,
        Switch = function(profile) Db():SetProfile(profile) end,
        Copy = function(profile) Db():CopyProfile(profile) end,
        Delete = function(profile) Db():DeleteProfile(profile) end,
        Reset = function() Db():ResetProfile() end,
    }}
end

local profiles = {
    Header(L['Settings profile']),
    ProfileSet('Options'),
    Header(L['Filters profile']),
    ProfileSet('Filters'),
}

-- [[ About ]] --
local function Link(name, url)
    return {
        Kind = 'Link', Text = name, Detail = url,
        OnClick = function() LibStub('Krowi_PopupDialog_2').ShowExternalLink(url) end,
    }
end

local function About()
    local credits = addon.Util.Credits
    local elements = {
        Header(addon.Util.L['Info']),
        {Kind = 'Note', Text = addon.Util.L['Version'] .. ': ' .. addon.Metadata.Version},
        {Kind = 'Note', Text = addon.Util.L['Author'] .. ': ' .. addon.Metadata.Author},
        Link(addon.Util.L['CurseForge'], addon.Metadata.CurseForge),
        Link(addon.Util.L['Wago'], addon.Metadata.Wago),
        Link(addon.Util.L['Discord'], addon.Util.Constants.DiscordInviteLink),
    }
    for _, part in ipairs({
        {addon.Util.L['Special thanks'], credits.GetSpecialThanksAsTable()},
        {addon.Util.L['Donations'], credits.GetDonationsAsTable()},
        {addon.Util.L['Localizations'], credits.GetLocalizationsAsTable()},
    }) do
        tinsert(elements, Header(part[1]))
        for _, line in ipairs(part[2]) do
            tinsert(elements, {Kind = 'Note', Text = line})
        end
    end
    return elements
end

-- [[ The sections ]] --
local icons = 'Interface\\Icons\\'
window.Sections = {
    {Id = 'grid', Name = L['Grid'], Text = L['Section Grid'], Icon = icons .. 'INV_Misc_Bag_08', Elements = grid},
    {Id = 'window', Name = L['Window'], Text = L['Section Window'], Icon = icons .. 'INV_Misc_Map_01', Elements = windowElements},
    {Id = 'filter', Name = L['Filter and search'], Text = L['Section Filter'], Icon = icons .. 'INV_Misc_Spyglass_03', Elements = filter},
    {Id = 'collected', Name = L['Collected items'], Text = L['Section Collected'], Icon = icons .. 'INV_Misc_Book_09', Elements = collected},
    {Id = 'bulk', Name = L['Bulk Purchase'], Text = L['Section Bulk'], Icon = icons .. 'INV_Crate_01', Elements = bulkPurchase},
    {Id = 'tokens', Name = L['Token Banner'], Text = L['Section Tokens'], Icon = icons .. 'INV_Misc_Coin_01', Elements = tokenBanner},
    {Id = 'buttons', Name = L['Buttons'], Text = L['Section Buttons'], Icon = icons .. 'INV_Misc_Gear_01', Elements = buttons},
    {Id = 'plugins', Name = L['Other addons'], Text = L['Section Plugins'], Icon = icons .. 'INV_Misc_EngGizmos_01', Elements = window.InjectedElements},
    {Id = 'profiles', Name = addon.Util.L['Profiles'], Text = L['Section Profiles'], Help = L['Section Profiles Help'], Icon = icons .. 'INV_Misc_GroupLooking', Elements = profiles},
    {Id = 'about', Name = L['About'], Text = L['Section About'], Icon = icons .. 'INV_Misc_Note_01', Elements = About},
}

window.Groups = {
    {Name = L['Vendor window'], Sections = {'grid', 'window', 'filter', 'collected', 'bulk', 'tokens'}},
    {Name = addon.Util.L['General'], Sections = {'buttons', 'plugins', 'profiles', 'about'}},
}