-- d8-welcome: greets players and answers /help.
-- Server owners change the texts with convars in day8.cfg:
--   set d8_welcome "Welcome to my server!"
--   set d8_help "Rules: be nice. Discord: ..."

local function welcomeText()
    return GetConvar('d8_welcome', 'Welcome to ' .. GetConvar('sv_hostname', 'this Day8 server') .. '!')
end

AddEventHandler('playerSpawned', function(player, respawnType)
    if respawnType == 'JoinMultiplayer' or respawnType == 'EnterMultiplayer' then
        SendChatMessage(player.source, '[e8c08a]' .. welcomeText() .. ' Type /help for help.[-]')
    end
end)

RegisterCommand('help', function(source)
    SendChatMessage(source, '[e8c08a]' .. GetConvar('d8_help', 'This is a Day8 server. Servers, forum and help: day8.steelhullstudio.nl') .. '[-]')
end)
