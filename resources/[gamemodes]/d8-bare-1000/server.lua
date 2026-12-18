-- d8-bare-1000: maximum-FPS, minimum-bandwidth Navezgane walking server for 1000-player scale testing (A6).
-- gamemode 'blank' already disables zombies, animals, traders, sleepers, bloodmoon and loot in C#.
-- Here we also disable every remaining vanilla UI/gameplay system and enable OneSync spatial sync (160 m).

local disableSystems = {
    'hud', 'menus', 'challenges', 'tutorial',
    'inventory', 'crafting', 'workstations', 'skills',
    'character', 'quests', 'map', 'players',
    'xp', 'books', 'party', 'loot',
    'survival', 'buffs', 'weather',
}

for _, sys in ipairs(disableSystems) do
    SetWorldSystem(sys, false)
end

SetSyncRange(160)
print('[d8-bare-1000] active: all vanilla systems OFF in C#, OneSync syncRange=160m')

RegisterCommand('perf', function(source)
    SendChatMessage(source, string.format('[80ff80]d8-bare-1000: %d player(s) online | syncRange=%dm[-]', #GetPlayers(), GetSyncRange()))
end, false)
