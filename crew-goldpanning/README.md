# Crew Gold Panning (Free Release)

Free gold panning script for the qbcore community, join my discord for more!

## Features
- Gold panning zones with PolyZone + ComboZone
- Gravel washing / sifting loop
- Gold refinery NUI for flakes -> nuggets -> bars
- Configurable rewards, timings, props, items, and map blips
- qb-target or ox_target refinery interaction
- qb-inventory or ox_inventory support
- Optional ox_lib notifications/progress

## Preview COMING SOON

## Supported Setups
### QBCore setup
- qb-core
- PolyZone
- qb-inventory
- qb-target (optional)

### OX setup
- qb-core
- PolyZone
- ox_inventory
- ox_target (optional)
- ox_lib (optional, only if `Config.UseOxLib = true`)

## Config Quick Start
```lua
Config.Inventory = 'qb' -- 'qb' or 'ox'
Config.UseOxLib = false -- set true if using ox_lib progress/notify

Config.Target = {
    System = 'qb-target' -- 'qb-target', 'ox_target', or 'none'
}
```

## Installation
1. Drop `crew-goldpanning` into your `resources` folder.
2. Add this to your `server.cfg`:
   ```cfg
   ensure crew-goldpanning
   ```
3. Set your inventory + target options in `config.lua`.
4. Follow the rest of instructions below
5. Restart the server.

## QB-Core Shared Items With ['']
Add these to `qb-core/shared/items.lua` if you are using qb-inventory.

```lua
['goldpan'] = {
    ['name'] = 'goldpan',
    ['label'] = 'Gold Pan',
    ['weight'] = 1000,
    ['type'] = 'item',
    ['image'] = 'goldpan.png',
    ['unique'] = false,
    ['useable'] = true,
    ['shouldClose'] = true,
    ['description'] = 'Used to pan gravel and search for gold.'
},
['sifter'] = {
    ['name'] = 'sifter',
    ['label'] = 'Gold Sifter',
    ['weight'] = 1000,
    ['type'] = 'item',
    ['image'] = 'sifter.png',
    ['unique'] = false,
    ['useable'] = true,
    ['shouldClose'] = true,
    ['description'] = 'Used to wash gravel for better gold yields.'
},
['mold'] = {
    ['name'] = 'mold',
    ['label'] = 'Ingot Mold',
    ['weight'] = 500,
    ['type'] = 'item',
    ['image'] = 'mold.png',
    ['unique'] = false,
    ['useable'] = false,
    ['shouldClose'] = true,
    ['description'] = 'Required for turning nuggets into bars.'
},
['gravel'] = {
    ['name'] = 'gravel',
    ['label'] = 'Gold-Bearing Gravel',
    ['weight'] = 500,
    ['type'] = 'item',
    ['image'] = 'gravel.png',
    ['unique'] = false,
    ['useable'] = false,
    ['shouldClose'] = true,
    ['description'] = 'Fresh gravel scooped from a river bed.'
},
['goldflakes'] = {
    ['name'] = 'goldflakes',
    ['label'] = 'Gold Flakes',
    ['weight'] = 100,
    ['type'] = 'item',
    ['image'] = 'goldflakes.png',
    ['unique'] = false,
    ['useable'] = false,
    ['shouldClose'] = true,
    ['description'] = 'Tiny flakes of gold ready for refining.'
},
['goldnugget'] = {
    ['name'] = 'goldnugget',
    ['label'] = 'Gold Nugget',
    ['weight'] = 250,
    ['type'] = 'item',
    ['image'] = 'goldnugget.png',
    ['unique'] = false,
    ['useable'] = false,
    ['shouldClose'] = true,
    ['description'] = 'A refined gold nugget.'
},
['gold_bar_sloppy'] = {
    ['name'] = 'gold_bar_sloppy',
    ['label'] = 'Unfinished Gold Bar',
    ['weight'] = 1000,
    ['type'] = 'item',
    ['image'] = 'gold_bar_sloppy.png',
    ['unique'] = false,
    ['useable'] = false,
    ['shouldClose'] = true,
    ['description'] = 'A rough gold bar fresh from the refinery.'
},
```

## QB-Core Shared Items Without ['']
Add these to `qb-core/shared/items.lua` if you are using qb-inventory.

```lua
goldpan = {
    name = 'goldpan',
    label = 'Gold Pan',
    weight = 1000,
    type = 'item',
    image = 'goldpan.png',
    unique = false,
    useable = true,
    shouldClose = true,
    description = 'Used to pan gravel and search for gold.'
},
sifter = {
    name = 'sifter',
    label = 'Gold Sifter',
    weight = 1000,
    type = 'item',
    image = 'sifter.png',
    unique = false,
    useable = true,
    shouldClose = true,
    description = 'Used to wash gravel for better gold yields.'
},
mold = {
    name = 'mold',
    label = 'Ingot Mold',
    weight = 500,
    type = 'item',
    image = 'mold.png',
    unique = false,
    useable = false,
    shouldClose = true,
    description = 'Required for turning nuggets into bars.'
},
gravel = {
    name = 'gravel',
    label = 'Gold-Bearing Gravel',
    weight = 500,
    type = 'item',
    image = 'gravel.png',
    unique = false,
    useable = false,
    shouldClose = true,
    description = 'Fresh gravel scooped from a river bed.'
},
goldflakes = {
    name = 'goldflakes',
    label = 'Gold Flakes',
    weight = 100,
    type = 'item',
    image = 'goldflakes.png',
    unique = false,
    useable = false,
    shouldClose = true,
    description = 'Tiny flakes of gold ready for refining.'
},
goldnugget = {
    name = 'goldnugget',
    label = 'Gold Nugget',
    weight = 250,
    type = 'item',
    image = 'goldnugget.png',
    unique = false,
    useable = false,
    shouldClose = true,
    description = 'A refined gold nugget.'
},
gold_bar_sloppy = {
    name = 'gold_bar_sloppy',
    label = 'Unfinished Gold Bar',
    weight = 1000,
    type = 'item',
    image = 'gold_bar_sloppy.png',
    unique = false,
    useable = false,
    shouldClose = true,
    description = 'A rough gold bar fresh from the refinery.'
},
```

## Ox Inventory Items
Add these to `ox_inventory/data/items.lua` if you are using ox_inventory.

```lua
['goldpan'] = {
    label = 'Gold Pan',
    weight = 1000,
    stack = true,
    close = true,
    description = 'Used to pan gravel and search for gold.',
    client = {
        export = 'crew-goldpanning.UseGoldPan'
    }
},

['sifter'] = {
    label = 'Gold Sifter',
    weight = 1000,
    stack = true,
    close = true,
    description = 'Used to wash gravel for better gold yields.',
    client = {
        export = 'crew-goldpanning.UseSifter'
    }
},

['mold'] = {
    label = 'Ingot Mold',
    weight = 500,
    stack = true,
    close = true,
    description = 'Required for turning nuggets into bars.'
},

['gravel'] = {
    label = 'Gold-Bearing Gravel',
    weight = 500,
    stack = true,
    close = true,
    description = 'Fresh gravel scooped from a river bed.'
},

['goldflakes'] = {
    label = 'Gold Flakes',
    weight = 100,
    stack = true,
    close = true,
    description = 'Tiny flakes of gold ready for refining.'
},

['goldnugget'] = {
    label = 'Gold Nugget',
    weight = 250,
    stack = true,
    close = true,
    description = 'A refined gold nugget.'
},

['gold_bar_sloppy'] = {
    label = 'Unfinished Gold Bar',
    weight = 1000,
    stack = true,
    close = true,
    description = 'A rough gold bar fresh from the refinery.'
},
```

## For Selling head over and get Crew Traders

```lua
["jerrys_pawn"] = {
        label = "Jerry's Pawnshop",
        ped = "a_m_o_genstreet_01",
        coords = vec4(182.48, -1319.06, 29.32, 245.82),
        scenario = "WORLD_HUMAN_COP_IDLES",
        targetLabel = "Sell Items",
        icon = "fas fa-store",

        hours = { open = 8, close = 22 },

        blip = {
            enabled = true,
            sprite = 207,
            color = 17,
            scale = 0.8,
            label = "Jerry's Pawnshop"
        },

        payoutAccount = "cash",

        items = {
            { name = "goldflakes", price = "WTV PRICE YOU WANT" },
            { name = "goldnugget", price = "WTV PRICE YOU WANT" },
            { name = "gold_bar_sloppy", price = "WTV PRICE YOU WANT" },
        }
    },
```

## For Shops to buy items need for gold panning using qb-shops

Add to Config.Locations
```lua
["goldshop"] = {
    label = "Gold Panning Supplies",
    coords = vector4(-594.5, 2090.1, 131.4, 65.0), -- change to your spot
    ped = "mp_m_waremech_01",
    scenario = "WORLD_HUMAN_CLIPBOARD",
    radius = 1.5,
    targetIcon = "fas fa-gem",
    targetLabel = "Open Gold Shop",
    products = Config.Products["goldpanning"],
    showblip = true,
    blipsprite = 618,
    blipcolor = 5,
},
```

Add to Config.Products
```lua
    ['goldpanning'] = {
        { name = 'sifter',      price = 100, amount = 10 },
        { name = 'goldpan',      price = 100, amount = 10 },
        { name = 'mold', price = 600, amount = 10 },
    },
```

## Add images from installimgs to you inventory


## Support
Due to this being a free release im not offering 24/7 support i will help when possible. Join my discord here for more and support!
images for inventory will be added soon
https://discord.gg/PJdjVe5dSv

## Credits
Crew Development
