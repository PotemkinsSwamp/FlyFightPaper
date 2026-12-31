-- Last Plane Flying's dark, on this screen only (picture: .planning/beta-05/24-fri-last-plane.jpg). The room's light
-- goes toward night as the lit circle shrinks; a soft curtain of warm light and a chalk line show where it still is.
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
	Ambient = Color3.fromRGB(58, 64, 108), OutdoorAmbient = Color3.fromRGB(52, 58, 100),
	Brightness = 0.4, ExposureCompensation = -0.45,
}
local WARM = Color3.fromRGB(255, 214, 140)
local CHALK = Color3.fromRGB(255, 244, 214)
local NAVY = Color3.fromRGB(8, 12, 40)
local BEAMS, BEAM_TALL = 24, 600
local STROKES, LOW_STROKES = 96, 40

local base, wrote = {}, {} -- Lighting as found, and as this left it
local folder, gui, beams, strokes, builtLow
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

local function hide()
	restore()
	if folder then folder.Parent = nil end
	if gui then gui.Enabled = false end
end

local function destroy()
	hide()
	if folder then folder:Destroy() end
	if gui then gui:Destroy() end
	folder, gui, beams, strokes = nil, nil, nil, nil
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
	strokes, beams = {}, {}
	for i = 1, if low then LOW_STROKES else STROKES do
		local part = piece(Vector3.new(14, 0.4, 7))
		part.Material, part.Color, part.Transparency = Enum.Material.Neon, CHALK, 1
		strokes[i] = part
	end
	if not low then
		local holder = piece(Vector3.one)
		holder.Name, holder.Transparency, holder.CFrame = "Cone", 1, CFrame.new()
		for i = 1, BEAMS do
			local bottom, top = Instance.new("Attachment"), Instance.new("Attachment")
			bottom.Parent, top.Parent = holder, holder
			local beam = Instance.new("Beam")
			beam.Attachment0, beam.Attachment1, beam.FaceCamera, beam.Segments = bottom, top, true, 1
			beam.Color, beam.LightEmission, beam.LightInfluence = ColorSequence.new(WARM), 1, 0
			beam.Enabled, beam.Parent = false, holder
			beams[i] = { beam = beam, bottom = bottom, top = top }
		end
	end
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
		local hit = Rooms.raycast(Vector3.new(x, BEAM_TALL, z), Vector3.new(0, -BEAM_TALL - 100, 0), sight)
		if hit then at, up = hit.Position + hit.Normal * 0.25, hit.Normal end
		if at.Y < 2 then at = Vector3.new(at.X, 2, at.Z) end -- the street map can't be hit by rays: on top of it
		local tangent = Vector3.new(-math.sin(a), 0, math.cos(a))
		stroke.Size = Vector3.new(long, 0.4, 7)
		stroke.CFrame = CFrame.fromMatrix(at, (tangent - up * tangent:Dot(up)).Unit, up)
		stroke.Transparency = clear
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
	if k > 0 then dim(k) else restore() end

	local lit = k > 0 and circle.radius > 0
	for i, one in beams do
		one.beam.Enabled = lit
		if not lit then continue end
		local a = i / #beams * math.pi * 2
		local x, z = circle.x + math.cos(a) * circle.radius, circle.z + math.sin(a) * circle.radius
		one.bottom.Position, one.top.Position = Vector3.new(x, 0, z), Vector3.new(x, BEAM_TALL, z)
		local wide = math.pi * 2 * circle.radius / #beams * 1.3 -- (they overlap: one soft wall of light)
		one.beam.Width0, one.beam.Width1 = wide, wide
		one.beam.Transparency = NumberSequence.new(1 - 0.1 * math.min(1, k * 4), 1 - 0.04 * math.min(1, k * 4))
	end

	local moves, warned = Rules.NUMBERS.lights_out_at, Rules.NUMBERS.warning_seconds
	if t >= moves - warned and t < moves then -- where the light will end, blinking softly
		draw({ x = view.light.x, z = view.light.z, radius = END }, 0.15 + 0.6 * math.abs(math.sin(t * math.pi)))
	else
		draw(circle, if lit then 0 else 1)
	end

	local mine = DayState.plane(DayState.me)
	local body = mine and mine:FindFirstChild("Root")
	gui.Enabled = body ~= nil and mine:GetAttribute("State") == "FLYING"
		and (circle.radius <= 0 or (body.Position.X - circle.x) ^ 2 + (body.Position.Z - circle.z) ^ 2 > circle.radius ^ 2)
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
	if not view or view.mode ~= "LAST" then stop(); destroy(); return end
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
