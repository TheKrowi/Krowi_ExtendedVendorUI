local addonName, addon = ...
if addon.NotLoaded then return end
addon.Tests = {}
local tests = addon.Tests

-- One pass over the merchant window, so a build can be checked on each client without clicking through it by hand.
-- /kevutest at an open vendor sets each state through the addon's own functions (filter, page, search, grid size), checks
-- what the frames show (the slots and their items, the page controls, Blizzard's hidden slots, the skins and icons of the
-- plugin addons that are on) and takes a screenshot of each state, with the step named in a banner above the window.
-- Steps that need the mouse (a tooltip, the tabs) wait for a click or hover: the routine never clicks or hovers by
-- itself, it asks Krowi_ClaudeKit's marker addon when that is loaded (Kit input, below) and otherwise waits for the player.
-- The filter, search and grid size are put back at the end; /kevutest again stops early. The last 10 runs are kept in
-- KrowiEVU_Debug.Tests.Runs, which the game writes on the next /reload or logout; .claude/tools/Read-GameTests.ps1
-- prints them with the screenshot of each step.

local prefix = '|cFF1D92C2KEVU test:|r '
local SETTLE = 1.5 -- Seconds from a state change to its screenshot, for item data and plugin skins
local AFTER_SHOT = 1 -- Seconds from a screenshot to the next step
local MOUSE_WAIT = 30 -- Seconds a step that needs the mouse waits
local MOUSE_SETTLE = 0.8 -- Seconds from the mouse action to its screenshot
local KEEP_RUNS = 10

local container = addon.Gui.MerchantItemsContainer
local merchantItemSlot = addon.Gui.MerchantItemSlot
local paging = addon.Gui.Paging
local filters = addon.Filters

local running, armed, startPending, run, current, counts, saved, skins, banner, waitingFor, waitTimer, restTimer
local runToken = 0 -- Bumped by every start, so a stopped run's timers do nothing in the next one
local hookedButtons = {} -- The addon's item buttons, hooked for the tooltip step
local hookedTokens = {} -- The token banner's buttons, hooked for the currency step
local steps

-- [[ Results ]] --
local function Add(status, text)
    counts[status] = counts[status] + 1
    tinsert(current.Lines, status .. ' ' .. text)
end

local function Note(text)
    tinsert(current.Lines, 'INFO ' .. text)
end

local function Join(list)
    return table.concat(list, ',')
end

-- [[ Environment ]] --
local ADDONS = { 'ElvUI', 'GW2_UI', 'EllesmereUI', 'EllesmereUIBlizzardSkin', 'CanIMogIt', 'TransmogLootHelper', 'Auctionator', 'Krowi_Vendorer', 'Plumber', 'Scrap' }
local PLUGINS = { 'ElvUI', 'GW2_UI', 'EllesmereUI', 'EllesmereUIItemLevel', 'CanIMogIt', 'TransmogLootHelper' }

-- The Krowi_Util client flags and the ones each client's WOW_PROJECT_ID should make true; the expansion flags follow the
-- Retail patch, so they are recorded but not checked
local CLIENT_FLAGS = { 'IsMainline', 'IsForever', 'IsModern', 'IsMistsClassic', 'IsCataClassic', 'IsWrathClassic', 'IsBCCClassic', 'IsClassicEra', 'IsClassicWithAchievements' }
local EXPANSION_FLAGS = { 'IsTheWarWithin', 'IsMidnight' }
local EXPECTED_FLAGS = {
    [1] = { IsMainline = true, IsModern = true }, -- Retail
    [19] = { IsMistsClassic = true, IsClassicWithAchievements = true }, -- Mists Classic
    [11] = { IsWrathClassic = true, IsClassicWithAchievements = true }, -- Titan Reforged
    [5] = { IsBCCClassic = true }, -- TBC Anniversary
    [2] = { IsClassicEra = true }, -- Classic Era
    [18] = { IsClassicEra = true, IsForever = true, IsModern = true }, -- WoW Forever: a 1.x build that runs Retail's interface
}

-- Which plugin addons have their merchant skin or icons on, read the way the plugins read it
local function GetSkinStates()
    local states = {}
    -- The ElvUI and GW2_UI plugins do nothing on WoW Forever (Plugins/ElvUI.lua, GW2_UI.lua), so no skin is expected there
    local elv = not addon.Util.IsForever and ElvUI and ElvUI[1]
    local elvBlizzard = elv and elv.private and elv.private.skins and elv.private.skins.blizzard
    states.ElvUI = elvBlizzard and elvBlizzard.enable and elvBlizzard.merchant and true or false
    local gw = not addon.Util.IsForever and GW2_ADDON
    states.GW2_UI = gw and gw.settings and gw.settings.skins and gw.settings.skins.merchant and gw.settings.skins.merchant.enabled and true or false
    states.EllesmereUI = addon.Util.IsMainline and EllesmereUI and C_AddOns.IsAddOnLoaded('EllesmereUIBlizzardSkin')
        and type(EllesmereUI.GetBlizzWindowStyle) == 'function' and EllesmereUI.GetBlizzWindowStyle('merchant') ~= 'off'
        and not (EllesmereUIDB and EllesmereUIDB.merchantShowAsList) and true or false
    states.EllesmereUIItemLevel = addon.Util.IsMainline and EllesmereUI and C_AddOns.IsAddOnLoaded('EllesmereUIBlizzardSkin')
        and EllesmereUIDB and EllesmereUIDB.merchantShowItemLevel == true or false
    states.CanIMogIt = CIMI_AddToFrame and MerchantFrame_CIMIUpdateIcon and true or false
    -- Its overlay can be off in its own settings, which are private; then this check fails and says so
    states.TransmogLootHelper = TransmogLootHelper and C_AddOns.IsAddOnLoaded('TransmogLootHelper') and true or false
    return states
end

local function RecordEnvironment()
    local version, build = GetBuildInfo()
    run.Client = version .. ' (' .. build .. ')'
    run.Version = addon.Metadata.Version
    run.Locale = GetLocale()
    local npcName = UnitName('npc')
    if not (issecretvalue and issecretvalue(npcName)) and npcName then
        run.Vendor = npcName
    end
    -- Only recorded: setting a CVar from addon code runs every CVAR_UPDATE handler tainted, Blizzard's status bars included
    run.ScreenshotQuality = C_CVar.GetCVar('screenshotQuality')
    run.Items = GetMerchantNumItems()
    local profile = addon.Options.db.profile
    run.Options = ('%dx%d, %s, Bulk Purchase %s'):format(profile.NumRows, profile.NumColumns, profile.Direction, profile.BulkPurchase.Enabled and 'on' or 'off')
    run.Addons = {}
    for _, name in ipairs(ADDONS) do
        if C_AddOns.IsAddOnLoaded(name) then
            tinsert(run.Addons, name .. ' ' .. tostring(C_AddOns.GetAddOnMetadata(name, 'Version')))
        end
    end
    run.Plugins = {}
    for _, name in ipairs(PLUGINS) do
        if skins[name] then
            tinsert(run.Plugins, name)
        end
    end
    run.Flags = {}
    for _, list in ipairs({ CLIENT_FLAGS, EXPANSION_FLAGS }) do
        for _, name in ipairs(list) do
            if addon.Util[name] then
                tinsert(run.Flags, name)
            end
        end
    end
end

-- [[ Checks ]] --
local function GetGrid()
    local profile = addon.Options.db.profile
    local indices = container:GetIndices()
    local perPage = profile.NumRows * profile.NumColumns
    return indices, perPage, paging:GetPage(), math.max(1, math.ceil(#indices / perPage))
end

local function GetItemSlot(i)
    return _G['KrowiEVU_MerchantItem' .. i]
end

local function CheckGrid()
    local indices, perPage, page, numPages = GetGrid()
    local first = (page - 1) * perPage
    Note(('%d of %d items in the list, page %d of %d, %d slots a page'):format(#indices, GetMerchantNumItems(), page, numPages, perPage))
    if page > numPages then
        Add('FAIL', ('page %d is past the last page, %d'):format(page, numPages))
    end

    local shown, filled, wrong, blank = 0, 0, {}, {}
    for i = 1, perPage do
        local itemSlot = GetItemSlot(i)
        if itemSlot and itemSlot:IsShown() then
            shown = shown + 1
            local index = indices[first + i]
            if index then
                filled = filled + 1
                local info = merchantItemSlot.GetItemInfo(index)
                if itemSlot.ItemButton:GetID() ~= index or (info and info.name and itemSlot.Name:GetText() ~= info.name) then
                    tinsert(wrong, i)
                end
                -- The icon the draw set must still be on the button: a skin that strips the button after the draw blanks it (#151)
                local button = itemSlot.ItemButton
                local texture = button.texture
                if texture then
                    local icon = button.icon
                    local shows = type(texture) == 'number' and icon:GetTextureFileID() or icon:GetTexture()
                    -- A mask without a texture hides the icon though its texture is set (12.1.7's item button mask, #151)
                    local emptyMask = false
                    for m = 1, icon.GetNumMaskTextures and icon:GetNumMaskTextures() or 0 do
                        local mask = icon:GetMaskTexture(m)
                        if mask and not mask:GetTexture() and (mask.GetAtlas and mask:GetAtlas() or '') == '' then
                            emptyMask = true
                        end
                    end
                    if shows ~= texture or emptyMask then
                        tinsert(blank, i)
                    end
                end
            end
        end
    end
    if #blank == 0 then
        Add('PASS', ('icons: every filled slot shows its item\'s icon (%d)'):format(filled))
    else
        Add('FAIL', ('icons: %d of %d filled slots lost their icon, slots %s'):format(#blank, filled, Join(blank)))
    end
    local expected = math.max(0, math.min(perPage, #indices - first))
    if shown == perPage and filled == expected and #wrong == 0 then
        Add('PASS', ('grid: %d slots shown, %d with the right item'):format(shown, filled))
    else
        Add('FAIL', ('grid: %d of %d slots shown, %d of %d filled, a wrong item in slots %s'):format(shown, perPage, filled, expected, #wrong > 0 and Join(wrong) or 'none'))
    end

    local extra = {}
    local i = perPage + 1
    while GetItemSlot(i) do
        if GetItemSlot(i):IsShown() then
            tinsert(extra, i)
        end
        i = i + 1
    end
    if #extra > 0 then
        Add('FAIL', 'slots past the grid shown: ' .. Join(extra))
    end
end

local function CheckBlizzardHidden()
    local shown = {}
    for i = 1, BUYBACK_ITEMS_PER_PAGE do
        local itemSlot = _G['MerchantItem' .. i]
        if itemSlot and itemSlot:IsShown() then
            tinsert(shown, i)
        end
    end
    if MerchantPrevPageButton:IsShown() or MerchantNextPageButton:IsShown() or MerchantPageText:IsShown() then
        tinsert(shown, 'page controls')
    end
    if MerchantPageTurnIndicatorLeft and (MerchantPageTurnIndicatorLeft:IsShown() or MerchantPageTurnIndicatorRight:IsShown()) then
        tinsert(shown, 'gamepad page arrows') -- WoW Forever's gamepad interface style
    end
    if #shown == 0 then
        Add('PASS', 'Blizzard\'s merchant slots and page controls hidden')
    else
        Add('FAIL', 'Blizzard\'s merchant widgets shown: ' .. Join(shown))
    end
end

local function CheckPaging()
    local indices, perPage, page, numPages = GetGrid()
    local shouldShow = #indices > perPage
    local prevButton, nextButton, pageText = KrowiEVU_MerchantPrevPageButton, KrowiEVU_MerchantNextPageButton, KrowiEVU_MerchantPageText
    local ok = pageText:IsShown() == shouldShow and prevButton:IsShown() == shouldShow and nextButton:IsShown() == shouldShow
    local text = pageText:GetText()
    if ok and shouldShow then
        local expectedText = addon.Util.IsModern and MERCHANT_PAGE_NUMBER:format(page, numPages) or PAGE_NUMBER:format(page)
        ok = text == expectedText and (not not prevButton:IsEnabled()) == (page > 1) and (not not nextButton:IsEnabled()) == (page < numPages)
    end
    Add(ok and 'PASS' or 'FAIL', 'page controls ' .. (shouldShow and ('shown, "' .. tostring(text) .. '"') or 'hidden'))
end

-- Whether a weapon or armour slot shows its item level, as the EllesmereUI plugin writes it on the item button; nil when the
-- slot's item has none to show
local function ShowsItemLevel(button, link)
    local classId = select(6, C_Item.GetItemInfoInstant(link))
    if classId ~= Enum.ItemClass.Weapon and classId ~= Enum.ItemClass.Armor then
        return nil
    end
    local itemLevel = C_Item.GetDetailedItemLevelInfo(link)
    if not itemLevel or itemLevel <= 0 then
        return nil
    end
    for _, region in ipairs({ button:GetRegions() }) do
        if region:IsObjectType('FontString') and region:IsShown() and region:GetText() == tostring(itemLevel) then
            return true
        end
    end
    return false
end

local function CheckPlugins()
    local indices, perPage, page = GetGrid()
    local first = (page - 1) * perPage
    local missing = {}
    for _, name in ipairs(PLUGINS) do
        missing[name] = {}
    end
    local itemLevelSlots = 0
    for i = 1, perPage do
        local itemSlot = GetItemSlot(i)
        if itemSlot and itemSlot:IsShown() then
            local button = itemSlot.ItemButton
            local index = indices[first + i]
            local link = index and GetMerchantItemLink(index)
            if skins.EllesmereUIItemLevel and link then
                local shows = ShowsItemLevel(button, link)
                if shows ~= nil then
                    itemLevelSlots = itemLevelSlots + 1
                    if not shows then
                        tinsert(missing.EllesmereUIItemLevel, i)
                    end
                end
            end
            if skins.ElvUI and not itemSlot.backdrop then
                tinsert(missing.ElvUI, i)
            end
            if skins.GW2_UI and not (button.icon and button.icon.backdrop) then
                tinsert(missing.GW2_UI, i)
            end
            if skins.EllesmereUI and button.IconBorder:GetAlpha() > 0 then
                tinsert(missing.EllesmereUI, i)
            end
            if skins.CanIMogIt and not button.CanIMogItOverlay then
                tinsert(missing.CanIMogIt, i)
            end
            if skins.TransmogLootHelper and index and not button.TLHOverlay then
                tinsert(missing.TransmogLootHelper, i)
            end
        end
    end
    for _, name in ipairs(PLUGINS) do
        if name == 'EllesmereUIItemLevel' and skins[name] then
            if itemLevelSlots == 0 then
                Note('EllesmereUI item levels: no weapon or armour on this page')
            elseif #missing[name] == 0 then
                Add('PASS', ('EllesmereUI item level on all %d weapon and armour slots'):format(itemLevelSlots))
            else
                Add('FAIL', 'EllesmereUI item level missing on slots ' .. Join(missing[name]))
            end
        elseif skins[name] then
            if #missing[name] == 0 then
                Add('PASS', name .. ' on every shown slot')
            else
                Add('FAIL', name .. ' missing on slots ' .. Join(missing[name]))
            end
        end
    end
    if (skins.ElvUI or skins.GW2_UI) and KrowiEVU_MerchantNextPageButton:IsShown() then
        local _, relativeTo = KrowiEVU_MerchantNextPageButton:GetPoint(1)
        Add(relativeTo == KrowiEVU_MerchantPageText and 'PASS' or 'FAIL', 'next page button placed by the skin, next to the page text')
    end
end

-- 'currency:<id>' or 'item:<id>' from a cost link, so links that differ only in their colour or level still match
local function GetCostKey(link)
    return link:match('(currency:%d+)') or link:match('(item:%d+)')
end

local function GetCostName(key)
    local kind, id = key:match('^(%a+):(%d+)$')
    if kind == 'currency' then
        local info = C_CurrencyInfo.GetCurrencyInfo(tonumber(id))
        return (info and info.name or key) .. ' (' .. key .. ')'
    end
    return (C_Item.GetItemInfo(tonumber(id)) or key) .. ' (' .. key .. ')'
end

-- How much of a cost the player has, the way the token banner reads it
local function GetHaveAmount(key)
    local kind, id = key:match('^(%a+):(%d+)$')
    if kind == 'currency' then
        local info = C_CurrencyInfo.GetCurrencyInfo(tonumber(id))
        return info and info.quantity
    end
    return C_Item.GetItemCount(tonumber(id), true, false, true, true)
end

-- The currencies Blizzard's own row shows for this vendor
local function GetVendorCurrencies()
    if C_MerchantFrame and C_MerchantFrame.GetMerchantCurrencies then
        return C_MerchantFrame.GetMerchantCurrencies() or {}
    end
    return GetMerchantCurrencies and { GetMerchantCurrencies() } or {}
end

-- The token banner against the costs of the items in the list, worked out here the way the banner should: each cost shown
-- once and nothing left from an earlier vendor or list, the token banner options followed. With the whole vendor in the
-- list, also every currency Blizzard's own row shows.
local function CheckTokenBanner()
    -- Shown is not enough: the banner is a child of Blizzard's MerchantMoneyInset, which another addon can hide (Plumber's
    -- Merchant Price before 1.9.7 moved it into a hidden frame of its own)
    if KrowiEVU_TokenBanner:IsVisible() then
        Add('PASS', 'token banner visible')
    else
        Add('FAIL', 'token banner not visible')
    end

    local options = addon.Options.db.profile.TokenBanner
    local indices = container:GetIndices()
    local gold, costs = 0, {}
    for _, index in ipairs(indices) do
        local info = merchantItemSlot.GetItemInfo(index)
        if info and info.price and info.price > 0 then -- Gold, also next to a currency (live MerchantFrame.lua:307)
            gold = gold + info.price
        end
        for costIndex = 1, GetMerchantItemCostInfo(index) or 0 do
            local texture, value, link = GetMerchantItemCostItem(index, costIndex)
            local key = texture and value and link and GetCostKey(link)
            if key then
                costs[key] = (costs[key] or 0) + value
            end
        end
    end

    local shownGold, shown = false, {}
    local i = 1
    while _G['KrowiEVU_TokenBannerToken' .. i] do
        local token = _G['KrowiEVU_TokenBannerToken' .. i]
        if token:IsShown() then
            if token.IsGold then
                shownGold = true
                -- Gold total off: only the gold the player has
                if not options.GoldTotal then
                    local text = token.Text:GetText()
                    Add(text and token.Have and text:find(token.Have, 1, true) == 1 and 'PASS' or 'FAIL', ('Gold total off: the gold token shows "%s", the gold you have is "%s"'):format(tostring(text), tostring(token.Have)))
                end
            elseif token.Link then
                local key = GetCostKey(token.Link) or token.Link
                shown[key] = (shown[key] or 0) + 1
            end
        end
        i = i + 1
    end

    local costNames, missing, extra = {}, {}, {}
    for key, value in next, costs do
        tinsert(costNames, GetCostName(key) .. ' x' .. value)
        if options.HideNone and key:find('^currency:') and GetHaveAmount(key) == 0 then -- Hide currencies you have none of
            if shown[key] then
                tinsert(extra, GetCostName(key) .. ', which you have none of')
            end
        elseif shown[key] ~= 1 then
            tinsert(missing, GetCostName(key) .. (shown[key] and (' shown ' .. shown[key] .. ' times') or ''))
        end
    end
    for key in next, shown do
        if not costs[key] then
            tinsert(extra, GetCostName(key))
        end
    end
    table.sort(costNames)
    Note(('costs of the %d items in the list: gold %d%s'):format(#indices, gold, #costNames > 0 and (', ' .. table.concat(costNames, ', ')) or ''))
    if (gold > 0) ~= shownGold then
        tinsert(gold > 0 and missing or extra, 'gold')
    end
    if #missing == 0 and #extra == 0 then
        Add('PASS', 'token banner: every cost of the list, nothing else')
    else
        Add('FAIL', ('token banner: missing %s; shown but should not be %s'):format(#missing > 0 and table.concat(missing, ', ') or 'none', #extra > 0 and table.concat(extra, ', ') or 'none'))
    end

    if #indices == GetMerchantNumItems() then
        local notCosts = {}
        for _, currencyId in ipairs(GetVendorCurrencies()) do
            if not costs['currency:' .. currencyId] then
                tinsert(notCosts, GetCostName('currency:' .. currencyId))
            end
        end
        if #notCosts > 0 then
            Add('FAIL', 'token banner: Blizzard\'s currency row would show ' .. table.concat(notCosts, ', ') .. ', which no item in the list costs')
        end
    end
end

-- The server sends the vendor's list for the merchant filter it was given; the addon's own filters must not lose items
-- there that filter All gets (the count under All is taken in the step that sets it)
local function CheckServerList()
    local filter = filters:GetFilter()
    local count = GetMerchantNumItems()
    if filter == LE_LOOT_FILTER_ALL then
        run.ServerAll = count
        return
    end
    Note(('the server sends %d items for filter %s'):format(count, tostring(filter)))
    if filter >= _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_NEW_RANGE'] and run.ServerAll then
        Add(count >= run.ServerAll and 'PASS' or 'FAIL', ('server list for the addon\'s filter %d: %d items, %d for All'):format(filter, count, run.ServerAll))
    end
end

-- Hide collected, Housing: decor the player owns anywhere (in storage, placed or not yet redeemed) is hidden, the rest shown
local function CheckHousing()
    if not addon.Util.IsMainline or filters:GetFilter() ~= LE_LOOT_FILTER_ALL then
        return
    end
    local inList = {}
    for _, index in ipairs(container:GetIndices()) do
        inList[index] = true
    end
    local profile = filters.db.profile
    local decor, wrong = 0, {}
    for index = 1, GetMerchantNumItems() do
        local itemId = GetMerchantItemID(index)
        local entry = itemId and filters.IsHousing(itemId) and C_HousingCatalog.GetCatalogEntryInfoByItem(itemId)
        if entry then
            decor = decor + 1
            local stored, placed, redeemable = entry.totalNumStored or 0, entry.totalNumPlaced or 0, entry.remainingRedeemable or 0
            local shown = inList[index] or false
            if placed > 0 then
                Note(('decor %s: %d stored, %d placed, %d to redeem, %s'):format(entry.name, stored, placed, redeemable, shown and 'shown' or 'hidden'))
            end
            if profile.HideCollected.Housing and (stored + placed + redeemable >= profile.HousingQuantity) == shown then
                tinsert(wrong, ('%s (%d owned, %s)'):format(entry.name, stored + placed + redeemable, shown and 'shown' or 'hidden'))
            end
        end
    end
    if decor == 0 then
        return
    end
    if not profile.HideCollected.Housing then
        Note(('%d decor items; Hide collected, Housing is off'):format(decor))
    elseif #wrong == 0 then
        Add('PASS', ('Hide collected, Housing: %d decor items, owned ones (%d or more) hidden'):format(decor, profile.HousingQuantity))
    else
        Add('FAIL', 'Hide collected, Housing wrong for ' .. table.concat(wrong, ', '))
    end
end

-- The recipe record behind Hide collected, Recipes my other characters know, under filter All; every client since #62
local function CheckRecipes()
    if filters:GetFilter() ~= LE_LOOT_FILTER_ALL then
        return
    end
    local inList = {}
    for _, index in ipairs(container:GetIndices()) do
        inList[index] = true
    end
    local recipes, byOthers, wrong = 0, 0, {}
    for index = 1, GetMerchantNumItems() do
        local itemId = GetMerchantItemID(index)
        if itemId and filters.IsRecipe(itemId) then
            recipes = recipes + 1
            if filters.IsRecipeKnownByOtherCharacter(itemId) then
                byOthers = byOthers + 1
                if filters.db.profile.HideCollected.RecipesOtherCharacters and inList[index] then
                    tinsert(wrong, (C_Item.GetItemInfo(itemId)) or tostring(itemId))
                end
            end
        end
    end
    if recipes == 0 then
        return
    end
    local characters = 0
    for _ in next, filters.db.global.KnownRecipes or {} do
        characters = characters + 1
    end
    Note(('%d recipes; %d known by another of the %d characters recorded'):format(recipes, byOthers, characters))
    if filters.db.profile.HideCollected.RecipesOtherCharacters then
        Add(#wrong == 0 and 'PASS' or 'FAIL', 'Recipes my other characters know: ' .. (#wrong == 0 and 'none of theirs shown' or ('shown ' .. table.concat(wrong, ', '))))
    end
end

-- The illusions the account has, by lower-case name, from the collection itself: no API maps an item to its illusion, so
-- this backs up the filter's tooltip check where the names match
local function GetCollectedIllusionsByName()
    local byName = {}
    if not (C_TransmogCollection and C_TransmogCollection.GetIllusions) then
        return byName
    end
    for _, illusion in ipairs(C_TransmogCollection.GetIllusions() or {}) do
        local name = C_TransmogCollection.GetIllusionStrings(illusion.sourceID)
        if name and not (issecretvalue and issecretvalue(name)) then
            byName[name:lower()] = illusion.isCollected
        end
    end
    return byName
end

-- The item's tooltip as the filters read it (Filters.lua, GetTooltipLines): type:text where C_TooltipInfo gives line types,
-- text alone on the Classic clients, line breaks shown as \n, the lines of the item a recipe makes in [ ] (GetNestedLines)
local function DescribeTooltipLines(itemId)
    local lines = filters.GetTooltipLines(itemId)
    if not lines then
        return 'not readable yet (data not loaded, or secret text)'
    end
    local first, last = filters.GetNestedLines(lines)
    local described = {}
    for i, line in ipairs(lines) do
        local text = (tostring(line.Text):gsub('\n', '\\n')):sub(1, 40)
        text = line.Type and ('%s:%s'):format(tostring(line.Type), text) or text
        if i == first then
            text = '[' .. text
        end
        if i == last then
            text = text .. ']'
        end
        tinsert(described, text)
    end
    return table.concat(described, ' | ')
end

-- Blizzard's "already known" strings (GlobalStrings.db2, #126): ITEM_SPELL_KNOWN reads "Already known", ERR_COSMETIC_KNOWN
-- (Retail) "Already Known". Kept apart from Filters.lua's own list, so the check does not lean on the code it checks
local KNOWN_GLOBALS = { 'ITEM_SPELL_KNOWN', 'ERR_COSMETIC_KNOWN' }
local function MatchKnownGlobal(text)
    if type(text) ~= 'string' then
        return
    end
    for _, global in ipairs(KNOWN_GLOBALS) do
        local value = _G[global]
        if type(value) == 'string' and text:lower() == value:lower() then
            return global
        end
    end
end

-- Whether the lines of the item a recipe makes carry Already known, which IsKnown leaves out
local function IsNestedKnown(itemId)
    local lines = filters.GetTooltipLines(itemId)
    local first, last = filters.GetNestedLines(lines or {})
    for i = first or 1, last or 0 do
        if MatchKnownGlobal(lines[i].Text) then
            return true
        end
    end
    return false
end

-- Hide collected, Illusions under filter All, which the step turned on: an illusion the filter finds collected (Blizzard's
-- Already known line) is hidden, the rest shown. The tooltip lines of the first few are noted, since only the game shows
-- what Blizzard puts there (illusions-hide-collected)
local MAX_TOOLTIP_NOTES = 4
local function CheckIllusions()
    local inList = {}
    for _, index in ipairs(container:GetIndices()) do
        inList[index] = true
    end
    local byName = GetCollectedIllusionsByName()
    local illusions, collected, matched, noted, wrong, disagree = 0, 0, 0, 0, {}, {}
    for index = 1, GetMerchantNumItems() do
        local itemId = GetMerchantItemID(index)
        if itemId and filters.IsIllusion(itemId) then
            illusions = illusions + 1
            local isCollected = filters.IsIllusionCollected(itemId)
            local shown = inList[index] or false
            local info = merchantItemSlot.GetItemInfo(index)
            local name = info and info.name or tostring(itemId)
            if isCollected then
                collected = collected + 1
            end
            if isCollected == shown and #wrong < 10 then
                tinsert(wrong, ('%s (%s, %s)'):format(name, isCollected and 'collected' or 'not collected', shown and 'shown' or 'hidden'))
            end
            -- Item names read "Illusion: Mongoose"; the collection may name it either way
            local inCollection = byName[name:lower()]
            if inCollection == nil then
                inCollection = byName[name:lower():match(':%s*(.+)$') or '']
            end
            if inCollection ~= nil then
                matched = matched + 1
                if inCollection ~= isCollected then
                    tinsert(disagree, ('%s (collection: %s, tooltip: %s)'):format(name, tostring(inCollection), tostring(isCollected)))
                end
            end
            if noted < MAX_TOOLTIP_NOTES then
                noted = noted + 1
                Note(('%s (item %d, %s, collected by name: %s): %s'):format(name, itemId, isCollected and 'Already known' or 'not known', tostring(inCollection), DescribeTooltipLines(itemId)))
            end
        end
    end
    Note(('%d consumables of type Other (what the Illusions filter takes as illusions), %d Already known, %d found in the collection by name'):format(illusions, collected, matched))
    Add(#wrong == 0 and 'PASS' or 'FAIL', 'Hide collected, Illusions: ' .. (#wrong == 0 and 'Already known ones hidden, the rest shown' or ('wrong for ' .. table.concat(wrong, ', '))))
    if #disagree > 0 then
        Add('FAIL', 'Illusions: the tooltip and the collection disagree for ' .. table.concat(disagree, ', '))
    elseif matched > 0 then
        Add('PASS', ('Illusions: the tooltip agrees with the collection for the %d found there by name'):format(matched))
    end
end

-- Hide collected, Recipes and Other under filter All, which the step turned on (#62): a recipe or an item in no category is
-- hidden exactly when the game marks it Already known (gear the Gear options hide excepted); the other categories follow
-- their own options and are not judged here. The reader is also checked against the mount and toy collections, which
-- proves it without a known recipe. The first recipes' lines are noted, on the Classic clients up to the item a recipe makes.
-- The filter category an item falls in, in IsOther's order, for the notes
local CATEGORIES = { 'Pet', 'Mount', 'Toy', 'Transmog', 'TransmogSet', 'Illusion', 'Recipe', 'Housing' }
local function GetCategory(itemId)
    for _, category in ipairs(CATEGORIES) do
        if filters['Is' .. category](itemId) then
            return category
        end
    end
    return 'Other'
end

local MAX_HIDDEN_NOTED = 15

-- The first line outside the item a recipe makes that is one of those strings without being ITEM_SPELL_KNOWN exactly, as
-- GLOBAL "text", or nil
local function GetOtherKnownLine(itemId)
    local lines = filters.GetTooltipLines(itemId)
    if not lines then
        return
    end
    local first, last = filters.GetNestedLines(lines)
    for i, line in ipairs(lines) do
        if not (first and i >= first and i <= last) and line.Text ~= ITEM_SPELL_KNOWN then
            local global = MatchKnownGlobal(line.Text)
            if global then
                return ('%s "%s"'):format(global, line.Text)
            end
        end
    end
end

local function CheckKnown()
    local inList = {}
    for _, index in ipairs(container:GetIndices()) do
        inList[index] = true
    end
    local start = debugprofilestop()
    filters:BuildList({})
    Note(('building the list of %d items took %.1f ms'):format(GetMerchantNumItems(), debugprofilestop() - start))
    local kinds = { Recipe = { All = 0, Known = 0 }, Other = { All = 0, Known = 0 } }
    local wrong, disagree, unreadable, noted, nestedKnown = {}, {}, 0, 0, {}
    local checked, unchecked, collectionNoted, hidden = {}, {}, 0, {}
    local otherKnown, otherMissed = {}, {}
    for index = 1, GetMerchantNumItems() do
        local itemId = GetMerchantItemID(index)
        if itemId then
            local known, readable = filters.IsKnown(itemId)
            local info = merchantItemSlot.GetItemInfo(index)
            local name = info and info.name or tostring(itemId)
            local otherLine = readable and GetOtherKnownLine(itemId)
            if otherLine then
                tinsert(otherKnown, ('%s (item %d, %s)'):format(name, itemId, otherLine))
                if not known then
                    tinsert(otherMissed, ('%s (item %d, %s)'):format(name, itemId, otherLine))
                end
            end
            local kind = filters.IsRecipe(itemId) and 'Recipe' or filters.IsOther(itemId) and 'Other' or nil
            if not inList[index] then
                tinsert(hidden, ('%s (item %d, %s%s)'):format(name, itemId, GetCategory(itemId), known and ', Already known' or ''))
            end
            if kind and not readable then
                unreadable = unreadable + 1
            elseif kind then
                kinds[kind].All = kinds[kind].All + 1
                if known then
                    kinds[kind].Known = kinds[kind].Known + 1
                end
                local shown = inList[index] or false
                local expected = not known and filters:ValidateGear(index, itemId)
                if shown ~= expected and #wrong < 10 then
                    tinsert(wrong, ('%s (%s, %s)'):format(name, known and 'known' or 'not known', shown and 'shown' or 'hidden'))
                end
                local isNestedKnown = IsNestedKnown(itemId)
                if isNestedKnown then
                    tinsert(nestedKnown, name)
                end
                if (noted < MAX_TOOLTIP_NOTES and (kind == 'Recipe' or known)) or isNestedKnown then
                    noted = noted + 1
                    Note(('%s (item %d, %s, %s): %s'):format(name, itemId, kind, known and 'Already known' or 'not known', DescribeTooltipLines(itemId)))
                end
            end
            -- A mount or toy the run could not compare is named, never passed over: a hidden collected one is never drawn,
            -- so its data may still be on its way (the first step asks for every item's)
            local collection, collected
            if filters.IsMount(itemId) then
                collection, collected = 'mount', filters.IsMountCollected(itemId)
            elseif filters.IsToy(itemId) then
                collection, collected = 'toy', filters.IsToyCollected(itemId)
            end
            if collection and (collected == nil or not readable) then
                tinsert(unchecked, ('%s (%s, %s)'):format(name, collection, collected == nil and 'not in the collection' or 'tooltip not readable yet'))
            elseif collection then
                collected = collected and true or false
                tinsert(checked, ('%s (%s, %s)'):format(name, collection, collected and 'collected' or 'not collected'))
                if collected ~= known then
                    tinsert(disagree, ('%s (collection: %s, tooltip: %s)'):format(name, tostring(collected), tostring(known)))
                end
                if collectionNoted < MAX_TOOLTIP_NOTES then
                    collectionNoted = collectionNoted + 1
                    Note(('%s (item %d, %s, %s): %s'):format(name, itemId, collection, known and 'Already known' or 'not known', DescribeTooltipLines(itemId)))
                end
            end
        end
    end
    Note(('%d recipes (%d Already known), %d items in no category (%d Already known), %d of them not readable yet'):format(
        kinds.Recipe.All, kinds.Recipe.Known, kinds.Other.All, kinds.Other.Known, unreadable))
    if #hidden > 0 then
        local more = #hidden - MAX_HIDDEN_NOTED
        Note(('%d hidden: %s%s'):format(#hidden, table.concat(hidden, ', ', 1, math.min(#hidden, MAX_HIDDEN_NOTED)),
            more > 0 and (', and %d more'):format(more) or ''))
    end
    Note(#nestedKnown == 0 and 'no Already known among the lines of an item a recipe makes'
        or ('Already known among the lines of the item made, not counted, for %d: %s'):format(#nestedKnown, table.concat(nestedKnown, ', ')))
    if #wrong > 0 then
        Add('FAIL', 'Hide collected, Recipes and Other: wrong for ' .. table.concat(wrong, ', '))
    elseif kinds.Recipe.All + kinds.Other.All == 0 then
        Add('SKIP', 'Hide collected, Recipes and Other: no readable recipe or item in no category at this vendor')
    else
        Add('PASS', 'Hide collected, Recipes and Other: Already known ones hidden, the rest shown')
    end
    if #otherMissed > 0 then
        Add('FAIL', 'Already Known: read as not known though the tooltip says so in another case or string (#126) for ' .. table.concat(otherMissed, ', '))
    elseif #otherKnown > 0 then
        Add('PASS', ('Already Known: read as known through a line other than ITEM_SPELL_KNOWN exactly (#126) for %d: %s'):format(#otherKnown, table.concat(otherKnown, ', ')))
    else
        Note('Already Known: no item at this vendor whose tooltip says it in another case or string (#126)')
    end
    if #disagree > 0 then
        Add('FAIL', 'Already known: the tooltip and the collection disagree for ' .. table.concat(disagree, ', '))
    elseif #checked > 0 then
        Add('PASS', ('Already known: the tooltip agrees with the collection for %d mounts and toys: %s'):format(#checked, table.concat(checked, ', ')))
    end
    if #unchecked > 0 then
        Note('Already known: not checked against the collection: ' .. table.concat(unchecked, ', '))
    elseif #checked == 0 then
        Note('Already known: no mount or toy at this vendor to check the tooltip against the collection')
    end
end

-- Mark collected items under filter All with every Hide collected option off, which the step set (highlight-known): each
-- shown slot carries the mark's color on its name frame and 90 % of it on its icon exactly when filters.IsCollected says the
-- item is collected; with the option off no slot does. Look Color, so the mark is green or Already Known's color. Both
-- colors are read: the name frame alone cannot tell Already Known's gray preset (0.5) from Blizzard's normal slot, and a
-- skin may hide the name frame.
local function IsColor(texture, r, g, b)
    local tr, tg, tb = texture:GetVertexColor()
    return math.abs(tr - r) < 0.01 and math.abs(tg - g) < 0.01 and math.abs(tb - b) < 0.01
end

local function IsMarked(slot, r, g, b)
    local nameFrame = slot.NameFrame or _G[slot:GetName() .. 'NameFrame']
    local button = slot.ItemButton
    local icon = button.icon or _G[button:GetName() .. 'IconTexture']
    return IsColor(nameFrame, r, g, b) and IsColor(icon, 0.9 * r, 0.9 * g, 0.9 * b)
end

local function CountMarked(r, g, b)
    local marked, collected, wrong, shown = {}, 0, {}, 0
    local _, perPage = GetGrid()
    for i = 1, perPage do
        local slot = GetItemSlot(i)
        local button = slot and slot.ItemButton
        if slot and slot:IsShown() and button.hasItem then
            shown = shown + 1
            local index = button:GetID()
            local itemId = GetMerchantItemID(index)
            local isCollected = itemId and filters.IsCollected(itemId) or false
            local isMarked = IsMarked(slot, r, g, b)
            if isCollected then
                collected = collected + 1
            end
            if isMarked then
                tinsert(marked, button.name or tostring(itemId))
            end
            if isMarked ~= isCollected and #wrong < 10 then
                tinsert(wrong, ('%s (%s, %s)'):format(button.name or tostring(itemId), isCollected and 'collected' or 'not collected', isMarked and 'marked' or 'not marked'))
            end
        end
    end
    return marked, collected, wrong, shown
end

local function CheckMarkCollected()
    local markCollected = filters.db.profile.MarkCollected
    local r, g, b = filters:GetMarkColor()
    Note(('mark color %.2f, %.2f, %.2f%s'):format(r, g, b, C_AddOns.IsAddOnLoaded('AlreadyKnown') and ' (Already Known is loaded: its color)' or ''))
    local marked, collected, wrong, shown = CountMarked(r, g, b)
    Note(('%d of %d shown slots collected; marked: %s'):format(collected, shown, #marked == 0 and 'none' or table.concat(marked, ', ')))
    if #wrong > 0 then
        Add('FAIL', 'Mark collected items on: wrong for ' .. table.concat(wrong, ', '))
    elseif collected == 0 then
        Add('SKIP', 'Mark collected items on: nothing on this page is collected, so only the unmarked slots were checked')
    else
        Add('PASS', ('Mark collected items on: the %d collected items marked, the rest not'):format(collected))
    end
    markCollected.Enabled = false
    container:Update()
    local markedOff = CountMarked(r, g, b)
    Add(#markedOff == 0 and 'PASS' or 'FAIL', 'Mark collected items off: ' .. (#markedOff == 0 and 'no slot marked' or ('still marked: ' .. table.concat(markedOff, ', '))))
    markCollected.Enabled = true -- On again for the screenshot; RestoreOptions puts the saved value back
    container:Update()
end

-- Retail's new-player tutorial points its buy arrow at Blizzard's hidden MerchantItem2 (live Blizzard_TutorialTutorials.lua
-- :2397); with Direction Rows the addon's slot 2 sits in the same place (tutorial-buy-arrow)
local function CheckTutorialArrow()
    if not addon.Util.IsModern then
        return
    end
    local slot = GetItemSlot(2)
    local left, top = MerchantItem2:GetLeft(), MerchantItem2:GetTop()
    local slotLeft, slotTop = slot and slot:GetLeft(), slot and slot:GetTop()
    if not (left and top and slotLeft and slotTop) then
        Add('SKIP', 'tutorial arrow: MerchantItem2 or the addon\'s slot 2 has no position')
        return
    end
    local same = math.abs(left - slotLeft) < 1 and math.abs(top - slotTop) < 1
    local text = ('tutorial arrow: MerchantItem2 at %.0f, %.0f, the addon\'s slot 2 at %.0f, %.0f'):format(left, top, slotLeft, slotTop)
    if addon.Options.db.profile.Direction == 'Columns' then
        Note(text .. ', Direction Columns')
    else
        Add(same and 'PASS' or 'FAIL', text)
    end
end

-- Room for an item counted from the bags: each bag that holds it gives its free slots times the stack size, plus what still
-- fits on the stacks of it there. Bag 5, the reagent bag on Retail and WoW Forever, reports type 0 like a plain bag but
-- takes crafting reagents only
local function CountBagRoom(itemId, stack)
    local isReagent = addon.Util.IsModern and select(17, C_Item.GetItemInfo(itemId)) == true
    local family = C_Item.GetItemFamily(itemId) or 0
    local room = 0
    for bag = 0, addon.Util.IsModern and 5 or 4 do
        local free, bagType = C_Container.GetContainerNumFreeSlots(bag)
        local holds = free and bagType and (bagType == 0 or (family ~= 0 and bit.band(family, bagType) == bagType))
        if holds and (bag ~= 5 or isReagent) then
            room = room + free * stack
            for slot = 1, C_Container.GetContainerNumSlots(bag) do
                local info = C_Container.GetContainerItemInfo(bag, slot)
                if info and info.itemID == itemId then
                    room = room + stack - (info.stackCount or 0)
                end
            end
        end
    end
    return room, isReagent
end

local function CheckBulkPurchaseRoom(index, itemId)
    local mixin = KrowiEVU_BulkPurchaseMixin
    local savedIndex = mixin.itemIndex
    mixin.itemIndex = index
    local ok, fit, stack = pcall(mixin.GetFreeBagSpace, mixin, itemId)
    mixin.itemIndex = savedIndex
    if not ok then
        Add('FAIL', 'Bulk Purchase bag space: ' .. tostring(fit))
        return
    end
    local room, isReagent = CountBagRoom(itemId, stack)
    local text = ('Bulk Purchase: room for %s of item %d (stack %s%s), %d counted from the bags'):format(tostring(fit), itemId,
        tostring(stack), isReagent and ', crafting reagent' or '', room)
    Add(fit == room and 'PASS' or 'FAIL', text)
end

-- Bulk Purchase's room for a currency against the cap and the amounts the game gives: every currency this vendor sells or takes
local function CheckBulkPurchaseCurrency()
    local links, seen = {}, {}
    local function AddLink(link)
        local id = link and link:match('currency:(%d+)')
        if id and not seen[id] then
            seen[id] = true
            tinsert(links, link)
        end
    end
    for i = 1, GetMerchantNumItems() do
        AddLink(GetMerchantItemLink(i))
        for j = 1, GetMerchantItemCostInfo(i) or 0 do
            AddLink((select(3, GetMerchantItemCostItem(i, j))))
        end
    end
    if #links == 0 then
        Add('SKIP', 'Bulk Purchase currency: none at this vendor')
        return
    end
    for _, link in ipairs(links) do
        local info = C_CurrencyInfo.GetCurrencyInfoFromLink(link)
        local ok, room = pcall(KrowiEVU_BulkPurchaseMixin.GetCurrencyRoom, link)
        local cap = info and info.maxQuantity or 0
        local counted = info and (info.useTotalEarnedForMaxQty and info.totalEarned or info.quantity) or 0
        local right = ok and (cap > 0 and room == math.max(cap - counted, 0) or cap <= 0 and room >= 1000000)
        Add(right and 'PASS' or 'FAIL', ('Bulk Purchase currency %s: room %s, %d counted of cap %d'):format(link:match('currency:(%d+)'), tostring(room), counted, cap))
    end
end

-- Bulk Purchase's room in the bags, worked out as a shift-click does, without buying: for the vendor's first item and, on
-- Retail and WoW Forever, its first crafting reagent, the one kind the reagent bag takes
local function CheckBulkPurchase()
    local index, itemId, reagentIndex, reagentId
    for i = 1, GetMerchantNumItems() do
        local link = GetMerchantItemLink(i)
        local id = link and tonumber(link:match('item:(%d+)'))
        if id then
            if not index then
                index, itemId = i, id
            end
            if addon.Util.IsModern and select(17, C_Item.GetItemInfo(id)) == true then
                reagentIndex, reagentId = i, id
                break
            end
        end
    end
    if not index then
        Add('SKIP', 'Bulk Purchase: no item at this vendor')
        return
    end
    local bags = {}
    for bag = 0, addon.Util.IsModern and 5 or 4 do
        local free, bagType = C_Container.GetContainerNumFreeSlots(bag)
        local text = ('%d: %s free, type %s'):format(bag, tostring(free), tostring(bagType))
        if bag > 0 then
            -- WoW Forever's 1.x build may have no bag 5
            local ok, slot = pcall(C_Container.ContainerIDToInventoryID, bag)
            if not ok then
                text = text .. ', no slot: ' .. tostring(slot)
            else
                text = text .. (', slot %s %s'):format(tostring(slot), slot and GetInventoryItemID('player', slot) and 'with a bag' or 'empty')
            end
        end
        tinsert(bags, text)
    end
    Note('bags ' .. table.concat(bags, '; '))
    CheckBulkPurchaseRoom(index, itemId)
    if reagentIndex and reagentIndex ~= index then
        CheckBulkPurchaseRoom(reagentIndex, reagentId)
    end
end

-- A click on a currency in the token banner opens the character window on its tab with currencies: Currency on Retail,
-- Forever and Mists, PvP on TBC; Era has neither, so nothing opens (classic-currency-click)
local characterShownBefore
local function CheckCurrencyClick()
    if characterShownBefore then
        Add('SKIP', 'currency click: the character window was open before the click')
        return
    end
    local subframes = CHARACTERFRAME_SUBFRAMES or {}
    local getCurrencyListSize = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyListSize or GetCurrencyListSize
    local expected
    if addon.Util.IsModern or tContains(subframes, 'TokenFrame') then
        expected = getCurrencyListSize() > 0 and 'TokenFrame' or nil
    elseif tContains(subframes, 'PVPFrame') then
        expected = 'PVPFrame'
    end
    local shown = CharacterFrame:IsShown()
    if not expected then
        Add(shown and 'FAIL' or 'PASS', 'currency click: ' .. (shown and 'the character window opened, though there is no tab to open' or 'nothing opens, as there is no tab to open'))
        return
    end
    local tab = _G[expected]
    local tabShown = tab and tab:IsVisible() or false
    Add(shown and tabShown and 'PASS' or 'FAIL', ('currency click: the character window %s, %s %s'):format(shown and 'opened' or 'did not open', expected, tabShown and 'shown' or 'not shown'))
end

-- The repair-all buttons run their mouse scripts while disabled, so they can say what they do with nothing to repair (#32)
local function CheckRepairButtons()
    if not MerchantRepairAllButton:IsShown() then
        return
    end
    for _, button in ipairs({ MerchantRepairAllButton, MerchantGuildBankRepairButton }) do
        if button:IsShown() then
            Add(button:GetMotionScriptsWhileDisabled() and 'PASS' or 'FAIL', ('%s: mouse scripts while disabled %s, now %s'):format(button:GetName(),
                tostring(button:GetMotionScriptsWhileDisabled()), button:IsEnabled() and 'enabled' or 'disabled'))
        end
    end
end

-- The tooltip of the repair-all button under the mouse: Blizzard's with the cost when something needs repair, the addon's
-- Nothing to repair line when the button is disabled
local function CheckRepairTooltip()
    if not (GameTooltip:IsShown() and GameTooltip:GetOwner() == MerchantRepairAllButton) then
        Add('FAIL', 'repair tooltip: no tooltip for the repair-all button under the mouse')
        return
    end
    local title = GameTooltipTextLeft1 and GameTooltipTextLeft1:GetText()
    local second = GameTooltipTextLeft2 and GameTooltipTextLeft2:IsShown() and GameTooltipTextLeft2:GetText()
    if MerchantRepairAllButton:IsEnabled() then
        Add(title == REPAIR_ALL_ITEMS and 'PASS' or 'FAIL', ('repair tooltip (something to repair): "%s"'):format(tostring(title)))
    else
        Add(title == REPAIR_ALL_ITEMS and second == addon.L['Nothing to repair'] and 'PASS' or 'FAIL', ('repair tooltip (nothing to repair): "%s", "%s"'):format(tostring(title), tostring(second)))
    end
end

-- [[ Sort (#55) ]] --
-- Each token's place in the order it first appears in the vendor's full list
local function GetTokenPositions()
    local position, count = {}, 0
    for index = 1, GetMerchantNumItems() do
        for costIndex = 1, GetMerchantItemCostInfo(index) or 0 do
            local _, _, link = GetMerchantItemCostItem(index, costIndex)
            local key = link and GetCostKey(link)
            if key and not position[key] then
                count = count + 1
                position[key] = count
            end
        end
    end
    return position
end

-- Worked out here from the merchant API, not with the filter's own comparison; for Token price the first token, in the
-- vendor's order, that the item costs and its amount
local function GetSortValue(index, by, position)
    if by == 'Quality' then
        local itemId = GetMerchantItemID(index)
        return itemId and C_Item.GetItemQualityByID(itemId)
    elseif by == 'TokenPrice' then
        local first, amount
        for costIndex = 1, GetMerchantItemCostInfo(index) or 0 do
            local _, value, link = GetMerchantItemCostItem(index, costIndex)
            local key = link and GetCostKey(link)
            if key and position[key] and (not first or position[key] < first) then
                first, amount = position[key], value
            end
        end
        return first and { first, amount }
    end
    local info = merchantItemSlot.GetItemInfo(index)
    if by == 'Name' then
        return info and info.name
    end
    return info and info.price and info.price > 0 and info.price or nil
end

-- Whether a may come right before b: no value last, then name A to Z, prices cheapest first, quality best first, Reverse
-- flipping the direction but not where the items without a value go, nor the token groups' order
local function MayPrecede(a, b, by, reverse)
    if a == nil then
        return b == nil
    elseif b == nil then
        return true
    end
    if by == 'TokenPrice' then
        if a[1] ~= b[1] then
            return a[1] < b[1]
        end
        a, b = a[2], b[2]
    elseif by == 'Name' then
        a, b = strcmputf8i(a, b), 0
    elseif by == 'Quality' then
        a, b = b, a
    end
    if reverse then
        return a >= b
    end
    return a <= b
end

local function CheckSort(by, reverse)
    local list = container:GetIndices()
    local position = GetTokenPositions()
    local values, withValue = {}, 0
    for _, index in ipairs(list) do
        values[index] = GetSortValue(index, by, position)
        if values[index] ~= nil then
            withValue = withValue + 1
        end
    end
    local wrong
    for i = 1, #list - 1 do
        if not MayPrecede(values[list[i]], values[list[i + 1]], by, reverse) then
            wrong = i
            break
        end
    end
    local text = ('sort by %s%s: %d of %d items have a value'):format(by, reverse and ', reversed' or '', withValue, #list)
    if wrong then
        Add('FAIL', text .. (', out of order at %d and %d (vendor items %d and %d)'):format(wrong, wrong + 1, list[wrong], list[wrong + 1]))
    else
        Add('PASS', text .. ', in order')
    end
    if by ~= 'TokenPrice' then
        return
    end
    -- The token banner shows its tokens in the same order, after gold
    local last, misplaced, i = 0, {}, 1
    while _G['KrowiEVU_TokenBannerToken' .. i] do
        local token = _G['KrowiEVU_TokenBannerToken' .. i]
        if token:IsShown() and not token.IsGold and token.Link then
            local place = position[GetCostKey(token.Link)]
            if not place or place <= last then
                tinsert(misplaced, GetCostKey(token.Link) or tostring(token.Link))
            end
            last = place or last
        end
        i = i + 1
    end
    Add(#misplaced == 0 and 'PASS' or 'FAIL', 'token banner in the vendor\'s token order' .. (#misplaced > 0 and (', out of place: ' .. table.concat(misplaced, ', ')) or ''))
end

-- The best armor each class wears (Cloth 1, Leather 2, Mail 3, Plate 4), and the one it wears before level 40 where the
-- client has the old proficiencies; written out here so the check does not use the filter's own proficiency spells
local CLASS_ARMOR = {
    WARRIOR = { 4, 3 }, PALADIN = { 4, 3 }, DEATHKNIGHT = { 4, 4 },
    HUNTER = { 3, 2 }, SHAMAN = { 3, 2 }, EVOKER = { 3, 3 },
    ROGUE = { 2, 2 }, DRUID = { 2, 2 }, MONK = { 2, 2 }, DEMONHUNTER = { 2, 2 },
    MAGE = { 1, 1 }, PRIEST = { 1, 1 }, WARLOCK = { 1, 1 },
}

-- The Gear options against every weapon and armor piece of the vendor: none that breaks one is in the list
local function CheckGear()
    local gear = filters.db.profile.Gear
    local best = filters:GetBestArmorSubClass()
    -- The filter looks the best armor up only while Hide sub-optimal armor is on (filters:PrepareGear)
    if gear.HideSubOptimalArmor then
        Note('best armor known: ' .. (best and C_Item.GetItemSubClassInfo(Enum.ItemClass.Armor, best) or 'cloth only, or no armor proficiency found'))
    end
    -- Retail learns every proficiency at once; WoW Forever's rules are unknown, so only noted there
    local classArmor = CLASS_ARMOR[select(2, UnitClass('player'))]
    if gear.HideSubOptimalArmor and classArmor and not addon.Util.IsForever then
        local expected = (addon.Util.IsMainline or UnitLevel('player') >= 40) and classArmor[1] or classArmor[2]
        local actual = best or 1
        Add(actual == expected and 'PASS' or 'FAIL', ('best armor %d for this class and level, %d found from the proficiencies (1 cloth to 4 plate)'):format(expected, actual))
    end
    local inList = {}
    for _, index in ipairs(container:GetIndices()) do
        inList[index] = true
    end
    local rangeOn = filters.ItemLevelShown and (gear.MinItemLevel > 0 or gear.MaxItemLevel > 0)
    local pieces, hidden, wrong, noLevel = 0, 0, {}, 0
    for index = 1, GetMerchantNumItems() do
        local itemId = GetMerchantItemID(index)
        local _, _, _, equipLoc, _, classId, subClassId = C_Item.GetItemInfoInstant(itemId or 0)
        if itemId and (classId == Enum.ItemClass.Armor or classId == Enum.ItemClass.Weapon) then
            pieces = pieces + 1
            local info = merchantItemSlot.GetItemInfo(index)
            local quality = C_Item.GetItemQualityByID(itemId)
            local itemLevel = rangeOn and filters.GetMerchantItemLevel(index)
            if rangeOn and not itemLevel then
                noLevel = noLevel + 1
            end
            local breaks = (gear.UsableOnly and info and info.name and not info.isUsable)
                or (best and gear.HideSubOptimalArmor and classId == Enum.ItemClass.Armor and subClassId >= 1 and subClassId < best and equipLoc ~= 'INVTYPE_CLOAK')
                or (gear.MinQuality > 0 and quality and quality < gear.MinQuality)
                or (itemLevel and ((gear.MinItemLevel > 0 and itemLevel < gear.MinItemLevel) or (gear.MaxItemLevel > 0 and itemLevel > gear.MaxItemLevel)))
            if not inList[index] then
                hidden = hidden + 1
            elseif breaks then
                tinsert(wrong, info and info.name or tostring(itemId))
            end
        end
    end
    if pieces == 0 then
        Add('SKIP', 'Gear: this vendor sells no weapons or armor')
        return
    end
    if rangeOn then
        Note(('item level range %d to %d (0 is off); %d pieces without a level yet, kept'):format(gear.MinItemLevel, gear.MaxItemLevel, noLevel))
    end
    Add(#wrong == 0 and 'PASS' or 'FAIL', ('Gear: %d of %d weapon and armor pieces hidden'):format(hidden, pieces) .. (#wrong > 0 and ('; shown though they should not be: ' .. table.concat(wrong, ', ')) or ''))
end

-- Scrap's merchant button on the Classic clients (#80, Plugins/Scrap.lua): inside the window, and Blizzard's repair-all
-- button with this addon's one anchor, not Scrap's second
local function CheckScrap()
    local button = not addon.Util.IsModern and C_AddOns.IsAddOnLoaded('Scrap') and Scrap and Scrap.Merchant
    if not (button and button:IsVisible()) then
        return
    end
    local placed = KrowiEVU.PluginsApi.Plugins.Scrap.LastPlaced
    if placed then
        Note(('Scrap had anchored its button to %s and the repair-all button had %d anchor(s), before the plugin placed them'):format(tostring(placed.ScrapAnchor), placed.RepairAllPoints))
    end
    local left, right, frameLeft, frameRight = button:GetLeft(), button:GetRight(), MerchantFrame:GetLeft(), MerchantFrame:GetRight()
    if not (left and right and frameLeft and frameRight) then
        Add('SKIP', 'Scrap: its button has no position')
        return
    end
    local scale, frameScale = button:GetEffectiveScale(), MerchantFrame:GetEffectiveScale()
    local inside = left * scale >= frameLeft * frameScale - 1 and right * scale <= frameRight * frameScale + 1
    Add(inside and 'PASS' or 'FAIL', 'Scrap: its button is ' .. (inside and 'inside' or 'outside') .. ' the window')
    -- Scrap makes it 37 wide; two anchors left over from another vendor stretch it
    local width = right - left
    Add(math.abs(width - 37) < 1 and 'PASS' or 'FAIL', ('Scrap: its button is %.0f wide (37 unstretched)'):format(width))
    if MerchantRepairAllButton:IsShown() then
        local points = MerchantRepairAllButton:GetNumPoints()
        Add(points == 1 and 'PASS' or 'FAIL', ('Scrap: the repair-all button has %d anchor(s)'):format(points))
    end
end

local function CheckMerchantTab()
    CheckGrid()
    CheckBlizzardHidden()
    CheckPaging()
    CheckPlugins()
    CheckTokenBanner()
    CheckServerList()
    CheckHousing()
    CheckRecipes()
    CheckScrap()
end

-- Every slot drawn under a search has the word in its name, a currency for sale too
local function CheckSearch()
    CheckMerchantTab()
    local word = KrowiEVU_SearchBox:GetText():lower()
    local shown, wrong = 0, {}
    local _, perPage = GetGrid()
    for i = 1, perPage do
        local slot = GetItemSlot(i)
        local name = slot and slot:IsShown() and _G[slot:GetName() .. 'Name']:GetText()
        if name and name ~= '' then
            shown = shown + 1
            if not name:lower():find(word, 1, true) then
                tinsert(wrong, name)
            end
        end
    end
    Add(shown > 0 and #wrong == 0 and 'PASS' or 'FAIL', ('search "%s": %d items shown%s'):format(word, shown, #wrong > 0 and (', without the word: ' .. table.concat(wrong, ', ')) or ''))
end

-- A typed grid of 99 by 99 is held to the screen's size, or to the grid the player has when that is larger
local function CheckTypedGrid()
    local merchantFrame = addon.Gui.MerchantFrame
    local profile = addon.Options.db.profile
    local numColumns, numRows = merchantFrame.ClampTypedGrid(99, 99)
    local ratio = UIParent:GetEffectiveScale() / MerchantFrame:GetEffectiveScale()
    local width, height = merchantFrame.GetMerchantInfoSize(numColumns, numRows, true)
    local fits = (width <= UIParent:GetWidth() * ratio or numColumns == profile.NumColumns) and (height <= UIParent:GetHeight() * ratio or numRows == profile.NumRows)
    Add(fits and 'PASS' or 'FAIL', ('99x99 typed becomes %dx%d (columns x rows)'):format(numColumns, numRows))
end

local function CheckTooltip()
    -- The item under the mouse at the screenshot, whichever slot the mouse entered first
    local hovered = GameTooltip:IsShown() and GameTooltip:GetOwner()
    if not (hovered and hookedButtons[hovered]) then
        Add('SKIP', 'tooltip: no item tooltip under the mouse at the screenshot')
        return
    end
    local _, link = GameTooltip:GetItem()
    local title = GameTooltipTextLeft1 and GameTooltipTextLeft1:GetText()
    if issecretvalue and (issecretvalue(link) or issecretvalue(title)) then
        Add('SKIP', 'tooltip: its item is a secret value here')
        return
    end
    local tooltipItemId = link and tonumber(link:match('item:(%d+)'))
    local slotItemId = GetMerchantItemID(hovered:GetID())
    local slotName = hovered:GetParent().Name:GetText()
    -- A recipe's tooltip reports the item it teaches through GetItem, so the title counts as well
    local matches = (tooltipItemId and tooltipItemId == slotItemId) or (title and title == slotName)
    Add(matches and 'PASS' or 'FAIL', ('tooltip "%s" (item %s) for the slot "%s" (item %s)'):format(tostring(title), tostring(tooltipItemId), tostring(slotName), tostring(slotItemId)))
end

-- Krowi_Util's client flags against the ones this client's project id should give, so every client's run shows that a
-- Krowi_Util change kept the flags other addons read
local function CheckClientFlags()
    local expected = EXPECTED_FLAGS[WOW_PROJECT_ID]
    if not expected then
        Note(('no expected client flags for project %s'):format(tostring(WOW_PROJECT_ID)))
        return
    end
    local wrong = {}
    for _, name in ipairs(CLIENT_FLAGS) do
        local value = addon.Util[name]
        if (value and true or false) ~= (expected[name] or false) then
            tinsert(wrong, name .. '=' .. tostring(value))
        end
    end
    if #wrong == 0 then
        Add('PASS', ('client flags for project %d: %s'):format(WOW_PROJECT_ID, table.concat(run.Flags, ', ')))
    else
        Add('FAIL', ('client flags for project %d wrong: %s'):format(WOW_PROJECT_ID, Join(wrong)))
    end
end

-- This addon's Lua errors in this session, also from before the run (the first draw, a plugin), as BugGrabber caught them
local function CheckErrors()
    if not (BugGrabber and type(BugGrabber.GetDB) == 'function' and type(BugGrabber.GetSessionId) == 'function') then
        Note('no BugGrabber, so Lua errors are not checked')
        return
    end
    local session = BugGrabber:GetSessionId()
    local found = {}
    for _, err in ipairs(BugGrabber:GetDB()) do
        if err.session == session and ((type(err.message) == 'string' and err.message:find(addonName, 1, true))
            or (type(err.stack) == 'string' and err.stack:find(addonName, 1, true))) then
            tinsert(found, err)
        end
    end
    if #found == 0 then
        Add('PASS', 'no Lua error from this addon this session (BugGrabber)')
        return
    end
    for _, err in ipairs(found) do
        Add('FAIL', ('Lua error x%d: %s'):format(err.counter or 1, tostring(err.message):sub(1, 300)))
    end
end

local function CheckBuyback()
    local shown = {}
    local i = 1
    while GetItemSlot(i) do
        if GetItemSlot(i):IsShown() then
            tinsert(shown, i)
        end
        i = i + 1
    end
    if #shown == 0 and not paging:IsShown() then
        Add('PASS', 'the addon\'s slots and page controls hidden')
    else
        Add('FAIL', 'the addon\'s widgets shown: slots ' .. (#shown > 0 and Join(shown) or 'none') .. (paging:IsShown() and ', page controls' or ''))
    end

    local hidden = {}
    for j = 1, BUYBACK_ITEMS_PER_PAGE do
        if not _G['MerchantItem' .. j]:IsShown() then
            tinsert(hidden, j)
        end
    end
    Add(#hidden == 0 and 'PASS' or 'FAIL', ('Blizzard\'s %d buyback slots shown'):format(BUYBACK_ITEMS_PER_PAGE) .. (#hidden > 0 and (', hidden: ' .. Join(hidden)) or ''))

    local _, relativeTo, _, x, y = MerchantItem1:GetPoint(1)
    local placed = relativeTo == MerchantFrame and math.abs(x - container.FirstOffsetX) < 0.5 and math.abs(y - container.FirstOffsetY) < 0.5
    Add(placed and 'PASS' or 'FAIL', ('buyback slot 1 at %s, %s from the window\'s top left'):format(tostring(x), tostring(y)))
    Add(not KrowiEVU_MerchantResizeGrip:IsShown() and 'PASS' or 'FAIL', 'resize grip ' .. (KrowiEVU_MerchantResizeGrip:IsShown() and 'shown on Buyback' or 'hidden on Buyback'))
    KrowiEVU_OptionsButton:ShowHide() -- What a profile change and the Show options button option run
    Add(not KrowiEVU_OptionsButton:IsShown() and 'PASS' or 'FAIL', 'gear ' .. (KrowiEVU_OptionsButton:IsShown() and 'shown on Buyback' or 'hidden on Buyback'))
end

-- [[ Window mover and resize grip ]] --
-- Moving the window (#138) and sizing the grid with the corner grip (#139), through the functions the drags call: the kit
-- cannot drag. Gui/WindowMover.lua stores a spot as the window's top-left offset from UIParent's top-left.
local windowMover = addon.Gui.WindowMover
local merchantFrameGui = addon.Gui.MerchantFrame
local windowSpot -- {X, Y} the move step put the window at

local function GetTopLeft()
    local ratio = UIParent:GetEffectiveScale() / MerchantFrame:GetEffectiveScale()
    return MerchantFrame:GetLeft(), MerchantFrame:GetTop() - UIParent:GetTop() * ratio
end

local function IsNear(a, b)
    return a and b and math.abs(a - b) < 1
end

local function CheckWindowAt(x, y, what)
    local left, top = GetTopLeft()
    Add(IsNear(left, x) and IsNear(top, y) and 'PASS' or 'FAIL', ('window %s: top-left at %.1f, %.1f, expected %.1f, %.1f'):format(what, left or -1, top or -1, x, y))
end

local function CheckWindowOnScreen()
    local ratio = UIParent:GetEffectiveScale() / MerchantFrame:GetEffectiveScale()
    local left, top = GetTopLeft()
    local onScreen = left + MerchantFrame:GetWidth() >= 39 and left <= UIParent:GetWidth() * ratio - 39 and top <= 0.5 and top >= 19 - UIParent:GetHeight() * ratio
    Add(onScreen and 'PASS' or 'FAIL', ('window clamped: top-left at %.1f, %.1f, %dx%d, screen %dx%d'):format(left, top, MerchantFrame:GetWidth(), MerchantFrame:GetHeight(), UIParent:GetWidth() * ratio, UIParent:GetHeight() * ratio))
end

local function CheckWindowEnvironment()
    Add(not MerchantFrame:IsProtected() and 'PASS' or 'FAIL', 'MerchantFrame is ' .. (MerchantFrame:IsProtected() and 'protected: moving it in combat would be blocked' or 'not protected'))
    local otherMover = windowMover.GetOtherMover()
    Note('other window mover: ' .. (otherMover or 'none') .. (otherMover and ' (it drags; Make Window Movable greyed out)' or ''))
end

-- The window's size against SetMerchantFrameSize's formula, its top-left where it was, and the grip in the corner
local function CheckGripGrid(numColumns, numRows, topLeft)
    local profile = addon.Options.db.profile
    Add(profile.NumColumns == numColumns and profile.NumRows == numRows and 'PASS' or 'FAIL', ('grid %dx%d (columns x rows), expected %dx%d'):format(profile.NumColumns, profile.NumRows, numColumns, numRows))
    local width, height = merchantFrameGui.GetMerchantInfoSize(numColumns, numRows, paging:IsShown())
    Add(IsNear(MerchantFrame:GetWidth(), width) and IsNear(MerchantFrame:GetHeight(), height) and 'PASS' or 'FAIL', ('window %dx%d, expected %dx%d'):format(MerchantFrame:GetWidth(), MerchantFrame:GetHeight(), width, height))
    CheckWindowAt(topLeft[1], topLeft[2], 'top-left kept')
    local grip = KrowiEVU_MerchantResizeGrip
    local inCorner = grip:IsVisible() and IsNear(grip:GetRight(), MerchantFrame:GetRight() - 3) and IsNear(grip:GetBottom(), MerchantFrame:GetBottom() + 3)
    Add(inCorner and 'PASS' or 'FAIL', 'resize grip ' .. (inCorner and 'shown in the bottom-right corner' or ('not in the corner (shown: ' .. tostring(grip:IsVisible()) .. ')')))
end

local dragTarget, dragStart, OnDragTargetEnter -- The kit's drag (below); OnDragTargetEnter is set with the runner

-- A drag step that gave up (no mouse within MOUSE_WAIT): the window stops following the cursor, the target goes
local function EndDrag()
    windowMover.StopMoving()
    if dragTarget then
        dragTarget:Hide()
    end
end

-- checkFit: the window must end inside the screen, unless the grid already went past it before the step
local function GripStep(name, text, getGrid, checkFit)
    local topLeft, numColumns, numRows, fitBefore
    return {
        Name = name,
        Text = text,
        Run = function()
            EndDrag()
            local ratio = UIParent:GetEffectiveScale() / MerchantFrame:GetEffectiveScale()
            fitBefore = MerchantFrame:GetRight() <= UIParent:GetRight() * ratio + 1 and MerchantFrame:GetBottom() >= -1
            topLeft = { GetTopLeft() }
            numColumns, numRows = getGrid()
            numColumns, numRows = merchantFrameGui.ClampGrid(numColumns, numRows)
            merchantFrameGui.ResizeTo(numColumns, numRows)
        end,
        Check = function()
            CheckMerchantTab()
            CheckGripGrid(numColumns, numRows, topLeft)
            if checkFit then
                local ratio = UIParent:GetEffectiveScale() / MerchantFrame:GetEffectiveScale()
                local right, bottom, screenRight = MerchantFrame:GetRight(), MerchantFrame:GetBottom(), UIParent:GetRight() * ratio
                local fits = right <= screenRight + 1 and bottom >= -1
                local columnWidth, rowHeight = merchantFrameGui.GetGridStep()
                local noRoomLeft = right + columnWidth > screenRight + 1 or bottom - rowHeight < -1 -- One more would not fit
                if fitBefore then
                    Add(fits and noRoomLeft and 'PASS' or 'FAIL', ('window inside the screen and no room for one more column or row: right %d of %d, bottom %d'):format(right, screenRight, bottom))
                else
                    Note(('the grid was already past the screen before this step: right %d of %d, bottom %d'):format(right, screenRight, bottom))
                end
            end
        end,
    }
end

-- [[ A drag by the kit ]] --
-- The mouse-down the window's own hook gets, then the kit moves the mouse onto a target 150 px away: the window follows
-- (StartMoving), and the target's OnEnter gives the mouse-up. Checks the window moved with the cursor and the spot stored.
local function GetDragTarget()
    if not dragTarget then
        dragTarget = CreateFrame('Frame', nil, UIParent)
        dragTarget:SetFrameStrata('FULLSCREEN_DIALOG')
        dragTarget:SetSize(24, 24)
        -- No OnEnter: while a frame is being moved the game sends none to other frames (Mists, 2026-11-28), so the target
        -- watches the cursor itself
        dragTarget:SetScript('OnUpdate', function(self)
            local scale = UIParent:GetEffectiveScale()
            local cursorX, cursorY = GetCursorPosition()
            local centerX, centerY = self:GetCenter()
            if math.abs(cursorX / scale - centerX) < 4 and math.abs(cursorY / scale - centerY) < 4 then
                OnDragTargetEnter()
            end
        end)
        dragTarget:Hide()
    end
    return dragTarget
end

-- [[ Choices ]] --
local CUSTOM_FILTERS = {'TRANSMOG', 'MOUNTS', 'PETS', 'TOYS', 'RECIPES', 'TRANSMOG_SETS', 'ILLUSIONS', 'HOUSING' }

-- The custom filter that keeps the most items while still leaving some out
local function PickFilter()
    local total = GetMerchantNumItems()
    local bestFilter, bestName, bestCount
    for _, name in ipairs(CUSTOM_FILTERS) do
        local filter = _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_' .. name]
        local count = 0
        local ok = pcall(function()
            for i = 1, total do
                local itemId = GetMerchantItemID(i)
                if itemId and filters:Validate(filter, itemId) then
                    count = count + 1
                end
            end
        end)
        if ok and count > 0 and count < total and (not bestCount or count > bestCount) then
            bestFilter, bestName, bestCount = filter, name, count
        end
    end
    return bestFilter, bestName, bestCount
end

-- A word from the item names that matches the most items while still leaving some out
local function PickSearchWord()
    local names = {}
    for i = 1, GetMerchantNumItems() do
        local info = merchantItemSlot.GetItemInfo(i)
        if info and info.name then
            tinsert(names, info.name:lower())
        end
    end
    local bestWord, bestCount
    for i = 1, math.min(#names, 20) do
        for word in names[i]:gmatch('[^%s%p]+') do
            if #word >= 4 then
                local count = 0
                for _, name in ipairs(names) do
                    if name:find(word, 1, true) then
                        count = count + 1
                    end
                end
                if count < #names and (not bestCount or count > bestCount) then
                    bestWord, bestCount = word, count
                end
            end
        end
    end
    return bestWord or (names[1] and names[1]:sub(1, 3))
end

-- [[ Settings ]] --
-- What the options button runs after a grid change
local function ApplyGrid()
    addon.Gui.OptionsButton.UpdateView()
end

local function RestoreGrid()
    local profile = addon.Options.db.profile
    if profile.NumRows ~= saved.Rows or profile.NumColumns ~= saved.Columns then
        profile.NumRows, profile.NumColumns = saved.Rows, saved.Columns
        ApplyGrid()
    end
end

-- The Gear and token banner options the steps change
local function RestoreOptions()
    local gear = filters.db.profile.Gear
    gear.UsableOnly, gear.HideSubOptimalArmor, gear.MinQuality = saved.Gear.UsableOnly, saved.Gear.HideSubOptimalArmor, saved.Gear.MinQuality
    gear.MinItemLevel, gear.MaxItemLevel = saved.Gear.MinItemLevel, saved.Gear.MaxItemLevel
    local tokenBanner = addon.Options.db.profile.TokenBanner
    tokenBanner.GoldTotal, tokenBanner.HideNone = saved.GoldTotal, saved.HideNone
    local hideCollected = filters.db.profile.HideCollected
    for key, value in next, saved.HideCollected do
        hideCollected[key] = value
    end
    local markCollected = filters.db.profile.MarkCollected
    markCollected.Enabled, markCollected.Look = saved.MarkCollected.Enabled, saved.MarkCollected.Look
    filters.db.profile.Sort.By, filters.db.profile.Sort.Reverse = saved.Sort.By, saved.Sort.Reverse
end

-- A step that sorts the list under filter All (#55)
local function SortStep(by, reverse)
    return {
        Name = 'sort-' .. by:lower() .. (reverse and '-reverse' or ''),
        Text = 'filter All, sort by ' .. addon.L['Sort_' .. by] .. (reverse and ', ' .. addon.L['Reverse order'] or ''),
        Run = function()
            RestoreOptions()
            filters.db.profile.Sort.By, filters.db.profile.Sort.Reverse = by, reverse
            KrowiEVU_FilterButton:SetFilter(LE_LOOT_FILTER_ALL)
        end,
        Check = function()
            CheckMerchantTab()
            CheckSort(by, reverse)
        end,
    }
end

local optionsWindow = addon.Options.Window

local function CloseOptions()
    local frame = optionsWindow.Tab:GetFrame()
    if frame and optionsWindow.Tab:IsShown() then
        frame:Hide()
    end
end

-- A row of the options window by its setting (Options/Window/Sections.lua)
local function GetOptionRow(sectionId, optionId)
    for _, section in ipairs(optionsWindow.Sections) do
        if section.Id == sectionId then
            for _, element in ipairs(section.Elements) do
                if element.Option and element.Option.Id == optionId then
                    return element.Option
                end
            end
        end
    end
end

-- One section of the options window over the vendor, for its screenshot; the session's Lua errors are the last step's
local function OptionsStep(id)
    return {
        Name = 'options-' .. id,
        Text = 'the options window, section ' .. id,
        Run = function()
            addon.Options:Open(id)
        end,
        Check = function()
            local frame = optionsWindow.Tab:GetFrame()
            local shown = optionsWindow.Tab:IsShown()
            local section = frame and frame.SectionId
            Add(shown and section == id and 'PASS' or 'FAIL', ('options window %s, on section %s'):format(shown and 'shown' or 'hidden', tostring(section)))
        end,
    }
end

local function Restore()
    CloseOptions()
    RestoreOptions()
    RestoreGrid()
    if saved.Filter == _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_SEARCH'] then
        KrowiEVU_SearchBox:SetText(saved.Search)
    end
    KrowiEVU_FilterButton:SetFilter(saved.Filter)
    KrowiEVU_Filters.LastFilter = saved.LastFilter
    addon.Options.db.profile.HighlightOptionsButton = saved.HighlightOptionsButton
    KrowiEVU_OptionsButton:UpdateHighlight()
    EndDrag()
    windowMover.SetState(saved.Window)
end

-- The gear's first-time highlight (a fresh install): shown and pulsing while HighlightOptionsButton is set, gone and the
-- setting cleared after ClearHighlight, which a click on the gear runs (OptionsButtonMixin OnLoad)
local function CheckHighlight()
    local button = KrowiEVU_OptionsButton
    local glow, pulse = button.HighlightGlow, button.HighlightPulse
    local shown = glow and glow:IsVisible() and pulse:IsPlaying() or false
    Add(shown and 'PASS' or 'FAIL', 'gear highlight: ' .. (shown and 'shown and pulsing' or 'not shown')
        .. (glow and (' (%dx%d around a %dx%d gear)'):format(glow:GetWidth(), glow:GetHeight(), button:GetWidth(), button:GetHeight()) or ''))
    button:ClearHighlight()
    local cleared = not (glow and glow:IsShown()) and addon.Options.db.profile.HighlightOptionsButton == false
    Add(cleared and 'PASS' or 'FAIL', 'gear highlight: ' .. (cleared and 'gone after the click handler, setting cleared' or 'still there after the click handler'))
    addon.Options.db.profile.HighlightOptionsButton = true -- Shown again for the screenshot; Restore puts the saved value back
    button:UpdateHighlight()
end

-- What an opening vendor does with a search, without closing the window: the filter button's part of the hooks, with Remember
-- filter off. The options go back at once, so a run stopped here leaves them as they were
local function CheckRememberSearch(word)
    local profile = addon.Options.db.profile
    local search = _G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_SEARCH']
    local filter, between, text = profile.RememberFilter, profile.RememberSearchBetweenVendors, profile.RememberSearch
    local function Open(rememberSearch)
        profile.RememberFilter, profile.RememberSearch, profile.RememberSearchBetweenVendors = false, rememberSearch, false
        if addon.Util.IsModern then
            -- Secure before and not after: the game refreshed the window inside the call, on the addon's taint (2026-12-27-audit-bugs)
            local before = issecurevariable(MerchantFrame, 'update')
            SetMerchantFilter(LE_LOOT_FILTER_ALL) -- What Blizzard's reset has done by then
            Note(('MerchantFrame.update secure before SetMerchantFilter: %s, after: %s'):format(tostring(before), tostring((issecurevariable(MerchantFrame, 'update')))))
        end
        local ok, err = pcall(KrowiEVU_FilterButton.OnVendorOpened, KrowiEVU_FilterButton)
        profile.RememberFilter, profile.RememberSearchBetweenVendors, profile.RememberSearch = filter, between, text
        return ok and filters:GetFilter() or err
    end
    local kept = Open(true)
    local right = kept == search and KrowiEVU_SearchBox:GetText() == word
    Add(right and 'PASS' or 'FAIL', ('Remember search alone, the same vendor: filter %s, search "%s"'):format(tostring(kept), KrowiEVU_SearchBox:GetText()))
    local dropped = Open(false)
    Add(dropped == LE_LOOT_FILTER_ALL and 'PASS' or 'FAIL', ('Remember search off: filter %s'):format(tostring(dropped)))
    Add(KrowiEVU_Filters.LastFilter ~= search and 'PASS' or 'FAIL', 'last filter saved: ' .. tostring(KrowiEVU_Filters.LastFilter))
end

-- A profile that differs in the minimap icon and the options button, through the handler AceDB calls. No profile is made or
-- switched: the two settings are turned over and put back within the check
local function CheckProfileChange()
    local profile = addon.Options.db.profile
    local minimapButton = LibStub('LibDBIcon-1.0'):GetMinimapButton(addonName .. 'LDB')
    local icon, button = profile.ShowMinimapIcon, profile.ShowOptionsButton
    local function Apply(showIcon, showButton, what)
        profile.ShowMinimapIcon, profile.ShowOptionsButton = showIcon, showButton
        local ok, err = pcall(addon.Options.RefreshProfile)
        local iconShown, buttonShown = minimapButton and minimapButton:IsShown(), KrowiEVU_OptionsButton:IsShown()
        local right = ok and iconShown == showIcon and buttonShown == showButton
        Add(right and 'PASS' or 'FAIL', ('profile change, %s: minimap icon %s, options button %s%s'):format(what, tostring(iconShown), tostring(buttonShown), ok and '' or ', ' .. tostring(err)))
    end
    Apply(not icon, not button, 'both turned over')
    Apply(icon, button, 'both back')
end

-- [[ Steps ]] --
steps = {
    {
        -- Before the test changes anything: the vendor's first draw when /kevutest was typed before opening it
        Name = 'opened',
        Text = 'the window as it opened',
        Run = function()
            Note(run.OnOpen and 'started as the vendor opened: this is the first draw' or 'started at an open vendor: not its first draw')
            local spot = windowMover.GetPosition()
            if spot then -- A moved or remembered spot: the window opened there (#138)
                local x, y = windowMover.Clamp(spot.X, spot.Y)
                CheckWindowAt(x, y, 'at its moved spot')
            end
            -- Every item's data, for the tooltip reads of the known step: an item a Hide collected option hides is never drawn
            for index = 1, GetMerchantNumItems() do
                local itemId = GetMerchantItemID(index)
                if itemId and not C_Item.IsItemDataCachedByID(itemId) then
                    C_Item.RequestLoadItemDataByID(itemId)
                end
            end
        end,
    },
    {
        Name = 'all',
        Text = 'filter All, page 1',
        Run = function()
            KrowiEVU_FilterButton:SetFilter(LE_LOOT_FILTER_ALL)
        end,
        Check = function()
            CheckMerchantTab()
            CheckTutorialArrow()
            CheckBulkPurchase()
            CheckBulkPurchaseCurrency()
            CheckRepairButtons()
        end,
    },
    {
        Name = 'page-2',
        Text = 'filter All, page 2',
        Run = function()
            if not (KrowiEVU_MerchantNextPageButton:IsShown() and KrowiEVU_MerchantNextPageButton:IsEnabled()) then
                return 'the list fits on one page'
            end
            KrowiEVU_MerchantNextPageButton:Click()
        end,
    },
    {
        Name = 'filter',
        Run = function()
            local filter, name, count = PickFilter()
            if not filter then
                return 'no custom filter leaves out part of this vendor'
            end
            current.Name = 'filter-' .. name:lower()
            current.Text = ('filter %s (%d items)'):format(name:lower(), count)
            KrowiEVU_FilterButton:SetFilter(filter)
        end,
    },
    {
        Name = 'search',
        Run = function()
            local word = PickSearchWord()
            if not word then
                return 'no item names loaded'
            end
            current.Name = 'search'
            current.Text = 'search "' .. word .. '"'
            KrowiEVU_SearchBox:SetText(word)
            KrowiEVU_FilterButton:SetFilter(_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_SEARCH'])
        end,
        Check = function()
            CheckSearch()
            CheckTypedGrid()
        end,
    },
    {
        Name = 'remember-search',
        Text = 'Remember search without Remember filter, and a profile change',
        Run = function()
            local word = PickSearchWord()
            if not word then
                return 'no item names loaded'
            end
            KrowiEVU_SearchBox:SetText(word)
            KrowiEVU_FilterButton:SetFilter(_G[addon.Metadata.Prefix .. '_LE_LOOT_FILTER_SEARCH'])
            CheckRememberSearch(word)
            CheckProfileChange()
            KrowiEVU_FilterButton:SetFilter(LE_LOOT_FILTER_ALL)
        end,
    },
    {
        -- A larger grid from the last page: new slots that the plugins have to skin, and a page to move back
        Name = 'grid',
        Run = function()
            KrowiEVU_FilterButton:SetFilter(LE_LOOT_FILTER_ALL)
            container:Update()
            local _, _, _, numPages = GetGrid()
            paging:SetPage(numPages)
            local profile = addon.Options.db.profile
            profile.NumRows, profile.NumColumns = saved.Rows + 1, saved.Columns + 1
            ApplyGrid()
            current.Name = ('grid-%dx%d'):format(profile.NumRows, profile.NumColumns)
            current.Text = ('filter All, %dx%d grid, from page %d'):format(profile.NumRows, profile.NumColumns, numPages)
        end,
    },
    {
        Name = 'grid-back',
        Run = function()
            RestoreGrid()
            current.Text = ('filter All, %dx%d grid again'):format(saved.Rows, saved.Columns)
        end,
    },
    {
        Name = 'gear',
        Text = 'filter All, Gear: only usable items, no sub-optimal armor, Uncommon or better',
        Run = function()
            local gear = filters.db.profile.Gear
            gear.UsableOnly, gear.HideSubOptimalArmor, gear.MinQuality = true, true, 2
            KrowiEVU_FilterButton:SetFilter(LE_LOOT_FILTER_ALL)
        end,
        Check = function()
            CheckMerchantTab()
            CheckGear()
        end,
    },
    {
        -- A range from the vendor's own weapon and armor levels: above the lowest, and below the highest when there are three or more;
        -- at a vendor whose gear has one level, a minimum just above it, so every piece goes (#107)
        Name = 'gear-item-level',
        Text = 'filter All, Gear: an item level range from the vendor\'s own levels',
        Run = function()
            RestoreOptions()
            if not filters.ItemLevelShown then
                return 'the item level range is not shown on this client'
            end
            local seen, levels = {}, {}
            for index = 1, GetMerchantNumItems() do
                local _, _, _, _, _, classId = C_Item.GetItemInfoInstant(GetMerchantItemID(index) or 0)
                local itemLevel = (classId == Enum.ItemClass.Armor or classId == Enum.ItemClass.Weapon) and filters.GetMerchantItemLevel(index)
                if itemLevel and not seen[itemLevel] then
                    seen[itemLevel] = true
                    tinsert(levels, itemLevel)
                end
            end
            table.sort(levels)
            if #levels == 0 then
                return 'this vendor sells no weapons or armor with an item level'
            end
            local gear = filters.db.profile.Gear
            gear.MinItemLevel = levels[2] or levels[1] + 1
            gear.MaxItemLevel = #levels >= 3 and levels[#levels - 1] or 0
            current.Text = ('filter All, Gear: item level %d to %s (vendor levels %s)'):format(gear.MinItemLevel, gear.MaxItemLevel > 0 and gear.MaxItemLevel or 'any', table.concat(levels, ', '))
            KrowiEVU_FilterButton:SetFilter(LE_LOOT_FILTER_ALL)
        end,
        Check = function()
            CheckMerchantTab()
            CheckGear()
        end,
    },
    {
        Name = 'banner-options',
        Text = 'filter All, Gold total off, Hide currencies you have none of on',
        Run = function()
            RestoreOptions()
            local tokenBanner = addon.Options.db.profile.TokenBanner
            tokenBanner.GoldTotal, tokenBanner.HideNone = false, true
            KrowiEVU_FilterButton:SetFilter(LE_LOOT_FILTER_ALL)
        end,
    },
    SortStep('Name', false),
    SortStep('GoldPrice', false),
    SortStep('GoldPrice', true),
    SortStep('TokenPrice', false),
    SortStep('Quality', false),
    {
        Name = 'illusions',
        Text = 'filter All, Hide collected: Illusions on',
        Run = function()
            if not addon.Util.IsModern then
                return 'the Illusions filter is Retail and Forever only'
            end
            local found
            for index = 1, GetMerchantNumItems() do
                local itemId = GetMerchantItemID(index)
                if itemId and filters.IsIllusion(itemId) then
                    found = true
                    break
                end
            end
            if not found then
                return 'this vendor sells no consumables of type Other, where the Illusions filter looks'
            end
            RestoreOptions()
            filters.db.profile.HideCollected.Illusions = true
            KrowiEVU_FilterButton:SetFilter(LE_LOOT_FILTER_ALL)
        end,
        Check = function()
            CheckMerchantTab()
            CheckIllusions()
        end,
    },
    {
        -- Recipes my other characters know is off here, so a recipe is hidden only for this character's Already known (#62)
        Name = 'known',
        Text = 'filter All, Hide collected: Recipes and Other on',
        Run = function()
            RestoreOptions()
            local hideCollected = filters.db.profile.HideCollected
            hideCollected.Recipes, hideCollected.RecipesOtherCharacters, hideCollected.Other = true, false, true
            KrowiEVU_FilterButton:SetFilter(LE_LOOT_FILTER_ALL)
        end,
        Check = function()
            CheckMerchantTab()
            CheckKnown()
        end,
    },
    {
        -- Every Hide collected option off, so collected items stay in the list to be marked (highlight-known)
        Name = 'mark-collected',
        Text = 'filter All, Hide collected all off, Mark collected items on (Color)',
        Run = function()
            RestoreOptions()
            local hideCollected = filters.db.profile.HideCollected
            for key in next, hideCollected do
                hideCollected[key] = false
            end
            local markCollected = filters.db.profile.MarkCollected
            markCollected.Enabled, markCollected.Look = true, 'Color'
            KrowiEVU_FilterButton:SetFilter(LE_LOOT_FILTER_ALL)
        end,
        Check = function()
            CheckMerchantTab()
            CheckMarkCollected()
        end,
    },
    {
        Name = 'gear-highlight',
        Text = 'the gear\'s first-time highlight, as a fresh install shows it',
        Run = function()
            if not KrowiEVU_OptionsButton:IsVisible() then
                return 'the options button is hidden (Show options button off)'
            end
            addon.Options.db.profile.HighlightOptionsButton = true
            KrowiEVU_OptionsButton:UpdateHighlight()
        end,
        Check = CheckHighlight,
    },
    OptionsStep('overview'),
    OptionsStep('grid'),
    OptionsStep('window'),
    OptionsStep('filter'),
    OptionsStep('collected'),
    OptionsStep('bulk'),
    OptionsStep('tokens'),
    OptionsStep('buttons'),
    OptionsStep('profiles'),
    OptionsStep('plugins'),
    OptionsStep('credits'),
    {
        -- A change in the options window reaches the vendor behind it, and one from the gear menu reaches the window
        Name = 'options-change',
        Text = 'rows changed in the options window, then as the gear menu does',
        Run = function()
            addon.Options:Open('grid')
            GetOptionRow('grid', 'NumRows'):Set(saved.Rows == 3 and 4 or 3)
        end,
        Check = function()
            local rows = saved.Rows == 3 and 4 or 3
            local profile, option = addon.Options.db.profile, GetOptionRow('grid', 'NumRows')
            Add(profile.NumRows == rows and option:Get() == rows and 'PASS' or 'FAIL', ('rows %s in the settings, %s in the window'):format(profile.NumRows, option:Get()))
            CheckMerchantTab()
            RestoreGrid()
            Add(option:Get() == saved.Rows and 'PASS' or 'FAIL', 'the window follows the grid put back: ' .. option:Get())
            CloseOptions()
            Add(not optionsWindow.Tab:IsShown() and MerchantFrame:IsShown() and 'PASS' or 'FAIL', 'closing the options window leaves the vendor open')
        end,
    },
    {
        -- What a drag stores, 100 px right and down of where the window is (#138)
        Name = 'window-move',
        Text = 'the window moved 100 px right and down',
        Run = function()
            local left, top = GetTopLeft()
            windowSpot = { left + 100, top - 100 }
            windowMover.SetPosition(windowSpot[1], windowSpot[2])
            windowMover.Apply()
        end,
        Check = function()
            CheckWindowAt(windowSpot[1], windowSpot[2], 'moved')
            CheckWindowEnvironment()
            local point = windowMover.GetBlizzardPoint()
            Note('Blizzard\'s point: ' .. (point and ('%s %s %.1f, %.1f'):format(point[1], point[3], point[4], point[5]) or 'none recorded'))
        end,
    },
    {
        -- The panel manager re-places the window at Blizzard's point; the post-hook on UpdateUIPanelPositions then runs Apply.
        -- The test cannot run the panel manager (from addon code that would lay out every panel tainted), so it sets the point.
        Name = 'window-reapply',
        Text = 'the window put back after Blizzard placed it again',
        Run = function()
            local point = windowMover.GetBlizzardPoint()
            if not point then
                return 'no point from Blizzard recorded this session'
            end
            if InCombatLockdown() and MerchantFrame:IsProtected() then
                return 'the window is protected in combat'
            end
            MerchantFrame:ClearAllPoints()
            MerchantFrame:SetPoint(unpack(point))
            windowMover.Apply()
        end,
        Check = function()
            CheckWindowAt(windowSpot[1], windowSpot[2], 'after a layout')
        end,
    },
    {
        Name = 'window-drag',
        Text = 'the window dragged by its background (the kit moves the mouse 150 px)',
        Wait = 'drag',
        Run = function()
            local otherMover = windowMover.GetOtherMover()
            if otherMover then
                return otherMover .. ' drags the window here; this addon\'s own drag is not used'
            end
            -- A press without a move first: the window stays and nothing new is stored
            local before, beforeLeft, beforeTop = windowMover.GetPosition(), GetTopLeft()
            windowMover.OnMouseDown(MerchantFrame, 'LeftButton')
            windowMover.OnMouseUp(MerchantFrame, 'LeftButton')
            local afterLeft, afterTop = GetTopLeft()
            local still = IsNear(beforeLeft, afterLeft) and IsNear(beforeTop, afterTop) and windowMover.GetPosition() == before
            Add(still and 'PASS' or 'FAIL', 'a click on the background ' .. (still and 'leaves the window and its spot alone' or 'moved the window or stored a spot'))
            -- The drag: a target 150 px beside the cursor, the way back if that leaves the screen
            local scale = UIParent:GetEffectiveScale()
            local cursorX, cursorY = GetCursorPosition()
            cursorX, cursorY = cursorX / scale, cursorY / scale
            local dx = cursorX + 150 < UIParent:GetWidth() - 20 and 150 or -150
            local target = GetDragTarget()
            target:ClearAllPoints()
            target:SetPoint('CENTER', UIParent, 'BOTTOMLEFT', cursorX + dx, cursorY)
            target:Show()
            dragStart = { Left = afterLeft, Top = afterTop, X = cursorX, Y = cursorY }
            windowMover.OnMouseDown(MerchantFrame, 'LeftButton')
            if not windowMover.IsMoving() then
                target:Hide()
                return 'the window did not start moving (Make Window Movable off, or the window is not movable)'
            end
        end,
        Check = function()
            local scale = UIParent:GetEffectiveScale()
            local cursorX, cursorY = GetCursorPosition()
            cursorX, cursorY = cursorX / scale, cursorY / scale
            local left, top = GetTopLeft()
            local ratio = UIParent:GetEffectiveScale() / MerchantFrame:GetEffectiveScale()
            local movedX, movedY = (left - dragStart.Left) / ratio, (top - dragStart.Top) / ratio
            local cursorDx, cursorDy = cursorX - dragStart.X, cursorY - dragStart.Y
            local followed = math.abs(movedX - cursorDx) < 3 and math.abs(movedY - cursorDy) < 3 and math.abs(cursorDx) > 50
            Add(followed and 'PASS' or 'FAIL', ('window moved %.1f, %.1f with the cursor\'s %.1f, %.1f'):format(movedX, movedY, cursorDx, cursorDy))
            windowSpot = { left, top } -- The currency step checks the window stays here when the character window opens
            local spot = windowMover.GetPosition()
            if spot then
                local x, y = windowMover.Clamp(spot.X, spot.Y)
                Add(IsNear(x, left) and IsNear(y, top) and 'PASS' or 'FAIL', ('dragged spot stored at %.1f, %.1f, window at %.1f, %.1f'):format(x, y, left, top))
            else
                Add('FAIL', 'dragged spot not stored')
            end
            local point, relativeTo, relativePoint = MerchantFrame:GetPoint(1)
            Add(point == 'TOPLEFT' and relativeTo == UIParent and relativePoint == 'TOPLEFT' and 'PASS' or 'FAIL', ('window anchored %s to UIParent %s after the drag'):format(tostring(point), tostring(relativePoint)))
        end,
    },
    GripStep('grip-grow', 'resize grip: one column and one row more', function()
        local profile = addon.Options.db.profile
        return profile.NumColumns + 1, profile.NumRows + 1
    end),
    GripStep('grip-shrink', 'resize grip: back to the grid as it was', function()
        return saved.Columns, saved.Rows
    end),
    GripStep('grip-max', 'resize grip: as large as fits on the screen', function()
        return 99, 99
    end, true),
    GripStep('grip-back', 'resize grip: back to the grid as it was', function()
        return saved.Columns, saved.Rows
    end),
    {
        Name = 'currency',
        Text = 'click a currency in the token banner',
        Wait = 'currency',
        Run = function()
            local i, found = 1, false
            while _G['KrowiEVU_TokenBannerToken' .. i] do
                local token = _G['KrowiEVU_TokenBannerToken' .. i]
                found = found or (token:IsShown() and token.IsCurrency) or false
                i = i + 1
            end
            if not found then
                return 'the token banner shows no currency at this vendor'
            end
            characterShownBefore = CharacterFrame:IsShown()
        end,
        Check = function()
            CheckCurrencyClick()
            -- The character window opened through Blizzard's panel manager, which placed the vendor window again: the
            -- post-hook on UpdateUIPanelPositions put it back at its moved spot (#138)
            if CharacterFrame:IsShown() and not characterShownBefore and windowSpot then
                CheckWindowAt(windowSpot[1], windowSpot[2], 'kept after the character window opened beside it')
            end
        end,
    },
    {
        Name = 'window-clamp',
        Text = 'a spot far off the screen',
        Run = function()
            windowMover.SetPosition(-5000, 5000)
            windowMover.Apply()
        end,
        Check = CheckWindowOnScreen,
    },
    {
        Name = 'window-reset',
        Text = 'Reset Position',
        Run = function()
            windowMover.Reset()
        end,
        Check = function()
            local point = windowMover.GetBlizzardPoint()
            if point then
                local p, relativeTo, relativePoint, x, y = MerchantFrame:GetPoint(1)
                local back = p == point[1] and relativeTo == point[2] and relativePoint == point[3] and IsNear(x, point[4]) and IsNear(y, point[5])
                Add(back and 'PASS' or 'FAIL', ('window at Blizzard\'s point again: %s %s %.1f, %.1f'):format(tostring(p), tostring(relativePoint), x or -1, y or -1))
            end
            local stored = windowMover.GetPosition() or addon.Options.db.profile.Window.Position
            Add(not stored and 'PASS' or 'FAIL', 'moved spot ' .. (stored and 'still stored' or 'forgotten'))
        end,
    },
    {
        Name = 'repair',
        Text = 'hover over the repair-all button (the hammer)',
        Wait = 'repair',
        Run = function()
            if not MerchantRepairAllButton:IsShown() then
                return 'this vendor does not repair'
            end
        end,
        Check = CheckRepairTooltip,
    },
    {
        Name = 'tooltip',
        Text = 'hover over an item and keep the mouse still',
        Wait = 'hover',
        Check = CheckTooltip,
    },
    {
        Name = 'buyback',
        Text = 'click the Buyback tab',
        Wait = 'buyback',
        Check = CheckBuyback,
    },
    {
        Name = 'merchant',
        Text = 'click the Merchant tab',
        Wait = 'merchant',
    },
}

-- [[ Runner ]] --
local RunStep, Stop

-- C_Timer.After for the current run only
local function After(seconds, func)
    local token = runToken
    C_Timer.After(seconds, function()
        if running and token == runToken then
            func()
        end
    end)
end

local function NextStep()
    RunStep(current.Step + 1)
end

local function Capture()
    if not running then
        return
    end
    local step = steps[current.Step]
    local ok, err = pcall(step.Check or CheckMerchantTab)
    if not ok then
        Add('FAIL', 'test error: ' .. tostring(err))
    end
    current.Time = date('%H:%M:%S')
    Screenshot()
    After(AFTER_SHOT, NextStep)
end

-- [[ Kit input ]] --
-- While Krowi_ClaudeKit's marker addon is loaded (KrowiGameInput, dev only; the kit's docs/work/2026-11-05-kit-test-runs
-- and 2026-11-07-marker-click), a step that needs the mouse asks it for the click or hover once, and the kit decides
-- under its own guard; the step's own hook still decides whether it happened, so a click by hand counts too. Without
-- the marker a person does it, as before. The request is cleared as soon as the step is over, so a -WaitForDone started
-- again never clicks twice (docs/work/2026-11-27-kevutest-input)
local function ClearInput()
    if KrowiGameInput then
        KrowiGameInput.Clear()
    end
end

local function FirstCurrencyToken()
    local i = 1
    while _G['KrowiEVU_TokenBannerToken' .. i] do
        local token = _G['KrowiEVU_TokenBannerToken' .. i]
        if token:IsVisible() and token.IsCurrency then
            return token
        end
        i = i + 1
    end
end

local function FirstItemButton()
    local i = 1
    while GetItemSlot(i) do
        local button = GetItemSlot(i).ItemButton
        if button:IsVisible() and button.link then
            return button
        end
        i = i + 1
    end
end

-- Per mouse step: ask the kit, true when it was asked
local ASK_KIT = {
    currency = function(kit)
        local token = FirstCurrencyToken()
        return token and kit.ClickAt and kit.ClickAt(token) or false
    end,
    repair = function(kit)
        return kit.HoverAt and kit.HoverAt(MerchantRepairAllButton) or false
    end,
    hover = function(kit)
        local button = FirstItemButton()
        return button and kit.HoverAt and kit.HoverAt(button) or false
    end,
    buyback = function(kit)
        return kit.ClickAt and kit.ClickAt(MerchantFrameTab2) or false
    end,
    merchant = function(kit)
        return kit.ClickAt and kit.ClickAt(MerchantFrameTab1) or false
    end,
    drag = function(kit)
        return dragTarget and dragTarget:IsShown() and kit.HoverAt and kit.HoverAt(dragTarget) or false
    end,
}
local askedKit, askError

-- A run that will not start tells the kit it is over, so its -WaitForDone does not wait out its timeout
local function GiveUp(message)
    print(prefix .. message)
    if KrowiGameInput then
        KrowiGameInput.Done()
    end
end

local function Continue(delay)
    waitingFor = nil
    ClearInput()
    if waitTimer then
        waitTimer:Cancel()
        waitTimer = nil
    end
    After(delay or MOUSE_SETTLE, Capture)
end

-- The kit's mouse reached the drag target: the mouse-up the window's own hook would get (the target is shown only while
-- the drag step waits)
function OnDragTargetEnter()
    if waitingFor ~= 'drag' then
        return
    end
    windowMover.OnMouseUp(MerchantFrame, 'LeftButton')
    dragTarget:Hide()
    Continue()
end

local function Wait(what)
    if what == 'merchant' and MerchantFrame.selectedTab == 1 then
        Note('already on the Merchant tab')
        After(SETTLE, Capture)
        return
    end
    waitingFor = what
    askedKit, askError = nil, nil
    if KrowiGameInput and ASK_KIT[what] then
        local ok, asked = pcall(ASK_KIT[what], KrowiGameInput)
        askedKit = ok and asked or false
        askError = not ok and tostring(asked) or nil
    end
    waitTimer = C_Timer.NewTimer(MOUSE_WAIT, function()
        waitTimer = nil
        waitingFor = nil
        ClearInput()
        local why = not KrowiGameInput and 'nobody did it (the kit\'s marker addon is not loaded)'
            or askedKit and 'the kit was asked, and it did not happen'
            or askError and ('nobody did it (asking the kit failed: ' .. askError .. ')')
            or 'nobody did it (the kit could not be asked: no place on the screen, or an older marker)'
        Add('SKIP', ('not done within %d s: %s'):format(MOUSE_WAIT, why))
        NextStep()
    end)
end

-- The screenshot waits until the mouse has rested on one item: on its way there it enters other slots first
local function OnItemButtonEnter(self)
    if waitingFor ~= 'hover' or not self.link then
        return
    end
    if restTimer then
        restTimer:Cancel()
    end
    restTimer = C_Timer.NewTimer(MOUSE_SETTLE, function()
        restTimer = nil
        if waitingFor == 'hover' then
            Continue(0)
        end
    end)
end

local function HookItemSlots()
    local i = 1
    while GetItemSlot(i) do
        local button = GetItemSlot(i).ItemButton
        if not hookedButtons[button] then
            hookedButtons[button] = true
            button:HookScript('OnEnter', OnItemButtonEnter)
        end
        i = i + 1
    end
end

-- After Blizzard's OnEnter and the addon's tooltip hook (Gui/MerchantFrame.lua), which run first
local repairHooked
local function HookRepair()
    if repairHooked then
        return
    end
    repairHooked = true
    MerchantRepairAllButton:HookScript('OnEnter', function()
        if waitingFor == 'repair' then
            Continue()
        end
    end)
end

-- After the token's own click, which opens the character window
local function OnTokenClick(self)
    if waitingFor == 'currency' and self.IsCurrency then
        Continue()
    end
end

local function HookTokens()
    local i = 1
    while _G['KrowiEVU_TokenBannerToken' .. i] do
        local token = _G['KrowiEVU_TokenBannerToken' .. i]
        if not hookedTokens[token] then
            hookedTokens[token] = true
            token:HookScript('OnClick', OnTokenClick)
        end
        i = i + 1
    end
end

local blizzardHooked
local function HookBlizzard()
    if blizzardHooked then
        return
    end
    blizzardHooked = true
    hooksecurefunc('MerchantFrame_UpdateBuybackInfo', function()
        if waitingFor == 'buyback' then
            Continue()
        end
    end)
    hooksecurefunc('MerchantFrame_UpdateMerchantInfo', function()
        if waitingFor == 'merchant' and MerchantFrame.selectedTab == 1 then
            Continue()
        end
    end)
end

local function SetBanner(text)
    banner.Text:SetText(('Extended Vendor UI test %d/%d: %s'):format(current.Step, #steps, text))
end

RunStep = function(n)
    if not running then
        return
    end
    local step = steps[n]
    if not step then
        Stop()
        return
    end
    current = { Step = n, Name = step.Name, Lines = {} }
    tinsert(run.Steps, current)
    local ok, skip = true, nil
    if step.Run then
        ok, skip = pcall(step.Run)
    end
    if not ok then
        Add('FAIL', 'test error: ' .. tostring(skip))
        skip = 'the step failed'
    end
    current.Text = current.Text or step.Text
    SetBanner(skip and ('skipped, ' .. skip) or current.Text or current.Name)
    if skip then
        if ok then
            Add('SKIP', skip)
        end
        After(0, NextStep)
    elseif step.Wait then
        if step.Wait == 'hover' then
            HookItemSlots()
        elseif step.Wait == 'currency' then
            HookTokens()
        elseif step.Wait == 'repair' then
            HookRepair()
        end
        Wait(step.Wait)
    else
        After(SETTLE, Capture)
    end
end

local function GetBanner()
    if banner then
        return banner
    end
    banner = CreateFrame('Frame', nil, UIParent)
    banner:SetFrameStrata('DIALOG')
    banner:SetSize(520, 26)
    banner:SetPoint('BOTTOM', MerchantFrame, 'TOP', 0, 6)
    local background = banner:CreateTexture(nil, 'BACKGROUND')
    background:SetAllPoints()
    background:SetColorTexture(0, 0, 0, 0.85)
    banner.Text = banner:CreateFontString(nil, 'OVERLAY', 'GameFontHighlight')
    banner.Text:SetPoint('CENTER')
    banner:SetScript('OnEvent', function(_, event)
        if event == 'MERCHANT_SHOW' then
            banner:UnregisterEvent('MERCHANT_SHOW')
            armed = nil
            startPending = true -- /kevutest still cancels until the start
            C_Timer.After(SETTLE, function() -- After the window's first draw
                if startPending then
                    startPending = nil
                    tests.Start(true)
                end
            end)
        elseif event == 'MERCHANT_CLOSED' then
            Stop('the vendor window closed')
        elseif event == 'PLAYER_REGEN_DISABLED' then
            Stop('combat started')
        elseif event == 'SCREENSHOT_SUCCEEDED' then
            current.Screenshot = true
        elseif event == 'SCREENSHOT_FAILED' then
            current.Screenshot = false
        end
    end)
    banner:Hide()
    return banner
end

Stop = function(reason)
    if not running then
        return
    end
    running = false
    waitingFor = nil
    ClearInput()
    if waitTimer then
        waitTimer:Cancel()
        waitTimer = nil
    end
    if restTimer then
        restTimer:Cancel()
        restTimer = nil
    end
    banner:UnregisterAllEvents()
    banner:Hide()
    run.Stopped = reason
    local ok, err = pcall(Restore)
    if not ok then
        run.RestoreError = tostring(err)
        print(prefix .. '|cFFFF0000could not put the settings back:|r ' .. tostring(err))
    end
    current = { Step = #run.Steps + 1, Name = 'client', Text = 'Krowi_Util client flags', Lines = {} }
    tinsert(run.Steps, current)
    ok, err = pcall(CheckClientFlags)
    if not ok then
        Add('FAIL', 'test error: ' .. tostring(err))
    end
    current = { Step = #run.Steps + 1, Name = 'errors', Text = 'Lua errors this session', Lines = {} }
    tinsert(run.Steps, current)
    ok, err = pcall(CheckErrors)
    if not ok then
        Add('FAIL', 'test error: ' .. tostring(err))
    end
    run.Passed, run.Failed, run.Skipped = counts.PASS, counts.FAIL, counts.SKIP

    for _, step in ipairs(run.Steps) do
        for _, line in ipairs(step.Lines) do
            if line:find('^FAIL') then
                print(prefix .. '|cFFFF0000' .. step.Name .. ': ' .. line .. '|r')
            end
        end
    end
    print(prefix .. ('%s%d passed, %d failed, %d skipped. /reload to save the results.'):format(reason and (reason .. '; ') or '', counts.PASS, counts.FAIL, counts.SKIP))
    -- However the run ended: the kit's -WaitForDone returns, and Run-GameTests.ps1 types /reload
    if KrowiGameInput then
        KrowiGameInput.Done()
    end
end

-- onOpen: started by the vendor window opening, so the first step sees its first draw
function tests.Start(onOpen)
    if running then
        return
    end
    ClearInput() -- A done left by an earlier run never counts for this one, also while it waits for a vendor
    if InCombatLockdown() then
        GiveUp('not in combat')
        return
    end
    if not MerchantFrame:IsShown() then
        armed = true
        GetBanner():RegisterEvent('MERCHANT_SHOW')
        print(prefix .. 'starts when you open a vendor; /kevutest again cancels')
        return
    end
    if MerchantFrame.selectedTab ~= 1 then
        GiveUp('switch to the Merchant tab, then /kevutest again')
        return
    end
    if GetMerchantNumItems() == 0 then
        GiveUp('this vendor sells nothing')
        return
    end

    HookBlizzard()
    skins = GetSkinStates()
    counts = { PASS = 0, FAIL = 0, SKIP = 0 }
    local profile = addon.Options.db.profile
    saved = {
        Filter = filters:GetFilter(),
        Search = KrowiEVU_SearchBox:GetText(),
        LastFilter = KrowiEVU_Filters.LastFilter,
        Rows = profile.NumRows,
        Columns = profile.NumColumns,
        Gear = CopyTable(filters.db.profile.Gear),
        GoldTotal = profile.TokenBanner.GoldTotal,
        HideNone = profile.TokenBanner.HideNone,
        HideCollected = CopyTable(filters.db.profile.HideCollected),
        MarkCollected = CopyTable(filters.db.profile.MarkCollected), -- Enabled may be nil: it then follows Already Known
        Sort = CopyTable(filters.db.profile.Sort),
        HighlightOptionsButton = profile.HighlightOptionsButton,
        Window = windowMover.GetState(),
    }

    run = { Time = date('%Y-%m-%d %H:%M:%S'), Steps = {}, OnOpen = onOpen }
    RecordEnvironment()
    -- Kept as a history: Krowi runs several in a row (one per skin addon, a reload between each) before they are read
    KrowiEVU_Debug = KrowiEVU_Debug or {}
    KrowiEVU_Debug.Tests = KrowiEVU_Debug.Tests or {}
    local runs = KrowiEVU_Debug.Tests.Runs or { KrowiEVU_Debug.Tests.LastRun } -- LastRun: the one run kept before Runs
    KrowiEVU_Debug.Tests.LastRun = nil
    KrowiEVU_Debug.Tests.Runs = runs
    tinsert(runs, run)
    while #runs > KEEP_RUNS do
        tremove(runs, 1)
    end

    GetBanner():Show()
    banner:RegisterEvent('MERCHANT_CLOSED')
    banner:RegisterEvent('PLAYER_REGEN_DISABLED')
    banner:RegisterEvent('SCREENSHOT_SUCCEEDED')
    banner:RegisterEvent('SCREENSHOT_FAILED')
    running = true
    runToken = runToken + 1
    local mouseSteps = 0
    for _, step in ipairs(steps) do
        if step.Wait then
            mouseSteps = mouseSteps + 1
        end
    end
    local seconds = math.ceil((#steps - mouseSteps) * (SETTLE + AFTER_SHOT) / 5) * 5
    print(prefix .. ('%d steps, about %d s, then %d that need the mouse; /kevutest again stops it'):format(#steps, seconds, mouseSteps))
    RunStep(1)
end

SLASH_KEVUTEST1 = '/kevutest'
SlashCmdList.KEVUTEST = function()
    if running then
        Stop('stopped with /kevutest')
    elseif armed or startPending then
        armed, startPending = nil, nil
        banner:UnregisterEvent('MERCHANT_SHOW')
        GiveUp('cancelled')
    else
        tests.Start()
    end
end