fx_version 'cerulean'
game 'gta5'

author 'SpongeBob'
description 'Headtag menu by spongebob :)'
version '1.0.0'

shared_script '@ox_lib/init.lua'

client_scripts {
    'client.lua'
}

server_scripts {
    'server.lua',
    'config.lua'
}
