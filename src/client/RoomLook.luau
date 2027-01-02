-- The match look (Alan 2026-12-13, "all in ... make it look super good, like a AAA game"): in a match, Roblox's
-- Realistic light with a strong warm sun and cool, darker shade (the room's even fill light is what read flat), haze,
-- glow, soft shadows at the foot of every town building (Roblox has no ambient
-- occlusion), far-only focus blur, a vignette, desk hangars lit inside, the new carpet and cardboard bumps, and shine:
-- glossy toys and a polished floor that reflect a picture of the room.
-- Everywhere else, and with Dev > Room > "Look: today's", the exact look from before all of it: the place's own
-- Lighting numbers, Soft style, the old rug and cardboard bumps. Undo steps: docs/decisions/2026-12-13-backlog-trim-and-graphics.md.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local MaterialService = game:GetService("MaterialService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Options = require(script.Parent.Options)
local CeilingLook = require(script.Parent.CeilingLook)
local Root = ReplicatedStorage:WaitForChild("FlyFightPaper")
local RoomLook = {}

-- The room is lit from above by its ceiling lights (Alan: "the light needs to be coming from above, not mainly the
-- windows"): Roblox lamps reach 120 studs and the ceiling is ~600 up, so the sun stands almost overhead as their light,
-- soft-edged like many panels, with a bright fill so nothing sits in the dark.
-- As bright, warm and colourful as the old look (Alan 2026-12-14: the match look read "like a rainy day ... dreary";
-- he wants the old look's happy light with the new shadows and shine). Matched by measuring the same camera spots in
-- both looks: colour and warmth match, overall about 5% darker; shadows stay a little deeper. Light surfaces must not
-- glare (Alan, same day: "the whites are too bright ... like looking at snow on a sunny day"): less sun and more soft
-- fill, half the sky shine on surfaces, and glow only on truly bright things (the desk hangar's brightest tenth went
-- from 220 to 202 of 255, under the old look's 232).
local MATCH = {
	ClockTime = 12.7, GeographicLatitude = 15, Brightness = 2.1, ExposureCompensation = 0.3,
	Ambient = Color3.new(0.66, 0.62, 0.56), OutdoorAmbient = Color3.new(0.74, 0.7, 0.64),
	EnvironmentDiffuseScale = 0.2, EnvironmentSpecularScale = 0.5, ShadowSoftness = 0.55,
	ColorShift_Top = Color3.new(1, 0.94, 0.86),
}
local EFFECTS = {
	Bloom = { Intensity = 0.3, Size = 36, Threshold = 2 },
	SunRays = { Intensity = 0.12, Spread = 0.6 },
	WarmTint = { Contrast = 0.08, Saturation = 0.2, Brightness = 0, TintColor = Color3.new(1, 0.96, 0.9) },
}
-- How thick the haze is belongs to Options.haze (none on Low graphics); this is its colour. Thin, as in the old look
-- (0.14 greyed the room).
local HAZE_DENSITY = 0.05
local HAZE = { Offset = 0, Haze = 0, Glare = 0, Color = Color3.fromRGB(240, 212, 176), Decay = Color3.fromRGB(240, 212, 176) }
-- Shine (Alan: "reflections are a big thing"). Roblox reflects only the sky, never the room, so in a match the sky is
-- six pictures of this classroom from its middle (tools/art/room_reflection.py; sky painted where they look out the
-- windows). Toy plastic (LEGO studs and bricks, caps, beads) turns smooth and a little shiny; buildings made of glossy
-- things use the carton print with a glossy finish ("FFP Carton Gloss", the metal's flat roughness map); the town's
-- window panes, the classroom floor and the desks reflect the room.
-- Uploaded 2026-12-14 (records: assets/room-reflection/room<face>.json).
local ROOM_SKY = {
	Bk = "rbxassetid://135310552468881", Dn = "rbxassetid://83115980840802", Ft = "rbxassetid://116208428743622",
	Lf = "rbxassetid://76126165608883", Rt = "rbxassetid://94469393222091", Up = "rbxassetid://137552395343454",
}
local TOY_SHINE, PANE_SHINE, FLOOR_SHINE, DESK_SHINE = 0.08, 0.25, 0.2, 0.15
local GLOSSY = {}
for _, building in { "pencil-pillar-tower", "pencil-cup-tower", "pencil-tin-tower", "paint-jar-tower", "glue-tower",
	"stacking-cup-tower", "crayon-box-tower", "tape-roll-tower", "tape-dispenser-depot", "sharpener-tower",
	"stapler-offices", "ring-binder-tower", "juice-carton-tower", "milk-carton-tower" } do GLOSSY[building] = true end
-- ponytail: newRug keeps a piece's own SurfaceAppearance while its twin shows; a strong table (a weak one loses
-- entries: Roblox drops the Lua handle of a part no script holds), so streamed-out pieces leave a few small entries.
local undo, shown, bumps, oldRug, newRug = {}, {}, {}, nil, {}
local focus, edges -- edges: the vignette
local function set(object, property, value)
	table.insert(undo, { object, property, object[property] })
	object[property] = value
end

local function beam(parent, from, to, side, width0, width1, color, transparency)
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	-- A flat beam's width runs along its attachments' Y axis: side = that direction.
	local along = (to - from).Unit
	a0.CFrame, a1.CFrame = CFrame.fromMatrix(from, along, side), CFrame.fromMatrix(to, along, side)
	a0.Parent, a1.Parent = parent, parent
	local b = Instance.new("Beam")
	b.Attachment0, b.Attachment1, b.Width0, b.Width1, b.Segments = a0, a1, width0, width1, 1
	b.Color, b.Transparency, b.LightInfluence = ColorSequence.new(color), transparency, 0
	b.Enabled, b.Parent = false, parent
	table.insert(shown, b)
end

-- Soft dark strips on the ground round each town building, darkest at the wall.
local function footShadows(holder)
	local fade = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.4, 0.8), NumberSequenceKeypoint.new(1, 1) })
	local buildings = {}
	for _, part in workspace.Arena.CityToys:GetChildren() do
		local name = part:IsA("BasePart") and part.Name:match("^(.-)/")
		if name then
			buildings[name] = buildings[name] or {}
			table.insert(buildings[name], part)
		end
	end
	for _, parts in buildings do
		local big = parts[1]
		for _, part in parts do if part.Size.Magnitude > big.Size.Magnitude then big = part end end
		local frame = CFrame.new(big.Position) * CFrame.fromOrientation(0, select(2, big.CFrame:ToOrientation()), 0)
		local lo, hi, ground = Vector3.one * math.huge, -Vector3.one * math.huge, math.huge
		for _, part in parts do
			local cf, s = frame:ToObjectSpace(part.CFrame), part.Size / 2
			local half = (cf.RightVector * s.X):Abs() + (cf.UpVector * s.Y):Abs() + (cf.LookVector * s.Z):Abs()
			local bottom = part.Position.Y - half.Y
			if bottom < 6 then
				lo, hi, ground = lo:Min(cf.Position - half), hi:Max(cf.Position + half), math.min(ground, bottom)
			end
		end
		if ground < math.huge then
			local y = math.max(ground, 0.6) + 0.3 - frame.Position.Y
			local size = hi - lo
			local w = math.clamp(math.min(size.X, size.Z) * 0.12, 8, 24)
			local mid = (lo + hi) / 2
			for _, edge in { { Vector3.xAxis, size.X / 2, size.Z }, { -Vector3.xAxis, size.X / 2, size.Z },
				{ Vector3.zAxis, size.Z / 2, size.X }, { -Vector3.zAxis, size.Z / 2, size.X } } do
				local out, reach, length = edge[1], edge[2], edge[3]
				local from = frame * (Vector3.new(mid.X, y, mid.Z) + out * reach)
				local to = from + frame:VectorToWorldSpace(out) * w
				beam(holder, from, to, frame:VectorToWorldSpace(out:Cross(Vector3.yAxis)), length, length, Color3.new(), fade)
			end
		end
	end
end

local function vignette(player)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "MatchVignette", true, false, -1, false
	-- To the very edge on phones: inside the notch's safe area it left a lighter strip that read as a filter (Alan, 2026-12-14).
	gui.ScreenInsets = Enum.ScreenInsets.None
	for _, edge in { { UDim2.fromScale(1, 0.25), UDim2.new(), 90 }, { UDim2.fromScale(1, 0.25), UDim2.fromScale(0, 0.75), -90 },
		{ UDim2.fromScale(0.2, 1), UDim2.new(), 0 }, { UDim2.fromScale(0.2, 1), UDim2.fromScale(0.8, 0), 180 } } do
		local shade = Instance.new("Frame")
		shade.Size, shade.Position, shade.BackgroundColor3, shade.BorderSizePixel, shade.Active = edge[1], edge[2], Color3.new(), 0, false
		local gradient = Instance.new("UIGradient")
		gradient.Rotation, gradient.Transparency = edge[3], NumberSequence.new(0.72, 1)
		gradient.Parent, shade.Parent = shade, gui
	end
	gui.Parent = player:WaitForChild("PlayerGui")
	edges = gui
end

-- The ceiling's own look is CeilingLook. The ceiling lamps' panels shine. Pools of lamp light along the
-- air ducts, with shadows of the ribs.
local setCeiling -- the ceiling's tiles (CeilingLook)
local function lampPanel(fixture)
	local panel = Instance.new("SurfaceGui")
	panel.Name, panel.Face, panel.LightInfluence, panel.Brightness, panel.Enabled = "LampPanel", Enum.NormalId.Bottom, 0, 2.5, false
	local glow = Instance.new("Frame")
	glow.AnchorPoint, glow.Position, glow.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.86, 0.7)
	glow.BorderSizePixel, glow.BackgroundColor3, glow.Parent = 0, Color3.fromRGB(255, 250, 238), panel
	panel.Parent = fixture
	return panel
end
local function ceilingAndDucts()
	for _, fixture in workspace.Arena.CityToys:GetChildren() do
		if fixture.Name == "ceiling-light" then table.insert(shown, lampPanel(fixture)) end
	end
	local ceiling = {}
	for _, part in workspace.Arena.Ducts:GetChildren() do
		if part.Name == "Ceiling" then
			table.insert(ceiling, part)
		elseif part.Name == "DuctFloor" then
			local alongX = part.Size.X > part.Size.Z
			local length = math.max(part.Size.X, part.Size.Z)
			for along = -length / 2 + 60, length / 2 - 60, 140 do
				local spot = Instance.new("Attachment")
				spot.Name, spot.Position = "DuctLamp", alongX and Vector3.new(along, 45, 0) or Vector3.new(0, 45, along)
				local lamp = Instance.new("SpotLight")
				lamp.Face, lamp.Angle, lamp.Range, lamp.Brightness, lamp.Shadows = Enum.NormalId.Bottom, 130, 60, 10, true
				lamp.Color, lamp.Enabled, lamp.Parent = Color3.fromRGB(255, 236, 205), false, spot
				spot.Parent = part
				table.insert(shown, lamp)
			end
		end
	end
	setCeiling = CeilingLook.build(ceiling)
end

-- The rug's carpet bump lives on each piece's SurfaceAppearance, which a game script may not change: the old one is a
-- stored twin (ReplicatedStorage.RoomLookOld.Rug, one per piece, by name) swapped in. Pieces that stream in later
-- arrive with the new one and are put right on arrival.
local function rugPiece(piece, on)
	local old = piece:FindFirstChild("OldLook")
	if on and old then
		old:Destroy()
		if newRug[piece] then newRug[piece].Parent = piece end
	elseif not on and not old and oldRug and oldRug:FindFirstChild(piece.Name) then
		local current = piece:FindFirstChildOfClass("SurfaceAppearance")
		if current then newRug[piece], current.Parent = current, nil end
		local twin = oldRug[piece.Name]:Clone()
		twin.Name, twin.Parent = "OldLook", piece
	end
end

-- One town piece ("<building>/<piece>"); pieces that stream in during a match come here too.
local function shine(part)
	if part.Name == "desk-hangar" and part:IsA("BasePart") then
		-- Lit inside like the desk outside (Alan: a hard line at the mouth, and lamps glowing out of it, both read
		-- wrong): the hangar casts no shadow, so the light from above reaches its floor.
		set(part, "CastShadow", false)
		return
	end
	if not part:IsA("Part") then return end
	local building, piece = part.Name:match("^(.-)/(.+)$")
	if not piece then return end
	if part.Material == Enum.Material.Plastic and part.MaterialVariant == "" and not piece:find("Eraser") then
		set(part, "Material", Enum.Material.SmoothPlastic)
		set(part, "Reflectance", TOY_SHINE)
	elseif part.MaterialVariant == "FFP Carton" and GLOSSY[building] then
		set(part, "MaterialVariant", "FFP Carton Gloss")
	elseif piece:match("Pane$") or piece:match("Glass$") then
		set(part, "Reflectance", PANE_SHINE)
	end
end

-- The room's own parts: a floor and desk tops with a little shine.
local function polish(part)
	local shiny = if part.Name == "Floor" then FLOOR_SHINE
		elseif part.Name:match("^Desk%a+%d+$") or part.Name:match("^NeutralDesk%d$") then DESK_SHINE else nil
	if shiny then
		set(part, "Material", Enum.Material.SmoothPlastic)
		set(part, "Reflectance", shiny)
	end
end
-- A piece of a small map (server SmallTown) as it arrives: people are in one only while they fly, so it wears the match's look and is
-- never put back.
local function townPiece(part)
	if part.Name == "Ceiling" and part:IsA("BasePart") then CeilingLook.build({ part })(true)
	elseif part.Name == "ceiling-light" then lampPanel(part).Enabled = true
	elseif part:IsA("BasePart") then shine(part); polish(part) end
end

local state, turn = false, 0 -- turn: which switch this is
local function apply(on)
	state = on
	turn += 1
	for i = #undo, 1, -1 do
		local u = undo[i]
		u[1][u[2]] = u[3]
	end
	table.clear(undo)
	for _, thing in shown do thing.Enabled = on end
	edges.Enabled = on and Root:GetAttribute("Quality") ~= "Low" -- (four soft shades over most of the screen)
	setCeiling(on)
	-- Soft is the place's style before this work; a game script may not be allowed to change it, then the Studio
	-- plugin in tools/studio/ does it from this attribute (Dev button, Studio only).
	local style = on and Enum.LightingStyle.Realistic or Enum.LightingStyle.Soft
	if not pcall(function() Lighting.LightingStyle = style end) then Players.LocalPlayer:SetAttribute("LookStyle", style.Name) end
	-- The town's parts draw with the variant called `name`: a rename swaps every one of them at once.
	for name, pair in bumps do
		pair.new.Name, pair.old.Name = if on then name else name .. " New", if on then name .. " Old" else name
	end
	local rug = workspace:FindFirstChild("CityRug")
	if rug then for _, piece in rug:GetChildren() do rugPiece(piece, on) end end
	Lighting:SetAttribute("MatchHaze", on and HAZE_DENSITY or nil)
	Options.haze(Root:GetAttribute("Quality"))
	if not on then return end
	for property, value in MATCH do set(Lighting, property, value) end
	for name, values in EFFECTS do
		local effect = Lighting:FindFirstChild(name)
		if effect then for property, value in values do set(effect, property, value) end end
	end
	local air = Lighting:FindFirstChildOfClass("Atmosphere")
	if air then for property, value in HAZE do set(air, property, value) end end
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if sky then
		for face, id in ROOM_SKY do set(sky, "Skybox" .. face, id) end
		set(sky, "CelestialBodiesShown", false)
	end
	-- (some 18,000 pieces: a slice a frame, so the way into a match has no long frame)
	local mine = turn
	task.spawn(function()
		for i, part in workspace.Arena.CityToys:GetDescendants() do
			if i % 1500 == 0 then
				task.wait()
				if turn ~= mine then return end -- (switched again meanwhile)
			end
			shine(part)
		end
	end)
	for _, part in workspace.Arena:GetChildren() do polish(part) end
end

function RoomLook.start()
	local player = Players.LocalPlayer
	local holder = Instance.new("Part")
	holder.Name, holder.Anchored, holder.CanCollide, holder.CanQuery, holder.CanTouch = "MatchLook", true, false, false, false
	holder.Transparency, holder.Size, holder.CFrame = 1, Vector3.one, CFrame.new()
	holder.Parent = workspace
	ceilingAndDucts()
	footShadows(holder)
	vignette(player)
	focus = Instance.new("DepthOfFieldEffect")
	focus.Name, focus.FarIntensity, focus.NearIntensity, focus.FocusDistance, focus.InFocusRadius = "MatchFocus", 0.25, 0, 200, 450
	focus.Enabled, focus.Parent = false, Lighting
	oldRug = ReplicatedStorage:FindFirstChild("RoomLookOld") and ReplicatedStorage.RoomLookOld:FindFirstChild("Rug")
	-- The two town cardboard materials each have an "<name> Old" twin carrying the bump from before.
	for _, name in { "FFP Cardboard", "FFP Cardboard Smooth" } do
		local new, old = MaterialService:FindFirstChild(name), MaterialService:FindFirstChild(name .. " Old")
		if new and old then bumps[name] = { new = new, old = old } end
	end
	-- The main menu looks into the room too (MenuDesk): from its first time up the room keeps the match's look (the Hangar and back
	-- again would light it anew each time).
	local menu = false
	local function update()
		menu = menu or Root:GetAttribute("MenuView") == true
		apply((menu or player:GetAttribute("InMatch") == true) and not player:GetAttribute("DevTodayLook"))
	end
	Root:GetAttributeChangedSignal("MenuView"):Connect(function() if not menu then update() end end)
	player:GetAttributeChangedSignal("InMatch"):Connect(update)
	Root:GetAttributeChangedSignal("Quality"):Connect(function() edges.Enabled = state and Root:GetAttribute("Quality") ~= "Low" end)
	player:GetAttributeChangedSignal("DevTodayLook"):Connect(update)
	workspace.Arena.CityToys.DescendantAdded:Connect(function(part) if state then shine(part) end end)
	local towns = workspace:WaitForChild("SmallTowns", 10)
	if towns then
		towns.DescendantAdded:Connect(townPiece)
		for _, part in towns:GetDescendants() do townPiece(part) end
	end
	-- The fold cam's and the cutscenes' own focus blur wins while it is on (two at once smeared the fold cam).
	RunService.RenderStepped:Connect(function()
		local other = false
		for _, holder in { Lighting, workspace.CurrentCamera } do
			for _, child in holder:GetChildren() do
				other = other or child ~= focus and child:IsA("DepthOfFieldEffect") and child.Enabled
			end
		end
		focus.Enabled = state and not other and not Root:GetAttribute("LightMode")
	end)
	task.spawn(function()
		local rug = workspace:WaitForChild("CityRug")
		rug.ChildAdded:Connect(function(piece) rugPiece(piece, state) end)
		update()
	end)
	update()
end

return RoomLook
