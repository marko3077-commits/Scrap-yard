
CreateThread(function()
    while true do
        local sleep = 1000

        if Scrap.Active then
            sleep = 0

            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)

            -- PODIZANJE PREDMETA
            if not Scrap.Carrying then
                for _, objectData in pairs(Scrap.Objects) do
                    if objectData.state == 'ground'
                        and DoesEntityExist(objectData.entity) then

                        local objectCoords = GetEntityCoords(
                            objectData.entity
                        )

                        local distance = #(coords - objectCoords)

                        if distance < 2.0 then
                            DrawMarker(
                                2,
                                objectCoords.x,
                                objectCoords.y,
                                objectCoords.z + 0.5,
                                0.0, 0.0, 0.0,
                                0.0, 0.0, 0.0,
                                0.25, 0.25, 0.25,
                                255, 180, 0, 180,
                                false, true, 2, false, nil, nil, false
                            )

                            lib.showTextUI(
                                '[E] Uzmi ' .. objectData.item.label
                            )

                            if IsControlJustPressed(0, 38) then
                                lib.hideTextUI()
                                Scrap.PickupObject(objectData)
                            end

                            break
                        end
                    end
                end
            end

            -- UTOVAR U KAMION
            if Scrap.Carrying and Scrap.CurrentTruck
                and DoesEntityExist(Scrap.CurrentTruck) then

                local truckCoords = GetEntityCoords(
                    Scrap.CurrentTruck
                )

                if #(coords - truckCoords) < Config.Loading.MaxDistance then
                    lib.showTextUI('[E] Utovari predmet u kamion')

                    if IsControlJustPressed(0, 38) then
                        lib.hideTextUI()
                        Scrap.LoadIntoTruck()
                    end
                end
            end

            -- SPUSTANJE PREDMETA
            if Scrap.Carrying then
                if IsControlJustPressed(0, 47) then
                    Scrap.DropObject()
                    lib.hideTextUI()
                end
            end

            -- PRODAJNO MESTO
            local sellCoords = Config.ScrapYard.SellPoint
            local distance = #(coords - sellCoords)

            if distance < 20.0 then
                DrawMarker(
                    Config.ScrapYard.SellMarker.Type,
                    sellCoords.x,
                    sellCoords.y,
                    sellCoords.z - 0.9,
                    0.0, 0.0, 0.0,
                    0.0, 0.0, 0.0,
                    Config.ScrapYard.SellMarker.Scale.x,
                    Config.ScrapYard.SellMarker.Scale.y,
                    Config.ScrapYard.SellMarker.Scale.z,
                    Config.ScrapYard.SellMarker.Color.r,
                    Config.ScrapYard.SellMarker.Color.g,
                    Config.ScrapYard.SellMarker.Color.b,
                    Config.ScrapYard.SellMarker.Color.a,
                    false, true, 2, false, nil, nil, false
                )

                if distance < 3.0 then
                    lib.showTextUI('[E] Prodaj sakupljeni otpad')

                    if IsControlJustPressed(0, 38) then
                        lib.hideTextUI()

                        if Scrap.Carrying then
                            lib.notify({
                                title = 'SCRAP YARD',
                                description = 'Prvo utovari ili spusti predmet.',
                                type = 'error'
                            })
                        elseif #Scrap.Loaded > 0 then
                            TriggerServerEvent(
                                'lab97_scrapyard:server:sell'
                            )
                        else
                            lib.notify({
                                title = 'SCRAP YARD',
                                description = 'Kamion nema robe za prodaju.',
                                type = 'error'
                            })
                        end
                    end
                end
            end
        end

        Wait(sleep)
    end
end)

RegisterNetEvent('lab97_scrapyard:client:sold', function(total)
    for _, objectData in pairs(Scrap.Loaded) do
        if DoesEntityExist(objectData.entity) then
            DeleteEntity(objectData.entity)
        end
    end

    Scrap.Loaded = {}
    Scrap.Cargo = {}

    lib.notify({
        title = 'GTA LAB 97 - SCRAP YARD',
        description = 'Uspešna prodaja! Zaradio si $' .. total,
        type = 'success',
        duration = 8000
    })
end)

RegisterNetEvent('lab97_scrapyard:client:sellFailed', function(message)
    lib.notify({
        title = 'SCRAP YARD',
        description = message,
        type = 'error'
    })
end)

-- G: spustanje predmeta
CreateThread(function()
    while true do
        if Scrap.Carrying then
            DisableControlAction(0, 21, true)

            if IsControlJustPressed(0, 47) then
                Scrap.DropObject()
            end

            Wait(0)
        else
            Wait(500)
        end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        lib.hideTextUI()
    end
end)
