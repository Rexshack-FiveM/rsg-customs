-- Everything that can be changed. A build is a table of whole numbers: one key per thing below.
-- mod: the game's mod slot (0 is the first part, -1 is stock). min, max: what the server accepts. price: the key in Config.Prices.
-- The game itself ignores a part that the car does not have, and the client only offers parts it does have.
Parts = {}
local function mod(key, slot, price, max) Parts[key] = { mod = slot, min = -1, max = max or 120, stock = -1, price = price } end

local BODY = { [0] = 'spoiler', 'bumper_f', 'bumper_r', 'skirt', 'exhaust', 'frame', 'grille', 'hood', 'fender_l', 'fender_r', 'roof' }
for slot = 0, 10 do mod(BODY[slot], slot, 'body') end
mod('engine', 11, 'engine', 10)
mod('brakes', 12, 'brakes', 10)
mod('transmission', 13, 'transmission', 10)
mod('horn', 14, 'horn')
mod('suspension', 15, 'suspension', 10)
mod('armour', 16, 'armour', 10)
mod('wheel', 23, 'wheels', 400)
mod('wheel_r', 24, 'wheels', 400) -- the back wheel of a motorcycle
for slot = 25, 46 do mod('s' .. slot, slot, 'interior') end
mod('livery', 48, 'livery')

-- on or off
Parts.turbo      = { toggle = 18, min = 0, max = 1, stock = 0, price = 'turbo' }
Parts.xenon      = { toggle = 22, min = 0, max = 1, stock = 0, price = 'xenon' }
Parts.whitewalls = { min = 0, max = 1, stock = 0, price = 'whitewalls' }
Parts.bulletproof = { min = 0, max = 1, stock = 0, price = 'bulletproof' }
Parts.lowgrip    = { min = 0, max = 1, stock = 0, price = 'lowgrip' }

-- the rest
Parts.paint1     = { colour = true, price = 'paint' }
Parts.paint2     = { colour = true, price = 'paint2' }
Parts.pearl      = { colour = true, price = 'pearl' }
Parts.wheelcolour = { colour = true, price = 'wheelcolour' }
Parts.wheeltype  = { min = -1, max = 12, stock = -1 }              -- -1: as the car came. It costs nothing by itself: the wheel does
Parts.oldlivery  = { min = -1, max = 60, stock = -1, price = 'livery' } -- cars whose liveries are not mods
Parts.smoke      = { min = 0, max = 10, stock = 0, price = 'smoke' }
Parts.xenoncolour = { min = -1, max = 12, stock = -1, price = 'xenoncolour' }
Parts.neon       = { min = 0, max = 7, stock = 0, price = 'neon' }
Parts.neoncolour = { min = 1, max = 13, stock = false, price = 'neoncolour' }
Parts.tint       = { min = 0, max = 3, stock = 0, price = 'tint' }
Parts.plate      = { min = 0, max = 20, stock = false, price = 'plate' }

-- { game colour, text label of the game, English name (used when the game has no text for it), swatch in the menu }
-- Names and numbers are from carmod_shop.c. The swatches are close, not exact: the preview on the car is.
Paints = {
    gloss = {
        { 0, 'BLACK', 'Black', '0d1116' },
        { 147, 'BLACK_GRAPHITE', 'Carbon Black', '11141a' },
        { 1, 'GRAPHITE', 'Graphite', '1c1d21' },
        { 11, 'ANTHR_BLACK', 'Anthracite Black', '1d2129' },
        { 2, 'BLACK_STEEL', 'Black Steel', '32383d' },
        { 3, 'DARK_SILVER', 'Dark Steel', '454b4f' },
        { 4, 'SILVER', 'Silver', '999da0' },
        { 5, 'BLUE_SILVER', 'Bluish Silver', 'c2c4c6' },
        { 6, 'ROLLED_STEEL', 'Rolled Steel', '979a97' },
        { 7, 'SHADOW_SILVER', 'Shadow Silver', '637380' },
        { 8, 'STONE_SILVER', 'Stone Silver', '63625c' },
        { 9, 'MIDNIGHT_SILVER', 'Midnight Silver', '3c3f47' },
        { 10, 'CAST_IRON_SIL', 'Cast Iron Silver', '444e54' },
        { 96, 'CHOCOLATE_BROWN', 'Chocolate Brown', '221b19' },
        { 71, 'PURPLE', 'Schafter Purple', '2f2d52' },
        { 135, 'HOT PINK', 'Hot Pink', 'f21f99' },
        { 29, 'FORMULA_RED', 'Formula Red', 'b6111b' },
        { 64, 'BLUE', 'Blue', '47578f' },
        { 70, 'ULTRA_BLUE', 'Ultra Blue', '0b9cf1' },
        { 50, 'RACING_GREEN', 'Racing Green', '122e2b' },
        { 89, 'RACE_YELLOW', 'Race Yellow', 'fbe212' },
        { 38, 'ORANGE', 'Orange', 'f78616' },
        { 37, 'GOLD', 'Gold', 'c2944f' },
        { 111, 'WHITE', 'Ice White', 'fffff6' },
        { 27, 'RED', 'Red', 'c00e1a' },
        { 28, 'TORINO_RED', 'Torino Red', 'da1918' },
        { 150, 'LAVA_RED', 'Lava Red', 'bc1917' },
        { 30, 'BLAZE_RED', 'Blaze Red', 'a51e23' },
        { 31, 'GRACE_RED', 'Grace Red', '7b1a22' },
        { 32, 'GARNET_RED', 'Garnet Red', '8e1b1f' },
        { 33, 'SUNSET_RED', 'Sunset Red', '6f1818' },
        { 34, 'CABERNET_RED', 'Cabernet Red', '49111d' },
        { 143, 'WINE_RED', 'Wine Red', '0e0d14' },
        { 35, 'CANDY_RED', 'Candy Red', 'b60f25' },
        { 137, 'PINK', 'Pfister Pink', 'df5891' },
        { 136, 'SALMON_PINK', 'Salmon Pink', 'fdd6cd' },
        { 36, 'SUNRISE_ORANGE', 'Sunrise Orange', 'd44a17' },
        { 138, 'BRIGHT_ORANGE', 'Bright Orange', 'f6ae20' },
        { 90, 'BRONZE', 'Bronze', '916532' },
        { 88, 'YELLOW', 'Yellow', 'ffcf20' },
        { 91, 'FLUR_YELLOW', 'Dew Yellow', 'e0e13d' },
        { 49, 'DARK_GREEN', 'Dark Green', '132428' },
        { 51, 'SEA_GREEN', 'Sea Green', '12383c' },
        { 52, 'OLIVE_GREEN', 'Olive Green', '31423f' },
        { 53, 'BRIGHT_GREEN', 'Bright Green', '155c2d' },
        { 54, 'PETROL_GREEN', 'Gasoline Green', '1b6770' },
        { 92, 'LIME_GREEN', 'Lime Green', '98d223' },
        { 141, 'MIDNIGHT_BLUE', 'Midnight Blue', '0a0c17' },
        { 61, 'GALAXY_BLUE', 'Galaxy Blue', '222e46' },
        { 62, 'DARK_BLUE', 'Dark Blue', '233155' },
        { 63, 'SAXON_BLUE', 'Saxon Blue', '304c7e' },
        { 65, 'MARINER_BLUE', 'Mariner Blue', '637ba7' },
        { 66, 'HARBOR_BLUE', 'Harbor Blue', '394762' },
        { 67, 'DIAMOND_BLUE', 'Diamond Blue', 'd6e7f1' },
        { 68, 'SURF_BLUE', 'Surf Blue', '76afbe' },
        { 69, 'NAUTICAL_BLUE', 'Nautical Blue', '345e72' },
        { 73, 'RACING_BLUE', 'Racing Blue', '2354a1' },
        { 74, 'LIGHT_BLUE', 'Light Blue', '6ea3c6' },
        { 101, 'BISON_BROWN', 'Bison Brown', '402e2b' },
        { 95, 'CREEK_BROWN', 'Creek Brown', '473f2b' },
        { 94, 'UMBER_BROWN', 'Feltzer Brown', '503218' },
        { 97, 'MAPLE_BROWN', 'Maple Brown', '653f23' },
        { 103, 'BEECHWOOD_BROWN', 'Beechwood Brown', '46231a' },
        { 104, 'SIENNA_BROWN', 'Sienna Brown', '752b19' },
        { 98, 'SADDLE_BROWN', 'Saddle Brown', '775c3e' },
        { 100, 'MOSS_BROWN', 'Moss Brown', '6c6b4b' },
        { 102, 'WOODBEECH_BROWN', 'Woodbeech Brown', 'a4965f' },
        { 99, 'STRAW_BROWN', 'Straw Brown', 'ac9975' },
        { 105, 'SANDY_BROWN', 'Sandy Brown', 'bfae7b' },
        { 106, 'BLEECHED_BROWN', 'Bleached Brown', 'dfd5b2' },
        { 72, 'SPIN_PURPLE', 'Spinnaker Purple', '282c4d' },
        { 146, 'MIGHT_PURPLE', 'Midnight Purple', '0b1421' },
        { 145, 'BRIGHT_PURPLE', 'Bright Purple', '621276' },
        { 107, 'CREAM', 'Cream', 'f7edd5' },
        { 112, 'FROST_WHITE', 'Frost White', 'eaeaea' },
        { 142, 'MIGHT_PURPLE', 'Midnight Purple', '0c0d18' },
    },
    matte = {
        { 55, 'LIME_GREEN', 'Lime Green', '66b81f' },
        { 12, 'BLACK', 'Black', '13181f' },
        { 13, 'GREY', 'Gray', '26282a' },
        { 14, 'LIGHT_GREY', 'Light Gray', '515554' },
        { 131, 'WHITE', 'Ice White', 'fcf9f1' },
        { 83, 'BLUE', 'Blue', '253aa7' },
        { 82, 'DARK_BLUE', 'Dark Blue', '1f2852' },
        { 84, 'MIDNIGHT_BLUE', 'Midnight Blue', '1c3551' },
        { 149, 'MIGHT_PURPLE', 'Midnight Purple', '1e1d22' },
        { 148, 'Purple', 'Schafter Purple', '6b1f7b' },
        { 39, 'RED', 'Red', 'cf1f21' },
        { 40, 'DARK_RED', 'Dark Red', '732021' },
        { 41, 'ORANGE', 'Orange', 'f27d20' },
        { 42, 'YELLOW', 'Yellow', 'ffc91f' },
        { 128, 'GREEN', 'Green', '4e6443' },
        { 151, 'MATTE_FOR', 'Forest Green', '2d362a' },
        { 155, 'MATTE_FOIL', 'Foliage Green', '5a6352' },
        { 152, 'MATTE_OD', 'Olive Drab', '696748' },
        { 153, 'MATTE_DIRT', 'Dark Earth', '7a6c55' },
        { 154, 'MATTE_DESERT', 'Desert Tan', 'c3b492' },
    },
    metal = {
        { 118, 'BR BLACK_STEEL', 'Brushed Black Steel', '3b4654' },
        { 120, 'CHROME', 'Chrome', 'dfe3e6' },
        { 117, 'BR_STEEL', 'Brushed Steel', '6a747c' },
        { 119, 'BR_ALUMINIUM', 'Brushed Aluminum', 'aaadb0' },
        { 158, 'GOLD_P', 'Pure Gold', '7a6440' },
        { 159, 'GOLD_S', 'Brushed Gold', '7f6a48' },
    },
}
PaintSet = {}
for _, list in pairs(Paints) do for _, p in ipairs(list) do PaintSet[p[1]] = true end end

-- { red, green, blue, English name }: the neon tubes, and the headlight colours in the same order (func_2714).
Neons = {
    { 222, 222, 255, 'White' }, { 2, 21, 255, 'Blue' }, { 3, 83, 255, 'Electric Blue' }, { 0, 255, 140, 'Mint Green' }, { 94, 255, 1, 'Lime Green' },
    { 255, 255, 0, 'Yellow' }, { 255, 150, 5, 'Golden Shower' }, { 255, 62, 0, 'Orange' }, { 255, 1, 1, 'Red' }, { 255, 50, 100, 'Pony Pink' },
    { 255, 5, 190, 'Hot Pink' }, { 35, 1, 255, 'Purple' }, { 15, 3, 255, 'Blacklight' },
}
-- Which tubes are on for each layout (func_2712): left, right, front, back.
NeonLayouts = {
    [0] = { false, false, false, false }, { false, false, true, false }, { false, false, false, true }, { true, true, false, false },
    { false, false, true, true }, { true, true, true, false }, { true, true, false, true }, { true, true, true, true },
}
-- { red, green, blue, text label, English name }
Smokes = {
    { 255, 255, 255, 'CMOD_TYR_3', 'White Tire Smoke' }, { 20, 20, 20, 'CMOD_TYR_4', 'Black Tire Smoke' }, { 0, 174, 239, 'CMOD_TYR_5', 'Blue Tire Smoke' },
    { 252, 238, 0, 'CMOD_TYR_6', 'Yellow Tire Smoke' }, { 255, 127, 0, 'CMOD_TYR_7', 'Orange Tire Smoke' }, { 226, 6, 6, 'CMOD_TYR_8', 'Red Tire Smoke' },
    { 114, 204, 114, 'CMOD_TYR_10', 'Green Tire Smoke' }, { 132, 102, 226, 'CMOD_TYR_11', 'Purple Tire Smoke' }, { 203, 54, 148, 'CMOD_TYR_12', 'Pink Tire Smoke' },
    { 0, 0, 0, 'CMOD_TYR_PAT', 'Patriot Tire Smoke' }, -- 0, 0, 0 is how the game asks for red, white and blue
}
-- The game's numbers for: none, light smoke, dark smoke, limo.
Tints = { [0] = 0, 3, 2, 1 }

-- A value the server accepts for this key.
function ValidPart(key, v)
    local p = Parts[key]
    if not p or math.type(v) ~= 'integer' then return false end
    if p.colour then return PaintSet[v] == true end
    return v >= p.min and v <= p.max
end

---------------------------------------------------------------- what a list of changes comes to. Used by the shop's screen and by the server, which decides.
local function cost(prices, key, v)
    local p = Parts[key]
    if not p.price or v == p.stock then return 0 end
    local price = prices[p.price]
    if type(price) == 'table' then return price[math.min(v + 1, #price)] or 0 end
    return price or 0
end

local function current(build, key)
    local v = build[key]
    if v == nil then return Parts[key].stock end
    return v
end

-- saved: the build that was paid for. Returns the new build, the price and the keys that changed, or nil when something is not allowed.
function Quote(saved, prices, changes)
    if type(changes) ~= 'table' then return nil end
    local build, total, list = {}, 0, {}
    for k, v in pairs(saved) do build[k] = v end
    for key, v in pairs(changes) do
        if type(key) ~= 'string' or not ValidPart(key, v) then return nil end
        if current(saved, key) ~= v then
            build[key] = v
            list[#list + 1] = key
            total = total + cost(prices, key, v)
        end
    end
    -- Another kind of wheel is another wheel, also when its number stayed the same.
    if build.wheeltype ~= saved.wheeltype then
        for _, key in ipairs({ 'wheel', 'wheel_r' }) do
            local v = current(build, key)
            if current(saved, key) == v then total = total + cost(prices, key, v) end
        end
    end
    table.sort(list)
    return build, total, list
end
