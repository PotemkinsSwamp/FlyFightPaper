-- HangarStage: the Hangar's first page as a real room (Alan 2026-12-19,
-- docs/decisions/2026-12-19-hangar-scene-becomes-the-workshop.md). Your planes hang on a pegboard as real models, the
-- picked one floats over a turntable, turning slowly (drag it to look), the mechanic holds Customize and the stats
-- stand on an easel. HangarShowroom builds the room (its look, Astra's); this file puts the planes in it, turns the
-- picked one, aims the camera and catches the taps. The room is a set of its own, built on this screen only, far
-- above the map, and the game's camera is lent to it while the page is up.
-- Customize is the same room seen closer (Alan 2026-12-24, docs/decisions/2026-12-24-customize-in-the-showroom.md): the
-- plane holds still at the left, turned to show the kind of part that is open, and that kind hangs as real parts on
-- HangarPartsBoard's board (its look, Astra's) at the right. HangarParts says what is on it.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local Root = game.ReplicatedStorage.FlyFightPaper
local Aircraft = require(Root.Shared.Aircraft)
local Builder = require(Root.Shared.BuilderModel)
local SkinFit = require(Root.Shared.SkinFit)
local Showroom = require(script.Parent.HangarShowroom)
local PartsBoard = require(script.Parent.HangarPartsBoard)
local TrailPreview = require(script.Parent.HangarTrailPreview)
local PaperUI = require(script.Parent.PaperUI)
local PlaneLooks = require(script.Parent.PlaneLooks)
local Upgrades = require(Root.Shared.PartUpgrades)

local ORIGIN = CFrame.new(0, 3000, 0) -- empty sky: nothing of the map is near, and the room is closed anyway
local SPIN = 0.35 -- radians a second the floating plane turns by itself (the old photo's speed)
local BOB, BOB_SECONDS = 0.3, 3.2 -- how far it rises and sinks, in studs, and how long one rise and fall takes
-- The floating plane's lowest point stays this far above the turntable however it is turned (Alan 2026-12-19: bigger
-- planes clipped the stand, and so did any plane tipped over to show its underside), so it rises as it tips.
local GAP = 3
local BACK = 9 -- how fast a let-go plane turns back to how it sat (Alan: "it should snap back"); bigger is faster
local STAYS = 10 -- seconds a let-go plane stays as it was turned first, "so you can see things" (Alan 2026-12-24)
local TAP_MIN = 56 -- a tap area's smallest side, in pixels (a 44-point finger)
local STEP = "HangarStage"
local GLIDE = 0.45 -- seconds the camera takes between the first page and Customize
-- How the plane is turned in Customize for each kind (degrees: turned, tipped nose up, rolled), to show that part.
local POSES = {
	weapons = { 222, -24, -8 }, body = { 222, -26, -8 }, nose = { 232, -18, -8 }, wings = { 214, -36, -6 }, tail = { 322, 24, 0 },
	boost = { 308, 18, 0 }, skin = { 222, -28, -8 }, trail = { 264, -6, -30 },
}
local EASE = 6 -- how fast it turns to the next pose; bigger is faster
-- Which of a plane's pieces belong to a kind (Aircraft names them), for the yellow outline and the dots.
local PIECES = { body = "^body", nose = "^nose", wings = "^wings", tail = "^tail", boost = "^Booster" }
local YELLOW = Color3.fromRGB(255, 214, 60)
local CORNERS = {}
for _, x in { -1, 1 } do for _, y in { -1, 1 } do for _, z in { -1, 1 } do table.insert(CORNERS, Vector3.new(x, y, z)) end end end

local Stage = {}

-- layer: the Hangar's ScreenGui cover (tap areas go in it, under the sheet). catalog: the parts catalog.
-- api: pick(i), tab(presets: boolean), customize(), rename(): what a tap asks for. In Customize: kind(key), card(i),
-- page(by), act(i), mount(i).
function Stage.new(cover, catalog, api)
	local camera = workspace.CurrentCamera
	local set, slots, count
	local hung, hero = {}, nil -- hung[i] = { key, model }; hero = { key, model, off }
	-- Grab the wheel and it turns (the plane rides on it); grab the plane and it alone turns and tips, any way up, and
	-- goes back to how it sat STAYS seconds after it was let go (Alan 2026-12-19, 2026-12-24). The wheel stays where it is
	-- put. wheel: the turntable's turn. own: the plane's own turn and tip on top of that. held: the drag going on, on
	-- "plane" or "wheel". letGo: when the plane was last let go. parked: the wheel was turned by hand, so it no longer turns
	-- by itself. spun: how far the wheel was turned in Customize, for the kind that is open (posed).
	local wheel, own, held = 0.6, { turn = 0, tip = 0 }, nil
	local letGo, parked, spun, posed = -math.huge, false, 0, nil
	local function staying() return os.clock() - letGo < STAYS end
	local shown, borrowed, started = false, nil, 0
	local data, hide
	-- Customize: view = the parts board (HangarPartsBoard), parts = what HangarParts says is on it (nil on the first page),
	-- items[i] = { key, model } what hangs on hook i, pose = the plane's turn now, from = where the camera's glide began.
	local view, parts, items, pose, from = nil, nil, {}, nil, nil
	local marks, outlines, trail = {}, {}, nil
	local swipe -- a finger or the mouse pressed on the board: { at, input }
	local swiped = 0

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
		PlaneLooks.fold(model, loadout)
		pcall(PlaneLooks.dressPreview, model, skin)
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
		return HttpService:JSONEncode({ loadout.body, loadout.nose, loadout.wings, loadout.tail, loadout.utility or "", loadout.weapon_mounts, skin or "", Upgrades.plane(loadout, PlaneLooks.upgrades) })
	end
	local function isPhone() return PaperUI.isPhone() end
	local function shape() return camera.ViewportSize.X / math.max(camera.ViewportSize.Y, 1) end
	-- Where the plane floats on the page that is up, and how big.
	local function hover()
		if not parts then return set.hover, set.heroSize end
		if view.hoverFor then return view.hoverFor(shape(), isPhone()) end
		return view.hover, view.heroSize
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
		local _, widest = hover()
		local key = keyOf(loadout, skin) .. math.round(widest * 10)
		if hero and hero.key == key then return end
		-- The last plane stays up, still turning, until the new one is dressed.
		local old = hero
		local mine = { key = key, last = old and (old.model or old.last), lastOff = old and (old.model and old.off or old.lastOff),
			lastHalf = old and (old.model and old.half or old.lastHalf) }
		hero = mine
		task.spawn(function()
			local model, off, half = make(loadout, skin, widest, true)
			if hero ~= mine or not model then if model then model:Destroy() end; return end
			if mine.last then mine.last:Destroy() end
			mine.model, mine.off, mine.half, mine.last, mine.loadout = model, off, half, nil, loadout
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
		local at, fov = (parts and view or set).cameraFor(shape(), isPhone())
		if from then
			local k = math.min(1, (os.clock() - from.at) / GLIDE)
			local eased = 0.5 - math.cos(k * math.pi) / 2
			at, fov = from.cframe:Lerp(at, eased), from.fov + (fov - from.fov) * eased
			if k == 1 then from = nil end
		end
		camera.CameraType, camera.CFrame, camera.FieldOfView = Enum.CameraType.Scriptable, at, fov
		return at
	end
	-- What hangs on a hook, turned the way it shows best and sized to the box the board gives it. A plane's own part comes
	-- off a whole plane built with it, so it has the colours it has in the air.
	local function piece(want, loadout)
		local model
		if want.kind == "weapons" or want.kind == "boost" then
			local assets, name = Root.Assets, "launcher_" .. Aircraft.look(want.id)
			if want.kind == "boost" then name = want.id end
			local source = assets.AircraftPieces:FindFirstChild(name) or assets.EquipmentParts:FindFirstChild(name)
			if not source then return nil end
			model = Instance.new("Model")
			for _, part in source:IsA("BasePart") and { source } or source:GetChildren() do
				if part:IsA("BasePart") then
					local copy = part:Clone()
					copy.Anchored, copy.CanCollide, copy.CanQuery, copy.CanTouch, copy.Parent = true, false, false, false, model
				end
			end
			model.Parent = set.folder
			return model, CFrame.Angles(0, math.rad(107), 0) * CFrame.Angles(math.rad(4), 0, 0)
		elseif want.kind == "skin" then
			model = make(loadout, want.id, 12, false)
			if model then model:SetAttribute("Still", true) end
			return model, CFrame.Angles(math.rad(72), 0, 0)
		end
		local whole = Builder.clone(loadout)
		whole[want.kind] = want.id
		if want.kind ~= "body" then whole.body = "body_standard" end -- (a wide body would hold the two wings apart)
		whole.weapon_mounts = {}
		for i = 1, catalog:get(whole.body).mount_count do whole.weapon_mounts[i] = false end
		model = make(whole, nil, 12, false)
		if not model then return nil end
		for _, part in model.Appearance:GetChildren() do if not part.Name:find(PIECES[want.kind]) then part:Destroy() end end
		return model, if want.kind == "body" then CFrame.Angles(math.rad(48), 0, 0) * CFrame.Angles(0, math.rad(72), 0) elseif want.kind == "tail" then CFrame.Angles(math.rad(16), 0, 0) * CFrame.Angles(0, math.rad(-58), 0) else CFrame.Angles(math.rad(50), 0, 0) * CFrame.Angles(0, math.rad(10), 0)
	end
	local function hangItem(i, want, hold, loadout)
		local key = want and hold and table.concat({ want.kind, want.id, tostring(hold.size), tostring(hold.cframe), want.kind == "skin" and keyOf(loadout) or Upgrades.condition(PlaneLooks.upgrades, want.id) }, "|") or nil
		local now = items[i]
		if (now and now.key) == key then return end
		if now and now.model then now.model:Destroy() end
		items[i] = key and { key = key } or nil
		if not key then return end
		local mine = items[i]
		task.spawn(function()
			local model, turn = piece(want, loadout)
			if not model then return end
			if items[i] ~= mine then model:Destroy(); return end
			mine.model = model
			local facing = hold.cframe * CFrame.Angles(0, math.pi, 0)
			local pivot = model.PrimaryPart and model.PrimaryPart.CFrame or CFrame.new()
			-- Its box as it will hang: every corner of every piece that shows, turned.
			local function box()
				local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
				for _, part in model:GetDescendants() do
					if part:IsA("BasePart") and part.Transparency < 1 and part ~= model.PrimaryPart then
						local at = turn * pivot:ToObjectSpace(part.CFrame)
						for _, corner in CORNERS do
							local p = at * (corner * part.Size / 2)
							lo, hi = lo:Min(p), hi:Max(p)
						end
					end
				end
				return lo, hi
			end
			if not model.PrimaryPart then model.WorldPivot = pivot end
			local lo, hi = box()
			local size = hi - lo
			if size.X ~= size.X or size.X <= 0 then return end
			local scale = math.min(hold.size.X / size.X, hold.size.Y / size.Y, hold.size.Z / size.Z)
			model:ScaleTo(model:GetScale() * scale)
			if want.kind == "skin" and SkinFit.has(want.id) then pcall(PlaneLooks.dressPreview, model, want.id) end -- (a whole shape again at its last size: see make)
			pivot = model.PrimaryPart and model.PrimaryPart.CFrame or model.WorldPivot
			lo, hi = box()
			-- (a low piece rests on its pegs, it doesn't float in the middle of its box)
			local down = math.min(0, (hi.Y - lo.Y) / 2 - hold.size.Y * 0.4)
			model:PivotTo(facing * CFrame.new(Vector3.new(0, down, 0) - (lo + hi) / 2) * turn)
		end)
	end

	-- The marks on the floating plane in Customize: a tag on each gun with the button that fires it, a dashed ring with a
	-- plus on each empty spot, a dot on each other kind of part. Each is a button; `at` is where it sits on the plane.
	local function mark(name, tapped)
		local got = marks[name]
		if got then return got end
		local button = Instance.new("TextButton")
		button.Name, button.Text, button.BackgroundTransparency, button.AnchorPoint = name, "", 1, Vector2.new(0.5, 0.5)
		button.ZIndex, button.Visible, button.Parent = 4, false, frame
		button.Activated:Connect(tapped)
		got = { button = button }
		marks[name] = got
		return got
	end
	local function round(parent, size, colour, edge, edgeColour)
		local disc = Instance.new("Frame")
		disc.AnchorPoint, disc.Position, disc.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(size, size)
		disc.BackgroundColor3, disc.BorderSizePixel = colour, 0
		Instance.new("UICorner", disc).CornerRadius = UDim.new(0.5, 0)
		if edge then
			local line = Instance.new("UIStroke")
			line.Thickness, line.Color, line.Parent = edge, edgeColour or PaperUI.INK, disc
		end
		disc.Parent = parent
		return disc
	end
	-- look: "dot", "empty", "left", "right", "fire", "two"
	local function draw(it, look, chosen, px)
		local key = look .. tostring(chosen) .. px
		if it.look == key then return end
		it.look = key
		it.button:ClearAllChildren()
		local size = math.round(look == "dot" and px * (isPhone() and 0.32 or 0.42) or px)
		it.button.Size = UDim2.fromOffset(math.max(size, TAP_MIN * 0.8), math.max(size, TAP_MIN * 0.8))
		if look == "dot" then round(it.button, size, Color3.fromRGB(255, 246, 224), math.max(2, size * 0.12)); return end
		if look == "empty" then
			local tint = chosen and YELLOW or Color3.fromRGB(255, 246, 224)
			local back = round(it.button, size, PaperUI.INK)
			back.BackgroundTransparency = 0.45
			for i = 0, 9 do -- the dashes
				local turn = math.rad(i * 36)
				local dash = Instance.new("Frame")
				dash.AnchorPoint, dash.BorderSizePixel, dash.BackgroundColor3 = Vector2.new(0.5, 0.5), 0, tint
				dash.Position, dash.Size = UDim2.fromScale(0.5 + math.sin(turn) * 0.5, 0.5 - math.cos(turn) * 0.5), UDim2.fromOffset(size * 0.19, math.max(3, size * 0.085))
				dash.Rotation = i * 36
				Instance.new("UICorner", dash).CornerRadius = UDim.new(0.5, 0)
				dash.Parent = back
			end
			for _, turn in { 0, 90 } do
				local bar = Instance.new("Frame")
				bar.AnchorPoint, bar.Position, bar.BorderSizePixel, bar.BackgroundColor3 = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), 0, tint
				bar.Size, bar.Rotation = UDim2.fromOffset(size * 0.46, math.max(3, size * 0.1)), turn
				Instance.new("UICorner", bar).CornerRadius = UDim.new(0.5, 0)
				bar.Parent = back
			end
			return
		end
		local tag = round(it.button, size, Color3.fromRGB(250, 238, 214), math.max(2, size * (chosen and 0.12 or 0.05)), chosen and YELLOW or PaperUI.INK)
		if look == "left" or look == "right" then
			PaperUI.mouse(tag, look == "left" and "L" or "R", size * 0.72)
		else
			local word = Instance.new("TextLabel")
			word.BackgroundTransparency, word.Size, word.Position = 1, UDim2.fromScale(0.84, 0.5), UDim2.fromScale(0.08, 0.25)
			word.FontFace, word.TextScaled, word.TextColor3, word.Text, word.Parent = PaperUI.font, true, PaperUI.INK, look == "fire" and "FIRE" or "2", tag
		end
	end
	local function showMarks()
		for _, it in marks do it.at = nil end
		if not (hero and hero.model and hero.loadout) then return end
		local loadout, model = hero.loadout, hero.model
		local body = catalog:get(loadout.body)
		local px = math.max(camera.ViewportSize.Y * (isPhone() and 0.1 or 0.056), isPhone() and 38 or 34)
		local root = model.PrimaryPart
		if parts.board.tab == "weapons" then
			local fit = Aircraft.wingFit(loadout.body, loadout.wings, body.wing_shift)
			for i = 1, body.mount_count do
				local it = mark("Mount" .. i, function() api.mount(i) end)
				local gun = loadout.weapon_mounts[i]
				it.at = Aircraft.mountOffset(i, body.visual_scale / 2, fit, gun or nil) * model:GetScale()
				it.hang = gun and px or nil -- (a gun's tag hangs beside it on a string: over it, it hid the gun)
				draw(it, gun and parts.marks[gun] or "empty", i == parts.mount, px)
			end
			return -- (no dots for the other kinds here: a click by a wing gun opened Wings, Alan 2026-12-24)
		end
		if parts.board.tab == "trail" or #parts.board.tabs < 8 then return end
		for kind, name in PIECES do
			if kind == parts.board.tab then continue end
			-- the middle of its pieces; the wings' on the wing nearer the viewer
			local lo, hi
			for _, part in model.Appearance:GetChildren() do
				if part:IsA("BasePart") and part.Name:find(name) and not part.Name:find("sticker") then
					local at = root.CFrame:PointToObjectSpace(part.Position)
					if kind ~= "wings" or at.X < 0.1 then lo, hi = lo and lo:Min(at) or at, hi and hi:Max(at) or at end
				end
			end
			if lo then
				local it = mark("Dot" .. kind, function() api.kind(kind) end)
				it.at = (lo + hi) / 2
				if kind == "wings" and math.abs(it.at.X) < 1 then it.at += Vector3.new(-hero.half.X * 0.55, 0, 0) end
				draw(it, "dot", false, px)
			end
		end
	end
	-- The kind that is open wears a yellow crayon line on the plane.
	local function outline()
		local wanted = {}
		if parts and hero and hero.model then
			local name = parts.board.tab == "weapons" and "^Mount" .. parts.mount .. "%f[%D]" or PIECES[parts.board.tab]
			for _, part in name and hero.model.Appearance:GetChildren() or {} do
				if part:IsA("BasePart") and part.Name:find(name) and part.Transparency < 1 and not part.Name:find("sticker") then table.insert(wanted, part) end
			end
		end
		for i = 1, math.max(#wanted, #outlines) do
			if not wanted[i] or i > 8 then if outlines[i] then outlines[i].Enabled = false end; continue end -- (with no Adornee it would outline the whole room, its parent)
			if not outlines[i] then
				local line = Instance.new("Highlight")
				line.FillTransparency, line.OutlineColor, line.DepthMode, line.Parent = 1, YELLOW, Enum.HighlightDepthMode.Occluded, set.folder
				outlines[i] = line
			end
			outlines[i].Adornee, outlines[i].Enabled = wanted[i], true
		end
	end
	local function press(input) return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch end
	local function wire(grab, kind) -- a drag begun here turns the wheel or the plane
		if grab:GetAttribute("Wired") then return end
		grab:SetAttribute("Wired", true)
		grab.InputBegan:Connect(function(input) if press(input) then held = { kind = kind, at = input.Position, input = input } end end)
	end
	local function dropTrail() if trail then trail.effect:destroy(); trail = nil end end

	local placeParts
	local function place()
		if not (set and shown and (data or parts)) then return end
		local glide = from -- (the tap areas are for where the camera is going)
		from = nil
		aim()
		for _, button in plates do button.Visible = false end
		if parts then placeParts() end
		if parts or not data then from = glide; aim(); return end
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
		for kind, grab in grabs do wire(grab, kind) end
		from = glide
		aim()
	end
	function placeParts()
		local clear = cover:FindFirstAncestorWhichIsA("PlayerGui").SafeArea.AbsolutePosition - cover.AbsolutePosition
		frame.Position = UDim2.fromOffset(clear.X, clear.Y)
		local spots = view.spots
		-- The board takes every tap that lands on it; a swipe across it (or the wheel over it) turns its page.
		local function swipes(button)
			if button:GetAttribute("Swipes") then return end
			button:SetAttribute("Swipes", true)
			button.InputBegan:Connect(function(input) if press(input) then swipe = { at = input.Position, input = input, far = 0 } end end)
			button.InputChanged:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseWheel and os.clock() - swiped > 0.25 and parts.board.page.of > 1 then
					swiped = os.clock()
					api.page(input.Position.Z > 0 and -1 or 1)
				end
			end)
		end
		local function tap(name, z, act)
			local button = plate(name, spots[name], function() if not (swipe and swipe.far > 30) and os.clock() - swiped > 0.12 then act() end end)
			button.ZIndex = z
			if name == "Board" or name:find("^Card") then swipes(button) end
		end
		tap("Board", 3, function() end)
		for _, each in { "weapons", "body", "nose", "wings", "tail", "boost", "skin", "trail" } do tap("Tab_" .. each, 5, function() api.kind(each) end) end
		for i = 1, 6 do tap("Card" .. i, 4, function() api.card(i) end) end
		tap("Prev", 5, function() api.page(-1) end)
		tap("Next", 5, function() api.page(1) end)
		for i = 1, 3 do tap("Action" .. i, 5, function() api.act(i) end) end
		tap("Name", 3, function() api.rename() end)
		tap("Pencil", 3, function() api.rename() end)
		for _, name in { "Health", "Speed", "Climb", "Swerve", "Lift", "Weight" } do plate(name .. "Row", spots[name]).Active = false end -- (for the Hangar Tour's light)
		local round, size = set.stand:GetBoundingBox()
		local turner = plate("Turner", { cframe = round, size = size })
		turner.ZIndex = 1
		wire(turner, "wheel")
		local at, big = hover()
		local grab = plate("HoldPlane", { cframe = CFrame.lookAt(at.Position, camera.CFrame.Position), size = Vector2.new(big * 1.05, big * 0.8) })
		grab.ZIndex = 2
		wire(grab, "plane")
		if not grab:GetAttribute("Taps") then -- a tap on the plane (no drag) picks what is nearest under it: a gun's spot, or a kind of part
			grab:SetAttribute("Taps", true)
			local down
			grab.InputBegan:Connect(function(input) if press(input) then down = input.Position end end)
			grab.InputEnded:Connect(function(input)
				if not (press(input) and down and parts and hero and hero.model) then return end
				local moved = (input.Position - down).Magnitude
				down = nil
				if moved > 10 then return end
				local on = Vector2.new(input.Position.X, input.Position.Y) - grab.AbsolutePosition + Vector2.new(grab.Position.X.Offset, grab.Position.Y.Offset)
				local guns = parts.board.tab == "weapons"
				local best, near = nil, guns and math.huge or TAP_MIN * 1.6 -- (with Guns open, wherever you tap the plane the nearest gun spot is meant)
				for name, it in marks do
					if not it.at then continue end
					local where = camera:WorldToViewportPoint(hero.model.PrimaryPart.CFrame * it.at)
					local far = (Vector2.new(where.X, where.Y) - on).Magnitude
					if far < near then best, near = name, far end
				end
				if not best then return end
				if not guns then api.kind(best:sub(4)); return end
				local spot = tonumber(best:match("%d+"))
				if spot ~= parts.mount or near < TAP_MIN * 0.8 then api.mount(spot) end -- (the chosen gun comes off with a second tap: only one right on it)
			end)
		end
	end
	-- A drag begun on the wheel or the plane follows the pointer wherever it goes, off the piece too (Alan 2026-12-19: a
	-- wheel grabbed by its edge stopped the moment the pointer left it).
	UserInputService.InputChanged:Connect(function(input)
		if swipe and (input.UserInputType == Enum.UserInputType.MouseMovement or input == swipe.input) then
			swipe.far = math.max(swipe.far, math.abs(input.Position.X - swipe.at.X))
		end
		if not (held and (input.UserInputType == Enum.UserInputType.MouseMovement or input == held.input)) then return end
		local dx, dy = (input.Position.X - held.at.X) * 0.015, (input.Position.Y - held.at.Y) * 0.015
		held.at = input.Position
		if held.kind == "wheel" then
			wheel += dx; parked = true
			if parts then spun += dx end
		else own.turn += dx; own.tip += dy; letGo = os.clock() end -- (all the way over: no stop)
	end)
	UserInputService.InputEnded:Connect(function(input)
		if swipe and (input == swipe.input or input.UserInputType == Enum.UserInputType.MouseButton1) then
			local dx, turned = input.Position.X - swipe.at.X, swipe.far > 30
			swipe = nil
			if turned then swiped = os.clock() end
			if math.abs(dx) > 50 and shown and parts and parts.board.page.of > 1 then api.page(dx < 0 and 1 or -1) end
		end
		if held and (input == held.input or input.UserInputType == Enum.UserInputType.MouseButton1) then held = nil end
	end)

	local function step(dt)
		if not shown then return end
		if not cover.Visible then hide(); return end
		aim()
		local t = os.clock() - started
		if not (held or parts or parked or staying()) then wheel += dt * SPIN end
		if held and held.kind == "plane" then
			if staying() then letGo = os.clock() end -- (counted from when it is let go)
		elseif not staying() then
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
			local at = set.hover
			if parts then
				local want = POSES[parts.board.tab]
				if posed ~= parts.board.tab then -- another kind: turned to show that one, from however it was left
					if pose then pose = CFrame.Angles(own.tip, 0, 0) * CFrame.Angles(0, own.turn, 0) * CFrame.Angles(0, spun, 0) * pose end
					posed, spun, own.turn, own.tip, letGo = parts.board.tab, 0, 0, 0, -math.huge
				end
				local aimed = (ORIGIN - ORIGIN.Position) * CFrame.Angles(0, math.rad(want[1]), 0) * CFrame.Angles(math.rad(want[2]), 0, math.rad(want[3]))
				pose = (pose or facing):Lerp(aimed, 1 - math.exp(-dt * EASE))
				facing = CFrame.Angles(own.tip, 0, 0) * CFrame.Angles(0, own.turn, 0) * CFrame.Angles(0, spun, 0) * pose
				at = hover()
			end
			-- how far the plane reaches down from its middle, turned as it is
			local down = math.abs(facing.XVector.Y) * half.X + math.abs(facing.YVector.Y) * half.Y + math.abs(facing.ZVector.Y) * half.Z
			local bob = trail and 0 or math.sin(t / BOB_SECONDS * math.pi * 2) * BOB
			local height = (parts and math.max(at.Y, top.Y + 1 + down) or top.Y + GAP + down) + bob
			model:PivotTo(CFrame.new(at.X, height, at.Z) * facing * CFrame.new(-off))
			if parts then
				if hero.model and hero.marked ~= parts then hero.marked = parts; showMarks(); outline() end
				local middle = camera:WorldToViewportPoint(CFrame.new(at.X, height, at.Z).Position)
				for name, it in marks do
					it.button.Visible = it.at ~= nil and hero.model ~= nil and from == nil
					if it.button.Visible then
						local where = camera:WorldToViewportPoint(model.PrimaryPart.CFrame * it.at)
						it.x, it.y = where.X, where.Y
						if it.hang then
							local wing = tonumber(name:match("%d+")) > 2 -- (a wing gun's tag goes up and out, clear of the body gun's)
							local out = Vector2.new((where.X < middle.X and -1 or 1) * it.hang * (wing and 1 or 0.75), it.hang * (wing and -0.6 or 0.95))
							it.x += out.X; it.y += out.Y
							if not it.string then
								it.string = Instance.new("Frame")
								it.string.Name, it.string.AnchorPoint, it.string.BorderSizePixel = "String", Vector2.new(0.5, 0.5), 0
								it.string.BackgroundColor3, it.string.ZIndex, it.string.Parent = Color3.fromRGB(214, 178, 116), 3, frame
							end
							it.string.Position, it.string.Rotation = UDim2.fromOffset(where.X + out.X / 2, where.Y + out.Y / 2), math.deg(math.atan2(out.Y, out.X))
							it.string.Size = UDim2.fromOffset(out.Magnitude, math.max(2, it.hang * 0.07))
						end
						it.button.Position = UDim2.fromOffset(it.x, it.y)
					end
					if it.string then it.string.Visible = it.button.Visible and it.hang ~= nil end
				end
				-- The trail flows from the plane once it is dressed and still; a hand turning the plane takes it away meanwhile.
				-- ponytail: the preview's pieces live in the room, not on the plane, so they can't turn with it.
				local still = hero.model and not held and (staying() or math.abs(own.turn) + math.abs(own.tip) < 0.01) and pose.LookVector:Dot(((ORIGIN - ORIGIN.Position) * CFrame.Angles(0, math.rad(POSES.trail[1]), 0) * CFrame.Angles(math.rad(POSES.trail[2]), 0, math.rad(POSES.trail[3]))).LookVector) > 0.9999
				local id = parts.trail
				if trail and (trail.id ~= id or trail.model ~= model or not still) then dropTrail() end
				if id and still and not trail then
					local effect = TrailPreview.new(set.folder, model, id)
					if effect then trail = { effect = effect, id = id, model = model } end
				end
				if trail then trail.effect:step(dt, camera) end
			end
		end
		if set.step and not parts then set.step(t) end
		if parts and view.step then view.step(t) end
	end

	local self = {}
	-- data: builds = { { name, loadout, locked? } }, shown (which one floats), ring (which one is ringed, or nil),
	-- classes (the Presets board), range, tabs (may the board be switched), skins (what each hung plane wears: a skin
	-- belongs to the plane, Alan 2026-12-19), skin (the floating plane's), draft (the floating plane's parts),
	-- title, rows, note (the easel's page), sign (the words on the mechanic's sign).
	local function enter(customizing)
		if not set then set = Showroom.build(workspace, ORIGIN, cover:FindFirstAncestorWhichIsA("PlayerGui")) end
		if customizing and not view then view = PartsBoard.build(set, ORIGIN, cover:FindFirstAncestorWhichIsA("PlayerGui")) end
		if not shown then
			shown, started, held, parked, letGo = true, os.clock(), nil, false, -math.huge
			borrowed = { type = camera.CameraType, fov = camera.FieldOfView, at = camera.CFrame }
			frame.Visible = true
			Root:SetAttribute("Showroom", true) -- (the winners' scene and the vote cards keep out of it: RoundEnd)
			RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 5, step)
		elseif customizing ~= (parts ~= nil) then
			from = { at = os.clock(), cframe = camera.CFrame, fov = camera.FieldOfView } -- glide to the other page
		end
	end
	local function leaveParts()
		if not parts then return end
		parts, pose, swipe, posed, spun, letGo = nil, nil, nil, nil, 0, -math.huge
		view.open(false)
		dropTrail()
		outline()
		for i, item in items do if item.model then item.model:Destroy() end; items[i] = nil end
		for _, it in marks do
			it.button.Visible = false
			if it.string then it.string.Visible = false end
		end
		for _, plane in hung do if plane.model then plane.model.Parent = set.folder end end
	end
	-- Customize. new = HangarParts.describe's answer (board, hang, draft, skin, trail, mount, marks).
	function self.parts(new)
		enter(true)
		local first = parts == nil
		parts = new
		if staying() then letGo = os.clock() end -- (still at work on it: the turned plane stays longer)
		if first then
			view.open(true)
			for _, plane in hung do if plane.model then plane.model.Parent = nil end end
		end
		view.show(new.board)
		for i = 1, 6 do hangItem(i, new.hang[i], view.holds[i], new.draft) end
		float(new.draft, new.skin)
		place()
	end
	-- Where the turntable's middle and the parts board's left edge are on the screen, from its left (Undo and Fly go between).
	function self.middle()
		local glide = from
		from = nil
		aim()
		local middle, edge = camera:WorldToViewportPoint(set.stand:GetPivot().Position).X, view.spots.Board and rect(view.spots.Board).X or math.huge
		from = glide
		aim()
		return middle + frame.AbsolutePosition.X, edge + frame.AbsolutePosition.X
	end
	function self.perPage(phone) -- how many parts the board holds
		enter(true)
		return view.perPage(phone)
	end
	function self.show(new)
		enter(false)
		leaveParts()
		data = new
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
		leaveParts()
		shown, frame.Visible, held, from = false, false, nil, nil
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
