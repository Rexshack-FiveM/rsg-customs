# rsg-customs

> **For FiveM for GTA V Enhanced only.** Not tested on a live server.

Car customs shops and car washes for the RSG framework. The shops, the parts, the names, the paints and the washes come from the game's own scripts and are part of the base game, so no MLO is needed.

## The shops
Los Santos Customs in Burton, La Mesa, at the airport and in Harmony, Beeker's Garage in Paleto Bay, Benny's, and the workshop inside the LS Car Meet (rsg-carmeet).

1. Drive your own car (bought at rsg-dealership) up to the door. The shutter opens by itself. Press `E`.
2. The car is put in the bay. Pick a part and it shows on your car straight away. Drag to look around, scroll to zoom.
3. Try as many things as you like. The panel adds up the price. Press **Pay** when you are happy.
4. Close the panel with `Esc`. Whatever you did not pay for comes off again.

What you paid for is saved with the car. It is back on when you return the car and collect it again, also after a server restart.

- **Performance:** engine, brakes, transmission, suspension, armour, turbo
- **Body:** spoiler, bumpers, skirts, exhaust, roll cage, grille, hood, fenders, roof
- **Paint:** primary and secondary (gloss, matte, metal), pearlescent, liveries
- **Wheels:** every wheel type and its colour, tyre design, bulletproof and low grip tyres, tyre smoke
- **Lights:** xenon in 13 colours, neon tubes and their colour
- **Extras:** window tint, licence plate style, horn
- **Interior and details:** everything Benny's offers on the cars that have it

Only parts the car really has are shown. A damaged car can be repaired in the shop as well.

## The car washes
Innocence Boulevard and Little Seoul. Drive to the entrance and press `E` ($15). The car goes through by itself, with rollers, soap, water and steam that everybody nearby sees.

## Install
1. Requires rsg-core 2.14.3 (it adds the Discord channel), rsg-dealership 1.10.0 (it tells this resource which cars are out) and oxmysql. rsg-economy is used when it runs.
2. Add `ensure rsg-customs` to server.cfg after rsg-dealership.
3. The table `rsg_customs_vehicles` is created on the first start. `sql/rsg-customs.sql` is there for a manual import.

Prices and settings: `shared/config.lua`. Places: `shared/locations.lua`. Language: `setr rsg_locale "en"` (en, de, el, es, fr, ja, nl, pl, pt-br, ro).

See DOCS.md for details.

## Discord log
Uses the shared webhook system of rsg-core, channel `customs`. Set `set rsg_webhook_customs "https://discord.com/api/webhooks/..."` (or the default `set rsg_webhook`) in server.cfg. Nothing is sent until a webhook is set.
Logged: paid changes (`Config.LogBuild`, alert level from `Config.LogAlert`), repairs (`Config.LogRepair`) and car washes (`Config.LogWash`, off).

## 1.0.1: fixes

- The hold of one car per shop can no longer be passed with an unusual shop number.
- A shop is free again when the player in it is knocked out, gone or far away.
- Changing something while a payment is being handled no longer shows that change as paid.

## 1.1.0
Cars parked at a mansion of rsg-housing 1.3.0 are shown there with their paint and parts.

## Support
- https://buymeacoffee.com/rexshack
- https://rexshack.tebex.store

## 1.2.0: the owned car wash
The server event `rsg-customs:server:washPaid (src, wash id, price without tax)` fires after a paid wash. rsg-carwash gives its owner a part of what players pay at `innocence`.

## 1.2.1: clean-up
Unused code is gone. Nothing works differently.

## 1.3.0: the workshop at the car meet
A seventh shop, inside the LS Car Meet of rsg-carmeet, without an icon on the map (`hidden` in `shared/locations.lua`). Same parts and prices; members get 5, 10 or 15% off everything except repairs, by their car meet level. How the car stands in the bay and where it comes out are estimates to check in game.

## 1.3.1: fix
The shop menu no longer shows the word "null" in sections without tabs.

## 1.3.2: custom number plates
A car that gets another number plate (rsg-dealership 1.15.0, rsg-mechanic 1.3.0) keeps its parts and paint.

## 1.3.3: fix
The refund for a car that could not be saved still arrives when the player leaves the server in that moment. Needs rsg-core 2.24.0.

## License
Copyright (C) 2026 RexShack. Released under the [GNU General Public License v3.0](LICENSE) (GPLv3).
