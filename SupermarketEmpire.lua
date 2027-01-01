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
local START_CASH = 0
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
-- shelves line the far end of the store, facing the door
local SHELF_SLOTS = {
	{ -22, -18, 1 },
	{ -11, -18, 1 },
	{ 0, -18, 1 },
	{ 11, -18, 1 },
	{ 22, -18, 1 },
	{ -22, -8, 1 },
}
-- extra tills go on the right side of the store
local TILL_SLOTS = {
	{ 12, 4 },
	{ 22, 4 },
	{ 12, -4 },
	{ 22, -4 },
}

local WALK_SPEED = 11
local BROWSE_TIME = 1.1
local PAY_TIME = 0.9
local STOCKER_EVERY = 8

local COL = {
	floor = Color3.fromRGB(253, 243, 227),
	wall = Color3.fromRGB(255, 246, 232),
	trim = Color3.fromRGB(47, 168, 160),
	awning = Color3.fromRGB(226, 85, 75),
	counter = Color3.fromRGB(255, 255, 255),
	counterTop = Color3.fromRGB(207, 216, 227),
	register = Color3.fromRGB(35, 48, 74),
	pad = Color3.fromRGB(78, 196, 106),
	staffPad = Color3.fromRGB(74, 157, 240),
	claim = Color3.fromRGB(255, 176, 46),
	upgrade = Color3.fromRGB(176, 110, 240),
	grass = Color3.fromRGB(88, 214, 84),
	path = Color3.fromRGB(246, 226, 172),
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

local ITEM_LOOKS = {
	{ Color3.fromRGB(255, 255, 255), "box" },   -- milk
	{ Color3.fromRGB(86, 190, 92), "ball" },    -- vegetables
	{ Color3.fromRGB(255, 176, 46), "box" },    -- snacks
	{ Color3.fromRGB(255, 122, 182), "box" },   -- soap
	{ Color3.fromRGB(206, 154, 92), "box" },    -- bread
	{ Color3.fromRGB(255, 236, 196), "box" },   -- cake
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
	{ Name = "Vegetables", Price = 6, MaxStock = 15, RestockCost = 24 },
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
	part(parent, "Trunk", Vector3.new(2.4, 8, 2.4), CFrame.new(x, 4 * scale, z), COL.trunk)
	local shades = {
		Color3.fromRGB(96, 212, 112),
		Color3.fromRGB(64, 178, 88),
		Color3.fromRGB(44, 150, 72),
	}
	local blobs = {
		{ 0, 9.0, 0, 4.8 },
		{ -3.6, 7.4, 1.4, 3.4 },
		{ 3.4, 7.8, -1.2, 3.2 },
		{ 0.6, 12.0, 0.4, 3.4 },
		{ -1.2, 10.4, -2.6, 2.6 },
	}
	for i, b in ipairs(blobs) do
		local leaf = part(parent, "Leaves", Vector3.new(b[4] * 2, b[4] * 1.6, b[4] * 2), CFrame.new(x + b[1] * scale, b[2] * scale, z + b[3] * scale), shades[((i - 1) % #shades) + 1], { canCollide = false })
		leaf.Shape = Enum.PartType.Ball
	end
	for i = 1, 4 do
		local fruit = part(parent, "Fruit", Vector3.new(0.9, 0.9, 0.9), CFrame.new(x + math.random(-4, 4) * scale, (7 + math.random(0, 4)) * scale, z + math.random(-4, 4) * scale), Color3.fromRGB(232, 84, 84), { canCollide = false })
		fruit.Shape = Enum.PartType.Ball
	end
end

local function palm(parent, x, z, scale)
	scale = scale or 1
	local lean = (x > 0) and -1 or 1
	for i = 1, 4 do
		local seg = part(parent, "PalmTrunk", Vector3.new(1.7, 4, 1.7), CFrame.new(x + lean * i * 0.45 * scale, (i - 0.5) * 4 * scale, z), Color3.fromRGB(176, 132, 84))
		seg.Shape = Enum.PartType.Cylinder
		seg.CFrame = CFrame.new(x + lean * i * 0.45 * scale, (i - 0.5) * 4 * scale, z) * CFrame.Angles(0, 0, math.pi / 2)
	end
	local topX = x + lean * 2 * scale
	local topY = 16 * scale
	for i = 1, 7 do
		local angle = (i / 7) * math.pi * 2
		local frond = part(parent, "Frond", Vector3.new(8, 0.35, 2.4), CFrame.new(topX + math.cos(angle) * 3.6, topY, z + math.sin(angle) * 3.6), Color3.fromRGB(58, 196, 92), { canCollide = false })
		frond.CFrame = CFrame.new(topX + math.cos(angle) * 3.6, topY - 0.4, z + math.sin(angle) * 3.6) * CFrame.Angles(0, -angle, math.rad(18))
	end
	for i = 1, 3 do
		local nut = part(parent, "Coconut", Vector3.new(1.1, 1.1, 1.1), CFrame.new(topX + math.cos(i * 2) * 1.2, topY - 1.2, z + math.sin(i * 2) * 1.2), Color3.fromRGB(120, 82, 46), { canCollide = false })
		nut.Shape = Enum.PartType.Ball
	end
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
Lighting.Brightness = 2.4
Lighting.OutdoorAmbient = Color3.fromRGB(190, 214, 236)
Lighting.Ambient = Color3.fromRGB(150, 158, 172)
Lighting.FogEnd = 2000
local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
if not atmosphere then
	atmosphere = Instance.new("Atmosphere")
	atmosphere.Parent = Lighting
end
local colorFix = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
if not colorFix then
	colorFix = Instance.new("ColorCorrectionEffect")
	colorFix.Parent = Lighting
end
colorFix.Saturation = 0.3
colorFix.Contrast = 0.12
colorFix.Brightness = 0.02

atmosphere.Density = 0.3
atmosphere.Haze = 1.2
atmosphere.Color = Color3.fromRGB(199, 225, 255)

-- ===========================================================
-- 4. Plots, shelves and tills
-- ===========================================================
local plots = {}
local buy, popup, saveStore, orderStock, buildCharacter, poseCharacter

local function refreshShelf(shelf)
	local level = shelf.plot.priceLevel or 1
	local price = math.floor(shelf.price * level)
	local shown = math.clamp(shelf.stock / shelf.maxStock, 0, 1)
	if shelf.label then
		shelf.label.Text = string.format("%s  -  $%d", shelf.item.Name, price)
	end
	if shelf.prompt then
		shelf.prompt.ActionText = string.format("Restock  $%d", shelf.restockCost)
	end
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

	local width = 14
	local height = 4.6
	local depth = 3
	local bodyColor = SHELF_COLORS[((itemIndex - 1) % #SHELF_COLORS) + 1]
	local body = part(model, "Body", Vector3.new(width, height, depth), CFrame.new(ox + x, baseY + height / 2, z), bodyColor)
	model.PrimaryPart = body

	local products = {}
	for level = 1, 3 do
		local shelfY = baseY + 0.55 + (level - 1) * 1.45
		part(model, "Plank", Vector3.new(width - 0.3, 0.2, depth + 0.4), CFrame.new(ox + x, shelfY, z), Color3.fromRGB(255, 255, 255), { canCollide = false })
		local look = ITEM_LOOKS[((itemIndex - 1) % #ITEM_LOOKS) + 1]
		for i = 1, 9 do
			local block = part(model, "Item", Vector3.new(1.05, 1.0, 0.9), CFrame.new(ox + x - 5.6 + (i - 1) * 1.4, shelfY + 0.62, z + facing * 0.95), look[1], { canCollide = false })
			if look[2] == "ball" then
				block.Shape = Enum.PartType.Ball
			end
			products[#products + 1] = block
		end
	end

	-- the name board on top: MILK, VEGETABLES, ...
	local board = part(model, "NameBoard", Vector3.new(width, 1.6, 0.3), CFrame.new(ox + x, baseY + height + 0.9, z + facing * (depth / 2)), COL.ink, { canCollide = false })
	local boardGui = Instance.new("SurfaceGui")
	boardGui.Face = (facing > 0) and Enum.NormalId.Front or Enum.NormalId.Back
	boardGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	boardGui.PixelsPerStud = 18
	boardGui.Adornee = board
	boardGui.Parent = board
	local boardText = Instance.new("TextLabel")
	boardText.Size = UDim2.fromScale(1, 1)
	boardText.BackgroundTransparency = 1
	boardText.Text = string.upper(item.Name)
	boardText.TextColor3 = Color3.fromRGB(255, 255, 255)
	boardText.Font = Enum.Font.GothamBlack
	boardText.TextScaled = true
	boardText.Parent = boardGui

	local shelf = {
		model = model,
		body = body,
		products = products,
		item = item,
		itemIndex = itemIndex,
		stock = math.floor(item.MaxStock * 0.5),
		maxStock = item.MaxStock,
		price = item.Price,
		restockCost = item.RestockCost,
		plot = plot,
	}

	shelf.label = nil
	shelf.refresh = refreshShelf

	shelf.prompt = nil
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
	-- the serving gap behind the counter, marked on the floor
	part(plot.model, "ServeSpot", Vector3.new(8, 0.08, 5), CFrame.new(ox + x, 1.05, z - 4.5), Color3.fromRGB(47, 191, 113), { canCollide = false })
	plot.tills[#plot.tills + 1] = { part = counter, z = z, queue = {} }
	return counter
end

local function buildPad(plot, kind, label, cost, x, z, color, padSize, onStep)
	local ox = plot.originX
	local width = padSize or 6
	-- a flat green disc on the floor
	local pad = part(plot.model, label .. "Pad", Vector3.new(0.12, width, width), CFrame.new(ox + x, 1.06, z) * CFrame.Angles(0, 0, math.pi / 2), color, { canCollide = false })
	pad.Shape = Enum.PartType.Cylinder
	pad:SetAttribute("Kind", kind)
	pad:SetAttribute("Cost", cost)
	local rim = part(plot.model, "Rim", Vector3.new(0.1, width + 0.7, width + 0.7), CFrame.new(ox + x, 1.03, z) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(31, 150, 84), { canCollide = false })
	rim.Shape = Enum.PartType.Cylinder

	-- the label above it: the name, then a price pill
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(190, 64)
	gui.StudsOffset = Vector3.new(0, 3.6, 0)
	gui.MaxDistance = 90
	gui.Adornee = pad
	gui.Parent = pad
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, 0, 0, 28)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = label
	nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	nameLabel.Font = Enum.Font.GothamBlack
	nameLabel.TextSize = 20
	nameLabel.TextStrokeTransparency = 0.3
	nameLabel.Parent = gui

	local pill = Instance.new("Frame")
	pill.AnchorPoint = Vector2.new(0.5, 0)
	pill.Position = UDim2.new(0.5, 0, 0, 30)
	pill.Size = UDim2.fromOffset(96, 28)
	pill.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
	pill.BorderSizePixel = 0
	pill.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = pill
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(24, 110, 62)
	stroke.Thickness = 2
	stroke.Parent = pill
	local coin = Instance.new("TextLabel")
	coin.Size = UDim2.fromOffset(22, 28)
	coin.Position = UDim2.fromOffset(4, 0)
	coin.BackgroundTransparency = 1
	coin.Text = "$"
	coin.TextColor3 = Color3.fromRGB(255, 255, 255)
	coin.Font = Enum.Font.GothamBlack
	coin.TextSize = 18
	coin.Parent = pill
	local priceText = Instance.new("TextLabel")
	priceText.Size = UDim2.new(1, -28, 1, 0)
	priceText.Position = UDim2.fromOffset(26, 0)
	priceText.BackgroundTransparency = 1
	priceText.Text = tostring(cost)
	priceText.TextColor3 = Color3.fromRGB(255, 255, 255)
	priceText.Font = Enum.Font.GothamBlack
	priceText.TextSize = 16
	priceText.TextXAlignment = Enum.TextXAlignment.Left
	priceText.Parent = pill

	local function refresh()
		if cost > 0 then
			nameLabel.Text = label
			pill.Visible = true
			priceText.Text = tostring(cost)
		else
			nameLabel.Text = label
			pill.Visible = (kind == "Shelf")
			priceText.Text = "FREE"
		end
	end
	refresh()

	local entry = {
		pad = pad,
		text = nameLabel,
		pill = pill,
		refresh = refresh,
		kind = kind,
		cost = cost,
		priceText = priceText,
		canAfford = false,
	}
	entry.setAffordable = function(ok)
		if entry.canAfford == ok then
			return
		end
		entry.canAfford = ok
		pill.BackgroundColor3 = ok and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(226, 85, 75)
		stroke.Color = ok and Color3.fromRGB(24, 110, 62) or Color3.fromRGB(150, 40, 34)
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
	-- staff are proper characters too, standing at their post
	return buildCharacter(plot.model, CFrame.new(plot.originX + x, 3.6, z), {
		name = name,
		shirt = shirt,
	})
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
		shelfWaves = 0,
		tills = {},
		pads = {},
		shoppers = 0,
	}

	local model = Instance.new("Folder")
	model.Name = "Plot" .. slot
	model.Parent = store
	plot.model = model

	local floor = part(model, "Floor", Vector3.new(64, 1, 48), CFrame.new(originX, 0.5, 0), Color3.fromRGB(228, 234, 244))
	floor.Material = Enum.Material.Marble
	part(model, "Walkway", Vector3.new(14, 0.06, 46), CFrame.new(originX, 1.03, 0), Color3.fromRGB(255, 214, 170), { canCollide = false })
	part(model, "Rug", Vector3.new(18, 0.08, 10), CFrame.new(originX, 1.06, 20), Color3.fromRGB(226, 85, 75), { canCollide = false })
	part(model, "BaseboardLeft", Vector3.new(0.4, 1.2, 48), CFrame.new(originX - 31.6, 1.6, 0), Color3.fromRGB(60, 72, 96), { canCollide = false })
	part(model, "BaseboardRight", Vector3.new(0.4, 1.2, 48), CFrame.new(originX + 31.6, 1.6, 0), Color3.fromRGB(60, 72, 96), { canCollide = false })
	part(model, "BackWall", Vector3.new(64, 12, 1), CFrame.new(originX, 7, -24), COL.wall)
	local function windowWall(side)
		if side == "front" then
			for _, wx in ipairs({ -19, 19 }) do
				part(model, "Sill", Vector3.new(26, 2.4, 1), CFrame.new(originX + wx, 2.2, 24), COL.wall)
				part(model, "Header", Vector3.new(26, 3, 1), CFrame.new(originX + wx, 11.5, 24), COL.wall)
				local glass = part(model, "Glass", Vector3.new(22, 6.2, 0.3), CFrame.new(originX + wx, 7.2, 24), Color3.fromRGB(200, 234, 255), { canCollide = false })
				glass.Material = Enum.Material.Glass
				glass.Transparency = 0.35
				glass.Reflectance = 0.05
				part(model, "FrameBottom", Vector3.new(23, 0.5, 0.6), CFrame.new(originX + wx, 4.1, 24), Color3.fromRGB(255, 255, 255), { canCollide = false })
				part(model, "FrameTop", Vector3.new(23, 0.5, 0.6), CFrame.new(originX + wx, 10.3, 24), Color3.fromRGB(255, 255, 255), { canCollide = false })
				part(model, "FrameMid", Vector3.new(0.4, 6.4, 0.6), CFrame.new(originX + wx, 7.2, 24), Color3.fromRGB(255, 255, 255), { canCollide = false })
				part(model, "FrameEnd1", Vector3.new(0.5, 6.6, 0.6), CFrame.new(originX + wx - 11, 7.2, 24), Color3.fromRGB(255, 255, 255), { canCollide = false })
				part(model, "FrameEnd2", Vector3.new(0.5, 6.6, 0.6), CFrame.new(originX + wx + 11, 7.2, 24), Color3.fromRGB(255, 255, 255), { canCollide = false })
			end
		else
			local wx = (side == "left") and -32 or 32
			part(model, "Sill", Vector3.new(1, 2.4, 48), CFrame.new(originX + wx, 2.2, 0), COL.wall)
			part(model, "Header", Vector3.new(1, 3, 48), CFrame.new(originX + wx, 11.5, 0), COL.wall)
			local glass = part(model, "Glass", Vector3.new(0.3, 6.2, 42), CFrame.new(originX + wx, 7.2, 0), Color3.fromRGB(200, 234, 255), { canCollide = false })
			glass.Material = Enum.Material.Glass
			glass.Transparency = 0.35
			glass.Reflectance = 0.05
			part(model, "FrameBottom", Vector3.new(0.6, 0.5, 43), CFrame.new(originX + wx, 4.1, 0), Color3.fromRGB(255, 255, 255), { canCollide = false })
			part(model, "FrameTop", Vector3.new(0.6, 0.5, 43), CFrame.new(originX + wx, 10.3, 0), Color3.fromRGB(255, 255, 255), { canCollide = false })
			for _, mz in ipairs({ -14, 0, 14 }) do
				part(model, "Mullion", Vector3.new(0.6, 6.4, 0.4), CFrame.new(originX + wx, 7.2, mz), Color3.fromRGB(255, 255, 255), { canCollide = false })
			end
		end
	end
	windowWall("front")
	windowWall("left")
	windowWall("right")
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
	local innerSign = part(model, "InnerSign", Vector3.new(24, 3, 0.4), CFrame.new(originX, 10.6, -23.2), COL.awning, { canCollide = false })
	local innerGui = Instance.new("SurfaceGui")
	innerGui.Face = Enum.NormalId.Back
	innerGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	innerGui.PixelsPerStud = 18
	innerGui.Adornee = innerSign
	innerGui.Parent = innerSign
	local innerText = Instance.new("TextLabel")
	innerText.Size = UDim2.fromScale(1, 1)
	innerText.BackgroundTransparency = 1
	innerText.Text = "FRESH  EVERY  DAY"
	innerText.TextColor3 = Color3.fromRGB(255, 255, 255)
	innerText.Font = Enum.Font.GothamBlack
	innerText.TextScaled = true
	innerText.Parent = innerGui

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

	-- the shell: roof and ceiling lights that really light the room
	part(model, "Roof", Vector3.new(64, 1, 48), CFrame.new(originX, 13, 0), COL.wall)
	for i = 1, 6 do
		local lx = -20 + ((i - 1) % 3) * 20
		local lz = (i <= 3) and -9 or 9
		local panel = part(model, "CeilingLight", Vector3.new(12, 0.3, 2.6), CFrame.new(originX + lx, 12.3, lz), Color3.fromRGB(255, 250, 232), { canCollide = false })
		panel.Material = Enum.Material.Neon
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 244, 214)
		light.Range = 36
		light.Brightness = 2.2
		light.Shadows = false
		light.Parent = panel
	end

	planter(model, originX - 12, 29)
	planter(model, originX + 12, 29)

	-- one tidy row of pads just inside the door, one pad per purchase
	-- the paying counter is part of the store, always there, on the left wall
	buildTill(plot, -24, 8)

	-- the cafe corner: wooden tables, chairs, plates, and people sitting at them
	local function cafeTable(tx, tz, seed)
		local top = part(model, "CafeTable", Vector3.new(8, 0.3, 6), CFrame.new(originX + tx, 2.6, tz), Color3.fromRGB(196, 128, 74))
		top.Material = Enum.Material.Wood
		for cx = 0, 3 do
			for cz = 0, 2 do
				if (cx + cz) % 2 == 0 then
					part(model, "Cloth", Vector3.new(2, 0.06, 2), CFrame.new(originX + tx - 3 + cx * 2, 2.77, tz - 2 + cz * 2), Color3.fromRGB(255, 255, 255), { canCollide = false })
				end
			end
		end
		for _, lx in ipairs({ -3.4, 3.4 }) do
			for _, lz in ipairs({ -2.4, 2.4 }) do
				part(model, "TableLeg", Vector3.new(0.4, 2.4, 0.4), CFrame.new(originX + tx + lx, 1.2, tz + lz), Color3.fromRGB(150, 96, 54))
			end
		end
		local seats = { { -2.6, -3.4, 0 }, { 2.6, -3.4, 0 }, { -2.6, 3.4, 0 }, { 2.6, 3.4, 0 } }
		for index, seat in ipairs(seats) do
			local sx = originX + tx + seat[1]
			local sz = tz + seat[2]
			part(model, "Chair", Vector3.new(2, 0.3, 2), CFrame.new(sx, 1.7, sz), Color3.fromRGB(170, 110, 62))
			part(model, "Cushion", Vector3.new(1.8, 0.2, 1.8), CFrame.new(sx, 1.9, sz), Color3.fromRGB(226, 85, 75), { canCollide = false })
			part(model, "ChairBack", Vector3.new(2, 2.2, 0.3), CFrame.new(sx, 2.8, sz + ((seat[2] > 0) and 0.9 or -0.9)), Color3.fromRGB(170, 110, 62))
			for _, lx in ipairs({ -0.8, 0.8 }) do
				for _, lz in ipairs({ -0.8, 0.8 }) do
					part(model, "ChairLeg", Vector3.new(0.25, 1.6, 0.25), CFrame.new(sx + lx, 0.8, sz + lz), Color3.fromRGB(140, 88, 48))
				end
			end
			-- plate, cutlery and a cup on the table in front of the seat
			local px = originX + tx + seat[1] * 0.55
			local pz = tz + seat[2] * 0.55
			local plate = part(model, "Plate", Vector3.new(0.12, 1.8, 1.8), CFrame.new(px, 2.85, pz) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(255, 255, 255), { canCollide = false })
			plate.Shape = Enum.PartType.Cylinder
			part(model, "Fork", Vector3.new(0.08, 0.9, 0.16), CFrame.new(px - 1.2, 2.9, pz), Color3.fromRGB(206, 210, 218), { canCollide = false })
			part(model, "Knife", Vector3.new(0.08, 0.9, 0.16), CFrame.new(px + 1.2, 2.9, pz), Color3.fromRGB(206, 210, 218), { canCollide = false })
			local cup = part(model, "Cup", Vector3.new(0.9, 0.7, 0.9), CFrame.new(px + 0.9, 3.1, pz - 1.3), Color3.fromRGB(255, 255, 255), { canCollide = false })
			cup.Shape = Enum.PartType.Cylinder
			cup.CFrame = CFrame.new(px + 0.9, 3.1, pz - 1.3) * CFrame.Angles(0, 0, math.pi / 2)
			-- a customer sitting there on two of the four chairs
			if (index + seed) % 2 == 1 then
				buildCharacter(model, CFrame.new(sx, 2.95, sz) * CFrame.Angles(0, (seat[2] > 0) and math.pi or 0, 0), {
					name = "Guest",
					seated = true,
				})
			end
		end
	end

	local CAFE = { { 6, -10, 1 }, { 17, -10, 2 }, { 6, -2, 3 }, { 17, -2, 4 } }
	for _, spot in ipairs(CAFE) do
		cafeTable(spot[1], spot[2], spot[3])
	end

	-- a display table with goods on the left
	part(model, "Table", Vector3.new(8, 1.2, 4), CFrame.new(originX - 8, 1.6, -2), Color3.fromRGB(214, 176, 128))
	part(model, "TableTop", Vector3.new(8.4, 0.3, 4.4), CFrame.new(originX - 8, 2.35, -2), Color3.fromRGB(255, 240, 220), { canCollide = false })
	for i = 1, 6 do
		local pile = part(model, "Goods", Vector3.new(1.1, 1.1, 1.1), CFrame.new(originX - 11 + (i - 1) * 1.2, 3.1, -2 + ((i % 2 == 0) and 0.8 or -0.8)), ITEM_COLORS[(i % #ITEM_COLORS) + 1], { canCollide = false })
		pile.Shape = Enum.PartType.Ball
	end
	for _, px in ipairs({ -29, 29 }) do
		part(model, "Pot", Vector3.new(2.6, 2.2, 2.6), CFrame.new(originX + px, 1.1, 18), Color3.fromRGB(196, 132, 86))
		local bush = part(model, "Bush", Vector3.new(4.4, 4.4, 4.4), CFrame.new(originX + px, 4.2, 18), Color3.fromRGB(64, 178, 88), { canCollide = false })
		bush.Shape = Enum.PartType.Ball
	end

	-- the stock phone on the wall next to the paying counter
	local phone = part(model, "StockPhone", Vector3.new(1.4, 2.2, 0.8), CFrame.new(originX - 16, 4.2, 9.6), COL.ink, { canCollide = false })
	part(model, "PhoneScreen", Vector3.new(1.0, 1.2, 0.2), CFrame.new(originX - 16, 4.4, 9.2), Color3.fromRGB(120, 220, 255), { canCollide = false })
	local phonePrompt = promptOn(phone, "Order stock", "Stock phone", 0.2)
	plot.phonePrompt = phonePrompt

	-- pads: circles spread around the entrance
	local row = {
		{ "Claim", "Claim this store", 0, COL.claim, -12, 20 },
		{ "Shelf", "Shelf", 0, COL.pad, -1, 20 },
		{ "Till", "Till", TILL_COST, COL.pad, 10, 20 },
		{ "Cashier", "Cashier", CASHIER_COST, COL.staffPad, -12, 12 },
		{ "Stocker", "Stocker", STOCKER_COST, COL.staffPad, -1, 12 },
		{ "PriceUpgrade", "Price Up", PRICE_COST, COL.upgrade, 10, 12 },
		{ "Parking", "Parking", PARKING_COST, COL.pad, 21, 12 },
		{ "Bakery", "Bakery", BAKERY_COST, COL.pad, -12, 4 },
		{ "SecondFloor", "2nd Floor", FLOOR_COST, COL.pad, -1, 4 },
		{ "Stock", "Order stock", 0, COL.pad, 21, 20 },
	}
	for _, info in ipairs(row) do
		local kind = info[1]
		if kind == "Claim" then
			buildPad(plot, kind, info[2], info[3], info[5], info[6], info[4], 6, function(player, entry)
				if plot.owner == player.UserId then
					return
				end
				plot.owner = player.UserId
				plot.ownerName = player.DisplayName
				plot.signText.Text = string.upper(player.DisplayName) .. "'S SUPERMARKET"
				entry.pad:Destroy()
				if entry.dot then
					entry.dot:Destroy()
				end
				popup(player, "Store claimed!")
				if saveStore then
					saveStore(player)
				end
			end)
		elseif kind == "Stock" then
			buildPad(plot, kind, info[2], info[3], info[5], info[6], info[4], 6, function(player)
				if orderStock then
					orderStock(plot, player)
				end
			end)
		elseif kind == "Shelf" then
			local entry = buildPad(plot, kind, info[2], info[3], info[5], info[6], info[4], 6, function(player)
				buy(plot, player, kind)
			end)
			-- the first shelf is free, after that it costs SHELF_COST
			entry.costOf = function()
				return (#plot.shelves == 0) and 0 or SHELF_COST
			end
		else
			buildPad(plot, kind, info[2], info[3], info[5], info[6], info[4], 6, function(player)
				buy(plot, player, kind)
			end)
		end
	end

	-- the plot outside: grass, pavement, path, trees, hedges, fence, lamp
	local grass = part(model, "Grass", Vector3.new(180, 2, 180), CFrame.new(originX, -1.2, 10), COL.grass)
	grass.Material = Enum.Material.Grass
	part(model, "Pavement", Vector3.new(70, 0.5, 18), CFrame.new(originX, 0.55, 32), Color3.fromRGB(206, 208, 214), { canCollide = false })
	part(model, "Kerb", Vector3.new(70, 0.9, 1.2), CFrame.new(originX, 0.45, 41), Color3.fromRGB(176, 178, 186), { canCollide = false })
	part(model, "Path", Vector3.new(14, 0.5, 70), CFrame.new(originX, 0.3, 44), COL.path, { canCollide = false })
	for _, tx in ipairs({ -38, 38 }) do
		part(model, "PathEdge", Vector3.new(1, 0.3, 70), CFrame.new(originX + tx, 0.6, 44), Color3.fromRGB(226, 214, 178), { canCollide = false })
	end

	tree(model, originX - 40, 30, 1.15)
	tree(model, originX + 40, 30, 1.15)
	tree(model, originX - 34, -30, 0.95)
	tree(model, originX + 34, -30, 0.95)
	tree(model, originX - 52, 56, 0.85)
	tree(model, originX + 52, 58, 0.9)
	palm(model, originX - 30, 56, 1)
	palm(model, originX + 30, 58, 1.05)
	palm(model, originX - 62, 40, 0.9)
	palm(model, originX + 62, 42, 0.95)
	part(model, "Sand", Vector3.new(150, 0.3, 26), CFrame.new(originX, 0.05, 54), Color3.fromRGB(244, 222, 168), { canCollide = false })
	part(model, "SandEdge", Vector3.new(150, 0.35, 2), CFrame.new(originX, 0.1, 66), Color3.fromRGB(230, 205, 150), { canCollide = false })

	-- hedges along the plot edge
	for _, hx in ipairs({ -56, -44, 44, 56 }) do
		local hedge = part(model, "Hedge", Vector3.new(10, 3.4, 6), CFrame.new(originX + hx, 1.7, 48), Color3.fromRGB(52, 160, 84))
		hedge.Material = Enum.Material.Grass
	end

	-- a white fence with two rails and a lamp
	for i = -5, 5 do
		local fx = i * 11
		if math.abs(fx) > 8 then
			part(model, "FencePost", Vector3.new(1.2, 6, 1.2), CFrame.new(originX + fx, 3, 62), COL.fence)
		end
	end
	part(model, "FenceRailTop", Vector3.new(120, 0.7, 0.7), CFrame.new(originX, 4.6, 62), COL.fence, { canCollide = false })
	part(model, "FenceRailMid", Vector3.new(120, 0.7, 0.7), CFrame.new(originX, 2.6, 62), COL.fence, { canCollide = false })

	local lampPost = part(model, "LampPost", Vector3.new(1.2, 14, 1.2), CFrame.new(originX - 26, 7, 36), Color3.fromRGB(58, 66, 84))
	local lampHead = part(model, "LampHead", Vector3.new(3, 1.4, 3), CFrame.new(originX - 26, 14.4, 36), Color3.fromRGB(255, 244, 200), { canCollide = false })
	lampHead.Material = Enum.Material.Neon
	local lampLight = Instance.new("PointLight")
	lampLight.Color = Color3.fromRGB(255, 240, 200)
	lampLight.Range = 26
	lampLight.Brightness = 1.4
	lampLight.Parent = lampHead

	-- the plot sign out by the road
	local plotSign = part(model, "PlotSign", Vector3.new(16, 6, 0.6), CFrame.new(originX, 9, 52), COL.awning, { canCollide = false })
	local signGui2 = Instance.new("SurfaceGui")
	signGui2.Face = Enum.NormalId.Back
	signGui2.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	signGui2.PixelsPerStud = 16
	signGui2.Adornee = plotSign
	signGui2.Parent = plotSign
	local signLabel = Instance.new("TextLabel")
	signLabel.Size = UDim2.fromScale(1, 1)
	signLabel.BackgroundTransparency = 1
	signLabel.Text = "SUPERMARKET\nEMPIRE"
	signLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	signLabel.Font = Enum.Font.GothamBlack
	signLabel.TextScaled = true
	signLabel.Parent = signGui2
	part(model, "SignLegLeft", Vector3.new(0.8, 8, 0.8), CFrame.new(originX - 6, 4, 52), Color3.fromRGB(58, 66, 84))
	part(model, "SignLegRight", Vector3.new(0.8, 8, 0.8), CFrame.new(originX + 6, 4, 52), Color3.fromRGB(58, 66, 84))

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
	billText.Text = "$"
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
	cashLabel.Text = "$" .. comma(START_CASH)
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

	-- the tutorial: a few steps, one at a time
	local tutorial = Instance.new("Frame")
	tutorial.Position = UDim2.fromOffset(14, 96)
	tutorial.Size = UDim2.fromOffset(300, 54)
	tutorial.BackgroundColor3 = Color3.fromRGB(24, 24, 40)
	tutorial.BackgroundTransparency = 0.1
	tutorial.BorderSizePixel = 0
	tutorial.Parent = gui
	round(tutorial, 12)
	outline(tutorial, Color3.fromRGB(255, 217, 61), 3)
	local tutorialText = Instance.new("TextLabel")
	tutorialText.Size = UDim2.new(1, -16, 1, -8)
	tutorialText.Position = UDim2.fromOffset(8, 4)
	tutorialText.BackgroundTransparency = 1
	tutorialText.Text = ""
	tutorialText.TextColor3 = Color3.fromRGB(255, 232, 154)
	tutorialText.Font = Enum.Font.GothamBold
	tutorialText.TextSize = 13
	tutorialText.TextWrapped = true
	tutorialText.TextXAlignment = Enum.TextXAlignment.Left
	tutorialText.Parent = tutorial

	-- the stock icon on the right of the screen
	local stockIcon = Instance.new("Frame")
	stockIcon.AnchorPoint = Vector2.new(1, 0.5)
	stockIcon.Position = UDim2.new(1, -12, 0.5, 0)
	stockIcon.Size = UDim2.fromOffset(62, 62)
	stockIcon.BackgroundColor3 = Color3.fromRGB(24, 24, 40)
	stockIcon.BackgroundTransparency = 0.08
	stockIcon.BorderSizePixel = 0
	stockIcon.Parent = gui
	round(stockIcon, 14)
	outline(stockIcon, COL.ink, 3)
	local stockWord = Instance.new("TextLabel")
	stockWord.Size = UDim2.new(1, 0, 0, 16)
	stockWord.Position = UDim2.fromOffset(0, -18)
	stockWord.BackgroundTransparency = 1
	stockWord.Text = "Stock"
	stockWord.TextColor3 = Color3.fromRGB(255, 255, 255)
	stockWord.Font = Enum.Font.GothamBlack
	stockWord.TextSize = 13
	stockWord.Parent = stockIcon
	local stockGlyph = Instance.new("TextLabel")
	stockGlyph.Size = UDim2.new(1, 0, 0, 26)
	stockGlyph.Position = UDim2.fromOffset(0, 8)
	stockGlyph.BackgroundTransparency = 1
	stockGlyph.Text = "[ ]"
	stockGlyph.TextColor3 = Color3.fromRGB(120, 220, 255)
	stockGlyph.Font = Enum.Font.GothamBlack
	stockGlyph.TextSize = 20
	stockGlyph.Parent = stockIcon
	local stockCount = Instance.new("TextLabel")
	stockCount.Size = UDim2.new(1, 0, 0, 18)
	stockCount.Position = UDim2.new(0, 0, 1, -20)
	stockCount.BackgroundTransparency = 1
	stockCount.Text = "0"
	stockCount.TextColor3 = Color3.fromRGB(255, 255, 255)
	stockCount.Font = Enum.Font.GothamBlack
	stockCount.TextSize = 14
	stockCount.Parent = stockIcon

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
		stockCount = stockCount,
		tutorial = tutorial,
		tutorialText = tutorialText,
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

	local savedShelves = math.min(tonumber(data.shelves) or 0, MAX_SHELVES)
	local guard = 0
	while #plot.shelves < savedShelves and guard < 10 do
		buy(plot, player, "Shelf", true, true)
		guard = guard + 1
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
			hud.cash.Text = "$" .. comma(cash.Value)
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
		local cost = (#plot.shelves == 0) and 0 or SHELF_COST
		if not (free or spend(player, cost)) then
			say("Not enough money")
			return
		end
		local waves = { 1, 2, 4, 6 }
		plot.shelfWaves = (plot.shelfWaves or 0) + 1
		local want = waves[math.min(plot.shelfWaves, #waves)]
		local made = 0
		for _ = 1, want do
			if #plot.shelves < MAX_SHELVES then
				local index = #plot.shelves + 1
				local slot = SHELF_SLOTS[index]
				local itemIndex = ((index - 1) % 4) + 1
				if plot.hasBakery and index > 4 then
					itemIndex = (index == 5) and 5 or 6
				end
				buildShelf(plot, itemIndex, slot[1], slot[2], slot[3])
				made = made + 1
			end
		end
		plot.extras = plot.extras + 1
		bought(string.format("%d shelf%s built - hold E at one to stock it", made, (made == 1) and "" or "s"))
		return
	elseif kind == "Till" then
		if #plot.tills >= MAX_TILLS then
			say("No room for more tills")
			return
		end
		if not (free or spend(player, TILL_COST)) then
			say("Not enough money")
			return
		end
		local slot = TILL_SLOTS[#plot.tills + 1]
		buildTill(plot, slot[1], slot[2])
		plot.extras = plot.extras + 1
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
			say("Not enough money")
			return
		end
		plot.hasCashier = true
		plot.extras = plot.extras + 1
		makeStaff(plot, -28.5, 6.2, Color3.fromRGB(34, 48, 74), "CashierFigure")
		bought("Cashier hired - the line moves faster")
	elseif kind == "Stocker" then
		if plot.hasStocker then
			say("You already have a stocker")
			return
		end
		if not (free or spend(player, STOCKER_COST)) then
			say("Not enough money")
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
			say("Not enough money")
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
			say("Not enough money")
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
			say("Not enough money")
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
			say("Not enough money")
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

local HAIR_COLORS = {
	Color3.fromRGB(42, 42, 42),
	Color3.fromRGB(92, 58, 32),
	Color3.fromRGB(196, 148, 88),
	Color3.fromRGB(24, 24, 30),
	Color3.fromRGB(140, 92, 48),
}
local PANTS_COLORS = {
	Color3.fromRGB(51, 65, 92),
	Color3.fromRGB(38, 44, 60),
	Color3.fromRGB(90, 74, 58),
	Color3.fromRGB(60, 72, 96),
}

local rigs = {}

-- a proper blocky Roblox character: head with a face and hair, torso, two arms,
-- two legs, its own outfit colours, and a simple walk / idle animation
buildCharacter = function(parent, torsoCFrame, opts)
	opts = opts or {}
	local shirt = opts.shirt or SHIRTS[math.random(1, #SHIRTS)]
	local pants = opts.pants or PANTS_COLORS[math.random(1, #PANTS_COLORS)]
	local skin = opts.skin or SKINS[math.random(1, #SKINS)]
	local hairColor = opts.hair or HAIR_COLORS[math.random(1, #HAIR_COLORS)]
	local style = opts.style or math.random(1, 3)

	local model = Instance.new("Model")
	model.Name = opts.name or "Shopper"
	model.Parent = parent

	local torso = part(model, "Torso", Vector3.new(2, 2, 1), torsoCFrame, shirt, { canCollide = false })
	model.PrimaryPart = torso
	local head = part(model, "Head", Vector3.new(1.6, 1.5, 1.3), torsoCFrame * CFrame.new(0, 1.75, 0), skin, { canCollide = false })
	local face = Instance.new("Decal")
	face.Name = "Face"
	face.Texture = "rbxasset://textures/face.png"
	face.Face = Enum.NormalId.Front
	face.Parent = head

	local hair = part(model, "Hair", Vector3.new(1.75, 0.45, 1.45), torsoCFrame * CFrame.new(0, 2.6, 0), hairColor, { canCollide = false })
	local hairExtra = nil
	if style == 2 then
		hairExtra = part(model, "HairSide", Vector3.new(0.4, 1.1, 1.45), torsoCFrame * CFrame.new(-0.8, 2.2, 0), hairColor, { canCollide = false })
	elseif style == 3 then
		hairExtra = part(model, "HairBack", Vector3.new(1.75, 1.1, 0.4), torsoCFrame * CFrame.new(0, 2.2, -0.6), hairColor, { canCollide = false })
	end

	local larm = part(model, "LeftArm", Vector3.new(1, 2, 1), torsoCFrame * CFrame.new(-1.5, 0, 0), shirt, { canCollide = false })
	local rarm = part(model, "RightArm", Vector3.new(1, 2, 1), torsoCFrame * CFrame.new(1.5, 0, 0), shirt, { canCollide = false })
	local lleg = part(model, "LeftLeg", Vector3.new(1, 2, 1), torsoCFrame * CFrame.new(-0.5, -1.6, 0), pants, { canCollide = false })
	local rleg = part(model, "RightLeg", Vector3.new(1, 2, 1), torsoCFrame * CFrame.new(0.5, -1.6, 0), pants, { canCollide = false })

	local crown = nil
	if opts.vip then
		crown = part(model, "Crown", Vector3.new(1.5, 0.5, 1.5), torsoCFrame * CFrame.new(0, 2.95, 0), Color3.fromRGB(255, 205, 60), { canCollide = false })
		crown.Material = Enum.Material.Neon
		for i = 1, 3 do
			local spike = part(model, "Spike", Vector3.new(0.3, 0.6, 0.3), torsoCFrame * CFrame.new(-0.5 + (i - 1) * 0.5, 3.35, 0), Color3.fromRGB(255, 225, 120), { canCollide = false })
			spike.Material = Enum.Material.Neon
		end
		local tag = Instance.new("BillboardGui")
		tag.Size = UDim2.fromOffset(90, 30)
		tag.StudsOffset = Vector3.new(0, 1.1, 0)
		tag.AlwaysOnTop = true
		tag.Adornee = crown
		tag.Parent = crown
		local tagText = Instance.new("TextLabel")
		tagText.Size = UDim2.fromScale(1, 1)
		tagText.BackgroundTransparency = 1
		tagText.Text = "VIP"
		tagText.TextColor3 = Color3.fromRGB(255, 220, 90)
		tagText.TextStrokeTransparency = 0.2
		tagText.Font = Enum.Font.GothamBlack
		tagText.TextScaled = true
		tagText.Parent = tag
	end

	rigs[model] = {
		crown = crown,
		torso = torso,
		head = head,
		hair = hair,
		hairExtra = hairExtra,
		larm = larm,
		rarm = rarm,
		lleg = lleg,
		rleg = rleg,
		phase = math.random() * 6,
		seated = opts.seated or false,
	}
	poseCharacter(model, 0, false)
	return model
end

poseCharacter = function(model, dt, walking)
	local rig = rigs[model]
	if not rig then
		return
	end
	local base = rig.torso.CFrame
	if rig.seated then
		rig.head.CFrame = base * CFrame.new(0, 1.75, 0)
		rig.hair.CFrame = base * CFrame.new(0, 2.6, 0)
		if rig.hairExtra then
			rig.hairExtra.CFrame = base * CFrame.new(-0.8, 2.2, 0)
		end
		rig.larm.CFrame = base * CFrame.new(-1.5, -0.1, 0.15) * CFrame.Angles(math.rad(-25), 0, 0)
		rig.rarm.CFrame = base * CFrame.new(1.5, -0.1, 0.15) * CFrame.Angles(math.rad(-25), 0, 0)
		rig.lleg.CFrame = base * CFrame.new(-0.5, -1.5, 0.7) * CFrame.Angles(math.rad(80), 0, 0)
		rig.rleg.CFrame = base * CFrame.new(0.5, -1.5, 0.7) * CFrame.Angles(math.rad(80), 0, 0)
		return
	end
	if walking then
		rig.phase = rig.phase + dt * 9
	end
	local swing = walking and (math.sin(rig.phase) * 0.65) or (math.sin(rig.phase * 0.12) * 0.06)
	local bob = walking and (math.abs(math.sin(rig.phase)) * 0.09) or 0
	rig.head.CFrame = base * CFrame.new(0, 1.75 + bob, 0)
	rig.hair.CFrame = base * CFrame.new(0, 2.6 + bob, 0)
	if rig.crown then
		rig.crown.CFrame = base * CFrame.new(0, 2.95 + bob, 0)
	end
	if rig.hairExtra then
		rig.hairExtra.CFrame = base * CFrame.new(-0.8, 2.2 + bob, 0)
	end
	rig.larm.CFrame = base * CFrame.new(-1.5, 0, 0) * CFrame.Angles(swing, 0, 0)
	rig.rarm.CFrame = base * CFrame.new(1.5, 0, 0) * CFrame.Angles(-swing, 0, 0)
	rig.lleg.CFrame = base * CFrame.new(-0.5, -1.6, 0) * CFrame.Angles(-swing * 0.8, 0, 0)
	rig.rleg.CFrame = base * CFrame.new(0.5, -1.6, 0) * CFrame.Angles(swing * 0.8, 0, 0)
end

local function makeShopper(plot)
	local vip = (math.random() < 0.1)
	local model = buildCharacter(store, CFrame.new(plot.originX, 3.6, 34), {
		name = (vip and "VIPShopper" or "Shopper"),
		vip = vip,
		shirt = (vip and Color3.fromRGB(255, 205, 60) or nil),
		pants = (vip and Color3.fromRGB(120, 92, 24) or nil),
		hair = (vip and Color3.fromRGB(255, 226, 130) or nil),
	})
	model:SetAttribute("VIP", vip)
	return model
end

local function walkTo(model, target)
	local root = model.PrimaryPart
	if not root then
		return true
	end
	local dt = task.wait()
	local pos = root.Position
	local flat = Vector3.new(target.X, pos.Y, target.Z)
	local delta = flat - pos
	if delta.Magnitude < 1.2 then
		poseCharacter(model, dt, false)
		return true
	end
	local step = delta.Unit * math.min(WALK_SPEED * dt, delta.Magnitude)
	root.CFrame = CFrame.lookAt(pos + step, flat)
	poseCharacter(model, dt, true)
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

	local function walk(point)
		while model.Parent and not walkTo(model, point) do end
		return model.Parent ~= nil
	end

	local lane = Vector3.new(plot.originX - 13, 3, 14)
	if not walk(Vector3.new(plot.originX + math.random(-6, 6), 3, 27)) then
		return
	end
	if not walk(lane) then
		return
	end
	local shelfSpot = Vector3.new(shelf.body.Position.X, 3, shelf.body.Position.Z + 4.5)
	if not walk(shelfSpot) then
		return
	end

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
	-- back out to the lane first, then along the customer side of the counter
	if not walk(lane) then
		return
	end
	table.insert(till.queue, model)
	local slot = #till.queue - 1
	local spot = Vector3.new(till.part.Position.X, 3, till.part.Position.Z + 4.5 + slot * 3)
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

	-- the customer waits at the counter: money only changes hands when the owner
	-- is standing at that counter. Nobody there, nobody pays.
	local owner = Players:GetPlayerByUserId(plot.owner)
	local counterSpot = Vector3.new(till.part.Position.X, 3, till.part.Position.Z - 4.5)
	local paid = false
	local waited = 0
	while model.Parent and waited < 25 do
		local character = owner and owner.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and (root.Position - counterSpot).Magnitude < 7.5 then
			paid = true
			break
		end
		task.wait(0.3)
		waited = waited + 0.3
	end

	if paid and model.Parent then
		task.wait(plot.hasCashier and PAY_TIME * 0.45 or PAY_TIME)
		local price = math.floor(shelf.price * (plot.priceLevel or 1))
		if model:GetAttribute("VIP") then
			price = price * 3
		end
		if owner then
			addCash(owner, price)
			popup(owner, (model:GetAttribute("VIP") and "+$" .. comma(price) .. " VIP!") or ("+$" .. comma(price)))
		end
		plot.sales = plot.sales + price
	end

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
-- 10. Restock: phone order, delivery truck, box, carry, place
-- ===========================================================
local watchBox
local carrying = {}   -- [player] = { box = part, item = number }
local boxItem = {}    -- [box] = item index

local function lowestShelf(plot)
	local pick = nil
	for _, shelf in ipairs(plot.shelves) do
		if shelf.stock < shelf.maxStock then
			if not pick or shelf.stock < pick.stock then
				pick = shelf
			end
		end
	end
	return pick
end

local function driveTruck(model, fromZ, toZ, seconds)
	local parts = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			table.insert(parts, { part = d, start = d.Position })
		end
	end
	local t = 0
	while t < seconds do
		local dt = task.wait()
		t = t + dt
		local alpha = math.min(1, t / seconds)
		for _, e in ipairs(parts) do
			e.part.Position = Vector3.new(e.start.X, e.start.Y, e.start.Z + (toZ - fromZ) * alpha)
		end
	end
end

local function makeTruck(plot)
	local model = Instance.new("Model")
	model.Name = "DeliveryTruck"
	model.Parent = plot.model
	part(model, "Cab", Vector3.new(8, 7, 9), CFrame.new(plot.originX, 4, 66), Color3.fromRGB(226, 85, 75))
	part(model, "Windscreen", Vector3.new(7.4, 3, 0.4), CFrame.new(plot.originX, 5.4, 61.6), Color3.fromRGB(180, 226, 255), { canCollide = false })
	part(model, "Trailer", Vector3.new(9, 9, 20), CFrame.new(plot.originX, 5.5, 80), Color3.fromRGB(255, 255, 255))
	part(model, "Stripe", Vector3.new(9.2, 1.4, 20.2), CFrame.new(plot.originX, 7.6, 80), Color3.fromRGB(47, 191, 113), { canCollide = false })
	for _, wz in ipairs({ 63, 72, 86 }) do
		for _, wx in ipairs({ -4.6, 4.6 }) do
			local wheel = part(model, "Wheel", Vector3.new(2, 4, 4), CFrame.new(plot.originX + wx, 2, wz), Color3.fromRGB(38, 38, 46), { canCollide = false })
			wheel.Shape = Enum.PartType.Cylinder
			wheel.CFrame = CFrame.new(plot.originX + wx, 2, wz) * CFrame.Angles(0, 0, math.pi / 2)
		end
	end
	return model
end

local function deliver(plot, shelf, player)
	local truck = makeTruck(plot)
	task.spawn(function()
		driveTruck(truck, 0, -34, 3)
		-- the worker hops out with the box
		local worker = buildCharacter(plot.model, CFrame.new(plot.originX + 4, 3.6, 40), {
			name = "Worker",
			shirt = Color3.fromRGB(74, 157, 240),
		})
		task.wait(0.6)

		local look = ITEM_LOOKS[((shelf.itemIndex - 1) % #ITEM_LOOKS) + 1]
		local box = part(plot.model, "DeliveryBox", Vector3.new(3.2, 3.2, 3.2), CFrame.new(plot.originX + 4, 1.8, 32), look[1])
		box:SetAttribute("ItemName", shelf.item.Name)
		boxItem[box] = shelf
		watchBox(box, player)
		task.wait(0.8)
		worker:Destroy()
		driveTruck(truck, -34, 0, 3)
		truck:Destroy()
		popup(player, shelf.item.Name .. " delivered - pick up the box")
	end)
end

orderStock = function(plot, player)
	if plot.owner ~= player.UserId then
		popup(player, "Not your store")
		return
	end
	local shelf = lowestShelf(plot)
	if not shelf then
		popup(player, "Everything is full")
		return
	end
	if not spend(player, shelf.restockCost) then
		popup(player, "Need $" .. shelf.restockCost)
		return
	end
	popup(player, "Ordered " .. shelf.item.Name .. "  $" .. shelf.restockCost)
	deliver(plot, shelf, player)
end

-- pick a box up by walking into it, carry it above your head
watchBox = function(box, player)
	box.Touched:Connect(function(hit)
		local character = hit.Parent
		local who = character and Players:GetPlayerFromCharacter(character)
		if not who or who ~= player then
			return
		end
		if carrying[who] or not box.Parent then
			return
		end
		carrying[who] = { box = box }
		box:SetAttribute("Carried", true)
		task.spawn(function()
			while box.Parent and carrying[who] and carrying[who].box == box do
				local char = who.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				if root then
					box.CFrame = CFrame.new(root.Position + Vector3.new(0, 4.6, 0))
				end
				task.wait(0.05)
			end
		end)
	end)
end

-- placing it: touch the matching shelf while carrying
local function watchShelfTouch(plot, shelf)
	shelf.body.Touched:Connect(function(hit)
		local character = hit.Parent
		local player = character and Players:GetPlayerFromCharacter(character)
		if not player then
			return
		end
		local held = carrying[player]
		if not held or not held.box or not held.box.Parent then
			return
		end
		if boxItem[held.box] ~= shelf then
			popup(player, "Wrong shelf - this box is for " .. (held.box:GetAttribute("ItemName") or "another item"))
			return
		end
		shelf.stock = shelf.maxStock
		plot.restocked = true
		refreshShelf(shelf)
		held.box:Destroy()
		carrying[player] = nil
		popup(player, shelf.item.Name .. " shelf full")
	end)
end

-- wire the phone prompt and the shelf touch for every plot that appears
task.spawn(function()
	while true do
		task.wait(1)
		for _, plot in ipairs(plots) do
			if plot.phonePrompt and not plot.phoneWired then
				plot.phoneWired = true
				plot.phonePrompt.Triggered:Connect(function(player)
					orderStock(plot, player)
				end)
			end
			for _, shelf in ipairs(plot.shelves) do
				if not shelf.watched then
					shelf.watched = true
					watchShelfTouch(plot, shelf)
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
		lines[#lines + 1] = string.format("%d.  %s   $%s", i, owners[i].name, comma(owners[i].cash))
	end
	local listText = (#lines > 0) and table.concat(lines, "\n") or "Waiting for the first shop..."

	local richest = owners[1]
	local richestText = (richest and richest.name ~= "") and
		string.format("The Richest is %s with $%s", richest.name, comma(richest.cash)) or
		"The Richest is nobody yet"

	local bestPlot, bestSales = nil, -1
	for _, plot in ipairs(plots) do
		if plot.owner ~= 0 and plot.sales > bestSales then
			bestPlot, bestSales = plot, plot.sales
		end
	end
	local bestText = bestPlot and string.format("Best store: %s  -  $%s sold", bestPlot.ownerName, comma(bestSales)) or "No stores claimed yet"

	for _, plot in ipairs(plots) do
		if plot.boardText then
			plot.boardText.Text = "RICHEST OWNERS\n\n" .. listText .. "\n\n" .. bestText
		end
	end

	for player, hud in pairs(huds) do
		hud.richest.Text = richestText
		local mine = nil
		for _, other in ipairs(plots) do
			if other.owner == player.UserId then
				mine = other
			end
		end
		hud.stars.Text = string.format("%d.0", math.min(5, mine and mine.extras or 0))
		if hud.tutorial then
			local step = 1
			if mine then
				if mine.owner == 0 then
					step = 1
				elseif #mine.shelves == 0 then
					step = 2
				elseif mine.sales == 0 then
					step = 3
				elseif not mine.restocked then
					step = 4
				else
					step = 0
				end
			end
			local STEPS = {
				"Step on the orange Claim circle at the door",
				"Step on the Shelf circle - the first shelf is free",
				"Stand behind the counter: shoppers pay you there",
				"Shelf empty? Step on Order stock, carry the box to it",
			}
			if step == 0 then
				hud.tutorial.Visible = false
			else
				hud.tutorial.Visible = true
				hud.tutorialText.Text = string.format("Step %d of 4  -  %s", step, STEPS[step])
			end
		end
		if hud.stockCount then
			local low = 0
			if mine then
				for _, shelf in ipairs(mine.shelves) do
					if shelf.stock < shelf.maxStock then
						low = low + 1
					end
				end
			end
			hud.stockCount.Text = tostring(low)
		end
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
					local cost = entry.costOf and entry.costOf() or entry.cost
					if entry.costOf and entry.priceText then
						entry.cost = cost
						entry.priceText.Text = (cost > 0) and tostring(cost) or "FREE"
					end
					local ok = (cost == 0) or (plot.owner ~= 0 and cash >= cost)
					entry.setAffordable(ok)
				end
			end
		end
	end
end)

print("[Supermarket Empire] ready - a private store is built for every player as they join.")
