fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Crew Development'
description 'Gold Panning + Sifting + Refining system for QBCore (qb-target / ox_target, qb-inventory / ox_inventory ready)'
version '1.5.0'

ui_page 'html/index.html'

shared_scripts {
    '@qb-core/shared/locale.lua',
    'config.lua',
    'shared.lua',
}

client_scripts {
    '@PolyZone/client.lua',
    '@PolyZone/ComboZone.lua',
    'client/main.lua',
}

server_scripts {
    'server/main.lua',
}

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
}

dependencies {
    'qb-core',
    'PolyZone',
}
