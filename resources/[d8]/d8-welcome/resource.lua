-- d8-welcome: Day8 default resource
name 'd8-welcome'
version '0.3.0'
author 'Steel Hull Studio'
description 'Welcome message and /help'

config 'config.lua'                 -- texts for server owners; defaults in config.default.lua
server_scripts { 'server/*.lua' }
