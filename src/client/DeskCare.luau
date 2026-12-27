-- The repair and the refill at your desk, as something you can watch (Alan 2026-12-17, backlog B14; the beats are his yes):
--   Repair (the 3 s it takes): every piece shot off the plane (PaperBites) flies back into its hole, a strip of tape slaps over
--   it and the paper under the tape is whole again (Alan 2026-12-24); the plane dips at each, then shakes itself once. With
--   nothing torn off, three strips: left wing, right wing, body. The tape stays on until you leave the desk.
--   Refill (2 s): crayon wind curls up under the wings, the plane floats up off the desk, wobbles, and settles as the wind
--   fades. Nothing stays.
-- On this screen only, on a copy (LaunchThrow.planeCopy) while the real plane hides, as in the refold (RefoldShow).
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Gameplay = require(Root.Generated.Gameplay)
local Assets = require(Root.Shared.UIAssets)
local Throw = require(script.Parent.LaunchThrow)
local Bites = require(script.Parent.PaperBites)

local Care = {}
-- Our paper tape, its torn ends drawn: how many times as long as it is wide; how wide the roll is (studs); tinted to
-- masking tape (as drawn it was lost beside a plain wing's white marks).
local TAPE, TAPE_SHAPE, WIDE, TINT = Assets.ingame.tapeLabel, 984 / 134, 1.5, Color3.new(1, 0.9, 0.66)
local SWIRL = "rbxassetid://85637394548007" -- the fans' crayon swirl (FanWind)
local SLAPS, FALL, DIP = { 0.35, 1.05, 1.75 }, 0.16, 0.5 -- seconds: when each strip lands, its fall, the dip after it
local FIRST, LAST, APART = 0.55, 2.2, 0.7 -- seconds: the first torn piece is taped down, the last, and the most between two
local FLY, FROM = 0.45, 5 -- seconds a piece flies in, and from how many studs up (and out to its own side)
local SHAKE = 2.4 -- seconds: the shake at the end of a repair
local RISE = 1.5 -- studs the wind lifts the plane
local EVEN = 0.2 -- studs a strip on a wing may stand off it, or the wing tilt across it
local STEPS = 8 -- how finely the plane is felt out under half a strip

-- A strip of tape over (x, z) in the plane's own frame, `reach` studs each way, turned `turn` (radians), pulled taut: the
-- points it bends at, resting on the highest parts under it and bridging the dips, as real tape does. nil where an end
-- has no plane under it, or (`even`: how much is allowed) the plane under it has steps in it; a slope is fine. top(x, z): the plane's height there. `wide`: another roll.
local function lay(top, x, z, turn, reach, even, wide)
	wide = wide or WIDE
	local function height(along) -- the highest across its width; its edges must be over the plane too
		local high, low = -math.huge, math.huge
		for _, side in { 0, 0.4, -0.4 } do
			local y = top(x + math.cos(turn) * along - math.sin(turn) * side * wide, z + math.sin(turn) * along + math.cos(turn) * side * wide)
			if not y then return nil end
			high, low = math.max(high, y), math.min(low, y)
		end
		return high, low
	end
	local points, felt, high = {}, {}, -math.huge
	for _, i in { STEPS, -STEPS } do -- (the ends first: most places fail there, cheaply)
		if not height(reach * i / STEPS) then return nil end
	end
	for i = -STEPS, STEPS do
		local along = reach * i / STEPS
		local up, down = height(along)
		if not up then if even then return nil end; continue end
		if even and up - down > even then return nil end
		high = math.max(high, up)
		local point = Vector2.new(along, up)
		table.insert(felt, point)
		while #points > 1 do -- a point the taut tape passes over (or all but touches) is no bend
			local from, last = points[#points - 1], points[#points]
			if last.Y - (from.Y + (point.Y - from.Y) * (last.X - from.X) / (point.X - from.X)) > 0.04 then break end
			table.remove(points)
		end
		table.insert(points, point)
	end
	if even then
		local at = 2
		for _, point in felt do
			while points[at].X < point.X do at += 1 end
			local from, to = points[at - 1], points[at]
			if from.Y + (to.Y - from.Y) * (point.X - from.X) / (to.X - from.X) - point.Y > even then return nil end
			if math.abs(to.Y - from.Y) > to.X - from.X then return nil end -- (steeper than 45 degrees: a wall, not a wing)
		end
	end
	local bends = {}
	for i, point in points do bends[i] = Vector3.new(x + math.cos(turn) * point.X, point.Y + 0.07, z + math.sin(turn) * point.X) end
	return bends, high
end

-- Where the three strips go (left wing, right wing, over the body): found by looking down on the plane's true crash
-- shapes, so they lie on any body, wing or skin. On a wing the longest strip that lies flat wins, then the one nearest
-- the wing's middle; over the body, the lowest spot (not over a mast or horns).
local function feel(plane)
	local body, params = plane.Root.CFrame, RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { plane:FindFirstChild("Colliders") or plane.Root }
	return function(x, z)
		local hit = workspace:Raycast(body * Vector3.new(x, 14, z), body.UpVector * -28, params)
		return hit and body:PointToObjectSpace(hit.Position).Y
	end
end
local function places(plane, size)
	local top, found = feel(plane), {}
	for i, side in { -1, 1 } do
		for _, reach in { 2.7, 2.2, 1.7, 1.2, 0.8 } do
			local nearest = math.huge
			for _, turn in { 25, 0, 45 } do
				for x = size.X * 0.1 + reach * math.cos(math.rad(turn)), size.X / 2, 0.5 do
					for z = -size.Z * 0.2, size.Z * 0.3, 0.5 do
						local off = math.abs(x - size.X * 0.27) + math.abs(z - size.Z * 0.15)
						local strip = off < nearest and lay(top, side * x, z, side * math.rad(turn), reach, EVEN)
						if strip then found[i], nearest = strip, off end
					end
				end
			end
			if found[i] then break end
		end
	end
	for _, reach in { 2.2, 1.8, 1.4, 1, 0.7 } do
		local lowest = math.huge
		for _, z in { -1, 0, -2, 1, -3, 2 } do
			local strip, high = lay(top, 0, z, math.rad(8), reach)
			local score = strip and high + math.abs(z + 1) * 0.15
			if score and score < lowest then found[3], lowest = strip, score end
		end
		if found[3] then break end
	end
	return found
end

-- The tape itself, in flat pieces between its bends. Each half is cut from its own end of the picture, so the torn ends
-- show and nothing is stretched.
local function tape(bends, wide)
	wide = wide or WIDE
	local long, run = 0, { 0 }
	for i = 2, #bends do long += (bends[i] - bends[i - 1]).Magnitude; run[i] = long end
	local points = {} -- { where, how far along }, with one more at the middle
	for i, bend in bends do
		if i > 1 and run[i - 1] < long / 2 and run[i] > long / 2 then
			table.insert(points, { bends[i - 1]:Lerp(bend, (long / 2 - run[i - 1]) / (run[i] - run[i - 1])), long / 2 })
		end
		table.insert(points, { bend, run[i] })
	end
	local pieces, whole = {}, wide * TAPE_SHAPE
	for i = 2, #points do
		local from, to = points[i - 1], points[i]
		local along = to[1] - from[1]
		local x = along.Unit
		local z = x:Cross(Vector3.yAxis).Unit
		local y = z:Cross(x)
		local part = Instance.new("Part")
		part.Name, part.Size, part.Transparency = "DeskTape", Vector3.new(along.Magnitude, 0.05, wide), 1
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
		local print, left = Instance.new("Decal"), long - to[2] -- left: tape still to come after this piece
		print.Face, print.Texture, print.Color3 = Enum.NormalId.Top, TAPE, TINT
		print.UVScale = Vector2.new(along.Magnitude / whole, 1)
		print.UVOffset = Vector2.new(to[2] > long / 2 + 0.001 and left / whole or 1 - to[2] / whole, 0) -- (a Top picture runs toward -X)
		print.Parent = part
		part.Parent = workspace
		table.insert(pieces, { part = part, at = CFrame.fromMatrix(from[1] + along / 2, x, y, z) })
	end
	return pieces
end

-- A strip over one torn place: the longest that lies there, a little further in if it must. `spot`: the piece's middle; `home`: the
-- middle of what it came off (both in the plane's frame); `big`: how big the piece is, so a small one gets a narrow strip.
local function patch(top, spot, home, big)
	local wide = math.clamp(big * 0.7, 0.8, WIDE)
	local inward = Vector3.new(home.X - spot.X, 0, home.Z - spot.Z)
	inward = if inward.Magnitude > 0.1 then inward.Unit else Vector3.zero
	for _, even in { EVEN, false } do
		for _, reach in { 1.7, 1.3, 1, 0.7 } do
			for _, step in { 0, 0.5, 1 } do
				for _, turn in { 25, -25, 0, 65, -65, 90 } do
					local strip = lay(top, spot.X + inward.X * step, spot.Z + inward.Z * step, math.rad(turn), reach, even or nil, wide)
					if strip then return tape(strip, wide) end
				end
			end
		end
	end
	return {}
end
-- The same on an upright tail: a strip on each side of it. `half`: half its thickness.
local function patchTail(spot, home, half)
	local middle, pieces = spot:Lerp(home, 0.35), {}
	for _, side in { -1, 1 } do
		local out = Vector3.new(side, 0, 0)
		local lie = CFrame.fromMatrix(middle + out * (half + 0.05), Vector3.new(0, -0.34 * side, 0.94).Unit, out)
		for _, piece in tape({ Vector3.new(-1.2, 0, 0), Vector3.new(1.2, 0, 0) }) do
			piece.at, piece.from = lie * piece.at, out
			table.insert(pieces, piece)
		end
	end
	return pieces
end

-- The slaps of one repair, in order: { lands (seconds), tape() makes its strip, tilt (degrees the plane rolls under it), push (how hard),
-- and for a torn place: bite, scraps = { { part, at, out, spin } } }. Second: the mender (PaperBites), or nil.
local function slapsOf(plane, copy, size)
	local slaps, mender = {}, Bites.mender(plane, copy)
	if not mender then
		local spots = places(plane, size)
		for i, lands in SLAPS do
			slaps[i] = { lands = lands, tape = function() return spots[i] and tape(spots[i]) or {} end, tilt = i == 1 and 9 or i == 2 and -9 or 0, push = 1 }
		end
		return slaps, nil
	end
	local body, top, count = plane.Root.CFrame, feel(plane), mender.count
	for i = count, 1, -1 do
		local parts, home, tail = mender.scraps(i)
		local slap = { bite = i, scraps = {}, lands = FIRST + #slaps * math.min(APART, (LAST - FIRST) / math.max(1, count - 1)), push = if count > 3 then 0.6 else 1, tilt = 0,
			tape = function() return {} end }
		if parts[1] then
			local spot = body:PointToObjectSpace(parts[1].Position)
			home = body:PointToObjectSpace(home)
			local half, big = parts[1].Size.X / 2, math.max(parts[1].Size.X, parts[1].Size.Z)
			slap.tilt = -9 * math.clamp(spot.X / 4, -1, 1)
			slap.tape = function() return if tail then patchTail(spot, home, half) else patch(top, spot, home, big) end
			for _, part in parts do
				slap.folder, part.Parent = part.Parent, nil
				table.insert(slap.scraps, { part = part, at = body:ToObjectSpace(part.CFrame), out = Vector3.new(math.sign(spot.X) * 4, FROM, 1 + math.random() * 2),
					spin = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 7 })
			end
		end
		table.insert(slaps, slap)
	end
	return slaps, mender
end

local function wind(size)
	local base = Instance.new("Part")
	base.Name, base.Size, base.Transparency = "DeskWind", Vector3.new(size.X * 0.8, 0.2, size.Z * 0.6), 1
	base.Anchored, base.CanCollide, base.CanQuery, base.CanTouch = true, false, false, false
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Rate, e.LightInfluence, e.EmissionDirection = SWIRL, 22, 0.1, Enum.NormalId.Top
	e.Speed, e.Lifetime, e.SpreadAngle = NumberRange.new(4, 7), NumberRange.new(0.6, 0.9), Vector2.new(25, 25)
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-90, 90)
	e.Size = NumberSequence.new(1.5, 3.6)
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.1), NumberSequenceKeypoint.new(0.7, 0.3), NumberSequenceKeypoint.new(1, 1) })
	e.Parent = base
	return base, e
end

local function ease(x, style, way) return TweenService:GetValue(math.clamp(x, 0, 1), style, way) end

-- getPlane() returns your plane model; play = Audio.play.
function Care.start(getPlane, play)
	local show -- { plane, job, at, copy, size, pieces, slaps, mender, landed, wind, blow }
	local tapes, taped = {}, nil -- the strips on the plane now, each { pieces = { part, at (in the plane's frame) }, up }, and the plane they are on

	local function peel()
		for _, strip in tapes do for _, piece in strip.pieces do piece.part:Destroy() end end
		tapes, taped = {}, nil
	end
	local function stop()
		if not show then return end
		show.copy:Destroy()
		for _, slap in show.slaps or {} do for _, scrap in slap.scraps or {} do scrap.part:Destroy() end end
		if show.wind then show.wind:Destroy() end
		-- (a launch throw that began meanwhile has the plane hidden for itself, and shows it again when it ends)
		if show.plane.Parent and not Root:GetAttribute("Cutscene") then
			Throw.show(show.plane, false)
			show.plane:SetAttribute("InHand", nil)
		end
		show = nil
	end
	local function begin(plane, job)
		local copy, size = Throw.planeCopy(plane)
		if not copy then return end
		copy.Parent = workspace
		show = { plane = plane, job = job, at = os.clock(), copy = copy, size = size, pieces = {}, landed = 0 }
		for _, piece in copy:GetChildren() do
			if piece:IsA("BasePart") and piece ~= copy.PrimaryPart then table.insert(show.pieces, { part = piece, at = plane.Root.CFrame:ToObjectSpace(piece.CFrame) }) end
		end
		if job == "repair" then
			peel()
			taped = plane
			show.slaps, show.mender = slapsOf(plane, copy, size)
		elseif job == "refill" then
			show.wind, show.blow = wind(size)
			show.wind.CFrame, show.wind.Parent = plane.Root.CFrame * CFrame.new(0, -0.5, 0), workspace
			play("testFlightWhoosh")
		end
	end

	local function frame()
		local plane = getPlane()
		local atDesk = plane and plane.Parent and plane:GetAttribute("State") == "DESK" and plane:FindFirstChild("Root") ~= nil
		local away = not atDesk or Root:GetAttribute("Cutscene") == true
		if #tapes > 0 and (away or taped ~= plane or Root:GetAttribute("Refolding")) then peel() end
		local job = not away and plane:GetAttribute("ServiceBusy") and plane:GetAttribute("Service")
		if job ~= "repair" and job ~= "refill" then job = not away and Care.hop and "hop" or nil end
		if show and (show.plane ~= plane or show.job ~= job) then stop() end
		if job and not show then begin(plane, job) end
		if not atDesk then return end
		local move = CFrame.identity -- how the copy moves, in the plane's own frame
		if show then
			plane:SetAttribute("InHand", true) -- its guns' moving pieces hide with it (WeaponMotion), as in the launch throw
			Throw.show(plane, true)
			local t = os.clock() - show.at
			if show.job == "repair" then
				for i, slap in show.slaps do
					local lands = slap.lands
					if t >= lands - FALL and not tapes[i] then tapes[i] = { pieces = slap.tape() } end
					if t >= lands and show.landed < i then
						show.landed = i
						play("foldFlap")
						if slap.bite then task.spawn(show.mender.close, slap.bite) end
					end
					if tapes[i] then tapes[i].up = (1 - ease((t - lands + FALL) / FALL, Enum.EasingStyle.Quad, Enum.EasingDirection.In)) * 4 end
					local after = (t - lands) / DIP
					if after > 0 and after < 1 then -- pushed down by the slap, over to its side, and back
						local push = math.sin(after * math.pi) * (1 - after * 0.5) * slap.push
						move *= CFrame.new(0, -0.4 * push, 0) * CFrame.Angles(0, 0, math.rad(slap.tilt) * push)
					end
				end
				local s = (t - SHAKE) / 0.45
				if s > 0 and s < 1 then move *= CFrame.Angles(0, 0, math.rad(4) * math.sin(s * math.pi * 6) * (1 - s)) end
			elseif show.job == "hop" then
				move = CFrame.new(0, Care.hop, 0) * CFrame.Angles(math.rad(2.5 * Care.hop), 0, 0)
			else
				local long = Gameplay.service.refill_seconds
				show.blow.Enabled = t < long * 0.55
				local lift = ease(t / 0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out) * (1 - ease((t - long * 0.65) / (long * 0.3), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut))
				move = CFrame.new(0, RISE * lift, 0) * CFrame.Angles(math.rad(3) * math.sin(t * 5) * lift, 0, math.rad(5) * math.sin(t * 7) * lift)
			end
			local base = plane.Root.CFrame * move
			for _, piece in show.pieces do piece.part.CFrame = base * piece.at end
			if show.mender then
				show.mender.follow()
				for _, slap in show.slaps do
					local flown = (t - slap.lands + FLY + 0.1) / FLY -- (home a moment before the tape)
					if flown < 0 or not slap.scraps[1] then continue end
					if t >= slap.lands and show.mender.left() < slap.bite then -- whole under the tape now
						for _, scrap in slap.scraps do scrap.part:Destroy() end
						table.clear(slap.scraps)
						continue
					end
					local away = 1 - ease(flown, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
					for _, scrap in slap.scraps do
						local spin = scrap.spin * away
						scrap.part.CFrame = base * CFrame.new(scrap.out * away) * scrap.at * CFrame.Angles(spin.X, spin.Y, spin.Z)
						if not scrap.part.Parent then scrap.part.Parent = slap.folder end
					end
				end
			end
		end
		for _, strip in tapes do
			for _, piece in strip.pieces do piece.part.CFrame = plane.Root.CFrame * move * CFrame.new((piece.from or Vector3.yAxis) * (strip.up or 0)) * piece.at end
		end
	end
	RunService.RenderStepped:Connect(function()
		local ok, problem = pcall(frame)
		if not ok then -- never leave the plane hidden
			warn("DeskCare: " .. tostring(problem))
			pcall(stop)
			show = nil
			pcall(peel)
		end
	end)
end

return Care
