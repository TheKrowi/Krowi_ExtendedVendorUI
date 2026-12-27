local _, addon = ...
if addon.NotLoaded then return end
local window = addon.Options.Window

-- Options a plugin added through KrowiEVU.UtilApi.InjectOptions, as rows of the options window. The tables are AceConfig's,
-- and so are the rules: get, set, func, hidden, disabled, confirm, validate and handler come from the option or from the
-- nearest group that has them, a text is a method of the handler, and children go by order and then by key.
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

-- Hidden or disabled by the option itself or by any group around it
local function AnyGroup(option, field)
    for _, node in ipairs(option.Chain) do
        local member = node[field]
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
function Injected:IsHidden() return AnyGroup(self, 'hidden') end
function Injected:IsDisabled() return AnyGroup(self, 'disabled') end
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

function Injected:Set(value)
    if self.Type == 'execute' then
        ReadCallback(self, 'func')
        return
    end
    if self.Type == 'color' then
        ReadCallback(self, 'set', value[1], value[2], value[3], 1)
        return
    end
    if Inherited(self.Chain, 'validate') then
        local valid = ReadCallback(self, 'validate', value)
        if valid ~= true then
            UIErrorsFrame:AddMessage(type(valid) == 'string' and valid or self:GetLabel(), 1, 0.1, 0.1)
            return
        end
    end
    ReadCallback(self, 'set', value)
end

-- The question the window asks first. false and nil ask nothing; true asks with confirmText, or the name
local function Confirm(self, value)
    local confirm = ReadCallback(self, 'confirm', value)
    if type(confirm) == 'string' then
        return confirm
    end
    return confirm and (self.Node.confirmText or self:GetLabel()) or nil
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
    if Inherited(chain, 'confirm') then
        option.Confirm = Confirm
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
    local list = {}
    for key, child in next, node.args or {} do
        local order = child.order
        if type(order) == 'function' then
            order = order(info)
        end
        tinsert(list, {Key = tostring(key), Node = child, Order = type(order) == 'number' and order or 100})
    end
    table.sort(list, function(a, b)
        if a.Order ~= b.Order then
            return a.Order < b.Order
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