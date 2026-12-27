local _, addon = ...
if addon.NotLoaded then return end
addon.Options.Window = {}
local window = addon.Options.Window

-- One row of the options window, in the interface Krowi_Options reads (Libs/Krowi_Options/RowMixins.lua's header).
-- Fields of a setting:
--   Type, Label, Description                   the last two a text or a function
--   Db, Path                                   'Options' or 'Filters', and the keys in its profile: {'Window', 'Movable'}
--   Values                                     a dropdown's {{value, text}, ...}
--   Range                                      a slider's function returning min, max, step
--   Changed                                    runs after a new value is saved
--   Hidden, Disabled                           a value or a function
--   Parent                                     the option it hangs under
-- An option that is no plain saved value gives its own Get, Set and GetDefault.
local Option = {}
Option.__index = Option

local function Evaluate(value)
    if type(value) == 'function' then
        return value()
    end
    return value
end

local function Walk(root, path, last)
    for i = 1, #path - (last and 0 or 1) do
        root = root and root[path[i]]
    end
    return root
end

function window.NewOption(fields)
    if fields.Path then
        fields.Id = table.concat(fields.Path, '.')
    end
    if fields.Parent then
        fields.Indent = 1
    end
    return setmetatable(fields, Option)
end

function Option:GetLabel()
    return Evaluate(self.Label) or ''
end

function Option:GetDescription()
    return Evaluate(self.Description) or ''
end

function Option:IsHidden()
    return Evaluate(self.Hidden) and true or false
end

function Option:IsDisabled()
    if self.Parent and not self.Parent:Get() then
        return true
    end
    return Evaluate(self.Disabled) and true or false
end

function Option:GetParent()
    return self.Parent
end

function Option:GetNeedsReload()
    return false
end

function Option:GetValues()
    return Evaluate(self.Values)
end

function Option:GetRange()
    return self.Range()
end

function Option:GetButtonText()
    return Evaluate(self.ButtonText) or self:GetLabel()
end

function Option:FormatValue(value)
    if type(value) == 'boolean' then
        return value and addon.Util.L['Checked'] or addon.Util.L['Unchecked']
    end
    for _, pair in ipairs(self.Type == 'select' and self:GetValues() or {}) do
        if pair[1] == value then
            return pair[2]
        end
    end
    return tostring(value)
end

function Option:Get()
    if self.Path then
        return Walk(addon[self.Db].db.profile, self.Path, true)
    end
end

function Option:Set(value)
    if self:Get() == value then
        return
    end
    Walk(addon[self.Db].db.profile, self.Path)[self.Path[#self.Path]] = value
    if self.Changed then
        self.Changed(value)
    end
end

-- Whether it has a default, and the default: the one AceDB was given (Options/Defaults.lua, Filters.lua)
function Option:GetDefault()
    if not self.Path then
        return false
    end
    return true, Walk(addon[self.Db].db.defaults.profile, self.Path, true)
end

function Option:IsChanged()
    local hasDefault, default = self:GetDefault()
    return hasDefault and self:Get() ~= default
end

function Option:Reset()
    local hasDefault, default = self:GetDefault()
    if hasDefault then
        self:Set(default)
    end
end

-- A colour saved as {r =, g =, b =}. The window reads and gives {r, g, b}, a new table on every tick of a drag.
function window.NewColor(fields)
    fields.Type = 'color'
    local option = window.NewOption(fields)
    option.FormatValue = false -- The window shows a default colour as a square

    local function List(color)
        return {color.r, color.g, color.b}
    end

    function option:Get()
        return List(Option.Get(self))
    end

    function option:Set(value)
        local color = Option.Get(self)
        color.r, color.g, color.b = value[1], value[2], value[3]
        if self.Changed then
            self.Changed(value)
        end
    end

    function option:GetDefault()
        local _, default = Option.GetDefault(self)
        return true, List(default)
    end

    function option:IsChanged()
        local value, _, default = self:Get(), self:GetDefault()
        return value[1] ~= default[1] or value[2] ~= default[2] or value[3] ~= default[3]
    end
    return option
end