Config = Config or {}

Config.Debug = false

Config.Target = {
    System = 'qb-target', -- 'qb-target', 'ox_target', or 'none'
}

Config.Inventory = 'qb' -- 'qb' or 'ox'
Config.UseOxLib = false -- true = use ox_lib notify/progress when installed

Config.Props = {
    GoldPan = `v_res_mbowl`,
    Sifter  = `v_res_tt_plate01`,
}

Config.Anims = {
    Pan = { dict = 'amb@world_human_bum_wash@male@high@base', anim = 'base', flag = 49 },
    Sift = { dict = 'amb@world_human_bum_wash@male@high@base', anim = 'base', flag = 49 },
}

Config.Items = {
    GoldPan = 'goldpan',
    Sifter = 'sifter',
    Mold = 'mold',
    Gravel = 'gravel',
    Flakes = 'goldflakes',
    Nugget = 'goldnugget',
    Bar = 'gold_bar_sloppy',
}

Config.Timers = {
    PanSeconds = 5,
    SiftSeconds = 8,
    RefineSecondsEach = 4,
}

Config.Rewards = {
    Pan = { GravelMin = 1, GravelMax = 5, FlakeChance = 25, NuggetChance = 8, FlakeMin = 1, FlakeMax = 3, NuggetMin = 1, NuggetMax = 1 },
    Sift = { ConsumeGravel = 6, FlakeChance = 85, NuggetChance = 8, FlakeMin = 3, FlakeMax = 6, NuggetMin = 1, NuggetMax = 3 },
    Refine = { FlakesPerNugget = 6, NuggetsPerBar = 4 }
}

Config.Security = {
    EnableServerZoneChecks = true,
    PanCooldownMs = 4000,
    SiftCooldownMs = 5000,
    RefineCooldownMs = 2000,
}

Config.Blips = {
    Enabled = true,
    ShowIcons = true,
    ShortRange = false,
    RadiusDrawDistance = 600.0,
    Panning  = { enabled = true,  sprite = 618, scale = 0.6, colour = 46, label = 'Gold Panning',  radiusColour = 12, radiusAlpha = 80 },
    Sifting  = { enabled = false, sprite = 365, scale = 0.6, colour = 3,  label = 'Gold Sifting',  radiusColour = 3,  radiusAlpha = 80 },
    Refining = { enabled = true,  sprite = 436, scale = 0.6, colour = 5,  label = 'Gold Refinery', radiusColour = 5,  radiusAlpha = 80 },
}

Config.PolyZones = {
    Panning = {
        {
            name = 'panning_1',
            points = {
                vector2(-1525.5151367188, 1476.333984375),
                vector2(-1530.03515625, 1467.2124023438),
                vector2(-1537.5733642578, 1468.7341308594),
                vector2(-1539.1901855469, 1484.6805419922),
                vector2(-1540.8956298828, 1501.3442382812),
                vector2(-1523.2181396484, 1488.8212890625)
            },
            minZ = 109.87534332275,
            maxZ = 114.77962493896,
            center = vec3(-1532.9, 1484.6, 110.2),
            mapRadius = 70.0,
        },
        {
            name = 'panning_2',
            points = {
                vector2(-578.63525390625, 2926.5185546875),
                vector2(-592.57049560547, 2937.4807128906),
                vector2(-621.78546142578, 2935.9467773438),
                vector2(-656.31951904297, 2915.9741210938),
                vector2(-689.33917236328, 2917.1186523438),
                vector2(-668.38513183594, 2936.9912109375),
                vector2(-609.685546875, 2990.2102050781)
            },
            minZ = 12.0,
            maxZ = 15.0,
            center = vec3(-608.51, 2959.02, 12.76),
            mapRadius = 70.0,
        },
        {
            name = 'panning_3',
            points = {
                vector2(-1420.6527099609, 2188.0339355469),
                vector2(-1420.4921875, 2198.5234375),
                vector2(-1428.4163818359, 2194.9177246094),
                vector2(-1429.9284667969, 2196.9018554688),
                vector2(-1425.2504882812, 2207.1437988281),
                vector2(-1411.4503173828, 2210.0485839844),
                vector2(-1406.7629394531, 2193.1237792969)
            },
            minZ = 22.0,
            maxZ = 26.0,
            center = vec3(-1416.76, 2205.73, 22.5),
            mapRadius = 70.0,
        },
    },

    Sifting = {
        {
            name = 'sifting_1',
            points = {
                vector2(-1525.5151367188, 1476.333984375),
                vector2(-1530.03515625, 1467.2124023438),
                vector2(-1537.5733642578, 1468.7341308594),
                vector2(-1539.1901855469, 1484.6805419922),
                vector2(-1540.8956298828, 1501.3442382812),
                vector2(-1523.2181396484, 1488.8212890625)
            },
            minZ = 109.87534332275,
            maxZ = 114.77962493896,
            center = vec3(-1532.9, 1484.6, 110.2),
            mapRadius = 70.0,
        },
        {
            name = 'sifting_2',
            points = {
                vector2(-578.63525390625, 2926.5185546875),
                vector2(-592.57049560547, 2937.4807128906),
                vector2(-621.78546142578, 2935.9467773438),
                vector2(-656.31951904297, 2915.9741210938),
                vector2(-689.33917236328, 2917.1186523438),
                vector2(-668.38513183594, 2936.9912109375),
                vector2(-609.685546875, 2990.2102050781)
            },
            minZ = 12.0,
            maxZ = 15.0,
            center = vec3(-608.51, 2959.02, 12.76),
            mapRadius = 70.0,
        },
        {
            name = 'sifting_3',
            points = {
                vector2(-1420.6527099609, 2188.0339355469),
                vector2(-1420.4921875, 2198.5234375),
                vector2(-1428.4163818359, 2194.9177246094),
                vector2(-1429.9284667969, 2196.9018554688),
                vector2(-1425.2504882812, 2207.1437988281),
                vector2(-1411.4503173828, 2210.0485839844),
                vector2(-1406.7629394531, 2193.1237792969)
            },
            minZ = 22.0,
            maxZ = 26.0,
            center = vec3(-1416.76, 2205.73, 22.5),
            mapRadius = 70.0,
        },
    }
}

Config.RefiningZones = {
    { name = 'refine_1', coords = vec3(1109.17, -2008.66, 31.04), radius = 2.0 },
}

Config.Text = {
    NotInPanZone = 'You must be at a gold panning spot to use this.',
    NotInSiftZone = 'You must be at a wash/sifting area to use this.',
    NeedPan = 'You need a gold pan.',
    NeedSifter = 'You need a sifter.',
    NeedMold = 'You need an ingot mold.',
    NeedGravel = "You don't have enough gravel to wash.",
    TooFarToRefine = 'You must be at the refinery to do that.',
    SlowDown = 'Slow down a bit.',
    Canceled = 'Canceled.',
    RefiningComplete = 'Refining complete.',
}
