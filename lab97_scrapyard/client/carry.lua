
Scrap.Carrying = nil

function Scrap.PickupObject(objectData)
    if Scrap.Carrying then
        lib.notify({
            title = 'SCRAP YARD',
            description = 'Vec nosis jedan predmet!',
            type = 'error'
        })
        return
    end

    local entity = objectData.entity

    if not DoesEntityExist(entity) then return end

    local ped = PlayerPedId()

    ClearPedTasks(ped)

    FreezeEntityPosition(entity, false)

    local bone = GetPedBoneIndex(
        ped,
        Config.Carry.AttachBone
    )

    AttachEntityToEntity(
        entity,
        ped,
        bone,
        Config.Carry.Position.x,
        Config.Carry.Position.y,
        Config.Carry.Position.z,
        Config.Carry.Rotation.x,
        Config.Carry.Rotation.y,
        Config.Carry.Rotation.z,
        true,
        true,
        false,
        true,
        1,
        true
    )

    objectData.state = 'carried'
    Scrap.Carrying = objectData

    lib.notify({
        title = 'SCRAP YARD',
        description = 'Uzeo si: ' .. objectData.item.label,
        type = 'success'
    })
end

function Scrap.DropObject()
    if not Scrap.Carrying then return end

    local objectData = Scrap.Carrying
    local entity = objectData.entity

    if DoesEntityExist(entity) then
        DetachEntity(entity, true, true)

        local coords = GetEntityCoords(PlayerPedId())

        SetEntityCoords(
            entity,
            coords.x,
            coords.y,
            coords.z - 0.8,
            false,
            false,
            false,
            false
        )

        PlaceObjectOnGroundProperly(entity)
        FreezeEntityPosition(entity, true)
    end

    objectData.state = 'ground'
    Scrap.Carrying = nil

    lib.notify({
        title = 'SCRAP YARD',
        description = 'Predmet je spusten.',
        type = 'inform'
    })
end
