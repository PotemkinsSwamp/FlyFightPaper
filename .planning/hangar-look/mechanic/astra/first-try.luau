-- The helper every piece is made with:
local function part(parent, name, size, cf, colour, shape, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cf, colour, material or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = parent
	return p
end

local OUT = CFrame.Angles(0, math.rad(90), 0)

-- The refused first try:
-- The peg doll: `tall` studs to the top of his head, his feet on `at`, facing its look. Blue overalls and a red shirt
-- painted on a wooden peg, a round wooden head with a cap, dot eyes, pink cheeks and a smile, a card wrench in his raised left hand.
-- Returns the wrench arm (a model) and armAt(degrees): its place with the arm swung that far up from hanging.
local function mechanic(parent, at, tall)
	local H = tall
	local round, ball = Enum.PartType.Cylinder, Enum.PartType.Ball
	local UP = CFrame.Angles(0, 0, math.rad(90)) -- (a cylinder part's axis is its X: this stands it up)
	local function put(into, name, size, where, colour, shape, material)
		local p = part(into, name, size * H, where, colour, shape, material)
		p.CastShadow = true
		return p
	end
	local function on(x, y, z) return at * CFrame.new(x * H, y * H, z * H) end -- (his front is -z)
	local wood = Enum.Material.SmoothPlastic -- (Roblox's Wood grain reads as sandpaper at a toy's size: varnished instead)
	put(parent, "Foot", Vector3.new(0.05, 0.46, 0.46), on(0, 0.025, 0) * UP, DENIM:Lerp(Color3.new(0, 0, 0), 0.25), round)
	put(parent, "Legs", Vector3.new(0.3, 0.42, 0.42), on(0, 0.15, 0) * UP, DENIM, round)
	put(parent, "Body", Vector3.new(0.24, 0.4, 0.4), on(0, 0.42, 0) * UP, SHIRT, round)
	put(parent, "Shoulders", Vector3.one * 0.4, on(0, 0.52, 0), SHIRT, ball)
	put(parent, "Head", Vector3.one * 0.4, on(0, 0.8, 0), WOOD, ball, wood)
	put(parent, "Bib", Vector3.new(0.2, 0.17, 0.05), on(0, 0.375, -0.185), DENIM)
	put(parent, "Pocket", Vector3.new(0.09, 0.06, 0.012), on(0, 0.36, -0.212), DENIM:Lerp(Color3.new(1, 1, 1), 0.22))
	for _, s in { -1, 1 } do
		put(parent, "Strap", Vector3.new(0.04, 0.16, 0.05), on(s * 0.075, 0.53, -0.172), DENIM)
		put(parent, "Button", Vector3.one * 0.04, on(s * 0.075, 0.445, -0.212), YELLOW, ball)
	end
	-- The cap: a squashed ball over the top of the head, a round brim out the front, a button on top.
	local cap = put(parent, "Cap", Vector3.new(0.46, 0.24, 0.46), on(0, 0.92, 0), DENIM)
	local squash = Instance.new("SpecialMesh")
	squash.MeshType, squash.Parent = Enum.MeshType.Sphere, cap
	put(parent, "Brim", Vector3.new(0.03, 0.3, 0.3), on(0, 0.868, -0.17) * CFrame.Angles(math.rad(-8), 0, 0) * UP, DENIM:Lerp(Color3.new(0, 0, 0), 0.2), round)
	put(parent, "CapButton", Vector3.one * 0.06, on(0, 1.04, 0), DENIM:Lerp(Color3.new(0, 0, 0), 0.2), ball)
	-- The face, on the head's ball: `yaw` degrees round from straight ahead, `pitch` up, `deep` from the head's middle.
	local function face(yaw, pitch, deep)
		local a, b = math.rad(yaw), math.rad(pitch)
		return on(math.sin(a) * math.cos(b) * deep, 0.8 + math.sin(b) * deep, -math.cos(a) * math.cos(b) * deep)
	end
	for _, s in { -1, 1 } do
		put(parent, "Eye", Vector3.one * 0.05, face(s * 17, -3, 0.19), PaperUI.INK, ball)
		put(parent, "Cheek", Vector3.one * 0.075, face(s * 34, -17, 0.172), CHEEK, ball)
	end
	for k = -5, 5 do
		local yaw = k * 2.8
		put(parent, "Smile", Vector3.one * 0.022, face(yaw, -15 - 7 * (1 - (k / 5) ^ 2), 0.195), PaperUI.INK, ball)
	end
	-- Arms, each built hanging from its shoulder (his right is +x) and swung up about it: the right a little out, the left
	-- high with the wrench.
	local function arm(side, degrees)
		local model = Instance.new("Model")
		model.Name = side < 0 and "WrenchArm" or "Arm"
		local function armAt(angle) return on(side * 0.19, 0.5, 0) * CFrame.Angles(0, 0, math.rad(side * angle)) end
		local base = armAt(degrees)
		local function hang(x, y) return base * CFrame.new(x * H, y * H, 0) end
		put(model, "Arm", Vector3.new(0.2, 0.085, 0.085), hang(0, -0.1) * UP, SHIRT, round)
		put(model, "Hand", Vector3.one * 0.11, hang(0, -0.22), WOOD, ball, wood)
		if side < 0 then
			put(model, "WrenchHandle", Vector3.new(0.065, 0.44, 0.036), hang(0, -0.38), STEEL)
			put(model, "WrenchEnd", Vector3.new(0.036, 0.13, 0.13), hang(0, -0.15) * OUT, STEEL, round)
			put(model, "WrenchJaw", Vector3.new(0.19, 0.065, 0.036), hang(0, -0.62), STEEL)
			for _, s in { -1, 1 } do put(model, "WrenchProng", Vector3.new(0.056, 0.1, 0.036), hang(s * 0.067, -0.7), STEEL) end
		end
		model.WorldPivot = base
		model.Parent = parent
		return model, armAt
	end
	arm(1, 16)
	return arm(-1, WRENCH_UP)
end

