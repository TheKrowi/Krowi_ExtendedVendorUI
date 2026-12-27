local _, addon = ...
if addon.NotLoaded then return end
local window = addon.Options.Window

-- Options a plugin added through KrowiEVU.UtilApi.InjectOptions, as rows of the options window. The tables are AceConfig's,
-- and so are the rules: get, set, func, hidden, disabled, confirm, validate and handler come from the option or from the
-- nearest group that has them, a text is a method of the handler, and children go by order and then by name.
-- multiselect and keybinding have no row in the window and are left out.
local rowTypes = {toggle = 'toggle', range = 'range', select = 'select', execute = 'execute', input = 'input', color = 'color'}

local function Inherited(chain, field)
    for i = #chain, 1, -1 do
        if chain[i][field] ~= nil then
            return chain[i][field]
        end
    end
end

-- A member of the option: a function or a method is called, anything else is the value
local function Read(option, member, ...)
    if type(member) == 'function' then
        return member(option.Info, ...)
    end
    return member
end

local function ReadCallback(option, field, ...)
    local member = Inherited(option.Chain, field)
    if type(member) == 'string' then
        local handler = option.Info.handler
        return handler and handler[member] and handler[member](handler, option.Info, ...)
    end
    return Read(option, member, ...)
end

-- Hidden by the option itself or by any group around it: a hidden group shows none of its options
local function IsHidden(option)
    for _, node in ipairs(option.Chain) do
        local member = node.hidden
        if type(member) == 'string' then
            local handler = option.Info.handler
            member = handler and handler[member] and handler[member](handler, option.Info)
        else
            member = Read(option, member)
        end
        if member then
            return true
        end
    end
    return false
end

local Injected = {}

function Injected:GetLabel() return Read(self, self.Node.name) or '' end
function Injected:GetDescription() return Read(self, self.Node.desc) or '' end
function Injected:IsHidden() return IsHidden(self) end
function Injected:IsDisabled() return ReadCallback(self, 'disabled') and true or false end
function Injected:GetDefault() return false end
function Injected:IsChanged() return false end
function Injected:Reset() end

function Injected:GetRange()
    local node = self.Node
    return node.softMin or node.min or 0, node.softMax or node.max or 100, node.bigStep or node.step or 1
end

function Injected:GetValues()
    local values, sorting = Read(self, self.Node.values) or {}, Read(self, self.Node.sorting)
    local list = {}
    if type(sorting) == 'table' then
        for _, key in ipairs(sorting) do
            tinsert(list, {key, values[key]})
        end
        return list
    end
    for key, text in next, values do
        tinsert(list, {key, text})
    end
    table.sort(list, function(a, b)
        if type(a[1]) == 'number' and type(b[1]) == 'number' then
            return a[1] < b[1]
        end
        return tostring(a[1]) < tostring(b[1])
    end)
    return list
end

function Injected:Get()
    if self.Type == 'color' then
        local r, g, b = ReadCallback(self, 'get')
        return {r or 1, g or 1, b or 1}
    end
    return (ReadCallback(self, 'get'))
end

-- Whether the plugin takes the value; what it says about one it refuses shows as the game's red error text
local function IsValid(self, value)
    local valid = true
    local pattern = self.Type == 'input' and self.Node.pattern
    if pattern and not strmatch(value, pattern) then
        valid = Read(self, self.Node.usage) or false
    elseif Inherited(self.Chain, 'validate') then
        valid = ReadCallback(self, 'validate', value)
    end
    if valid == true then
        return true
    end
    UIErrorsFrame:AddMessage(type(valid) == 'string' and valid or self:GetLabel(), 1, 0.1, 0.1)
    return false
end

-- The question to ask before a change. false and nil ask nothing; true asks with confirmText, or the name
local function GetQuestion(self, value)
    local confirm = ReadCallback(self, 'confirm', value)
    if type(confirm) == 'string' then
        return confirm
    end
    return confirm and (self.Node.confirmText or self:GetLabel()) or nil
end

local function Apply(self, value)
    if self.Type == 'execute' then
        ReadCallback(self, 'func')
    elseif self.Type == 'color' then
        local _, _, _, alpha = ReadCallback(self, 'get') -- The window has no transparency: the plugin's stays
        ReadCallback(self, 'set', value[1], value[2], value[3], alpha or 1)
    else
        ReadCallback(self, 'set', value)
    end
end

-- The question is asked here for every type, in the window's footer: the library's own Confirm covers only dropdowns and
-- buttons, and always asks. Until Yes the row shows the old value.
function Injected:Set(value)
    if self.Type ~= 'execute' and self.Type ~= 'color' and not IsValid(self, value) then
        return
    end
    local question = GetQuestion(self, value)
    if question then
        window.Tab:GetFrame():AskConfirm(question, function()
            Apply(self, value)
            window.RequestRefresh()
        end)
        return
    end
    Apply(self, value)
end

local cache = setmetatable({}, {__mode = 'k'}) -- One option per table, so the window recognizes its row on the next read
local function NewInjected(node, chain, path)
    local option = cache[node]
    if option then
        return option
    end
    option = window.NewOption({Type = rowTypes[node.type], Node = node, Chain = chain, Id = 'injected.' .. table.concat(path, '.')})
    for name, method in next, Injected do
        option[name] = method
    end
    if node.type == 'select' then
        option.Placeholder = '' -- Keeps the library from saving another choice for a value that is not in the list now
    end
    if node.type == 'color' then
        option.FormatValue = false
    end
    local info = {options = addon.Options.OptionsTable, option = node, arg = node.arg, type = node.type, handler = Inherited(chain, 'handler'),
        uiType = 'dialog', uiName = 'Krowi_Options'}
    for i, key in ipairs(path) do
        info[i] = key
    end
    option.Info = info
    cache[node] = option
    return option
end

local function Children(node, info)
    local list, found = {}, {}
    local function AddArgs(args)
        for key, child in next, args do
            if not found[key] then
                found[key] = true
                local order, name = child.order, child.name
                if type(order) == 'function' then
                    order = order(info)
                end
                if type(name) == 'function' then
                    name = name(info)
                end
                tinsert(list, {Key = tostring(key), Node = child, Order = type(order) == 'number' and order or 100, Name = tostring(name or ''):upper()})
            end
        end
    end
    AddArgs(node.args or {})
    for _, args in next, node.plugins or {} do
        AddArgs(args)
    end
    table.sort(list, function(a, b)
        if a.Order ~= b.Order then
            if (a.Order < 0) ~= (b.Order < 0) then
                return b.Order < 0 -- Below zero counts from the end
            end
            return a.Order < b.Order
        end
        if a.Name ~= b.Name then
            return a.Name < b.Name
        end
        return a.Key < b.Key
    end)
    return list
end

local function Append(list, value)
    local copy = {unpack(list)}
    tinsert(copy, value)
    return copy
end

local function HasText(text)
    return type(text) == 'string' and text:find('%S') ~= nil
end

local function AddChildren(elements, node, chain, path, kind)
    for _, child in ipairs(Children(node)) do
        local childNode = child.Node
        local childChain, childPath = Append(chain, childNode), Append(path, child.Key)
        if childNode.type == 'group' then
            local rows = {}
            AddChildren(rows, childNode, childChain, childPath, 'SubHeading')
            if #rows > 0 and not NewInjected(childNode, childChain, childPath):IsHidden() then
                local name = NewInjected(childNode, childChain, childPath):GetLabel()
                if HasText(name) then
                    tinsert(elements, {Kind = kind, Text = name})
                end
                for _, row in ipairs(rows) do
                    tinsert(elements, row)
                end
            end
        elseif childNode.type == 'header' or childNode.type == 'description' then
            local text = NewInjected(childNode, childChain, childPath)
            local name = text:GetLabel()
            if HasText(name) and not text:IsHidden() then
                tinsert(elements, {Kind = childNode.type == 'header' and 'SubHeading' or 'Note', Text = strtrim(name)})
            end
        elseif rowTypes[childNode.type] then
            tinsert(elements, {Kind = 'Option', Option = NewInjected(childNode, childChain, childPath)})
        end
    end
end

-- The plugins, each under its name, then what a plugin added to one of the other former pages, under that page's name.
-- Read again on every draw, so an option added late or added again shows as it is now.
function window.InjectedElements()
    local args = addon.Options.OptionsTable.args
    local elements = {}
    AddChildren(elements, args.Plugins, {args.Plugins}, {'Plugins'}, 'Header')
    for _, page in ipairs({'General', 'Profiles', 'Credits'}) do
        AddChildren(elements, {args = {[page] = args[page]}}, {}, {}, 'Header')
    end
    return elements
end