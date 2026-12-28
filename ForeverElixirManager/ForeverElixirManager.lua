-- Copyright (c) 2026 Martin Gammelgård Rasmussen. MIT; see packaged LICENSE.
-- Forever API evidence and buff-name assumptions: docs/ELIXIR_RANKS.md.
local PREFIX = "|cff8bcaff[ElixirManager]|r "
local elixirs = {
    -- Group IDs preserve existing toggles. Ranks and direct auras are from Forever build 71619.
    { id = 2458, name = "Fortitude", effect = "health", ranks = {
        { id = 250335, name = "Elixir of Greater Fortitude", strength = 400, auraID = 1250931 },
        { id = 250334, name = "Elixir of Fortitude", strength = 200, auraID = 1250928 },
        { id = 3825, name = "Elixir of Lesser Fortitude", strength = 120, auraID = 3593 },
        { id = 2458, name = "Elixir of Minor Fortitude", strength = 27, auraID = 2378 },
    } },
    { id = 250330, name = "Cleric's", effect = "healing", ranks = {
        { id = 250333, name = "Greater Cleric's Elixir", strength = 40, auraID = 1250926 },
        { id = 250332, name = "Cleric's Elixir", strength = 30, auraID = 1250925 },
        { id = 250331, name = "Lesser Cleric's Elixir", strength = 20, auraID = 1250924 },
        { id = 250330, name = "Minor Cleric's Elixir", strength = 10, auraID = 1250922 },
    } },
    { id = 250339, name = "Mageblood", effect = "manaRegen", ranks = {
        { id = 250341, name = "Greater Mageblood Elixir", strength = 20, auraID = 1250948 },
        { id = 20007, name = "Mageblood Elixir", strength = 12, auraID = 24363 },
        { id = 250340, name = "Lesser Mageblood Elixir", strength = 6, auraID = 1250944 },
        { id = 250339, name = "Minor Mageblood Elixir", strength = 3, auraID = 1250942 },
    } },
    { id = 250344, name = "Spirit", effect = "spirit", ranks = {
        { id = 250347, name = "Elixir of Greater Spirit", strength = 18, auraID = 1250979 },
        { id = 250346, name = "Elixir of Spirit", strength = 10, auraID = 1250978 },
        { id = 250345, name = "Elixir of Lesser Spirit", strength = 6, auraID = 1250976 },
        { id = 250344, name = "Elixir of Minor Spirit", strength = 3, auraID = 1250974 },
    } },
    { id = 3383, name = "Intellect", effect = "intellect", ranks = {
        { id = 9179, name = "Elixir of Greater Intellect", strength = 25, auraID = 11396 },
        { id = 250354, name = "Elixir of Intellect", strength = 10, auraID = 1250989 },
        { id = 250353, name = "Elixir of Lesser Intellect", strength = 6, auraID = 1250988 },
        { id = 3383, name = "Elixir of Wisdom", strength = 3, auraID = 3166 },
    } },
    { id = 3389, name = "Defense", effect = "armor", ranks = {
        { id = 13445, name = "Elixir of Greater Defense", strength = 450, auraID = 11348 },
        { id = 8951, name = "Elixir of Defense", strength = 250, auraID = 11349 },
        { id = 3389, name = "Elixir of Lesser Defense", strength = 150, auraID = 3220 },
        { id = 5997, name = "Elixir of Minor Defense", strength = 50, auraID = 673 },
    } },
    { id = "otherElixirs", name = "Other elixirs", ranks = {} },
    { id = "scrolls", name = "Scrolls", ranks = {} },
}
-- Direct aura IDs and effect amounts from the Forever 71619 item export.
-- These entries still go through bag discovery and keep their category toggles.
local additionalEffects = {
    -- Scrolls
    [954] = { group = "scrolls", auraID = 8118, effects = { strength = 5 } },
    [2289] = { group = "scrolls", auraID = 8119, effects = { strength = 9 } },
    [4426] = { group = "scrolls", auraID = 8120, effects = { strength = 13 } },
    [10310] = { group = "scrolls", auraID = 12179, effects = { strength = 17 } },
    [3012] = { group = "scrolls", auraID = 8115, effects = { agility = 5 } },
    [1477] = { group = "scrolls", auraID = 8116, effects = { agility = 9 } },
    [4425] = { group = "scrolls", auraID = 8117, effects = { agility = 13 } },
    [10309] = { group = "scrolls", auraID = 12174, effects = { agility = 17 } },
    [1180] = { group = "scrolls", auraID = 8099, effects = { stamina = 4 } },
    [1711] = { group = "scrolls", auraID = 8100, effects = { stamina = 8 } },
    [4422] = { group = "scrolls", auraID = 8101, effects = { stamina = 12 } },
    [10307] = { group = "scrolls", auraID = 12178, effects = { stamina = 16 } },
    [955] = { group = "scrolls", auraID = 8096, effects = { intellect = 4 } },
    [2290] = { group = "scrolls", auraID = 8097, effects = { intellect = 8 } },
    [4419] = { group = "scrolls", auraID = 8098, effects = { intellect = 12 } },
    [10308] = { group = "scrolls", auraID = 12176, effects = { intellect = 16 } },
    [1181] = { group = "scrolls", auraID = 8112, effects = { spirit = 3 } },
    [1712] = { group = "scrolls", auraID = 8113, effects = { spirit = 7 } },
    [4424] = { group = "scrolls", auraID = 8114, effects = { spirit = 11 } },
    [10306] = { group = "scrolls", auraID = 12177, effects = { spirit = 15 } },
    [3013] = { group = "scrolls", auraID = 8091, effects = { armor = 60 } },
    [1478] = { group = "scrolls", auraID = 8094, effects = { armor = 120 } },
    [4421] = { group = "scrolls", auraID = 8095, effects = { armor = 180 } },
    [10305] = { group = "scrolls", auraID = 12175, effects = { armor = 240 } },

    -- Familiars replace each other and stack with ordinary Intellect buffs.
    [275069] = { group = "scrolls", auraID = 1296202, effects = { familiarIntellect = 2 } },
    [277483] = { group = "scrolls", auraID = 1302285, effects = { familiarIntellect = 6 } },
    [277493] = { group = "scrolls", auraID = 1302303, effects = { familiarIntellect = 12 } },

    -- Other elixirs
    [2454] = { auraID = 2367, effects = { strength = 4 } },
    [3391] = { auraID = 3164, effects = { strength = 8 } },
    [6662] = { auraID = 8212, effects = { strength = 8 } },
    [250349] = { auraID = 1250984, effects = { strength = 10 } },
    [9206] = { auraID = 11405, effects = { strength = 25 } },
    [2457] = { auraID = 2374, effects = { agility = 4 } },
    [3390] = { auraID = 3160, effects = { agility = 8 } },
    [8949] = { auraID = 11328, effects = { agility = 15 } },
    [9187] = { auraID = 11334, effects = { agility = 25 } },
    [3382] = { auraID = 3219, effects = { healthRegen = 2 } },
    [3388] = { auraID = 3222, effects = { healthRegen = 6 } },
    [3826] = { auraID = 3223, effects = { healthRegen = 12 } },
    [20004] = { auraID = 24361, effects = { healthRegen = 20 } },
    [247754] = { auraID = 1245244, effects = { spellPower = 5 } },
    [217398] = { auraID = 439959, effects = { spellPower = 14 } },
    [250342] = { auraID = 1250971, effects = { spellPower = 15 } },
    [9155] = { auraID = 11390, effects = { spellPower = 20 } },
    [13454] = { auraID = 17539, effects = { spellPower = 35 } },
    [13447] = { auraID = 17535, effects = { intellect = 18, spirit = 18 } },
    [13452] = { auraID = 17538, effects = { agility = 25, crit = 2 } },
    [13453] = { auraID = 17537, effects = { strength = 18, stamina = 18 } },
    [250328] = { auraID = 1250918, effects = { agility = 25, intellect = 25 } },
    [250329] = { auraID = 1250920, effects = { health = 400, armor = 500 } },
    [250336] = { auraID = 1250932, effects = { healthRegen = 9, manaRegen = 10 } },
    [250337] = { auraID = 1250940, effects = { intellect = 25, crit = 2 } },
    [250338] = { auraID = 1250941, effects = { spirit = 25, crit = 2 } },
    [250348] = { auraID = 1250981, effects = { spirit = 25, crit = 2 } },
    [250350] = { auraID = 1250985, effects = { strength = 18, agility = 18 } },
    [250351] = { auraID = 1250986, effects = { strength = 25, crit = 2 } },
}
local rankedItems = {}
-- Class buffs that overlap with these consumables, and the observed Juju Power
-- blocker. Their spell data and stacking evidence are linked in ELIXIR_RANKS.md.
local effectsByAura = {
    [1459] = { intellect = 2 }, [1460] = { intellect = 7 }, [1461] = { intellect = 15 },
    [10156] = { intellect = 22 }, [10157] = { intellect = 31 }, [23028] = { intellect = 31 },
    [14752] = { spirit = 17 }, [14818] = { spirit = 23 }, [14819] = { spirit = 33 },
    [27841] = { spirit = 40 }, [27681] = { spirit = 40 },
    [1243] = { stamina = 4 }, [1244] = { stamina = 10 }, [1245] = { stamina = 26 },
    [2791] = { stamina = 42 }, [10937] = { stamina = 56 }, [10938] = { stamina = 70 },
    [21562] = { stamina = 56 }, [21564] = { stamina = 70 },
    [16323] = { strength = 30 }, -- Juju Power
}
for _, group in ipairs(elixirs) do
    for _, entry in ipairs(group.ranks) do
        entry.effects = { [group.effect] = entry.strength }
        entry.strength = nil
        rankedItems[entry.id] = entry
        effectsByAura[entry.auraID] = entry.effects
    end
end
for _, entry in pairs(additionalEffects) do
    effectsByAura[entry.auraID] = entry.effects
    entry.group = entry.group or "otherElixirs"
end
local frame = CreateFrame("Frame")
local button, settings, queuedID, lastMessage, startupError
local queuedAuras, attemptedClick
local blockedItems = {}
local pendingItems, carriedItems = {}, {}
local function say(message) print(PREFIX .. message) end
local function report(message)
    if message ~= lastMessage then say(message); lastMessage = message end
end
local function readable(value)
    return not issecretvalue or not issecretvalue(value)
end
local function integer(value, minimum)
    return readable(value) and type(value) == "number" and value < math.huge
        and value >= minimum and value == math.floor(value)
end
local function locked()
    return type(InCombatLockdown) ~= "function" or InCombatLockdown()
end
local function activeAuras()
    if not C_UnitAuras or type(C_UnitAuras.GetAuraDataByIndex) ~= "function" then
        return nil, "Aura API unavailable; selection stopped."
    end
    local active = { names = {}, namesWithoutID = {}, spellIDs = {}, keys = {} }
    for i = 1, 255 do
        local aura = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
        if not readable(aura) then return nil, "Restricted aura data; selection stopped." end
        if aura == nil then return active end
        if type(aura) ~= "table" or not readable(aura.name) or type(aura.name) ~= "string"
            or aura.name == "" then
            return nil, "Unreadable buff name; selection stopped."
        end
        active.names[aura.name] = true
        local spellID = aura.spellId
        if integer(spellID, 1) then
            active.spellIDs[spellID] = true
        else
            active.namesWithoutID[aura.name] = true
        end
        local key = aura.auraInstanceID
        if not integer(key, 1) then
            key = integer(spellID, 1) and ("spell:" .. spellID) or ("name:" .. aura.name)
        end
        active.keys[key] = true
    end
    return nil, "Aura scan limit reached; selection stopped."
end
local function coverEffects(strengths, effects)
    for effect, amount in pairs(effects) do
        strengths[effect] = math.max(strengths[effect] or 0, amount)
    end
end
local function requestItem(id)
    if not pendingItems[id] and type(C_Item.RequestLoadItemDataByID) == "function" then
        pendingItems[id] = true
        C_Item.RequestLoadItemDataByID(id)
    end
end
local function textValue(value)
    return readable(value) and type(value) == "string" and value ~= ""
end
local function discoverItems(level)
    carriedItems = {}
    if not C_Container or type(C_Container.GetContainerNumSlots) ~= "function"
        or type(C_Container.GetContainerItemID) ~= "function"
        or type(C_Item.GetItemSpell) ~= "function" or not integer(NUM_BAG_SLOTS, 0) then
        return "Bag discovery API unavailable; additional elixirs/scrolls not scanned."
    end
    local seen, waiting, incomplete = {}, {}, false
    local _, playerClass
    if type(UnitClass) == "function" then _, playerClass = UnitClass("player") end
    -- Backpack and equipped bags only. Never inspect bank containers.
    for bag = 0, NUM_BAG_SLOTS do
        local slots = C_Container.GetContainerNumSlots(bag)
        if not integer(slots, 0) then error("Unreadable bag size") end
        for slot = 1, slots do
            local id = C_Container.GetContainerItemID(bag, slot)
            if not readable(id) or (id ~= nil and not integer(id, 1)) then error("Unreadable bag item") end
            local known = additionalEffects[id]
            -- The Forever item records restrict familiar scrolls to mages.
            local allowed = not known or not known.effects.familiarIntellect
                or (readable(playerClass) and playerClass == "MAGE")
            if id and not seen[id] and not rankedItems[id] and allowed then
                seen[id] = true
                if pendingItems[id] ~= "failed" then
                    local name, _, _, _, minimum, _, _, _, _, _, _, class, subclass = C_Item.GetItemInfo(id)
                    if not textValue(name) or not integer(minimum, 0)
                        or not integer(class, 0) or not integer(subclass, 0) then
                        requestItem(id)
                        waiting[id] = pendingItems[id]
                        incomplete = true
                    -- Forever UI enum: Consumable=0, Elixir=2, Scroll=4.
                    elseif class == 0 and (subclass == 2 or subclass == 4) then
                        local spell = C_Item.GetItemSpell(id)
                        if textValue(spell) then
                            carriedItems[#carriedItems + 1] = { id = id, name = name,
                                minimum = minimum, spell = spell,
                                group = subclass == 2 and "otherElixirs" or "scrolls" }
                        else
                            requestItem(id)
                            if level == nil or level >= minimum then waiting[id] = pendingItems[id] end
                            incomplete = true
                        end
                    end
                else
                    incomplete = true
                end
            end
        end
    end
    -- Stable order across bag moves. Unknown effects are not ranked by item level.
    table.sort(carriedItems, function(a, b) return a.id < b.id end)
    if incomplete then return "Some bag item data unavailable; discovery incomplete.", waiting end
end
local function discoveredActive(entry, active)
    local known = additionalEffects[entry.id]
    if known then
        -- A readable ID distinguishes ranks that share a localized aura name.
        return active.spellIDs[known.auraID] or active.namesWithoutID[entry.name]
            or active.namesWithoutID[entry.spell]
    end
    return active.names[entry.name] or active.names[entry.spell]
end
local function activeEffects(active)
    local strengths = {}
    for spellID in pairs(active.spellIDs) do
        local effects = effectsByAura[spellID]
        if effects then coverEffects(strengths, effects) end
    end
    for _, group in ipairs(elixirs) do
        for _, entry in ipairs(group.ranks) do
            if active.names[entry.name] then coverEffects(strengths, entry.effects) end
        end
    end
    for _, entry in ipairs(carriedItems) do
        local known = additionalEffects[entry.id]
        if known and discoveredActive(entry, active) then coverEffects(strengths, known.effects) end
    end
    return strengths
end
local function candidate(entry, level)
    local id = entry.id
    local count = C_Item.GetItemCount(id, false, false, false, false)
    if not integer(count, 1) or pendingItems[id] == "failed" then return end
    local name, _, _, _, minimum = C_Item.GetItemInfo(id)
    if not textValue(name) or not integer(minimum, 0) then
        requestItem(id)
        return nil, pendingItems[id] == true
    end
    if level >= minimum then return name end
end
local function refreshBlockedItems(activeKeys)
    -- The error does not identify the blocker. Retry if an aura from the failed
    -- attempt disappears. New buffs alone should not bring blocked items back.
    for id, previous in pairs(blockedItems) do
        if not next(previous) and next(activeKeys) then blockedItems[id] = nil end
        for key in pairs(previous) do
            if not activeKeys[key] then
                blockedItems[id] = nil
                break
            end
        end
    end
end
local function selectItem()
    if not C_Item or type(C_Item.GetItemCount) ~= "function" or type(C_Item.GetItemInfo) ~= "function"
        or type(UnitLevel) ~= "function" then return nil, "Required item/level API unavailable." end
    local level = UnitLevel("player")
    if not integer(level, 1) then return nil, "Player level unavailable." end
    local active, detail = activeAuras()
    if not active then return nil, detail end
    refreshBlockedItems(active.keys)
    local discoveryWarning, waiting = discoverItems(level)
    local covered, pending, candidates = activeEffects(active), {}, {}
    for id in pairs(blockedItems) do
        local effects = (additionalEffects[id] or rankedItems[id] or {}).effects
        -- The client does not identify which part of a mixed effect was blocked.
        if effects then
            local effect = next(effects)
            if not next(effects, effect) then coverEffects(covered, effects) end
        end
    end
    for id in pairs(waiting or {}) do
        local known = additionalEffects[id]
        if known and settings[known.group] ~= false and not blockedItems[id] then
            coverEffects(pending, known.effects)
        end
    end
    for _, group in ipairs(elixirs) do
        if settings[group.id] ~= false then
            for _, entry in ipairs(group.ranks) do
                if not blockedItems[entry.id] then
                    local name, loading = candidate(entry, level)
                    if name then
                        candidates[#candidates + 1] = { id = entry.id, name = name, effects = entry.effects }
                    elseif loading then
                        coverEffects(pending, entry.effects)
                    end
                end
            end
            for _, entry in ipairs(carriedItems) do
                if entry.group == group.id and level >= entry.minimum and not blockedItems[entry.id]
                    and not discoveredActive(entry, active) then
                    local name = candidate(entry, level)
                    if name then
                        local known = additionalEffects[entry.id]
                        candidates[#candidates + 1] = { id = entry.id, name = name,
                            effects = known and known.effects }
                    end
                end
            end
        end
    end

    local best = {}
    for _, entry in ipairs(candidates) do
        if entry.effects then
            -- Count useful effects so a combination wins ties against a single buff.
            local improvements = 0
            for effect, amount in pairs(entry.effects) do
                if amount > (covered[effect] or 0) then
                    improvements = improvements + 1
                end
            end
            for effect, amount in pairs(entry.effects) do
                local previous = best[effect]
                if amount > (covered[effect] or 0) and amount >= (pending[effect] or 0)
                    and (not previous or amount > previous.effects[effect]
                        or (amount == previous.effects[effect] and improvements > previous.improvements)) then
                    best[effect] = entry
                end
            end
            entry.improvements = improvements
        end
    end

    local wins = {}
    for _, entry in pairs(best) do wins[entry] = (wins[entry] or 0) + 1 end
    local fallback
    for _, entry in ipairs(candidates) do
        if not entry.effects or wins[entry] == entry.improvements then
            return entry.id, "Next up: " .. entry.name, active.keys
        end
        -- Prefer an item whose useful effects all win before a partial overlap.
        if wins[entry] and not fallback then fallback = entry end
    end
    if fallback then return fallback.id, "Next up: " .. fallback.name, active.keys end
    return nil, discoveryWarning or (next(pending) and "Waiting for stronger item data.")
        or "No missing enabled elixir/scroll available for your level."
end
local function applySelection(id)
    if queuedID == id then return end
    attemptedClick = nil
    -- Disable before changing the target. Item IDs survive bag-slot moves.
    button:SetAttribute("type", nil)
    button:SetAttribute("item", id and ("item:" .. id) or nil)
    button:SetAttribute("queuedType", id and "item" or nil)
    button:SetAttribute("type", id and "item" or nil)
    queuedID = id
end
local function update()
    if not settings then return end
    if startupError then report(startupError); return end
    if not button then return end
    if locked() then return end -- No aura/inventory decisions in combat.
    local ok, id, message, auraKeys = pcall(selectItem)
    if not ok then id, message = nil, "Client API error; selection stopped. Use /fem status." end
    queuedAuras = auraKeys
    applySelection(id)
    report(message)
end
local function initializeButton()
    if type(InCombatLockdown) ~= "function" then
        startupError = "Combat API unavailable; manual queue disabled."
        return
    end
    if locked() then return end
    if type(RegisterStateDriver) ~= "function" then
        startupError = "Secure state API unavailable; manual queue disabled."
        return
    end
    button = CreateFrame("Button", "ForeverElixirSecureBtn", UIParent,
        "SecureActionButtonTemplate,SecureHandlerStateTemplate")
    button:SetSize(1, 1)
    button:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -10, 10)
    button:SetAlpha(0)
    button:RegisterForClicks("AnyUp")
    button:HookScript("PreClick", function(_, _, down)
        if not down and queuedID and not locked() then
            attemptedClick = { id = queuedID, auras = queuedAuras, expires = GetTime() + 1 }
        end
    end)
    button:SetAttribute("useOnKeyDown", false)
    button:SetAttribute("unit", "player") -- Scrolls must buff the player, not the current target.
    -- Fixed combat condition only: no item selection or combat decisions here.
    button:SetAttribute("_onstate-combat", [[
        if newstate == "combat" then
            self:SetAttribute("type", nil)
        else
            self:SetAttribute("type", self:GetAttribute("queuedType"))
        end
    ]])
    RegisterStateDriver(button, "combat", "[combat] combat; safe")
end
local function initialize()
    if not settings then
        if type(ForeverElixirManagerCharDB) ~= "table" then ForeverElixirManagerCharDB = {} end
        local db = ForeverElixirManagerCharDB
        if type(db.enabled) ~= "table" then
            db.enabled = {}
            for _, entry in ipairs(elixirs) do
                db.enabled[entry.id] = type(ForeverElixirManagerDB) ~= "table"
                    or ForeverElixirManagerDB[entry.id] ~= false
            end
        end
        settings = db.enabled
        -- Old order/mappings/blockers are ignored but retained for rollback.
    end
    if not button and not startupError then
        local ok = pcall(initializeButton)
        if not ok then startupError = "Secure button setup failed; reload after checking client support." end
    end
    if button or startupError then update() end
end
local function schedule()
    if not settings or locked() or frame:GetScript("OnUpdate") then return end
    -- One next-frame refresh per event burst; no permanent polling.
    frame:SetScript("OnUpdate", function(self)
        self:SetScript("OnUpdate", nil)
        update()
    end)
end
frame:SetScript("OnEvent", function(_, event, unit, success)
    if event == "PLAYER_LOGIN" or event == "PLAYER_REGEN_ENABLED" then
        attemptedClick = nil
        initialize()
        return
    end
    if event == "PLAYER_ENTERING_WORLD" then
        attemptedClick, blockedItems = nil, {}
    end
    if event == "UI_ERROR_MESSAGE" then
        local attempt, message = attemptedClick, success
        attemptedClick = nil
        if not attempt or locked() or GetTime() > attempt.expires
            or not textValue(message) or message ~= SPELL_FAILED_AURA_BOUNCED then return end
        blockedItems[attempt.id] = attempt.auras
    end
    if event == "UNIT_AURA" and unit ~= "player" then return end
    if event == "GET_ITEM_INFO_RECEIVED" then
        if not pendingItems[unit] then return end
        if success == false then pendingItems[unit] = "failed"
        elseif success == true then pendingItems[unit] = true end
    end
    schedule()
end)
-- Optional if the client cannot report a stronger-buff rejection.
pcall(frame.RegisterEvent, frame, "UI_ERROR_MESSAGE")
for _, event in ipairs({ "PLAYER_LOGIN", "PLAYER_REGEN_ENABLED", "PLAYER_ENTERING_WORLD",
    "BAG_UPDATE", "UNIT_AURA", "PLAYER_LEVEL_UP", "GET_ITEM_INFO_RECEIVED" }) do
    local ok = pcall(frame.RegisterEvent, frame, event)
    if not ok then startupError = "Required event unavailable: " .. event .. "; selection stopped." end
end
SLASH_FOREVERELIXIR1 = "/fem"
SlashCmdList.FOREVERELIXIR = function(arg)
    if not settings then say("Waiting for player login."); return end
    arg = (arg or ""):lower():match("^%s*(.-)%s*$")
    local command, number = arg:match("^(%S+)%s+(%d+)$")
    local entry = elixirs[tonumber(number)]
    if arg == "status" then
        if locked() then say("Combat: selection paused; secure item action disabled.")
        else update(); say(lastMessage or "No item queued.") end
    elseif arg == "list" then
        for index, item in ipairs(elixirs) do
            say(index .. ". " .. item.name .. " [" .. (settings[item.id] == false and "OFF" or "ON") .. "]")
        end
        if not locked() then update() end
        for _, item in ipairs(carriedItems) do
            say(item.name .. " (item " .. item.id .. ", " .. item.group .. ")")
        end
    elseif arg == "buffs" then
        if locked() then say("Aura inspection unavailable in combat."); return end
        local ok, active = pcall(activeAuras)
        if not ok or not active then say("Aura data unavailable."); return end
        local discovered, warning = pcall(discoverItems)
        if not discovered then say("Bag data unavailable."); return end
        local strengths = activeEffects(active)
        for _, item in ipairs(elixirs) do
            if item.effect then
                say(item.name .. ": " .. (strengths[item.effect] and "ACTIVE" or "MISSING"))
            end
        end
        if warning then say(warning) end
        for _, item in ipairs(carriedItems) do
            local known = additionalEffects[item.id]
            local detail = known and ("aura ID " .. known.auraID) or ("assumed buff: " .. item.spell)
            say(item.name .. ": " .. (discoveredActive(item, active) and "ACTIVE" or "MISSING")
                .. " (" .. detail .. ")")
        end
    elseif (command == "enable" or command == "disable") and entry then
        if locked() then say("Configuration unavailable in combat."); return end
        settings[entry.id] = command == "enable"
        update()
        say(entry.name .. (command == "enable" and " enabled." or " disabled."))
    else
        update()
        say("Commands: /fem list, /fem enable N, /fem disable N, /fem buffs, /fem status")
    end
end
