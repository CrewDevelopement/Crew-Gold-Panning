local QBCore = exports['qb-core']:GetCoreObject()
local RESOURCE_PREFIX = 'crew-goldpanning'

local cooldowns = {}

local function usingOxInventory()
    return Config.Inventory == 'ox' and GetResourceState('ox_inventory') == 'started'
end

local function notify(src, msg, msgType)
    TriggerClientEvent('QBCore:Notify', src, msg, msgType or 'primary')
end

local function itemBox(src, itemName, action, amount)
    if usingOxInventory() then return end
    local itemData = QBCore.Shared.Items[itemName]
    if itemData then
        TriggerClientEvent('inventory:client:ItemBox', src, itemData, action, amount)
    end
end

local function getItemCount(src, itemName)
    if usingOxInventory() then
        return exports.ox_inventory:Search(src, 'count', itemName) or 0
    end

    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return 0 end
    local item = Player.Functions.GetItemByName(itemName)
    return item and item.amount or 0
end

local function addItem(src, itemName, amount)
    if amount <= 0 then return true end

    if usingOxInventory() then
        return exports.ox_inventory:AddItem(src, itemName, amount)
    end

    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return false end
    return Player.Functions.AddItem(itemName, amount)
end

local function removeItem(src, itemName, amount)
    if amount <= 0 then return true end

    if usingOxInventory() then
        return exports.ox_inventory:RemoveItem(src, itemName, amount)
    end

    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return false end
    return Player.Functions.RemoveItem(itemName, amount)
end

local function hasItem(src, itemName, amount)
    return getItemCount(src, itemName) >= (amount or 1)
end

local function randBetween(a, b)
    return math.random(a, b)
end

local function roll(chancePercent)
    return math.random(1, 100) <= chancePercent
end

local function isCoolingDown(src, key, durationMs)
    cooldowns[src] = cooldowns[src] or {}
    local now = GetGameTimer()
    local expires = cooldowns[src][key] or 0
    if expires > now then return true end
    cooldowns[src][key] = now + durationMs
    return false
end

local function pointInPoly2D(point, poly)
    local inside = false
    local j = #poly
    for i = 1, #poly do
        local xi, yi = poly[i].x, poly[i].y
        local xj, yj = poly[j].x, poly[j].y
        local intersect = ((yi > point.y) ~= (yj > point.y)) and
            (point.x < (xj - xi) * (point.y - yi) / ((yj - yi) ~= 0 and (yj - yi) or 0.00001) + xi)
        if intersect then inside = not inside end
        j = i
    end
    return inside
end

local function isInPolyZone(coords, zones)
    local point = vector2(coords.x, coords.y)
    for _, zone in ipairs(zones or {}) do
        local minZ = zone.minZ or -1000.0
        local maxZ = zone.maxZ or 10000.0
        if coords.z >= minZ and coords.z <= maxZ and pointInPoly2D(point, zone.points or {}) then
            return true
        end
    end
    return false
end

local function isNearRefinery(coords)
    for _, zone in ipairs(Config.RefiningZones or {}) do
        local radius = zone.radius or 2.0
        if #(coords - zone.coords) <= radius + 0.25 then
            return true
        end
    end
    return false
end

local function getPlayerCoords(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return nil end
    return GetEntityCoords(ped)
end

local function registerUsableItems()
    if usingOxInventory() then return end

    QBCore.Functions.CreateUseableItem(Config.Items.GoldPan, function(source)
        TriggerClientEvent(RESOURCE_PREFIX .. ':client:usePan', source)
    end)

    QBCore.Functions.CreateUseableItem(Config.Items.Sifter, function(source)
        TriggerClientEvent(RESOURCE_PREFIX .. ':client:useSifter', source)
    end)
end

registerUsableItems()

QBCore.Functions.CreateCallback(RESOURCE_PREFIX .. ':server:getCounts', function(source, cb)
    cb({
        gravel = getItemCount(source, Config.Items.Gravel),
        flakes = getItemCount(source, Config.Items.Flakes),
        nugget = getItemCount(source, Config.Items.Nugget),
        bar = getItemCount(source, Config.Items.Bar),
    })
end)

RegisterNetEvent(RESOURCE_PREFIX .. ':server:pan', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    if isCoolingDown(src, 'pan', (Config.Security and Config.Security.PanCooldownMs) or 4000) then
        notify(src, Config.Text.SlowDown, 'error')
        return
    end

    if Config.Security and Config.Security.EnableServerZoneChecks then
        local coords = getPlayerCoords(src)
        if not coords or not isInPolyZone(coords, Config.PolyZones and Config.PolyZones.Panning or {}) then
            notify(src, Config.Text.NotInPanZone, 'error')
            return
        end
    end

    if not hasItem(src, Config.Items.GoldPan, 1) then
        notify(src, Config.Text.NeedPan, 'error')
        return
    end

    local r = Config.Rewards.Pan
    local gravel = randBetween(r.GravelMin, r.GravelMax)

    if addItem(src, Config.Items.Gravel, gravel) then
        itemBox(src, Config.Items.Gravel, 'add', gravel)
    end

    if roll(r.FlakeChance) then
        local amount = randBetween(r.FlakeMin, r.FlakeMax)
        if addItem(src, Config.Items.Flakes, amount) then
            itemBox(src, Config.Items.Flakes, 'add', amount)
        end
    end

    if roll(r.NuggetChance) then
        local amount = randBetween(r.NuggetMin, r.NuggetMax)
        if addItem(src, Config.Items.Nugget, amount) then
            itemBox(src, Config.Items.Nugget, 'add', amount)
        end
    end
end)

RegisterNetEvent(RESOURCE_PREFIX .. ':server:sift', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    if isCoolingDown(src, 'sift', (Config.Security and Config.Security.SiftCooldownMs) or 5000) then
        notify(src, Config.Text.SlowDown, 'error')
        return
    end

    if Config.Security and Config.Security.EnableServerZoneChecks then
        local coords = getPlayerCoords(src)
        if not coords or not isInPolyZone(coords, Config.PolyZones and Config.PolyZones.Sifting or {}) then
            notify(src, Config.Text.NotInSiftZone, 'error')
            return
        end
    end

    if not hasItem(src, Config.Items.Sifter, 1) then
        notify(src, Config.Text.NeedSifter, 'error')
        return
    end

    local consume = Config.Rewards.Sift.ConsumeGravel
    if not hasItem(src, Config.Items.Gravel, consume) then
        notify(src, Config.Text.NeedGravel, 'error')
        return
    end

    if removeItem(src, Config.Items.Gravel, consume) then
        itemBox(src, Config.Items.Gravel, 'remove', consume)
    else
        notify(src, Config.Text.NeedGravel, 'error')
        return
    end

    local r = Config.Rewards.Sift

    if roll(r.FlakeChance) then
        local amount = randBetween(r.FlakeMin, r.FlakeMax)
        if addItem(src, Config.Items.Flakes, amount) then
            itemBox(src, Config.Items.Flakes, 'add', amount)
        end
    end

    if roll(r.NuggetChance) then
        local amount = randBetween(r.NuggetMin, r.NuggetMax)
        if addItem(src, Config.Items.Nugget, amount) then
            itemBox(src, Config.Items.Nugget, 'add', amount)
        end
    end
end)

RegisterNetEvent(RESOURCE_PREFIX .. ':server:refine', function(payload)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end
    if type(payload) ~= 'table' then return end

    if isCoolingDown(src, 'refine', (Config.Security and Config.Security.RefineCooldownMs) or 2000) then
        notify(src, Config.Text.SlowDown, 'error')
        return
    end

    if Config.Security and Config.Security.EnableServerZoneChecks then
        local coords = getPlayerCoords(src)
        if not coords or not isNearRefinery(coords) then
            notify(src, Config.Text.TooFarToRefine, 'error')
            return
        end
    end

    local makeNuggets = math.floor(tonumber(payload.makeNuggets or 0) or 0)
    local makeBarsFromNuggets = math.floor(tonumber(payload.makeBarsFromNuggets or 0) or 0)

    if makeNuggets < 0 or makeBarsFromNuggets < 0 then return end
    if makeNuggets == 0 and makeBarsFromNuggets == 0 then
        notify(src, 'Nothing selected.', 'error')
        return
    end

    if not hasItem(src, Config.Items.Mold, 1) then
        notify(src, Config.Text.NeedMold, 'error')
        return
    end

    local flakesHave = getItemCount(src, Config.Items.Flakes)
    local nuggetsHave = getItemCount(src, Config.Items.Nugget)

    local flakesPerNugget = Config.Rewards.Refine.FlakesPerNugget
    local nuggetsPerBar = Config.Rewards.Refine.NuggetsPerBar

    local flakesNeeded = makeNuggets * flakesPerNugget
    local nuggetsNeeded = makeBarsFromNuggets * nuggetsPerBar

    if flakesHave < flakesNeeded then
        notify(src, 'Not enough gold flakes.', 'error')
        return
    end

    if nuggetsHave < nuggetsNeeded then
        notify(src, 'Not enough gold nuggets.', 'error')
        return
    end

    if flakesNeeded > 0 then
        removeItem(src, Config.Items.Flakes, flakesNeeded)
        itemBox(src, Config.Items.Flakes, 'remove', flakesNeeded)
        addItem(src, Config.Items.Nugget, makeNuggets)
        itemBox(src, Config.Items.Nugget, 'add', makeNuggets)
    end

    if nuggetsNeeded > 0 then
        removeItem(src, Config.Items.Nugget, nuggetsNeeded)
        itemBox(src, Config.Items.Nugget, 'remove', nuggetsNeeded)
        addItem(src, Config.Items.Bar, makeBarsFromNuggets)
        itemBox(src, Config.Items.Bar, 'add', makeBarsFromNuggets)
    end

    notify(src, Config.Text.RefiningComplete, 'success')
end)

exports('useGoldPan', function(event, item, inventory, slot, data)
    local src = inventory and inventory.id
    if not src then return end
    TriggerClientEvent(RESOURCE_PREFIX .. ':client:usePan', src)
end)

exports('useSifter', function(event, item, inventory, slot, data)
    local src = inventory and inventory.id
    if not src then return end
    TriggerClientEvent(RESOURCE_PREFIX .. ':client:useSifter', src)
end)

AddEventHandler('playerDropped', function()
    cooldowns[source] = nil
end)

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    print('^3[CREW DEVELOPMENT]^7 Gold Panning Loaded - Inventory: ' .. Config.Inventory .. ' | Target: ' .. (Config.Target and Config.Target.System or 'none'))
end)
