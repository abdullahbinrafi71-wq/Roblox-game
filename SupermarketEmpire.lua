--[[
	MY SUPERMARKET EMPIRE  -  the whole game in one file
	WHERE IT GOES:  ServerScriptService  (a normal Script, name it  SupermarketEmpire)
	HOW TO USE:     paste this whole file into that one script and press Play.
	WHAT YOU GET:   a bright cartoon map with 4 shop plots. Claim a plot, restock the
	                shelves, shoppers walk in and pay you, and the cash buys staff and
	                zone unlocks: Price Upgrade, Extra Till, Parking, Bakery, Second Floor.
	                The store starts empty: you claim the plot, then buy a shelf, a
	                till, staff and upgrades on the pads, and shoppers arrive once a
	                shelf has stock. Every player gets a private store on their own
	                plot, so nobody else can see it.
	EVERYTHING IS ONE FILE ON PURPOSE: to change something, edit here and paste again.
--]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local DataStoreService = game:GetService("DataStoreService")

-- ===========================================================
-- 1. Settings you can change
-- ===========================================================
local STORE_NAME = "SupermarketEmpire"
local SLOT_SPACING = 700
local START_CASH = 1000
local SAVE_NAME = "SupermarketEmpire_Cash_v1"

local SHELF_COST = 150
local TILL_COST = 500
local CASHIER_COST = 800
local STOCKER_COST = 800
local PRICE_COST = 750
local PARKING_COST = 2500
local BAKERY_COST = 3000
local FLOOR_COST = 5000
local MAX_PRICE_LEVEL = 4
local MAX_SHELVES = 6
local MAX_TILLS = 5

-- where a new shelf or till appears, in order of purchase
local SHELF_SLOTS = {
	{ -14, -8, 1 },
	{ -14, 0, -1 },
	{ 14, -8, 1 },
	{ 14, 0, -1 },
	{ -14, -16, 1 },
	{ 14, -16, 1 },
}
local TILL_SLOTS = {
	{ -20, 12 },
	{ 0, 12 },
	{ 20, 12 },
	{ -26, 4 },
	{ -26, -6 },
}

local WALK_SPEED = 11
local BROWSE_TIME = 1.1
local PAY_TIME = 0.9
local STOCKER_EVERY = 8

local COL = {
	floor = Color3.fromRGB(253, 243, 227),
	wall = Color3.fromRGB(255, 240, 220),
	trim = Color3.fromRGB(47, 168, 160),
	awning = Color3.fromRGB(226, 85, 75),
	counter = Color3.fromRGB(255, 255, 255),
	counterTop = Color3.fromRGB(207, 216, 227),
	register = Color3.fromRGB(35, 48, 74),
	pad = Color3.fromRGB(78, 196, 106),
	staffPad = Color3.fromRGB(74, 157, 240),
	claim = Color3.fromRGB(255, 176, 46),
	upgrade = Color3.fromRGB(176, 110, 240),
	grass = Color3.fromRGB(99, 209, 95),
	path = Color3.fromRGB(239, 220, 171),
	tree = Color3.fromRGB(78, 196, 106),
	treeTop = Color3.fromRGB(94, 214, 110),
	trunk = Color3.fromRGB(169, 116, 63),
	fence = Color3.fromRGB(255, 255, 255),
	ink = Color3.fromRGB(35, 35, 58),
	paper = Color3.fromRGB(255, 248, 236),
	green = Color3.fromRGB(47, 191, 113),
	gold = Color3.fromRGB(255, 176, 46),
}

local SHELF_COLORS = {
	Color3.fromRGB(61, 139, 253),
	Color3.fromRGB(255, 159, 28),
	Color3.fromRGB(46, 204, 113),
	Color3.fromRGB(176, 110, 240),
	Color3.fromRGB(255, 122, 182),
	Color3.fromRGB(34, 211, 238),
}

local ITEM_COLORS = {
	Color3.fromRGB(226, 85, 75),
	Color3.fromRGB(255, 176, 46),
	Color3.fromRGB(62, 158, 99),
	Color3.fromRGB(60, 127, 196),
	Color3.fromRGB(255, 217, 61),
	Color3.fromRGB(217, 106, 154),
}

-- Name, price per item, how many fit, what a refill costs the owner
local ITEMS = {
	{ Name = "Milk", Price = 5, MaxStock = 15, RestockCost = 20 },
	{ Name = "Rice", Price = 6, MaxStock = 15, RestockCost = 24 },
	{ Name = "Snacks", Price = 4, MaxStock = 20, RestockCost = 16 },
	{ Name = "Soap", Price = 7, MaxStock = 12, RestockCost = 20 },
	{ Name = "Bread", Price = 12, MaxStock = 12, RestockCost = 45 },
	{ Name = "Cake", Price = 18, MaxStock = 8, RestockCost = 60 },
}

-- ===========================================================
-- 2. Small helpers
-- ===========================================================
local function part(parent, name, size, cframe, color, opts)
	opts = opts or {}
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = (opts.canCollide ~= false)
	if opts.transparency then
		p.Transparency = opts.transparency
	end
	p.Parent = parent
	return p
end

local function comma(n)
	local s = tostring(math.floor(n or 0))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:gsub("^,", ""))
end

local function cashOf(player)
	local leaderstats = player:FindFirstChild("leaderstats")
	local cash = leaderstats and leaderstats:FindFirstChild("Cash")
	return cash
end

local function spend(player, amount)
	local cash = cashOf(player)
	if not cash or cash.Value < amount then
		return false
	end
	cash.Value = cash.Value - amount
	return true
end

local function addCash(player, amount)
	local cash = cashOf(player)
	if cash then
		cash.Value = cash.Value + amount
	end
end

local function billboard(adornee, size, offset)
	local gui = Instance.new("BillboardGui")
	gui.Size = size
	gui.StudsOffset = offset or Vector3.new(0, 4, 0)
	gui.AlwaysOnTop = true
	gui.Adornee = adornee
	gui.Parent = adornee
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundColor3 = Color3.fromRGB(16, 24, 40)
	text.BackgroundTransparency = 0.15
	text.TextColor3 = Color3.fromRGB(255, 255, 255)
	text.Font = Enum.Font.GothamBold
	text.TextScaled = true
	text.TextWrapped = true
	text.Parent = gui
	return text
end

local function promptOn(part, action, object, hold)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = action
	prompt.ObjectText = object or ""
	prompt.HoldDuration = hold or 0.3
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.Parent = part
	return prompt
end

-- ===========================================================
-- 3. Build the map
-- ===========================================================
local old = workspace:FindFirstChild(STORE_NAME)
if old then
	old:Destroy()
end
local store = Instance.new("Folder")
store.Name = STORE_NAME
store.Parent = workspace

local world = Instance.new("Folder")
world.Name = "World"
world.Parent = store

local function tree(parent, x, z, scale)
	scale = scale or 1
	part(parent, "Trunk", Vector3.new(2, 6, 2), CFrame.new(x, 3 * scale, z), COL.trunk)
	part(parent, "Leaves", Vector3.new(9, 7, 9), CFrame.new(x, 8 * scale, z), COL.tree)
	part(parent, "LeavesTop", Vector3.new(6, 5, 6), CFrame.new(x, 12 * scale, z), COL.treeTop)
end

local function planter(parent, x, z)
	part(parent, "Planter", Vector3.new(8, 1.6, 3), CFrame.new(x, 0.8, z), Color3.fromRGB(176, 122, 72))
	local colors = {
		Color3.fromRGB(255, 90, 138),
		Color3.fromRGB(255, 217, 61),
		Color3.fromRGB(255, 255, 255),
		Color3.fromRGB(255, 159, 28),
	}
	for i = 1, 5 do
		part(parent, "Flower", Vector3.new(1.1, 1.1, 1.1), CFrame.new(x - 3 + (i - 1) * 1.5, 2.1, z), colors[(i % #colors) + 1], { canCollide = false })
	end
end

Lighting.ClockTime = 13.5
Lighting.Brightness = 3
Lighting.OutdoorAmbient = Color3.fromRGB(190, 214, 236)
Lighting.Ambient = Color3.fromRGB(120, 132, 150)
Lighting.FogEnd = 2000
local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
if not atmosphere then
	atmosphere = Instance.new("Atmosphere")
	atmosphere.Parent = Lighting
end
atmosphere.Density = 0.3
atmosphere.Haze = 1.2
atmosphere.Color = Color3.fromRGB(199, 225, 255)

-- ===========================================================
-- 4. Plots, shelves and tills
-- ===========================================================
local plots = {}
local buy, popup, saveStore

local function refreshShelf(shelf)
	local level = shelf.plot.priceLevel or 1
	local price = math.floor(shelf.price * level)
	local shown = math.clamp(shelf.stock / shelf.maxStock, 0, 1)
	shelf.label.Text = string.format("%s  -  Rs %d\n%d / %d in stock", shelf.item.Name, price, shelf.stock, shelf.maxStock)
	shelf.prompt.ActionText = string.format("Restock  Rs %d", shelf.restockCost)
	local keep = math.floor(#shelf.products * shown)
	for i, block in ipairs(shelf.products) do
		block.Transparency = (i <= keep) and 0 or 1
	end
end

local function buildShelf(plot, itemIndex, x, z, facing, baseY)
	baseY = baseY or 1
	local item = ITEMS[itemIndex]
	if not item then
		return nil
	end
	local ox = plot.originX
	local model = Instance.new("Model")
	model.Name = item.Name .. "Shelf"
	model.Parent = plot.model

	local bodyColor = SHELF_COLORS[((itemIndex - 1) % #SHELF_COLORS) + 1]
	local body = part(model, "Body", Vector3.new(20, 5, 4), CFrame.new(ox + x, baseY + 2.5, z), bodyColor)
	model.PrimaryPart = body
	part(model, "Top", Vector3.new(20.4, 0.4, 4.4), CFrame.new(ox + x, baseY + 5.1, z), Color3.fromRGB(255, 255, 255))
	part(model, "PriceTags", Vector3.new(19.4, 0.6, 0.12), CFrame.new(ox + x, baseY + 1.15, z + facing * 2.1), Color3.fromRGB(255, 217, 61), { canCollide = false })

	local products = {}
	for lv = 1, 3 do
		local y = baseY + 0.6 + (lv - 1) * 1.4
		for i = 1, 8 do
			local color = ITEM_COLORS[((itemIndex * 2 + lv + i) % #ITEM_COLORS) + 1]
			local block = part(model, "Item", Vector3.new(1.5, 0.95, 0.45), CFrame.new(ox + x - 8.2 + (i - 1) * 2.35, y, z + facing * 2.05), color, { canCollide = false })
			products[#products + 1] = block
		end
	end

	local shelf = {
		model = model,
		body = body,
		products = products,
		item = item,
		stock = math.floor(item.MaxStock * 0.25),
		maxStock = item.MaxStock,
		price = item.Price,
		restockCost = item.RestockCost,
		plot = plot,
	}

	local label = billboard(body, UDim2.fromOffset(250, 92), Vector3.new(0, 3.9, 0))
	shelf.label = label
	shelf.refresh = refreshShelf

	shelf.prompt = promptOn(body, "Restock", item.Name, 0.4)
	shelf.prompt.Triggered:Connect(function(player)
		if plot.owner == 0 then
			label.Text = "Claim this store first"
			return
		end
		if plot.owner ~= player.UserId then
			label.Text = "Not your store"
			task.delay(1.2, function()
				shelf.refresh()
			end)
			return
		end
		if shelf.stock >= shelf.maxStock then
			return
		end
		if not spend(player, shelf.restockCost) then
			label.TextColor3 = Color3.fromRGB(255, 120, 110)
			task.delay(0.8, function()
				label.TextColor3 = Color3.fromRGB(255, 255, 255)
			end)
			return
		end
		shelf.stock = shelf.maxStock
		shelf.refresh()
	end)

	plot.shelves[#plot.shelves + 1] = shelf
	refreshShelf(shelf)
	return shelf
end

local function buildTill(plot, x, z)
	local ox = plot.originX
	local counter = part(plot.model, "Counter", Vector3.new(10, 4, 3), CFrame.new(ox + x, 3, z), COL.counter)
	part(plot.model, "CounterTop", Vector3.new(10.4, 0.35, 3.4), CFrame.new(ox + x, 5.15, z), COL.counterTop)
	part(plot.model, "CounterStripe", Vector3.new(10.2, 0.6, 0.18), CFrame.new(ox + x, 2.3, z + 1.56), COL.trim, { canCollide = false })
	part(plot.model, "Register", Vector3.new(2.4, 1.1, 1.7), CFrame.new(ox + x + 3.2, 5.85, z), COL.register)
	part(plot.model, "RegisterScreen", Vector3.new(2.0, 0.14, 1.4), CFrame.new(ox + x + 3.2, 6.45, z), Color3.fromRGB(57, 224, 143), { canCollide = false })
	part(plot.model, "TillAccent", Vector3.new(1.1, 0.5, 0.7), CFrame.new(ox + x - 3.4, 5.55, z), COL.awning, { canCollide = false })
	counter:SetAttribute("QueueZ", z)
	plot.tills[#plot.tills + 1] = { part = counter, z = z, queue = {} }
	return counter
end

local function buildPad(plot, kind, label, cost, x, z, color, padSize, onStep)
	local ox = plot.originX
	local width = padSize or 6
	local pad = part(plot.model, label .. "Pad", Vector3.new(width, 0.4, width), CFrame.new(ox + x, 1.2, z), color)
	pad:SetAttribute("Kind", kind)
	pad:SetAttribute("Cost", cost)

	-- small one line label
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(118, 24)
	gui.StudsOffset = Vector3.new(0, 3.5, 0)
	gui.MaxDistance = 70
	gui.Adornee = pad
	gui.Parent = pad
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundColor3 = Color3.fromRGB(16, 24, 40)
	text.BackgroundTransparency = 0.2
	text.TextColor3 = Color3.fromRGB(255, 255, 255)
	text.Font = Enum.Font.GothamBold
	text.TextScaled = true
	text.TextWrapped = false
	text.Parent = gui

	-- the red / green dot: green when you can buy it, red when you cannot
	local dot = part(plot.model, "Dot", Vector3.new(1.3, 1.3, 1.3), CFrame.new(ox + x, 2.9, z), Color3.fromRGB(226, 85, 75), { canCollide = false })
	dot.Shape = Enum.PartType.Ball
	dot.Material = Enum.Material.Neon

	local function refresh()
		if cost > 0 then
			text.Text = string.format("%s  Rs %d", label, cost)
		else
			text.Text = label
		end
	end
	refresh()

	local entry = {
		pad = pad,
		text = text,
		dot = dot,
		refresh = refresh,
		kind = kind,
		cost = cost,
		canAfford = false,
	}
	entry.setAffordable = function(ok)
		if entry.canAfford == ok then
			return
		end
		entry.canAfford = ok
		dot.Color = ok and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(226, 85, 75)
	end
	plot.pads[#plot.pads + 1] = entry

	-- step on the pad and it buys, no key needed
	local lastStep = 0
	pad.Touched:Connect(function(hit)
		local character = hit.Parent
		local player = character and Players:GetPlayerFromCharacter(character)
		if not player or plot.assigned ~= player.UserId then
			return
		end
		local now = os.clock()
		if now - lastStep < 0.8 then
			return
		end
		lastStep = now
		if onStep then
			onStep(player, entry)
		end
	end)

	return entry
end

local function makeStaff(plot, x, z, shirt, name)
	local ox = plot.originX
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = plot.model
	part(model, "Torso", Vector3.new(2, 2, 1), CFrame.new(ox + x, 3, z), shirt, { canCollide = false })
	part(model, "LeftLeg", Vector3.new(1, 2, 1), CFrame.new(ox + x - 0.5, 1, z), Color3.fromRGB(40, 48, 66), { canCollide = false })
	part(model, "RightLeg", Vector3.new(1, 2, 1), CFrame.new(ox + x + 0.5, 1, z), Color3.fromRGB(40, 48, 66), { canCollide = false })
	part(model, "LeftArm", Vector3.new(1, 2, 1), CFrame.new(ox + x - 1.5, 3, z), shirt, { canCollide = false })
	part(model, "RightArm", Vector3.new(1, 2, 1), CFrame.new(ox + x + 1.5, 3, z), shirt, { canCollide = false })
	part(model, "Head", Vector3.new(1.6, 1.5, 1.3), CFrame.new(ox + x, 4.75, z), Color3.fromRGB(240, 200, 168), { canCollide = false })
	return model
end

local function buildPlot(slot)
	local originX = (slot - 1) * SLOT_SPACING
	local plot = {
		slot = slot,
		originX = originX,
		owner = 0,
		ownerName = "Nobody yet",
		sales = 0,
		priceLevel = 1,
		extras = 0,
		hasCashier = false,
		hasStocker = false,
		hasParking = false,
		hasBakery = false,
		hasSecondFloor = false,
		extraTills = 0,
		shelves = {},
		tills = {},
		pads = {},
		shoppers = 0,
	}

	local model = Instance.new("Folder")
	model.Name = "Plot" .. slot
	model.Parent = store
	plot.model = model

	part(model, "Floor", Vector3.new(64, 1, 48), CFrame.new(originX, 0.5, 0), COL.floor)
	part(model, "BackWall", Vector3.new(64, 12, 1), CFrame.new(originX, 7, -24), COL.wall)
	part(model, "LeftWall", Vector3.new(1, 12, 48), CFrame.new(originX - 32, 7, 0), COL.wall)
	part(model, "RightWall", Vector3.new(1, 12, 48), CFrame.new(originX + 32, 7, 0), COL.wall)
	part(model, "FrontLeft", Vector3.new(26, 12, 1), CFrame.new(originX - 19, 7, 24), COL.wall)
	part(model, "FrontRight", Vector3.new(26, 12, 1), CFrame.new(originX + 19, 7, 24), COL.wall)
	part(model, "TrimBack", Vector3.new(64, 1.2, 0.3), CFrame.new(originX, 10, -23.4), COL.trim, { canCollide = false })
	part(model, "TrimLeft", Vector3.new(0.3, 1.2, 48), CFrame.new(originX - 31.2, 10, 0), COL.trim, { canCollide = false })
	part(model, "TrimRight", Vector3.new(0.3, 1.2, 48), CFrame.new(originX + 31.2, 10, 0), COL.trim, { canCollide = false })
	part(model, "PillarLeft", Vector3.new(3, 12, 3), CFrame.new(originX - 8, 7, 23), COL.awning)
	part(model, "PillarRight", Vector3.new(3, 12, 3), CFrame.new(originX + 8, 7, 23), COL.awning)
	for stripe = 1, 6 do
		local color = (stripe % 2 == 0) and COL.awning or Color3.fromRGB(255, 255, 255)
		part(model, "Awning" .. stripe, Vector3.new(8.4, 1.2, 6), CFrame.new(originX - 21 + (stripe - 1) * 8.4, 12.2, 24), color, { canCollide = false })
	end
	part(model, "Mat", Vector3.new(9, 0.16, 4.5), CFrame.new(originX, 1.08, 21), COL.green, { canCollide = false })

	-- posters on the back wall
	local posterColors = {
		{ Color3.fromRGB(226, 85, 75), Color3.fromRGB(255, 225, 179) },
		{ Color3.fromRGB(61, 139, 253), Color3.fromRGB(223, 240, 255) },
		{ Color3.fromRGB(255, 176, 46), Color3.fromRGB(255, 240, 208) },
		{ Color3.fromRGB(46, 204, 113), Color3.fromRGB(226, 247, 234) },
	}
	for i = 1, 4 do
		local pair = posterColors[i]
		local px = originX - 24 + (i - 1) * 13
		part(model, "Poster", Vector3.new(7, 5, 0.2), CFrame.new(px, 6.6, -23.4), pair[1], { canCollide = false })
		part(model, "PosterBar", Vector3.new(5.4, 1.1, 0.12), CFrame.new(px, 7.9, -23.2), pair[2], { canCollide = false })
		part(model, "PosterBar2", Vector3.new(3.6, 0.9, 0.12), CFrame.new(px, 6.2, -23.2), pair[2], { canCollide = false })
	end

	-- the sign above the door
	local signPart = part(model, "Sign", Vector3.new(34, 7, 0.6), CFrame.new(originX, 16.6, 23.4), COL.ink, { canCollide = false })
	local signGui = Instance.new("SurfaceGui")
	signGui.Face = Enum.NormalId.Back
	signGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	signGui.PixelsPerStud = 24
	signGui.Adornee = signPart
	signGui.Parent = signPart
	local signText = Instance.new("TextLabel")
	signText.Size = UDim2.fromScale(1, 1)
	signText.BackgroundColor3 = COL.awning
	signText.TextColor3 = Color3.fromRGB(255, 255, 255)
	signText.Font = Enum.Font.GothamBlack
	signText.TextScaled = true
	signText.Text = "STORE - CLAIM ME"
	signText.Parent = signGui
	plot.signText = signText

	-- the shell: roof and ceiling lights. Everything inside is bought.
	part(model, "Roof", Vector3.new(64, 1, 48), CFrame.new(originX, 13, 0), COL.wall)
	for i = 1, 3 do
		part(model, "CeilingLight", Vector3.new(14, 0.4, 3), CFrame.new(originX - 20 + (i - 1) * 20, 12.4, 0), Color3.fromRGB(255, 246, 214), { canCollide = false })
	end

	planter(model, originX - 12, 29)
	planter(model, originX + 12, 29)

	-- one tidy row of pads just inside the door, one pad per purchase
	local row = {
		{ "Claim", "Claim this store", 0, COL.claim },
		{ "Shelf", "Shelf", SHELF_COST, COL.pad },
		{ "Till", "Till", TILL_COST, COL.pad },
		{ "Cashier", "Cashier", CASHIER_COST, COL.staffPad },
		{ "Stocker", "Stocker", STOCKER_COST, COL.staffPad },
		{ "PriceUpgrade", "Price Up", PRICE_COST, COL.upgrade },
		{ "Parking", "Parking", PARKING_COST, COL.pad },
		{ "Bakery", "Bakery", BAKERY_COST, COL.pad },
		{ "SecondFloor", "2nd Floor", FLOOR_COST, COL.pad },
	}
	for index, info in ipairs(row) do
		local padX = -28.8 + (index - 1) * 7.2
		local kind = info[1]
		if kind == "Claim" then
			buildPad(plot, kind, info[2], info[3], padX, 18, info[4], 6, function(player, entry)
				if plot.owner == player.UserId then
					return
				end
				plot.owner = player.UserId
				plot.ownerName = player.DisplayName
				plot.signText.Text = string.upper(player.DisplayName) .. "'S SUPERMARKET"
				entry.pad:Destroy()
				entry.dot:Destroy()
				popup(player, "Store claimed!")
				if saveStore then
					saveStore(player)
				end
			end)
		else
			buildPad(plot, kind, info[2], info[3], padX, 18, info[4], 6, function(player)
				buy(plot, player, kind)
			end)
		end
	end

	-- this plot's own grass, path, trees and fence
	part(model, "Grass", Vector3.new(170, 2, 170), CFrame.new(originX, -1.2, 8), COL.grass)
	part(model, "Path", Vector3.new(16, 0.6, 66), CFrame.new(originX, 0.1, 34), COL.path, { canCollide = false })
	tree(model, originX - 36, 32, 1)
	tree(model, originX + 36, 32, 1)
	tree(model, originX - 32, -28, 0.9)
	tree(model, originX + 32, -28, 0.9)
	for i = -3, 3 do
		if math.abs(i) > 1 then
			part(model, "FencePost", Vector3.new(1.4, 5, 1.4), CFrame.new(originX + i * 14, 2.5, 50), COL.fence)
		end
	end
	part(model, "FenceRail", Vector3.new(84, 0.8, 0.8), CFrame.new(originX, 3.6, 50), COL.fence, { canCollide = false })

	-- the richest board for this plot
	local post = part(model, "BoardPost", Vector3.new(1.4, 13, 1.4), CFrame.new(originX + 26, 6.5, 40), COL.ink)
	local boardGui = Instance.new("BillboardGui")
	boardGui.Size = UDim2.fromOffset(420, 250)
	boardGui.StudsOffset = Vector3.new(0, 6.5, 0)
	boardGui.Adornee = post
	boardGui.Parent = post
	local boardText = Instance.new("TextLabel")
	boardText.Size = UDim2.fromScale(1, 1)
	boardText.BackgroundColor3 = COL.paper
	boardText.BackgroundTransparency = 0.05
	boardText.TextColor3 = COL.ink
	boardText.Font = Enum.Font.GothamBold
	boardText.TextSize = 20
	boardText.TextWrapped = true
	boardText.Text = "RICHEST OWNERS\nwaiting for the first shop"
	boardText.Parent = boardGui
	plot.boardText = boardText

	plots[#plots + 1] = plot
	return plot
end

-- ===========================================================
-- 5. Build every plot and the spawn
-- ===========================================================
local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
if not spawn then
	spawn = Instance.new("SpawnLocation")
	spawn.Parent = workspace
end
spawn.Anchored = true
spawn.Size = Vector3.new(16, 1, 10)
spawn.CFrame = CFrame.new(0, 1.5, 44)
spawn.Color = COL.green
spawn.Neutral = true

-- ===========================================================
-- 6. Cash and saving
-- ===========================================================
local cashStore = nil
local ok, storeResult = pcall(function()
	return DataStoreService:GetDataStore(SAVE_NAME)
end)
if ok then
	cashStore = storeResult
end

local function loadCash(player)
	if not cashStore then
		return START_CASH
	end
	local success, value = pcall(function()
		return cashStore:GetAsync("player_" .. player.UserId)
	end)
	if success and typeof(value) == "number" then
		return value
	end
	return START_CASH
end

local function saveCash(player)
	if not cashStore then
		return
	end
	local cash = cashOf(player)
	if not cash then
		return
	end
	pcall(function()
		cashStore:SetAsync("player_" .. player.UserId, cash.Value)
	end)
end

-- ===========================================================
-- 7. The on-screen UI (built by this script, shows for every player)
-- ===========================================================
local huds = {}

local function makeUi(parent, className, props)
	local item = Instance.new(className)
	for key, value in pairs(props or {}) do
		item[key] = value
	end
	item.Parent = parent
	return item
end

local function round(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 14)
	c.Parent = parent
end

local function outline(parent, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or COL.ink
	s.Thickness = thickness or 4
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
end

popup = function(player, text)
	local hud = huds[player]
	if not hud or not hud.popupFrame then
		return
	end
	hud.popupToken = (hud.popupToken or 0) + 1
	local token = hud.popupToken
	hud.popupLabel.Text = text
	hud.popupFrame.Visible = true
	task.delay(5, function()
		if hud.popupToken == token then
			hud.popupFrame.Visible = false
		end
	end)
end

local function buildHud(player)
	local playerGui = player:FindFirstChild("PlayerGui")
	if not playerGui then
		playerGui = player:WaitForChild("PlayerGui", 10)
	end
	if not playerGui then
		return
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "SME_Hud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui

	-- top: stars and money
	local top = Instance.new("Frame")
	top.AnchorPoint = Vector2.new(0.5, 0)
	top.Position = UDim2.new(0.5, 0, 0, 14)
	top.Size = UDim2.fromOffset(296, 44)
	top.BackgroundTransparency = 1
	top.Parent = gui

	local stars = Instance.new("Frame")
	stars.Size = UDim2.fromOffset(94, 44)
	stars.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	stars.BorderSizePixel = 0
	stars.Parent = top
	round(stars, 14)
	outline(stars, COL.ink, 3)
	local starIcons = Instance.new("TextLabel")
	starIcons.Size = UDim2.new(0.5, 0, 1, -4)
	starIcons.BackgroundTransparency = 1
	starIcons.Text = "***"
	starIcons.TextColor3 = COL.gold
	starIcons.Font = Enum.Font.GothamBlack
	starIcons.TextSize = 15
	starIcons.Parent = stars
	local starNumber = Instance.new("TextLabel")
	starNumber.Size = UDim2.new(0.5, 0, 1, 0)
	starNumber.Position = UDim2.new(0.5, 4, 0, 0)
	starNumber.BackgroundTransparency = 1
	starNumber.Text = "3.0"
	starNumber.TextColor3 = COL.ink
	starNumber.Font = Enum.Font.GothamBlack
	starNumber.TextSize = 16
	starNumber.Parent = stars

	local money = Instance.new("Frame")
	money.Position = UDim2.fromOffset(104, 0)
	money.Size = UDim2.fromOffset(192, 44)
	money.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	money.BorderSizePixel = 0
	money.Parent = top
	round(money, 14)
	outline(money, COL.ink, 3)
	local moneyGradient = Instance.new("UIGradient")
	moneyGradient.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(226, 238, 255))
	moneyGradient.Rotation = 90
	moneyGradient.Parent = money
	local starGradient = Instance.new("UIGradient")
	starGradient.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 244, 214))
	starGradient.Rotation = 90
	starGradient.Parent = stars

	local bill = Instance.new("Frame")
	bill.Position = UDim2.fromOffset(5, 8)
	bill.Size = UDim2.fromOffset(38, 28)
	bill.BackgroundColor3 = COL.green
	bill.BorderSizePixel = 0
	bill.Parent = money
	round(bill, 8)
	outline(bill, Color3.fromRGB(31, 122, 53), 3)
	local billText = Instance.new("TextLabel")
	billText.Size = UDim2.fromScale(1, 1)
	billText.BackgroundTransparency = 1
	billText.Text = "Rs"
	billText.TextColor3 = Color3.fromRGB(20, 92, 38)
	billText.Font = Enum.Font.GothamBlack
	billText.TextSize = 15
	billText.Parent = bill
	local billGradient = Instance.new("UIGradient")
	billGradient.Color = ColorSequence.new(Color3.fromRGB(126, 231, 168), Color3.fromRGB(47, 191, 113))
	billGradient.Rotation = 90
	billGradient.Parent = bill

	local cashLabel = Instance.new("TextLabel")
	cashLabel.Size = UDim2.new(1, -54, 1, 0)
	cashLabel.Position = UDim2.fromOffset(48, 0)
	cashLabel.BackgroundTransparency = 1
	cashLabel.Text = "Rs " .. comma(START_CASH)
	cashLabel.TextColor3 = COL.ink
	cashLabel.Font = Enum.Font.GothamBlack
	cashLabel.TextSize = 19
	cashLabel.TextXAlignment = Enum.TextXAlignment.Left
	cashLabel.Parent = money

	-- bottom: the richest line
	local richest = Instance.new("Frame")
	richest.AnchorPoint = Vector2.new(0.5, 1)
	richest.Position = UDim2.new(0.5, 0, 1, -10)
	richest.Size = UDim2.fromOffset(430, 36)
	richest.BackgroundColor3 = Color3.fromRGB(24, 24, 40)
	richest.BackgroundTransparency = 0.08
	richest.BorderSizePixel = 0
	richest.Parent = gui
	round(richest, 12)
	outline(richest, Color3.fromRGB(255, 217, 61), 3)
	local richestLabel = Instance.new("TextLabel")
	richestLabel.Size = UDim2.fromScale(1, 1)
	richestLabel.BackgroundTransparency = 1
	richestLabel.Text = "The Richest is nobody yet"
	richestLabel.TextColor3 = Color3.fromRGB(255, 232, 154)
	richestLabel.Font = Enum.Font.GothamBlack
	richestLabel.TextSize = 15
	richestLabel.Parent = richest

	local popups = Instance.new("Frame")
	popups.AnchorPoint = Vector2.new(0.5, 0.5)
	popups.Position = UDim2.new(0.55, 0, 0.45, 0)
	popups.Size = UDim2.fromOffset(1, 1)
	popups.BackgroundTransparency = 1
	popups.Parent = gui

	local popupFrame = Instance.new("Frame")
	popupFrame.Size = UDim2.fromOffset(148, 32)
	popupFrame.Position = UDim2.new(0.5, -74, 0.42, 0)
	popupFrame.BackgroundColor3 = COL.green
	popupFrame.BorderSizePixel = 0
	popupFrame.Visible = false
	popupFrame.ZIndex = 40
	popupFrame.Parent = popups
	round(popupFrame, 12)
	outline(popupFrame, Color3.fromRGB(31, 122, 53), 3)
	local popupLabel = Instance.new("TextLabel")
	popupLabel.Size = UDim2.fromScale(1, 1)
	popupLabel.BackgroundTransparency = 1
	popupLabel.Text = ""
	popupLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	popupLabel.Font = Enum.Font.GothamBlack
	popupLabel.TextSize = 16
	popupLabel.ZIndex = 41
	popupLabel.Parent = popupFrame

	huds[player] = {
		gui = gui,
		cash = cashLabel,
		stars = starNumber,
		richest = richestLabel,
		popups = popups,
		popupFrame = popupFrame,
		popupLabel = popupLabel,
		popupToken = 0,
	}
end

local usedSlots = {}

local function takeSlot()
	local slot = 1
	while usedSlots[slot] do
		slot = slot + 1
	end
	usedSlots[slot] = true
	return slot
end

local function plotOfPlayer(player)
	for _, plot in ipairs(plots) do
		if plot.assigned == player.UserId then
			return plot
		end
	end
	return nil
end

local function removePlot(plot)
	for i, other in ipairs(plots) do
		if other == plot then
			table.remove(plots, i)
			break
		end
	end
	usedSlots[plot.slot] = nil
	plot.model:Destroy()
end

-- ===========================================================
-- the store itself is saved too, so it is still there next session
-- ===========================================================
local storeStore = nil
local okStore, storeResult = pcall(function()
	return DataStoreService:GetDataStore("SupermarketEmpire_Store_v1")
end)
if okStore then
	storeStore = storeResult
end

local function storeSnapshot(plot)
	return {
		claimed = plot.owner ~= 0,
		shelves = #plot.shelves,
		tills = #plot.tills,
		cashier = plot.hasCashier,
		stocker = plot.hasStocker,
		priceLevel = plot.priceLevel,
		parking = plot.hasParking,
		bakery = plot.hasBakery,
		secondFloor = plot.hasSecondFloor,
	}
end

saveStore = function(player)
	if not storeStore then
		return
	end
	local plot = plotOfPlayer(player)
	if not plot then
		return
	end
	local data = storeSnapshot(plot)
	pcall(function()
		storeStore:SetAsync("store_" .. player.UserId, data)
	end)
end

local function rebuildStore(player, plot)
	if not storeStore then
		return
	end
	while not buy do
		task.wait()
	end
	local okLoad, data = pcall(function()
		return storeStore:GetAsync("store_" .. player.UserId)
	end)
	if not okLoad or type(data) ~= "table" or not data.claimed then
		return
	end

	plot.owner = player.UserId
	plot.ownerName = player.DisplayName
	plot.signText.Text = string.upper(player.DisplayName) .. "'S SUPERMARKET"
	for _, entry in ipairs(plot.pads) do
		if entry.kind == "Claim" then
			if entry.pad then
				entry.pad:Destroy()
			end
			if entry.dot then
				entry.dot:Destroy()
			end
		end
	end

	for _ = 1, math.min(tonumber(data.shelves) or 0, 4) do
		buy(plot, player, "Shelf", true, true)
	end
	if data.bakery then
		buy(plot, player, "Bakery", true, true)
	end
	for _ = 1, math.min(tonumber(data.tills) or 0, MAX_TILLS) do
		buy(plot, player, "Till", true, true)
	end
	if data.cashier then
		buy(plot, player, "Cashier", true, true)
	end
	if data.stocker then
		buy(plot, player, "Stocker", true, true)
	end
	for _ = 2, math.min(tonumber(data.priceLevel) or 1, MAX_PRICE_LEVEL) do
		buy(plot, player, "PriceUpgrade", true, true)
	end
	if data.parking then
		buy(plot, player, "Parking", true, true)
	end
	if data.secondFloor then
		buy(plot, player, "SecondFloor", true, true)
	end
	print("[Supermarket Empire] store restored for " .. player.Name)
end

local function onPlayerAdded(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local cash = Instance.new("IntValue")
	cash.Name = "Cash"
	cash.Value = START_CASH
	cash.Parent = leaderstats

	buildHud(player)

	-- every player gets a private plot of their own, far from everyone else's
	local plot = buildPlot(takeSlot())
	plot.assigned = player.UserId
	plot.ownerName = player.DisplayName

	task.spawn(function()
		rebuildStore(player, plot)
	end)

	local function placeCharacter(character)
		local root = character:WaitForChild("HumanoidRootPart", 10)
		if root then
			root.CFrame = CFrame.new(plot.originX, 4, 42)
		end
	end
	player.CharacterAdded:Connect(placeCharacter)
	if player.Character then
		task.spawn(placeCharacter, player.Character)
	end

	task.spawn(function()
		cash.Value = loadCash(player)
	end)

	cash:GetPropertyChangedSignal("Value"):Connect(function()
		local hud = huds[player]
		if hud then
			hud.cash.Text = "Rs " .. comma(cash.Value)
		end
	end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, player)
end
Players.PlayerRemoving:Connect(function(player)
	saveCash(player)
	saveStore(player)
	local plot = plotOfPlayer(player)
	if plot then
		removePlot(plot)
	end
	huds[player] = nil
end)
game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		saveCash(player)
		saveStore(player)
	end
end)

-- ===========================================================
-- 8. Buying upgrades
-- ===========================================================
local function ownsPlot(player)
	for _, plot in ipairs(plots) do
		if plot.owner == player.UserId then
			return plot
		end
	end
	return nil
end

local function nearestPad(plot, kind)
	for _, entry in pairs(plot.pads) do
		local padKind = entry.pad:GetAttribute("Kind")
		if padKind == kind then
			return entry
		end
	end
	return nil
end

buy = function(plot, player, kind, free, silent)
	local entry = nearestPad(plot, kind)
	local function say(text)
		if silent then
			return
		end
		if entry then
			entry.text.Text = text
			task.delay(1.6, entry.refresh)
		end
		popup(player, text)
	end
	local function bought(text)
		if not free then
			saveStore(player)
		end
		say(text)
	end

	if plot.owner == 0 then
		say("Claim this store first")
		return
	end
	if plot.owner ~= player.UserId then
		say("Not your store")
		return
	end

	if kind == "Shelf" then
		if #plot.shelves >= MAX_SHELVES then
			say("No room for more shelves")
			return
		end
		if not (free or spend(player, SHELF_COST)) then
			say("Not enough cash")
			return
		end
		local index = #plot.shelves + 1
		local slot = SHELF_SLOTS[index]
		local itemIndex = ((index - 1) % 4) + 1
		if plot.hasBakery and index > 4 then
			itemIndex = (index == 5) and 5 or 6
		end
		buildShelf(plot, itemIndex, slot[1], slot[2], slot[3])
		bought("Shelf built - hold E at it to stock it")
		return
	elseif kind == "Till" then
		if #plot.tills >= MAX_TILLS then
			say("No room for more tills")
			return
		end
		if not (free or spend(player, TILL_COST)) then
			say("Not enough cash")
			return
		end
		local slot = TILL_SLOTS[#plot.tills + 1]
		buildTill(plot, slot[1], slot[2])
		bought("Till built")
		return
	elseif kind == "Cashier" then
		if plot.hasCashier then
			say("You already have a cashier")
			return
		end
		if #plot.tills == 0 then
			say("Build a till first")
			return
		end
		if not (free or spend(player, CASHIER_COST)) then
			say("Not enough cash")
			return
		end
		plot.hasCashier = true
		plot.extras = plot.extras + 1
		makeStaff(plot, 0, 9.8, Color3.fromRGB(34, 48, 74), "CashierFigure")
		bought("Cashier hired - the line moves faster")
	elseif kind == "Stocker" then
		if plot.hasStocker then
			say("You already have a stocker")
			return
		end
		if not (free or spend(player, STOCKER_COST)) then
			say("Not enough cash")
			return
		end
		plot.hasStocker = true
		plot.extras = plot.extras + 1
		makeStaff(plot, -20, -4, Color3.fromRGB(46, 204, 113), "StockerFigure")
		task.spawn(function()
			while plot.model.Parent do
				task.wait(STOCKER_EVERY)
				local weakest, low = nil, 1
				for _, shelf in ipairs(plot.shelves) do
					local ratio = shelf.stock / shelf.maxStock
					if ratio < low then
						weakest, low = shelf, ratio
					end
				end
				if weakest and low < 1 then
					weakest.stock = weakest.maxStock
					refreshShelf(weakest)
				end
			end
		end)
		bought("Stocker hired - shelves refill themselves")
	elseif kind == "PriceUpgrade" then
		if plot.priceLevel >= MAX_PRICE_LEVEL then
			say("Prices are maxed out")
			return
		end
		if not (free or spend(player, PRICE_COST)) then
			say("Not enough cash")
			return
		end
		plot.priceLevel = plot.priceLevel + 1
		plot.extras = plot.extras + 1
		for _, shelf in ipairs(plot.shelves) do
			refreshShelf(shelf)
		end
		bought("Prices up - level " .. plot.priceLevel)
	elseif kind == "Parking" then
		if plot.hasParking then
			say("Parking already built")
			return
		end
		if not (free or spend(player, PARKING_COST)) then
			say("Not enough cash")
			return
		end
		plot.hasParking = true
		plot.extras = plot.extras + 1
		part(plot.model, "ParkingLot", Vector3.new(40, 1, 24), CFrame.new(plot.originX, 0.5, 42), Color3.fromRGB(70, 78, 92))
		part(plot.model, "ParkingLine", Vector3.new(2, 0.2, 10), CFrame.new(plot.originX - 10, 1.1, 42), Color3.fromRGB(240, 240, 240), { canCollide = false })
		part(plot.model, "ParkingLine2", Vector3.new(2, 0.2, 10), CFrame.new(plot.originX + 10, 1.1, 42), Color3.fromRGB(240, 240, 240), { canCollide = false })
		bought("Parking open - more shoppers")
	elseif kind == "Bakery" then
		if plot.hasBakery then
			say("Bakery already open")
			return
		end
		if not (free or spend(player, BAKERY_COST)) then
			say("Not enough cash")
			return
		end
		plot.hasBakery = true
		plot.extras = plot.extras + 1
		local fifth = SHELF_SLOTS[5]
		local sixth = SHELF_SLOTS[6]
		if #plot.shelves < 5 then
			buildShelf(plot, 5, fifth[1], fifth[2], fifth[3])
		end
		if #plot.shelves < 6 then
			buildShelf(plot, 6, sixth[1], sixth[2], sixth[3])
		end
		bought("Bakery open - bread and cake")
	elseif kind == "SecondFloor" then
		if plot.hasSecondFloor then
			say("Second floor already built")
			return
		end
		if not (free or spend(player, FLOOR_COST)) then
			say("Not enough cash")
			return
		end
		plot.hasSecondFloor = true
		plot.extras = plot.extras + 1
		part(plot.model, "SecondFloor", Vector3.new(64, 1, 48), CFrame.new(plot.originX, 12.5, 0), COL.floor)
		buildShelf(plot, 3, -14, -8, 1, 13)
		buildShelf(plot, 4, 14, -8, 1, 13)
		bought("Second floor open")
	end
end

-- ===========================================================
-- 9. Shoppers
-- ===========================================================
local SHIRTS = {
	Color3.fromRGB(61, 139, 253),
	Color3.fromRGB(255, 90, 77),
	Color3.fromRGB(46, 204, 113),
	Color3.fromRGB(165, 94, 234),
	Color3.fromRGB(255, 176, 46),
	Color3.fromRGB(34, 211, 238),
}
local SKINS = {
	Color3.fromRGB(240, 200, 168),
	Color3.fromRGB(217, 165, 123),
	Color3.fromRGB(183, 123, 78),
	Color3.fromRGB(140, 90, 52),
}

local function makeShopper(plot)
	local model = Instance.new("Model")
	model.Name = "Shopper"
	model.Parent = store

	local shirt = SHIRTS[math.random(1, #SHIRTS)]
	local skin = SKINS[math.random(1, #SKINS)]
	local pants = Color3.fromRGB(51, 65, 92)

	local torso = part(model, "Torso", Vector3.new(2, 2, 1), CFrame.new(plot.originX, 3, 34), shirt, { canCollide = false })
	model.PrimaryPart = torso
	part(model, "LeftLeg", Vector3.new(1, 2, 1), CFrame.new(plot.originX - 0.5, 1, 34), pants, { canCollide = false })
	part(model, "RightLeg", Vector3.new(1, 2, 1), CFrame.new(plot.originX + 0.5, 1, 34), pants, { canCollide = false })
	part(model, "LeftArm", Vector3.new(1, 2, 1), CFrame.new(plot.originX - 1.5, 3, 34), shirt, { canCollide = false })
	part(model, "RightArm", Vector3.new(1, 2, 1), CFrame.new(plot.originX + 1.5, 3, 34), shirt, { canCollide = false })
	part(model, "Head", Vector3.new(1.6, 1.5, 1.3), CFrame.new(plot.originX, 4.75, 34), skin, { canCollide = false })
	return model
end

local function walkTo(model, target)
	local root = model.PrimaryPart
	if not root then
		return true
	end
	local pos = root.Position
	local flat = Vector3.new(target.X, pos.Y, target.Z)
	local delta = flat - pos
	if delta.Magnitude < 1.2 then
		return true
	end
	local step = delta.Unit * math.min(WALK_SPEED * task.wait(), delta.Magnitude)
	model:PivotTo(CFrame.lookAt(pos + step, flat))
	return false
end

local function bestShelf(plot)
	local pick, stock = nil, 0
	for _, shelf in ipairs(plot.shelves) do
		if shelf.stock > stock then
			pick, stock = shelf, shelf.stock
		end
	end
	return pick
end

local function shortestTill(plot)
	local pick, best = nil, math.huge
	for _, till in ipairs(plot.tills) do
		local len = #till.queue
		if len < best then
			pick, best = till, len
		end
	end
	return pick
end

local function serve(plot, model)
	local shelf = bestShelf(plot)
	if not shelf then
		model:Destroy()
		return
	end

	local door = Vector3.new(plot.originX + math.random(-6, 6), 3, 27)
	while model.Parent and not walkTo(model, door) do end
	local shelfSpot = Vector3.new(plot.originX + (shelf.body.Position.X - plot.originX), 3, shelf.body.Position.Z + 4.5)
	while model.Parent and not walkTo(model, shelfSpot) do end

	task.wait(BROWSE_TIME)
	if not model.Parent then
		return
	end

	shelf = (shelf.stock > 0) and shelf or bestShelf(plot)
	if not shelf then
		model:Destroy()
		return
	end
	if shelf.stock > 0 then
		shelf.stock = shelf.stock - 1
		refreshShelf(shelf)
	end

	local till = shortestTill(plot)
	if not till then
		model:Destroy()
		return
	end
	table.insert(till.queue, model)
	local slot = #till.queue - 1
	local spot = Vector3.new(till.part.Position.X, 3, till.part.Position.Z + 4 + slot * 3)
	while model.Parent and not walkTo(model, spot) do end

	while model.Parent and till.queue[1] ~= model do
		task.wait(0.2)
	end
	task.wait(0.3)
	if not model.Parent then
		local index = table.find(till.queue, model)
		if index then
			table.remove(till.queue, index)
		end
		return
	end

	task.wait(plot.hasCashier and PAY_TIME * 0.45 or PAY_TIME)

	local owner = Players:GetPlayerByUserId(plot.owner)
	local price = math.floor(shelf.price * (plot.priceLevel or 1))
	if owner then
		addCash(owner, price)
		popup(owner, "+Rs " .. comma(price))
	end
	plot.sales = plot.sales + price

	local index = table.find(till.queue, model)
	if index then
		table.remove(till.queue, index)
	end

	while model.Parent and not walkTo(model, Vector3.new(plot.originX, 3, 40)) do end
	model:Destroy()
end

task.spawn(function()
	while true do
		task.wait(0.5)
		for _, plot in ipairs(plots) do
			if plot.owner ~= 0 and #plot.tills > 0 and bestShelf(plot) then
				-- a small shop gets very few shoppers; every shelf and till brings more
				local build = #plot.shelves + #plot.tills
				if plot.hasParking then
					build = build + 1
				end
				if plot.hasBakery then
					build = build + 1
				end
				-- and richer owners pull in more shoppers too, in steps
				local wealth = 0
				local owner = Players:GetPlayerByUserId(plot.owner)
				local cash = owner and cashOf(owner)
				local money = cash and cash.Value or 0
				if money >= 20000 then
					wealth = 3
				elseif money >= 8000 then
					wealth = 2
				elseif money >= 3000 then
					wealth = 1
				elseif money >= 1000 then
					wealth = 0.5
				end
				local interval = math.max(1.2, 9 - build * 0.9 - wealth * 1.5)
				local limit = math.min(7, 1 + math.floor(build / 2) + ((wealth >= 2) and 1 or 0))
				local now = os.clock()
				if plot.shoppers < limit and now >= (plot.nextShopper or 0) then
					plot.nextShopper = now + interval
					plot.shoppers = plot.shoppers + 1
					local model = makeShopper(plot)
					task.spawn(function()
						local ok, err = pcall(serve, plot, model)
						if not ok then
							warn("[Supermarket Empire] shopper: " .. tostring(err))
						end
						if model.Parent then
							model:Destroy()
						end
						plot.shoppers = math.max(0, plot.shoppers - 1)
					end)
				end
			end
		end
	end
end)

-- ===========================================================
-- 10. Leaderboard board and the Richest line
-- ===========================================================
local function refreshBoard()
	local owners = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local cash = cashOf(player)
		owners[#owners + 1] = { name = player.DisplayName, cash = cash and cash.Value or 0 }
	end
	table.sort(owners, function(a, b)
		return a.cash > b.cash
	end)

	local lines = {}
	for i = 1, math.min(5, #owners) do
		lines[#lines + 1] = string.format("%d.  %s   Rs %s", i, owners[i].name, comma(owners[i].cash))
	end
	local listText = (#lines > 0) and table.concat(lines, "\n") or "Waiting for the first shop..."

	local richest = owners[1]
	local richestText = (richest and richest.name ~= "") and
		string.format("The Richest is %s with Rs %s", richest.name, comma(richest.cash)) or
		"The Richest is nobody yet"

	local bestPlot, bestSales = nil, -1
	for _, plot in ipairs(plots) do
		if plot.owner ~= 0 and plot.sales > bestSales then
			bestPlot, bestSales = plot, plot.sales
		end
	end
	local bestText = bestPlot and string.format("Best store: %s  -  Rs %s sold", bestPlot.ownerName, comma(bestSales)) or "No stores claimed yet"

	for _, plot in ipairs(plots) do
		if plot.boardText then
			plot.boardText.Text = "RICHEST OWNERS\n\n" .. listText .. "\n\n" .. bestText
		end
	end

	for player, hud in pairs(huds) do
		hud.richest.Text = richestText
		local level = 1
		for _, plot in ipairs(plots) do
			if plot.owner == player.UserId then
				level = plot.priceLevel or 1
			end
		end
		hud.stars.Text = string.format("%d.0", math.min(5, 2 + level))
	end
end

task.spawn(function()
	while true do
		refreshBoard()
		task.wait(2)
	end
end)

-- every half second: green dot on everything the owner can afford, red on the rest
task.spawn(function()
	while true do
		task.wait(0.5)
		for _, plot in ipairs(plots) do
			local cash = 0
			if plot.owner ~= 0 then
				local owner = Players:GetPlayerByUserId(plot.owner)
				local value = owner and cashOf(owner)
				cash = value and value.Value or 0
			end
			for _, entry in ipairs(plot.pads) do
				if entry.pad and entry.pad.Parent and entry.setAffordable then
					local ok = (entry.cost == 0) or (plot.owner ~= 0 and cash >= entry.cost)
					entry.setAffordable(ok)
				end
			end
		end
	end
end)

print("[Supermarket Empire] ready - a private store is built for every player as they join.")
