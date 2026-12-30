
Scrap.Objects = Scrap.Objects or {}

function Scrap.CreateObjects(coords)
    Scrap.Objects = {}

    for i, item in ipairs(Config.Items) do
        local model = Scrap.LoadModel(item.prop)

        if model then
            local angle = (i / #Config.Items) * math.pi * 2
            local distance = 2.0 + (i % 2) * 0.8

            local x = coords.x + math.cos(angle) * distance
            local y = coords.y + math.sin(angle) * distance
            local z = coords.z

            local object = CreateObject(
                model,
                x,
                y,
                z,
                false,
                false,
                false
            )

            SetEntityAsMissionEntity(object, true, true)
            PlaceObjectOnGroundProperly(object)
            FreezeEntityPosition(object, true)

            table.insert(Scrap.Objects, {
                entity = object,
                itemIndex = i,
                item = item,
                state = 'ground'
            })

            SetModelAsNoLongerNeeded(model)
        end
    end

    print('[SCRAP YARD] Predmeti stvoreni: ' .. #Scrap.Objects)
end

function Scrap.DeleteObject(object)
    if object and DoesEntityExist(object) then
        SetEntityAsMissionEntity(object, true, true)
        DeleteEntity(object)
    end
end
