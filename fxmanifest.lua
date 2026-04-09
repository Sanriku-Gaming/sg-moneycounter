fx_version 'cerulean'
game 'gta5'

name 'Money Counter'
author 'Nicky'
description 'Money counter to stack marked bills'
version '1.0.0'

client_scripts {
	'client/client.lua',
}

server_scripts {
	'server/server.lua',
	'server/webhooks.lua',
}

shared_scripts {
  '@qb-core/shared/locale.lua',
  'locales/en.lua',
	'config.lua'
}

--[[ escrow_ignore {
  'config.lua',
  'client/*.lua',
  'server/webhooks.lua',
  'locales/*.lua',
} ]]

lua54 'yes'