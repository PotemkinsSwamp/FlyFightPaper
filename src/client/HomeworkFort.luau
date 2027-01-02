-- Homework Turn-In: each free desk made into its team's fort (picture .planning/modes-fix/fort/fort.png, Alan 2027-01-02): two toilet-roll
-- towers with pennants, a low wall of toy bricks, the hangars barred with crossed rulers, and a giant pencil stuck in clay as the flagpole.
-- A homework handed in climbs it and stays up until the next one. Plain parts on this screen only; nothing here is solid. DayAir makes them.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Equipment = Root:WaitForChild("Assets"):WaitForChild("EquipmentParts")
local Light = require(script.Parent.LightMode)
local PaperUI = require(script.Parent.PaperUI)
local TornPaper = require(script.Parent.TornPaper)
local Audio = require(script.Parent.Audio)

local Fort = {}
Fort.__index = Fort

local V, A = Vector3.new, CFrame.Angles
local WHITE, KRAFT, HOLE = Color3.fromRGB(250, 248, 242), Color3.fromRGB(205, 168, 122), Color3.fromRGB(70, 48, 34)
local WOOD, STEEL, ROPE = Color3.fromRGB(216, 172, 112), Color3.fromRGB(176, 180, 186), Color3.fromRGB(226, 214, 188)
local TOP = 6 -- the desk's top over its part's middle; its front edge is at -115, its hangars' fronts at 39
local UP = CFrame.Angles(0, 0, math.pi / 2) -- a cylinder stood up
local POLE = V(0, 0, 24) -- the pencil's foot, before the two hangars
local TALL = 150
local LOW, HIGH = 34, 116 -- the flag's middle at the foot of the pole and at the top
local FLAG, CLIMB = 3.3, 3.5 -- times the size of the homework as it is flown; seconds to the top

-- desk: where the free desk's part stands (front -Z); models: the homework's own slices (DayParts), or nil.
function Fort.new(parent, desk, colour, models)
	local self = setmetatable({ desk = desk, slices = {}, parts = {}, folder = Instance.new("Folder") }, Fort)
	self.folder.Name, self.folder.Parent = "Fort", parent
	local low = Light.on()
	local function put(part, rel, tint)
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow, part.Massless = true, false, false, false, false, true
		if tint then part.Color = tint end
		part.CFrame, part.Parent = desk * CFrame.new(0, TOP, 0) * rel, self.folder
		return part
	end
	local function box(size, rel, tint)
		local part = Instance.new("Part")
		part.Size, part.Material = size, Enum.Material.SmoothPlastic
		return put(part, rel, tint)
	end
	local function round(width, high, rel, tint)
		local part = Instance.new("Part")
		part.Shape, part.Size, part.Material = Enum.PartType.Cylinder, V(high, width, width), Enum.Material.SmoothPlastic
		return put(part, rel * UP, tint)
	end
	local function ball(size, rel, tint)
		local part = Instance.new("Part")
		part.Shape, part.Size, part.Material = Enum.PartType.Ball, V(size, size, size), Enum.Material.SmoothPlastic
		return put(part, rel, tint)
	end

	for _, side in { -1, 1 } do
		-- A tower: the cardboard roll, its dark hole, teeth round the rim, two crayon lines, a crayon window and a pennant.
		local at = CFrame.new(side * 86, 0, -100)
		round(27, 44, at * CFrame.new(0, 22, 0), KRAFT)
		round(21, 0.6, at * CFrame.new(0, 44.1, 0), HOLE)
		for i = 0, 7 do box(V(6, 6, 3), at * A(0, i * math.pi / 4, 0) * CFrame.new(0, 47, 12), KRAFT) end
		for _, y in { 9, 37 } do round(27.5, 1, at * CFrame.new(0, y, 0), colour) end
		local window = at * CFrame.new(0, 22, -13.4)
		box(V(9, 1.1, 1), window * CFrame.new(0, -7, 0), colour)
		for _, x in { -4, 0, 4 } do box(V(1.1, x == 0 and 15 or 11, 1), window * CFrame.new(x, x == 0 and 1 or -1.5, 0), colour) end
		for _, turn in { -1, 1 } do box(V(6.4, 1.1, 1), window * CFrame.new(turn * 2.2, 6.4, 0) * A(0, 0, -turn * 0.72), colour) end
		box(V(9, 1.1, 1), window, colour)
		round(1.6, 34, at * CFrame.new(0, 60, 0), WOOD)
		for _, half in { -1, 1 } do -- (two wedges, thick at the pole)
			local wedge = Instance.new("WedgePart")
			wedge.Size, wedge.Material = V(0.8, 6, 20), Enum.Material.SmoothPlastic
			put(wedge, at * CFrame.new(10.5, 70 + half * 3, 0) * A(0, -math.pi / 2, 0) * A(0, 0, half == -1 and math.pi or 0), colour)
		end
		-- Its hangar, barred: two wooden rulers crossed, bolted at their ends.
		for i, lean in { 0.42, -0.42 } do
			local bar = CFrame.new(side * 48, 22, 36.5 - i * 2.1) * A(0, 0, lean)
			box(V(86, 9.3, 2), bar, WOOD)
			for _, tip in { -38, 38 } do round(4, 1.4, bar * CFrame.new(tip, 0, -1) * A(math.pi / 2, 0, 0), STEEL) end
			if not low then for tick = -6, 6 do box(V(0.7, tick % 2 == 0 and 4 or 2.6, 0.3), bar * CFrame.new(tick * 5, tick % 2 == 0 and 2.6 or 3.3, -1.1), HOLE) end end
		end
	end
	-- The wall between the towers: bricks end to end, every second one of the upper row missing.
	for i = 1, 12 do
		local x = (i - 6.5) * 12
		for row = 0, i % 2 do
			local tint = (i // 2 + row) % 2 == 0 and colour or WHITE
			box(V(11.7, 8.6, 11), CFrame.new(x, 4.4 + row * 8.8, -104), tint)
			if not low then for _, dx in { -3, 3 } do round(4, 1.6, CFrame.new(x + dx, 9.4 + row * 8.8, -104), tint) end end
		end
	end
	-- Crayon all along the desk's edge.
	for _, side in { -1, 1 } do
		box(V(196, 0.5, 2.4), CFrame.new(0, 0.2, side * 111), colour)
		box(V(2.4, 0.5, 222), CFrame.new(side * 97, 0.2, 0), colour)
	end
	-- The pencil in its clay, and its rope.
	local foot = CFrame.new(POLE)
	for _, lump in { { 30, 0, 2, 0 }, { 20, 11, 1, -6 }, { 18, -11, 1, -5 }, { 17, 2, 2, -13 }, { 16, 9, 2, 9 } } do ball(lump[1], foot * CFrame.new(lump[2], lump[3], lump[4]), colour) end
	local pencil = Equipment.ammo_pencil:Clone()
	pencil:ClearAllChildren()
	pencil.Transparency = 0
	pencil.Size *= TALL / pencil.Size.Z
	put(pencil, foot * CFrame.new(0, TALL / 2 - 4, 0) * A(-math.pi / 2, 0, 0))
	round(0.9, TALL - 26, foot * CFrame.new(10, TALL / 2 + 6, 0), ROPE)
	-- The homework that flies from it, its two clothespins first.
	local n = models and 6 or 1
	local long = 26 * FLAG / n
	for i = 1, n do
		local slice = models and models["slice" .. i]:Clone() or Instance.new("Part")
		slice.Size = models and slice.Size * V(FLAG * 1.07, FLAG, FLAG) or V(long, 16 * FLAG, 0.6)
		self.slices[i] = { part = put(slice, foot), x = 13 + (i - 0.5) * long }
	end
	self.pins = {}
	for i, y in { 0.36, -0.36 } do self.pins[i] = { part = box(V(9, 3, 3), foot, WOOD), y = y * 16 * FLAG } end
	self.shown, self.risen = true, 0
	self:hide()

	-- The mark over it: whose it is, in words and a castle (never colour alone).
	local mark = Instance.new("BillboardGui")
	mark.Size, mark.AlwaysOnTop, mark.LightInfluence, mark.MaxDistance = UDim2.fromOffset(230, 112), true, 0, math.huge
	mark.Adornee, mark.StudsOffsetWorldSpace, mark.Parent = pencil, V(0, 105, 0), self.folder
	self.mark, self.colour = mark, colour
	local strip = Instance.new("Frame")
	strip.BackgroundTransparency, strip.Position, strip.Size, strip.Parent = 1, UDim2.fromOffset(0, 58), UDim2.fromOffset(230, 54), mark
	TornPaper.dress(strip, "row", 1)
	self.words = PaperUI.words(strip, "Words", "", 12, 5, 206, 44, 40)
	self.words.TextXAlignment, self.words.ZIndex = Enum.TextXAlignment.Center, 5
	-- (the castle out of paper squares: body, three teeth, the gate)
	for _, piece in { { 83, 24, 64, 40 }, { 79, 10, 16, 18 }, { 107, 10, 16, 18 }, { 135, 10, 16, 18 } } do
		local block = Instance.new("Frame")
		block.BorderSizePixel, block.BackgroundColor3, block.Position, block.Size, block.Parent = 0, colour, UDim2.fromOffset(piece[1], piece[2]), UDim2.fromOffset(piece[3], piece[4]), mark
		local edge = Instance.new("UIStroke", block)
		edge.Thickness, edge.Color = 3, PaperUI.INK
	end
	for i, piece in { { 83, 24, 64, 36 }, { 103, 40, 24, 24 } } do -- (the body again, over the teeth's edges; the gate)
		local block = Instance.new("Frame")
		block.BorderSizePixel, block.BackgroundColor3, block.ZIndex = 0, i == 1 and colour or PaperUI.INK, 2
		block.Position, block.Size, block.Parent = UDim2.fromOffset(piece[1], piece[2]), UDim2.fromOffset(piece[3], piece[4]), mark
		if i == 2 then Instance.new("UICorner", block).CornerRadius = UDim.new(0.45, 0) end
	end
	return self
end

function Fort:name(own)
	local text = own and "BRING IT HERE" or "ENEMY FORT"
	if self.words.Text ~= text then self.words.Text = text end
end

function Fort:hide()
	if not self.shown then return end
	self.shown = false
	for _, list in { self.slices, self.pins } do for _, each in list do each.part.LocalTransparencyModifier = 1 end end
end
-- A homework was handed in here: it climbs the pencil.
function Fort:raise(now)
	self.shown, self.raisedAt = true, now
	for _, list in { self.slices, self.pins } do for _, each in list do each.part.LocalTransparencyModifier = 0 end end
	Audio.play("reactFold", self.desk.Position + V(0, 60, 0), 900)
end
-- Each frame (DayAir): `move` takes a part and where it goes.
function Fort:step(now, move)
	if not self.shown then return end
	local share = math.clamp((now - self.raisedAt) / CLIMB, 0, 1)
	share = share * share * (3 - 2 * share)
	local hung = self.desk * CFrame.new(0, TOP, 0) * CFrame.new(POLE) * CFrame.new(0, LOW + (HIGH - LOW) * share, 0)
	for i, slice in self.slices do
		local at = now * 2.6 - i * 0.9 -- a wave along it, bigger towards the free end; each slice leans the way the wave goes there
		move(slice.part, hung * CFrame.new(slice.x, 0, math.sin(at) * 0.9 * i) * A(0, math.cos(at) * 0.057 * i - math.sin(at) * 0.063, 0))
	end
	for _, pin in self.pins do move(pin.part, hung * CFrame.new(11.5, pin.y, 0)) end
end

return Fort
