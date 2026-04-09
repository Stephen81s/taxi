-- ============================================================
--  Downtown Cab Co. - Client / taximeter.lua
-- ============================================================

local meterActive   = false
local meterPrice    = 0.0
local meterDistance = 0.0
local lastPos       = nil
local tarifKm       = Config.TarifKm

local function Notify(msg)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandThefeedPostTicker(false, true)
end

-- ── Toggle manuel ─────────────────────────────────────────

AddEventHandler('taxi:toggleMeter', function()
    if meterActive then
        meterActive = false
        SendNUIMessage({ action = 'meterOff' })
        Notify('~r~Compteur desactive.')
    else
        meterActive   = true
        meterPrice    = 0.0
        meterDistance = 0.0
        lastPos       = GetEntityCoords(PlayerPedId())
        SendNUIMessage({ action = 'meterOn', startPrice = 0, rateKm = tarifKm })
        Notify('~g~Compteur active - $' .. tarifKm .. '/km')
    end
end)

-- ── Activation automatique (course PNJ) ───────────────────

AddEventHandler('taxi:startMeter', function(rideData)
    tarifKm       = (rideData and rideData.tarifKm) or Config.TarifKm
    meterActive   = true
    meterPrice    = 0.0
    meterDistance = 0.0
    lastPos       = GetEntityCoords(PlayerPedId())
    SendNUIMessage({ action = 'meterOn', startPrice = 0, rateKm = tarifKm })
end)

AddEventHandler('taxi:stopMeter', function()
    meterActive = false
    SendNUIMessage({ action = 'meterOff' })
end)

-- ── Boucle calcul (toutes les 500ms) ─────────────────────

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(500)
        if meterActive then
            local ped    = PlayerPedId()
            local veh    = GetVehiclePedIsIn(ped, false)
            local moving = veh ~= 0 and GetEntitySpeed(veh) > 1.0

            if moving and lastPos then
                local cur  = GetEntityCoords(ped)
                local dx   = cur.x - lastPos.x
                local dy   = cur.y - lastPos.y
                local dz   = cur.z - lastPos.z
                local dist = math.sqrt(dx*dx + dy*dy + dz*dz) / 1000.0

                meterDistance = meterDistance + dist
                meterPrice    = meterDistance * tarifKm

                SendNUIMessage({
                    action   = 'updateMeter',
                    price    = math.floor(meterPrice    * 100) / 100,
                    rateKm   = tarifKm,
                    distance = math.floor(meterDistance * 1000) / 1000,
                })
            end
            lastPos = GetEntityCoords(ped)
        end
    end
end)

-- ── Accesseurs ────────────────────────────────────────────

function GetCurrentMeterPrice()
    return meterPrice, meterDistance
end

function IsMeterActive()
    return meterActive
end

-- ── Mise à jour tarif (appelé depuis main.lua via event) ──
-- NOTE : le NUI callback 'applyTarif' est dans main.lua uniquement

AddEventHandler('taxi:updateTarifKm', function(km)
    tarifKm = tonumber(km) or Config.TarifKm
    if meterActive then
        SendNUIMessage({ action = 'updateMeter', price = meterPrice, rateKm = tarifKm })
    end
end)
