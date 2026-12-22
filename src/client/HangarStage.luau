-- HangarStage: the Hangar's first page as a real room (Alan 2026-12-19,
-- docs/decisions/2026-12-19-hangar-scene-becomes-the-workshop.md). Your planes hang on a pegboard as real models, the
-- picked one floats over a turntable, turning slowly (drag it to look), the mechanic holds Customize and the stats
-- stand on an easel. HangarShowroom builds the room (its look, Astra's); this file puts the planes in it, turns the
-- picked one, aims the camera and catches the taps. The room is a set of its own, built on this screen only, far
-- above the map, and the game's camera is lent to it while the page is up.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local Root = game.ReplicatedStorage.FlyFightPaper
local Aircraft = require(Root.Shared.Aircraft)
local Builder = require(Root.Shared.BuilderModel)
local SkinFit = require(Root.Shared.SkinFit)
local Showroom = require(script.Parent.HangarShowroom)
local PlaneLooks = require(script.Parent.PlaneLooks)

local ORIGIN = CFrame.new(0, 3000, 0) -- empty sky: nothing of the map is near, and the room is closed anyway
local SPIN = 0.35 -- radians a second the floating plane turns by itself (the old photo's speed)
local BOB, BOB_SECONDS = 0.3, 3.2 -- how far it rises and sinks, in studs, and how long one rise and fall takes
-- The floating plane's lowest point stays this far above the turntable however it is turned (Alan 2026-12-19: bigger
-- planes clipped the stand, and so did any plane tipped over to show its underside), so it rises as it tips.
local GAP = 3
local BACK = 9 -- how fast a let-go plane turns back to how it sat (Alan: "it should snap back"); bigger is faster
local TAP_MIN = 56 -- a tap area's smallest side, in pixels (a 44-point finger)
local STEP = "HangarStage"
local CORNERS = {}
for _, x in { -1, 1 } do for _, y in { -1, 1 } do for _, z in { -1, 1 } do table.insert(CORNERS, Vector3.new(x, y, z)) end end end

local Stage = {}

-- layer: the Hangar's ScreenGui cover (tap areas go in it, under the sheet). catalog: the parts catalog.
-- api: pick(i), tab(presets: boolean), customize(), rename(): what a tap asks for.
function Stage.new(cover, catalog, api)
	local camera = workspace.CurrentCamera
	local set, slots, count
	local hung, hero = {}, nil -- hung[i] = { key, model }; hero = { key, model, off }
	-- Grab the wheel and it turns (the plane rides on it); grab the plane and it alone turns and tips, any way up, and
	-- goes back to how it sat when let go (Alan 2026-12-19). wheel: the turntable's turn. own: the plane's own turn and
	-- tip on top of that. held: the drag going on, on "plane" or "wheel".
	local wheel, own, held = 0.6, { turn = 0, tip = 0 }, nil
	local shown, borrowed, started = false, nil, 0
	local data, hide

	local frame = Instance.new("Frame")
	frame.Name, frame.BackgroundTransparency, frame.Size, frame.Visible, frame.ZIndex = "Stage", 1, UDim2.fromScale(1, 1), false, 0
	frame.Parent = cover
	local plates = {}

	-- A plane as a real model at `at`, `widest` studs across its longer side. flying: built as a flying plane is (its
	-- pieces held to an anchored Root by welds), so a skin's own movement plays as it does in a match; otherwise still.
	-- Returns the model and where its middle is from its pivot. Waits while its skin goes on.
	local function make(loadout, skin, widest, flying)
		local model = Instance.new("Model")
		model.Name = "ShowPlane"
		local root = Instance.new("Part")
		root.Name, root.Anchored, root.Transparency, root.Size = "Root", true, 1, Vector3.new(2, 1, 2)
		root.CanCollide, root.CanQuery, root.CanTouch, root.CFrame = false, false, false, ORIGIN * CFrame.new(0, -60, 0) -- built under the floor
		root.Parent, model.PrimaryPart = model, root
		model.Parent = set.folder
		if flying then model:SetAttribute("State", "FLYING"); model:SetAttribute("Cruising", true) end -- (the Hot Rod's pipes pop, the Ninja's scarf waves)
		if not Aircraft.build(model, loadout, catalog, not flying) then model:Destroy(); return nil end
		if skin then pcall(PlaneLooks.dressPreview, model, skin) end
		if not model.Parent then return nil end
		local size = model:GetExtentsSize() -- (Root stands square to the world: X is the wingspan, Z nose to tail)
		model:ScaleTo(widest / math.max(size.X, size.Z))
		-- A whole-shape skin's moving pieces remember where they sit as they go on (a Crane shrunk afterwards came apart,
		-- 2026-12-19), so now that the plane has its size, the skin goes on again at that size.
		if skin and SkinFit.has(skin) then pcall(PlaneLooks.dressPreview, model, skin) end
		if not model.Parent then return nil end
		local middle, box = model:GetBoundingBox()
		return model, root.CFrame:PointToObjectSpace(middle.Position), box / 2
	end
	local function keyOf(loadout, skin)
		return HttpService:JSONEncode({ loadout.body, loadout.nose, loadout.wings, loadout.tail, loadout.utility or "", loadout.weapon_mounts, skin or "" })
	end

	local function hang(i, build, skin)
		local loadout = Builder.new(catalog, build.loadout).candidate
		local key = keyOf(loadout, skin)
		local spot = hung[i]
		if spot and spot.key == key then
			if spot.model then spot.model:PivotTo(slots[i] * CFrame.new(-spot.off)) end
			return
		end
		if spot and spot.model then spot.model:Destroy() end
		spot = { key = key }
		hung[i] = spot
		task.spawn(function()
			local model, off = make(loadout, skin, set.slotSize, false)
			if hung[i] ~= spot or not model then if model then model:Destroy() end; return end
			spot.model, spot.off = model, off
			model:PivotTo(slots[i] * CFrame.new(-off))
		end)
	end
	local function float(loadout, skin)
		local key = keyOf(loadout, skin)
		if hero and hero.key == key then return end
		-- The last plane stays up, still turning, until the new one is dressed.
		local old = hero
		local mine = { key = key, last = old and (old.model or old.last), lastOff = old and (old.model and old.off or old.lastOff),
			lastHalf = old and (old.model and old.half or old.lastHalf) }
		hero = mine
		task.spawn(function()
			local model, off, half = make(loadout, skin, set.heroSize, true)
			if hero ~= mine or not model then if model then model:Destroy() end; return end
			if mine.last then mine.last:Destroy() end
			mine.model, mine.off, mine.half, mine.last = model, off, half, nil
		end)
	end

	-- Tap areas: a flat rectangle in the room (or a whole box, when the size has a depth), seen from the room's camera,
	-- becomes an unseen button on the screen.
	local function rect(spot)
		local lo, hi = Vector2.new(math.huge, math.huge), Vector2.new(-math.huge, -math.huge)
		local half = Vector3.new(spot.size.X, spot.size.Y, typeof(spot.size) == "Vector3" and spot.size.Z or 0) / 2
		for _, corner in CORNERS do
			local at = camera:WorldToViewportPoint(spot.cframe * (corner * half))
			lo, hi = Vector2.new(math.min(lo.X, at.X), math.min(lo.Y, at.Y)), Vector2.new(math.max(hi.X, at.X), math.max(hi.Y, at.Y))
		end
		local middle, size = (lo + hi) / 2, hi - lo
		size = Vector2.new(math.max(size.X, TAP_MIN), math.max(size.Y, TAP_MIN))
		return middle - size / 2, size
	end
	local function plate(name, spot, tapped)
		local button = plates[name]
		if not button then
			button = Instance.new("TextButton")
			button.Name, button.Text, button.BackgroundTransparency = name, "", 1
			button.Parent = frame
			plates[name] = button
			if tapped then button.Activated:Connect(tapped) end
		end
		button.Visible = spot ~= nil
		if spot then
			local at, size = rect(spot)
			button.Position, button.Size = UDim2.fromOffset(at.X, at.Y), UDim2.fromOffset(size.X, size.Y)
		end
		return button
	end
	local function aim()
		local view = camera.ViewportSize
		local at, fov = set.cameraFor(view.X / math.max(view.Y, 1))
		camera.CameraType, camera.CFrame, camera.FieldOfView = Enum.CameraType.Scriptable, at, fov
		return at
	end
	local function place()
		if not (set and shown and data) then return end
		aim()
		-- The camera counts from the screen clear of a phone's notch, the cover from the very edge: without this every tap
		-- area sat a notch's width left of what it's for (2026-12-20; half a paper on an iPhone: Presets pressed Loadouts).
		local clear = cover:FindFirstAncestorWhichIsA("PlayerGui").SafeArea.AbsolutePosition - cover.AbsolutePosition
		frame.Position = UDim2.fromOffset(clear.X, clear.Y)
		local spots = set.spots
		for i = 1, 6 do
			plate("Pick" .. i, i <= count and spots["Pick" .. i] or nil, function() api.pick(i) end).ZIndex = 3 -- (over the floating plane's, which reaches up over the middle names)
		end
		-- A phone's view puts the two papers up in Roblox's own row of buttons, behind its chat and mic (Alan 2026-12-19):
		-- there they move along the board until they clear the last button.
		set.slideTabs(0)
		local low, size = rect(spots.TabLoadouts)
		local bar = GuiService.TopbarInset
		if low.Y < bar.Max.Y then set.slideTabs((bar.Min.X + 8 - low.X) / size.X * spots.TabLoadouts.size.X) end
		plate("TabLoadouts", data.tabs and spots.TabLoadouts or nil, function() api.tab(false) end)
		plate("TabPresets", data.tabs and spots.TabPresets or nil, function() api.tab(true) end)
		plate("Customize", spots.Customize, function() api.customize() end).ZIndex = 2 -- (over the wheel's wide tap area where they meet)
		-- (Presets are fixed planes: their names can't be changed)
		plate("NameSpot", not data.classes and spots.Name or nil, function() api.rename() end)
		plate("RenameSpot", not data.classes and spots.Pencil or nil, function() api.rename() end)
		for _, name in { "Health", "Speed", "Climb", "Swerve", "Lift", "Weight" } do plate(name .. "Row", spots[name]).Active = false end
		-- The wheel and, over it, the floating plane: each is dragged by itself.
		local eye = camera.CFrame.Position
		local top = set.stand:GetPivot().Position
		-- The wheel's tap area is the whole wheel as the screen shows it, rim and all (Alan 2026-12-19: "anywhere you grab
		-- the wheel, it should move").
		local around, round = set.stand:GetBoundingBox()
		local grabs = {
			wheel = plate("Wheel", { cframe = around, size = round }),
			plane = plate("Turn", { cframe = CFrame.lookAt(top + Vector3.new(0, GAP + set.heroSize * 0.3, 0), eye), size = Vector2.new(set.heroSize * 1.1, set.heroSize * 0.75) }),
		}
		grabs.wheel.ZIndex, grabs.plane.ZIndex = 1, 2
		for kind, grab in grabs do
			if grab:GetAttribute("Wired") then continue end
			grab:SetAttribute("Wired", true)
			local function press(input) return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch end
			grab.InputBegan:Connect(function(input) if press(input) then held = { kind = kind, at = input.Position, input = input } end end)
		end
	end
	-- A drag begun on the wheel or the plane follows the pointer wherever it goes, off the piece too (Alan 2026-12-19: a
	-- wheel grabbed by its edge stopped the moment the pointer left it).
	UserInputService.InputChanged:Connect(function(input)
		if not (held and (input.UserInputType == Enum.UserInputType.MouseMovement or input == held.input)) then return end
		local dx, dy = (input.Position.X - held.at.X) * 0.015, (input.Position.Y - held.at.Y) * 0.015
		held.at = input.Position
		if held.kind == "wheel" then wheel += dx else own.turn += dx; own.tip += dy end -- (all the way over: no stop)
	end)
	UserInputService.InputEnded:Connect(function(input)
		if held and (input == held.input or input.UserInputType == Enum.UserInputType.MouseButton1) then held = nil end
	end)

	local function step(dt)
		if not shown then return end
		if not cover.Visible then hide(); return end
		aim()
		local t = os.clock() - started
		if not held then wheel += dt * SPIN end
		if not (held and held.kind == "plane") then
			-- back the short way round, to level and facing as the wheel has it
			own.turn = (own.turn + math.pi) % (2 * math.pi) - math.pi
			own.tip = (own.tip + math.pi) % (2 * math.pi) - math.pi
			local keep = math.exp(-dt * BACK)
			own.turn, own.tip = own.turn * keep, own.tip * keep
		end
		local top = set.stand:GetPivot().Position
		set.stand:PivotTo(CFrame.new(top) * (ORIGIN - ORIGIN.Position) * CFrame.Angles(0, wheel, 0))
		local model = hero and (hero.model or hero.last)
		if model and model.Parent then
			local off, half = hero.model and hero.off or hero.lastOff, hero.model and hero.half or hero.lastHalf
			local facing = (set.hover - set.hover.Position) * CFrame.Angles(0, wheel + own.turn, 0) * CFrame.Angles(own.tip, 0, 0)
			-- how far the plane reaches down from its middle, turned as it is
			local down = math.abs(facing.XVector.Y) * half.X + math.abs(facing.YVector.Y) * half.Y + math.abs(facing.ZVector.Y) * half.Z
			local height = top.Y + GAP + down + math.sin(t / BOB_SECONDS * math.pi * 2) * BOB
			model:PivotTo(CFrame.new(set.hover.X, height, set.hover.Z) * facing * CFrame.new(-off))
		end
		if set.step then set.step(t) end
	end

	local self = {}
	-- data: builds = { { name, loadout, locked? } }, shown (which one floats), ring (which one is ringed, or nil),
	-- classes (the Presets board), range, tabs (may the board be switched), skins (what each hung plane wears: a skin
	-- belongs to the plane, Alan 2026-12-19), skin (the floating plane's), draft (the floating plane's parts),
	-- title, rows, note (the easel's page), sign (the words on the mechanic's sign).
	function self.show(new)
		data = new
		if not set then set = Showroom.build(workspace, ORIGIN, cover:FindFirstAncestorWhichIsA("PlayerGui")) end
		if not shown then
			shown, started, held = true, os.clock(), nil
			borrowed = { type = camera.CameraType, fov = camera.FieldOfView, at = camera.CFrame }
			frame.Visible = true
			Root:SetAttribute("Showroom", true) -- (the winners' scene and the vote cards keep out of it: RoundEnd)
			RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 5, step)
		end
		if count ~= #data.builds then
			for i = #data.builds + 1, 6 do if hung[i] and hung[i].model then hung[i].model:Destroy() end; hung[i] = nil end
		end
		count = #data.builds
		slots = set.layout(count)
		local names, locked = {}, {}
		for i, build in data.builds do
			names[i] = build.name
			if build.locked then locked[i] = "Unlocks at level " .. build.locked end
			hang(i, build, data.skins and data.skins[i] or nil)
		end
		set.names(names, locked)
		set.pick(data.ring)
		set.tab(data.classes and "presets" or "loadouts", { range = data.range == true })
		set.stats(data.title, data.rows, data.note, not data.classes) -- (a preset's name can't be changed: no pencil)
		if set.sign then set.sign(data.sign) end -- ("Skins & trails" on the Presets board)
		float(data.draft, data.skin)
		place()
	end
	function hide()
		if not shown then return end
		shown, frame.Visible, held = false, false, nil
		RunService:UnbindFromRenderStep(STEP)
		Root:SetAttribute("Showroom", nil)
		camera.CameraType, camera.FieldOfView, camera.CFrame = borrowed.type, borrowed.fov, borrowed.at -- (left here, it showed this room again after Play)
	end
	self.hide = hide
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(place)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(place) -- (Roblox adds a button, the mic's for one)
	cover:GetPropertyChangedSignal("AbsolutePosition"):Connect(place) -- (a phone turned the other way up: its notch changes sides)
	return self
end

return Stage
