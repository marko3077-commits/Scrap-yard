
local PlayerLoads = {}

RegisterNetEvent('lab97_scrapyard:server:loadItem', function(itemIndex)
    local src = source

    if type(itemIndex) ~= 'number' then return end

    itemIndex = math.floor(itemIndex)

    if not Config.Items[itemIndex] then return end

    PlayerLoads[src] = PlayerLoads[src] or {}

    if #PlayerLoads[src] >= 25 then
        return
    end

    table.insert(PlayerLoads[src], itemIndex)

    print(('[SCRAP YARD] Igrac %s utovario: %s'):format(
        src,
        Config.Items[itemIndex].label
    ))
end)

RegisterNetEvent('lab97_scrapyard:server:sell', function()
    local src = source
    local items = PlayerLoads[src]

    if not items or #items == 0 then
        TriggerClientEvent(
            'lab97_scrapyard:client:sellFailed',
            src,
            'Nemate robu za prodaju.'
        )
        return
    end

    if not Config.Selling.Enabled then return end

    local total = 0
    local materials = {}

    for _, itemIndex in ipairs(items) do
        local item = Config.Items[itemIndex]

        if item then
            total = total + item.price

            materials[item.material] =
                (materials[item.material] or 0) + item.amount
        end
    end

    if total <= 0 then return end

    local success = ScrapRewardPlayer(src, total, materials)

    if not success then
        TriggerClientEvent(
            'lab97_scrapyard:client:sellFailed',
            src,
            'Isplata nije uspela. Roba je sacuvana.'
        )
        return
    end

    PlayerLoads[src] = {}

    TriggerClientEvent(
        'lab97_scrapyard:client:sold',
        src,
        total
    )

    print(('[SCRAP YARD] Igrac %s prodao robu za $%s'):format(
        src,
        total
    ))
end)

AddEventHandler('playerDropped', function()
    PlayerLoads[source] = nil
end)
