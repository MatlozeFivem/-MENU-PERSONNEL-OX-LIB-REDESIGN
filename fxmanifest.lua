fx_version 'cerulean'
game 'gta5'
version '1.0.0'


dependencies {
    'es_extended',
    'oxmysql'
}

client_scripts {
    'shared/config.lua',
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua', 
    'shared/config.lua',
    'server/main.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/banner.png'
}
