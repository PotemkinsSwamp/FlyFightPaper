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
-- The hull with its plates on: a long egg with both ends cut off. ponytail: within 6 studs of the model, a little fat right at the two ends
local MIDDLE, HALF = V(0, 1, -13), V(71, 71, 230)
local NOSE, TAIL = -198, 176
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
-- Each box: where it is (and the way back, worked out once: a shot asks every frame), its half size, how far it reaches from its middle.
local function box(name, place, half) return { name = name, place = place, back = place:Inverse(), half = half, reach = half.Magnitude } end
local FINS = box(false, CFrame.new(0, 24.5, 155.5), V(3, 71.5, 44.5))
local BOXES = { FINS }
for i = 1, N.guns do table.insert(BOXES, box("gun" .. i, Body.PLACES["gun" .. i] * CFrame.new(GUN[1]), GUN[2])) end
for i = 1, 2 do table.insert(BOXES, box("prop" .. i, Body.PLACES["prop" .. i] * CFrame.new(PROP[1]), PROP[2])) end

-- WHERE IT IS ---------------------------------------------------------------------------------------------------------------------------

-- In through a window: from behind the west wall's pane at z -250 round the east side onto its way, slower and slower.
-- ponytail: the pane stays in its frame, the blimp comes through the glass
local FROM, BEND, SWING, START = V(-1640, 345, -250), V(400, 345, -300), 700, 0.02
local LURCH, ROLL = 12, math.rad(8) -- studs, and how far it rolls: the bare balloon leaks

local function flat(at) return V(at.x, at.y, at.z), V(-math.sin(at.yaw), 0, -math.cos(at.yaw)) end
local JOIN, JOIN_WAY = flat(Rules.course(N.inside, 0))
local JOIN_SPEED = (flat(Rules.course(N.inside + 0.05, 0)) - flat(Rules.course(N.inside - 0.05, 0))).Magnitude / 0.1

local function lurch(seconds, loose)
	if loose == 0 then return CFrame.identity end
	return CFrame.new(LURCH * loose * math.sin(seconds * 0.9), LURCH * 0.6 * loose * math.sin(seconds * 1.3 + 1), LURCH * loose * math.sin(seconds * 0.7 + 2))
		* CFrame.Angles(ROLL * 0.4 * loose * math.sin(seconds * 0.8 + 1), 0, ROLL * loose * math.sin(seconds * 1.1))
end
-- `loose` (0 to 1): how badly it lurches, its balloon leaking.
function Body.pose(seconds, lost, loose)
	if seconds < N.inside then
		local k, T = math.clamp(seconds / N.inside, 0, 1), N.inside
		local u = (k ^ 3 - 2 * k * k + k) * T * START + 3 * k * k - 2 * k ^ 3 + (k ^ 3 - k * k) * T * JOIN_SPEED / (3 * SWING)
		local bend = JOIN - JOIN_WAY * SWING
		local o = 1 - u
		local at = FROM * o ^ 3 + BEND * (3 * o * o * u) + bend * (3 * o * u * u) + JOIN * u ^ 3
		local way = (BEND - FROM) * (o * o) + (bend - BEND) * (2 * o * u) + (JOIN - bend) * (u * u)
		return CFrame.new(at) * CFrame.Angles(0, math.atan2(-way.X, -way.Z), 0)
	end
	local at = Rules.course(seconds, lost)
	local place = CFrame.new(at.x, at.y, at.z) * CFrame.Angles(0, at.yaw, 0)
	return not loose and place or place * lurch(seconds, loose)
end
-- It has won (client BlimpWins films it): `u` seconds after the end of the match's clock. On along the same way, faster and faster, down low over the east
-- side's bare floor, where the camera stands, and up again and off over the town.
local FAST, DIP = 7.5, 130 -- times its usual 12 studs a second, and how far down it comes
function Body.wonPose(u, lost, loose)
	local x = math.max((u - 1) / 2, 0)
	local more = x < 1 and x ^ 3 - x ^ 4 / 2 or x - 0.5
	local a, b = math.clamp((u - 1) / 5.5, 0, 1), math.clamp((u - 7.5) / 6, 0, 1)
	local dip = DIP * (1 - lost * 0.8) * (a * a * (3 - 2 * a) - 0.8 * b * b * (3 - 2 * b))
	return CFrame.new(0, -dip, 0) * Body.pose(N.endAt + u + more * 2 * (FAST - 1), lost) * lurch(N.endAt + u, loose or 0) * CFrame.Angles(math.rad(6) * 4 * (b * (1 - b) - a * (1 - a)), 0, 0)
end
function Body.follow(lost, to, dt) return lost + math.clamp(to - lost, -Body.SINK * dt, Body.SINK * dt) end

-- How loose it is with that share of the balloon left: from half on.
function Body.loose(balloon) return math.clamp((0.5 - balloon) * 2, 0, 1) end

-- Is it there to be hit and flown into? (Once it bursts it is only a balloon let go.)
function Body.solid(phase) return phase ~= "BURST" and phase ~= "OVER" end

-- Where gun i turns, and the way it looks at rest.
function Body.axle(frame, i)
	local gun = frame * Body.PLACES["gun" .. i]
	return gun * V(0, Body.AXLE, 0), -gun.RightVector
end

-- WHAT IS TOUCHED -----------------------------------------------------------------------------------------------------------------------

local function plateAt(p) return "plate" .. (p.X < 0 and 0 or 4) + (p.Y - MIDDLE.Y >= 0 and 0 or 2) + (p.Z < PLATE_Z and 1 or 2) end
-- When (0 to 1) a straight way from `p` along `d` meets the hull, `more` studs bigger; 0 from the inside.
local function egg(p, d, more)
	local half = HALF + Vector3.one * more
	local a, b = (p - MIDDLE) / half, d / half
	local aa, ab, bb = a:Dot(a) - 1, a:Dot(b), b:Dot(b)
	local root = ab * ab - aa * bb
	if root < 0 or bb < 1e-12 then return bb < 1e-12 and aa <= 0 and p.Z > NOSE - more and p.Z < TAIL + more and 0 or nil end
	root = math.sqrt(root)
	local enter, leave = (-ab - root) / bb, (-ab + root) / bb
	local nose, tail = NOSE - more, TAIL + more
	if math.abs(d.Z) > 1e-9 then
		local x, y = (nose - p.Z) / d.Z, (tail - p.Z) / d.Z
		enter, leave = math.max(enter, math.min(x, y)), math.min(leave, math.max(x, y))
	elseif p.Z < nose or p.Z > tail then return nil end
	if enter > leave or leave < 0 or enter > 1 then return nil end
	return math.max(enter, 0)
end

-- What a shot from `from` along `delta` hits first: when (0 to 1) and which part, or nil. The part is false where only cardboard is hit
-- that isn't in the fight. off[part] = it has come off: shots go through where it was, and through a plate's hole to the balloon.
-- ponytail: the hull's nose and tail count as the plate next to them, so there is no spot on it that takes nothing
function Body.cast(frame, from, delta, radius, off)
	local p, d = frame:PointToObjectSpace(from), frame:VectorToObjectSpace(delta)
	-- (nearly every shot is nowhere near it)
	local far = d.Magnitude
	local near = p + d * math.clamp(-p:Dot(d) / math.max(far * far, 1e-9), 0, 1)
	if near.Magnitude > 260 then return nil end
	local best, part = egg(p, d, radius), nil
	if best then
		part = plateAt(p + d * best)
		if off[part] then part = "balloon" end
	end
	for _, one in BOXES do
		if not off[one.name] and (p - one.place.Position).Magnitude < one.reach + far + radius then
			local t = CombatRules.segmentBox(p, d, one.place, one.half + Vector3.one * radius)
			if t and (not best or t < best) then best, part = t, one.name end
		end
	end
	return best, part
end

-- Can something that reaches `reach` studs from `point` touch it at all? (Asked for every plane near it, every step: cheap.)
function Body.near(frame, point, reach)
	local p = frame:PointToObjectSpace(point)
	local a = (p - MIDDLE) / (HALF + Vector3.one * reach)
	if a:Dot(a) < 1 then return true end
	for _, one in BOXES do if (p - one.place.Position).Magnitude < one.reach + reach then return true end end
	return false
end

-- Is one of these points inside it? The way out there, for a plane flying into it as into a building.
function Body.touch(frame, points, off)
	local function out(p, one)
		local q, half = one.back * p, one.half
		local x, y, z = half.X - math.abs(q.X), half.Y - math.abs(q.Y), half.Z - math.abs(q.Z)
		if x <= 0 or y <= 0 or z <= 0 then return nil end
		local least = math.min(x, y, z)
		return one.place:VectorToWorldSpace(least == x and V(math.sign(q.X), 0, 0) or least == y and V(0, math.sign(q.Y), 0) or V(0, 0, math.sign(q.Z)))
	end
	for _, point in points do
		local p = frame:PointToObjectSpace(point)
		local a = (p - MIDDLE) / HALF
		local normal
		if a:Dot(a) < 1 and p.Z > NOSE and p.Z < TAIL then
			local ends = math.min(p.Z - NOSE, TAIL - p.Z)
			normal = ends < (1 - a.Magnitude) * HALF.X and V(0, 0, p.Z < 0 and -1 or 1) or (a / HALF + V(0, 1e-6, 0)).Unit
		end
		for _, one in normal and {} or BOXES do
			if not off[one.name] then normal = out(p, one);if normal then break end end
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

-- The push (studs a second) on a plane there, or nil: behind a propeller, and out of the holes.
function Body.wind(frame, point, seconds, off)
	local p = frame:PointToObjectSpace(point)
	if p.Magnitude > 200 + WASH_REACH then return nil end
	local push = Vector3.zero
	local function blow(from, way, most, reach, wide)
		local far = p - from
		local along = far:Dot(way)
		if along > 0 and along < reach and (far - way * along).Magnitude < wide then push += way * (most * (1 - along / reach)) end
	end
	for i = 1, 2 do
		if not off["prop" .. i] then blow(Body.PLACES["prop" .. i].Position, Vector3.zAxis, WASH, WASH_REACH, WASH_WIDE) end
	end
	for i = 1, N.plates do
		if off["plate" .. i] and Body.jet(i, seconds) then blow(Body.PLACES["plate" .. i].Position, Body.jetWay(i), JET, JET_REACH, JET_WIDE) end
	end
	return push.Magnitude > 1 and frame:VectorToWorldSpace(push) or nil
end

return Body
