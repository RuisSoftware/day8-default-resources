local open = false

SetNuiFocus(false, false)

local function close()
    if not open then return end
    open = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

RegisterNetEvent('d8-admin:show', function(payload)
    if type(payload) ~= 'table' then return end
    payload.action = 'show'
    payload.modes = GetPlayerModes() or {}
    SendNUIMessage(payload)
    if not open then
        open = true
        SetNuiFocus(true, true)
    end
end)

RegisterNetEvent('d8-admin:mode', function(mode, on)
    local ok = pcall(SetPlayerMode, mode, on == true)
    if ok and open then SendNUIMessage({ action = 'modes', modes = GetPlayerModes() or {} }) end
end)

RegisterNetEvent('d8-admin:heal', function()
    HealPlayer()
    Notify('You were healed.', { type = 'success' })
end)

RegisterNUICallback('act', function(d, cb)
    if type(d) == 'table' and type(d.action) == 'string' then
        TriggerServerEvent('d8-admin:act', d.action, tonumber(d.target) or 0, type(d.data) == 'table' and d.data or {})
    end
    cb({ ok = true })
end)

RegisterNUICallback('refresh', function(_, cb)
    TriggerServerEvent('d8-admin:open')
    cb({ ok = true })
end)

RegisterNUICallback('close', function(_, cb)
    close()
    cb({ ok = true })
end)

RegisterCommand('adminmenu', function()
    if open then close() else TriggerServerEvent('d8-admin:open') end
end, false)
RegisterKeyMapping('adminmenu', 'Open the admin menu (staff)', 'keyboard', Config.Key or 'F6')
