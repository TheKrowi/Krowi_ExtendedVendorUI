-- Run from the repo root with the kit's Lua: lua51\lua.exe docs\work\2026-12-23-review-fixes\repro.lua
-- Loads the real files on small stand-ins for the game; each check failed before its fix. Exits 1 on a failure.
local root = arg[1] or "."
local failed = 0
local function Check(name, got, want)
    local ok = got == want
    if not ok then failed = failed + 1 end
    print((ok and "PASS " or "FAIL ") .. name .. ": got " .. tostring(got) .. ", want " .. tostring(want))
end
local function Env()
    local e = { timers = {}, now = 0 }
    e.C_Timer = { After = function(s, f) table.insert(e.timers, { e.now + s, f }) end }
    function e.Run(untilTime, hook)
        while true do
            table.sort(e.timers, function(a, b) return a[1] < b[1] end)
            local t = e.timers[1]
            if not t or t[1] > untilTime then break end
            table.remove(e.timers, 1)
            e.now = t[1]
            if hook then hook(e.now) end
            t[2]()
        end
    end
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
local util = {}
local function Buy(switchAt, changeAt)
    local e = Env()
    local vendor, bought, handlers = "A", { A = 0, B = 0 }, {}
    e.C_Container, e.C_Item, e.StaticPopupDialogs = {}, {}, {}
    e.strmatch, e.floor, e.min, e.max = string.match, math.floor, math.min, math.max
    e.CreateFrame = function()
        return { RegisterEvent = Nothing, SetScript = function(_, _, fn) handlers[#handlers + 1] = fn end }
    end
    e.GetMerchantItemLink = function(i) return "item:" .. vendor .. i end
    e.BuyMerchantItem = function(_, n) bought[vendor] = bought[vendor] + n end
    e.KrowiEVU_BulkPurchaseFrame = { Hide = Nothing }
    Load("Gui/BulkPurchase/BulkPurchaseMixin.lua", e, { L = L, Util = util, Gui = {} })
    local m = e.KrowiEVU_BulkPurchaseMixin
    m:DoPurchase(105, 3, "item:A3", 20)
    e.Run(30, function(now)
        if switchAt and vendor == "A" and now >= switchAt then
            vendor = "B"
            for _, h in ipairs(handlers) do h() end
        end
        if changeAt and now >= changeAt then vendor = "B" end -- the vendor's list changes, no close
    end)
    m.UpdateDisplay = Nothing
    return bought, m
end
local bought, m = Buy()
Check("105 items at one vendor", bought.A, 105)
bought = Buy(0.8)
Check("the next vendor opens at 0.8 s: bought there", bought.B, 0)
bought = Buy(nil, 0.8)
Check("the vendor's list changes at 0.8 s: bought of the other item", bought.B, 0)
m.max, m.preset = 10, 5
m.altCurrencyMode, m.split = false, 1
m:Left_Click()
Check("arrow down at 1", m.split, 1)
m.split = 10
m:Right_Click()
Check("arrow up at the maximum", m.split, 10)
m.altCurrencyMode, m.split = true, 5
m:Left_Click()
Check("arrow down at one purchase, paid in another currency", m.split, 5)
m.split = 10
m:Right_Click()
Check("arrow up at the maximum, paid in another currency", m.split, 10)
local opened = false
m.SetStackClick, m.Show = Nothing, function() opened = true end
local env = getfenv(m.AltCurrencyHandling)
env.GetMerchantItemCostInfo = function() return 0 end
env.MerchantItemButton_OnClick = Nothing
m.itemID, m.available, m.stack, m.fit = nil, -1, 20, 17
m:AltCurrencyHandling(3, {})
Check("room for 17, sold per 5: maximum", m.max, 15)
opened, m.fit = false, 3
m:AltCurrencyHandling(3, {})
Check("room for less than one purchase: the window opens", opened, false)
m.fit = 37
m:AltCurrencyHandling(3, {})
Check("room for 37, stacks of 20: the partial stack the Stack button starts with", m.partialFit, 15)
local clicked = false
env.MerchantItemButton_OnClick = function() clicked = true end
env.C_TooltipInfo = { GetItemByID = function() return { lines = { { leftText = "Unique" } } } end }
getfenv(m.AltCurrencyHandling).ITEM_UNIQUE = "Unique"
util.IsModern = true
m.itemID, m.preset, m.fit = 1, 5, 100
m:AltCurrencyHandling(3, {})
Check("a unique item: a plain purchase click", clicked, true)
os.exit(failed == 0 and 0 or 1)