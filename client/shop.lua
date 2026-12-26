-- The shops: blips, shutters, the prompt, the camera, and the page while a car is in.
Shop = { veh = nil }
local labels = LocaleTable()
local open, starting, index = false, false, nil
local saved, own, draft, prices, options, repair = {}, {}, {}, {}, {}, nil -- saved: what was paid for. own: what the car came in with. draft: what is on it now
local at = {} -- the section and tab on the screen
local cam, yaw, pitch, radius, reach = nil, 35.0, 12.0, 5.0, { 3.0, 8.0 }

local function notify(key, kind, ...) exports['rsg-core']:Notify({ description = L(key, ...), type = kind, icon = 'car' }) end

function HelpText(text)
    BeginTextCommandDisplayHelp('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayHelp(0, false, true, -1)
end

function MapBlip(pos, cfg, text)
    local b = AddBlipForCoord(pos.x, pos.y, pos.z)
    SetBlipSprite(b, cfg.sprite)
    SetBlipColour(b, cfg.colour)
    SetBlipScale(b, cfg.scale)
    SetBlipAsShortRange(b, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandSetBlipName(b)
end

-- The car this player drives, when it is a car that other players can see too.
function DrivenCar()
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    if veh == 0 or GetPedInVehicleSeat(veh, -1) ~= ped or not NetworkGetEntityIsNetworked(veh) or IsEntityDead(ped) then return nil end
    return veh
end

CreateThread(function()
    if Config.Blip then for _, s in ipairs(Shops) do if not s.hidden then MapBlip(s.door, Config.Blip, s.name) end end end
    for i, d in ipairs(ShopDoors) do
        local id = joaat('rsg_customs_door_' .. i)
        if not IsDoorRegisteredWithSystem(id) then AddDoorToSystem(id, joaat(d[1]), d[2].x, d[2].y, d[2].z, false, false, false) end
        DoorSystemSetAutomaticDistance(id, 25.0, false, false)
        DoorSystemSetDoorState(id, 0, false, true)
    end
end)

---------------------------------------------------------------- camera
local function middle()
    local mn, mx = GetModelDimensions(GetEntityModel(Shop.veh))
    return GetOffsetFromEntityInWorldCoords(Shop.veh, 0.0, 0.0, (mn.z + mx.z) / 2)
end

local function look(id)
    local v = Catalogue.view(id)
    if v then yaw, pitch = v[3] + 0.0, v[4] + 0.0 end
end

local function startCam()
    local mn, mx = GetModelDimensions(GetEntityModel(Shop.veh))
    local size = math.max(mx.x - mn.x, mx.y - mn.y)
    reach = { size * 0.55 + 0.8, size * 1.1 + 2.0 }
    radius, yaw, pitch = size * 0.75 + 1.3, 35.0, 12.0
    cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    SetCamFov(cam, 55.0)
    SetCamActive(cam, true)
    RenderScriptCams(true, false, 0, true, false)
end

local function moveCam()
    local c = middle()
    local a, p = math.rad(GetEntityHeading(Shop.veh) + yaw), math.rad(pitch)
    local dir = vector3(-math.sin(a) * math.cos(p), math.cos(a) * math.cos(p), math.sin(p))
    local to = c + dir * radius
    -- Stay on this side of the walls.
    local ray = StartExpensiveSynchronousShapeTestLosProbe(c.x, c.y, c.z, to.x, to.y, to.z, 1, Shop.veh, 4)
    local _, hit, at = GetShapeTestResult(ray)
    if hit == true or hit == 1 then to = c + dir * math.max(1.0, #(at - c) - 0.25) end
    SetCamCoord(cam, to.x, to.y, to.z)
    PointCamAtCoord(cam, c.x, c.y, c.z)
end

local function stopCam()
    if not cam then return end
    RenderScriptCams(false, false, 0, true, false)
    DestroyCam(cam, false)
    cam = nil
end

---------------------------------------------------------------- what is on the car
local function copy(t)
    local out = {}
    for k, v in pairs(t) do out[k] = v end
    return out
end

local function changes()
    local out = {}
    for k, v in pairs(draft) do if v ~= own[k] then out[k] = v end end
    -- The number of a wheel means nothing without its type.
    if (out.wheel or out.wheel_r) and (draft.wheel or -1) + (draft.wheel_r or -1) > -2 then out.wheeltype = draft.wheeltype end
    return out
end

local function total()
    local _, sum, list = Quote(saved, prices, changes())
    return sum or 0, #(list or {})
end

local function fits(set, build)
    for k, v in pairs(set) do
        local now = build[k]
        if now == nil then now = Parts[k].stock end
        if now ~= v then return false end
    end
    return true
end

-- The options as the page shows them.
local function page(id, tab)
    local list, tabs, on, note = Catalogue.options(Shop.veh, id, tab, draft)
    options = list
    local out = {}
    for i, o in ipairs(list) do
        local _, price = Quote(saved, prices, o.set)
        out[i] = { name = o.name, swatch = o.swatch, price = price or 0, on = fits(o.set, draft), own = fits(o.set, own) }
    end
    local sum, count = total()
    return { ok = true, id = id, options = out, tabs = tabs, tab = on, note = note, total = sum, count = count }
end

local function lightsOn(on) if Shop.veh and DoesEntityExist(Shop.veh) then SetVehicleLights(Shop.veh, on and 2 or 0) end end

---------------------------------------------------------------- in and out
local function place(veh, at)
    SetEntityCoords(veh, at.x, at.y, at.z, false, false, false, false)
    SetEntityHeading(veh, at.w)
    SetVehicleOnGroundProperly(veh)
end

local function fade(out)
    if out then DoScreenFadeOut(300) else DoScreenFadeIn(400) end
    local limit = GetGameTimer() + 1000
    while (out and not IsScreenFadedOut() or not out and not IsScreenFadedIn()) and GetGameTimer() < limit do Wait(0) end
end

-- moved: drive the car back to the door. Not when it is gone or the player is out of it.
local function close(moved)
    if not open then return end
    open = false
    CreateThread(function() -- the key that closed the page must not open the game's menu
        local till = GetGameTimer() + 500
        while GetGameTimer() < till do
            DisableAllControlActions(0)
            EnableControlAction(0, 249, true)
            Wait(0)
        end
    end)
    SetNuiFocusKeepInput(false)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'hide' })
    local veh = Shop.veh
    if DoesEntityExist(veh) then
        ApplyBuild(veh, own)
        lightsOn(false)
        TriggerServerEvent('rsg-customs:server:leave')
        if moved then
            fade(true)
            place(veh, Shops[index].exit)
        end
        FreezeEntityPosition(veh, false)
    else
        TriggerServerEvent('rsg-customs:server:leave')
    end
    stopCam()
    Shop.veh = nil
    if IsScreenFadedOut() or IsScreenFadingOut() then fade(false) end
end

local function start(i, veh)
    local res = Callback.await('begin', i, NetworkGetNetworkIdFromEntity(veh), ReadColours(veh))
    if not res or not res.ok then return notify(res and res.err or 'err_generic', 'error') end
    if DrivenCar() ~= veh then return TriggerServerEvent('rsg-customs:server:leave') end
    fade(true)
    Catalogue.load()
    at = {}
    index, Shop.veh, saved, prices, repair = i, veh, res.build, res.prices, res.repair
    own = ReadBuild(veh)
    for k, v in pairs(saved) do own[k] = v end
    draft = copy(own)
    place(veh, Shops[i].bay)
    FreezeEntityPosition(veh, true)
    local sections = Catalogue.sections(veh)
    startCam()
    open = true
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true) -- keeps push-to-talk working
    SendNUIMessage({ action = 'show', labels = labels, shop = Shops[i].name, car = res.label, plate = res.plate, cash = res.cash, bank = res.bank, sections = sections,
        repair = repair, damaged = IsVehicleDamaged(veh) or GetVehicleEngineHealth(veh) < 995.0 or GetVehicleBodyHealth(veh) < 995.0 })
    CreateThread(function()
        while open do
            DisableAllControlActions(0)
            EnableControlAction(0, 249, true)
            if DrivenCar() ~= veh then CreateThread(function() close(false) end) break end
            moveCam()
            Wait(0)
        end
    end)
    fade(false)
end

CreateThread(function()
    while true do
        local wait = 1000
        local veh = not open and not starting and DrivenCar()
        if veh then
            local pos = GetEntityCoords(veh)
            for i, s in ipairs(Shops) do
                local far = math.min(#(pos - s.door), #(pos - vector3(s.bay.x, s.bay.y, s.bay.z)))
                if far < 30.0 then wait = 200 end
                if far < Config.Radius and GetEntitySpeed(veh) < 5.0 and not IsNuiFocused() then
                    wait = 0
                    HelpText(L('prompt_shop', s.name))
                    if IsControlJustPressed(0, Config.OpenKey) then
                        starting = true
                        local ok, err = pcall(start, i, veh)
                        starting = false
                        if not ok then
                            print(('^1[rsg-customs] %s^0'):format(tostring(err)))
                            if open then close(true) elseif Shop.veh then
                                FreezeEntityPosition(veh, false)
                                stopCam()
                                Shop.veh = nil
                                TriggerServerEvent('rsg-customs:server:leave')
                            end
                            DoScreenFadeIn(300)
                        end
                    end
                    break
                end
            end
        end
        Wait(wait)
    end
end)

---------------------------------------------------------------- the page
local function page_(name, fn)
    RegisterNUICallback(name, function(d, cb)
        if not open then return cb({ ok = false, err = 'err_generic' }) end
        cb(fn(type(d) == 'table' and d or {}) or { ok = true })
    end)
end

page_('section', function(d)
    if not Catalogue.view(d.id) then return { ok = false, err = 'err_generic' } end
    if at.id ~= d.id then
        look(d.id)
        lightsOn(d.id == 'lights' or d.id == 'neon' or d.id == 'neoncolour')
    end
    at = { id = d.id, tab = d.tab }
    return page(d.id, d.tab)
end)

page_('pick', function(d)
    local o = options[math.tointeger(d.i) or 0]
    if not o or not at.id then return { ok = false, err = 'err_generic' } end
    for k, v in pairs(o.set) do draft[k] = v end
    if (draft.wheel or -1) == -1 and (draft.wheel_r or -1) == -1 then
        draft.wheeltype = own.wheeltype -- stock wheels: nothing to pay for
        if own.whitewalls ~= 1 then draft.whitewalls = nil end
    end
    ApplyBuild(Shop.veh, draft)
    if (o.set.horn or -1) >= 0 then StartVehicleHorn(Shop.veh, 1500, joaat('HELDDOWN'), false) end
    return page(at.id, at.tab)
end)

page_('reset', function()
    draft = copy(own)
    ApplyBuild(Shop.veh, draft)
    if at.id then return page(at.id, at.tab) end
    return { ok = true, total = 0, count = 0 }
end)

page_('pay', function()
    local paid = copy(draft) -- the player can go on changing things while the server answers
    local res = Callback.await('pay', changes(), (total()))
    if not res or not res.ok then return { ok = false, err = res and res.err or 'err_generic' } end
    saved = res.build
    own = paid
    PlaySoundFrontend(-1, 'PURCHASE', 'HUD_LIQUOR_STORE_SOUNDSET', true)
    local out = at.id and open and page(at.id, at.tab) or { ok = true, total = 0, count = 0 }
    out.cash, out.bank, out.paid = res.cash, res.bank, res.paid
    return out
end)

page_('repair', function()
    local res = Callback.await('repair', repair)
    if not res or not res.ok then
        if res and res.repair then repair = res.repair end
        return { ok = false, err = res and res.err or 'err_generic', repair = repair }
    end
    local veh = Shop.veh
    if veh and DoesEntityExist(veh) then
        SetVehicleFixed(veh)
        SetVehicleDeformationFixed(veh)
        SetVehicleEngineHealth(veh, 1000.0)
        SetVehicleBodyHealth(veh, 1000.0)
        SetVehiclePetrolTankHealth(veh, 1000.0)
    end
    return res
end)

page_('turn', function(d)
    yaw = yaw - (tonumber(d.dx) or 0) * 0.4
    pitch = math.max(-4.0, math.min(45.0, pitch + (tonumber(d.dy) or 0) * 0.25))
    radius = math.max(reach[1], math.min(reach[2], radius + (tonumber(d.zoom) or 0) * 0.35))
end)

page_('close', function() CreateThread(function() close(true) end) end)

exports('IsOpen', function() return open end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if open then
        SetNuiFocusKeepInput(false)
        SetNuiFocus(false, false)
        if DoesEntityExist(Shop.veh) then
            ApplyBuild(Shop.veh, own)
            FreezeEntityPosition(Shop.veh, false)
            SetVehicleLights(Shop.veh, 0)
        end
        stopCam()
    end
    if IsScreenFadedOut() then DoScreenFadeIn(0) end
end)
