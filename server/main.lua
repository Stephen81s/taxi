-- ============================================================
--  Downtown Cab Co. - Server / main.lua  (ESX)
-- ============================================================

local ESX = exports['es_extended']:getSharedObject()

local drivers     = {}
local calls       = {}
local rides       = {}
local callCounter = 0

-- ── Nettoyage déconnexion ──────────────────────────────────

AddEventHandler('playerDropped', function()
    drivers[source] = nil
end)

-- ── Gestion du service ─────────────────────────────────────

RegisterNetEvent('taxi:setDuty')
AddEventHandler('taxi:setDuty', function(state)
    local src = source
    if not drivers[src] then
        drivers[src] = {
            duty    = false,
            tarifKm = Config.TarifKm,
        }
    end
    drivers[src].duty = state
    TriggerClientEvent('taxi:dutyConfirmed', src, state, drivers[src].tarifKm)

    if state then
        print('[DowntownCab] Joueur ' .. src .. ' a pris le service.')
    end
end)

-- ── Tarif ──────────────────────────────────────────────────

RegisterNetEvent('taxi:setTarif')
AddEventHandler('taxi:setTarif', function(km)
    local src = source
    if drivers[src] then
        drivers[src].tarifKm = tonumber(km) or Config.TarifKm
    end
end)

-- ── Génération d'un appel PNJ ──────────────────────────────
-- ── Vérifie si un point est dans une zone interdite ──────

local function IsInForbiddenZone(x, y)
    for _, zone in ipairs(Config.ForbiddenZones) do
        local d = math.sqrt((x - zone.x)^2 + (y - zone.y)^2)
        if d < zone.radius then
            return true, zone.label
        end
    end
    return false, nil
end

local function GetSafeSpawnPoint()
    local tries = 0
    while tries < 20 do
        local sp = Config.SpawnPoints[math.random(#Config.SpawnPoints)]
        local forbidden, _ = IsInForbiddenZone(sp.x, sp.y)
        if not forbidden then return sp end
        tries = tries + 1
    end
    -- Fallback : retourne le premier point de la liste
    return Config.SpawnPoints[1]
end

local function GetSafeDropPoint(spawn)
    local tries = 0
    while tries < 30 do
        local dp = Config.DropPoints[math.random(#Config.DropPoints)]
        local forbidden, _ = IsInForbiddenZone(dp.x, dp.y)
        local dist = math.sqrt((spawn.x - dp.x)^2 + (spawn.y - dp.y)^2)
        -- Distance minimum 400m, pas de zone interdite, label différent
        if not forbidden and dp.label ~= spawn.label and dist > 400.0 then
            return dp
        end
        tries = tries + 1
    end
    -- Fallback : premier drop point valide
    for _, dp in ipairs(Config.DropPoints) do
        local forbidden, _ = IsInForbiddenZone(dp.x, dp.y)
        if not forbidden and dp.label ~= spawn.label then
            return dp
        end
    end
    return Config.DropPoints[1]
end

-- Définie AVANT la boucle qui l'utilise (important en Lua)

local function GenerateCall()
    -- Cherche les chauffeurs en service
    local available = {}
    for src, d in pairs(drivers) do
        if d.duty then
            table.insert(available, src)
        end
    end

    if #available == 0 then
        print('[DowntownCab] Aucun chauffeur en service, appel ignoré.')
        return
    end

    local target = available[math.random(#available)]

    callCounter = callCounter + 1
    local callId = 'call_' .. callCounter

    -- Spawn et dépôt sécurisés (hors zones interdites)
    local spawn  = GetSafeSpawnPoint()
    local dest   = GetSafeDropPoint(spawn)
    local pickup = spawn

    local firstNames = {'Marc','Julie','Thomas','Sophie','Lucas','Emma','Nathan','Camille','Léa','Hugo','Pierre','Isabelle','Maxime','Clara','Antoine'}
    local lastNames  = {'Martin','Bernard','Dubois','Laurent','Moreau','Simon','Leroy','Garcia','Roux','Petit','Robert','Girard','Fontaine','Bonnet'}
    local clientName = firstNames[math.random(#firstNames)] .. ' ' .. lastNames[math.random(#lastNames)]

    local callData = {
        callId      = callId,
        clientName  = clientName,
        pickupLabel = pickup.label,
        pickupX     = pickup.x,
        pickupY     = pickup.y,
        pickupZ     = pickup.z,
        destLabel   = dest.label,
        destX       = dest.x,
        destY       = dest.y,
        destZ       = dest.z,
        tarifKm     = drivers[target].tarifKm,
        assignedTo  = target,
        -- Spawn point complet envoyé au client
        spawnPoint  = { x = pickup.x, y = pickup.y, z = pickup.z, h = pickup.h or 0.0, label = pickup.label },
    }

    calls[callId] = callData

    print('[DowntownCab] Appel #' .. callCounter .. ' → joueur ' .. target ..
        ' | ' .. pickup.label .. ' → ' .. dest.label)

    TriggerClientEvent('taxi:npcCall', target, callData)

    -- Expire après 30 secondes
    Citizen.SetTimeout(30000, function()
        if calls[callId] then
            calls[callId] = nil
            print('[DowntownCab] Appel ' .. callId .. ' expiré.')
        end
    end)
end

-- ── Boucle permanente des appels ───────────────────────────

Citizen.CreateThread(function()
    print('[DowntownCab] Boucle d\'appels démarrée.')
    Citizen.Wait(8000)   -- attente au boot serveur
    while true do
        local delay = math.random(Config.CallIntervalMin, Config.CallIntervalMax) * 1000
        print('[DowntownCab] Prochain appel dans ' .. math.floor(delay/1000) .. 's')
        Citizen.Wait(delay)
        GenerateCall()
    end
end)

-- ── Acceptation ────────────────────────────────────────────

RegisterNetEvent('taxi:acceptCall')
AddEventHandler('taxi:acceptCall', function(callId)
    local src  = source
    local call = calls[callId]
    if not call then
        print('[DowntownCab] Appel ' .. tostring(callId) .. ' introuvable (déjà expiré ?)')
        return
    end
    if call.assignedTo ~= src then
        print('[DowntownCab] Joueur ' .. src .. ' tente d\'accepter un appel qui ne lui appartient pas.')
        return
    end

    rides[callId] = {
        callId    = callId,
        driverSrc = src,
        callData  = call,
        startTime = os.time(),
        state     = 'pickup',
    }
    calls[callId] = nil
    print('[DowntownCab] Course ' .. callId .. ' acceptée par joueur ' .. src)
end)

-- ── Refus ──────────────────────────────────────────────────

RegisterNetEvent('taxi:refuseCall')
AddEventHandler('taxi:refuseCall', function(callId)
    if callId and calls[callId] then
        calls[callId] = nil
        print('[DowntownCab] Appel ' .. callId .. ' refusé.')
    end
end)

-- ── Prise en charge ────────────────────────────────────────

RegisterNetEvent('taxi:ridePickup')
AddEventHandler('taxi:ridePickup', function(callId)
    if rides[callId] then
        rides[callId].state      = 'inprogress'
        rides[callId].pickupTime = os.time()
    end
end)

-- ── Fin de course & paiement ───────────────────────────────

RegisterNetEvent('taxi:rideDrop')
AddEventHandler('taxi:rideDrop', function(callId, price, km)
    local src  = source
    local ride = rides[callId]
    if not ride or ride.driverSrc ~= src then return end

    price = tonumber(price) or 0
    km    = tonumber(km)    or 0

    local tipPct = math.random(Config.TipMin, Config.TipMax)
    local tip    = math.floor(price * (tipPct / 100) * 100) / 100
    local total  = math.floor((price + tip) * 100) / 100

    local driverShare  = math.floor(total * Config.DriverShare  * 100) / 100
    local companyShare = math.floor(total * Config.CompanyShare * 100) / 100

    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        xPlayer.addMoney(driverShare)
    end

    TriggerEvent('esx_society:pay', Config.CompanyAccount, companyShare)

    local driverName = GetPlayerName(src) or 'Inconnu'
    local identifier = GetPlayerIdentifier(src, 0) or 'unknown'

    MySQL.insert([[
        INSERT INTO taxi_billing
            (driver_identifier, driver_name, client_name, destination,
             km, fare, tip, total, driver_share, company_share, date, payment_method)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ]], {
        identifier, driverName,
        ride.callData.clientName, ride.callData.destLabel,
        km, price, tip, total,
        driverShare, companyShare,
        os.date('%d/%m/%Y %H:%M'), 'cash'
    })

    TriggerClientEvent('taxi:rideEnded', src, {
        total        = total,
        tip          = tip,
        driverShare  = driverShare,
        companyShare = companyShare,
        km           = km,
    })

    rides[callId] = nil
    print('[DowntownCab] Course ' .. callId .. ' terminée — $' .. total .. ' (pourboire $' .. tip .. ')')
end)

-- ── Historique ─────────────────────────────────────────────

RegisterNetEvent('taxi:requestHistory')
AddEventHandler('taxi:requestHistory', function()
    local src        = source
    local identifier = GetPlayerIdentifier(src, 0) or 'unknown'
    MySQL.query(
        'SELECT * FROM taxi_billing WHERE driver_identifier = ? ORDER BY id DESC LIMIT 50',
        { identifier },
        function(rows)
            TriggerClientEvent('taxi:receiveHistory', src, rows or {})
        end
    )
end)

-- ── Paiement carte ─────────────────────────────────────────

RegisterNetEvent('taxi:cardPayment')
AddEventHandler('taxi:cardPayment', function(callId, price, km)
    local src    = source
    price        = tonumber(price) or 0
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local bank = xPlayer.getAccount('bank')
    if not bank or bank.money < price then
        TriggerClientEvent('taxi:cardPaymentFailed', src, 'Solde insuffisant')
        return
    end

    xPlayer.removeAccountMoney('bank', price)
    local driverShare  = math.floor(price * Config.DriverShare  * 100) / 100
    local companyShare = math.floor(price * Config.CompanyShare * 100) / 100
    xPlayer.addMoney(driverShare)
    TriggerEvent('esx_society:pay', Config.CompanyAccount, companyShare)

    local driverName = GetPlayerName(src) or 'Inconnu'
    local identifier = GetPlayerIdentifier(src, 0) or 'unknown'

    MySQL.insert([[
        INSERT INTO taxi_billing
            (driver_identifier, driver_name, client_name, destination,
             km, fare, tip, total, driver_share, company_share, date, payment_method)
        VALUES (?, ?, ?, ?, ?, 0, ?, ?, ?, ?, ?, ?)
    ]], {
        identifier, driverName,
        'Paiement carte', 'N/A',
        km or 0, price, price,
        driverShare, companyShare,
        os.date('%d/%m/%Y %H:%M'), 'card'
    })

    TriggerClientEvent('taxi:cardPaymentConfirmed', src, price)
end)
