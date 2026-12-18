-- d8-queue: default settings.
-- Server owners: change these in config.lua (Day8 makes it from this file on the first start, and updates never
-- overwrite it), or set one value in day8.cfg:  d8-queue.Slots 32
--
-- How it works: the game turns players away as "server full" at its own limit (sv_maxclients in day8.cfg, or
-- ServerMaxPlayerCount in serverconfig.xml) before any resource sees them, and players waiting in this queue count
-- toward that limit. So the queue keeps the real limit (Slots) and sv_maxclients must be higher:
-- Slots 32 with sv_maxclients 48 lets 32 players play and 16 wait.
Config = {
    -- Players in the world at the same time. 0 = sv_maxclients minus QueueSize.
    Slots = 0,
    -- With Slots 0: how many of the sv_maxclients places are kept for waiting players.
    QueueSize = 10,
    -- Slots only players with priority may take, so staff and VIPs get in on a busy server. 0 = none.
    ReservedSlots = 0,
    -- Players with one of these permissions go ahead in the line; a higher number goes further ahead.
    -- Give them in day8.cfg, e.g.:  add_ace group.vip queue.priority.vip allow
    -- Server admins (permission level 0) have every permission, so they go first.
    Priority = {
        ['queue.priority.staff'] = 100,
        ['queue.priority.vip'] = 10,
    },
    -- A player who left the world (a crash, a lost connection) and comes back within this many seconds goes to the
    -- front of the line. 0 = off.
    RejoinGrace = 180,
    -- How often the line moves and the texts are refreshed, in milliseconds.
    UpdateEvery = 2000,
    -- Texts on the loading screen. {pos} = place in the line, {total} = players waiting, {time} = time waited.
    Text = {
        Waiting = 'The server is full. You are {pos} of {total} in the queue. Waiting {time}.',
        Priority = 'The server is full. You are {pos} of {total} in the queue, with priority. Waiting {time}.',
        Rejoin = 'Welcome back. You are {pos} of {total} in the queue, at the front. Waiting {time}.',
        Restarted = 'The queue restarted. Please join again.',
    },
}
