
Scrap.Loaded = Scrap.Loaded or {}
Scrap.Cargo = Scrap.Cargo or {}
Scrap.CurrentTruck = nil
Scrap.TruckCapacity = 0

RegisterCommand('scraptruck', function()
    local ped = PlayerPedId()
    local coords = GetOffsetFromEntityInWorldCoords(
        ped, 0.0, 5.0, 0.0
    )

    local truckConfig = Config.Trucks[1]
    local model = Scrap.LoadModel(truckConfig.model)

    if not model then
        lib.notify({
            title = 'SCRAP YARD',
            description = 'Kamion nije mogao da se ucita.',
            type = 'error'
        })
        return
    end

    local vehicle = CreateVehicle(
        model,
        coords.x,
        coords.y,
        coords.z,
        GetEntityHeading(ped),
        true,
        false
    )

    SetEntityAsMissionEntity(vehicle, true, true)
    SetVehicleOnGroundProperly(vehicle)
    SetVehicleEngineOn(vehicle, true, true, false)
    SetVehicleDoorsLocked(vehicle, 1)

    Scrap.CurrentTruck = vehicle
    Scrap.TruckCapacity = truckConfig.capacity
    Scrap.Loaded = {}
    Scrap.Cargo = {}

    SetModelAsNoLongerNeeded(model)

    lib.notify({
        title = 'SCRAP YARD',
        description = truckConfig.label .. ' je spreman.',
        type = 'success'
    })
end, false)

function Scrap.LoadIntoTruck()
    if not Scrap.Carrying then
        lib.notify({
            title = 'SCRAP YARD',
            description = 'Prvo uzmi predmet u ruke.',
            type = 'error'
        })
        return
    end

    local vehicle = Scrap.CurrentTruck

    if not vehicle or not DoesEntityExist(vehicle) then
        lib.notify({
            title = 'SCRAP YARD',
            description = 'Prvo napravi kamion komandom /scraptruck.',
            type = 'error'
        })
        return
    end

    local playerCoords = GetEntityCoords(PlayerPedId())
    local truckCoords = GetEntityCoords(vehicle)

    if #(playerCoords - truckCoords) > Config.Loading.MaxDistance then
        lib.notify({
            title = 'SCRAP YARD',
            description = 'Kamion je predaleko.',
            type = 'error'
        })
        return
    end

    if #Scrap.Loaded >= Scrap.TruckCapacity then
        lib.notify({
            title = 'SCRAP YARD',
            description = 'Kamion je pun!',
            type = 'error'
        })
        return
    end

    local objectData = Scrap.Carrying
    local entity = objectData.entity

    if not DoesEntityExist(entity) then return end

    DetachEntity(entity, true, true)

    local slot = #Scrap.Cargo
    local column = slot % 3
    local row = math.floor(slot / 3) % 3
    local layer = math.floor(slot / 9)

    local x = -0.65 + column * 0.65
    local y = -1.2 + row * 0.8
    local z = 0.65 + layer * 0.65

    AttachEntityToEntity(
        entity,
        vehicle,
        0,
        x,
        y,
        z,
        0.0,
        0.0,
        0.0,
        false,
        false,
        true,
        false,
        2,
        true
    )

    objectData.state = 'loaded'

    table.insert(Scrap.Loaded, objectData)
    table.insert(Scrap.Cargo, entity)

    Scrap.Carrying = nil

    TriggerServerEvent(
        'lab97_scrapyard:server:loadItem',
        objectData.itemIndex
    )

    lib.notify({
        title = 'SCRAP YARD',
        description = 'Predmet je utovaren! (' ..
            #Scrap.Loaded .. '/' .. Scrap.TruckCapacity .. ')',
        type = 'success'
    })
end
