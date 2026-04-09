-- ============================================================
--  Downtown Cab Co. - Client / main.lua  (ESX)
-- ============================================================

local ESX = nil
Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

local isOnDuty    = false
local pendingCall = nil
local currentRide = nil

local function Notify(msg)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandThefeedPostTicker(false, true)
end

-- ── F6 → ouvre le PDA ─────────────────────────────────────

RegisterCommand('taxijob', function()
    SendNUIMessage({ action = 'openPDA', tab = 'menu' })
    SetNuiFocus(true, true)
end, false)

RegisterKeyMapping('taxijob', 'Menu taxi Downtown Cab Co.', 'keyboard', 'F6')

-- ── NUI Callbacks ─────────────────────────────────────────

RegisterNUICallback('closePDA', function(data, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('setDuty', function(data, cb)
    isOnDuty = data.duty
    TriggerServerEvent('taxi:setDuty', isOnDuty)
    if isOnDuty then
        Notify('~g~Downtown Cab Co. ~w~Vous etes en service !')
    else
        Notify('~r~Downtown Cab Co. ~w~Fin de service.')
        if currentRide then TriggerEvent('taxi:cancelRide') end
    end
    cb('ok')
end)

-- Callback unique pour appliquer le tarif km
RegisterNUICallback('applyTarif', function(data, cb)
    local km = tonumber(data.tarifKm) or Config.TarifKm
    TriggerServerEvent('taxi:setTarif', km)
    TriggerEvent('taxi:updateTarifKm', km)
    cb('ok')
end)

RegisterNUICallback('resetTarif', function(data, cb)
    TriggerServerEvent('taxi:setTarif', Config.TarifKm)
    TriggerEvent('taxi:updateTarifKm', Config.TarifKm)
    cb('ok')
end)

RegisterNUICallback('getHistory', function(data, cb)
    TriggerServerEvent('taxi:requestHistory')
    cb('ok')
end)

-- Toggle compteur depuis le bouton PDA
RegisterNUICallback('toggleMeter', function(data, cb)
    TriggerEvent('taxi:toggleMeter')
    cb('ok')
end)

-- ── Retour serveur : confirmation service ─────────────────

RegisterNetEvent('taxi:dutyConfirmed')
AddEventHandler('taxi:dutyConfirmed', function(state, tarifKm)
    isOnDuty = state
    SendNUIMessage({ action = 'dutyState', duty = state, tarifKm = tarifKm })
end)

-- ── Historique ─────────────────────────────────────────────

RegisterNetEvent('taxi:receiveHistory')
AddEventHandler('taxi:receiveHistory', function(history)
    SendNUIMessage({ action = 'updateHistory', history = history })
end)

-- ── Réception d'un appel PNJ ───────────────────────────────

RegisterNetEvent('taxi:npcCall')
AddEventHandler('taxi:npcCall', function(callData)
    if not isOnDuty  then return end
    if currentRide   then return end
    if pendingCall   then return end

    pendingCall = callData

    -- Son de téléphone
    PlaySoundFrontend(-1, 'Phone_SoundSet_Michael', 'Dial_and_Remote_Ring', true)

    -- Thread : affiche DrawNotification chaque frame pendant 35s
    Citizen.CreateThread(function()
        local startTime = GetGameTimer()
        while pendingCall ~= nil do
            if GetGameTimer() - startTime >= 35000 then
                pendingCall = nil
                Notify('~r~Appel expire.')
                break
            end

            SetNotificationTextEntry('STRING')
            AddTextComponentString(
                '~y~DOWNTOWN CAB CO.~n~' ..
                '~w~Nouvelle course !~n~' ..
                '~b~' .. callData.clientName .. '~n~' ..
                '~g~Lieu : ~w~'  .. callData.pickupLabel .. '~n~' ..
                '~r~Dest : ~w~'  .. callData.destLabel   .. '~n~' ..
                '~y~[Y]~w~ Accepter   ~r~[N]~w~ Refuser'
            )
            DrawNotification(false, true)
            Citizen.Wait(0)
        end
    end)
end)

-- ── Accepter la course (commande Y) ───────────────────────

RegisterCommand('taxi_accept', function()
    if pendingCall == nil then return end
    local call  = pendingCall
    pendingCall = nil
    currentRide = call
    TriggerServerEvent('taxi:acceptCall', call.callId)
    Notify('~g~Course acceptee ! En route vers ~b~' .. call.pickupLabel)
    TriggerEvent('taxi:spawnNpc', call)
end, false)

RegisterKeyMapping('taxi_accept', 'Accepter une course taxi', 'keyboard', 'Y')

-- ── Refuser la course (commande N) ────────────────────────

RegisterCommand('taxi_refuse', function()
    if pendingCall == nil then return end
    local id    = pendingCall.callId
    pendingCall = nil
    TriggerServerEvent('taxi:refuseCall', id)
    Notify('~r~Course refusee.')
end, false)

RegisterKeyMapping('taxi_refuse', 'Refuser une course taxi', 'keyboard', 'N')

-- ── Fin de course ──────────────────────────────────────────

RegisterNetEvent('taxi:rideEnded')
AddEventHandler('taxi:rideEnded', function(bill)
    currentRide = nil
    TriggerEvent('taxi:stopMeter')
    SendNUIMessage({ action = 'rideEnded', bill = bill })
    Notify(string.format(
        '~g~Course terminee !~n~~w~Total : ~y~$%.2f  Pourboire : ~g~$%.2f~n~Votre part : ~b~$%.2f',
        bill.total, bill.tip, bill.driverShare
    ))
end)

AddEventHandler('taxi:cancelRide', function()
    currentRide = nil
    TriggerEvent('taxi:stopMeter')
end)

RegisterNetEvent('taxi:cardPaymentConfirmed')
AddEventHandler('taxi:cardPaymentConfirmed', function(amount)
    Notify('~g~Paiement carte : ~y~$' .. string.format('%.2f', amount))
end)

RegisterNetEvent('taxi:cardPaymentFailed')
AddEventHandler('taxi:cardPaymentFailed', function(reason)
    Notify('~r~Paiement refuse : ' .. tostring(reason))
end)
