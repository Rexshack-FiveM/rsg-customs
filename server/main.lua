-- Sessions in the shops, prices, payment and the saved build of every car. The client only shows and previews.
local core = exports['rsg-core']
Customs = {}
local sessions, taken, stamps, busy = {}, {}, {}, {} -- per src; taken: shop -> src. Cleared on drop: Enhanced reuses server IDs.

local function fail(err) return { ok = false, err = err } end
Customs.fail = fail

function Customs.log(on, event, src, title, level, fields)
    if on then core:Log('customs', event, { src = src, title = title, level = level or 'info', fields = fields }) end
end

MySQL.ready(function()
    if Config.AutoDatabase then
        MySQL.query.await('CREATE TABLE IF NOT EXISTS rsg_customs_vehicles (plate VARCHAR(8) NOT NULL PRIMARY KEY, build TEXT NOT NULL, spent INT UNSIGNED NOT NULL DEFAULT 0, updated INT UNSIGNED NOT NULL DEFAULT 0)')
    end
    -- Plates that changed while this resource was not running (rsg-dealership 1.15.0).
    if (tonumber(MySQL.scalar.await("SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'rsg_dealership_plates'")) or 0) > 0 then
        MySQL.update.await('UPDATE IGNORE rsg_customs_vehicles c JOIN rsg_dealership_plates p ON p.plate = c.plate JOIN rsg_dealership_vehicles v ON v.id = p.vehicle SET c.plate = v.plate')
    end
end)

---------------------------------------------------------------- shared with the car wash
function Customs.player(src)
    local d = core:GetPlayerData(src)
    if not d then return nil, 'err_generic' end
    if core:IsDead(src) then return nil, 'err_dead' end
    return d
end

-- The vehicle behind a network id, when this player drives it.
function Customs.driven(src, net)
    net = math.tointeger(net)
    local veh = net and NetworkGetEntityFromNetworkId(net)
    if not veh or veh == 0 or not DoesEntityExist(veh) or GetEntityType(veh) ~= 2 then return nil end
    local ped = GetPlayerPed(src)
    if ped == 0 or GetPedInVehicleSeat(veh, -1) ~= ped then return nil end
    return veh
end

function Customs.price(base)
    if base <= 0 then return 0 end
    return math.max(1, math.floor((tonumber(Economy.Price('service', math.floor(base + 0.5))) or base) + 0.5))
end

-- Takes the money from the first account that has it all. Returns the account.
function Customs.take(src, amount, reason)
    local d = core:GetPlayerData(src)
    if not d then return nil end
    for _, acc in ipairs(Config.PayFrom) do
        if (d.money[acc] or 0) >= amount and core:RemoveMoney(src, acc, amount, reason) then return acc end
    end
end

local function balance(src)
    local d = core:GetPlayerData(src)
    return d and d.money.cash or 0, d and d.money.bank or 0
end

---------------------------------------------------------------- builds
local function load(plate)
    local raw = MySQL.scalar.await('SELECT build FROM rsg_customs_vehicles WHERE plate = ?', { plate })
    if not raw then return nil end
    local ok, build = pcall(json.decode, raw)
    return ok and type(build) == 'table' and build or nil
end

-- Every game that sees the car reads this. The one that controls the car puts the parts on.
local function publish(veh, build)
    if DoesEntityExist(veh) then Entity(veh).state:set('rsg_customs', { rev = GetGameTimer(), build = build }, true) end
end

local function copy(t)
    local out = {}
    for k, v in pairs(t) do out[k] = v end
    return out
end

---------------------------------------------------------------- prices
-- What everything costs for this car, as a number or a list per level. Worked out once per visit, so the price shown is the price charged.
-- discount: percent off, for members of the car meet.
local function priceList(value, discount)
    local factor, V = 1.0, Config.CarValue
    if V and value and value > 0 then factor = math.max(V.min, math.min(V.max, math.sqrt(value / V.base))) end
    factor = factor * (1 - discount / 100)
    local out = {}
    for key, p in pairs(Config.Prices) do
        if type(p) == 'table' then
            out[key] = {}
            for i, n in ipairs(p) do out[key][i] = Customs.price(n * factor) end
        else
            out[key] = Customs.price(p * factor)
        end
    end
    return out
end

---------------------------------------------------------------- a visit
local function near(src, shop, extra)
    local pos = GetEntityCoords(GetPlayerPed(src))
    local bay = vector3(shop.bay.x, shop.bay.y, shop.bay.z)
    return math.min(#(pos - shop.door), #(pos - bay)) <= Config.Radius + extra
end

-- Ends a visit and puts the car back to what was paid for, whatever was being tried on.
local function leave(src)
    local s = sessions[src]
    if not s then return end
    sessions[src] = nil
    if taken[s.shop] == src then taken[s.shop] = nil end
    publish(s.veh, s.build)
end

Callback.register('begin', function(src, index, net, seen)
    local d, err = Customs.player(src)
    if not d then return fail(err) end
    index = math.tointeger(index) or 0 -- also the key of the shop's hold, so '1' and 1.0 must not count as other shops
    local shop = Shops[index]
    if not shop or not near(src, shop, 5.0) then return fail('err_far') end
    if sessions[src] then leave(src) end
    local holder = taken[index]
    if holder and sessions[holder] and not (GetPlayerName(holder) and core:IsDead(holder) == false and near(holder, shop, 10.0)) then
        leave(holder) -- they are gone or knocked out: the shop is free
    end
    if taken[index] then return fail('err_taken') end
    local veh = Customs.driven(src, net)
    if not veh then return fail('err_driver') end
    local car = exports['rsg-dealership']:GetSpawnedCar(net)
    if not car or car.owner ~= d.citizenid then return fail('err_owner') end
    taken[index] = src -- held before the database is asked
    local discount = 0
    if shop.club and GetResourceState('rsg-carmeet') == 'started' then
        local fine, percent = pcall(function() return exports['rsg-carmeet']:Discount(src) end)
        if fine and type(percent) == 'number' then discount = math.max(0, math.min(100, percent)) end
    end
    local ok, build = pcall(load, car.plate)
    if not ok or not DoesEntityExist(veh) or not GetPlayerName(src) then
        taken[index] = nil
        return fail('err_generic')
    end
    build = build or {}
    -- A car from the dealership gets a colour from the game each time. From the first job on it keeps the one it has now.
    -- Both the server's and the player's view of it have to agree, or it is left alone.
    if not build.paint1 and type(seen) == 'table' then
        local read, c1, c2 = pcall(GetVehicleColours, veh)
        local read2, pearl, wheel = pcall(GetVehicleExtraColours, veh)
        if read and read2 and c1 == seen[1] and c2 == seen[2] and pearl == seen[3] and wheel == seen[4] then
            build.paint1, build.paint2, build.pearl, build.wheelcolour = c1, c2, pearl, wheel
        end
    end
    sessions[src] = { shop = index, veh = veh, net = net, plate = car.plate, label = car.label, build = build, prices = priceList(car.price, discount) }
    if GetResourceState('rsg-anticheat') == 'started' then exports['rsg-anticheat']:Grace(src, 8) end -- the car is put in the bay
    local cash, bank = balance(src)
    return { ok = true, build = build, prices = sessions[src].prices, repair = Customs.repairPrice(net), label = car.label, plate = car.plate, cash = cash, bank = bank }
end)

RegisterNetEvent('rsg-customs:server:leave', function()
    local src = source
    if not sessions[src] then return end
    if GetResourceState('rsg-anticheat') == 'started' then exports['rsg-anticheat']:Grace(src, 8) end
    leave(src)
end)

-- The visit of this player, when the car is still there and they still sit in it.
local function visit(src)
    local s = sessions[src]
    if not s then return nil, 'err_generic' end
    local d, err = Customs.player(src)
    if not d then return nil, err end
    if Customs.driven(src, s.net) ~= s.veh then return nil, 'err_driver' end
    if not near(src, Shops[s.shop], 10.0) then return nil, 'err_far' end
    local now = GetGameTimer()
    if busy[src] or stamps[src] and now - stamps[src] < Config.Cooldown then return nil, 'err_busy' end
    stamps[src] = now
    return s
end

-- One payment at a time, and never stuck when something goes wrong.
local function paying(src, fn)
    busy[src] = true
    local ok, res = pcall(fn)
    busy[src] = nil
    if ok then return res end
    print(('^1[rsg-customs] payment failed: %s^0'):format(tostring(res)))
    return fail('err_generic')
end

-- expected: the total on the player's screen. Nobody is charged more than they saw.
Callback.register('pay', function(src, changes, expected)
    local s, err = visit(src)
    if not s then return fail(err) end
    return paying(src, function()
        local build, total, list = Quote(s.build, s.prices, changes)
        if not build then return fail('err_part') end
        if #list == 0 then return fail('err_nothing') end
        if total > (math.tointeger(expected) or -1) then return fail('err_price') end
        local from
        local cid = core:GetCitizenId(src) -- a refund still arrives when the player leaves meanwhile
        if total > 0 then
            from = Customs.take(src, total, 'service:customs')
            if not from then return fail('err_funds') end
        end
        local saved, rows = pcall(MySQL.update.await,
            'INSERT INTO rsg_customs_vehicles (plate, build, spent, updated) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE build = VALUES(build), spent = spent + VALUES(spent), updated = VALUES(updated)',
            { s.plate, json.encode(build), total, os.time() })
        if not saved or not rows then
            if from then core:PayCharacter(cid, from, total, 'refund:customs') end
            return fail('err_generic')
        end
        if total > 0 then Economy.Collect(total, 'sales tax: customs') end
        s.build = build
        publish(s.veh, build)
        Customs.log(Config.LogBuild, 'build', src, 'Car customised', total >= Config.LogAlert and 'alert' or 'success', {
            { name = 'Car', value = s.label }, { name = 'Plate', value = s.plate }, { name = 'Paid', value = '$' .. total }, { name = 'Changed', value = table.concat(list, ', '):sub(1, 900) } })
        local cash, bank = balance(src)
        return { ok = true, build = build, paid = total, cash = cash, bank = bank }
    end)
end)

---------------------------------------------------------------- repairs
function Customs.repairPrice(net)
    if not Config.Repair then return nil end
    local car = exports['rsg-dealership']:GetSpawnedCar(net)
    return car and math.max(Customs.price(Config.RepairMin), math.floor(car.repair * Config.Repair + 0.5)) or nil
end

Callback.register('repair', function(src, expected)
    local s, err = visit(src)
    if not s then return fail(err) end
    return paying(src, function()
        local price = Customs.repairPrice(s.net)
        if not price then return fail('err_generic') end
        if price > (math.tointeger(expected) or -1) then return { ok = false, err = 'err_price', repair = price } end
        if not Customs.take(src, price, 'service:repair') then return fail('err_funds') end
        Economy.Collect(price, 'sales tax: customs')
        Customs.log(Config.LogRepair, 'repair', src, 'Car repaired', 'info', { { name = 'Car', value = s.label }, { name = 'Plate', value = s.plate }, { name = 'Paid', value = '$' .. price } })
        local cash, bank = balance(src)
        return { ok = true, paid = price, cash = cash, bank = bank }
    end)
end)

---------------------------------------------------------------- cars coming and going (rsg-dealership 1.10.0)
AddEventHandler('rsg-dealership:server:carSpawned', function(veh, plate)
    local build = load(plate)
    if build then publish(veh, build) end
end)

-- Repossessed, or its owner's character was deleted.
AddEventHandler('rsg-dealership:server:carGone', function(plate)
    MySQL.update('DELETE FROM rsg_customs_vehicles WHERE plate = ?', { plate })
end)

-- The car got another number plate: its build goes along.
AddEventHandler('rsg-dealership:server:plateChanged', function(old, new)
    for _, s in pairs(sessions) do if s.plate == old then s.plate = new end end
    MySQL.update.await('DELETE FROM rsg_customs_vehicles WHERE plate = ?', { new }) -- nobody had this plate, so this is a leftover
    MySQL.update.await('UPDATE rsg_customs_vehicles SET plate = ? WHERE plate = ?', { new, old })
end)

exports('GetBuild', function(plate) return type(plate) == 'string' and load((plate:gsub('%s+$', ''))) or nil end)
exports('IsInShop', function(src) return sessions[tonumber(src)] ~= nil end)

local function gone(src)
    leave(src)
    stamps[src], busy[src] = nil, nil
end
AddEventHandler('playerDropped', function() gone(source) end)
AddEventHandler('rsg-core:server:playerUnloaded', function(src) gone(src) end)
AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for src in pairs(copy(sessions)) do leave(src) end
end)
