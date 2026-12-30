
Scrap = Scrap or {}

Scrap.Active = false
Scrap.NPC = nil
Scrap.DonorName = nil
Scrap.NPCBlip = nil
Scrap.Objects = Scrap.Objects or {}
Scrap.Loaded = Scrap.Loaded or {}
Scrap.Cargo = Scrap.Cargo or {}

-- =========================================
-- KOMANDE
-- =========================================

RegisterCommand(Config.Commands.Test, function()
    if Scrap.Active then
        lib.notify({
            title = 'SCRAP YARD',
            description = 'Test sistem je vec aktivan.',
            type = 'warning'
        })
        return
    end

    Scrap.SpawnTest()
end, false)

RegisterCommand(Config.Commands.Stop, function()
    Scrap.Stop()
end, false)

-- =========================================
-- TEST POKRETANJE
-- =========================================

function Scrap.SpawnTest()
    local player = PlayerPedId()
    local heading = GetEntityHeading(player)

    local spawnCoords = GetOffsetFromEntityInWorldCoords(
        player,
        0.0,
        7.0,
        0.0
    )

    Scrap.Active = true
    Scrap.DonorName = Config.Test.DefaultDonor

    Scrap.CreateNPC(
        spawnCoords,
        heading + 180.0,
        Scrap.DonorName
    )

    Scrap.CreateObjects(spawnCoords)

    lib.notify({
        title = 'GTA LAB 97',
        description = 'Scrap Yard test je pokrenut!',
        type = 'success'
    })
end

-- =========================================
-- ZAUSTAVLJANJE SISTEMA
-- =========================================

function Scrap.Stop()
    Scrap.Active = false

    if Scrap.NPC and DoesEntityExist(Scrap.NPC) then
        DeleteEntity(Scrap.NPC)
    end

    Scrap.NPC = nil

    if Scrap.NPCBlip then
        RemoveBlip(Scrap.NPCBlip)
        Scrap.NPCBlip = nil
    end

    if Scrap.Objects then
        for _, object in pairs(Scrap.Objects) do
            if object.entity and DoesEntityExist(object.entity) then
                DeleteEntity(object.entity)
            end
        end
    end

    Scrap.Objects = {}
    Scrap.Loaded = {}
    Scrap.Carrying = nil

    if Scrap.Cargo then
        for _, entity in pairs(Scrap.Cargo) do
            if DoesEntityExist(entity) then
                DeleteEntity(entity)
            end
        end
    end

    Scrap.Cargo = {}

    lib.notify({
        title = 'GTA LAB 97',
        description = 'Scrap Yard je zaustavljen.',
        type = 'inform'
    })
end

-- =========================================
-- UCITAVANJE MODELA
-- =========================================

function Scrap.LoadModel(model)
    local hash = type(model) == 'number' and model or joaat(model)

    if not IsModelInCdimage(hash) then
        print('[SCRAP YARD] Model ne postoji: ' .. tostring(model))
        return nil
    end

    RequestModel(hash)

    local timeout = GetGameTimer() + 10000

    while not HasModelLoaded(hash) do
        Wait(50)

        if GetGameTimer() > timeout then
            print('[SCRAP YARD] Timeout pri ucitavanju modela: ' .. tostring(model))
            return nil
        end
    end

    return hash
end

-- =========================================
-- KREIRANJE NPC-A
-- =========================================

function Scrap.CreateNPC(coords, heading, donor)
    local model = Scrap.LoadModel(Config.NPC.Model)

    if not model then
        print('[SCRAP YARD] NPC model nije ucitan.')
        return
    end

    -- Obrisi prethodnog NPC-a
    if Scrap.NPC and DoesEntityExist(Scrap.NPC) then
        DeleteEntity(Scrap.NPC)
    end

    if Scrap.NPCBlip then
        RemoveBlip(Scrap.NPCBlip)
        Scrap.NPCBlip = nil
    end

    local x = coords.x
    local y = coords.y
    local z = coords.z
    local groundZ = z
    local groundFound = false

    -- Zahtev za ucitavanje kolizije
    RequestCollisionAtCoord(x, y, z)

    -- Pokusaj pronalaska visine zemlje
    for i = 1, 50 do
        local found, resultZ = GetGroundZFor_3dCoord(
            x,
            y,
            z + 100.0,
            false
        )

        if found then
            groundZ = resultZ
            groundFound = true
            break
        end

        RequestCollisionAtCoord(x, y, z)
        Wait(100)
    end

    if not groundFound then
        print('[SCRAP YARD] Nije pronadjena visina zemlje. Koristi se originalna Z koordinata.')
    end

    -- Kreiranje NPC-a
    local ped = CreatePed(
        4,
        model,
        x,
        y,
        groundZ + 1.0,
        heading,
        false,
        true
    )

    if not DoesEntityExist(ped) then
        SetModelAsNoLongerNeeded(model)
        print('[SCRAP YARD] NPC nije kreiran!')
        return
    end

    -- Postavljanje NPC-a na izracunatu poziciju
    SetEntityCollision(ped, true, true)

    SetEntityCoordsNoOffset(
        ped,
        x,
        y,
        groundZ,
        false,
        false,
        false
    )

    SetEntityHeading(ped, heading)

    SetEntityAsMissionEntity(ped, true, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetEntityInvincible(ped, true)

    -- Animacija NPC-a
    TaskStartScenarioInPlace(
        ped,
        Config.NPC.Scenario,
        0,
        true
    )

    Wait(500)

    FreezeEntityPosition(ped, true)

    Scrap.NPC = ped
    Scrap.DonorName = donor

    -- Blip na mapi
    if Config.NPC.Blip then
        Scrap.NPCBlip = AddBlipForEntity(ped)

        SetBlipSprite(Scrap.NPCBlip, Config.NPC.BlipSprite)
        SetBlipColour(Scrap.NPCBlip, Config.NPC.BlipColour)
        SetBlipScale(Scrap.NPCBlip, Config.NPC.BlipScale)
        SetBlipAsShortRange(Scrap.NPCBlip, false)

        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString('TikTok donator - ' .. tostring(donor))
        EndTextCommandSetBlipName(Scrap.NPCBlip)
    end

    -- Zvizdanje NPC-a
    if Config.NPC.Whistle then
        CreateThread(function()
            Wait(1500)

            if DoesEntityExist(ped) then
                PlayAmbientSpeech1(
                    ped,
                    'WHISTLE',
                    'SPEECH_PARAMS_FORCE'
                )
            end
        end)
    end

    SetModelAsNoLongerNeeded(model)

    print(('[SCRAP YARD] NPC kreiran na Z koordinati: %.2f'):format(groundZ))
end

-- =========================================
-- PRIKAZ TIKTOK IMENA
-- =========================================

function Scrap.DrawDonorName()
    if not Scrap.NPC or not DoesEntityExist(Scrap.NPC) then
        return
    end

    local coords = GetEntityCoords(Scrap.NPC)

    local success, x, y = World3dToScreen2d(
        coords.x,
        coords.y,
        coords.z + 1.15
    )

    if not success then
        return
    end

    SetTextScale(0.38, 0.38)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextCentre(true)
    SetTextColour(255, 220, 50, 255)
    SetTextOutline()

    BeginTextCommandDisplayText('STRING')

    AddTextComponentString(
        'TikTok: @' .. tostring(Scrap.DonorName or 'Unknown')
    )

    EndTextCommandDisplayText(x, y)
end

-- =========================================
-- THREAD ZA PRIKAZ IMENA
-- =========================================

CreateThread(function()
    while true do
        if Scrap.Active and Scrap.NPC and DoesEntityExist(Scrap.NPC) then
            Wait(0)
            Scrap.DrawDonorName()
        else
            Wait(1000)
        end
    end
end)

-- =========================================
-- CISCENJE PRI GASENJU RESURSA
-- =========================================

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        Scrap.Stop()
    end
end)
