
fx_version 'cerulean'
game 'gta5'

author 'GTA LAB 97'
description 'GTA LAB 97 - Scrap Yard'
version '1.0.0'

lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua'
}

client_scripts {
    'client/main.lua',
    'client/objects.lua',
    'client/carry.lua',
    'client/truck.lua',
    'client/interaction.lua'
}

server_scripts {
    'server/main.lua',
    'server/rewards.lua',
    'server/tiktok.lua'
}

ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/style.css',
    'ui/app.js'
}

dependencies {
    'qbx_core',
    'ox_lib',
    'ox_inventory'
}
