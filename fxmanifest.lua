fx_version 'cerulean'
game 'gta5'

author 'DowntownCabCo'
description 'Downtown Cab Co - Script Taxi FiveM (ESX)'
version '1.1.0'

shared_scripts {
    '@es_extended/imports.lua',
    'shared/config.lua'
}

client_scripts {
    'client/main.lua',
    'client/pda.lua',
    'client/taximeter.lua',
    'client/npc.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/css/style.css',
    'html/js/app.js',
    'html/js/taximeter.js',
    'html/js/drag.js'
}

dependencies {
    'es_extended',
    'oxmysql'
}
