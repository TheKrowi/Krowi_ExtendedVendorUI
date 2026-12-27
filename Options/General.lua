-- [[ Namespaces ]] --
local addonName, addon = ...
local options = addon.Options
options.General = {}
local general = options.General
tinsert(options.OptionsTables, general)

local OrderPP = addon.InjectOptions.AutoOrderPlusPlus
local AdjustedWidth = addon.InjectOptions.AdjustedWidth

function general.RegisterOptionsTable()
    LibStub('AceConfig-3.0'):RegisterOptionsTable(addon.Metadata.Title, options.OptionsTable.args.General)
    LibStub('AceConfigDialog-3.0'):AddToBlizOptions(addon.Metadata.Title, addon.Metadata.Title, nil)
end

local RefreshOptions -- Assigned at the end of the file
function general.OnProfileChanged(db, newProfile)
    RefreshOptions()
end

function general.OnProfileCopied(db, sourceProfile)
    RefreshOptions()
end

function general.OnProfileReset(db)
    RefreshOptions()
end

local function MinimapShowMinimapIconSet(_, value)
    if addon.Options.db.profile.ShowMinimapIcon == value then return end
    addon.Options.db.profile.ShowMinimapIcon = value
    if addon.Options.db.profile.ShowMinimapIcon then
        addon.Icon:Show(addonName .. 'LDB')
    else
        addon.Icon:Hide(addonName .. 'LDB')
    end
end

local function OptionsButtonShowOptionsButtonSet(_, value)
    if addon.Options.db.profile.ShowOptionsButton == value then return end
    addon.Options.db.profile.ShowOptionsButton = value
    KrowiEVU_OptionsButton:ShowHide()
end

local function OptionsButtonOpenOptionsFunc()
    KrowiEVU_OptionsButton:ShowPopup()
end

local info = {
    order = OrderPP(), type = 'group',
    name = addon.Util.L['Info'],
    args = {
        General = {
            order = OrderPP(), type = 'group', inline = true,
            name = addon.Util.L['General'],
            args = {
                Version = {
                    order = OrderPP(), type = 'description', width = AdjustedWidth(), fontSize = 'medium',
                    name = (addon.Util.L['Version'] .. ': '):SetColorYellow() .. addon.Metadata.Version,
                },
                Build = {
                    order = OrderPP(), type = 'description', width = AdjustedWidth(), fontSize = 'medium',
                    name = (addon.Util.L['Build'] .. ': '):SetColorYellow() .. addon.Metadata.Build,
                },
                Blank1 = {order = OrderPP(), type = 'description', width = AdjustedWidth(), name = ''},
                Author = {
                    order = OrderPP(), type = 'description', width = AdjustedWidth(2), fontSize = 'medium',
                    name = (addon.Util.L['Author'] .. ': '):SetColorYellow() .. addon.Metadata.Author,
                },
                Discord = {
                    order = OrderPP(), type = 'execute', width = AdjustedWidth(),
                    name = addon.Util.L['Discord'],
                    desc = addon.Util.L['Discord Desc']:K_ReplaceVars(addon.Util.Constants.DiscordServerName),
                    func = function() LibStub('Krowi_PopupDialog_2').ShowExternalLink(addon.Util.Constants.DiscordInviteLink) end
                }
            }
        },
        Sources = {
            order = OrderPP(), type = 'group', inline = true,
            name = addon.Util.L['Sources'],
            args = {
                CurseForge = {
                    order = OrderPP(), type = 'execute', width = AdjustedWidth(),
                    name = addon.Util.L['CurseForge'],
                    desc = addon.Util.L['CurseForge Desc']:KEVU_InjectAddonName():K_ReplaceVars(addon.Util.L['CurseForge']),
                    func = function() LibStub('Krowi_PopupDialog_2').ShowExternalLink(addon.Metadata.CurseForge) end
                },
                Wago = {
                    order = OrderPP(), type = 'execute', width = AdjustedWidth(),
                    name = addon.Util.L['Wago'],
                    desc = addon.Util.L['Wago Desc']:KEVU_InjectAddonName():K_ReplaceVars(addon.Util.L['Wago']),
                    func = function() LibStub('Krowi_PopupDialog_2').ShowExternalLink(addon.Metadata.Wago) end
                },
            }
        }
    }
}

local icon = {
    order = OrderPP(), type = 'group',
    name = addon.Util.L['Icon'],
    args = {
        Minimap = {
            order = OrderPP(), type = 'group', inline = true,
            name = addon.Util.L['Minimap'],
            args = {
                ShowMinimapIcon = {
                    order = OrderPP(), type = 'toggle', width = AdjustedWidth(),
                    name = addon.Util.L['Show minimap icon'],
                    desc = addon.Util.L['Show minimap icon Desc']:KEVU_AddDefaultValueText('ShowMinimapIcon'),
                    get = function() return addon.Options.db.profile.ShowMinimapIcon end,
                    set = MinimapShowMinimapIconSet
                }
            }
        }
    }
}

local optionsButton = {
    order = OrderPP(), type = 'group',
    name = addon.Util.L['Options'],
    args = {
        OptionsButton = {
            order = OrderPP(), type = 'group', inline = true,
            name = addon.L['Options button'],
            args = {
                ShowOptionsButton = {
                    order = OrderPP(), type = 'toggle', width = AdjustedWidth(),
                    name = addon.L['Show options button'],
                    desc = addon.L['Show options button Desc']:KEVU_AddDefaultValueText('ShowOptionsButton'),
                    get = function() return addon.Options.db.profile.ShowOptionsButton end,
                    set = OptionsButtonShowOptionsButtonSet
                },
                Blank1 = {order = OrderPP(), type = 'description', width = AdjustedWidth(), name = ''},
                OpenOptions = {
                    order = OrderPP(), type = 'execute', width = AdjustedWidth(),
                    name = addon.Util.L['Options'],
                    desc = addon.L['Options Desc'],
                    func = OptionsButtonOpenOptionsFunc
                },
                ShowHideOption = {
                    order = OrderPP(), type = 'toggle', width = AdjustedWidth(),
                    name = addon.L['Show Hide option']:K_ReplaceVars(addon.Util.L['Hide']),
                    desc = addon.L['Show Hide option Desc']:K_ReplaceVars{
                        hide = addon.Util.L['Hide'],
                        optionsButton = addon.L['Options button']
                    }:KEVU_AddDefaultValueText('ShowHideOption'),
                    get = function() return addon.Options.db.profile.ShowHideOption end,
                    set = function(_, value) addon.Options.db.profile.ShowHideOption = value end
                }
            }
        }
    }
}

local bulkPurchase = {
    order = OrderPP(), type = 'group',
    name = addon.L['Bulk Purchase'],
    args = {
        BulkPurchaseGroup = {
            order = OrderPP(), type = 'group', inline = true,
            name = addon.L['Bulk Purchase'],
            args = {
                Enabled = {
                    order = OrderPP(), type = 'toggle', width = AdjustedWidth(),
                    name = addon.L['Enable bulk purchase'],
                    desc = addon.L['Enable bulk purchase Desc']:KEVU_AddDefaultValueText('BulkPurchase.Enabled'),
                    get = function() return addon.Options.db.profile.BulkPurchase.Enabled end,
                    set = function(_, value) addon.Options.db.profile.BulkPurchase.Enabled = value end
                },
                ShowConfirm = {
                    order = OrderPP(), type = 'toggle', width = AdjustedWidth(),
                    name = addon.L['Show purchase confirmation'],
                    desc = addon.L['Show purchase confirmation Desc']:KEVU_AddDefaultValueText('BulkPurchase.ShowConfirm'),
                    get = function() return addon.Options.db.profile.BulkPurchase.ShowConfirm end,
                    set = function(_, value) addon.Options.db.profile.BulkPurchase.ShowConfirm = value end
                },
            }
        }
    }
}

-- Mark collected items lives in KrowiEVU_Filters (Filters.lua), next to Hide collected; the filter menu writes the same
-- values. Filters.lua loads after this file, so addon.Filters is only read inside the functions.
-- Once per frame, outside Blizzard's ColorPickerFrame handler, which calls the swatch's set on every tick of a drag
local function RedrawVendor()
    if MerchantFrame:IsShown() then
        addon.Gui.MerchantItemsContainer:RequestUpdate()
    end
end

local collectedItems = {
    order = OrderPP(), type = 'group',
    name = addon.L['Collected items'],
    args = {
        MarkCollectedGroup = {
            order = OrderPP(), type = 'group', inline = true,
            name = addon.L['Collected items'],
            args = {
                Enabled = {
                    order = OrderPP(), type = 'toggle', width = AdjustedWidth(),
                    name = addon.L['Mark collected items'],
                    desc = addon.L['Mark collected items Desc'],
                    get = function() return addon.Filters:IsMarkCollectedOn() end,
                    set = function(_, value)
                        addon.Filters.db.profile.MarkCollected.Enabled = value
                        RedrawVendor()
                    end
                },
                Look = {
                    order = OrderPP(), type = 'select', width = AdjustedWidth(),
                    name = addon.L['Mark look'],
                    desc = addon.L['Mark look Desc'],
                    values = {
                        Color = addon.L['MarkLook_Color'],
                        Gray = addon.L['MarkLook_Gray'],
                        Custom = addon.L['MarkLook_Custom'],
                    },
                    sorting = {'Color', 'Gray', 'Custom'},
                    get = function() return addon.Filters.db.profile.MarkCollected.Look end,
                    set = function(_, value)
                        addon.Filters.db.profile.MarkCollected.Look = value
                        RedrawVendor()
                    end
                },
                Color = {
                    order = OrderPP(), type = 'color', width = AdjustedWidth(),
                    name = addon.L['Mark color'],
                    desc = addon.L['Custom color Desc'],
                    disabled = function() return addon.Filters.db.profile.MarkCollected.Look ~= 'Custom' end,
                    get = function()
                        local color = addon.Filters.db.profile.MarkCollected.Color
                        return color.r, color.g, color.b
                    end,
                    set = function(_, r, g, b)
                        local color = addon.Filters.db.profile.MarkCollected.Color
                        color.r, color.g, color.b = r, g, b
                        RedrawVendor()
                    end
                },
            }
        }
    }
}

-- Krowi_AchievementFilter's Window > Movable settings (#138, Gui/WindowMover.lua). Gui/ loads after this file, so the
-- window mover is only read inside the functions. While BlizzMove or MoveAny moves the window it does the dragging;
-- remembering and resetting the spot still work.
local function GetOtherMover()
    return addon.Gui.WindowMover and addon.Gui.WindowMover.GetOtherMover()
end

local window = {
    order = OrderPP(), type = 'group',
    name = addon.L['Window'],
    args = {
        Movable = {
            order = OrderPP(), type = 'group', inline = true,
            name = addon.L['Movable'],
            args = {
                MakeWindowMovable = {
                    order = OrderPP(), type = 'toggle', width = AdjustedWidth(2),
                    name = addon.L['Make Window Movable'],
                    desc = function()
                        local otherMover = GetOtherMover()
                        if otherMover then
                            return addon.L['Moved by other addon']:K_ReplaceVars{addon = otherMover}
                        end
                        return addon.L['Make Window Movable Desc']:KEVU_AddDefaultValueText('Window.Movable')
                    end,
                    disabled = function() return GetOtherMover() ~= nil end,
                    get = function() return addon.Options.db.profile.Window.Movable end,
                    set = function(_, value) addon.Options.db.profile.Window.Movable = value end
                },
                Blank1 = {order = OrderPP(), type = 'description', width = AdjustedWidth(), name = ''},
                RememberWindowPosition = {
                    order = OrderPP(), type = 'toggle', width = AdjustedWidth(2),
                    name = addon.L['Remember Window Position'],
                    desc = addon.L['Remember Window Position Desc']:KEVU_AddDefaultValueText('Window.RememberPosition'),
                    get = function() return addon.Options.db.profile.Window.RememberPosition end,
                    set = function(_, value) addon.Gui.WindowMover.SetRememberPosition(value) end
                },
                ResetPosition = {
                    order = OrderPP(), type = 'execute', width = AdjustedWidth(),
                    name = addon.L['Reset Position'],
                    desc = function()
                        local otherMover = GetOtherMover()
                        local desc = addon.L['Reset Position Desc']
                        if otherMover then
                            desc = desc .. '\n\n' .. addon.L['Reset Position other addon']:K_ReplaceVars{addon = otherMover}
                        end
                        return desc
                    end,
                    func = function() addon.Gui.WindowMover.Reset() end
                },
            }
        }
    }
}

options.OptionsTable.args['General'] = {
    type = 'group', childGroups = 'tab',
    name = addon.Util.L['General'],
    args = {
        Info = info,
        Icon = icon,
        Options = optionsButton,
        BulkPurchase = bulkPurchase,
        CollectedItems = collectedItems,
        Window = window,
    }
}

function RefreshOptions()
    local profile = addon.Options.db.profile
    -- As addon.Icon:Load does at login; LibDBIcon keeps the position in the profile's own table
    profile.Minimap.hide = not profile.ShowMinimapIcon
    LibStub('LibDBIcon-1.0'):Refresh(addonName .. 'LDB', profile.Minimap)
    KrowiEVU_OptionsButton:ShowHide()
    if addon.Gui.WindowMover then -- The profile's remembered spot, or back to Blizzard's place without one
        addon.Gui.WindowMover.OnProfileChanged()
    end
end