-- Reading what is on a car, and putting a build on it.
local function setMod(veh, slot, v, custom)
    if v >= GetNumVehicleMods(veh, slot) then v = -1 end
    if GetVehicleMod(veh, slot) == v and (v == -1 or (GetVehicleModVariation(veh, slot) and true or false) == custom) then return end
    if v == -1 then RemoveVehicleMod(veh, slot) else SetVehicleMod(veh, slot, v, custom) end
end

function ReadColours(veh)
    local c1, c2 = GetVehicleColours(veh)
    local pearl, wheel = GetVehicleExtraColours(veh)
    return { c1, c2, pearl, wheel }
end

-- What a car has by itself. Parts are left out: whatever a build does not name counts as stock.
function ReadBuild(veh)
    local c = ReadColours(veh)
    local b = { paint1 = c[1], paint2 = c[2], pearl = c[3], wheelcolour = c[4], wheeltype = GetVehicleWheelType(veh), plate = GetVehicleNumberPlateTextIndex(veh) }
    if GetVehicleLiveryCount(veh) > 0 then b.oldlivery = GetVehicleLivery(veh) end
    return b
end

-- Lights and tyres that every game keeps for itself: they are not passed on between players.
local function applyLocal(veh, b)
    SetVehicleXenonLightsColour(veh, (b.xenoncolour or -1) >= 0 and b.xenoncolour or 255)
    SetVehicleTyresCanBurst(veh, b.bulletproof ~= 1)
    SetDriftTyresEnabled(veh, b.lowgrip == 1)
end

-- Puts a whole build on the car. What the build does not name goes back to stock, except paint, plate and an old livery.
function ApplyBuild(veh, b)
    SetVehicleModKit(veh, 0)
    if (b.wheeltype or -1) >= 0 and GetVehicleWheelType(veh) ~= b.wheeltype then SetVehicleWheelType(veh, b.wheeltype) end
    for key, p in pairs(Parts) do
        if p.mod then setMod(veh, p.mod, b[key] or -1, (key == 'wheel' or key == 'wheel_r') and b.whitewalls == 1)
        elseif p.toggle then ToggleVehicleMod(veh, p.toggle, b[key] == 1) end
    end
    if (b.oldlivery or -1) >= 0 and b.oldlivery < GetVehicleLiveryCount(veh) then SetVehicleLivery(veh, b.oldlivery) end

    local c = ReadColours(veh)
    SetVehicleColours(veh, b.paint1 or c[1], b.paint2 or c[2])
    SetVehicleExtraColours(veh, b.pearl or c[3], b.wheelcolour or c[4])

    local smoke = Smokes[b.smoke or 0]
    ToggleVehicleMod(veh, 20, smoke ~= nil)
    if smoke then SetVehicleTyreSmokeColor(veh, smoke[1], smoke[2], smoke[3]) end

    local tubes = NeonLayouts[b.neon or 0] or NeonLayouts[0]
    for i = 1, 4 do SetVehicleNeonLightEnabled(veh, i - 1, tubes[i]) end
    local neon = Neons[b.neoncolour or 1] or Neons[1]
    SetVehicleNeonLightsColour(veh, neon[1], neon[2], neon[3])

    if GetVehicleWindowTint(veh) ~= Tints[b.tint or 0] then SetVehicleWindowTint(veh, Tints[b.tint or 0]) end
    if b.plate then SetVehicleNumberPlateTextIndex(veh, b.plate) end
    applyLocal(veh, b)
end

-- For cars that only exist in this game, like the ones shown in the garage of a mansion (rsg-housing).
exports('ApplyBuild', function(veh, build)
    if type(build) == 'table' and DoesEntityExist(veh) and not NetworkGetEntityIsNetworked(veh) then ApplyBuild(veh, build) end
end)

-- Once more for whoever takes the wheel: the game that drives the car is the one whose tyres count.
CreateThread(function()
    local last = 0
    while true do
        Wait(2000)
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)
        if veh ~= 0 and GetPedInVehicleSeat(veh, -1) ~= ped then veh = 0 end
        if veh ~= last then
            last = veh
            local bag = veh ~= 0 and NetworkGetEntityIsNetworked(veh) and Entity(veh).state.rsg_customs
            if bag and Shop.veh ~= veh then applyLocal(veh, bag.build) end
        end
    end
end)

---------------------------------------------------------------- cars that come into view, or were changed
AddStateBagChangeHandler('rsg_customs', nil, function(bag, _, value)
    if type(value) ~= 'table' or type(value.build) ~= 'table' then return end
    CreateThread(function()
        local veh, limit = 0, GetGameTimer() + 10000
        while veh == 0 and GetGameTimer() < limit do
            veh = GetEntityFromStateBagName(bag)
            if veh == 0 then Wait(100) end
        end
        if veh == 0 or not DoesEntityExist(veh) then return end
        applyLocal(veh, value.build)
        -- Whoever controls the car puts the rest on, and the game passes it on. Control can still move just after a car was made.
        limit = GetGameTimer() + 5000
        while DoesEntityExist(veh) and GetGameTimer() < limit do
            local now = Entity(veh).state.rsg_customs
            if not now or now.rev ~= value.rev then return end -- a newer one is on its way
            if NetworkHasControlOfEntity(veh) then
                if Shop.veh ~= veh then ApplyBuild(veh, value.build) end -- not over what is being tried on
                return
            end
            Wait(250)
        end
    end)
end)
