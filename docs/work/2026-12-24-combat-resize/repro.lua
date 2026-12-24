-- Run from the repo root with the kit's Lua: lua51\lua.exe docs\work\2026-12-24-combat-resize\repro.lua
-- Loads the real Gui/MerchantFrame.lua on small stand-ins for the game. Exits 1 on a failure.
local root = arg[1] or "."
local failed = 0
local function Check(name, got, want)
    local ok = got == want
    if not ok then failed = failed + 1 end
    print((ok and "PASS " or "FAIL ") .. name .. ": got " .. tostring(got) .. ", want " .. tostring(want))
end
local function Nothing() end

-- One vendor window: Combat and Protected are the game's state, Blocked counts the ADDON_ACTION_BLOCKED errors
local function Setup()
    local game = { Combat = false, Protected = false, Blocked = 0, Calls = 0 }
    local scripts = {}
    local function Frame()
        return setmetatable({}, { __index = function(self, key)
            if key == "GetHeight" then return function() return 23 end end
            if key == "SetScript" then
                return function(frame, script, handler) if script == "OnEvent" then scripts[frame] = handler end end
            end
            if key == "RegisterEvent" then
                return function(frame, event) rawset(frame, "events", rawget(frame, "events") or {}) frame.events[event] = true end
            end
            if key == "UnregisterEvent" then
                return function(frame, event) if rawget(frame, "events") then frame.events[event] = nil end end
            end
            if key == "events" or key == "selectedTab" then return nil end
            return Nothing
        end })
    end
    local window = Frame()
    local width, height = 336, 444
    window.GetSize = function() return width, height end
    window.IsProtected = function() return game.Protected end
    window.SetSize = function(_, w, h)
        game.Calls = game.Calls + 1
        if game.Combat and game.Protected then
            game.Blocked = game.Blocked + 1
            return
        end
        width, height = w, h
    end
    window.selectedTab = 1

    local env = { MerchantFrame = window, REPAIR_ALL_ITEMS = "Repair", CreateFrame = Frame, hooksecurefunc = Nothing,
        InCombatLockdown = function() return game.Combat end }
    setmetatable(env, { __index = function(self, key)
        if _G[key] ~= nil then return _G[key] end
        local frame = Frame()
        rawset(self, key, frame)
        return frame
    end })
    local profile = { NumColumns = 2, NumRows = 5 }
    local addon = { L = setmetatable({}, { __index = function(_, k) return k end }), Util = { IsModern = true },
        Options = { db = { profile = profile } },
        Gui = { Paging = { IsShown = function() return true end }, MerchantItemsContainer = {
            OffsetX = 12, ItemWidth = 153, OffsetMerchantInfoY = 8, ItemHeight = 44,
            DefaultMerchantInfoNumColumns = 2, DefaultMerchantInfoNumRows = 5 } } }
    local file = assert(io.open(root .. "/Gui/MerchantFrame.lua", "rb"))
    local source = file:read("*a"):gsub("^\239\187\191", "")
    file:close()
    local chunk = assert(loadstring(source, "@Gui/MerchantFrame.lua"))
    setfenv(chunk, env)
    chunk("x", addon)

    game.Window, game.Profile, game.Resize = window, profile, addon.Gui.MerchantFrame.SetMerchantFrameSize
    game.Size = function() return width .. "x" .. height end
    game.LeaveCombat = function()
        game.Combat = false
        for frame, handler in pairs(scripts) do
            if rawget(frame, "events") and frame.events.PLAYER_REGEN_ENABLED then
                handler(frame, "PLAYER_REGEN_ENABLED")
            end
        end
    end
    return game
end

local BASE, WIDER = "348x456", "513x456" -- 2 and 3 columns

local g = Setup()
g.Resize()
Check("out of combat: resized", g.Size(), BASE)

g = Setup()
g.Combat, g.Profile.NumColumns = true, 3
g.Resize()
Check("in combat, window not protected: resized at once", g.Size(), WIDER)
g.Calls = 0
g.LeaveCombat()
Check("in combat, window not protected: nothing left for after combat", g.Calls, 0)

g = Setup()
g.Protected, g.Profile.NumColumns = true, 3
g.Resize()
Check("out of combat, window protected: resized at once", g.Size(), WIDER)

g = Setup()
g.Resize()
g.Combat, g.Protected, g.Profile.NumColumns = true, true, 3
g.Resize()
g.Resize()
Check("in combat, window protected: no blocked calls", g.Blocked, 0)
Check("in combat, window protected: size kept", g.Size(), BASE)
g.Calls = 0
g.LeaveCombat()
Check("after that combat: resized", g.Size(), WIDER)
Check("after that combat: resized once", g.Calls, 1)
g.Calls, g.Combat = 0, true
g.LeaveCombat()
Check("after the next combat, nothing skipped: not resized again", g.Calls, 0)

g = Setup()
g.Resize()
g.Combat, g.Protected, g.Profile.NumColumns = true, true, 3
g.Resize()
g.Window.selectedTab = 2
g.LeaveCombat()
Check("Buyback chosen before combat ends: Buyback's size", g.Size(), BASE)

os.exit(failed == 0 and 0 or 1)