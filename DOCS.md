# rsg-customs documentation

> **For FiveM for GTA V Enhanced only.**

## Overview
The server owns the prices, the payment and the saved build of every car. The client previews and sends what the player picked. Data source: the decompiled scripts `carmod_shop.c`, `carwash1.c` and `carwash2.c`.

## Requirements
rsg-core 2.14.3, rsg-dealership 1.10.0, oxmysql. Optional: rsg-economy (prices, sales tax), rsg-anticheat (told before the car is moved).

## A build
A build is a table of whole numbers, with one key per thing that can be changed (`shared/parts.lua`). Anything it does not name is stock.
- It is stored per plate and put in the state bag `rsg_customs` (`{ rev, build }`) of the car. The game that controls the car puts the parts on. The colour of the headlights and the tyre settings are set by every game for itself, because the game does not pass them on.
- A car from the dealership gets a random colour each time it is collected. From the first payment on it keeps the colours it had in the shop.
- Leaving the shop, dropping out of the car, disconnecting and stopping the resource all put the paid build back.

## Prices
- `Config.Prices`: one price, or a list with a price per level. `Config.CarValue` makes upgrades cheaper on cheap cars and dearer on expensive ones: price x square root of (list price / `base`), between `min` and `max`.
- Every price goes through rsg-economy as `service`, once per visit, so the price shown is the price paid. The server refuses a payment above the total on the player's screen.
- Back to stock is free, except paint. Another wheel type counts as another wheel.
- Payment comes from the first account in `Config.PayFrom` that can pay the whole amount.
- Ledger reasons: `service:customs`, `service:repair`, `service:carwash`, `refund:customs`.
- Repairs cost the price of the dealership for the same damage x `Config.Repair`, at least `Config.RepairMin`.

## Configuration
`shared/config.lua`:
| Option | Purpose |
|---|---|
| `OpenKey`, `Radius` | The key and the distance of the prompt |
| `PayFrom`, `Prices`, `CarValue` | Money |
| `Repair`, `RepairMin` | Repairs, or `Repair = false` |
| `HideHsw` | Leaves out the upgrades of Hao's Special Works |
| `Cooldown` | Milliseconds between payments |
| `Wash` | Price, speed, biggest vehicle, view distance and blip of the car washes |
| `Blip` | Blip of the shops, or `false` |
| `LogBuild`, `LogRepair`, `LogWash`, `LogAlert` | Discord log |

`shared/locations.lua` holds the doors, work bays, exits and shutters of the shops, and the way through the washes with their machines. The work bays of Burton and Harmony are worked out from the other shops and should be checked in game.

## Who can use it
- Shops: the owner, at the wheel, of a car that was collected at rsg-dealership. One car per shop at a time.
- Washes: anybody at the wheel of a car or motorcycle that fits. One at a time.

## Why the E key
The player sits in the car, where rsg-target is off.

## Exports
Server: `GetBuild(plate)` (the saved build or `nil`), `IsInShop(src)`. Client: `IsOpen()`, `ApplyBuild(vehicle, build)` (only on a car that is not networked).

## Events used
From rsg-dealership (server): `rsg-dealership:server:carSpawned (vehicle, plate)`, `rsg-dealership:server:carGone (plate)`, `rsg-dealership:server:plateChanged (old, new)`, and the export `GetSpawnedCar(netId)`.

## Database
`rsg_customs_vehicles`: `plate` (key), `build` (JSON), `spent`, `updated`. A row is removed when the car is repossessed or the character of its owner is deleted.

## Security
- The server checks distance, the driver, the owner, being alive, every key and value, the price and a cooldown.
- When saving fails, the money is given back.
- Per-player state is cleared on disconnect and on a character change.

## Discord log
Channel `customs`: `set rsg_webhook_customs "..."`. Events: `build`, `repair`, `wash`. Switches: `Config.LogBuild`, `Config.LogRepair`, `Config.LogWash`, `Config.LogAlert`.

## Left out
Hao's Special Works upgrades, interior and dashboard colours, roof liveries, and vehicle extras.

## Not tested in game
To check: the shutters, how the car stands in each bay, the camera in the small shops, the names of parts, how the build comes back on collecting, and the rollers, soap and sound of the washes.

## 1.0.1: fixes

- The hold of one car per shop can no longer be passed with an unusual shop number.
- A shop is free again when the player in it is knocked out, gone or far away.
- Changing something while a payment is being handled no longer shows that change as paid.

## 1.1.0
The client export `ApplyBuild`, for the cars rsg-housing shows in the garage of a mansion.

## Support
https://buymeacoffee.com/rexshack | https://rexshack.tebex.store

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
