-- Run from the repo root with the kit's Lua: lua51\lua.exe docs\work\2026-12-23-bulk-currency\repro.lua
-- Loads the real file on small stand-ins for the game. Exits 1 on a failure.
local root = arg[1] or "."
local failed = 0
local function Check(name, got, want)
    local ok = got == want
    if not ok then failed = failed + 1 end
    print((ok and "PASS " or "FAIL ") .. name .. ": got " .. tostring(got) .. ", want " .. tostring(want))
end
local function Env()
    local e = {}
    e._G = e
    return setmetatable(e, { __index = _G })
end
local function Load(path, env, addon)
    local f = assert(io.open(root .. "/" .. path, "rb"))
    local s = f:read("*a"):gsub("^\239\187\191", "")
    f:close()
    local chunk = assert(loadstring(s, "@" .. path))
    setfenv(chunk, env)
    chunk("x", addon)
end
local function Nothing() end
local L = setmetatable({}, { __index = function(_, k) return k end })
-- Shift-clicks the vendor's slots in the order given and returns the last click's maximum
local function Click(...)
    local e = Env()
    local links = { "item:1:", "currency:2", "item:3:" }
    e.C_Container = { GetContainerNumFreeSlots = function(bag) if bag == 0 then return 10, 0 end end,
        GetContainerNumSlots = function() return 0 end }
    e.C_Item = { GetItemFamily = Nothing, GetItemCount = Nothing, GetItemInfo = Nothing }
    e.StaticPopupDialogs, e.ITEM_UNIQUE = {}, "Unique"
    e.strmatch, e.floor, e.ceil, e.min, e.max = string.match, math.floor, math.ceil, math.min, math.max
    e.CreateFrame = function() return { RegisterEvent = Nothing, SetScript = Nothing } end
    e.MerchantFrame, e.ChatFrame1EditBox = { selectedTab = 1 }, { HasFocus = Nothing }
    e.IsShiftKeyDown, e.IsControlKeyDown = function() return true end, Nothing
    e.GetMerchantItemMaxStack = function() return 20 end
    e.GetMerchantItemLink = function(i) return links[i] end
    e.GetMerchantItemCostInfo = function() return 1 end
    e.GetMerchantItemCostItem = function() return 1, 5, "currency:9" end
    e.C_CurrencyInfo = { GetCurrencyInfoFromLink = function(link)
        return { maxQuantity = 0, quantity = link == "currency:9" and 500 or 0 }
    end }
    e.C_TooltipInfo = { GetItemByID = function(id)
        return { lines = { { leftText = id == 1 and "Unique" or "Common" } } }
    end }
    e.MerchantItemButton_OnClick = Nothing
    Load("Gui/BulkPurchase/BulkPurchaseMixin.lua", e, { L = L, Util = { IsModern = true }, Gui = { MerchantItemSlot = {
        GetItemInfo = function(i)
            return { name = links[i], price = 0, stackCount = 1, numAvailable = -1, hasExtendedCost = true }
        end } } })
    local m = e.KrowiEVU_BulkPurchaseMixin
    m.SetStackClick, m.Show = Nothing, Nothing
    for _, slot in ipairs({ ... }) do m:OnModifiedClick({ GetID = function() return slot end }, "LeftButton") end
    return m.max
end
Check("a currency, clicked first", Click(2), 100)
Check("a currency after a unique item", Click(1, 2), 100)
Check("a currency after an ordinary item", Click(3, 2), 100)
Check("a unique item", Click(1), 1)
Check("a unique item after a currency", Click(2, 1), 1)
os.exit(failed == 0 and 0 or 1)