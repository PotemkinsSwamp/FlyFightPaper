-- Tears bites out of a plane's paper (docs/plan/HITS-AND-UPRIGHT-PLAN.md, "Paper bites"; Alan's drawing 2026-12-22): plain sums on
-- triangles, no engine calls, so tests/unit/PaperCut.spec.luau can check them. PaperBites does the looking and the drawing.
-- A corner is { p = where on the mesh, uv, n, a, b }: a, b = its place on the flat drawing the bite is torn from (wings and body
-- seen from above, a tail from the side). A bite is a ragged ring round a middle, cut straight through.
local Cut = {}

local RAYS = 15
local WHITE = { 0.74, 0.9 } -- the bite's hole, as a share of its ragged edge: the rest is the white rim of torn paper

-- A ragged bite round (a, b). `random` gives the same tear every time for the same seed.
function Cut.bite(a, b, radius, random)
	local bite = { a = a, b = b, radius = 0, rays = {} }
	local turn = random:NextNumber() * math.pi
	for i = 1, RAYS do
		local angle = turn + (i - 1 + random:NextNumber() * 0.5) * 2 * math.pi / RAYS
		local far = radius * (0.76 + random:NextNumber() * 0.42)
		local near = far * (WHITE[1] + random:NextNumber() * (WHITE[2] - WHITE[1]))
		local x, y = math.cos(angle), math.sin(angle)
		bite.rays[i] = { x = x, y = y, far = { a + x * far, b + y * far }, near = { a + x * near, b + y * near } }
		bite.radius = math.max(bite.radius, far)
	end
	return bite
end

local function between(u, v, t)
	return { torn = true, p = u.p:Lerp(v.p, t), uv = u.uv:Lerp(v.uv, t), n = u.n:Lerp(v.n, t), a = u.a + (v.a - u.a) * t, b = u.b + (v.b - u.b) * t }
end
-- The part of a flat shape on the left of the line through (a1, b1) and (a2, b2); `right`: the other part.
local function side(shape, a1, b1, a2, b2, right)
	local out, da, db = {}, a2 - a1, b2 - b1
	local sign = if right then -1 else 1
	local last = shape[#shape]
	local was = if last then sign * (da * (last.b - b1) - db * (last.a - a1)) else 0
	for _, corner in shape do
		local now = sign * (da * (corner.b - b1) - db * (corner.a - a1))
		if (now > 0) ~= (was > 0) and now ~= was then table.insert(out, between(last, corner, was / (was - now))) end
		if now > 0 then table.insert(out, corner) end
		last, was = corner, now
	end
	return out
end
local function fan(into, shape)
	for i = 3, #shape do table.insert(into, { shape[1], shape[i - 1], shape[i] }) end
end

-- `triangles` less the bite: what stays, the piece that comes off (white rim and all), and the white rim that shows in its place.
function Cut.tear(triangles, bite)
	local stays, off, rim = {}, {}, {}
	for _, triangle in triangles do
		local lowA, highA, lowB, highB = math.huge, -math.huge, math.huge, -math.huge
		for _, c in triangle do
			lowA, highA, lowB, highB = math.min(lowA, c.a), math.max(highA, c.a), math.min(lowB, c.b), math.max(highB, c.b)
		end
		if lowA > bite.a + bite.radius or highA < bite.a - bite.radius or lowB > bite.b + bite.radius or highB < bite.b - bite.radius then
			table.insert(stays, triangle)
			continue
		end
		local kept, torn = {}, #off
		for i, ray in bite.rays do
			local after = bite.rays[i % #bite.rays + 1]
			local slice = side(side(triangle, bite.a, bite.b, bite.a + ray.x, bite.b + ray.y), bite.a, bite.b, bite.a + after.x, bite.b + after.y, true)
			if #slice < 3 then continue end
			fan(kept, side(slice, ray.far[1], ray.far[2], after.far[1], after.far[2], true))
			local inside = side(slice, ray.far[1], ray.far[2], after.far[1], after.far[2])
			if #inside < 3 then continue end
			fan(off, inside)
			fan(rim, side(inside, ray.near[1], ray.near[2], after.near[1], after.near[2], true))
		end
		if #off == torn then table.insert(stays, triangle) else table.move(kept, 1, #kept, #stays + 1, stays) end
	end
	return stays, off, rim
end

-- Loose slivers go: torn paper that hangs on to nothing (less than SLIVER of the piece), and white rim with no paper beside it.
local SLIVER = 0.2
function Cut.tidy(stays, rim)
	local parent = {}
	local function top(key)
		while parent[key] ~= key do parent[key] = parent[parent[key]]; key = parent[key] end
		return key
	end
	local function name(c) return string.format("%d %d %d", math.round(c.p.X * 1000), math.round(c.p.Y * 1000), math.round(c.p.Z * 1000)) end
	for _, t in stays do
		local first
		for k = 1, 3 do
			local key = name(t[k])
			parent[key] = parent[key] or key
			if first then parent[top(key)] = first else first = top(key) end
		end
	end
	local size, torn, whole = {}, {}, 0
	for _, t in stays do
		local group, area = top(name(t[1])), (t[2].p - t[1].p):Cross(t[3].p - t[1].p).Magnitude
		size[group] = (size[group] or 0) + area
		whole += area
		torn[group] = torn[group] or t[1].torn or t[2].torn or t[3].torn
	end
	local function holds(c) -- is this corner on paper that is staying?
		local key = name(c)
		local group = parent[key] and top(key)
		return group and not (torn[group] and size[group] < whole * SLIVER)
	end
	local function kept(list) -- (every rim triangle has a corner on the paper it edges)
		local out = {}
		for _, t in list do if holds(t[1]) or holds(t[2]) or holds(t[3]) then table.insert(out, t) end end
		return out
	end
	return kept(stays), kept(rim)
end

-- How much paper there is, on the flat drawing (both faces count).
function Cut.area(triangles)
	local sum = 0
	for _, t in triangles do sum += math.abs((t[2].a - t[1].a) * (t[3].b - t[1].b) - (t[2].b - t[1].b) * (t[3].a - t[1].a)) / 2 end
	return sum
end

-- Where the paper starts and ends along b on the line at `a` (nil: none there). `across`: the other way round.
function Cut.reach(triangles, at, across)
	local low, high
	local u, v = if across then "b" else "a", if across then "a" else "b"
	for _, t in triangles do
		for i = 1, 3 do
			local p, q = t[i], t[i % 3 + 1]
			if (p[u] - at) * (q[u] - at) <= 0 and p[u] ~= q[u] then
				local x = p[v] + (q[v] - p[v]) * (at - p[u]) / (q[u] - p[u])
				low, high = math.min(low or x, x), math.max(high or x, x)
			end
		end
	end
	return low, high
end

-- How many bites a plane at this share of its health has lost: one for every tenth (Alan: "Every tenth"), nine at most.
function Cut.count(share)
	return math.clamp(math.floor((1 - share) * 10 + 1e-3), 0, 9)
end

-- The order a plane's `spots` go in this life: the same on every screen, never the same twice.
function Cut.order(spots, seed)
	local random, order = Random.new(seed), table.clone(spots)
	random:Shuffle(order)
	return order
end

return Cut
