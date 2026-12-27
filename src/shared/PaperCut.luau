-- Tears bites out of a plane's paper (docs/plan/HITS-AND-UPRIGHT-PLAN.md, "Paper bites"; Alan's drawing 2026-12-22): plain sums on
-- triangles, no engine calls, so tests/unit/PaperCut.spec.luau can check them. PaperBites does the looking and the drawing.
-- A triangle is its three corners, `steep` (Cut.steep) and `shade` (its painted grey, 0 to 1; nil: none). A corner is { p = where on the mesh, uv, n, a, b, root (a big skin's: the
-- mesh point it is or came from) }: a, b = its place on the flat drawing the bite is torn from (wings and body seen from above, a tail
-- from the side). A bite is a ragged ring round a middle, cut straight through.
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
	return { torn = true, root = if t < 0.5 then u.root else v.root, p = u.p:Lerp(v.p, t), uv = u.uv:Lerp(v.uv, t), n = u.n:Lerp(v.n, t), a = u.a + (v.a - u.a) * t, b = u.b + (v.b - u.b) * t }
end
-- The part of a flat shape on the left of the line through (a1, b1) and (a2, b2); `right`: the other part.
local function side(shape, a1, b1, a2, b2, right)
	local out, da, db = {}, a2 - a1, b2 - b1
	local sign = if right then -1 else 1
	local last = shape[#shape]
	local was = if last then sign * (da * (last.b - b1) - db * (last.a - a1)) else 0
	for _, corner in ipairs(shape) do -- (ipairs: a triangle also carries `steep`)
		local now = sign * (da * (corner.b - b1) - db * (corner.a - a1))
		if (now > 0) ~= (was > 0) and now ~= was then table.insert(out, between(last, corner, was / (was - now))) end
		if now > 0 then table.insert(out, corner) end
		last, was = corner, now
	end
	return out
end
local function fan(into, shape, from)
	for i = 3, #shape do table.insert(into, { shape[1], shape[i - 1], shape[i], steep = from and from.steep, shade = from and from.shade }) end
end
-- Is a triangle all but edge-on in the drawing? (its corners as they stand on the plane; `flat`: which way the drawing looks) It gets no
-- white rim: that would run down the whole wall of a fin as a bar.
function Cut.steep(p, q, r, flat)
	local across = (q - p):Cross(r - p)
	return across.Magnitude > 0 and math.abs(across:Dot(flat)) < 0.35 * across.Magnitude or nil
end

-- `triangles` less the bite: what stays, the piece that comes off (white rim and all), and the white rim that shows in its place.
function Cut.tear(triangles, bite)
	local stays, off, rim = {}, {}, {}
	for _, triangle in triangles do
		local lowA, highA, lowB, highB = math.huge, -math.huge, math.huge, -math.huge
		for _, c in ipairs(triangle) do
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
			fan(kept, side(slice, ray.far[1], ray.far[2], after.far[1], after.far[2], true), triangle)
			local inside = side(slice, ray.far[1], ray.far[2], after.far[1], after.far[2])
			if #inside < 3 then continue end
			fan(off, inside, triangle)
			if not triangle.steep then fan(rim, side(inside, ray.near[1], ray.near[2], after.near[1], after.near[2], true)) end
		end
		if #off == torn then table.insert(stays, triangle) else table.move(kept, 1, #kept, #stays + 1, stays) end
	end
	return stays, off, rim
end

-- Loose slivers go: torn paper that hangs on to nothing (less than SLIVER of the piece), and white rim with no paper beside it.
-- `held(corner)`, optional: does this corner hang on to paper that isn't in `stays`? `sliver`, optional: another share.
local SLIVER = 0.2
function Cut.tidy(stays, rim, held, sliver)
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
	local size, torn, whole, safe = {}, {}, 0, {}
	for _, t in stays do
		local group, area = top(name(t[1])), (t[2].p - t[1].p):Cross(t[3].p - t[1].p).Magnitude
		size[group] = (size[group] or 0) + area
		whole += area
		torn[group] = torn[group] or t[1].torn or t[2].torn or t[3].torn
		safe[group] = safe[group] or held and (held(t[1]) or held(t[2]) or held(t[3]))
	end
	local function holds(c) -- is this corner on paper that is staying?
		local key = name(c)
		local group = parent[key] and top(key)
		return group and (safe[group] or not (torn[group] and size[group] < whole * (sliver or SLIVER)))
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

-- A plane built of little cubes, to see what still hangs together: Cut.cubes(step), Cut.fill(cubes, each triangle's corners; X = a, Z = b),
-- then Cut.hold(cubes, bites): bites that would leave a piece loose, or on a thread, with all of them gone get smaller until none does.
-- `breathe`, optional: called between rounds.
local MARGIN = 0.2 -- how much more than the bite is taken for gone: what is left between two is a neck, not a thread
local HALF, SIDE = 512, 1024 -- (a cube's name: its three counts in one number)
local NEXT = {}
for x = -1, 1 do for y = -1, 1 do for z = -1, 1 do
	if x ~= 0 or y ~= 0 or z ~= 0 then table.insert(NEXT, (x * SIDE + y) * SIDE + z) end
end end end
function Cut.cubes(step) return { step = step, cells = {} } end
function Cut.fill(cubes, p, q, r)
	local step = cubes.step
	local parts = math.ceil(math.max((q - p).Magnitude, (r - p).Magnitude, (r - q).Magnitude) / step * 1.3)
	for i = 0, parts do
		for k = 0, parts - i do
			local at = parts > 0 and p + (q - p) * (i / parts) + (r - p) * (k / parts) or p
			cubes.cells[((math.round(at.X / step) + HALF) * SIDE + math.round(at.Y / step) + HALF) * SIDE + math.round(at.Z / step) + HALF] = true
		end
	end
end
local function gone(bite, a, b)
	local da, db = a - bite.a, b - bite.b
	local far = da * da + db * db
	if far > (bite.radius + MARGIN) ^ 2 then return false end
	local grown = 1 - MARGIN / bite.radius -- (the bite grown by the margin: the spot drawn in by as much)
	a, b = bite.a + da * grown, bite.b + db * grown
	local is = false
	for i, ray in bite.rays do
		local p, q = ray.far, bite.rays[i % #bite.rays + 1].far
		if (p[2] > b) ~= (q[2] > b) and a < (q[1] - p[1]) * (b - p[2]) / (q[2] - p[2]) + p[1] then is = not is end
	end
	return is
end
local function biggest(cells) -- the biggest lump of cubes that touch
	local seen, best, most = {}, {}, 0
	for start in cells do
		if seen[start] then continue end
		local lump, count, at = { start }, 1, 1
		seen[start] = true
		while lump[at] do
			for _, step in NEXT do
				local near = lump[at] + step
				if cells[near] and not seen[near] then seen[near] = true; count += 1; lump[count] = near end
			end
			at += 1
		end
		if count > most then most, best = count, lump end
	end
	local out = {}
	for _, cell in best do out[cell] = true end
	return out
end
function Cut.hold(cubes, bites, breathe)
	local step, before = cubes.step, biggest(cubes.cells)
	local function spot(cell) return (cell // (SIDE * SIDE) - HALF) * step, (cell % SIDE - HALF) * step end
	for _ = 1, 16 do
		if breathe then breathe() end
		local left = {}
		for cell in before do
			local a, b = spot(cell)
			local out = false
			for _, bite in bites do if gone(bite, a, b) then out = true; break end end
			if not out then left[cell] = true end
		end
		local holds, tight = biggest(left), {}
		for cell in left do
			if holds[cell] then continue end
			local a, b = spot(cell)
			for _, bite in bites do
				if (a - bite.a) ^ 2 + (b - bite.b) ^ 2 < (bite.radius + MARGIN + 2 * step) ^ 2 then tight[bite] = true end
			end
		end
		if not next(tight) then return end
		for bite in tight do
			bite.radius *= 0.86
			for _, ray in bite.rays do
				for _, point in { ray.far, ray.near } do
					point[1], point[2] = bite.a + (point[1] - bite.a) * 0.86, bite.b + (point[2] - bite.b) * 0.86
				end
			end
		end
	end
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
