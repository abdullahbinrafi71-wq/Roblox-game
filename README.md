# Roblox-game - My Supermarket Empire

A Roblox supermarket tycoon in **one Lua file**. You paste it once into Roblox Studio and the whole game appears: the bright cartoon map, four shop plots, shelves, stocking, shoppers who walk in and pay, tills, cash, staff, upgrades, zone unlocks, the chunky on-screen UI and the leaderboards.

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

- Walk into a free shop and stand on the orange **Claim this store** pad. Hold **E**. The sign above the door changes to your name. One store each.
- Walk to a shelf, hold **E** to restock it. It costs Rs 20 to Rs 60 depending on the item.
- Shoppers walk in, take an item, queue at a till and pay you. A green `+Rs` pops up.
- The cards on the right show what each upgrade costs. Stand on the matching pad outside your door and hold **E** to buy it:
  - **Price Upgrade** Rs 750, up to level 4: every item sells for more.
  - **Extra Till** Rs 1,500: another till, so more shoppers at once.
  - **Parking** Rs 2,500: a lot outside and more shoppers.
  - **Bakery** Rs 3,000: bread and cake, the two best items.
  - **Second Floor** Rs 5,000: two more shelves upstairs.
- **Hire Cashier** Rs 500: the queue moves twice as fast. **Hire Stocker** Rs 800: the emptiest shelf refills itself every 8 seconds.
- The board near the spawn lists the five richest owners and the best store on the server. The line at the bottom of the screen always shows who is richest.

## If something goes wrong

- **Red text in Output** means an error. Copy the whole red line and open an issue here with it.
- **No map on Play:** the script must be a Script (not a LocalScript) inside **ServerScriptService**, named `SupermarketEmpire`.
- **A pad does nothing:** the store has to be claimed first, and you must stand on the pad of the plot you claimed.
- **Nobody walks in:** the store needs an owner and at least one shelf with stock. Restock first.
- **Shoppers pass through a wall:** they are simple moving blocks, not real pathfinding. Harmless, and the first fix for a later version.
- **Rs instead of the rupee sign** is on purpose: some Roblox fonts draw the rupee sign as an empty box.

## Changing things

The top of the file has every number and colour in one place:

- `START_CASH` - starting money (Rs 250).
- `CASHIER_COST`, `STOCKER_COST`, `PRICE_COST`, `TILL_COST`, `PARKING_COST`, `BAKERY_COST`, `FLOOR_COST` - upgrade prices.
- `ITEMS` - each product's name, price, shelf size and restock cost.
- `PLOT_COUNT`, `PLOT_SPACING` - how many shops and how far apart.
- `COL` and `SHELF_COLORS` - every colour in the map and the UI.

Change a value, paste the whole file again, done.

## Status

Written 31 December 2026. The file was syntax-checked but not run inside Roblox Studio here, so if the first play throws an error, open an issue with the red line from Output and it gets fixed.
