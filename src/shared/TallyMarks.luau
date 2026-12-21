-- Tally marks (docs/plan/TALLY-MARKS-PLAN.md): 20 strokes in four bundles of five, the fifth across the four, drawn as
-- thin rounded strokes with a slight tilt (Edit test 2026-12-02: real strokes read as tallies, font bars don't).
-- Pencil on the report card's top box (all 20 faint, the ones held filled in); carved into the desk beside the runway.
local TallyMarks = {}

local TILTS = { 3, -2, 2, -3 } -- the four uprights lean a little, as by hand
local LENGTHS = { 1, 0.94, 1.03, 0.97 } -- and aren't quite the same length
local ACROSS = 62 -- the fifth stroke: an upright turned 62 degrees, so it runs up and right at about 28 degrees

local function stroke(parent, name, centre, size, rotation, tint, z)
	local piece = Instance.new("Frame")
	piece.Name, piece.BorderSizePixel, piece.AnchorPoint, piece.ZIndex = name, 0, Vector2.new(0.5, 0.5), z
	piece.Position, piece.Size, piece.Rotation, piece.BackgroundColor3 = centre, size, rotation, tint
	Instance.new("UICorner", piece).CornerRadius = UDim.new(0.5, 0)
	piece.Parent = parent
	return piece
end

-- parent: any GuiObject or SurfaceGui; x, y: the top left of the first bundle; w, h: a bundle; gapX, gapY between
-- bundles; columns: bundles in a row (2: a 2x2 block, 4: one row). Returns set(marks, faint): marks held (0-20) drawn
-- solid, the rest at transparency `faint` (1 hides them).
function TallyMarks.new(parent, x, y, w, h, gapX, gapY, columns, colour)
	local thick, pieces = math.max(2, h * 0.1), {}
	for i = 1, 20 do
		local bundle, k = (i - 1) // 5, (i - 1) % 5 + 1
		local bx = x + bundle % columns * (w + gapX)
		local by = y + bundle // columns * (h + gapY)
		local cx, cy, size, rotation
		if k < 5 then
			cx, cy = bx + w * (0.14 + (k - 1) * 0.22), by + h / 2
			size, rotation = Vector2.new(thick, h * LENGTHS[k]), TILTS[k]
		else
			cx, cy = bx + w * 0.47, by + h * 0.52
			size, rotation = Vector2.new(thick, w * 0.95 / math.sin(math.rad(ACROSS))), ACROSS
		end
		pieces[i] = { stroke(parent, "Mark" .. i, UDim2.fromOffset(cx, cy), UDim2.fromOffset(size.X, size.Y), rotation, colour, 2) }
	end
	return function(marks, faint)
		for i, set in pieces do
			for _, piece in set do piece.BackgroundTransparency = i <= marks and 0 or faint end
		end
	end, pieces -- (pieces[i]: mark i's frames, for a caller that fills one in)
end

-- Scratched into a desk top (Alan 2026-12-02: only the marks held, rough, at uneven angles; the neat set looked
-- printed). parent: a SurfaceGui; w, h: its canvas in pixels; seed: the desk's own scratches. Every stroke gets its own
-- angle, length and a kink partway, and every bundle its own slant and height; mark i always lands the same way, so
-- earning one adds a stroke and moves nothing. Each piece is a cut: a greyed floor, the shadowed wall as a dark line
-- inside it, a lit lip outside the other side (Reviewer 2026-12-02: one flat colour looked painted on; a dark fill
-- with the shadow outside looked like sticks lying on the desk). wood: the desk's colour. plain: the same scratches from far away, one stroke each in
-- the colour a cut's dark and lit sides blur to (client/BoardDetail). Returns set(marks), and a scratch's width (pixels).
function TallyMarks.carve(parent, w, h, seed, wood, plain)
	local floor = wood:Lerp(Color3.new(0.38, 0.28, 0.2), 0.6)
	local shadow = wood:Lerp(Color3.new(0.1, 0.05, 0.02), 0.8)
	local lip = wood:Lerp(Color3.new(1, 1, 1), 0.5)
	local THIN = 0.8 -- (a plain stroke's width against the cut's: the dark side reads, so it is thinner and darker than the whole)
	local function blur(part) return math.clamp(wood[part] + (0.5 * (shadow[part] - wood[part]) + 0.5 * (floor[part] - wood[part]) + 0.3 * (lip[part] - wood[part])) / THIN, 0, 1) end
	local blurred = Color3.new(blur("R"), blur("G"), blur("B"))
	-- two bundles a row, two rows, as on the report card: big enough to read from across the room
	local bw = w / 3.2 -- a bundle's width; most of another between the two in a row, so the fives read apart
	local gap, tall = bw * 0.7, h / 2 * 0.72
	local thick = tall * 0.06
	local pieces = {}
	local function scratch(set, from, angle, length, width, rng)
		-- two pieces with a kink between them, the second a little thinner: a point dragged by hand
		local split, kink = rng:NextNumber(0.4, 0.65), rng:NextNumber(-6, 6)
		local start = from
		for part, piece in { { split, 0 }, { 1 - split, kink } } do
			local bend = angle + piece[2]
			local dir, len = Vector2.new(math.sin(math.rad(bend)), -math.cos(math.rad(bend))), length * piece[1]
			local mid = from + dir * len / 2
			local wide = width * (part == 1 and 1 or rng:NextNumber(0.75, 0.9))
			local inset, edge = wide * 0.22, wide * 0.3
			if plain then from += dir * len continue end
			table.insert(set, stroke(parent, "Shadow", UDim2.fromOffset(mid.X - inset, mid.Y - inset), UDim2.fromOffset(wide * 0.5, len + wide * 0.5), bend, shadow, 3))
			table.insert(set, stroke(parent, "Mark", UDim2.fromOffset(mid.X, mid.Y), UDim2.fromOffset(wide, len + wide), bend, floor, 2))
			table.insert(set, stroke(parent, "Lip", UDim2.fromOffset(mid.X + edge, mid.Y + edge), UDim2.fromOffset(wide, len + wide), bend, lip, 1))
			from += dir * len
		end
		if not plain then return end
		local way, mid = from - start, (start + from) / 2
		local one = stroke(parent, "Mark", UDim2.fromOffset(mid.X, mid.Y), UDim2.fromOffset(width * THIN, way.Magnitude + width), math.deg(math.atan2(way.X, -way.Y)), blurred, 2)
		one:ClearAllChildren() -- (no rounded ends)
		table.insert(set, one)
	end
	for i = 1, 20 do
		local bundle, k = (i - 1) // 5, (i - 1) % 5 + 1
		local brng = Random.new(seed * 31 + bundle) -- the bundle's slant and place: the same for its five strokes
		local slant = brng:NextNumber(-7, 7)
		local origin = Vector2.new(bw * 0.3 + bundle % 2 * (bw + gap) + brng:NextNumber(-0.12, 0.12) * bw,
			h * (0.25 + bundle // 2 * 0.5) + brng:NextNumber(-0.05, 0.05) * h)
		local rng = Random.new(seed * 977 + i)
		local s, c = math.sin(math.rad(slant)), math.cos(math.rad(slant))
		local function place(p) return origin + Vector2.new(p.X * c - p.Y * s, p.X * s + p.Y * c) end -- turn by the slant
		local set = {}
		if k < 5 then
			local length = tall * rng:NextNumber(0.78, 1.12)
			local foot = place(Vector2.new(bw * ((k - 1) * 0.27 + rng:NextNumber(-0.05, 0.05)), length / 2 + rng:NextNumber(-0.08, 0.08) * tall))
			scratch(set, foot, slant + rng:NextNumber(-6, 6), length, thick * rng:NextNumber(0.85, 1.2), rng)
		else -- across the four, low left to high right, each at its own angle and overshoot
			local angle = slant + rng:NextNumber(52, 68)
			local length = bw * rng:NextNumber(1.1, 1.3) / math.sin(math.rad(angle - slant)) -- past both ends
			local a = math.rad(angle)
			local centre = place(Vector2.new(bw * 0.42 + rng:NextNumber(-0.04, 0.04) * bw, rng:NextNumber(-0.1, 0.1) * tall))
			scratch(set, centre - Vector2.new(math.sin(a), -math.cos(a)) * length / 2, angle, length, thick * rng:NextNumber(0.9, 1.2), rng)
		end
		pieces[i] = set
	end
	return function(marks)
		for i, set in pieces do
			for _, piece in set do piece.Visible = i <= marks end
		end
	end, thick
end

return TallyMarks
