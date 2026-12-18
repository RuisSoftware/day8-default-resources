-- d8-queue: a line for a full server, on top of playerConnecting deferrals. Settings: config.lua (see config.default.lua).
-- Waiting players stay in the game's login with their place in line on the loading screen; when a slot frees up the
-- first one in line goes on. A let-in player keeps their slot until they are in the world (or leave).

local queue = {}      -- waiting players, in order: { source, name, key, prio, rejoin, since, seq, deferrals }
local letIn = {}      -- source -> when they were let in; holds their slot until they show up in GetPlayers()
local leftAt = {}     -- steam id -> when they left the world (RejoinGrace)
local slots, reserved = 1, 0
local seq = 0

local function fill(text, vars)
    return (tostring(text or ''):gsub('{(%w+)}', function(k) return vars[k] ~= nil and tostring(vars[k]) or '{' .. k .. '}' end))
end

local function waited(ms)
    local s = math.floor(ms / 1000)
    if s < 60 then return s .. ' s' end
    if s < 3600 then return string.format('%d:%02d', math.floor(s / 60), s % 60) end
    return string.format('%d:%02d:%02d', math.floor(s / 3600), math.floor(s / 60) % 60, s % 60)
end

local function settle()
    local max = GetConvarInt('sv_maxclients', 0)
    local want = tonumber(Config.Slots) or 0
    if want > 0 then
        slots = want
        if max > 0 and slots >= max then
            print(('Slots is %d but sv_maxclients is %d: the game turns players away as "server full" before they reach the queue. Set sv_maxclients higher, e.g. %d for %d places in the queue.'):format(slots, max, slots + 10, 10))
        end
    elseif max > 0 then
        slots = math.max(1, max - math.max(0, tonumber(Config.QueueSize) or 0))
    else
        slots = 8
    end
    reserved = math.max(0, math.min(slots - 1, tonumber(Config.ReservedSlots) or 0))
    local listed = rawget(_G, 'SetListedMaxPlayers')
    if listed then listed(slots) end
    print(('%d players in the world%s, %d places to wait (sv_maxclients %d)'):format(slots, reserved > 0 and (' (' .. reserved .. ' kept for priority)') or '', math.max(0, max - slots), max))
end

local function priorityOf(source)
    local best = 0
    for ace, value in pairs(Config.Priority or {}) do
        local n = tonumber(value) or 0
        if n > best and IsPlayerAceAllowed(source, ace) then best = n end
    end
    return best
end

local function before(a, b)
    if a.rejoin ~= b.rejoin then return a.rejoin end
    if a.prio ~= b.prio then return a.prio > b.prio end
    return a.seq < b.seq
end

-- Players in the world plus those let in who are still logging in.
local function used()
    local inWorld, n = {}, 0
    for _, src in ipairs(GetPlayers()) do inWorld[src] = true; n = n + 1 end
    local now = GetGameTimer()
    for src, at in pairs(letIn) do
        if inWorld[src] or now - at > 120000 then letIn[src] = nil else n = n + 1 end
    end
    return n
end

local function fits(prio, n)
    return n < (prio > 0 and slots or slots - reserved)
end

local function refresh()
    local now = GetGameTimer()
    for i = #queue, 1, -1 do
        if not queue[i].deferrals.active() then table.remove(queue, i) end
    end
    local n, i = used(), 1
    while i <= #queue do
        local e = queue[i]
        if fits(e.prio, n) then
            table.remove(queue, i)
            letIn[e.source] = now
            n = n + 1
            print(('%s goes in after waiting %s'):format(e.name, waited(now - e.since)))
            e.deferrals.done()
        else
            i = i + 1
        end
    end
    for pos, e in ipairs(queue) do
        local text = e.rejoin and Config.Text.Rejoin or (e.prio > 0 and Config.Text.Priority or Config.Text.Waiting)
        e.deferrals.update(fill(text, { pos = pos, total = #queue, time = waited(now - e.since) }))
    end
end

local function tick()
    if #queue > 0 then refresh() end
    local now = GetGameTimer()
    for key, at in pairs(leftAt) do
        if now - at > (tonumber(Config.RejoinGrace) or 0) * 1000 then leftAt[key] = nil end
    end
    SetTimeout(math.max(500, tonumber(Config.UpdateEvery) or 2000), tick)
end

AddEventHandler('playerConnecting', function(player, deferrals)
    local key = player.steamId or ('source:' .. player.source)
    local rejoin = leftAt[key] ~= nil
    leftAt[key] = nil
    seq = seq + 1
    local entry = { source = player.source, name = player.name, key = key, prio = priorityOf(player.source), rejoin = rejoin, since = GetGameTimer(), seq = seq, deferrals = deferrals }
    local ahead = 0
    for _, e in ipairs(queue) do if before(e, entry) then ahead = ahead + 1 end end
    if ahead == 0 and fits(entry.prio, used()) then
        letIn[player.source] = GetGameTimer()
        return
    end
    deferrals.defer()
    table.insert(queue, entry)
    table.sort(queue, before)
    print(('%s waits in the queue (%d waiting%s)'):format(player.name, #queue, entry.rejoin and ', rejoining' or (entry.prio > 0 and ', priority ' .. entry.prio or '')))
    refresh()
end)

AddEventHandler('playerDropped', function(player, reason)
    letIn[player.source] = nil
    if reason == 'disconnect' and player.entityId ~= -1 and player.steamId and (tonumber(Config.RejoinGrace) or 0) > 0 then
        leftAt[player.steamId] = GetGameTimer()
    end
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for _, e in ipairs(queue) do e.deferrals.done(Config.Text.Restarted) end
    queue = {}
end)

RegisterCommand('queue', function(source)
    local lines = { ('Queue: %d waiting, %d of %d slots used (%d kept for priority)'):format(#queue, used(), slots, reserved) }
    local now = GetGameTimer()
    for pos, e in ipairs(queue) do
        lines[#lines + 1] = ('%d. %s%s, waiting %s'):format(pos, e.name, e.rejoin and ' (rejoin)' or (e.prio > 0 and (' (priority ' .. e.prio .. ')') or ''), waited(now - e.since))
    end
    for _, line in ipairs(lines) do
        if source == 0 then print(line) else SendChatMessage(source, line) end
    end
end, true)

exports('GetQueue', function()
    local list = {}
    for pos, e in ipairs(queue) do list[pos] = { source = e.source, name = e.name, priority = e.prio, rejoin = e.rejoin } end
    return { waiting = #queue, slots = slots, reserved = reserved, used = used(), players = list }
end)

settle()
tick()
