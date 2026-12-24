-- The Range's targets (docs/systems/tutorial.md): each card target (CombatService:addCard, in workspace.RangeCards,
-- `RangeTarget` = its colour) is drawn as a flat painted paper-plane cut-out on a stick (pieces in UIAssets.range). It
-- faces the stage front, tilts with its swoop, and turns over on its stick when it changes direction. Each hit tears it more (pictures
-- 0-3); when folded it rips in two, the halves fall away in a burst of scraps and the stick sinks out of sight (the
-- server brings a fresh one up after the wait). Targets in rows no longer picked tip back whole and sink (`Lowered`);
-- The Crash Course's paper balloons (`RangeTarget` = "balloon") hang from nothing and burst into scraps with a pop.
-- the row-picker plates (RangeStage) tip back with a ting while picked (`Down`).
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Art = require(Root.Shared.UIAssets).range
local Course = require(Root.Shared.TrainingCourse)
local Audio = require(script.Parent.Audio)
local Targets = {}

local LENGTH = 26 -- studs nose to tail; the picture's own shape gives the height
local PX = { full = Vector2.new(1024, 535), back = Vector2.new(687, 717), front = Vector2.new(745, 364), scrap = Vector2.new(448, 366) }
local STICK = 420 -- long enough to reach below the row in front of it from the top of the highest swoop
local TURN = 0.3 -- seconds to turn over on the stick
local RISE = 0.6 -- seconds a fresh one takes to rise into place
local TEARS = 4 -- pictures 0..3, then it splits

local function image(color, key)
	return Art["target" .. (color == "blue" and "Blue" or "Red") .. key]
end
-- A thin card showing `art` the right way round from the front and mirrored from behind, like real paper.
local function card(art, px)
	local size = px / PX.full.X * LENGTH
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "Card", Vector3.new(size.X, size.Y, 0.2), 1
	-- Queryable so the plane can point at the card under the crosshair (FlightController); only this client sees it.
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, true, false, false
	for _, face in { Enum.NormalId.Back, Enum.NormalId.Front } do
		local gui = Instance.new("SurfaceGui")
		gui.Face, gui.LightInfluence, gui.MaxDistance, gui.Parent = face, 0, 5000, part
		local label = Instance.new("ImageLabel")
		label.Name, label.Size, label.BackgroundTransparency, label.Image, label.Parent = "Art", UDim2.fromScale(1, 1), 1, art, gui
		if face == Enum.NormalId.Front then
			label.ImageRectOffset, label.ImageRectSize = Vector2.new(px.X, 0), Vector2.new(-px.X, px.Y)
		end
	end
	return part
end
local function setArt(part, art)
	for _, gui in part:GetChildren() do
		if gui:IsA("SurfaceGui") then gui.Art.Image = art end
	end
end

local BALLOONS = { Color3.fromRGB(226, 66, 52), Color3.fromRGB(255, 196, 44), Color3.fromRGB(64, 132, 222) }
local function balloon(name)
	local d = Course.BALLOON * 2
	local model = Instance.new("Model")
	local function put(size, frame, color, shape)
		local part = Instance.new("Part")
		part.Size, part.CFrame, part.Color, part.Shape, part.Material = size, frame, color, shape or Enum.PartType.Block, Enum.Material.SmoothPlastic
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow, part.Parent = true, false, false, false, false, model
		return part
	end
	local color = BALLOONS[(tonumber(name:match("(%d+)$")) or 1) % #BALLOONS + 1]
	model.PrimaryPart = put(Vector3.one * d, CFrame.new(), color, Enum.PartType.Ball)
	model.PrimaryPart.CanQuery = true -- (the plane points at what is under the crosshair)
	put(Vector3.one * d * 0.86, CFrame.new(0, -d * 0.13, 0), color, Enum.PartType.Ball) -- (narrower at the foot)
	put(Vector3.new(1.8, 3.2, 3.2), CFrame.new(0, -d * 0.58, 0) * CFrame.Angles(0, 0, math.pi / 2), color, Enum.PartType.Cylinder)
	put(Vector3.one * d * 0.2, CFrame.new(-d * 0.22, d * 0.27, d * 0.27), Color3.new(1, 1, 1), Enum.PartType.Ball).Transparency = 0.35 -- (its shine)
	put(Vector3.new(16, 0.5, 0.5), CFrame.new(0, -d * 0.58 - 8.6, 0) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(250, 244, 230), Enum.PartType.Cylinder)
	return model
end

function Targets.start()
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "RangeTargets", workspace
	local stage = Course.RANGE.origin.Rotation -- cards face the front of the stage
	task.spawn(function()
		local list = {}
		for _, color in { "Red", "Blue" } do
			for _, key in { "0", "1", "2", "3", "HalfBack", "HalfFront" } do table.insert(list, Art["target" .. color .. key]) end
		end
		table.insert(list, Art.scrap)
		ContentProvider:PreloadAsync(list)
	end)
	local live = {}
	local function add(model)
		local color = model:GetAttribute("RangeTarget")
		if not color or live[model] then return end
		if color == "balloon" then
			local t = { balloon = balloon(model.Name), born = os.clock() }
			t.balloon.Parent = folder
			live[model] = t
			return
		end
		local t = { color = color, step = 0, turn = 0, tilt = 0, born = os.clock(), card = card(image(color, "0"), PX.full) }
		t.stick = Instance.new("Part")
		t.stick.Name, t.stick.Shape, t.stick.Size = "Stick", Enum.PartType.Cylinder, Vector3.new(STICK, 1.2, 1.2)
		t.stick.Color, t.stick.Material = Color3.fromRGB(205, 165, 110), Enum.Material.Wood
		t.stick.Anchored, t.stick.CanCollide, t.stick.CanQuery, t.stick.CanTouch, t.stick.CastShadow = true, false, false, false, false
		t.card.Parent, t.stick.Parent = folder, folder
		live[model] = t
	end
	local function tearDown(model, t)
		live[model] = nil
		if t.balloon then
			local at = t.balloon.PrimaryPart.CFrame
			local popped = model:GetAttribute("State") == "DESTROYED" -- (else it was only put away)
			t.balloon:Destroy()
			if not popped then return end
			Audio.play("pop", at.Position)
			for i = 1, 5 do
				local scrap = card(Art.scrap, PX.scrap)
				scrap.Size *= 0.5 + 0.25 * i / 5
				scrap.CFrame, scrap.CanQuery, scrap.Anchored, scrap.Parent = at * CFrame.Angles(0, i * 1.3, i), false, false, folder
				scrap.AssemblyLinearVelocity = Vector3.new(math.cos(i * 1.26) * 34, 16 + i * 5, math.sin(i * 1.26) * 34)
				scrap.AssemblyAngularVelocity = Vector3.new(i, 4 - i, 2)
				Debris:AddItem(scrap, 1.6)
			end
			return
		end
		-- Two halves fly apart and fall, scraps burst out, the stick sinks below the row.
		for _, half in { { key = "HalfBack", px = PX.back, at = Vector3.new(-0.19, 0.12, 0), push = -1 }, { key = "HalfFront", px = PX.front, at = Vector3.new(0.21, -0.05, 0), push = 1 } } do
			local piece = card(image(t.color, half.key), half.px)
			piece.CFrame = t.card.CFrame * CFrame.new(half.at * LENGTH)
			piece.Anchored, piece.Parent = false, folder
			piece.AssemblyLinearVelocity = t.card.CFrame:VectorToWorldSpace(Vector3.new(half.push * 16, 14, 0))
			piece.AssemblyAngularVelocity = t.card.CFrame:VectorToWorldSpace(Vector3.new(0, 0, -half.push * 4))
			Debris:AddItem(piece, 3)
		end
		local burst = card(Art.scrap, PX.scrap)
		burst.CFrame, burst.Size, burst.Parent = t.card.CFrame, burst.Size * 0.5, folder
		local grow = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(burst, grow, { Size = burst.Size * 3.2 }):Play()
		for _, gui in burst:GetChildren() do
			if gui:IsA("SurfaceGui") then TweenService:Create(gui.Art, grow, { ImageTransparency = 1 }):Play() end
		end
		Debris:AddItem(burst, 0.5)
		t.card:Destroy()
		TweenService:Create(t.stick, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = t.stick.CFrame - Vector3.new(0, STICK, 0) }):Play()
		Debris:AddItem(t.stick, 1.1)
	end
	-- Not picked any more: it tips back whole, stick and all, and sinks out of sight.
	local function lower(model, t)
		live[model] = nil
		local hinge = t.card.CFrame * CFrame.new(0, -t.card.Size.Y / 2, 0)
		local info = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(t.card, info, { CFrame = hinge * CFrame.Angles(-math.rad(85), 0, 0) * CFrame.new(0, t.card.Size.Y / 2, 0) - Vector3.new(0, 40, 0) }):Play()
		TweenService:Create(t.stick, info, { CFrame = t.stick.CFrame - Vector3.new(0, 40, 0) }):Play()
		Debris:AddItem(t.card, 0.7)
		Debris:AddItem(t.stick, 0.7)
	end
	-- Row-picker plates: down (tipped back on its hinge, stick and all) while picked, with a ting when it goes. The
	-- stage's parts can arrive after the stage itself, so each plate is hooked up as it arrives and finds its stick
	-- (`StickOf`) when it first moves.
	local function plate(part, model)
		local hinge = CFrame.new(part:GetAttribute("Hinge")) * stage
		local tip = hinge * CFrame.Angles(-math.rad(80), 0, 0) * hinge:Inverse()
		local up = { [part] = part.CFrame }
		local function set(sound)
			for _, other in model:GetChildren() do
				if other:GetAttribute("StickOf") == part:GetAttribute("RangePick") and not up[other] then up[other] = other.CFrame end
			end
			local isDown = part:GetAttribute("Down") == true
			local info = TweenInfo.new(0.25, Enum.EasingStyle.Back, isDown and Enum.EasingDirection.Out or Enum.EasingDirection.InOut)
			for piece, rest in up do
				TweenService:Create(piece, info, { CFrame = isDown and tip * rest or rest }):Play()
			end
			if sound and isDown then Audio.play("plate", up[part].Position) end
		end
		part:GetAttributeChangedSignal("Down"):Connect(function() set(true) end)
		task.defer(set, false)
	end
	local function watchStage(model)
		local function check(part)
			if part:GetAttribute("RangePick") then plate(part, model) end
		end
		model.ChildAdded:Connect(check)
		for _, part in model:GetChildren() do check(part) end
	end
	workspace.ChildAdded:Connect(function(child) if child.Name == "RangeStage" then watchStage(child) end end)
	if workspace:FindFirstChild("RangeStage") then watchStage(workspace.RangeStage) end
	local function watchCards(cards)
		cards.ChildAdded:Connect(add)
		for _, model in cards:GetChildren() do add(model) end
	end
	workspace.ChildAdded:Connect(function(child) if child.Name == "RangeCards" then watchCards(child) end end)
	if workspace:FindFirstChild("RangeCards") then watchCards(workspace.RangeCards) end
	RunService.RenderStepped:Connect(function(dt)
		for model, t in live do
			local path = Course.pathOf(model)
			if not model.Parent or not path or model:GetAttribute("State") == "DESTROYED" then
				tearDown(model, t)
				continue
			end
			if model:GetAttribute("Lowered") then
				lower(model, t)
				continue
			end
			-- On its set path (TrainingCourse.pathOf), as the server judges it.
			local pose = Course.pathAt(path, workspace:GetServerTimeNow())
			if t.balloon then -- (it swells into place, and sways)
				local up = math.min(1, (os.clock() - t.born) / RISE)
				t.balloon:ScaleTo(math.max(0.05, up))
				t.balloon:PivotTo(CFrame.new(pose.Position) * CFrame.Angles(0, 0, math.sin(os.clock() * 1.7 + pose.Position.X) * 0.12))
				continue
			end
			-- Its heading on the stage: across (turns it over) and up/down (tilts it).
			local look = stage:VectorToObjectSpace(pose.LookVector)
			local facing = look.X >= 0 and 0 or math.pi
			t.turn += math.clamp(facing - t.turn, -math.pi * dt / TURN, math.pi * dt / TURN)
			local tilt = math.clamp(math.atan2(look.Y, math.abs(look.X)), -0.6, 0.6)
			t.tilt += (tilt - t.tilt) * math.min(1, dt * 6)
			local share = 1 - (model:GetAttribute("Health") or 0) / math.max(1, model:GetAttribute("MaxHealth") or 1)
			local step = math.min(TEARS - 1, math.floor(share * TEARS))
			if step ~= t.step then
				t.step = step
				setArt(t.card, image(t.color, tostring(step)))
			end
			local rise = math.max(0, 1 - (os.clock() - t.born) / RISE)
			local at = pose.Position - Vector3.new(0, rise * rise * 60, 0)
			-- Tilting about the turned card's own axis lifts the nose whichever way it faces.
			t.card.CFrame = CFrame.new(at) * stage * CFrame.Angles(0, t.turn, 0) * CFrame.Angles(0, 0, t.tilt)
			t.stick.CFrame = CFrame.new(at - Vector3.new(0, t.card.Size.Y * 0.3 + STICK / 2, 0)) * CFrame.Angles(0, 0, math.rad(90))
		end
	end)
end

return Targets
