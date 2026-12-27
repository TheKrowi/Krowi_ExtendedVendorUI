-- Run from the repo root with the kit's Lua: lua51\lua.exe docs\work\2026-12-27-small-findings\repro.lua
-- Loads the real files on small stand-ins for the game. Exits 1 on a failure.
local root = arg[1] or "."
local failed = 0
local function Check(name, got, want)
    local ok = got == want
    if not ok then failed = failed + 1 end
    print((ok and "PASS " or "FAIL ") .. name .. ": got " .. tostring(got) .. ", want " .. tostring(want))
end
local function Nothing() end
local function Read(path)
    local f = assert(io.open(root .. "/" .. path, "rb"))
    local s = f:read("*a"):gsub("^\239\187\191", "")
    f:close()
    return s
end
local function Load(path, env, ...)
    local chunk = assert(loadstring(Read(path), "@" .. path))
    setfenv(chunk, env)
    chunk(...)
end
-- A game global nobody set is a stand-in that takes any read, call or write
local any
any = setmetatable({}, { __index = function() return any end, __call = function() return any end, __newindex = Nothing,
    __concat = function() return "" end })
local function Env()
    local e = {}
    e._G = e
    e.strmatch, e.strfind, e.floor, e.ceil, e.min, e.max = string.match, string.find, math.floor, math.ceil, math.min, math.max
    e.tinsert, e.wipe = table.insert, function(t) for k in pairs(t) do t[k] = nil end end
    e.StaticPopupDialogs = {}
    e.C_Timer = { After = Nothing }
    e.hooksecurefunc = Nothing
    e.issecretvalue = false
    return setmetatable(e, { __index = function(_, k)
        if _G[k] ~= nil then return _G[k] end
        if type(k) == "string" and (k:find("^C_") or k:find("^Merchant") or k:find("^BuybackBG") or k:find("^KrowiEVU_") or k == "Enum" or k == "CreateFrame") then return any end
    end })
end
local L = setmetatable({}, { __index = function(_, k) return "<" .. k .. ">" end })

-- [[ Search ]] --
-- What a search for the text shows of a vendor with two items and two currencies; the second item's name arrives late
local function Search(isModern, text, loaded, currencyNames)
    local e = Env()
    local requested, waiting = {}, false
    local names = { [11] = "Red Mount", [12] = loaded and "Blue Mount" or nil }
    e.LE_LOOT_FILTER_ALL, e.LE_LOOT_FILTER_BOE, e.LE_LOOT_FILTER_CLASS = 1, 2, 3
    e.GetMerchantNumItems = function() return 4 end
    e.GetMerchantItemID = function(i) return i <= 2 and 10 + i or nil end
    e.SetMerchantFilter, e.GetMerchantFilter = Nothing, function() return 1 end
    e.C_Item = setmetatable({ GetItemInfo = function(id) return names[id] end, IsItemDataCachedByID = function(id) return names[id] ~= nil end,
        RequestLoadItemDataByID = function(id) requested[#requested + 1] = id end }, { __index = function() return any end })
    e.CurrencyContainerUtil = { GetCurrencyContainerInfo = function(id, num, name) return name and name .. " container", 1, num end }
    e.KrowiEVU_SearchBox = { GetText = function() return text end }
    local addon = { L = L, Util = { IsModern = isModern, IsMainline = isModern, L = L }, Metadata = { Prefix = "KrowiEVU" }, Gui = {}, Options = { db = { profile = {} } } }
    addon.Gui.MerchantItemSlot = { WaitForItemInfo = function() waiting = true end, GetItemInfo = function(i)
        if i <= 2 then return { name = names[10 + i] } end
        return { name = currencyNames[i - 2], currencyID = i }
    end }
    Load("Filters.lua", e, "x", addon)
    local filters = addon.Filters
    filters.db = { profile = { Gear = {}, Sort = { By = "Vendor" } }, global = {} }
    filters.RecordRecipe, filters.ValidateGear = Nothing, function() return true end
    local function Shown(filter)
        filters:SetFilter(filter)
        return table.concat(filters:BuildList({}), ",")
    end
    local shown = Shown(e.KrowiEVU_LE_LOOT_FILTER_SEARCH)
    return shown, table.concat(requested, ","), waiting
end
for _, client in ipairs({ { "Retail", true }, { "Classic", false } }) do
    local name, isModern = client[1], client[2]
    local coins = { "Red Coin", "Blue Coin" }
    local shown, requested, waiting = Search(isModern, "mount", false, coins)
    Check(name .. ", search mount, a name not loaded", shown, "1")
    Check(name .. ", the name is asked for", requested, "12")
    Check(name .. ", the list waits for it", waiting, true)
    shown, requested, waiting = Search(isModern, "mount", true, coins)
    Check(name .. ", search mount, the name arrived", shown, "1,2")
    Check(name .. ", nothing asked for", requested .. tostring(waiting), "false")
    Check(name .. ", search RED", (Search(isModern, "RED", true, coins)), "1,3")
    Check(name .. ", search for the drawn currency name", (Search(isModern, "coin container", true, coins)), "3,4")
    Check(name .. ", a currency without a name", (Search(isModern, "red", true, { "Red Coin" })), "1,3,4")
    Check(name .. ", an empty search", (Search(isModern, "", false, coins)), "1,2,3,4")
end

-- [[ The bulk purchase question ]] --
do
    local e = Env()
    local addon = { L = L, Util = { L = L }, Gui = {} }
    Load("Gui/BulkPurchase/BulkPurchaseMixin.lua", e, "x", addon)
    Check("the bulk purchase question is translated", e.StaticPopupDialogs.KEVU_BULK_CONFIRM.text, "<Bulk purchase confirmation>")
    for _, locale in ipairs({ "enUS", "deDE", "frFR", "itIT", "ruRU", "zhCN" }) do
        local text = Read("Localization/" .. locale .. ".lua"):match('L%["Bulk purchase confirmation"%] = "([^"]*)"')
        Check(locale .. " has it, with the amount before the item", text ~= nil and text:find("%%d.*%%s") ~= nil, true)
        for _, key in ipairs({ "Gold total", "Have", "Need" }) do
            Check(locale .. " has " .. key, Read("Localization/" .. locale .. ".lua"):find('L["' .. key .. '"] = ', 1, true) ~= nil, true)
        end
    end
    local tooltip = Read("Gui/TokenBanner/TokenMixin.lua")
    Check("no English literal in the token tooltip", tooltip:find("Total Gold Cost", 1, true) or tooltip:find("Line%('") or false, false)
end

-- [[ The grid and the path in the options menu ]] --
-- The window is 336 x 444 at 2 columns and 5 rows; a column is 165 wide and a row 52 high
local function Options(screenWidth, screenHeight, scale)
    local e = Env()
    e.UIParent = { GetEffectiveScale = function() return 1 end, GetWidth = function() return screenWidth end, GetHeight = function() return screenHeight end,
        GetRight = function() return screenWidth end }
    e.MerchantFrame = setmetatable({ GetEffectiveScale = function() return scale end, GetSize = function() return 336, 444 end,
        GetLeft = Nothing, GetTop = Nothing, selectedTab = 1 }, { __index = function() return any end })
    e.MerchantMoneyInset = setmetatable({ GetHeight = function() return 23 end }, { __index = function() return any end })
    e.GAMEMENU_OPTIONS = "OPTIONS"
    local prompts = {}
    e.LibStub = function() return { ShowNumericInput = function(options, _, _, _, callback)
        prompts[#prompts + 1] = type(options) == "table" and options.Callback or callback
    end } end
    local profile = { NumRows = 5, NumColumns = 2, TokenBanner = {}, ShowHideOption = true }
    local question
    e.StaticPopup_IsCustomGenericConfirmationShown = Nothing
    e.StaticPopup_ShowCustomGenericConfirmation = function(data) question = data.text end
    local buttons = {}
    local builder = setmetatable({ CreateButtonAndAdd = function(_, _, text, func) buttons[#buttons + 1] = { text, func } end }, { __index = function() return any end })
    local container = { OffsetX = 12, OffsetMerchantInfoY = 8, ItemWidth = 153, ItemHeight = 44, DefaultMerchantInfoNumColumns = 2, DefaultMerchantInfoNumRows = 5,
        LoadMaxNumItemSlots = Nothing, Refresh = Nothing }
    local strings = getmetatable("").__index
    local function ReplaceVars(str, vars) return (str:gsub("{(%w+)}", function(k) return vars[k] end)) end
    strings.K_ReplaceVars = ReplaceVars
    local addon = { L = L, Util = { L = L, IsModern = true, IsMainline = false, Strings = { ReplaceVars = ReplaceVars } }, Metadata = { Title = "KEVU", Prefix = "KrowiEVU" },
        Options = { db = { profile = profile } }, MenuBuilder = { New = function() return builder end },
        Gui = { MerchantItemsContainer = container, OptionsButton = {}, Paging = any, TokenBanner = { Update = Nothing, CreateOptionsMenu = Nothing } } }
    Load("Gui/MerchantFrame.lua", e, "x", addon)
    Load("Gui/OptionsButton/OptionsButtonMixin.lua", e, "x", addon)
    L["Are you sure you want to hide the options button?"] = "{gameMenu} {interface} {addOns}"
    local mixin = e.KrowiEVU_OptionsButtonMixin
    mixin.HookScript = Nothing
    mixin:OnLoad()
    mixin:CreateMenu(any)
    for _, button in ipairs(buttons) do button[2]() end
    return profile, prompts[1], prompts[2], question
end
do
    local profile, setRows, setColumns, question = Options(1920, 1080, 1)
    setRows(99)
    Check("99 rows typed on a 1920 x 1080 screen", profile.NumRows, 17)
    setColumns(99)
    Check("99 columns typed", profile.NumColumns, 11)
    setRows(3)
    setColumns(4)
    Check("a grid that fits is taken as typed", profile.NumColumns .. "x" .. profile.NumRows, "4x3")
    profile.NumRows, profile.NumColumns = 30, 20
    setRows(40)
    setColumns(25)
    Check("a grid already past the screen does not grow", profile.NumColumns .. "x" .. profile.NumRows, "20x30")
    setRows(25)
    Check("it may shrink", profile.NumRows, 25)
    profile, setRows, setColumns = Options(1920, 1080, 0.5)
    setColumns(99)
    Check("99 columns typed with the window at half scale", profile.NumColumns, 23)
    profile, setRows, setColumns = Options(300, 200, 1)
    setRows(9)
    setColumns(9)
    Check("a screen smaller than the window keeps the grid", profile.NumColumns .. "x" .. profile.NumRows, "2x5")
    Check("the path to the settings", question, "<Game Menu> OPTIONS <AddOns>")
    Check("the French question has the path", Read("Localization/frFR.lua"):match('hide the options button%?"%] = (.-)\r?\nL%[') :find("{interface}", 1, true) ~= nil, true)
end

print(failed == 0 and "All passed" or failed .. " failed")
os.exit(failed == 0 and 0 or 1)