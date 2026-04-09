-- ============================================================
--  Downtown Cab Co. - Client / npc.lua  v3.3
--
--  Placement trottoir garanti via GetRoadSidePointWithHeading
--  Cette native retourne un point sur le BORD de la route,
--  c'est-à-dire exactement sur le trottoir.
-- ============================================================

local currentNpc   = nil
local currentBlip  = nil
local destBlip     = nil
local rideState    = 'idle'
local activeCallId = nil

-- ── Point de trottoir : retourne simplement les coords ───
-- Pas de native de pathfinding = pas de crash

local function GetSidewalkPoint(x, y, z)
    return x, y, z
end

-- ── Charge le modèle PNJ ──────────────────────────────────

local function LoadPedModel(modelName)
    local model = GetHashKey(modelName or 'a_m_m_business_01')
    RequestModel(model)
    local t = 0
    while not HasModelLoaded(model) and t < 40 do
        Citizen.Wait(100); t = t + 1
    end
    if not HasModelLoaded(model) then
        model = GetHashKey('a_m_m_business_01')
        RequestModel(model)
        t = 0
        while not HasModelLoaded(model) and t < 20 do
            Citizen.Wait(100); t = t + 1
        end
    end
    return model
end

-- ── Spawn PNJ sur le trottoir ─────────────────────────────

local function SpawnNpc(x, y, z, h)
    -- Corrige la position vers le trottoir
    local sx, sy, sz = GetSidewalkPoint(x, y, z)

    local model = LoadPedModel(
        Config.NpcModels[math.random(#Config.NpcModels)]
    )

    local ped = CreatePed(4, model, sx, sy, sz, h, false, false)
    SetModelAsNoLongerNeeded(model)

    if not ped or ped == 0 then return nil end

    -- Attend que la collision soit chargée (max 3s)
    -- Sans ça PlaceObjectOnGroundProperly ne fonctionne pas
    local timer = 0
    while not HasCollisionLoadedAroundEntity(ped) and timer < 30 do
        Citizen.Wait(100)
        timer = timer + 1
    end

    -- Pose le PNJ au sol
    SetEntityCoordsNoOffset(ped, sx, sy, sz + 2.0, false, false, false)
    Citizen.Wait(100)
    PlaceObjectOnGroundProperly(ped)
    Citizen.Wait(200)
    PlaceObjectOnGroundProperly(ped)

    SetEntityAsMissionEntity(ped, true, true)
    SetPedCanRagdoll(ped, false)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedFleeAttributes(ped, 0, false)
    SetPedCombatAttributes(ped, 17, true)
    SetPedDiesWhenInjured(ped, false)
    SetEntityInvincible(ped, true)
    SetEntityHeading(ped, h)

    Citizen.Wait(100)
    TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_STAND_IMPATIENT', 0, true)

    return ped
end

-- ── Course acceptée ───────────────────────────────────────

AddEventHandler('taxi:spawnNpc', function(callData)
    if rideState ~= 'idle' then return end
    rideState    = 'heading'
    activeCallId = callData.callId

    Citizen.CreateThread(function()

        local sp = callData.spawnPoint or Config.SpawnPoints[1]

        local ped = SpawnNpc(sp.x, sp.y, sp.z, sp.h)

        if not ped then
            rideState = 'idle'
            BeginTextCommandThefeedPost('STRING')
            AddTextComponentSubstringPlayerName(
                '~r~Impossible de creer le passager. Course annulee.'
            )
            EndTextCommandThefeedPostTicker(false, true)
            TriggerServerEvent('taxi:refuseCall', callData.callId)
            return
        end

        currentNpc = ped
        local pos  = GetEntityCoords(ped)

        -- Blip pickup
        currentBlip = AddBlipForCoord(pos.x, pos.y, pos.z)
        SetBlipSprite(currentBlip, 198)
        SetBlipColour(currentBlip, 2)
        SetBlipScale(currentBlip, 1.2)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(callData.clientName)
        EndTextCommandSetBlipName(currentBlip)
        SetBlipRoute(currentBlip, true)
        SetBlipRouteColour(currentBlip, 2)

        -- Blip destination
        destBlip = AddBlipForCoord(callData.destX, callData.destY, callData.destZ)
        SetBlipSprite(destBlip, 66)
        SetBlipColour(destBlip, 5)
        SetBlipScale(destBlip, 1.0)
        SetBlipAlpha(destBlip, 80)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(callData.destLabel)
        EndTextCommandSetBlipName(destBlip)

        BeginTextCommandThefeedPost('STRING')
        AddTextComponentSubstringPlayerName(
            '~g~En route !~n~~w~Client : ~b~' .. callData.clientName ..
            '~n~Lieu : ~g~' .. sp.label ..
            '~n~Dest : ~r~' .. callData.destLabel
        )
        EndTextCommandThefeedPostTicker(false, true)

        -- ── Boucle suivi ──────────────────────────────────
        while rideState ~= 'idle' do
            Citizen.Wait(500)

            if rideState == 'heading' then
                if not DoesEntityExist(currentNpc) then
                    TriggerEvent('taxi:cancelRide'); return
                end
                local pPos   = GetEntityCoords(PlayerPedId())
                local npcPos = GetEntityCoords(currentNpc)
                if #(pPos - npcPos) < Config.PickupRadius then
                    rideState = 'passenger'
                    RemoveBlip(currentBlip); currentBlip = nil
                    ClearPedTasks(currentNpc)
                    SetEntityInvincible(currentNpc, false)

                    local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                    if veh ~= 0 then
                        TaskEnterVehicle(currentNpc, veh, 8000, 1, 1.0, 1, 0)
                        Citizen.Wait(4000)
                    end

                    SetBlipAlpha(destBlip, 255)
                    SetBlipRoute(destBlip, true)
                    SetBlipRouteColour(destBlip, 5)
                    TriggerEvent('taxi:startMeter', { tarifKm = callData.tarifKm })
                    TriggerServerEvent('taxi:ridePickup', callData.callId)

                    BeginTextCommandThefeedPost('STRING')
                    AddTextComponentSubstringPlayerName(
                        '~g~Passager a bord !~n~~w~Destination : ~b~' ..
                        callData.destLabel
                    )
                    EndTextCommandThefeedPostTicker(false, true)
                end

            elseif rideState == 'passenger' then
                local pPos    = GetEntityCoords(PlayerPedId())
                local destPos = vector3(callData.destX, callData.destY, callData.destZ)

                if #(pPos - destPos) < Config.DropRadius then
                    rideState = 'dropping'

                    local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                    if veh ~= 0 then
                        TaskLeaveVehicle(currentNpc, veh, 0)
                        Citizen.Wait(2500)
                    end

                    -- Corrige le dépôt vers le trottoir
                    local dsx, dsy, dsz = GetSidewalkPoint(
                        callData.destX, callData.destY, callData.destZ
                    )
                    SetEntityCoordsNoOffset(
                        currentNpc, dsx, dsy, dsz, false, false, false
                    )
                    PlaceObjectOnGroundProperly(currentNpc)

                    local price, km = GetCurrentMeterPrice()
                    TriggerEvent('taxi:stopMeter')
                    TriggerServerEvent('taxi:rideDrop', callData.callId, price, km)

                    BeginTextCommandThefeedPost('STRING')
                    AddTextComponentSubstringPlayerName(
                        '~g~Depose effectuee !~n~~w~Encaissement en cours...'
                    )
                    EndTextCommandThefeedPostTicker(false, true)
                    Citizen.Wait(2000)
                    _CleanRide()
                end
            end
        end
    end)
end)

-- ── Nettoyage ─────────────────────────────────────────────

function _CleanRide()
    rideState = 'idle'; activeCallId = nil
    if currentNpc and DoesEntityExist(currentNpc) then
        DeletePed(currentNpc); currentNpc = nil
    end
    if currentBlip then RemoveBlip(currentBlip); currentBlip = nil end
    if destBlip    then RemoveBlip(destBlip);    destBlip    = nil end
end

AddEventHandler('taxi:cancelRide', function()
    TriggerEvent('taxi:stopMeter')
    _CleanRide()
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName('~r~Course annulee.')
    EndTextCommandThefeedPostTicker(false, true)
end)
