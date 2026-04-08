local QBCore = exports['qb-core']:GetCoreObject()

local RESOURCE_PREFIX = 'crew-goldpanning'
local uiOpen = false
local holdingProp = nil
local targetZones = {}
local actionCooldowns = {
    pan = 0,
    sift = 0,
}

local panCount, siftCount = 0, 0
local inPanZone, inSiftZone = false, false

local iconBlips = {}
local radiusBlips = {}

local function hasOxLib()
    return Config.UseOxLib and GetResourceState('ox_lib') == 'started'
end

local function notify(msg, msgType)
    if hasOxLib() then
        lib.notify({
            title = 'Gold Panning',
            description = msg,
            type = msgType or 'inform'
        })
        return
    end

    QBCore.Functions.Notify(msg, msgType or 'primary')
end

local function debugPrint(...)
    if Config.Debug then
        print('^3[CREW GOLDPANNING]^7', ...)
    end
end

local function setPanInside(isInside)
    if isInside then panCount = panCount + 1 else panCount = math.max(0, panCount - 1) end
    inPanZone = panCount > 0
end

local function setSiftInside(isInside)
    if isInside then siftCount = siftCount + 1 else siftCount = math.max(0, siftCount - 1) end
    inSiftZone = siftCount > 0
end

local function isOnCooldown(key, durationMs)
    local now = GetGameTimer()
    if actionCooldowns[key] and actionCooldowns[key] > now then
        return true
    end
    actionCooldowns[key] = now + durationMs
    return false
end

local function clearIconBlips()
    for _, b in ipairs(iconBlips) do
        if b and DoesBlipExist(b) then RemoveBlip(b) end
    end
    iconBlips = {}
end

local function addIconBlip(coords, sprite, colour, scale, label, shortRange)
    local b = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(b, sprite)
    SetBlipDisplay(b, 4)
    SetBlipScale(b, scale)
    SetBlipColour(b, colour)
    SetBlipAsShortRange(b, shortRange)

    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(label)
    EndTextCommandSetBlipName(b)

    iconBlips[#iconBlips + 1] = b
end

local function addRadiusBlip(id, coords, radius, colour, alpha)
    if radiusBlips[id] and DoesBlipExist(radiusBlips[id]) then return end
    local b = AddBlipForRadius(coords.x, coords.y, coords.z, radius + 0.0)
    SetBlipColour(b, colour)
    SetBlipAlpha(b, alpha or 80)
    radiusBlips[id] = b
end

local function removeRadiusBlip(id)
    local b = radiusBlips[id]
    if b and DoesBlipExist(b) then RemoveBlip(b) end
    radiusBlips[id] = nil
end

local function computePolyRadius(center, points, padding)
    if not center or not points or #points == 0 then return nil end
    local maxD = 0.0
    for _, p in ipairs(points) do
        local dx = (p.x - center.x)
        local dy = (p.y - center.y)
        local d = math.sqrt(dx * dx + dy * dy)
        if d > maxD then maxD = d end
    end
    return maxD + (padding or 0.0)
end

local function buildIconBlips()
    if not Config.Blips or not Config.Blips.Enabled then return end
    if Config.Blips.ShowIcons == false then return end

    clearIconBlips()

    local shortRange = Config.Blips.ShortRange ~= false

    if Config.Blips.Panning and Config.Blips.Panning.enabled ~= false then
        for _, z in ipairs((Config.PolyZones and Config.PolyZones.Panning) or {}) do
            if z.center then
                addIconBlip(z.center, Config.Blips.Panning.sprite, Config.Blips.Panning.colour, Config.Blips.Panning.scale, Config.Blips.Panning.label, shortRange)
            end
        end
    end

    if Config.Blips.Sifting and Config.Blips.Sifting.enabled ~= false then
        for _, z in ipairs((Config.PolyZones and Config.PolyZones.Sifting) or {}) do
            if z.center then
                addIconBlip(z.center, Config.Blips.Sifting.sprite, Config.Blips.Sifting.colour, Config.Blips.Sifting.scale, Config.Blips.Sifting.label, shortRange)
            end
        end
    end

    if Config.Blips.Refining and Config.Blips.Refining.enabled ~= false then
        for _, z in ipairs(Config.RefiningZones or {}) do
            if z.coords then
                addIconBlip(z.coords, Config.Blips.Refining.sprite, Config.Blips.Refining.colour, Config.Blips.Refining.scale, Config.Blips.Refining.label, shortRange)
            end
        end
    end
end

local function startRadiusStreaming()
    if not Config.Blips or not Config.Blips.Enabled then return end

    CreateThread(function()
        local drawDist = Config.Blips.RadiusDrawDistance or 600.0
        local padding = Config.Blips.Padding or 3.0

        while true do
            local p = GetEntityCoords(PlayerPedId())
            local wait = 1200

            if Config.Blips.Panning and Config.Blips.Panning.enabled ~= false then
                for i, z in ipairs((Config.PolyZones and Config.PolyZones.Panning) or {}) do
                    if z.center then
                        local id = ('pan_%s'):format(z.name or i)
                        local r = computePolyRadius(z.center, z.points, padding)
                        local dist = #(p - z.center)
                        if r and dist <= drawDist then
                            wait = 250
                            addRadiusBlip(id, z.center, r, Config.Blips.Panning.radiusColour or Config.Blips.Panning.colour, Config.Blips.Panning.radiusAlpha or 80)
                        else
                            removeRadiusBlip(id)
                        end
                    end
                end
            else
                for k in pairs(radiusBlips) do
                    if k:sub(1, 4) == 'pan_' then removeRadiusBlip(k) end
                end
            end

            if Config.Blips.Sifting and Config.Blips.Sifting.enabled ~= false then
                for i, z in ipairs((Config.PolyZones and Config.PolyZones.Sifting) or {}) do
                    if z.center then
                        local id = ('sift_%s'):format(z.name or i)
                        local r = computePolyRadius(z.center, z.points, padding)
                        local dist = #(p - z.center)
                        if r and dist <= drawDist then
                            wait = 250
                            addRadiusBlip(id, z.center, r, Config.Blips.Sifting.radiusColour or Config.Blips.Sifting.colour, Config.Blips.Sifting.radiusAlpha or 80)
                        else
                            removeRadiusBlip(id)
                        end
                    end
                end
            else
                for k in pairs(radiusBlips) do
                    if k:sub(1, 5) == 'sift_' then removeRadiusBlip(k) end
                end
            end

            if Config.Blips.Refining and Config.Blips.Refining.enabled ~= false then
                for i, z in ipairs(Config.RefiningZones or {}) do
                    if z.coords and z.radius and z.radius > 0 then
                        local id = ('ref_%s'):format(z.name or i)
                        local dist = #(p - z.coords)
                        if dist <= drawDist then
                            wait = 250
                            addRadiusBlip(id, z.coords, z.radius, Config.Blips.Refining.radiusColour or Config.Blips.Refining.colour, Config.Blips.Refining.radiusAlpha or 80)
                        else
                            removeRadiusBlip(id)
                        end
                    end
                end
            else
                for k in pairs(radiusBlips) do
                    if k:sub(1, 4) == 'ref_' then removeRadiusBlip(k) end
                end
            end

            Wait(wait)
        end
    end)
end

local function loadAnim(dict)
    if not HasAnimDictLoaded(dict) then
        RequestAnimDict(dict)
        while not HasAnimDictLoaded(dict) do Wait(10) end
    end
end

local function attachProp(model)
    local ped = PlayerPedId()
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(10) end

    local obj = CreateObject(model, 0.0, 0.0, 0.0, true, true, false)
    local bone = GetPedBoneIndex(ped, 57005)
    AttachEntityToEntity(obj, ped, bone, 0.12, 0.02, -0.02, -110.0, 10.0, 20.0, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(model)
    holdingProp = obj
end

local function clearProp()
    if holdingProp and DoesEntityExist(holdingProp) then DeleteEntity(holdingProp) end
    holdingProp = nil
end

local function doProgress(label, seconds)
    if hasOxLib() then
        return lib.progressCircle({
            duration = seconds * 1000,
            label = label,
            position = 'bottom',
            useWhileDead = false,
            canCancel = true,
            disable = {
                move = true,
                car = true,
                combat = true,
            }
        })
    end

    local finished, canceled = false, false

    QBCore.Functions.Progressbar('crew_gold_action', label, seconds * 1000, false, true, {
        disableMovement = true,
        disableCarMovement = true,
        disableMouse = false,
        disableCombat = true
    }, {}, {}, {}, function()
        finished = true
    end, function()
        canceled = true
    end)

    while not finished and not canceled do Wait(50) end
    return finished and not canceled
end

local function startPanning()
    if isOnCooldown('pan', (Config.Security and Config.Security.PanCooldownMs) or 4000) then
        notify(Config.Text.SlowDown, 'error')
        return
    end

    local anim = Config.Anims.Pan
    loadAnim(anim.dict)
    attachProp(Config.Props.GoldPan)
    TaskPlayAnim(PlayerPedId(), anim.dict, anim.anim, 2.0, 2.0, -1, anim.flag, 0, false, false, false)

    local ok = doProgress('Panning for gold...', Config.Timers.PanSeconds)

    ClearPedTasks(PlayerPedId())
    clearProp()

    if ok then
        TriggerServerEvent(RESOURCE_PREFIX .. ':server:pan')
    else
        notify(Config.Text.Canceled, 'error')
    end
end

local function startSifting()
    if isOnCooldown('sift', (Config.Security and Config.Security.SiftCooldownMs) or 5000) then
        notify(Config.Text.SlowDown, 'error')
        return
    end

    local anim = Config.Anims.Sift
    loadAnim(anim.dict)
    attachProp(Config.Props.Sifter)
    TaskPlayAnim(PlayerPedId(), anim.dict, anim.anim, 2.0, 2.0, -1, anim.flag, 0, false, false, false)

    local ok = doProgress('Washing gravel...', Config.Timers.SiftSeconds)

    ClearPedTasks(PlayerPedId())
    clearProp()

    if ok then
        TriggerServerEvent(RESOURCE_PREFIX .. ':server:sift')
    else
        notify(Config.Text.Canceled, 'error')
    end
end

local function openRefineUI()
    if uiOpen then return end
    QBCore.Functions.TriggerCallback(RESOURCE_PREFIX .. ':server:getCounts', function(counts)
        uiOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = 'open',
            counts = counts,
            rates = {
                flakesPerNugget = Config.Rewards.Refine.FlakesPerNugget,
                nuggetsPerBar = Config.Rewards.Refine.NuggetsPerBar,
                refineSecondsEach = Config.Timers.RefineSecondsEach
            }
        })
    end)
end

RegisterNetEvent(RESOURCE_PREFIX .. ':client:usePan', function()
    if not inPanZone then
        notify(Config.Text.NotInPanZone, 'error')
        return
    end
    startPanning()
end)

RegisterNetEvent(RESOURCE_PREFIX .. ':client:useSifter', function()
    if not inSiftZone then
        notify(Config.Text.NotInSiftZone, 'error')
        return
    end
    startSifting()
end)

RegisterNUICallback('close', function(_, cb)
    uiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    cb(true)
end)

RegisterNUICallback('refine', function(data, cb)
    local makeNuggets = tonumber(data.makeNuggets or 0) or 0
    local makeBarsFromNuggets = tonumber(data.makeBarsFromNuggets or 0) or 0
    local totalActions = makeNuggets + makeBarsFromNuggets

    if totalActions <= 0 then
        cb({ ok = false, msg = 'Nothing selected.' })
        return
    end

    local seconds = math.max(2, totalActions * Config.Timers.RefineSecondsEach)
    local ok = doProgress('Refining gold...', seconds)
    if not ok then
        cb({ ok = false, msg = 'Canceled.' })
        return
    end

    TriggerServerEvent(RESOURCE_PREFIX .. ':server:refine', {
        makeNuggets = makeNuggets,
        makeBarsFromNuggets = makeBarsFromNuggets
    })

    Wait(300)
    QBCore.Functions.TriggerCallback(RESOURCE_PREFIX .. ':server:getCounts', function(counts)
        SendNUIMessage({ action = 'updateCounts', counts = counts })
    end)

    cb({ ok = true })
end)

exports('UseGoldPan', function(data, slot)
    TriggerEvent(RESOURCE_PREFIX .. ':client:usePan')
end)

exports('UseSifter', function(data, slot)
    TriggerEvent(RESOURCE_PREFIX .. ':client:useSifter')
end)

AddEventHandler('onClientResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end

    uiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })

    buildIconBlips()
    startRadiusStreaming()
    debugPrint('Client resource started')
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    clearIconBlips()
    for id in pairs(radiusBlips) do
        removeRadiusBlip(id)
    end

    if Config.Target and Config.Target.System == 'ox_target' and GetResourceState('ox_target') == 'started' then
        for _, id in ipairs(targetZones) do
            exports.ox_target:removeZone(id)
        end
    end

    clearProp()
    SetNuiFocus(false, false)
end)

CreateThread(function()
    local panZones = {}
    for _, z in ipairs((Config.PolyZones and Config.PolyZones.Panning) or {}) do
        panZones[#panZones + 1] = PolyZone:Create(z.points, {
            name = z.name,
            minZ = z.minZ,
            maxZ = z.maxZ,
            debugPoly = Config.Debug
        })
    end

    local siftZones = {}
    for _, z in ipairs((Config.PolyZones and Config.PolyZones.Sifting) or {}) do
        siftZones[#siftZones + 1] = PolyZone:Create(z.points, {
            name = z.name,
            minZ = z.minZ,
            maxZ = z.maxZ,
            debugPoly = Config.Debug
        })
    end

    if #panZones > 0 then
        local panCombo = ComboZone:Create(panZones, { name = 'crew_gold_panning_combo', debugPoly = Config.Debug })
        panCombo:onPlayerInOut(function(isInside) setPanInside(isInside) end)
    end

    if #siftZones > 0 then
        local siftCombo = ComboZone:Create(siftZones, { name = 'crew_gold_sifting_combo', debugPoly = Config.Debug })
        siftCombo:onPlayerInOut(function(isInside) setSiftInside(isInside) end)
    end
end)

CreateThread(function()
    local targetSystem = Config.Target and Config.Target.System or 'none'

    if targetSystem == 'qb-target' and GetResourceState('qb-target') == 'started' then
        for _, z in ipairs(Config.RefiningZones or {}) do
            exports['qb-target']:AddCircleZone(z.name, z.coords, z.radius or 2.0, {
                name = z.name,
                debugPoly = Config.Debug,
                useZ = true,
            }, {
                options = {
                    {
                        icon = 'fa-solid fa-fire',
                        label = 'Refine Gold',
                        action = function()
                            openRefineUI()
                        end
                    }
                },
                distance = z.radius or 2.0,
            })
        end
    elseif targetSystem == 'ox_target' and GetResourceState('ox_target') == 'started' then
        for _, z in ipairs(Config.RefiningZones or {}) do
            local id = exports.ox_target:addSphereZone({
                coords = z.coords,
                radius = z.radius or 2.0,
                debug = Config.Debug,
                drawSprite = true,
                options = {
                    {
                        name = z.name,
                        icon = 'fa-solid fa-fire',
                        label = 'Refine Gold',
                        onSelect = function()
                            openRefineUI()
                        end,
                    }
                }
            })

            targetZones[#targetZones + 1] = id
        end
    end
end)
