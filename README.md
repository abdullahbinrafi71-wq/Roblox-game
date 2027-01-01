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

- You spawn in front of your own empty store. Walk onto the small orange **Claim this store** pad at the door. It buys on touch, no key needed: the sign above the door changes to your name and the pad disappears.
- You start with **Rs 1,000**. The store is empty, so build it: just inside the door there is one tidy row of pads, each with a small label, its price, and a dot that is green when you can afford it and red when you cannot. Step on **Shelf  Rs 150**. A shelf appears.
- Step on **Till  Rs 500** the same way. Shoppers only arrive once you have a stocked shelf and a till. Nothing needs a key press: stepping on a pad buys it.
- Walk to a shelf and hold **E** to restock it (only shelves use a key; pads buy on touch). It costs Rs 20 to Rs 60 depending on the item, and a new shelf arrives lightly stocked.
- Shoppers walk in, take an item, queue at a till and pay you. A green `+Rs` pops up.
- Everything is bought on one row of pads just inside the door, left to right: **Claim**, **Shelf Rs 150**, **Till Rs 500**, **Cashier Rs 800**, **Stocker Rs 800**, **Price Up Rs 750** (up to level 4), **Parking Rs 2,500** (a lot and more shoppers), **Bakery Rs 3,000** (bread and cake, the two best items), **2nd Floor Rs 5,000** (two more shelves upstairs). Step on a pad to buy it.
- Up to 6 shelves and 5 tills per store.
- Shoppers arrive slowly when the store is small and faster as it grows. Two things speed them up: the build (every shelf, till, bakery and parking spot adds shoppers) and your wealth (Rs 1,000, Rs 3,000, Rs 8,000 and Rs 20,000 each step the pace up). One shelf and one till means a shopper every 7 seconds or so; a full store with money in the bank is a steady rush. It never floods at the start.
- The board beside your store lists the five richest owners and the best store on the server.
- Your store is saved: shelves, tills, cashier, stocker, price level, parking, bakery, second floor and your cash all come back the next time you join. A brand new player starts with an empty store. The line at the bottom of the screen always shows who is richest.

## If something goes wrong

- **Red text in Output** means an error. Copy the whole red line and open an issue here with it.
- **No map on Play:** the script must be a Script (not a LocalScript) inside **ServerScriptService**, named `SupermarketEmpire`.
- **A pad does nothing:** the store has to be claimed first, and you must stand on the pad of the plot you claimed.
- **Nobody walks in:** the store needs an owner and at least one shelf with stock. Restock first.
- **Shoppers pass through a wall:** they are simple moving blocks, not real pathfinding. Harmless, and the first fix for a later version.
- **Rs instead of the rupee sign** is on purpose: some Roblox fonts draw the rupee sign as an empty box.

## What is on screen

Only three things, kept small so they never cover the game: the cash counter and star rating at the top, the "The Richest is ... with Rs ..." line at the bottom, and a green +Rs popup for about five seconds after each sale. Everything else you do happens on the pads in the world, and each pad's dot shows at a glance what you can afford.

## Changing things

The top of the file has every number and colour in one place:

- `START_CASH` - starting money (Rs 1,000).
- `SHELF_COST`, `TILL_COST`, `CASHIER_COST`, `STOCKER_COST`, `PRICE_COST`, `PARKING_COST`, `BAKERY_COST`, `FLOOR_COST` - every price.
- `MAX_SHELVES`, `MAX_TILLS` - how many you can build.
- `ITEMS` - each product's name, price, shelf size and restock cost.
- `SLOT_SPACING` - how far apart players' private plots are.
- `COL` and `SHELF_COLORS` - every colour in the map and the UI.

Change a value, paste the whole file again, done.

## Status

Written 31 December 2026. The file was syntax-checked but not run inside Roblox Studio here, so if the first play throws an error, open an issue with the red line from Output and it gets fixed.
