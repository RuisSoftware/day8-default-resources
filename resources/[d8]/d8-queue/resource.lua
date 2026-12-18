-- d8-queue: Day8 default resource
name 'd8-queue'
version '0.1.1'
author 'Steel Hull Studio'
description 'A queue for a full server: priority by permission, a place in line on the loading screen'

config 'config.lua'                 -- slots, priority and texts for server owners; defaults in config.default.lua
server_scripts { 'server/*.lua' }
