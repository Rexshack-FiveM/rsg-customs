-- Car washes: who is in, and the money.
local W = Config.Wash
local inside = {} -- wash index -> { src, net, till }

local function free(index)
    local w = inside[index]
    return not w or GetGameTimer() > w.till
end

Callback.register('washPrice', function() return { ok = true, price = Customs.price(W.price) } end)

Callback.register('wash', function(src, index, net, expected)
    local d, err = Customs.player(src)
    if not d then return Customs.fail(err) end
    index = math.tointeger(index) or 0
    local wash = Washes[index]
    if not wash or #(GetEntityCoords(GetPlayerPed(src)) - wash.start) > W.radius + 6.0 then return Customs.fail('err_far') end
    if not Customs.driven(src, net) then return Customs.fail('err_driver') end
    if not free(index) then return Customs.fail('err_taken') end
    local price = Customs.price(W.price)
    if price > (math.tointeger(expected) or -1) then return { ok = false, err = 'err_price', price = price } end
    if price > 0 then
        if not Customs.take(src, price, 'service:carwash') then return Customs.fail('err_funds') end
        local tax = Economy.Collect(price, 'sales tax: car wash')
        TriggerEvent('rsg-customs:server:washPaid', src, wash.id, price - tax) -- the owner of rsg-carwash gets a part
    end
    local ms = math.floor(#(wash.finish - wash.start) / W.speed * 1000) + 15000
    inside[index] = { src = src, net = net, till = GetGameTimer() + ms }
    if GetResourceState('rsg-anticheat') == 'started' then exports['rsg-anticheat']:Grace(src, 5) end -- the car is put at the start
    TriggerClientEvent('rsg-customs:client:wash', -1, index, net, ms)
    Customs.log(Config.LogWash, 'wash', src, 'Car washed', 'info', { { name = 'Paid', value = '$' .. price } })
    return { ok = true, paid = price }
end)

local function done(src)
    for index, w in pairs(inside) do
        if w.src == src then
            inside[index] = nil
            TriggerClientEvent('rsg-customs:client:washed', -1, index)
        end
    end
end
RegisterNetEvent('rsg-customs:server:washed', function() done(source) end)
AddEventHandler('playerDropped', function() done(source) end)
AddEventHandler('rsg-core:server:playerUnloaded', function(src) done(src) end)
