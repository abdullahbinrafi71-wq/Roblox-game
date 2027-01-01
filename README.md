# Roblox-game - My Supermarket Empire

A Roblox supermarket tycoon in **one Lua file**. You paste it once into Roblox Studio and the whole game appears: the bright cartoon map, your own store, shelves, stocking, shoppers who walk in and pay, tills, cash, staff, upgrades, zone unlocks and the leaderboards.

Every player gets their own private store on their own plot, so nobody else can see your shop or your claim pad.

Everything is in one file on purpose: to change something, edit the file and paste it again. No second script, no LocalScript, nothing else to set up.

## The file

**[`SupermarketEmpire.lua`](./SupermarketEmpire.lua)** - that is the whole game.

## What you need

- A Roblox account (the one you already play with).
- A Windows PC or laptop with **Roblox Studio** installed: roblox.com/create, Download Studio, install, sign in.
- About 10 minutes.

## Step by step

1. **Open Studio.** Sign in, click **New**, choose the **Baseplate** template.
2. **Open the script list.** In the top ribbon click **View**, then tick **Explorer** and **Output**.
3. **Make the script.** In Explorer find **ServerScriptService**. Hover it, click the **+** that appears, choose **Script**. A script opens with `print("Hello world!")`. Select that line and delete it.
4. **Name it.** Right-click the script in Explorer, **Rename**, type `SupermarketEmpire`.
5. **Paste the game.** Open `SupermarketEmpire.lua` in this repo, click **Raw**, select all (Ctrl+A), copy (Ctrl+C). Click inside the script in Studio, Ctrl+A, then Ctrl+V.
6. **Press Play** (or F5). The map builds itself in about a second and you spawn on the path, facing four shops.
7. **Publish.** File, **Publish to Roblox As...**, name it `My Supermarket Empire`, click **Create**.

That is the whole setup. One script, one paste.

## How to play it

- You spawn in front of your own empty store. Walk onto the orange **Claim this store** circle at the door. It buys on touch, no key needed: the sign above the door changes to your name and the circle disappears.
- You start with **$0** and **0 stars**. The store is empty except for the paying counter. The **first shelf is free**: step on the **Shelf** circle and a shelf appears at the far end of the store.
- That is what brings shoppers in. They arrive slowly at first.
- Stand behind the paying counter (the green patch on the floor behind it) to get paid: a shopper takes items, walks to the counter and waits. Money only comes in while you are standing in that gap, facing the customer. The counter is on the left wall, straight, with a clear space behind it. If you are away, they wait a while and then leave without paying.
- Later shelf purchases come in waves: the second purchase builds 2 shelves, the third 4, the fourth 6, up to 6 shelves in the store.
- Shelves run along the far wall with a name board on top: MILK, VEGETABLES, SNACKS, SOAP, BREAD, CAKE. Each level is filled with the goods, and a shelf visibly empties as it sells.
- When a shelf runs out, restock it: step on the **Order stock** circle (or use the phone on the wall by the counter). A delivery truck drives up in front of the store, a worker drops a box, you pick the box up by walking into it, carry it to the matching shelf and touch the shelf. It refills and sells again.
- Shoppers walk in, take an item, queue at a till and pay you. A green `+$` pops up.
- A short tutorial at the top left walks you through it: claim the store, buy the free shelf, stand at the counter, order stock when a shelf empties. It disappears once you have done all four.
- Each pad is a flat green disc on the floor with its name floating above it and a price pill beside the name: green when you can afford it, red when you cannot.
- The purchase pads are circles spread around the entrance: **Claim** and **Shelf** and **Till** near the door, **Cashier** and **Stocker** on the sides, **Price Up**, **Parking**, **Bakery** and **2nd Floor** around them. Each circle has a small label with its price and a dot that is green when you can afford it and red when you cannot. Step on one to buy.
- Up to 6 shelves and 5 tills per store.
- Shoppers arrive slowly when the store is small and faster as it grows. Two things speed them up: the build (every shelf, till, bakery and parking spot adds shoppers) and your wealth ($1,000, $3,000, $8,000 and $20,000 each step the pace up). One shelf and one till means a shopper every 7 seconds or so; a full store with money in the bank is a steady rush. It never floods at the start.
- The board beside your store lists the five richest owners and the best store on the server.
- The store has real glass windows on the front and both sides, framed so they read as windows, and the ceiling panels are real lights (PointLights) that light the room, so it stays readable in dark settings.
- About one shopper in ten is a VIP: gold clothes, a glowing crown and a VIP tag, and they pay triple for the same item (a $10 sale pays $30). The sale popup shows "+$30 VIP!" so it is easy to spot.
- Customers, staff and cafe guests are proper blocky Roblox characters: head with a face and hair (three hair styles), torso, two arms and two legs, different shirt and trouser colours per person, and a walk animation (arms and legs swing, head bobs) plus an idle sway and a seated pose.
- Inside there is a cafe corner too: four wooden tables with checkered cloths, chairs with red cushions, plates, cutlery, cups, and customers sitting at them, plus a display table with goods and plants.
- Outside: vivid grass, sand, a concrete pavement and path with kerbs, layered trees and four palm trees, hedges, a white two-rail fence, a street lamp and a SUPERMARKET EMPIRE plot sign, under a bright sky with a saturation boost. The purchase circles sit flush with the floor and never block you, so you can walk straight in.
- Your store is saved: shelves, tills, cashier, stocker, price level, parking, bakery, second floor and your cash all come back the next time you join. A brand new player starts with an empty store. The line at the bottom of the screen always shows who is richest.

## If something goes wrong

- **Red text in Output** means an error. Copy the whole red line and open an issue here with it.
- **No map on Play:** the script must be a Script (not a LocalScript) inside **ServerScriptService**, named `SupermarketEmpire`.
- **A pad does nothing:** the store has to be claimed first, and you must stand on the pad of the plot you claimed.
- **Nobody walks in:** the store needs an owner and at least one shelf with stock. Restock first.
- **Shoppers pass through a wall:** they are simple moving blocks, not real pathfinding. Harmless, and the first fix for a later version.

## What is on screen

Only three things, kept small so they never cover the game: the cash counter and star rating at the top, the "The Richest is ... with $..." line at the bottom, and a green +$ popup for about five seconds after each sale. Everything else you do happens on the pads in the world, and each pad's dot shows at a glance what you can afford.

## Changing things

The top of the file has every number and colour in one place:

- `START_CASH` - starting money ($0).
- `SHELF_COST`, `TILL_COST`, `CASHIER_COST`, `STOCKER_COST`, `PRICE_COST`, `PARKING_COST`, `BAKERY_COST`, `FLOOR_COST` - every price.
- `MAX_SHELVES`, `MAX_TILLS` - how many you can build.
- `ITEMS` - each product's name, price, shelf size and restock cost.
- `SLOT_SPACING` - how far apart players' private plots are.
- `COL` and `SHELF_COLORS` - every colour in the map and the UI.

Change a value, paste the whole file again, done.

## Status

Written 31 December 2026. The file was syntax-checked but not run inside Roblox Studio here, so if the first play throws an error, open an issue with the red line from Output and it gets fixed.
