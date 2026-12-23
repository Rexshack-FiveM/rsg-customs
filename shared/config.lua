Config = {}

Config.AutoDatabase = true    -- create the table on start (sql/rsg-customs.sql stays available for a manual import)
Config.OpenKey = 38           -- E, from inside the car
Config.Radius = 6.0           -- metres from the shop door or the work bay in which the prompt shows
Config.PayFrom = { 'cash', 'bank' } -- the first account that can pay the whole amount is used
Config.HideHsw = true         -- leave out upgrades the game keeps for Hao's Special Works cars
Config.Cooldown = 1000        -- ms between payments per player

Config.Blip = { sprite = 72, colour = 5, scale = 0.8 }      -- the shops (false for none)

-- Prices in dollars, before rsg-economy adds its service multiplier and the sales tax.
-- A list is one price per level: the first is the first upgrade, and the last counts for every level above it.
-- Going back to stock is free, except for paint.
Config.Prices = {
    engine       = { 1200, 2400, 4200, 6500, 8000 },
    brakes       = { 700, 1300, 2200, 3000 },
    transmission = { 1000, 1900, 3200, 4200 },
    suspension   = { 300, 550, 900, 1300, 1600 },
    armour       = { 1000, 2200, 3600, 5200, 7500 },
    turbo        = 5500,
    body         = 650,       -- every body part: spoiler, bumpers, skirts, exhaust, bonnet, roof and so on
    interior     = 400,       -- the parts from Benny's: dashboard, seats, steering wheel, ornaments and so on
    horn         = 350,
    livery       = 1200,
    paint        = 700,       -- primary
    paint2       = 450,       -- secondary
    pearl        = 500,
    wheels       = 900,
    wheelcolour  = 250,
    whitewalls   = 300,       -- the custom tyre design
    bulletproof  = 6000,
    lowgrip      = 1500,
    smoke        = 500,
    xenon        = 800,
    xenoncolour  = 350,
    neon         = 1100,      -- the tubes
    neoncolour   = 300,
    tint         = 350,
    plate        = 200,
}
-- Upgrades cost less on a cheap car and more on an expensive one: the price above is for a car of `base` dollars,
-- and changes with the square root of the car's list price, between `min` and `max` times. false: the same for every car.
Config.CarValue = { base = 25000, min = 0.4, max = 2.5 }

-- Repairs in the shop: the price of the dealership (rsg-dealership Config.Damage.RepairCost) times this. false: no repairs here.
Config.Repair = 1.25
Config.RepairMin = 50          -- the least a repair costs (a flat tyre, a dent), before rsg-economy

-- Car wash. $15 is what the game asks for it.
Config.Wash = {
    price = 15,
    speed = 2.0,              -- metres per second through the wash
    radius = 5.0,             -- metres from the entrance in which the prompt shows
    maxSize = { width = 2.7, length = 7.5, height = 2.6 }, -- bigger vehicles do not fit
    effects = 80.0,           -- others within this many metres see the rollers, soap and steam
    blip = { sprite = 100, colour = 3, scale = 0.7 }, -- false for none
}

-- Discord log (rsg-core webhook channel "customs").
Config.LogBuild = true
Config.LogRepair = true
Config.LogWash = false        -- small amounts, and many of them
Config.LogAlert = 25000       -- a bill of this much or more gets the alert level
