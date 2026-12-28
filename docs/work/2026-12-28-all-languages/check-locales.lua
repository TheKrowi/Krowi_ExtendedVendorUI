-- Outside the game, from the checkout's root: <kit>\tools\lua51\lua.exe docs\work\2026-12-28-all-languages\check-locales.lua
-- Every language has every English text, no text of its own, and the same {names}, %d and %s as the English
local LANGUAGES = {'deDE', 'esES', 'esMX', 'frFR', 'itIT', 'koKR', 'ptBR', 'ruRU', 'zhCN', 'zhTW'}

local function Load(language)
    local texts, count = {}, {}
    local L = setmetatable({}, {__newindex = function(_, key, value)
        count[key] = (count[key] or 0) + 1
        texts[key] = value == true and key or value
    end})
    KrowiEVU = {PluginsApi = {LoadPluginLocalization = function() end}}
    local got
    local addon = {Localization = {NewLocale = function(name) got = name return L end, GetDefaultLocale = function() return L end}}
    setmetatable(addon.Localization, {__index = function() return function(name) got = name return L end end})
    assert(loadfile('Localization/' .. language .. '.lua'))('Krowi_ExtendedVendorUI', addon)
    if language ~= 'enUS' then assert(got == language, language .. ' registers ' .. tostring(got)) end
    return texts, count
end

-- The English fills its texts through the metatable too, so a repeated key shows
local function Marks(text)
    local marks = {}
    for mark in text:gmatch('{[^}]*}') do marks[#marks + 1] = mark end
    for mark in text:gmatch('%%[ds]') do marks[#marks + 1] = mark end
    table.sort(marks)
    return table.concat(marks, ' ')
end

local english, englishCount = Load('enUS')
local failed, checked = 0, 0
local function Fail(...) failed = failed + 1 print('FAIL', ...) end
for key, n in pairs(englishCount) do if n > 1 then Fail('enUS', key, 'twice') end end
for _, language in ipairs(LANGUAGES) do
    local texts, count = Load(language)
    for key, text in pairs(english) do
        checked = checked + 1
        if not texts[key] then Fail(language, key, 'missing')
        elseif Marks(texts[key]) ~= Marks(text) then Fail(language, key, Marks(text), Marks(texts[key])) end
    end
    for key, n in pairs(count) do
        if not english[key] then Fail(language, key, 'not in enUS') end
        if n > 1 then Fail(language, key, 'twice') end
    end
end
local files = assert(io.open('Localization/Files.xml')):read('*a')
for _, language in ipairs(LANGUAGES) do if not files:find(language .. '.lua', 1, true) then Fail(language, 'not in Files.xml') end end
print(('%d checked, %d failed'):format(checked, failed))
os.exit(failed == 0 and 0 or 1)
