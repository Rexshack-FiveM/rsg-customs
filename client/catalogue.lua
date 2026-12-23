-- The sections of the shop and what is on offer in each, for the car that is in.
Catalogue = {}

-- Horn names by the game's own identifier (carmod_shop.c): identifier, text label, English name.
local HORNS = {}
for _, h in ipairs({
    { 'HORN_TRUCK', 'CMOD_HRN_TRK', 'Truck Horn' }, { 'HORN_COP', 'CMOD_HRN_COP', 'Cop Horn' }, { 'HORN_CLOWN', 'CMOD_HRN_CLO', 'Clown Horn' },
    { 'HORN_MUSICAL_1', 'CMOD_HRN_MUS1', 'Musical Horn 1' }, { 'HORN_MUSICAL_2', 'CMOD_HRN_MUS2', 'Musical Horn 2' }, { 'HORN_MUSICAL_3', 'CMOD_HRN_MUS3', 'Musical Horn 3' },
    { 'HORN_MUSICAL_4', 'CMOD_HRN_MUS4', 'Musical Horn 4' }, { 'HORN_MUSICAL_5', 'CMOD_HRN_MUS5', 'Musical Horn 5' }, { 'HORN_SAD_TROMBONE', 'CMOD_HRN_SAD', 'Sad Trombone' },
    { 'HORN_INDI_1', false, 'Star Spangled Banner 1' }, { 'HORN_INDI_2', false, 'Star Spangled Banner 2' }, { 'HORN_INDI_3', false, 'Star Spangled Banner 3' }, { 'HORN_INDI_4', false, 'Star Spangled Banner 4' },
    { 'HORN_HIPS1', false, 'Jazz Horn 1' }, { 'HORN_HIPS2', false, 'Jazz Horn 2' }, { 'HORN_HIPS3', false, 'Jazz Horn 3' }, { 'HORN_HIPS4', false, 'Jazz Horn Loop' },
    { 'HORN_CNOTE_C0', false, 'Scale - Do' }, { 'HORN_CNOTE_D0', false, 'Scale - Re' }, { 'HORN_CNOTE_E0', false, 'Scale - Mi' }, { 'HORN_CNOTE_F0', false, 'Scale - Fa' },
    { 'HORN_CNOTE_G0', false, 'Scale - Sol' }, { 'HORN_CNOTE_A0', false, 'Scale - La' }, { 'HORN_CNOTE_B0', false, 'Scale - Ti' }, { 'HORN_CNOTE_C1', false, 'Scale - Do (high)' },
    { 'HORN_CLAS1', false, 'Classical Horn 1' }, { 'HORN_CLAS2', false, 'Classical Horn 2' }, { 'HORN_CLAS3', false, 'Classical Horn 3' }, { 'HORN_CLAS4', false, 'Classical Horn 4' },
    { 'HORN_CLAS5', false, 'Classical Horn 5' }, { 'HORN_CLAS6', false, 'Classical Horn 6' }, { 'HORN_CLAS7', false, 'Classical Horn 7' }, { 'HORN_LUXE1', false, 'Classical Horn 8' },
    { 'HORN_LUXE2', false, 'Classical Horn Loop 1' }, { 'HORN_LUXE3', false, 'Classical Horn Loop 2' }, { 'HORN_LOWRDER1', false, 'San Andreas Loop' }, { 'HORN_LOWRDER2', false, 'Liberty City Loop' },
    { 'HORN_HWEEN1', false, 'Halloween Loop 1' }, { 'HORN_HWEEN2', false, 'Halloween Loop 2' }, { 'HORN_XM15_1', false, 'Festive Loop 1' }, { 'HORN_XM15_2', false, 'Festive Loop 2' }, { 'HORN_XM15_3', false, 'Festive Loop 3' },
}) do HORNS[joaat(h[1]) & 0xFFFFFFFF] = { h[2] or h[1], h[3] } end

local PLATES = { [0] = { 'CMOD_PLA_0', 'Blue on White 1' }, { 'CMOD_PLA_4', 'Yellow on Black' }, { 'CMOD_PLA_3', 'Yellow on Blue' }, { 'CMOD_PLA_1', 'Blue on White 2' }, { 'CMOD_PLA_2', 'Blue on White 3' }, { false, 'North Yankton' } }
-- Wheel types in the game's order, with the text label of each (func_2002).
local WHEELS = { [0] = { 'CMOD_WHE1_5', 'Sport' }, { 'CMOD_WHE1_3', 'Muscle' }, { 'CMOD_WHE1_2', 'Lowrider' }, { 'CMOD_WHE1_6', 'SUV' }, { 'CMOD_WHE1_4', 'Off-road' }, { 'CMOD_WHE1_7', 'Tuner' },
    { 'CMOD_WHE1_0', 'Bike' }, { 'CMOD_WHE1_1', 'High End' }, { 'CMOD_WHE1_8', "Benny's Originals" }, { 'CMOD_WHE1_9', "Benny's Bespoke" }, { 'CMOD_WHE1_10', 'Open Wheel' }, { 'CMOD_WHE1_11', 'Street' }, { 'CMOD_WHE1_12', 'Track' } }

-- The game's own text, in the language of the player's game. fallback when it has none.
local function text(label, fallback)
    if type(label) == 'string' and label ~= '' then
        local s = GetLabelText(label)
        if s and s ~= '' and s ~= 'NULL' then return s end
    end
    return fallback
end

function Catalogue.load()
    if HasThisAdditionalTextLoaded('mod_mnu', 10) then return end
    ClearAdditionalText(10, true)
    RequestAdditionalText('mod_mnu', 10)
    local limit = GetGameTimer() + 3000
    while not HasThisAdditionalTextLoaded('mod_mnu', 10) and GetGameTimer() < limit do Wait(50) end
end

local function hidden(veh, slot, i)
    if not Config.HideHsw or not IsVehicleModHswExclusive then return false end
    local v = IsVehicleModHswExclusive(veh, slot, i)
    return v == true or v == 1
end

local function modName(veh, key, slot, i, name)
    if key == 'horn' then
        local h = HORNS[(GetVehicleModIdentifierHash(veh, slot, i) or 0) & 0xFFFFFFFF]
        if h then return text(h[1], h[2]) end
    end
    return text(GetModTextLabel(veh, slot, i), L('part_n', name, i + 1))
end

---------------------------------------------------------------- sections
-- id, group, and the view of the camera: turn (0 is the front of the car), height, and how near.
local LIST = {
    { 'engine', 'performance', 20, 14 }, { 'brakes', 'performance', 60, 6 }, { 'transmission', 'performance', 60, 8 }, { 'suspension', 'performance', 80, 4 }, { 'armour', 'performance', 40, 12 },
    { 'turbo', 'performance', 20, 14 },
    { 'spoiler', 'body', 160, 18 }, { 'bumper_f', 'body', 15, 5 }, { 'bumper_r', 'body', 165, 6 }, { 'skirt', 'body', 80, 5 }, { 'exhaust', 'body', 160, 3 }, { 'frame', 'body', 60, 14 },
    { 'grille', 'body', 5, 6 }, { 'hood', 'body', 15, 24 }, { 'fender_l', 'body', -50, 8 }, { 'fender_r', 'body', 50, 8 }, { 'roof', 'body', 45, 32 },
    { 'paint1', 'paint', 35, 12 }, { 'paint2', 'paint', 35, 12 }, { 'pearl', 'paint', 35, 12 }, { 'livery', 'paint', 60, 14 }, { 'oldlivery', 'paint', 60, 14 },
    { 'wheel', 'wheels', 75, 3 }, { 'wheel_r', 'wheels', 105, 3 }, { 'wheelcolour', 'wheels', 75, 3 }, { 'whitewalls', 'wheels', 75, 3 }, { 'tyres', 'wheels', 75, 3 }, { 'smoke', 'wheels', 120, 4 },
    { 'lights', 'lights', 12, 6 }, { 'neon', 'lights', 50, 6 }, { 'neoncolour', 'lights', 50, 6 },
    { 'tint', 'extras', 70, 10 }, { 'plate', 'extras', 178, 5 }, { 'horn', 'extras', 20, 10 },
}
for slot = 25, 46 do LIST[#LIST + 1] = { 's' .. slot, 'interior', 60, 16 } end

local views = {}
for _, s in ipairs(LIST) do views[s[1]] = s end
function Catalogue.view(id) return views[id] end

local function sectionName(veh, id)
    local slot = tonumber(id:match('^s(%d+)$'))
    if not slot then return L('sec_' .. id) end
    local name = GetModSlotName(veh, slot) -- some cars use a slot for something else
    if type(name) == 'string' and name ~= '' then return text(name, name:find('_') and L('slot_' .. slot) or name) end
    return L('slot_' .. slot)
end

local function has(veh, id)
    local p = Parts[id]
    local class = GetVehicleClass(veh)
    local bike = class == 8
    if id == 'wheel_r' then return bike and GetNumVehicleMods(veh, 24) > 0 end
    if p and p.mod then return GetNumVehicleMods(veh, p.mod) > 0 end
    if id == 'oldlivery' then return GetVehicleLiveryCount(veh) > 0 and GetNumVehicleMods(veh, 48) == 0 end
    if id == 'whitewalls' then return GetVehicleMod(veh, 23) ~= -1 or GetNumVehicleMods(veh, 23) > 0 end
    if id == 'neon' or id == 'neoncolour' or id == 'tint' then return not bike end
    return true
end

function Catalogue.sections(veh)
    local out = {}
    for _, s in ipairs(LIST) do
        if has(veh, s[1]) then out[#out + 1] = { id = s[1], group = s[2], name = sectionName(veh, s[1]) } end
    end
    return out
end

---------------------------------------------------------------- options
-- Returns the options of a section, its tabs and the tab shown when it has them, and a note. An option: set (the changes it makes), name, swatch.
function Catalogue.options(veh, id, tab, draft)
    local out, note = {}, nil
    local function add(set, name, swatch) out[#out + 1] = { set = set, name = name, swatch = swatch } end
    local p = Parts[id]

    if id == 'wheel' or id == 'wheel_r' then
        local tabs = {}
        for t = 0, #WHEELS do
            if (GetVehicleClass(veh) == 8) == (t == 6) then tabs[#tabs + 1] = { id = t, name = text(WHEELS[t][1], WHEELS[t][2]) } end
        end
        tab = math.tointeger(tab)
        local known = false
        for _, t in ipairs(tabs) do known = known or t.id == tab end
        if not known then
            tab = tabs[1].id
            for _, t in ipairs(tabs) do if t.id == draft.wheeltype then tab = t.id end end
        end
        add({ [id] = -1 }, L('stock'))
        -- The number and the names of the wheels depend on the type that is set. ApplyBuild puts the car back right after.
        SetVehicleWheelType(veh, tab)
        for i = 0, GetNumVehicleMods(veh, p.mod) - 1 do
            add({ [id] = i, wheeltype = tab }, modName(veh, id, p.mod, i, L('sec_' .. id)))
        end
        ApplyBuild(veh, draft)
        return out, tabs, tab
    end

    if p and p.colour then
        local tabs = {}
        for _, g in ipairs({ 'gloss', 'matte', 'metal' }) do tabs[#tabs + 1] = { id = g, name = L('paint_' .. g) } end
        if id == 'pearl' then tabs, tab = nil, 'gloss' elseif not Paints[tab] then tab = 'gloss' end
        for _, c in ipairs(Paints[tab]) do add({ [id] = c[1] }, text(c[2], c[3]), c[4]) end
        return out, tabs, tab
    end

    if p and p.mod then
        local name = sectionName(veh, id)
        add({ [id] = -1 }, L('stock'))
        for i = 0, GetNumVehicleMods(veh, p.mod) - 1 do
            if not hidden(veh, p.mod, i) then add({ [id] = i }, modName(veh, id, p.mod, i, name)) end
        end
    elseif id == 'turbo' then
        add({ turbo = 0 }, L('none')) add({ turbo = 1 }, text('CMOD_TUR_1', 'Turbo Tuning'))
    elseif id == 'oldlivery' then
        for i = 0, GetVehicleLiveryCount(veh) - 1 do add({ oldlivery = i }, text(GetLiveryName(veh, i), L('part_n', L('sec_oldlivery'), i + 1))) end
    elseif id == 'whitewalls' then
        add({ whitewalls = 0 }, text('CMOD_TYR_0', 'Stock Tires')) 
        if (draft.wheel or -1) == -1 then return out, nil, nil, L('note_wheels') end -- the design only exists on wheels from the shop
        add({ whitewalls = 1 }, text('CMOD_TYR_1', 'Custom Tires'))
    elseif id == 'tyres' then
        add({ bulletproof = 0, lowgrip = 0 }, text('CMOD_TYR_STT', 'Standard Tires'))
        add({ bulletproof = 1, lowgrip = 0 }, text('CMOD_TYR_2', 'Bulletproof Tires'))
        add({ bulletproof = 0, lowgrip = 1 }, text('CMOD_TYR_LG', 'Low Grip Tires'))
    elseif id == 'smoke' then
        note = L('note_smoke')
        add({ smoke = 0 }, L('stock'))
        for i, s in ipairs(Smokes) do add({ smoke = i }, text(s[4], s[5]), ('%02x%02x%02x'):format(s[1], s[2], s[3])) end
    elseif id == 'lights' then
        add({ xenon = 0, xenoncolour = -1 }, text('CMOD_LGT_0', 'Stock Lights'))
        add({ xenon = 1, xenoncolour = -1 }, text('CMOD_LGT_1', 'Xenon Lights'))
        for i, n in ipairs(Neons) do add({ xenon = 1, xenoncolour = i - 1 }, L('xenon_n', text('CMOD_NEONCOL_' .. (i - 1), n[4])), ('%02x%02x%02x'):format(n[1], n[2], n[3])) end
    elseif id == 'neon' then
        for i = 0, #NeonLayouts do add({ neon = i }, L('neon_' .. i)) end
    elseif id == 'neoncolour' then
        for i, n in ipairs(Neons) do add({ neoncolour = i, neon = (draft.neon or 0) == 0 and #NeonLayouts or nil }, text('CMOD_NEONCOL_' .. (i - 1), n[4]), ('%02x%02x%02x'):format(n[1], n[2], n[3])) end
    elseif id == 'tint' then
        add({ tint = 0 }, L('none'))
        for i, n in ipairs({ 'Light Smoke', 'Dark Smoke', 'Limo' }) do add({ tint = i }, text('CMOD_WIN_' .. i, n)) end
    elseif id == 'plate' then
        for i = 0, math.min(GetNumberOfVehicleNumberPlates() - 1, Parts.plate.max) do
            local n = PLATES[i]
            add({ plate = i }, n and text(n[1], n[2]) or L('part_n', L('sec_plate'), i + 1))
        end
    end
    return out, nil, nil, note
end
