-- The cardboard blimp as a shape (BlimpRules has the fight): where it is and how it lies by the clock, where its parts sit on it, what a
-- shot or a plane touches, and its wind. Pure, and the same on the server and on every screen, as with the monorail: nothing is sent.
-- Its own space: middle at the origin, nose to -Z, up +Y; the numbers are the model's (D:/Codex-jobs/beta05-blimp/out/parts.json).
local Shared = script.Parent
local Rules = require(Shared.BlimpRules)
local CombatRules = require(Shared.CombatRules)
local N = Rules.NUMBERS
local V = Vector3.new

local Body = {}
Body.SINK = 0.04 -- how fast it follows `lost`, a second: broken propellers let it down, never drop it (110 studs in 25 s)
-- The hull as an egg.
local MIDDLE, HALF = V(0, 1, -13), V(67, 68, 187)
local PLATE_Z = 5 -- front plates before this, back plates behind it
Body.PLACES = table.freeze({
	plate1 = CFrame.new(-47, 48, -81), plate2 = CFrame.new(-47, 48, 76), plate3 = CFrame.new(-47, -46, -83), plate4 = CFrame.new(-47, -46, 68),
	plate5 = CFrame.new(47, 48, -81), plate6 = CFrame.new(47, 48, 76), plate7 = CFrame.new(47, -46, -83), plate8 = CFrame.new(47, -46, 68),
	-- a gun's own frame: it looks along its -X, away from the blimp
	gun1 = CFrame.new(-80.3, -15, -108), gun2 = CFrame.new(-82, -15, -3), gun3 = CFrame.new(-75.8, -15, 103),
	gun4 = CFrame.new(80.3, -15, -108) * CFrame.Angles(0, math.pi, 0), gun5 = CFrame.new(82, -15, -3) * CFrame.Angles(0, math.pi, 0),
	gun6 = CFrame.new(75.8, -15, 103) * CFrame.Angles(0, math.pi, 0),
	prop1 = CFrame.new(0, 52, 200), prop2 = CFrame.new(0, -5, 200),
})
Body.AXLE = 22.5 -- a gun tilts about this high above its place
Body.BARREL = 30 -- from there to where its shots leave, the way it points
-- Boxes round what sticks out: { middle from the part's place, half size }. The fins are only in the way (no part of the fight).
local GUN = { V(-3, 11, 0), V(29, 27, 27) }
local PROP = { V(0, -2, -14), V(27, 27, 22) } -- (its motor too)
local FINS, FINS_HALF = CFrame.new(0, 24.5, 155.5), V(3, 71.5, 44.5)

-- WHERE IT IS ---------------------------------------------------------------------------------------------------------------------------

-- In through a window: from behind the west wall's pane at z -250 round the east side onto its way, slower and slower.
-- ponytail: the pane stays in its frame, the blimp comes through the glass
local FROM, BEND, SWING, START = V(-1640, 345, -250), V(400, 345, -300), 700, 0.02
local LURCH, ROLL = 12, math.rad(8) -- studs, and how far it rolls: the bare balloon leaks

local function flat(at) return V(at.x, at.y, at.z), V(-math.sin(at.yaw), 0, -math.cos(at.yaw)) end
local JOIN, JOIN_WAY = flat(Rules.course(N.armorAt, 0))
local JOIN_SPEED = (flat(Rules.course(N.armorAt + 0.05, 0)) - flat(Rules.course(N.armorAt - 0.05, 0))).Magnitude / 0.1

function Body.pose(seconds, lost)
	if seconds < N.armorAt then
		local k, T = math.clamp(seconds / N.armorAt, 0, 1), N.armorAt
		local u = (k ^ 3 - 2 * k * k + k) * T * START + 3 * k * k - 2 * k ^ 3 + (k ^ 3 - k * k) * T * JOIN_SPEED / (3 * SWING)
		local bend = JOIN - JOIN_WAY * SWING
		local o = 1 - u
		local at = FROM * o ^ 3 + BEND * (3 * o * o * u) + bend * (3 * o * u * u) + JOIN * u ^ 3
		local way = (BEND - FROM) * (o * o) + (bend - BEND) * (2 * o * u) + (JOIN - bend) * (u * u)
		return CFrame.new(at) * CFrame.Angles(0, math.atan2(-way.X, -way.Z), 0)
	end
	local at = Rules.course(seconds, lost)
	local place = CFrame.new(at.x, at.y, at.z) * CFrame.Angles(0, at.yaw, 0)
	local loose = math.clamp(math.min(seconds - N.balloonAt, N.burstAt - seconds) / 3, 0, 1)
	if loose == 0 then return place end
	return place * CFrame.new(LURCH * loose * math.sin(seconds * 0.9), LURCH * 0.6 * loose * math.sin(seconds * 1.3 + 1), LURCH * loose * math.sin(seconds * 0.7 + 2))
		* CFrame.Angles(ROLL * 0.4 * loose * math.sin(seconds * 0.8 + 1), 0, ROLL * loose * math.sin(seconds * 1.1))
end
function Body.follow(lost, to, dt) return lost + math.clamp(to - lost, -Body.SINK * dt, Body.SINK * dt) end

-- Is it there to be hit and flown into? (Once it bursts it is only a balloon let go.)
function Body.solid(phase) return phase ~= "BURST" and phase ~= "OVER" end

-- Where gun i turns, and the way it looks at rest.
function Body.axle(frame, i)
	local gun = frame * Body.PLACES["gun" .. i]
	return gun * V(0, Body.AXLE, 0), -gun.RightVector
end

-- WHAT IS TOUCHED -----------------------------------------------------------------------------------------------------------------------

local function plateAt(p) return "plate" .. (p.X < 0 and 0 or 4) + (p.Y - MIDDLE.Y >= 0 and 0 or 2) + (p.Z < PLATE_Z and 1 or 2) end
-- When (0 to 1) a straight way from `p` along `d` meets the egg, `more` studs bigger; 0 from the inside.
local function egg(p, d, more)
	local half = HALF + Vector3.one * more
	local a, b = (p - MIDDLE) / half, d / half
	local aa, ab, bb = a:Dot(a) - 1, a:Dot(b), b:Dot(b)
	if aa <= 0 then return 0 end
	local root = ab * ab - aa * bb
	if ab >= 0 or root < 0 then return nil end
	local t = (-ab - math.sqrt(root)) / bb
	return t <= 1 and t or nil
end

-- What a shot from `from` along `delta` hits first: when (0 to 1) and which part, or nil. The part is false where only cardboard is hit
-- that isn't in the fight. off[part] = it has come off: shots go through where it was, and through a plate's hole to the balloon.
-- ponytail: the hull's nose and tail count as the plate next to them, so there is no spot on it that takes nothing
function Body.cast(frame, from, delta, radius, off)
	local p, d = frame:PointToObjectSpace(from), frame:VectorToObjectSpace(delta)
	-- (nearly every shot is nowhere near it)
	local near = p + d * math.clamp(-p:Dot(d) / math.max(d:Dot(d), 1e-9), 0, 1)
	if near.Magnitude > 260 then return nil end
	local best, part = egg(p, d, radius), nil
	if best then
		part = plateAt(p + d * best)
		if off[part] then part = "balloon" end
	end
	local function box(place, half, name)
		local t = CombatRules.segmentBox(p, d, place, half + Vector3.one * radius)
		if t and (not best or t < best) then best, part = t, name end
	end
	for i = 1, N.guns do
		local name = "gun" .. i
		if not off[name] then box(Body.PLACES[name] * CFrame.new(GUN[1]), GUN[2], name) end
	end
	for i = 1, 2 do
		local name = "prop" .. i
		if not off[name] then box(Body.PLACES[name] * CFrame.new(PROP[1]), PROP[2], name) end
	end
	box(FINS, FINS_HALF, false)
	return best, part
end

-- Is one of these points inside it? The way out there, for a plane flying into it as into a building.
function Body.touch(frame, points, off)
	local function out(p, place, half)
		local q = place:PointToObjectSpace(p)
		local x, y, z = half.X - math.abs(q.X), half.Y - math.abs(q.Y), half.Z - math.abs(q.Z)
		if x <= 0 or y <= 0 or z <= 0 then return nil end
		local least = math.min(x, y, z)
		return place:VectorToWorldSpace(least == x and V(math.sign(q.X), 0, 0) or least == y and V(0, math.sign(q.Y), 0) or V(0, 0, math.sign(q.Z)))
	end
	for _, point in points do
		local p = frame:PointToObjectSpace(point)
		local a = (p - MIDDLE) / HALF
		local normal = a:Dot(a) < 1 and (a / HALF + V(0, 1e-6, 0)).Unit or out(p, FINS, FINS_HALF)
		for i = 1, normal and 0 or N.guns do
			if not off["gun" .. i] then normal = normal or out(p, Body.PLACES["gun" .. i] * CFrame.new(GUN[1]), GUN[2]) end
		end
		for i = 1, normal and 0 or 2 do
			if not off["prop" .. i] then normal = normal or out(p, Body.PLACES["prop" .. i] * CFrame.new(PROP[1]), PROP[2]) end
		end
		if normal then return frame:VectorToWorldSpace(normal) end
	end
	return nil
end

-- How far a bot can fly that way before it meets the blimp with `room` studs to spare (its guns stick out 40), or nil: it doesn't.
function Body.ahead(frame, from, delta, room)
	local p, d = frame:PointToObjectSpace(from), frame:VectorToObjectSpace(delta)
	local t = egg(p, d, room)
	if t == 0 and d:Dot((p - MIDDLE) / (HALF * HALF)) > 0 then return nil end -- (too near, but on its way out)
	return t and t * delta.Magnitude
end

-- ITS WIND ------------------------------------------------------------------------------------------------------------------------------

local WASH, WASH_REACH, WASH_WIDE = 38, 300, 45 -- behind a propeller: studs a second at most, how far, how wide
local JET, JET_REACH, JET_WIDE = 38, 170, 50 -- out of a hole in the balloon

-- Is the leak at plate i's hole blowing? They take turns, by the clock.
function Body.jet(i, seconds) return math.sin(seconds * 1.7 + i * 2.4) > 0.2 end
function Body.jetWay(i) return V(i <= 4 and -0.7 or 0.7, (i - 1) % 4 < 2 and 0.714 or -0.714, 0) end

-- The push (studs a second) on a plane there, or nil.
function Body.wind(frame, point, seconds, phase, off)
	if phase ~= "MOTOR" and phase ~= "BALLOON" then return nil end
	local p = frame:PointToObjectSpace(point)
	local push = Vector3.zero
	local function blow(from, way, most, reach, wide)
		local far = p - from
		local along = far:Dot(way)
		if along > 0 and along < reach and (far - way * along).Magnitude < wide then push += way * (most * (1 - along / reach)) end
	end
	if phase == "MOTOR" then
		for i = 1, 2 do
			if not off["prop" .. i] then blow(Body.PLACES["prop" .. i].Position, Vector3.zAxis, WASH, WASH_REACH, WASH_WIDE) end
		end
	else
		for i = 1, N.plates do
			if Body.jet(i, seconds) then blow(Body.PLACES["plate" .. i].Position, Body.jetWay(i), JET, JET_REACH, JET_WIDE) end
		end
	end
	return push.Magnitude > 1 and frame:VectorToWorldSpace(push) or nil
end

return Body
