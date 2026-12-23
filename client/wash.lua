-- Car washes: the way through for the driver, and the rollers, soap and steam for everybody near.
local W = Config.Wash
local shows = {} -- wash index -> true while it runs here
local price, washing = nil, false
local BANK, SOUNDS = 'SCRIPT\\CARWASH', 'CARWASH_SOUNDS'

local function notify(key, kind, ...) exports['rsg-core']:Notify({ description = L(key, ...), type = kind, icon = 'car' }) end

CreateThread(function()
    if W.blip then for _, w in ipairs(Washes) do MapBlip(w.start, W.blip, L('blip_wash')) end end
end)

---------------------------------------------------------------- driving through
local function drive(wash, veh)
    local s, f = wash.start, wash.finish
    local len = #(f - s)
    SetEntityCoords(veh, s.x, s.y, s.z, false, false, false, false)
    SetEntityHeading(veh, wash.heading)
    SetVehicleOnGroundProperly(veh)
    local limit = GetGameTimer() + math.floor(len / W.speed * 1000) + 12000
    local way, along = (f - s) / len, 0.0
    while along < len and GetGameTimer() < limit and DrivenCar() == veh do
        DisableAllControlActions(0)
        for _, key in ipairs({ 0, 1, 2, 199, 200, 245, 249 }) do EnableControlAction(0, key, true) end -- camera, pause menu, chat, push-to-talk
        SetEntityHeading(veh, wash.heading)
        SetVehicleForwardSpeed(veh, W.speed + 0.0)
        local d = GetEntityCoords(veh) - s
        along = d.x * way.x + d.y * way.y
        if along > len * 0.5 then
            SetVehicleDirtLevel(veh, 0.0)
            WashDecalsFromVehicle(veh, 1.0)
        end
        Wait(0)
    end
    return along >= len
end

local function fitsIn(veh)
    local model = GetEntityModel(veh)
    if not (IsThisModelACar(model) or IsThisModelABike(model) or IsThisModelAQuadbike(model)) then return false end
    local mn, mx = GetModelDimensions(model)
    local m = W.maxSize
    return mx.x - mn.x <= m.width and mx.y - mn.y <= m.length and mx.z - mn.z <= m.height
end

local function use(i, veh)
    if not fitsIn(veh) then return notify('wash_size', 'warn') end
    local res = Callback.await('wash', i, NetworkGetNetworkIdFromEntity(veh), price)
    if not res or not res.ok then
        if res and res.price then price = res.price end
        return notify(res and res.err or 'err_generic', 'error')
    end
    washing = true
    local ok, through = pcall(drive, Washes[i], veh)
    washing = false
    TriggerServerEvent('rsg-customs:server:washed')
    if ok and through then notify('wash_done', 'success') end
    if not ok then print(('^1[rsg-customs] %s^0'):format(tostring(through))) end
end

CreateThread(function()
    local asked = -1e9
    while true do
        local wait = 1000
        local veh = not washing and DrivenCar()
        if veh then
            local pos = GetEntityCoords(veh)
            for i, w in ipairs(Washes) do
                local far = #(pos - w.start)
                if far < 40.0 then
                    wait = 200
                    if GetGameTimer() - asked > 60000 then -- the price follows rsg-economy
                        asked = GetGameTimer()
                        local res = Callback.await('washPrice')
                        price = res and res.price or price
                    end
                end
                if far < W.radius and price and not IsNuiFocused() and GetEntitySpeed(veh) < 8.0 then
                    wait = 0
                    HelpText(L('prompt_wash', price))
                    if IsControlJustPressed(0, Config.OpenKey) then use(i, veh) end
                    break
                end
            end
        end
        Wait(wait)
    end
end)

---------------------------------------------------------------- the machines
local function model(name)
    local hash, limit = joaat(name), GetGameTimer() + 5000
    if not IsModelInCdimage(hash) then return nil end
    RequestModel(hash)
    while not HasModelLoaded(hash) and GetGameTimer() < limit do Wait(10) end
    return HasModelLoaded(hash) and hash or nil
end

local function object(hash, pos, heading, seen)
    if not hash then return 0 end
    local o = CreateObjectNoOffset(hash, pos.x, pos.y, pos.z, false, false, false)
    if o == 0 then return 0 end
    FreezeEntityPosition(o, true)
    SetEntityCollision(o, false, false)
    SetEntityHeading(o, heading)
    if not seen then SetEntityVisible(o, false, false) end
    return o
end

-- Moves a number towards another by at most step.
local function toward(v, to, step)
    if v < to then return math.min(to, v + step) end
    return math.max(to, v - step)
end

local function show(i, net, ms)
    local wash = Washes[i]
    local made, sounds, jets = {}, {}, {}
    local function sound(name, entity)
        if sounds[name] or entity == 0 then return end
        sounds[name] = GetSoundId()
        PlaySoundFromEntity(sounds[name], name, entity, SOUNDS, false, 0)
    end
    local function quiet(name)
        if not sounds[name] then return end
        StopSound(sounds[name])
        ReleaseSoundId(sounds[name])
        sounds[name] = nil
    end
    -- Soap, rinse and steam: a machine that starts when the car is under it. at: position and turn of every nozzle.
    local function jet(name, fx, entity, nozzles)
        jets[#jets + 1] = { name = name, fx = fx, entity = entity, nozzles = nozzles, on = {} }
    end
    local function stopJet(j)
        for _, h in ipairs(j.on) do StopParticleFxLooped(h, false) end
        j.on = {}
    end

    local ok, err = pcall(function()
        local anchor, horz, vert = model('prop_ld_test_01'), model('prop_carwash_roller_horz'), model('prop_carwash_roller_vert')
        RequestScriptAudioBank(BANK, false)
        RequestNamedPtfxAsset('core')
        if horz and vert then -- the still brushes of the map make room for the moving ones
            RemoveIpl(wash.ipl[1])
            RequestIpl(wash.ipl[2])
        end
        local function add(hash, pos, heading, seen)
            local o = object(hash, pos, heading, seen)
            made[#made + 1] = o
            return o
        end
        local R, B = wash.roller, wash.brushes
        local roller = add(horz, R.pos, R.heading, true)
        local centre = add(anchor, B.pos, B.heading)
        local side = B.width / 2
        local left, right = add(vert, B.pos + vector3(0.0, 0.0, 1.5), B.heading, true), add(vert, B.pos + vector3(0.0, 0.0, 1.5), B.heading, true)

        local function gantry(m, name, fx)
            local o = add(anchor, m.pos, m.heading)
            local found, ground = GetGroundZFor_3dCoord(m.pos.x, m.pos.y, m.pos.z, false)
            local h, w = found and math.abs(m.pos.z - ground) or 2.5, m.width / 2
            jet(name, fx, o, { { w, 0.0, -h * 0.25, -90.0, -90.0, 0.0 }, { -w, 0.0, -h * 0.25, 90.0, 90.0, 0.0 }, { w, 0.0, -h * 0.75, -90.0, -90.0, 0.0 }, { -w, 0.0, -h * 0.75, 90.0, 90.0, 0.0 } })
            jets[#jets].pos = m.pos
        end
        gantry(wash.soap, 'SPRAY', 'ent_amb_car_wash_jet_soap')
        gantry(wash.rinse, 'SPRAY', 'ent_amb_car_wash_jet')
        if wash.dryer then
            local o = add(anchor, wash.dryer.pos, wash.dryer.heading)
            jet('DRYER', 'ent_amb_car_wash_steam', o, { { 0.0, 0.1, -0.76, 0.0, 90.0, 0.0 }, { -1.96, 0.1, -2.16, 0.0, 35.0, 0.0 }, { 1.96, 0.1, -2.16, 0.0, 145.0, 0.0 } })
            jets[#jets].pos = wash.dryer.pos
        end

        local finish, turn, spin, z, gap = GetGameTimer() + ms, 0.0, 0.0, R.pos.z, side
        while shows[i] and GetGameTimer() < finish do
            local veh = NetworkDoesNetworkIdExist(net) and NetworkGetEntityFromNetworkId(net) or 0
            if veh == 0 or not DoesEntityExist(veh) then break end
            local dt = GetFrameTime()
            local pos = GetEntityCoords(veh)
            local mn, mx = GetModelDimensions(GetEntityModel(veh))
            local half, wide, top = (mx.y - mn.y) / 2, (mx.x - mn.x) / 2, pos.z + mx.z
            local function under(p, more) return #(vector2(p.x, p.y) - vector2(pos.x, pos.y)) < half + more end

            for _, j in ipairs(jets) do
                local on = under(j.pos, 1.0)
                if on and #j.on == 0 then
                    for n, a in ipairs(j.nozzles) do UseParticleFxAsset('core') j.on[n] = StartParticleFxLoopedOnEntity(j.fx, j.entity, a[1], a[2], a[3], a[4], a[5], a[6], 1.0, false, false, false) end
                    sound(j.name, j.entity)
                elseif not on and #j.on > 0 then
                    stopJet(j)
                    quiet(j.name)
                end
            end

            local atRoller, atBrushes = under(R.pos, 0.6), under(B.pos, 0.6)
            spin = toward(spin, (under(R.pos, 4.0) or under(B.pos, 4.0)) and 360.0 or 0.0, 360.0 * dt)
            turn = (turn + spin * dt) % 360.0
            z = toward(z, atRoller and math.max(R.low, math.min(R.pos.z, top + 0.45)) or R.pos.z, 1.5 * dt)
            gap = toward(gap, atBrushes and math.min(side + 0.4, wide + 0.45) or side, 1.5 * dt)
            if roller ~= 0 then
                SetEntityCoordsNoOffset(roller, R.pos.x, R.pos.y, z, false, false, false)
                SetEntityRotation(roller, turn, 0.0, R.heading, 2, true)
            end
            if left ~= 0 and right ~= 0 then
                local a = math.rad(B.heading)
                local x, y = math.cos(a) * gap, math.sin(a) * gap
                SetEntityCoordsNoOffset(left, B.pos.x - x, B.pos.y - y, B.pos.z + 1.5, false, false, false)
                SetEntityCoordsNoOffset(right, B.pos.x + x, B.pos.y + y, B.pos.z + 1.5, false, false, false)
                SetEntityHeading(left, B.heading + turn)
                SetEntityHeading(right, B.heading - turn)
            end
            if spin > 0.0 then sound('BRUSHES_SPINNING', roller ~= 0 and roller or centre) else quiet('BRUSHES_SPINNING') end
            if atRoller or atBrushes then sound('BRUSHES_HIT_CAR', atRoller and roller or centre) else quiet('BRUSHES_HIT_CAR') end
            Wait(0)
        end
        for _, h in ipairs({ horz, vert, anchor }) do SetModelAsNoLongerNeeded(h) end
    end)

    for _, j in ipairs(jets) do stopJet(j) end
    for _, name in ipairs({ 'SPRAY', 'DRYER', 'BRUSHES_SPINNING', 'BRUSHES_HIT_CAR' }) do quiet(name) end
    for _, o in ipairs(made) do if o ~= 0 and DoesEntityExist(o) then DeleteEntity(o) end end
    RemoveIpl(wash.ipl[2])
    RequestIpl(wash.ipl[1])
    ReleaseNamedScriptAudioBank(BANK)
    shows[i] = nil
    if not ok then print(('^1[rsg-customs] %s^0'):format(tostring(err))) end
end

RegisterNetEvent('rsg-customs:client:wash', function(i, net, ms)
    local wash = Washes[i]
    if not wash or shows[i] or #(GetEntityCoords(PlayerPedId()) - wash.start) > W.effects then return end
    shows[i] = true
    show(i, net, ms)
end)
RegisterNetEvent('rsg-customs:client:washed', function(i) shows[i] = nil end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for i in pairs(shows) do
        RemoveIpl(Washes[i].ipl[2])
        RequestIpl(Washes[i].ipl[1])
    end
end)
