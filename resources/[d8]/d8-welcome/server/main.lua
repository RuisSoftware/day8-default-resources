-- d8-welcome: greets players and answers /help. Texts: Config in config.lua (see config.default.lua).

local function welcomeText()
    if Config.Welcome ~= '' then return Config.Welcome end
    return 'Welcome to ' .. GetConvar('sv_hostname', 'this Day8 server') .. '!'
end

AddEventHandler('playerSpawned', function(player, respawnType)
    if respawnType == 'JoinMultiplayer' or respawnType == 'EnterMultiplayer' then
        SendChatMessage(player.source, '[e8c08a]' .. welcomeText() .. ' Type /help for help.[-]')
    end
end)

RegisterCommand('help', function(source)
    SendChatMessage(source, '[e8c08a]' .. Config.Help .. '[-]')
end)
