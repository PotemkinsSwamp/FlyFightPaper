-- Last Plane Flying's dark, on this screen only (picture: .planning/beta-05/24-fri-last-plane.jpg). The room's light
-- goes toward night as the lit circle shrinks; a pillar of warm light and a chalk line show where it still is, and inside
-- it the night is weaker. From inside you see the dark stand round you as a wall of night (Alan 2027-01-01: "you can't see the darkness from
-- inside of the circle"). Before and while the light moves, the chalk line shows where it will stand next.
-- The circle itself is LastPlaneRules.lightAt, the same sum the server takes health by.
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.LastPlaneRules)
local Rooms = require(Root.Shared.Rooms)
local DayState = require(script.Parent.DayState)
local Light = require(script.Parent.LightMode)
local LightsOut = {}

local ROOM = { x = 2800, z = 2200 }
local WIDE = math.sqrt(ROOM.x ^ 2 + ROOM.z ^ 2) / 2 -- the circle's radius while the whole room is lit
local END = Rules.NUMBERS.end_across / 2
-- Full night. Blue, and not black: planes and buildings must still read on a phone.
local NIGHT = {
	Ambient = Color3.fromRGB(74, 82, 140), OutdoorAmbient = Color3.fromRGB(66, 74, 130),
	Brightness = 0.5, ExposureCompensation = -0.35,
}
local TINT = Color3.fromRGB(165, 180, 240)
local INSIDE = 0.45 -- how much of the night is left where the light still is
local WARM = Color3.fromRGB(255, 160, 65)
local CHALK = Color3.fromRGB(255, 244, 214)
local NAVY = Color3.fromRGB(8, 12, 40)
local TALL, WIDEST = 600, 2048 -- the pillar; no part may be wider than that
local STROKES, LOW_STROKES = 96, 40
-- The wall of night: rings of flat tall pieces, this many studs outside the line; together nearly black.
local WALLS, LOW_WALLS, PANES, THICK = { 0, 90, 200 }, { 0 }, 40, 2
local SEE, LOW_SEE, OUT_SEE = 0.5, 0.25, 0.9 -- how see-through: from inside, the one ring of a slow phone, and from out in the dark (the light must draw you back)

local base, wrote = {}, {} -- Lighting as found, and as this left it
local folder, gui, pillar, tint, strokes, builtLow, panes, standing
local night = 0
local connection
local sight = RaycastParams.new()
sight.FilterType = Enum.RaycastFilterType.Exclude

-- Lighting exactly as found. A value somebody else has written since (RoomLook between match and desk) is theirs: left.
local function restore()
	for property, value in base do
		if Lighting[property] == wrote[property] then Lighting[property] = value end
	end
	table.clear(base); table.clear(wrote)
end

local function dim(k)
	for property, night in NIGHT do
		local now = Lighting[property]
		if base[property] == nil or now ~= wrote[property] then base[property] = now end
		local from = base[property]
		Lighting[property] = if type(from) == "number" then from + (night - from) * k else from:Lerp(night, k)
		wrote[property] = Lighting[property] -- (read back: the engine rounds)
	end
end

LightsOut.dim, LightsOut.restore, LightsOut.TINT = dim, restore, TINT -- (BlimpWins: the same night)

local function hide()
	restore()
	night = 0
	if folder then folder.Parent = nil end
	if tint then tint.Enabled = false end
	if gui then gui.Enabled = false end
end

local function destroy()
	hide()
	if folder then folder:Destroy() end
	if gui then gui:Destroy() end
	if tint then tint:Destroy() end
	folder, gui, pillar, tint, strokes, panes, standing = nil, nil, nil, nil, nil, nil, nil
end

local function build(low)
	builtLow = low
	folder = Instance.new("Folder")
	folder.Name = "LightsOut"
	local function piece(size)
		local part = Instance.new("Part")
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
		part.Size, part.Parent = size, folder
		return part
	end
	strokes = {}
	for i = 1, if low then LOW_STROKES else STROKES do
		local part = piece(Vector3.new(14, 0.4, 7))
		part.Material, part.Color, part.Transparency = Enum.Material.Neon, CHALK, 1
		strokes[i] = part
	end
	panes = {}
	for _, out in if low then LOW_WALLS else WALLS do
		for i = 1, PANES do
			local part = piece(Vector3.new(1, TALL + 20, THICK))
			part.Name, part.Material, part.Color, part.Transparency = "Night", Enum.Material.Neon, NAVY, 1
			table.insert(panes, { part = part, out = out, a = i / PANES * math.pi * 2 })
		end
	end
	pillar = piece(Vector3.new(TALL, 1, 1))
	pillar.Name, pillar.Shape, pillar.Material, pillar.Color = "Pillar", Enum.PartType.Cylinder, Enum.Material.Neon, WARM
	tint = Instance.new("ColorCorrectionEffect")
	tint.Name, tint.Parent = "LightsOutTint", Lighting
	-- Dark blue round the edges of the screen while you are out in the dark; the middle stays clear.
	gui = Instance.new("ScreenGui")
	gui.Name, gui.DisplayOrder, gui.ResetOnSpawn, gui.ScreenInsets, gui.Enabled = "LightsOutEdges", -10, false, Enum.ScreenInsets.None, false
	for _, edge in { { 0, 0, 1, 0.2, 90 }, { 0, 0.8, 1, 0.2, -90 }, { 0, 0, 0.16, 1, 0 }, { 0.84, 0, 0.16, 1, 180 } } do
		local frame = Instance.new("Frame")
		frame.Position, frame.Size = UDim2.fromScale(edge[1], edge[2]), UDim2.fromScale(edge[3], edge[4])
		frame.BackgroundColor3, frame.BorderSizePixel = NAVY, 0
		local fade = Instance.new("UIGradient")
		fade.Rotation, fade.Transparency = edge[5], NumberSequence.new(0.1, 1)
		fade.Parent = frame
		frame.Parent = gui
	end
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- The chalk line round `circle` on whatever is under it (ControlZone's way, fewer strokes). Off outside the walls.
local function draw(circle, clear)
	sight.FilterDescendantsInstances = { folder, workspace:FindFirstChild("Planes") }
	local count = #strokes
	local long = math.pi * 2 * circle.radius / count * 0.65
	for i, stroke in strokes do
		local a = i / count * math.pi * 2
		local x, z = circle.x + math.cos(a) * circle.radius, circle.z + math.sin(a) * circle.radius
		if clear >= 1 or math.abs(x) > ROOM.x / 2 or math.abs(z) > ROOM.z / 2 then
			stroke.Transparency = 1
			continue
		end
		local at, up = Vector3.new(x, 2, z), Vector3.yAxis
		local hit = Rooms.raycast(Vector3.new(x, TALL, z), Vector3.new(0, -TALL - 100, 0), sight)
		if hit then at, up = hit.Position + hit.Normal * 0.25, hit.Normal end
		if at.Y < 2 then at = Vector3.new(at.X, 2, at.Z) end -- the street map can't be hit by rays: on top of it
		local tangent = Vector3.new(-math.sin(a), 0, math.cos(a))
		stroke.Size = Vector3.new(long, 0.4, 7)
		stroke.CFrame = CFrame.fromMatrix(at, (tangent - up * tangent:Dot(up)).Unit, up)
		stroke.Transparency = clear
	end
end

-- The night round the lit circle (only when it moved).
local function wall(circle, out)
	local key = math.floor(circle.radius * 2) * (out and -1 or 1)
	if standing == key then return end
	standing = key
	for _, pane in panes do
		local r = circle.radius + pane.out
		local x, z = circle.x + math.cos(pane.a) * r, circle.z + math.sin(pane.a) * r
		local wide = 2 * r * math.tan(math.pi / PANES)
		-- (outside the room's walls nobody sees it; a wide piece may still reach in)
		if circle.radius <= 0 or circle.radius >= WIDE - 1 or math.abs(x) > ROOM.x / 2 + wide / 2 or math.abs(z) > ROOM.z / 2 + wide / 2 then
			pane.part.Transparency = 1
			continue
		end
		pane.part.Size = Vector3.new(wide, TALL + 20, THICK)
		pane.part.CFrame = CFrame.lookAt(Vector3.new(x, TALL / 2 + 8, z), Vector3.new(circle.x, TALL / 2 + 8, circle.z))
		pane.part.Transparency = out and OUT_SEE or builtLow and LOW_SEE or SEE
	end
end

local function step()
	local view = DayState.view
	if not Players.LocalPlayer:GetAttribute("InMatch") then hide(); return end
	local low = Light.on()
	if folder and low ~= builtLow then destroy() end
	if not folder then build(low) end
	local t = workspace:GetServerTimeNow() - view.startedAt
	local circle = Rules.lightAt(t, view.light, ROOM)
	local k = math.clamp((WIDE - circle.radius) / (WIDE - END), 0, 1)
	folder.Parent = workspace
	local mine = DayState.plane(DayState.me)
	local body = mine and mine:GetAttribute("State") == "FLYING" and mine:FindFirstChild("Root") or nil
	local out = body ~= nil and (body.Position.X - circle.x) ^ 2 + (body.Position.Z - circle.z) ^ 2 > circle.radius ^ 2
	-- (dark early on: the circle starts wider than the room; eased, so flying into the light is a moment, not a jump)
	local want = k ^ 0.6 * (if body and not out then INSIDE else 1)
	night = if k > 0 then night + (want - night) * 0.15 else 0
	if k > 0 then dim(night) else restore() end
	tint.Enabled, tint.TintColor = k > 0, Color3.new(1, 1, 1):Lerp(TINT, night)

	local lit = k > 0 and circle.radius > 0
	local across = circle.radius * 2
	pillar.Transparency = if lit and across <= WIDEST then 1 - 0.18 * math.min(1, (WIDEST - across) / 400) else 1
	if pillar.Transparency < 1 then
		pillar.Size = Vector3.new(TALL, across, across)
		pillar.CFrame = CFrame.new(circle.x, TALL / 2 + 2, circle.z) * CFrame.Angles(0, 0, math.pi / 2)
	end

	wall(circle, out)
	local coming = Rules.comingAt(t, view.light, ROOM)
	if coming then -- where it will stand, blinking softly
		draw(coming, 0.05 + 0.5 * math.abs(math.sin(t * math.pi)))
	else
		draw(circle, if lit then 0 else 1)
	end

	gui.Enabled = out
end

local function stop()
	if connection then connection:Disconnect(); connection = nil end
end

-- An error halfway must never leave the room dark.
local function safely()
	local ok, failed = pcall(step)
	if not ok then
		warn("LightsOut: " .. tostring(failed))
		stop()
		pcall(destroy)
		restore()
	end
end

local function heard()
	local view = DayState.view
	if not view or view.mode ~= "LAST" then stop(); if folder then destroy() end; return end -- (never built: whoever else dims, BlimpWins, is left alone)
	if view.phase ~= "FIGHT" or view.over then stop(); hide(); return end
	if connection then return end
	local clock = 0
	connection = RunService.Heartbeat:Connect(function(dt)
		clock += dt
		if clock < (if Light.on() then 0.2 else 0.1) then return end
		clock = 0
		safely()
	end)
	safely()
end

function LightsOut.start()
	DayState.changed.Event:Connect(heard)
	heard()
end

return LightsOut
