-- How the day's modes mark planes, on this screen only (server marks Inky and Gold on the model; DayState): Ink Spill's
-- blue splashes, drips and the drop over enemy inky planes, Gold Rush's golden planes and the pop when yours folds into
-- the next one. Pictures: .planning/beta-05/21-tue-ink-spill.jpg, 23-thu-gold-rush.jpg.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local DayState = require(script.Parent.DayState)
local DayArt = require(script.Parent.DayArt)
local Light = require(script.Parent.LightMode)
local DayLooks = {}

local INK = Color3.fromRGB(24, 38, 150)
local GOLD, GOLD_LINE = Color3.fromRGB(255, 196, 30), Color3.fromRGB(255, 232, 110)
local PAPER = Color3.fromRGB(250, 246, 232)
local ROUND = "rbxasset://textures/particles/smoke_main.dds"
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local MARK_REACH = 900 -- studs an enemy's ink drop mark reads from
local POP_SECONDS, SCRAPS = 0.35, 14
-- Splashes as shares of the plane's half width (x) and half length (z, + is the tail), side 1 on top and -1 underneath.
-- The first three are all a slow phone gets.
local SPOTS = { { -0.5, 0.4, 1 }, { 0.1, -0.35, 1 }, { 0.35, 0.3, -1 }, { 0.55, 0.55, 1 }, { -0.4, 0.3, -1 }, { -0.1, -0.3, -1 } }

local worn = {} -- plane -> { ink = {...}, gold = {...} }
local wasClean = {} -- plane's name -> seen clean, so turning inky (often as a new model) splashes
local points -- my Gold Rush step as last heard
local scraps, folder, popAt
local connection

local function make(class, list, props, parent)
	local thing = Instance.new(class)
	for key, value in props do thing[key] = value end
	thing.Parent = parent
	table.insert(list, thing)
	return thing
end

local function billboard(list, root, name, w, h, up)
	return make("BillboardGui", list, { Name = name, Adornee = root, Size = UDim2.fromOffset(w, h), AlwaysOnTop = true,
		LightInfluence = 0, StudsOffsetWorldSpace = Vector3.new(0, up, 0) }, root)
end

local function shape(parent, x, y, side, colour, round)
	local frame = Instance.new("Frame")
	frame.AnchorPoint, frame.Position, frame.Size = Vector2.new(0.5, 0.5), UDim2.fromOffset(x, y), UDim2.fromOffset(side, side)
	frame.BackgroundColor3, frame.BorderSizePixel, frame.Rotation = colour, 0, if round then 0 else 45
	if round then Instance.new("UICorner", frame).CornerRadius = UDim.new(0.5, 0) end
	frame.Parent = parent
end

-- A drop: a circle with a turned square for its tip, a white rim behind. The drawn one (angry eyes) wins once uploaded.
local function dropMark(list, root)
	local gui = billboard(list, root, "InkDrop", 34, 42, 9)
	gui.MaxDistance = MARK_REACH
	if DayArt.put(gui, "Art", "inkDrop", 0, 0, 34, 42).Image ~= "" then return gui end
	for _, layer in { { 16, Color3.new(1, 1, 1) }, { 14, INK } } do
		local r, colour = layer[1], layer[2]
		shape(gui, 17, 26 - r * 0.707, r, colour, false)
		shape(gui, 17, 26, r * 2, colour, true)
	end
	return gui
end

-- Where the paper is under a spot: straight down (or up) onto the plane's own hit shapes (what is drawn can't be hit). nil: past its edge.
local function onPaper(root, size, params, x, z, side)
	local hit = workspace:Raycast(root.CFrame * Vector3.new(x, side * size.Y, z), -root.CFrame.UpVector * side * size.Y * 2, params)
	if hit then return hit.Position, if hit.Normal:Dot(root.CFrame.UpVector) * side > 0 then hit.Normal else -hit.Normal end
	return nil
end

local function splash(model, root, grow, low)
	local ink = { made = {} }
	local size = model:GetExtentsSize()
	local seed = 0
	for i = 1, #model.Name do seed = (seed * 31 + string.byte(model.Name, i)) % 1000003 end
	local random = Random.new(seed)
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { model:FindFirstChild("Colliders") }
	local home = make("Folder", ink.made, { Name = "DayInk" }, nil)
	local models = game:GetService("ReplicatedStorage").FlyFightPaper.Assets:FindFirstChild("DayParts") -- (splat1..3; until they are in the place: flat discs)
	local function disc(at, normal, across)
		local along = normal:Cross(root.CFrame.LookVector)
		along = (if along.Magnitude > 0.01 then along else normal:Cross(root.CFrame.RightVector)).Unit
		local part, full = nil, nil
		if models then
			part, full = models:FindFirstChild("splat" .. random:NextInteger(1, 3)):Clone(), Vector3.new(across * 1.5, 0.2, across * 1.5)
			part.CFrame = CFrame.fromMatrix(at + normal * 0.08, along, normal) * CFrame.Angles(0, random:NextNumber(0, 2 * math.pi), 0)
		else
			part, full = Instance.new("Part"), Vector3.new(0.06, across, across)
			part.Shape, part.Material, part.Color = Enum.PartType.Cylinder, Enum.Material.SmoothPlastic, INK
			part.CFrame = CFrame.fromMatrix(at + normal * 0.06, normal, along)
		end
		part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow, part.Massless = false, false, false, false, true
		part.Anchored, part.Size = false, if grow then full:Min(Vector3.new(0.05, 0.05, 0.05)) else full
		local weld = Instance.new("Weld")
		weld.Part0, weld.Part1, weld.C0 = root, part, root.CFrame:ToObjectSpace(part.CFrame)
		weld.Parent = part
		part.Parent = home
		if grow then TweenService:Create(part, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = full }):Play() end
	end
	local function blot(x, z, side, across)
		local at, normal = onPaper(root, size, params, x, z, side)
		if at then disc(at, normal, across) end
	end
	for i = 1, if low then 3 else #SPOTS do
		local spot = SPOTS[i]
		local x, z = (spot[1] + random:NextNumber(-0.08, 0.08)) * size.X / 2, (spot[2] + random:NextNumber(-0.08, 0.08)) * size.Z / 2
		local across = size.X * random:NextNumber(0.13, 0.2)
		blot(x, z, spot[3], across)
		-- three smaller ones off its edge make it irregular
		for _ = 1, models and 0 or 3 do
			local turn, reach = random:NextNumber(0, 2 * math.pi), across * random:NextNumber(0.4, 0.75)
			blot(x + math.cos(turn) * reach, z + math.sin(turn) * reach, spot[3], across * random:NextNumber(0.25, 0.55))
		end
	end
	home.Parent = model
	local tail = make("Attachment", ink.made, { Position = Vector3.new(0, 0, size.Z / 2) }, root)
	ink.drip = make("ParticleEmitter", ink.made, { Texture = ROUND, Color = ColorSequence.new(INK), Rate = if low then 2 else 6,
		Lifetime = NumberRange.new(0.7, 1), Speed = NumberRange.new(0, 2), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, -40, 0),
		Size = NumberSequence.new(1.4, 0.7), Transparency = NumberSequence.new(0), LightEmission = 0 }, tail)
	if grow then ink.drip:Emit(if low then 6 else 16) end
	ink.mark = dropMark(ink.made, root)
	-- A skin that arrives late hides the paper the splashes lie on: put them on again.
	ink.watch = model.DescendantAdded:Connect(function(part)
		if part:GetAttribute("SkinPiece") then ink.stale = true end
	end)
	return ink
end

local function gild(model, root, mine, low)
	local gold = { made = {}, off = {} }
	gold.glow = make("Highlight", gold.made, { Name = "DayGold", Adornee = model, FillColor = GOLD, FillTransparency = 0.2,
		OutlineColor = GOLD_LINE, OutlineTransparency = 0,
		-- everybody else's gold shows through walls
		DepthMode = if mine then Enum.HighlightDepthMode.Occluded else Enum.HighlightDepthMode.AlwaysOnTop }, model)
	make("ParticleEmitter", gold.made, { Texture = SPARK, Color = ColorSequence.new(GOLD_LINE), Rate = if low then 3 else 8,
		Lifetime = NumberRange.new(0.4, 0.8), Speed = NumberRange.new(0, 3), SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new(1.6, 0),
		LightEmission = 1, LightInfluence = 0, LockedToPart = true }, root)
	if mine then
		-- a level ring round your plane: two half circles, each one curved beam
		local r = model:GetExtentsSize().X * 0.7
		local function point(x, way)
			return make("Attachment", gold.made, { CFrame = CFrame.fromMatrix(Vector3.new(x, 0, 0), Vector3.new(0, 0, way), Vector3.yAxis) }, root)
		end
		for _, side in { 1, -1 } do
			make("Beam", gold.made, { Attachment0 = point(-r, side), Attachment1 = point(r, -side), CurveSize0 = r * 4 / 3, CurveSize1 = r * 4 / 3,
				Width0 = 0.5, Width1 = 0.5, Segments = if low then 12 else 24, Color = ColorSequence.new(GOLD_LINE), LightEmission = 1,
				LightInfluence = 0, Transparency = NumberSequence.new(0.25) }, root)
		end
	else
		-- A far plane of a slow phone has no drawn parts to colour (LightMode): a gold diamond stands for it.
		gold.far = billboard(gold.made, root, "GoldFar", 18, 18, 0)
		shape(gold.far, 9, 9, 12, GOLD, false)
	end
	return gold
end

local function strip(model, key)
	local entry = worn[model]
	local look = entry and entry[key]
	if not look then return end
	if look.watch then look.watch:Disconnect() end
	for outline in look.off or {} do outline.Enabled = true end
	for _, thing in look.made do thing:Destroy() end
	entry[key] = nil
end

local function look(low)
	local mode = DayState.mode()
	local mine = DayState.plane(DayState.me)
	for model in worn do
		if not model.Parent then strip(model, "ink"); strip(model, "gold"); worn[model] = nil end
	end
	for _, model in workspace.Planes:GetChildren() do
		local root = model:FindFirstChild("Root")
		if not root then continue end
		local entry = worn[model] or {}
		worn[model] = entry
		local alive = model:GetAttribute("State") ~= "DESTROYED"
		local inky = mode == "INK" and model:GetAttribute("Inky") and alive
		if entry.ink and (not inky or entry.ink.stale) then strip(model, "ink") end
		if inky then
			if not entry.ink then
				entry.ink = splash(model, root, wasClean[model.Name], low)
				wasClean[model.Name] = nil
			end
			entry.ink.drip.Enabled = model:GetAttribute("State") == "FLYING"
			entry.ink.mark.Enabled = model ~= mine and not (mine and mine:GetAttribute("Inky")) and model:GetAttribute("State") == "FLYING"
		elseif mode == "INK" and alive then
			wasClean[model.Name] = true
		end
		local golden = mode == "GOLD" and model:GetAttribute("Gold") and alive
		if entry.gold and not golden then strip(model, "gold") end
		if golden then
			entry.gold = entry.gold or gild(model, root, model.Name == DayState.me, low)
			local gold = entry.gold
			-- One outline a model: FlightHUD's own waits while the plane is gold.
			for _, child in model:GetChildren() do
				if child:IsA("Highlight") and child ~= gold.glow and child.Enabled then
					child.Enabled = false
					gold.off[child] = true
				end
			end
			if gold.far then gold.far.Enabled = model:GetAttribute("Far") == true end
		end
	end
end

local function fold(low)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "DayFold"
		scraps = {}
		for i = 1, if low then 8 else SCRAPS do
			local part = Instance.new("Part")
			part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
			part.Material, part.Color, part.Size = Enum.Material.SmoothPlastic, PAPER, Vector3.new(1.3, 0.08, 0.9)
			part.Transparency, part.Parent = 1, folder
			scraps[i] = part
		end
		folder.Parent = workspace
	end
	popAt = os.clock()
end

local function pop()
	local mine = DayState.plane(DayState.me)
	local root = mine and mine:FindFirstChild("Root")
	local t = (os.clock() - popAt) / POP_SECONDS
	if t >= 1 or not root then
		popAt = nil
		for _, part in scraps do part.Transparency = 1 end
		return
	end
	local out = 3 + 12 * (1 - (1 - t) ^ 2)
	for i, part in scraps do
		local a = i / #scraps * math.pi * 2
		part.CFrame = root.CFrame * CFrame.new(math.cos(a) * out, (i % 3 - 1) * out * 0.3, math.sin(a) * out) * CFrame.Angles(a + t * 8, a * 2, t * 6)
		part.Transparency = t * t
	end
end

local function stop()
	if connection then connection:Disconnect(); connection = nil end
	for model in worn do strip(model, "ink"); strip(model, "gold") end
	table.clear(worn); table.clear(wasClean)
	if folder then folder:Destroy() end
	folder, scraps, popAt, points = nil, nil, nil, nil
end

local function heard()
	local mode = DayState.mode()
	if mode ~= "INK" and mode ~= "GOLD" then stop(); return end
	if mode == "GOLD" then
		local now = DayState.view.points and DayState.view.points[DayState.me]
		if points and now and now > points then fold(Light.on()) end
		points = now
	end
	if connection then return end
	local clock = 1
	connection = RunService.Heartbeat:Connect(function(dt)
		if popAt then pop() end
		clock += dt
		if clock < 0.1 then return end
		clock = 0
		look(Light.on())
	end)
end

function DayLooks.start()
	DayState.changed.Event:Connect(heard)
	heard()
end

return DayLooks
