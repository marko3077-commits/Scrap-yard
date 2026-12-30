
function ScrapRewardPlayer(src, total, materials)
    local player = exports.qbx_core:GetPlayer(src)

    if not player then
        print('[SCRAP YARD] Igrac nije pronadjen.')
        return false
    end

    local payment = Config.Selling.Payment or 'cash'

    local success = player.Functions.AddMoney(
        payment,
        total,
        'lab97-scrapyard-sale'
    )

    if not success then
        print('[SCRAP YARD] Greska prilikom isplate.')
        return false
    end

    -- Materijale dodajemo tek kada potvrdimo
    -- njihove tacne nazive u ox_inventory.
    if Config.Selling.PayMaterials then
        for material, amount in pairs(materials) do
            local inventoryItem = Config.MaterialItems
                and Config.MaterialItems[material]

            if inventoryItem then
                local added = exports.ox_inventory:AddItem(
                    src,
                    inventoryItem,
                    amount
                )

                if not added then
                    print(('[SCRAP YARD] Materijal nije dodat: %s'):format(
                        inventoryItem
                    ))
                end
            end
        end
    end

    return true
end
