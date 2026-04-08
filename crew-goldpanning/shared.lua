local QBCore = exports['qb-core']:GetCoreObject()

function HasItem(item, amount)
    amount = amount or 1

    if Config.Inventory == 'ox' and GetResourceState('ox_inventory') == 'started' then
        local count = exports.ox_inventory:Search('count', item) or 0
        return count >= amount
    end

    local PlayerData = QBCore.Functions.GetPlayerData()
    if not PlayerData or not PlayerData.items then return false end

    for _, it in pairs(PlayerData.items) do
        if it and it.name == item and it.amount and it.amount >= amount then
            return true
        end
    end
    return false
end
