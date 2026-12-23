fx_version 'cerulean'
game 'gta5'
name 'rsg-customs'
author 'RexShack'
version '1.0.1'
repository 'https://github.com/Rexshack-FiveM/rsg-customs'
description 'RSG car customs for FiveM for GTA V Enhanced: six customs shops with previews on your own car, and two drive-through car washes'
shared_scripts { '@rsg-core/shared/locale.lua', '@rsg-core/shared/callback.lua', 'shared/config.lua', 'shared/parts.lua', 'shared/locations.lua' }
client_scripts { 'client/build.lua', 'client/catalogue.lua', 'client/shop.lua', 'client/wash.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', '@rsg-core/shared/economy.lua', 'server/main.lua', 'server/wash.lua' }
ui_page 'html/index.html'
files { 'html/*', 'locales/*.json' }
dependencies { 'rsg-core', 'oxmysql', 'rsg-dealership' }
