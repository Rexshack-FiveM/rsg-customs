-- From the game's own scripts (carmod_shop.c, carwash1.c, carwash2.c).
-- hidden: no icon on the map.
-- door: where the prompt shows. bay: where the car stands while it is worked on. exit: where it stands afterwards, facing out.
Shops = {
    { id = 'burton',  name = 'Los Santos Customs', door = vector3(-354.53, -135.40, 38.19), bay = vector4(-337.0, -137.4, 38.01, 271.0), exit = vector4(-348.04, -137.09, 38.01, 71.42) },
    { id = 'lamesa',  name = 'Los Santos Customs', door = vector3(724.52, -1089.08, 21.17), bay = vector4(730.85, -1088.34, 21.17, 319.34), exit = vector4(732.03, -1088.14, 21.17, 93.88) },
    { id = 'airport', name = 'Los Santos Customs', door = vector3(-1147.31, -1992.43, 12.18), bay = vector4(-1156.73, -2007.23, 12.18, 156.25), exit = vector4(-1151.20, -1996.88, 12.18, 315.68) },
    { id = 'harmony', name = 'Los Santos Customs', door = vector3(1174.71, 2644.45, 36.76), bay = vector4(1175.02, 2641.0, 36.75, 179.7), exit = vector4(1174.71, 2643.8, 36.76, 0.0) },
    { id = 'paleto',  name = "Beeker's Garage",    door = vector3(113.26, 6624.28, 30.79), bay = vector4(111.78, 6625.31, 30.79, 44.3), exit = vector4(113.26, 6624.28, 30.79, 224.7) },
    { id = 'bennys',  name = "Benny's",            door = vector3(-205.67, -1311.11, 30.30), bay = vector4(-211.89, -1324.11, 29.89, 163.9), exit = vector4(-205.99, -1316.04, 29.89, 358.76) },
    -- Inside the LS Car Meet (rsg-carmeet). The place comes from am_mp_car_meet_property.c, the headings and the exit are estimates. Members of the meet get a discount.
    { id = 'carmeet', name = 'LS Car Meet',        door = vector3(-2161.99, 1155.64, -25.37), bay = vector4(-2161.99, 1155.64, -25.37, 90.0), exit = vector4(-2153.5, 1154.2, -25.37, 270.0), hidden = true, club = true },
}

-- The shutters. They open by themselves when a car comes near.
ShopDoors = {
    { 'prop_com_ls_door_01', vector3(-356.09, -134.77, 40.01) },
    { 'prop_id2_11_gdoor', vector3(723.12, -1088.83, 23.28) },
    { 'prop_com_ls_door_01', vector3(-1145.90, -1991.14, 14.18) },
    { 'v_ilev_carmod3door', vector3(1182.31, 2645.24, 38.81) },
    { 'v_ilev_carmod3door', vector3(1174.65, 2645.24, 38.68) },
    { 'v_ilev_carmod3door', vector3(108.85, 6617.88, 32.67) },
    { 'v_ilev_carmod3door', vector3(114.32, 6623.23, 32.72) },
    { 'lr_prop_supermod_door_01', vector3(-205.70, -1310.69, 30.30) },
}

-- start to finish is the way through. The rest are the machines along it: heading and width are the game's own.
-- ipl: the brushes that are part of the map, swapped for moving ones while somebody is washed.
Washes = {
    { id = 'innocence', start = vector3(47.68, -1391.86, 28.41), finish = vector3(-5.46, -1391.86, 28.30), heading = 90.0,
      soap = { pos = vector3(37.0, -1391.84, 30.9), heading = 270.0, width = 4.0 },
      roller = { pos = vector3(28.3, -1391.84, 30.8), heading = 90.0, low = 28.91 },
      brushes = { pos = vector3(20.9, -1391.84, 28.33), heading = 90.0, width = 3.25 },
      rinse = { pos = vector3(13.65, -1391.84, 30.9), heading = 90.0, width = 4.0 },
      dryer = { pos = vector3(6.69, -1391.84, 32.21), heading = 90.0 },
      ipl = { 'Carwash_with_spinners', 'Carwash_without_spinners' } },
    { id = 'littleseoul', start = vector3(-700.10, -922.2, 18.4), finish = vector3(-700.10, -943.6, 18.01), heading = 180.0,
      soap = { pos = vector3(-699.97, -927.7, 20.83), heading = 0.0, width = 4.85 },
      roller = { pos = vector3(-699.97, -931.7, 21.3), heading = 0.0, low = 18.56 },
      brushes = { pos = vector3(-699.97, -935.0, 18.1), heading = 180.0, width = 3.6 },
      rinse = { pos = vector3(-699.97, -938.8, 20.83), heading = 180.0, width = 4.85 },
      ipl = { 'KT_CarWash', 'KT_CarWash_NoBrush' } },
}
