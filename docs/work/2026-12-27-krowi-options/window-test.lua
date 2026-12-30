-- Run from the repo root with the kit's Lua: lua51\lua.exe docs\work\2026-12-27-krowi-options\window-test.lua
-- Loads the addon's options files, Filters.lua and the libraries they use, all real, on small stand-ins for the game, and
-- uses every row as the options window does. What draws is proven in the game (/kevutest). Exits 1 on a failure.
local failed, passed = 0, 0
local function Check(name, got, want)
    if got == want then
        passed = passed + 1
    else
        failed = failed + 1
        print(("FAIL %s: got %s, want %s"):format(name, tostring(got), tostring(want)))
    end
end
local function Nothing() end
local function ReadFile(path)
    local f = assert(io.open(path, "rb"))
    local s = f:read("*a"):gsub("^\239\187\191", "")
    f:close()
    return s
end
local function Manifest(path, files)
    files = files or {}
    local folder = path:match("^(.*/)")
    for tag, _, file in ReadFile(path):gsub("<!%-%-.-%-%->", ""):gmatch("<(%a+)%s+file=([\"'])(.-)%2") do
        file = folder .. file:gsub("\\", "/")
        if tag == "Script" then files[#files + 1] = file else Manifest(file, files) end
    end
    return files
end

-- A frame, or anything else of the game, that takes every call and gives itself back
local function Stub()
    return setmetatable({}, { __index = function(t, k)
        if type(k) == "string" and k:match("^[A-Z]") then
            return function() return t end
        end
    end, __call = function(t) return t end })
end

-- One client with the addon's options loaded. saved: the saved variables; more: globals another addon would have made
local function Client(locale, isRetail, saved, more)
    local e = { Calls = {}, Opened = {}, Errors = {}, Pending = {} }
    e._G = e
    setmetatable(e, { __index = function(_, k)
        if rawget(_G, k) ~= nil then return _G[k] end
        if type(k) == "string" and k:match("^[A-Z][A-Z0-9_]+$") and not k:match("^LE_") and not k:match("^SLASH") and not k:match("^KROWI") and not k:match("^WOW_") then return "<" .. k .. ">" end
    end })
    e.strmatch, e.strfind, e.format, e.strlower, e.gsub, e.strsub = string.match, string.find, string.format, string.lower, string.gsub, string.sub
    e.floor, e.ceil, e.min, e.max, e.sort, e.tinsert, e.tremove = math.floor, math.ceil, math.min, math.max, table.sort, table.insert, table.remove
    e.strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
    e.wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
    e.tContains = function(t, v) for _, x in ipairs(t) do if x == v then return true end end return false end
    e.strsplittable = function(sep, s) local r = {} for p in s:gmatch("[^" .. sep .. "]+") do r[#r + 1] = p end return r end
    e.Mixin = function(o, ...) for i = 1, select("#", ...) do for k, v in pairs((select(i, ...))) do o[k] = v end end return o end
    e.CreateFrame = Stub
    e.GetLocale = function() return locale end
    e.GetBuildInfo = function() return isRetail and "12.1.5" or "5.5.4", "1", "", isRetail and 120105 or 50504 end
    e.WOW_PROJECT_MAINLINE, e.WOW_PROJECT_ID = 1, isRetail and 1 or 19
    e.WOW_PROJECT_CLASSIC, e.WOW_PROJECT_BURNING_CRUSADE_CLASSIC, e.WOW_PROJECT_MISTS_CLASSIC = 2, 5, 19
    e.GetRealmName, e.UnitName, e.UnitClass, e.UnitRace, e.UnitFactionGroup, e.GetCurrentRegion = function() return "Realm" end,
        function() return "Name" end, function() return "Mage", "MAGE" end, function() return "Human", "Human" end, function() return "Alliance" end, function() return 3 end
    e.C_AddOns = { IsAddOnLoaded = function() return e.AlreadyKnownLoaded or false end, GetAddOnMetadata = function(name, field)
        if name == "Krowi_AchievementFilter" then return e.KafVersion end
        return ({ ["X-Prefix"] = "KrowiEVU", ["X-Acronym"] = "KEVU", Title = "Extended Vendor UI", Version = "24.10", Author = "Krowi", ["X-Slug"] = "krowi-extended-vendor-ui" })[field] or field
    end }
    e.Enum = setmetatable({}, { __index = function() return setmetatable({}, { __index = function() return 0 end }) end })
    e.C_Timer = { After = function(_, f) e.Pending[#e.Pending + 1] = f end }
    e.geterrorhandler = function() return function(m) e.Errors[#e.Errors + 1] = m end end
    e.CallErrorHandler = function(m) e.Errors[#e.Errors + 1] = m end
    e.UISpecialFrames, e.SlashCmdList, e.StaticPopupDialogs = {}, {}, {}
    e.UIErrorsFrame = { AddMessage = function(_, m) e.Message = m end }
    e.Settings = { RegisterCanvasLayoutCategory = function(_, name) e.Category = name return {} end, RegisterAddOnCategory = Nothing }
    e.UIParent, e.GameTooltip = Stub(), Stub()
    e.MerchantFrame = { Shown = false, IsShown = function(self) return self.Shown end }
    e.KrowiEVU_OptionsButton = { ShowHide = function() e.Calls.ShowHide = (e.Calls.ShowHide or 0) + 1 end, UpdateHighlight = function() e.Calls.Highlight = (e.Calls.Highlight or 0) + 1 end }
    e.hooksecurefunc = Nothing
    e.securecallfunction = function(f, ...) return f(...) end
    local anyColor = setmetatable({}, { __index = function() return { r = 1, g = 1, b = 1, colorStr = "ffffffff", hex = "|cffffffff", GenerateHexColor = function() return "ffffffff" end } end })
    e.QuestDifficultyColors, e.ITEM_QUALITY_COLORS, e.RAID_CLASS_COLORS, e.QuestDifficultyHighlightColors = anyColor, anyColor, anyColor, anyColor
    e.GetClassColor = function() return 1, 1, 1, "ffffffff" end
    e.GetFontInfo = function() return { color = anyColor[1] } end
    for name, value in pairs(saved or {}) do e[name] = value end
    for name, value in pairs(more or {}) do e[name] = value end

    local addonName, addon = "Krowi_ExtendedVendorUI", {}
    local function Load(path)
        local chunk = assert(loadstring(ReadFile(path), "@" .. path))
        setfenv(chunk, e)
        chunk(addonName, addon)
    end
    -- string.K_... of Krowi_Util goes on the shared string table: the last client loaded owns it, as one session does
    for _, path in ipairs(Manifest("Libs/Files.xml")) do
        if not path:find("LibDBIcon") and not path:find("Krowi_Menu/") and not path:find("Libs/Libs.lua", 1, true) then
            Load(path)
        end
    end
    e.KROWI_LIBMAN:NewAddon(addonName, addon, { SetCurrent = true, SetUtil = true, SetMetaData = true, InitLocalization = true, SilentLocalization = true })
    addon.CurrencyLib = e.KROWI_LIBMAN:GetLibrary("Krowi_Currency_2")
    local real = e.LibStub
    e.LibStub = setmetatable({}, { __index = real, __call = function(_, name, silent)
        if name == "LibDBIcon-1.0" then return { Refresh = function() e.Calls.Icon = (e.Calls.Icon or 0) + 1 end } end
        if name == "Krowi_PopupDialog_2" then return { ShowExternalLink = function(url) e.Link = url end } end
        return real(name, silent)
    end })
    -- The shared window: the library's own checks of the config, and a stand-in for what it draws
    local lib = e.KROWI_LIBMAN:GetLibrary("Krowi_Options_2")
    local create = lib.CreateWindow
    lib.CreateWindow = function(config)
        e.Config, e.RealTab = config, create(config)
        return { Open = function(_, id) e.Opened[#e.Opened + 1] = id or "nil" end, IsShown = function() return e.WindowShown end,
            Refresh = function() e.Calls.Refresh = (e.Calls.Refresh or 0) + 1 end,
            GetFrame = function() return { Raise = function() e.Calls.Raise = (e.Calls.Raise or 0) + 1 end, AskConfirm = function(_, text, onYes) e.Question, e.Yes = text, onYes end } end }
    end
    for _, path in ipairs(Manifest("Api/Files.xml")) do Load(path) end
    for _, path in ipairs(Manifest("Localization/Files.xml")) do Load(path) end
    addon.Icon = { Show = function() e.Calls.IconShow = true end, Hide = function() e.Calls.IconHide = true end }
    for _, path in ipairs(Manifest("Options/Files.xml")) do Load(path) end
    addon.Gui = {
        OptionsButton = { UpdateView = function() e.Calls.View = (e.Calls.View or 0) + 1 addon.Options.Window.RequestRefresh() end },
        MerchantItemsContainer = { LoadMaxNumItemSlots = function() e.Calls.Slots = (e.Calls.Slots or 0) + 1 end, RequestUpdate = function() e.Calls.Items = (e.Calls.Items or 0) + 1 end },
        MerchantFrame = { ClampTypedGrid = function() return 12, 9 end },
        TokenBanner = { Update = function() e.Calls.Tokens = (e.Calls.Tokens or 0) + 1 end },
        WindowMover = { GetOtherMover = function() return e.OtherMover end, Reset = function() e.Calls.Reset = true end,
            SetRememberPosition = function(v) addon.Options.db.profile.Window.RememberPosition = v end,
            OnProfileChanged = function() e.Calls.Mover = (e.Calls.Mover or 0) + 1 end },
    }
    Load("Filters.lua")
    addon.Options:Load(true)
    e.Addon = addon
    function e.Row(section, id)
        for _, element in ipairs(e.Config.GetElements(section)) do
            if element.Option and element.Option.Id == id then return element.Option end
        end
        error("no row " .. id .. " in " .. section)
    end
    function e.Flush()
        local pending = e.Pending
        e.Pending = {}
        for _, f in ipairs(pending) do f() end
    end
    return e
end

local locales = { "enUS", "deDE", "frFR", "itIT", "ruRU", "zhCN" }

-- [[ Every row, on both kinds of client and in every language ]] --
for _, isRetail in ipairs({ true, false }) do
    for _, locale in ipairs(locales) do
        local c = Client(locale, isRetail)
        local where = locale .. (isRetail and " Retail" or " Mists")
        local rows, bare = 0, {}
        for _, group in ipairs(c.Config.Groups) do
            Check(where .. " group name", type(group.Name), "string")
            for _, id in ipairs(group.Sections) do
                Check(where .. " " .. id .. " help", (c.Config.GetHelp(id).Blocks[1].Text or ""):find("^Section") == nil, true)
                for _, element in ipairs(c.Config.GetElements(id)) do
                    local option = element.Option
                    if option then
                        rows = rows + 1
                        local label, description = option:GetLabel(), option:GetDescription()
                        Check(where .. " " .. option.Id .. " name", type(label) == "string" and label ~= "", true)
                        Check(where .. " " .. option.Id .. " explanation", type(description) == "string" and description ~= "" and not description:find(" Desc$"), true)
                        local value = option:Get()
                        option:IsHidden() option:IsDisabled() option:GetNeedsReload()
                        Check(where .. " " .. option.Id .. " at its default", option:IsChanged(), false)
                        if option.Type == "select" then
                            local found
                            for _, pair in ipairs(option:GetValues()) do
                                Check(where .. " " .. option.Id .. " choice text", type(pair[2]), "string")
                                found = found or pair[1] == value
                            end
                            Check(where .. " " .. option.Id .. " value is a choice", found, true)
                        elseif option.Type == "range" then
                            local low, high = option:GetRange()
                            Check(where .. " " .. option.Id .. " in range", value >= low and value <= high, true)
                        end
                    elseif element.Kind == "Header" or element.Kind == "Note" then
                        Check(where .. " " .. id .. " text", type(element.Text), "string")
                    end
                end
                Check(where .. " " .. id .. " nothing changed", c.Config.ChangedCount(id), 0)
            end
        end
        Check(where .. " rows", rows, 27)
        Check(where .. " Housing Quantity hidden", c.Row("filter", "HousingQuantity"):IsHidden(), not isRetail)
        Check(where .. " overview", #c.Config.GetElements("overview") == 4 and type(c.Config.SectionName("overview")), "string") -- Two groups, each a heading and its cards
        Check(where .. " errors", table.concat(c.Errors, "\n"), "")
        Check(where .. " Settings page", c.Category, "Extended Vendor UI")
    end
end

-- [[ Setting, saving and resetting ]] --
local c = Client("enUS", true)
local options, filters = c.Addon.Options, c.Addon.Filters
c.Row("grid", "NumRows"):Set(9)
Check("vendor closed: only the slots are made", tostring(c.Calls.View) .. " " .. tostring(c.Calls.Slots), "nil 1")
c.MerchantFrame.Shown = true
c.Row("grid", "NumRows"):Set(8)
Check("rows saved", options.db.profile.NumRows, 8)
Check("rows redraw", c.Calls.View, 1)
c.Row("grid", "NumRows"):Set(8)
Check("the same value redraws nothing", c.Calls.View, 1)
Check("one changed", c.Config.ChangedCount("grid"), 1)
c.Config.ResetSection("grid")
Check("rows back", options.db.profile.NumRows .. " " .. c.Config.ChangedCount("grid"), "5 0")

local housing = c.Row("filter", "HousingQuantity")
for _, case in ipairs({ { "5", 5 }, { "abc", 5 }, { "0", 1 }, { "5000", 999 }, { "2.7", 2 } }) do
    housing:Set(case[1])
    Check("housing quantity " .. case[1], filters.db.profile.HousingQuantity, case[2])
end
Check("search between vendors follows its parent", c.Row("filter", "RememberSearchBetweenVendors"):IsDisabled(), not options.db.profile.RememberSearch)
c.Row("filter", "RememberSearch"):Set(not options.db.profile.RememberSearch)
Check("and again when that changes", c.Row("filter", "RememberSearchBetweenVendors"):IsDisabled(), not options.db.profile.RememberSearch)

local mark, look, color = c.Row("collected", "MarkCollected.Enabled"), c.Row("collected", "MarkCollected.Look"), c.Row("collected", "MarkCollected.Color")
Check("mark off without Already Known", mark:Get(), false)
c.AlreadyKnownLoaded = true
Check("mark follows Already Known", tostring(mark:Get()) .. " " .. tostring(mark:IsChanged()), "true false")
mark:Set(false)
Check("mark's own choice", tostring(filters.db.profile.MarkCollected.Enabled) .. " " .. tostring(mark:IsChanged()), "false true")
mark:Reset()
Check("reset follows again", filters.db.profile.MarkCollected.Enabled, nil)
Check("color off without Custom", color:IsDisabled(), true)
look:Set("Custom")
Check("color on with Custom", color:IsDisabled(), false)
local before = filters.db.defaults.profile.MarkCollected.Color.r
color:Set({ 0.25, 0.5, 0.75 })
local saved = filters.db.profile.MarkCollected.Color
Check("color saved", saved.r .. " " .. saved.g .. " " .. saved.b, "0.25 0.5 0.75")
Check("the default is untouched", filters.db.defaults.profile.MarkCollected.Color.r, before)
Check("color changed", color:IsChanged(), true)
c.Config.ResetSection("collected")
Check("color and look back", c.Config.ChangedCount("collected"), 0)

c.OtherMover = "BlizzMove"
Check("another mover greys Movable", c.Row("window", "Window.Movable"):IsDisabled(), true)
Check("and is named", c.Row("window", "Window.Movable"):GetDescription():find("BlizzMove", 1, true) ~= nil, true)
c.Row("window", "Window.RememberPosition"):Set(false)
Check("remember saved", options.db.profile.Window.RememberPosition, false)
c.Row("window", "Window.ResetPosition"):Set()
Check("reset position", c.Calls.Reset, true)
c.Row("buttons", "ShowMinimapIcon"):Set(not options.db.profile.ShowMinimapIcon)
Check("minimap icon follows", c.Calls.IconShow or c.Calls.IconHide, true)
c.Row("tokens", "TokenBanner.Format"):Set("Need")
Check("token banner redraws as the gear menu does", c.Calls.View, 3)
c.MerchantFrame.Shown = false

-- [[ Opening ]] --
options:Open() options.Open() options:Open("nonsense") options:Open("tokens")
c.SlashCmdList.KEVU("") c.SlashCmdList.KEVU(" Grid ")
Check("opened", table.concat(c.Opened, ","), "nil,nil,nil,tokens,nil,grid")
Check("each time in front", c.Calls.Raise, 6)
Check("lands on the overview", c.Config.Landing(), "overview")
options.db.global.OptionsWindow.LastSection = "bulk"
Check("then on the last section", c.Config.Landing(), "bulk")
Check("the slash command's name", c.SLASH_KEVU1, "/kevu")

-- [[ Refresh from outside ]] --
options.Window.RequestRefresh() c.Flush()
Check("no refresh while closed", c.Calls.Refresh, nil)
c.WindowShown = true
options.Window.RequestRefresh() options.Window.RequestRefresh() c.Flush()
Check("one refresh for two asks", c.Calls.Refresh, 1)

-- [[ Profiles ]] --
for _, set in ipairs({ { "Options", 2 }, { "Filters", 4 } }) do
    local profiles = c.Config.GetElements("profiles")[set[2]].Profiles
    local icons, movers = c.Calls.Icon or 0, c.Calls.Mover or 0
    Check(set[1] .. " profile", profiles.Current() .. " " .. table.concat(profiles.List(), ","), "Default Default")
    profiles.Switch("Second")
    Check(set[1] .. " switched", profiles.Current(), "Second")
    profiles.Copy("Default") profiles.Reset() profiles.Switch("Default") profiles.Delete("Second")
    Check(set[1] .. " deleted", table.concat(profiles.List(), ","), "Default")
    Check(set[1] .. " handler ran", (c.Calls.Icon - icons) .. " " .. (c.Calls.Mover - movers), set[1] == "Options" and "4 4" or "0 0")
end
c.MerchantFrame.Shown = true
local views, glows = c.Calls.View, c.Calls.Highlight
options.RefreshProfile()
Check("an open vendor redraws", c.Calls.View, views + 1)
Check("the gear's glow follows the profile", c.Calls.Highlight, glows + 1)

-- [[ A row that errors while its section resets ]] --
do
    local e = Client("enUS", true)
    local rows, columns = e.Row("grid", "NumRows"), e.Row("grid", "NumColumns")
    rows:Set(9) columns:Set(3)
    rows.Changed = function() error("broken") end
    e.Config.ResetSection("grid")
    Check("the row after it still resets", e.Addon.Options.db.profile.NumColumns, 2)
    Check("its error is reported once", #e.Errors, 1)
end

-- [[ What plugins add ]] --
local inject = c.KrowiEVU.UtilApi.InjectOptions
local value, tint, asked = "a", { 1, 0, 0 }, nil
local args = inject:AddPluginTable("Test", "Test Plugin", "What it does", function() return true end)
inject:AddTable(args, "Pick", { order = 90, type = "select", name = "Pick", values = { a = "A", b = "B" }, get = function() return value end, set = function(_, v) value = v end,
    confirm = function(_, v) return v == "b" and "Sure?" end, validate = function(_, v) return v ~= "c" or "Not c" end })
inject:AddTable(args, "Tint", { order = 91, type = "color", name = "Tint", get = function() return unpack(tint) end, set = function(_, r, g, b) tint = { r, g, b } end })
inject:AddTable(args, "Gone", { order = 92, type = "toggle", name = "Gone", hidden = function() return true end, get = Nothing })
inject:AddTable(args, "Multi", { order = 93, type = "multiselect", name = "Multi", values = {}, get = Nothing })
inject:AddTable(args, "Late", { order = 94, type = "group", name = "Group", handler = { Read = function(_, info) return info[#info] end, Write = function(_, _, v) asked = v end },
    get = "Read", set = "Write", disabled = function() return true end, args = { Inner = { type = "input", name = "Inner" } } })
local alphaSet
local function SetAsked(_, v) asked = v end
inject:AddTable(args, "Rest", { order = 95, type = "group", name = "", disabled = true, plugins = { more = { Extra = { order = 1, type = "toggle", name = "Extra", get = Nothing, set = SetAsked } } }, args = {
    Switch = { order = 1, type = "toggle", name = "Switch", disabled = false, confirm = true, confirmText = "Really?", get = Nothing, set = SetAsked },
    Digits = { order = 2, type = "input", name = "Digits", pattern = "^%d+$", usage = "Only digits", get = function() return "1" end, set = SetAsked },
    Faded = { order = 3, type = "color", name = "Faded", hasAlpha = true, get = function() return 0, 0, 0, 0.4 end, set = function(_, _, _, _, a) alphaSet = a end },
    z = { type = "toggle", name = "Alpha", get = Nothing, set = SetAsked }, a = { type = "toggle", name = "Beta", get = Nothing, set = SetAsked },
    End = { order = -1, type = "toggle", name = "Last", get = Nothing, set = SetAsked },
} })
inject:AddTable("General.args.Icon.args.Minimap.args", "Deep", { type = "toggle", name = "Deep", get = Nothing, set = SetAsked })
inject:AddTable("Credits.args.SpecialThanks.args", "Line", { type = "description", name = "Thanks" })
inject:AddTable("General.args", "Mine", { type = "group", name = "Mine", args = { Go = { type = "execute", name = "Go", func = function() asked = "go" end } } })
local list, byName = {}, {}
for _, element in ipairs(c.Config.GetElements("plugins")) do
    local option = element.Option
    list[#list + 1] = option and (option:IsHidden() and "(" .. option:GetLabel() .. ")" or option:GetLabel()) or element.Kind .. ":" .. element.Text
    if option then byName[option:GetLabel()] = option end
end
local text = table.concat(list, ", ")
print("Plugins section: " .. text)
Check("plugins in order", text:find("Header:Test Plugin, Loaded, Note:What it does, Pick, Tint, (Gone), SubHeading:Group, Inner", 1, true) ~= nil, true)
Check("left out", byName.Multi, nil)
Check("read-only", tostring(byName.Loaded:Get()) .. " " .. tostring(byName.Loaded:IsDisabled()), "true true")
Check("choices", byName.Pick:GetValues()[2][2], "B")
Check("never repaired by the library", byName.Pick.Placeholder, "")
byName.Pick:Set("c")
Check("refused", value .. " " .. tostring(c.Message), "a Not c")
byName.Pick:Set("b")
Check("asks first", value .. " " .. tostring(c.Question), "a Sure?")
c.Yes()
Check("set after yes", value, "b")
c.Question = nil
byName.Pick:Set("a")
Check("a needs no question", value .. " " .. tostring(c.Question), "a nil")
byName.Tint:Set({ 0, 1, 0 })
Check("color", table.concat(byName.Tint:Get(), " "), "0 1 0")
Check("inherited get by name", byName.Inner:Get(), "Inner")
Check("inherited disabled", byName.Inner:IsDisabled(), true)
Check("its own disabled wins", byName.Switch:IsDisabled(), false)
byName.Switch:Set(true)
Check("a check box asks too", tostring(asked) .. " " .. c.Question, "nil Really?")
byName.Digits:Set("abc")
Check("pattern", tostring(asked) .. " " .. c.Message, "nil Only digits")
byName.Digits:Set("12")
Check("pattern met", asked, "12")
byName.Faded:Set({ 1, 1, 1 })
Check("transparency kept", alphaSet, 0.4)
Check("below zero goes last, ties by name", text:find("Last, Header", 1, true) ~= nil and text:find("Alpha, Beta", 1, true) ~= nil, true)
Check("a group's plugins table", byName.Extra ~= nil, true)
byName.Inner:Set("x")
Check("inherited set by name", asked, "x")
byName.Go:Set()
Check("former General page", asked, "go")
local again
for _, element in ipairs(c.Config.GetElements("plugins")) do
    if element.Option and element.Option:GetLabel() == "Pick" then again = element.Option end
end
Check("the same row on the next read", again, byName.Pick)

-- [[ Escape, with and without Krowi_AchievementFilter ]] --
local frame = { GetName = function() return "Krowi_Options_2_Window" end }
c.Config.OnCreated(frame) c.Config.OnCreated(frame)
Check("listed once", table.concat(c.UISpecialFrames, ","), "Krowi_Options_2_Window")
for version, listed in pairs({ ["109.0"] = 0, ["105.0"] = 0, ["104.0"] = 1 }) do
    local kaf = Client("enUS", true, nil, { KrowiAF_SpecialFrame = {}, KafVersion = version })
    kaf.Config.OnCreated(frame)
    Check("next to Achievement Filter " .. version, #kaf.UISpecialFrames, listed)
end

-- [[ A player's saved settings from 24.9 ]] --
local old = Client("enUS", true, {
    KrowiEVU_Options = { profileKeys = { ["Name - Realm"] = "Default" }, profiles = { Default = { NumRows = 7, NumColumns = 4, TokenBanner = { Format = "Have" } } } },
    KrowiEVU_Filters = { profileKeys = { ["Name - Realm"] = "Default" }, profiles = { Default = { HousingQuantity = 3, MarkCollected = { Look = "Custom", Color = { r = 0.5, g = 0.25, b = 1 } } } } },
})
Check("old grid", old.Row("grid", "NumRows"):Get() .. " " .. old.Row("grid", "NumColumns"):Get(), "7 4")
Check("old banner", old.Row("tokens", "TokenBanner.Format"):Get(), "Have")
Check("old filters", old.Row("filter", "HousingQuantity"):Get() .. " " .. table.concat(old.Row("collected", "MarkCollected.Color"):Get(), " "), "3 0.5 0.25 1")

-- [[ The new texts are in every file ]] --
local function Keys(locale)
    local keys = {}
    for key in ReadFile("Localization/" .. locale .. ".lua"):gmatch('\nL%["(.-)"%] = ') do keys[key] = true end
    return keys
end
local english = Keys("enUS")
for _, locale in ipairs(locales) do
    local keys, missing = Keys(locale), {}
    for key in pairs(english) do
        if (key:find("^Section ") or key:find("^Settings page") or key == "Buttons" or key == "Grid" or key == "Filter and search" or key == "Open options" or key == "Vendor window"
            or key == "Are you sure you want to hide the options button?" or key:find("^Money") or key:find("^Remember.* Desc") or key == "Rows Desc" or key == "Columns Desc") and not keys[key] then
            missing[#missing + 1] = key
        end
    end
    Check(locale .. " has the new texts", table.concat(missing, ", "), "")
end

print(("%d passed, %d failed"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
