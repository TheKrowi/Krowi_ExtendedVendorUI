-- Run from the repo root with the kit's Lua: lua51\lua.exe docs\work\2026-12-27-audit-bugs\repro.lua
-- Loads the real files on small stand-ins for the game. Exits 1 on a failure.
local root = arg[1] or "."
local failed = 0
local function Check(name, got, want)
    local ok = got == want
    if not ok then failed = failed + 1 end
    print((ok and "PASS " or "FAIL ") .. name .. ": got " .. tostring(got) .. ", want " .. tostring(want))
end
local function Nothing() end
local L = setmetatable({}, { __index = function(_, k) return k end })
local function Load(path, env, ...)
    local f = assert(io.open(root .. "/" .. path, "rb"))
    local s = f:read("*a"):gsub("^\239\187\191", "")
    f:close()
    local chunk = assert(loadstring(s, "@" .. path))
    setfenv(chunk, env)
    chunk(...)
end
local function Env()
    local e = {}
    e._G = e
    e.strmatch, e.strfind, e.floor, e.ceil, e.min, e.max = string.match, string.find, math.floor, math.ceil, math.min, math.max
    e.tinsert = table.insert
    e.StaticPopupDialogs = {}
    e.C_Timer = { After = Nothing }
    e.CreateFrame = function() return { RegisterEvent = Nothing, SetScript = Nothing } end
    return setmetatable(e, { __index = _G })
end

-- [[ Bulk purchase of a currency ]] --
-- Shift-clicks the vendor's slots in the order given (1: an item, 2: the currency); returns the last click's maximum, or the error
local function Bulk(isModern, currency, slots, price)
    local e = Env()
    local links = { "|Hitem:1:0|h[Item]|h", "|Hcurrency:2:0|h[Currency]|h" }
    e.C_Container = { GetContainerNumFreeSlots = function(bag) if bag == 0 then return 2, 0 end end, GetContainerNumSlots = function() return 0 end }
    e.C_Item = { GetItemFamily = Nothing, GetItemInfo = Nothing, GetItemCount = function() return 10000 end }
    e.C_CurrencyInfo = { GetCurrencyInfoFromLink = function() return currency end }
    e.MerchantFrame, e.ChatFrame1EditBox = { selectedTab = 1 }, { HasFocus = Nothing }
    e.IsShiftKeyDown, e.IsControlKeyDown = function() return true end, Nothing
    e.GetMoney = function() return 100000000 end
    e.GetMerchantItemMaxStack = function() return 20 end
    e.GetMerchantItemLink = function(i) return links[i] end
    e.GetMerchantItemCostInfo = function() return 1 end
    e.GetMerchantItemCostItem = function() return 1, 5, "|Hitem:9:0|h[Token]|h" end
    e.MerchantItemButton_OnClick = Nothing
    for i = 1, 3 do e["KrowiEVU_BulkCurrency" .. i] = { SetTexture = Nothing } end
    Load("Gui/BulkPurchase/BulkPurchaseMixin.lua", e, "x", { L = L, Util = { IsModern = isModern }, Gui = { MerchantItemSlot = {
        GetItemInfo = function(i)
            return { name = links[i], price = price or 0, stackCount = i == 2 and 10 or 1, numAvailable = -1, hasExtendedCost = not price }
        end } } })
    local m = e.KrowiEVU_BulkPurchaseMixin
    m.SetStackClick, m.Show = Nothing, Nothing
    for _, slot in ipairs(slots) do
        local ok, err = pcall(m.OnModifiedClick, m, { GetID = function() return slot end }, "LeftButton")
        if not ok then return err end
    end
    return m.max
end
for _, client in ipairs({ { "Retail", true }, { "Mists/TBC", false } }) do
    local name, isModern = client[1], client[2]
    Check(name .. ", a currency with room for 200, clicked first", Bulk(isModern, { maxQuantity = 500, quantity = 300 }, { 2 }), 200)
    Check(name .. ", the same after an item", Bulk(isModern, { maxQuantity = 500, quantity = 300 }, { 1, 2 }), 200)
    Check(name .. ", 480 of 500", Bulk(isModern, { maxQuantity = 500, quantity = 480 }, { 2 }), 20)
    Check(name .. ", 495 of 500, sold per 10", Bulk(isModern, { maxQuantity = 500, quantity = 495 }, { 2 }), 0)
    Check(name .. ", at the cap", Bulk(isModern, { maxQuantity = 500, quantity = 500 }, { 2 }), 0)
    Check(name .. ", over the cap", Bulk(isModern, { maxQuantity = 500, quantity = 600 }, { 2 }), 0)
    Check(name .. ", without a cap (10000 tokens at 5)", Bulk(isModern, { maxQuantity = 0, quantity = 300 }, { 2 }), 20000)
    Check(name .. ", without data", Bulk(isModern, nil, { 2 }), 20000)
    Check(name .. ", capped by the total earned", Bulk(isModern,
        { maxQuantity = 500, quantity = 100, totalEarned = 450, useTotalEarnedForMaxQty = true }, { 2 }), 50)
    Check(name .. ", sold for gold, 480 of 500", Bulk(isModern, { maxQuantity = 500, quantity = 480 }, { 2 }, 10), 20)
    Check(name .. ", an item after a currency", Bulk(isModern, { maxQuantity = 500, quantity = 480 }, { 2, 1 }), 40)
end

-- [[ The filter and the search when the window opens ]] --
local ALL, MOUNTS, SEARCH = 1, 102, 201
local function Vendor(isModern, profile, lastFilter)
    local e = Env()
    local prefix = "KrowiEVU"
    -- Anything the filter code asks of the game at load time
    local any = setmetatable({}, { __call = function() return nil end })
    getmetatable(any).__index = function() return any end
    setmetatable(e, { __index = function(_, k)
        if _G[k] ~= nil then return _G[k] end
        if type(k) == "string" and (k:find("^C_") or k == "Enum") then return any end
    end })
    e.LE_LOOT_FILTER_ALL, e.LE_LOOT_FILTER_BOE, e.LE_LOOT_FILTER_CLASS = ALL, 2, 3
    local serverFilter, resetHook = ALL, nil
    e.GetMerchantFilter = function() return serverFilter end
    e.SetMerchantFilter = function(f) serverFilter = f end
    e.hooksecurefunc = function(name, fn) assert(name == "ResetSetMerchantFilter"); resetHook = fn end
    local onShow = {}
    e.MerchantFrame = { HookScript = function(_, script, fn) if script == "OnShow" then onShow[#onShow + 1] = fn end end }
    local npc
    e.UnitName = function() return npc end
    e.KrowiEVU_Filters = { LastFilter = lastFilter }
    e.SearchBoxTemplate_ClearText = function(self) self.text = "" end
    e.SearchBoxTemplateClearButton_OnClick = function() e.KrowiEVU_SearchBox.text = "" end
    local addon = { L = L, Util = { IsModern = isModern, IsMainline = isModern, L = L }, Metadata = { Prefix = prefix }, Gui = {},
        Options = { db = { profile = profile } }, MenuBuilder = {} }
    Load("Filters.lua", e, "x", addon)
    Load("Gui/FilterButton/FilterButtonMixin.lua", e, "x", addon)
    Load("Gui/SearchBox/SearchBoxMixin.lua", e, "x", addon)
    local box = { text = "", clearButton = { SetScript = function(self, _, fn) self.Click = fn end } }
    for k, v in pairs(e.KrowiEVU_SearchBoxMixin) do box[k] = v end
    function box:GetText() return self.text end
    e.KrowiEVU_SearchBox = box
    box:OnLoad()
    local button = { SetText = function(self, t) self.text = t end, OverrideText = function(self, t) self.text = t end }
    for k, v in pairs(e.KrowiEVU_FilterButtonMixin) do button[k] = v end
    e.KrowiEVU_FilterButton = button
    local v = {}
    function v.Open(name)
        npc = name
        if resetHook then
            serverFilter = ALL
            resetHook()
        end
        for _, fn in ipairs(onShow) do fn() end
    end
    function v.Search(text)
        box:OnEditFocusGained()
        box.text = text
        button:SetFilter(SEARCH)
    end
    function v.Pick(filter) button:SetFilter(filter) end
    function v.Clear() box.clearButton.Click(box.clearButton) end
    -- The active filter, the text in the box, the button's text and, on Retail, the filter the server has
    function v.State()
        local filter = addon.Filters:GetFilter()
        return ("%d %q %s%s"):format(filter, box.text, button.text, isModern and serverFilter ~= filter and " server " .. serverFilter or "")
    end
    v.Saved = function() return e.KrowiEVU_Filters.LastFilter end
    return v
end
local SEARCHED, NOTHING, MOUNT = '201 "mount" Search', '1 "" All', '102 "" Mounts'
for _, client in ipairs({ { "Retail", true }, { "Classic", false } }) do
    local name, isModern = client[1], client[2]
    for _, rememberFilter in ipairs({ false, true }) do
        local case = name .. ", Remember filter " .. (rememberFilter and "on" or "off") .. ", "
        local base = rememberFilter and MOUNT or NOTHING
        local function Visit(profile, second)
            profile.RememberFilter = rememberFilter
            local v = Vendor(isModern, profile)
            v.Open("Ann")
            v.Pick(MOUNTS)
            v.Search("mount")
            v.Open(second)
            return v
        end
        local v = Visit({ RememberSearch = true, RememberSearchBetweenVendors = true }, "Bob")
        Check(case .. "search kept between vendors, another vendor", v.State(), SEARCHED)
        v.Clear()
        Check(case .. "then the search cleared", v.State(), base)
        v = Visit({ RememberSearch = true, RememberSearchBetweenVendors = false }, "Ann")
        Check(case .. "search kept, the same vendor", v.State(), SEARCHED)
        v.Open("Bob")
        Check(case .. "then another vendor", v.State(), base)
        v.Open("Ann")
        Check(case .. "then the first vendor again", v.State(), base)
        v = Visit({ RememberSearch = false, RememberSearchBetweenVendors = true }, "Ann")
        Check(case .. "search not kept", v.State(), base)
        v = Visit({ RememberSearch = true, RememberSearchBetweenVendors = true }, nil)
        Check(case .. "search kept between vendors, no vendor name", v.State(), SEARCHED)
        v = Visit({ RememberSearch = true, RememberSearchBetweenVendors = false }, nil)
        Check(case .. "search kept, no vendor name", v.State(), base)
        v = Visit({ RememberSearch = true, RememberSearchBetweenVendors = true }, "Bob")
        v.Pick(MOUNTS)
        v.Open("Bob")
        Check(case .. "a filter picked over the kept search", v.State(), base)
    end
    local v = Vendor(isModern, { RememberFilter = true }, MOUNTS)
    v.Open("Ann")
    Check(name .. ", Remember filter after a reload", v.State(), MOUNT)
    v.Search("mount")
    Check(name .. ", the filter saved while searching", v.Saved(), MOUNTS)
    v = Vendor(isModern, { RememberFilter = true }, SEARCH)
    v.Open("Ann")
    Check(name .. ", Search saved by an older version", v.State(), NOTHING)
end

-- [[ Another profile ]] --
local function Profile()
    local e = Env()
    local any
    any = setmetatable({}, { __index = function() return any end, __call = function() return any end, __concat = function() return "" end })
    local strings = getmetatable("").__index
    for _, n in ipairs({ "SetColorYellow", "SetColorTpInstr", "K_ReplaceVars", "KEVU_InjectAddonName", "KEVU_AddDefaultValueText" }) do
        strings[n] = function(s) return s end
    end
    -- LibDBIcon's Show, Hide and Refresh as Libs/LibDBIcon-1.0 has them, without the frame
    local icon = {}
    local dbIcon = {
        Register = function(_, _, _, db) icon.db, icon.shown = db, not db.hide end,
        Show = function() icon.shown = true end,
        Hide = function() icon.shown = false end,
        Refresh = function(_, _, db) icon.db = db or icon.db; icon.shown = not icon.db.hide end,
    }
    e.LibStub = function(name)
        if name == "LibDBIcon-1.0" then return dbIcon end
        return { NewDataObject = function() return {} end }
    end
    local button = {}
    e.KrowiEVU_OptionsButton = button
    local addonName = "Krowi_ExtendedVendorUI"
    local options = { OptionsTables = {}, OptionsTable = { args = {} }, db = {} }
    function button:ShowHide() self.shown = options.db.profile.ShowOptionsButton end
    local addon = { L = L, Util = { L = L, Constants = {} }, Metadata = { Prefix = "KrowiEVU", Title = "", Version = "", Build = "", Author = "" }, Gui = {},
        Options = options, InjectOptions = { AutoOrderPlusPlus = function() return 1 end, AdjustedWidth = function() return 1 end } }
    Load("Options/General.lua", e, addonName, addon)
    Load("Libs/Krowi_Util/Icon.lua", e, addonName, addon)
    Load("Icon.lua", e, addonName, addon)
    local first = { ShowMinimapIcon = false, ShowOptionsButton = true, Minimap = { hide = true } }
    local second = { ShowMinimapIcon = true, ShowOptionsButton = false, Minimap = { hide = true, minimapPos = 90 } }
    options.db.profile = first
    addon.Icon:Load()
    button:ShowHide()
    for _, handler in ipairs({ "OnProfileChanged", "OnProfileCopied", "OnProfileReset" }) do
        options.db.profile = second
        options.General[handler]()
        Check(handler .. ", to a profile with the icon and without the options button", tostring(icon.shown) .. " " .. tostring(button.shown), "true false")
        Check(handler .. ", the icon's position is the profile's own", icon.db == second.Minimap, true)
        options.db.profile = first
        options.General[handler]()
        Check(handler .. ", and back", tostring(icon.shown) .. " " .. tostring(button.shown), "false true")
    end
end
Profile()

print(failed == 0 and "All passed" or failed .. " failed")
os.exit(failed == 0 and 0 or 1)
