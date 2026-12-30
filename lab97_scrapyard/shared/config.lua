
Config = {}

-- ==========================================
-- GTA LAB 97 - SCRAP YARD
-- GLAVNA PODESAVANJA
-- ==========================================

Config.Debug = true

-- Komande
Config.Commands = {
    Test = 'scraptest',
    Stop = 'scrapstop'
}

-- ==========================================
-- NPC PODESAVANJA
-- ==========================================

Config.NPC = {
    Model = 's_m_y_garbage',
    Scenario = 'WORLD_HUMAN_STAND_IMPATIENT',
    Whistle = true,
    ShowDonorName = true,
    Blip = true,
    BlipSprite = 478,
    BlipColour = 5,
    BlipScale = 0.85,
    SpawnDistance = 25.0,
    Lifetime = 300
}

-- ==========================================
-- LOKACIJA SCRAP YARD-A
-- PRIVREMENE KOORDINATE
-- ==========================================

Config.ScrapYard = {
    Center = vector3(2340.0, 3125.0, 48.2),

    SellPoint = vector3(2350.0, 3120.0, 48.2),

    Parking = vector4(2335.0, 3110.0, 48.2, 90.0),

    SellMarker = {
        Type = 1,
        Scale = vector3(3.0, 3.0, 1.0),
        Color = { r = 255, g = 180, b = 0, a = 150 }
    }
}

-- ==========================================
-- KAMIONI
-- ==========================================

Config.Trucks = {
    {
        label = 'Mali kamion',
        model = 'benson',
        capacity = 15
    },
    {
        label = 'Teretni kamion',
        model = 'mule',
        capacity = 25
    },
    {
        label = 'Pickup',
        model = 'bobcatxl',
        capacity = 10
    }
}

-- ==========================================
-- PREDMETI / OTPAD
-- ==========================================

Config.Items = {

    {
        label = 'Stari bicikl',
        prop = 'prop_bicycle_01',
        material = 'iron',
        amount = 5,
        price = 2500,
        size = 'large'
    },

    {
        label = 'Metalno bure',
        prop = 'prop_barrel_02a',
        material = 'iron',
        amount = 3,
        price = 1800,
        size = 'large'
    },

    {
        label = 'Akumulator',
        prop = 'prop_car_battery_01',
        material = 'iron',
        amount = 2,
        price = 1200,
        size = 'small'
    },

    {
        label = 'Bakarni kablovi',
        prop = 'prop_cablespool_01a',
        material = 'copper',
        amount = 5,
        price = 4500,
        size = 'medium'
    },

    {
        label = 'Plastične boce',
        prop = 'prop_cs_bottle_opener',
        material = 'plastic',
        amount = 5,
        price = 150,
        size = 'small'
    },

    {
        label = 'Metalni otpad',
        prop = 'prop_rub_scrap_06',
        material = 'iron',
        amount = 8,
        price = 3000,
        size = 'medium'
    },

    {
        label = 'Automobilski delovi',
        prop = 'prop_car_engine_01',
        material = 'iron',
        amount = 10,
        price = 15000,
        size = 'large'
    }
}

-- ==========================================
-- FIZICKO NOSENJE
-- ==========================================

Config.Carry = {
    Enabled = true,

    Control = 38, -- E

    DisableSprint = true,

    

    Position = vector3(0.12, 0.02, -0.02),

    Rotation = vector3(-90.0, 0.0, 0.0)
}

-- ==========================================
-- UTOVAR U KAMION
-- ==========================================

Config.Loading = {
    Enabled = true,

    Control = 38, -- E

    MaxDistance = 4.0,

    RemovePropAfterLoading = true
}

-- ==========================================
-- PRODAJA
-- ==========================================

Config.Selling = {
    Enabled = true,

    Payment = 'cash',

    RequireTruck = true,

    RemoveLoadedObjects = true,

    PayMaterials = false
}

-- ==========================================
-- TESTIRANJE
-- ==========================================

Config.Test = {
    Enabled = true,

    SpawnNPC = true,

    SpawnObjects = true,

    DefaultDonor = 'TikTok_Test'
}
