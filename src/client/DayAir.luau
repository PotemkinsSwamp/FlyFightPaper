-- What hangs and trails in the air in Paper Grab and Homework Turn-In (docs/systems/day-modes.md; pictures .planning/beta-05/20 and
-- 22): the fallen planes' balls and the strings of them, the homework as a sheet or a flag, the two desks' lights. Only a look: the server
-- decides who caught what (DayView). Nothing on any other day.
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Aircraft = require(Root.Shared.Aircraft)
local Rooms = require(Root.Shared.Rooms)
local Assets = require(Root.Shared.UIAssets)
local DayState = require(script.Parent.DayState)
local Guide = require(script.Parent.Guide)
local Fort = require(script.Parent.HomeworkFort)
local Light = require(script.Parent.LightMode)
local PaperUI = require(script.Parent.PaperUI)

local DayAir = {}

local WHITE, PAPER = Color3.fromRGB(252, 252, 255), Color3.fromRGB(246, 243, 230)
local RED, BLUE, GOLD = Color3.fromRGB(215, 40, 40), Color3.fromRGB(40, 80, 210), Color3.fromRGB(255, 205, 40)
local COLOUR = { red = RED, blue = BLUE }
local BALL, SMALL = 9 * 0.62, 3 * 0.62 -- cube sizes; the turned corners make them about 9 and 3 studs (PlaneDeaths' ball)
local RING_FAR, STRING_FAR = 700, 500
local MOST, SPACE, TAIL = 5, 7, Vector3.new(0, 0, 5) -- balls on a string, studs between them, the plane's rear from its Root
local LONG, TALL, PPS = 26, 16, 20 -- the sheet in studs, and its pixels a stud
local CORD = 12 -- the flag's two strings
local V, U = Vector2.new, UDim2.fromScale
-- The real models (assets/models/day-modes: ball, slice1..6 of the homework); plain shapes stand in while they are not in the place.
local models = Root:WaitForChild("Assets"):FindFirstChild("DayParts")
local WHOLE = 1 / 0.62 -- the model is as wide as the ball itself, a cube is not
local ALONG = CFrame.Angles(0, -math.pi / 2, 0) -- the sheet's model lies along X with its front at -X (FBX comes in turned round)

local folder, mode, loop, last
local balls, strings, moving, places = {}, {}, {}, {}
local flag, desks -- HOMEWORK

local function move(part, cf) table.insert(moving, part); table.insert(places, cf) end

local function make(class, parent, props)
	local made = Instance.new(class)
	for key, value in props do made[key] = value end
	made.Parent = parent
	return made
end
local function piece(parent, size, colour, props)
	local part = make("Part", nil, { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
		Massless = true, Material = Enum.Material.SmoothPlastic, Size = size, Color = colour })
	for key, value in props or {} do part[key] = value end
	part.Parent = parent
	return part
end
local function words(parent, text, colour, props)
	local label = make("TextLabel", parent, { BackgroundTransparency = 1, Text = text, FontFace = PaperUI.font, TextColor3 = colour, TextScaled = true })
	for key, value in props do label[key] = value end
	return label
end
local function billboard(adornee, size, far)
	return make("BillboardGui", folder, { Adornee = adornee, Size = size, AlwaysOnTop = true, LightInfluence = 0, MaxDistance = far or math.huge })
end
local function ring(parent, colour, share)
	return make("ImageLabel", parent, { BackgroundTransparency = 1, Image = Assets.hud.ring, ImageColor3 = colour,
		AnchorPoint = V(0.5, 0.5), Position = U(0.5, 0.5), Size = U(share, share) })
end

-- The fallen plane's paper colours then white, as PlaneDeaths crumples it.
local function palette(model, team)
	local colours, seen = {}, { [WHITE:ToHex()] = true }
	local look = model and model:FindFirstChild("Appearance")
	for _, part in look and Aircraft.pieces(look) or {} do
		local key = part:IsA("BasePart") and part:GetAttribute("Region") == "paper" and part.Color:ToHex()
		if key and not seen[key] then seen[key] = true; table.insert(colours, part.Color) end
	end
	if #colours == 0 then colours[1] = COLOUR[team] or PAPER end
	table.insert(colours, WHITE)
	return colours
end

local function copy(name, parent, colour)
	local part = models:FindFirstChild(name):Clone()
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow, part.Massless = true, false, false, false, false, true
	if colour then part.Color = colour end -- (the creases are the model's own corner colours, on top of this)
	part.Parent = parent
	return part
end
-- A crumpled ball: its model, or a few cubes turned every which way.
local function cubes(parent, count, size, colours, clear)
	local out = {}
	if models then
		local part = copy("ball", parent, colours[1])
		part.Size, part.Transparency = Vector3.one * size * WHOLE, clear
		return { { part = part, scale = WHOLE, turn = CFrame.Angles(math.random() * 6.3, math.random() * 6.3, math.random() * 6.3) } }
	end
	for i = 1, count do
		local colour = i % 3 == 0 and WHITE or colours[i % math.max(1, #colours - 1) + 1]
		out[i] = { part = piece(parent, Vector3.one * size, colour, { Transparency = clear }),
			turn = CFrame.Angles(math.random() * 6.3, math.random() * 6.3, math.random() * 6.3) }
	end
	return out
end

-- Towed like a kite's tail: each point keeps its distance from the one before and eases round to straight behind.
local function tow(points, count, lead, back, space, ease)
	for i = 1, count do
		local prev = i == 1 and lead or points[i - 1]
		local way = points[i] and points[i] - prev or back
		way = (way.Magnitude > 1e-3 and way.Unit or back):Lerp(back, ease)
		points[i] = prev + (way.Magnitude > 1e-3 and way.Unit or back) * space
	end
end
local function thread(part, a, b)
	local long = (a - b).Magnitude
	if math.abs(part.Size.Z - long) > 0.2 then part.Size = Vector3.new(part.Size.X, part.Size.Y, long) end
	move(part, CFrame.lookAt((a + b) / 2, a))
end

-- Balls on a string: each keeps its own way, so they swing wide in a turn and run up when the plane brakes; the air slows them, they hang a
-- little, and the string never gets longer than `space` nor shorter than half of it.
local AIR, HANG = 0.75, 9 -- share of its speed a ball loses in a second, and its pull down (studs/s2)
local function swing(points, speeds, count, lead, back, space, dt)
	if dt <= 0 then return end
	dt = math.min(dt, 1 / 20)
	for i = 1, count do
		local prev = i == 1 and lead or points[i - 1]
		local was = points[i] or prev + back * space * 0.2 -- (they string out as they come)
		local speed = (speeds[i] or Vector3.zero) * math.exp(-AIR * dt) - Vector3.yAxis * HANG * dt
		local way = was + speed * dt - prev
		local far = way.Magnitude
		local at = prev + (far > 1e-3 and way / far or back) * math.clamp(far, points[i] and space * 0.5 or 0, space)
		points[i], speeds[i] = at, (at - was) / dt
	end
	for i = count + 1, #points do points[i], speeds[i] = nil, nil end
end
DayAir.swing = swing

-- GRAB ---------------------------------------------------------------------------------------------------------------

local function newBall(info, view)
	local enemy = info.team ~= view.teams[DayState.me]
	local ball = { born = os.clock(), ends = info.endsAt, at = Vector3.new(info.x, info.y, info.z) }
	ball.cubes = cubes(folder, Light.on() and 4 or 7, 0.05, palette(DayState.plane(info.fell), info.team), 0.25)
	for _, cube in ball.cubes do cube.part.CFrame = CFrame.new(ball.at) * cube.turn end
	-- Ring and sign, never colour alone: an arrow down on an enemy's, a plus on your team's.
	local gui = billboard(ball.cubes[1].part, UDim2.new(15, 16, 15, 16), RING_FAR)
	local colour = enemy and RED or BLUE
	ring(gui, colour, 0.72)
	words(gui, enemy and "▼" or "+", enemy and RED or WHITE, { AnchorPoint = V(0.5, 0.5),
		Position = U(0.5, enemy and 0.08 or 0.5), Size = enemy and U(0.24, 0.18) or U(0.5, 0.5), TextStrokeTransparency = 0 })
	ball.gui = gui
	return ball
end

local function dropBall(ball)
	for _, cube in ball.cubes do cube.part:Destroy() end
	ball.gui:Destroy()
end

local function nearest(at)
	local best, far = nil, math.huge
	for _, model in workspace.Planes:GetChildren() do
		local body = model:GetAttribute("State") == "FLYING" and model:FindFirstChild("Root")
		if body and (body.Position - at).Magnitude < far then best, far = body, (body.Position - at).Magnitude end
	end
	return best
end

local function grabbed(view, before)
	if not before then return false end
	for id, n in view.strings do
		if n > (before.strings[id] or 0) then return true end
	end
	for id, n in view.points do
		if n ~= (before.points[id] or 0) then return true end
	end
	return false
end

local function hearGrab(view, before)
	local here = {}
	for _, info in view.balls do
		here[info.id] = true
		balls[info.id] = balls[info.id] or newBall(info, view)
	end
	local taken = grabbed(view, before)
	for id, ball in balls do
		if not here[id] and not ball.gone then
			ball.gone, ball.gui.Enabled = os.clock(), false
			-- (one that ran out of time fell, whatever else happened in the same moment)
			ball.to = taken and DayState.left(ball.ends) > 0.3 and nearest(ball.at) or nil
		end
	end
end

local function stepBalls(now, half)
	local server = workspace:GetServerTimeNow()
	for id, ball in balls do
		local at, size, clear = ball.at, BALL * math.min(1, 0.1 + (now - ball.born) / 0.25), 0
		if ball.gone then
			local age = now - ball.gone
			if ball.to then
				local t = age / 0.2
				at, size = at:Lerp(ball.to.Position, math.min(1, t)), BALL * (1 - t)
			else
				at -= Vector3.yAxis * (75 * age * age) -- PlaneDeaths' ball gravity
				clear = age / 0.8
			end
			if size <= 0 or clear >= 1 then dropBall(ball); balls[id] = nil; continue end
		else
			local left = ball.ends - server
			local on = left > 3 or math.floor(left * 4) % 2 == 0
			if ball.gui.Enabled ~= on then ball.gui.Enabled = on end
			clear = on and 0 or 0.7
			if half then continue end
		end
		local turn = CFrame.new(at) * CFrame.Angles(now * 0.35, now * 0.9, 0)
		for _, cube in ball.cubes do
			local wide = math.max(0.05, size * (cube.scale or 1))
			if math.abs(cube.part.Size.X - wide) > 1e-3 then cube.part.Size = Vector3.one * wide end
			cube.part.LocalTransparencyModifier = clear
			move(cube.part, turn * cube.turn)
		end
	end
end

local function newString(id, view)
	local s = { folder = make("Folder", nil, { Name = id }), balls = {}, lines = {}, points = {}, speeds = {}, shown = MOST }
	local carried = view.teams[id] == "red" and BLUE or RED -- the balls on a string are the other team's
	for i = 1, MOST do
		s.lines[i] = piece(s.folder, Vector3.new(0.18, 0.18, SPACE), WHITE)
		s.balls[i] = cubes(s.folder, Light.on() and 1 or 3, SMALL, { carried, WHITE }, 0)
	end
	return s
end

local function stepStrings(dt)
	local view, low, eye = DayState.view, Light.on(), workspace.CurrentCamera.CFrame.Position
	for id in view.teams do
		local model = DayState.plane(id)
		local n = model and model:GetAttribute("Strung")
		local body = n and model:FindFirstChild("Root")
		local state = body and model:GetAttribute("State")
		-- (not before the plane has left the hand: they flew off ahead of the throw, Alan 2027-01-01)
		local show = body and (state == "FLYING" or state == "LANDING") and (not low or (body.Position - eye).Magnitude < STRING_FAR)
		local s = strings[id]
		if not show then
			if s and s.folder.Parent then s.folder.Parent = nil; table.clear(s.points); table.clear(s.speeds) end
			continue
		end
		if not s then s = newString(id, view); strings[id] = s end
		if s.model ~= model then s.model = model; table.clear(s.points); table.clear(s.speeds) end -- (a new life)
		n = math.min(n, MOST)
		if s.shown ~= n then
			s.shown = n
			for i = 1, MOST do
				local parent = i <= n and s.folder or nil
				s.lines[i].Parent = parent
				for _, cube in s.balls[i] do cube.part.Parent = parent end
			end
		end
		s.folder.Parent = folder
		local lead, back = body.CFrame * TAIL, -body.CFrame.LookVector
		swing(s.points, s.speeds, n, lead, back, SPACE, dt)
		for i = 1, n do
			thread(s.lines[i], i == 1 and lead or s.points[i - 1], s.points[i])
			local at = CFrame.new(s.points[i])
			for _, cube in s.balls[i] do move(cube.part, at * cube.turn) end
		end
	end
end

-- HOMEWORK -----------------------------------------------------------------------------------------------------------

-- One side of one slice: its strip of the ruled page, `from` pixels along it.
local function page(slice, face, from, width)
	local gui = make("SurfaceGui", slice, { Face = face, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = PPS,
		LightInfluence = 0.4, ClipsDescendants = true })
	for y = 60, TALL * PPS - 20, 48 do
		make("Frame", gui, { BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(160, 195, 232), Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 3) })
	end
	local function write(text, colour, x, y, w, h)
		if x + w <= from or x >= from + width then return end
		return words(gui, text, colour, { Position = UDim2.fromOffset(x - from, y), Size = UDim2.fromOffset(w, h) })
	end
	write("A+", RED, 24, 50, 170, 190)
	make("Frame", gui, { BorderSizePixel = 0, BackgroundColor3 = RED, Position = UDim2.fromOffset(30 - from, 232), Size = UDim2.fromOffset(150, 10), Rotation = -4 })
	write("5+3=8", PaperUI.INK, 220, 80, 130, 62)
	write("2+6=8", PaperUI.INK, 220, 180, 130, 62)
	write("7+4=11", PaperUI.INK, 370, 80, 130, 62)
	write("9+1=10", PaperUI.INK, 370, 180, 130, 62)
end

local function newFlag()
	local n = Light.on() and not models and 3 or 6
	local f = { n = n, long = LONG / n, slices = {}, points = {}, cords = {} }
	local width = LONG * PPS / n
	for i = 1, n do
		-- Slice 1 is the one nearest the plane (-Z); each face reads the right way round.
		local slice = models and copy("slice" .. i, folder) or piece(folder, Vector3.new(0.15, TALL, f.long), PAPER)
		if not models then
			page(slice, Enum.NormalId.Right, (n - i) * width, width)
			page(slice, Enum.NormalId.Left, (i - 1) * width, width)
		end
		slice.Size *= if models then Vector3.new(1.06, 1, 1) else Vector3.new(1, 1, 1.06) -- (each a little under the next: no slits as it bends)
		f.slices[i] = slice
	end
	for i = 1, 2 do f.cords[i] = piece(folder, Vector3.new(0.18, 0.18, CORD), WHITE) end
	local mark = billboard(f.slices[math.ceil(n / 2)], UDim2.fromOffset(54, 54))
	mark.StudsOffsetWorldSpace = Vector3.new(0, TALL, 0)
	ring(mark, GOLD, 1)
	words(mark, "A+", GOLD, { AnchorPoint = V(0.5, 0.5), Position = U(0.5, 0.5), Size = U(0.66, 0.6), TextStrokeTransparency = 0 })
	f.mark = mark
	f.outline = make("Highlight", folder, { FillTransparency = 1, OutlineColor = GOLD, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Enabled = false })
	return f
end

local function showFlag(sheet, cords)
	for _, slice in flag.slices do
		slice.LocalTransparencyModifier = sheet and 0 or 1
		for _, gui in slice:GetChildren() do if gui:IsA("SurfaceGui") then gui.Enabled = sheet end end
	end
	for _, cord in flag.cords do cord.LocalTransparencyModifier = cords and 0 or 1 end
end

local function stepFlag(dt, now, half)
	local view = DayState.view
	local carried = view.state == "CARRIED"
	local model = carried and DayState.plane(view.carrier) or nil
	local body = model and model:GetAttribute("State") ~= "DESTROYED" and model:FindFirstChild("Root")
	if flag.outline.Adornee ~= (body and model or nil) then flag.outline.Adornee, flag.outline.Enabled = body and model or nil, not not body end
	local at = not carried and view.at and (DayState.left(view.backAt) or 0) == 0 and Vector3.new(view.at[1], view.at[2], view.at[3])
	local sheet, cords = body and true or at and true or false, body and true or false
	if flag.sheet ~= sheet or flag.cordsOn ~= cords then flag.sheet, flag.cordsOn = sheet, cords; showFlag(sheet, cords) end
	flag.mark.Enabled = at and true or false
	if not body then
		flag.model = nil
		if at and not half then
			local hung = CFrame.new(at) * CFrame.Angles(0, now * 0.4, 0)
			for i, slice in flag.slices do move(slice, hung * CFrame.new(0, 0, (i - (flag.n + 1) / 2) * flag.long) * (models and ALONG or CFrame.identity)) end
		end
		return
	end
	if flag.model ~= model then flag.model, flag.since = model, now; table.clear(flag.points) end
	local grow = math.clamp((now - flag.since) / 0.5, 0.05, 1) -- it strings out
	local tail, frame = body.CFrame * TAIL, body.CFrame
	local back, ease = -frame.LookVector, 1 - math.exp(-2 * dt)
	-- points[1] is where the two strings meet the paper, then one point after each slice.
	tow(flag.points, 1, tail, back, CORD * grow, ease)
	local head = flag.points[1]
	local joint = head
	for i, slice in flag.slices do
		local prev = flag.points[i]
		local way = flag.points[i + 1] and flag.points[i + 1] - prev or back
		way = (way.Magnitude > 1e-3 and way.Unit or back):Lerp(back, ease)
		flag.points[i + 1] = prev + (way.Magnitude > 1e-3 and way.Unit or back) * flag.long * grow
		-- the wave travels back along it, bigger towards the free end; level, or the slices would open like a fan
		local nextJoint = flag.points[i + 1] + frame.RightVector * Vector3.new(1, 0, 1) * (math.sin(now * 7 - i * 6.6 / flag.n) * 1.6 * i / flag.n)
		move(slice, CFrame.lookAt((joint + nextJoint) / 2, joint) * (models and ALONG or CFrame.identity))
		joint = nextJoint
	end
	for i, cord in flag.cords do thread(cord, tail, head + Vector3.yAxis * ((i == 1 and 0.45 or -0.45) * TALL)) end
end

local function newDesk(colour)
	local d = { beam = piece(folder, Vector3.new(500, 14, 14), COLOUR[colour], { Shape = Enum.PartType.Cylinder, Material = Enum.Material.Neon }),
		top = piece(folder, Vector3.new(60, 0.2, 60), COLOUR[colour], { Transparency = 1 }) }
	local face = make("SurfaceGui", d.top, { Face = Enum.NormalId.Top, LightInfluence = 0 })
	ring(face, COLOUR[colour], 1)
	return d
end

local function hearHomework(view)
	local mine = view.teams and view.teams[DayState.me] or DayState.plane(DayState.me) and
		(DayState.plane(DayState.me):GetAttribute("Team") == "team:2" and "blue" or "red")
	for colour, d in desks do
		local at = view.desks[colour]
		at = Vector3.new(at[1], at[2], at[3])
		if not d.placed then
			-- The server names a spot 40 studs over the desk: find its top under it (again next time if not loaded yet).
			local params = RaycastParams.new()
			params.FilterType, params.RespectCanCollide, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, true, Rooms.solid()
			local hit = Rooms.raycast(at, Vector3.new(0, -100, 0), params)
			d.placed = hit ~= nil
			local top = hit and hit.Position or at - Vector3.yAxis * 40
			d.top.CFrame = CFrame.new(top + Vector3.yAxis * 0.3)
			d.beam.CFrame = CFrame.new(top + Vector3.yAxis * 420) * CFrame.Angles(0, 0, math.pi / 2)
			local desk = hit and workspace.Arena:FindFirstChild(at.X < 0 and "NeutralDesk1" or "NeutralDesk2")
			if desk and not d.fort then d.fort = Fort.new(folder, desk.CFrame, COLOUR[colour], models);d.handed = view[colour] end
		end
		local own = colour == mine
		d.beam.Transparency = own and (view.team == mine and 0.5 or 0.78) or 0.86
		if d.fort then
			d.fort:name(own)
			if view[colour] > d.handed then d.fort:raise(os.clock()) end
			d.handed = view[colour]
		end
	end
end

-- LAST: the plasters that mend a plane (LastPlaneRules' patches) --------------------------------------------------------

local SKIN, PAD = Color3.fromRGB(240, 186, 138), Color3.fromRGB(255, 236, 214)
local patches = {} -- "x,y,z" -> { at, parts = { { part, rel } }, heart }
local function newPatch(at)
	local patch = { at = at, parts = {} }
	local function add(size, rel, colour, props) table.insert(patch.parts, { piece(folder, size, colour, props), rel }) end
	local round = { Shape = Enum.PartType.Cylinder }
	local flat = CFrame.Angles(0, math.rad(90), 0) -- (a cylinder's round face is at its X ends)
	add(Vector3.new(14, 8, 0.9), CFrame.identity, SKIN)
	for _, side in { -1, 1 } do add(Vector3.new(0.9, 8, 8), CFrame.new(side * 7, 0, 0) * flat, SKIN, round) end
	add(Vector3.new(7, 6.4, 1.5), CFrame.identity, PAD)
	for _, x in { -8, -5.6, 5.6, 8 } do for _, y in { -1.8, 1.8 } do add(Vector3.new(1.1, 0.9, 0.9), CFrame.new(x, y, 0) * flat, Color3.fromRGB(196, 138, 96), round) end end
	-- While you are hurt a heart stands over it, so it is found from afar.
	patch.heart = billboard(patch.parts[1][1], UDim2.fromOffset(34, 34), 1400)
	patch.heart.StudsOffsetWorldSpace = Vector3.new(0, 13, 0)
	Guide.picture(patch.heart, "heart", 0, 0, 34)
	return patch
end
local function drop(patch)
	for _, entry in patch.parts do entry[1]:Destroy() end
	patch.heart:Destroy()
end
local function hearPatches(view)
	local now = {}
	for _, at in view.patches or {} do now[table.concat(at, ",")] = at end
	for key, patch in patches do if not now[key] then drop(patch); patches[key] = nil end end
	for key, at in now do patches[key] = patches[key] or newPatch(Vector3.new(at[1], at[2], at[3])) end
end
local function stepPatches(now, half)
	local plane = DayState.plane(DayState.me)
	local hurt = plane ~= nil and plane:GetAttribute("State") == "FLYING" and plane:GetAttribute("Health") < plane:GetAttribute("MaxHealth") - 0.5
	for _, patch in patches do
		if patch.heart.Enabled ~= hurt then patch.heart.Enabled = hurt end
		if not half or not patch.drawn then
			patch.drawn = true
			local cf = CFrame.new(patch.at + Vector3.new(0, math.sin(now * 1.4) * 1.5, 0)) * CFrame.Angles(0, now * 0.7, math.rad(18))
			for _, entry in patch.parts do move(entry[1], cf * entry[2]) end
		end
	end
end

-- Both ---------------------------------------------------------------------------------------------------------------

local frame = 0
local function step(dt)
	frame += 1
	local half = Light.on() and frame % 2 == 0 -- what only turns is moved every second frame on a slow device
	if mode == "GRAB" then
		stepBalls(os.clock(), half)
		stepStrings(dt)
	elseif mode == "LAST" then
		stepPatches(os.clock(), half)
	else
		stepFlag(dt, os.clock(), half)
		for _, d in desks do if d.fort and not half then d.fort:step(os.clock(), move) end end
	end
	if #moving > 0 then
		workspace:BulkMoveTo(moving, places, Enum.BulkMoveMode.FireCFrameChanged)
		table.clear(moving); table.clear(places)
	end
end

local function stop()
	if not mode then return end
	loop:Disconnect()
	for _, s in strings do s.folder:Destroy() end -- (a hidden one isn't under `folder`)
	folder:Destroy()
	table.clear(balls); table.clear(strings); table.clear(patches)
	folder, mode, loop, last, flag, desks = nil, nil, nil, nil, nil, nil
end

local function hear()
	local view = DayState.view
	local wanted = view and (view.mode == "GRAB" or view.mode == "HOMEWORK" or view.mode == "LAST") and view.mode or nil
	if wanted ~= mode then
		stop()
		if not wanted then return end
		mode = wanted
		folder = make("Folder", workspace, { Name = "DayAir" })
		if mode == "HOMEWORK" then flag, desks = newFlag(), { red = newDesk("red"), blue = newDesk("blue") } end
		loop = RunService.RenderStepped:Connect(step)
	end
	if mode == "GRAB" then
		hearGrab(view, last)
	elseif mode == "LAST" then
		hearPatches(view)
	elseif mode == "HOMEWORK" then
		hearHomework(view)
	end
	last = view
end

function DayAir.start()
	DayState.changed.Event:Connect(hear)
	hear()
end

return DayAir
