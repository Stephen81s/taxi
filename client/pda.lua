-- ============================================================
--  Downtown Cab Co. - Client / pda.lua
--  Gestion du PDA (interface HTML)
-- ============================================================

local pdaOpen = false

-- Ouvre/ferme le PDA via la touche F6 (en service)
AddEventHandler('taxi:openPDA', function(tab)
    pdaOpen = true
    SendNUIMessage({ action = 'openPDA', tab = tab or 'menu' })
    SetNuiFocus(true, true)
end)

RegisterNUICallback('closePDA', function(data, cb)
    pdaOpen = false
    SetNuiFocus(false, false)
    cb('ok')
end)

-- Expose état service au PDA
RegisterNetEvent('taxi:dutyConfirmed')
AddEventHandler('taxi:dutyConfirmed', function(state, tarifKm, forfait)
    SendNUIMessage({
        action  = 'dutyState',
        duty    = state,
        tarifKm = tarifKm,
        forfait = forfait,
    })
end)
