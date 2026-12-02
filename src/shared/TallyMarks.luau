-- Tally marks (docs/plan/TALLY-MARKS-PLAN.md): 20 strokes in four bundles of five, the fifth across the four, drawn as
-- thin rounded strokes with a slight tilt (Edit test 2026-12-02: real strokes read as tallies, font bars don't).
-- Pencil on the report card's top box (all 20 faint, the ones held filled in); carved into the desk beside the runway.
local TallyMarks = {}

local TILTS = { 3, -2, 2, -3 } -- the four uprights lean a little, as by hand
local LENGTHS = { 1, 0.94, 1.03, 0.97 } -- and aren't quite the same length
local ACROSS = 62 -- the fifth stroke: an upright turned 62 degrees, so it runs up and right at about 28 degrees

-- parent: any GuiObject or SurfaceGui; x, y: the top left of the first bundle; w, h: a bundle; gapX, gapY between
-- bundles; columns: bundles in a row (2: a 2x2 block, 4: one row). carved (optional) = { shadow = Color3, lip = Color3 }:
-- each stroke gets a shadow edge on one side and a lit lip on the other, under it, so it reads as a groove (Reviewer
-- 2026-12-02: one flat colour looked painted on). Returns set(marks, faint): marks held (0-20) drawn solid, the rest
-- at transparency `faint` (1 hides them).
function TallyMarks.new(parent, x, y, w, h, gapX, gapY, columns, colour, carved)
	local thick, pieces = math.max(2, h * 0.1), {}
	local function stroke(name, centre, size, rotation, tint, z)
		local piece = Instance.new("Frame")
		piece.Name, piece.BorderSizePixel, piece.AnchorPoint, piece.ZIndex = name, 0, Vector2.new(0.5, 0.5), z
		piece.Position, piece.Size, piece.Rotation, piece.BackgroundColor3 = centre, size, rotation, tint
		Instance.new("UICorner", piece).CornerRadius = UDim.new(0.5, 0)
		piece.Parent = parent
		return piece
	end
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
		local set = { stroke("Mark" .. i, UDim2.fromOffset(cx, cy), UDim2.fromOffset(size.X, size.Y), rotation, colour, 2) }
		if carved then -- (under every core, so where strokes cross the cores join without a seam)
			local edge = thick * 0.3
			table.insert(set, stroke("Shadow" .. i, UDim2.fromOffset(cx - edge, cy - edge), UDim2.fromOffset(size.X, size.Y), rotation, carved.shadow, 1))
			table.insert(set, stroke("Lip" .. i, UDim2.fromOffset(cx + edge, cy + edge), UDim2.fromOffset(size.X, size.Y), rotation, carved.lip, 1))
		end
		pieces[i] = set
	end
	return function(marks, faint)
		for i, set in pieces do
			for _, piece in set do piece.BackgroundTransparency = i <= marks and 0 or faint end
		end
	end, pieces -- (pieces[i]: mark i's frames, for a caller that fills one in)
end

return TallyMarks
