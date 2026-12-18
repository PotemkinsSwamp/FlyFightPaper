local DENIM = Color3.fromRGB(52, 98, 190)
local PEAK = Color3.fromRGB(42, 80, 161)
local SHIRT = Color3.fromRGB(255, 228, 165)
local WOOD = Color3.fromRGB(233, 192, 140)
local SOLE = Color3.fromRGB(178, 117, 65)
local CHEEK = Color3.fromRGB(236, 138, 128)
local YELLOW = Color3.fromRGB(240, 185, 30)
local STEEL = Color3.fromRGB(142, 148, 160)
local BARE = Color3.fromRGB(246, 202, 139)
local EDGE = Color3.fromRGB(193, 133, 79)
local FADED = Color3.fromRGB(91, 137, 211)
local PIT = Color3.fromRGB(151, 94, 48)

-- tall is sole to bare crown. Feet on at, facing -Z, his own right is +X.
-- Returns the wrench arm and its shoulder frame for any angle up from hanging.
local function mechanic(parent, at, tall)
	local V, turn, rad = Vector3.new, CFrame.Angles, math.rad
	local round, ball = Enum.PartType.Cylinder, Enum.PartType.Ball
	local up = turn(0, 0, rad(90))
	local function offset(x, y, z)
		return CFrame.new(x * tall, y * tall, z * tall)
	end
	local function put(into, name, size, frame, colour, shape)
		local paint = colour == PaperUI.INK or colour == CHEEK or colour == YELLOW
		local p = part(into, name, size * tall, frame, colour, shape,
			paint and Enum.Material.SmoothPlastic or Enum.Material.Wood)
		p.CastShadow = true
		return p
	end
	local function oval(name, size, frame, colour, into)
		local p = put(into or parent, name, size, frame, colour)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	end

	-- Surface frames point out along -Z. Sink each patch through the paint,
	-- leaving just its outer cap visible. Heights are fractions of tall.
	local function rub(into, name, surface, roll, width, height, colour, lift, depth)
		local thick = depth or 0.024
		oval(name, V(width, height, thick),
			surface * offset(0, 0, thick / 2 - lift) * turn(0, 0, rad(roll)), colour, into)
	end
	-- A clipped edge for flakes where the finish has broken away. The
	-- wedge is laid on its side, with its triangular face flush to the mark.
	local function flake(into, name, surface, roll, width, height, colour, corner)
		local flat = surface * offset(0, 0, 0.004) * turn(0, 0, rad(roll))
		put(into, name, V(0.012, height, width), flat * turn(0, rad(corner * 90), 0),
			colour, Enum.PartType.Wedge)
	end
	-- Use the ellipsoid's normal, not its centre line, even at the thin bill.
	local function skin(frame, rx, ry, rz, yaw, pitch)
		local a, b = rad(yaw), rad(pitch)
		local x, y, z = -math.sin(a) * math.cos(b), math.sin(b), -math.cos(a) * math.cos(b)
		local point = V(rx * x, ry * y, rz * z) * tall
		return frame * CFrame.lookAt(point, point + V(x / rx, y / ry, z / rz))
	end

	-- The outer edges of inclined cylinders form the taper. Their angled
	-- ends stay inside the sole and the rounded top of the trousers.
	put(parent, "Sole", V(0.041, 0.508, 0.508), at * offset(0, 0.0205, 0) * up, SOLE, round)
	oval("Waist", V(0.443, 0.103, 0.443), at * offset(0, 0.329, 0), DENIM)
	for i = 0, 19 do
		local spoke = at * turn(0, rad(18 * i), 0)
		put(parent, "Trousers", V(0.288, 0.320, 0.320),
			spoke * offset(0, 0.164, -0.076) * turn(rad(6.6), 0, 0) * up, DENIM, round)
	end

	local function rim(angle, y)
		return at * turn(0, rad(angle), 0) * offset(0, y, -0.254)
	end
	local function leg(angle, h, around)
		return at * turn(0, rad(angle), 0) * offset(0, 0.164, -0.076)
			* turn(rad(6.6), rad(around or 0), 0) * offset(0, h, -0.160)
	end
	-- A knock across the joint, a smaller scrape opposite and a heel strike.
	rub(parent, "RimChip", rim(36, 0.033), -6, 0.073, 0.030, BARE, 0.0027, 0.033)
	flake(parent, "RimChip", rim(41, 0.031), 177, 0.023, 0.017, BARE, -1)
	flake(parent, "HemChip", leg(36, -0.133), 1, 0.045, 0.022, BARE, 1)
	rub(parent, "HemChip", leg(36, -0.128, -4), -24, 0.034, 0.021, BARE, 0.0026)
	rub(parent, "RimChip", rim(-24, 0.014), 9, 0.052, 0.019, BARE, 0.0022)
	flake(parent, "RimChip", rim(-28, 0.018), -24, 0.019, 0.013, BARE, -1)
	rub(parent, "RimChip", rim(166, 0.032), 5, 0.066, 0.029, BARE, 0.0025)
	flake(parent, "HemChip", leg(162, -0.134), 0, 0.044, 0.020, BARE, -1)
	rub(parent, "HemChip", leg(162, -0.116, 5), 29, 0.035, 0.018, EDGE, 0.0022)
	rub(parent, "DenimRub", leg(54, 0.006), 32, 0.088, 0.028, FADED, 0.0019)
	rub(parent, "DenimRub", leg(54, -0.020, 4), 30, 0.053, 0.016, FADED, 0.0018)
	rub(parent, "DenimRub", leg(-36, -0.072), -17, 0.047, 0.018, FADED, 0.0023)
	rub(parent, "DenimRub", leg(-144, 0.043), -28, 0.085, 0.035, FADED, 0.0020)
	rub(parent, "DenimRub", leg(-144, 0.014, -3), -23, 0.043, 0.014, FADED, 0.0022)

	-- The shirt and both straps have the same horizontal axis. Each strap is
	-- one continuous rim, with the lower arc inside the waist.
	local shoulder = at * offset(0, 0.447, 0)
	put(parent, "Shirt", V(0.246, 0.318, 0.318), shoulder, SHIRT, round)
	for s = -1, 1, 2 do
		oval("Shoulder", V(0.170, 0.317, 0.317), shoulder * offset(s * 0.117, 0, 0), SHIRT)
		put(parent, "Strap", V(0.052, 0.336, 0.336), shoulder * offset(s * 0.100, 0, 0), DENIM, round)
	end

	local bib = at * offset(0, 0.394, -0.137) * turn(rad(6), 0, 0)
	put(parent, "Bib", V(0.242, 0.150, 0.073), bib, DENIM)
	for s = -1, 1, 2 do
		oval("Button", V(0.055, 0.055, 0.029), bib * offset(s * 0.100, 0.042, -0.040), YELLOW)
	end
	-- A pale bound edge around the rounded patch pocket.
	local pocket = at * offset(0, 0.257, -0.211) * turn(rad(7.8), 0, 0)
	put(parent, "Binding", V(0.172, 0.104, 0.038), pocket * offset(0, 0.049, 0.004), SHIRT)
	put(parent, "BindingCurve", V(0.034, 0.172, 0.172), pocket * OUT, SHIRT, round)
	put(parent, "Pocket", V(0.144, 0.092, 0.024), pocket * offset(0, 0.041, -0.009), DENIM)
	put(parent, "PocketCurve", V(0.031, 0.144, 0.144), pocket * offset(0, 0, -0.008) * OUT, DENIM, round)
	rub(parent, "PocketChip", pocket * offset(-0.072, 0.087, -0.015), -42, 0.029, 0.020, EDGE, 0.0030, 0.016)
	flake(parent, "PocketChip", pocket * offset(-0.059, 0.076, -0.021), 180, 0.026, 0.022, BARE, 1)
	rub(parent, "PocketChip", pocket * offset(-0.062, 0.073, -0.021), -39, 0.029, 0.021, BARE, 0.0029, 0.017)

	local head = at * offset(0, 0.783, 0) * turn(0, rad(9), rad(-3))
	put(parent, "Head", V(0.434, 0.434, 0.434), head, WOOD, ball)
	-- The local -Z of each stamp points out along a radius of the head.
	local function face(yaw, pitch, radius)
		return head * turn(0, rad(yaw), 0) * turn(rad(pitch), 0, 0) * offset(0, 0, -radius)
	end
	for s = -1, 1, 2 do
		oval("Eye", V(0.042, 0.065, 0.017), face(s * 21, -1, 0.216), PaperUI.INK)
		oval("Cheek", V(0.069, 0.044, 0.015), face(s * 36, -14, 0.215), CHEEK)
	end
	-- Round-ended ink strokes along a smile on the sphere.
	local previous
	for i = -3, 3 do
		local t = i / 3
		local dot = face(t * 14, -23 + 9 * t * t, 0.216)
		put(parent, "Smile", V(0.018, 0.018, 0.018), dot, PaperUI.INK, ball)
		if previous then
			local a, b = previous.Position, dot.Position
			local stroke = CFrame.lookAt((a + b) / 2, b, at.UpVector) * OUT
			put(parent, "Smile", V((a - b).Magnitude / tall, 0.018, 0.018), stroke, PaperUI.INK, round)
		end
		previous = dot
	end

	local cap = head * turn(rad(8), 0, rad(-5))
	oval("Crown", V(0.487, 0.371, 0.478), cap * offset(0, 0.103, 0.012), DENIM)
	oval("Peak", V(0.471, 0.064, 0.348), cap * offset(0, 0.052, -0.133), PEAK)

	local function crown(yaw, pitch)
		return skin(cap * offset(0, 0.103, 0.012), 0.2435, 0.1855, 0.239, yaw, pitch)
	end
	local function peak(yaw, pitch)
		return skin(cap * offset(0, 0.052, -0.133), 0.2355, 0.032, 0.174, yaw, pitch)
	end
	rub(parent, "BillChip", peak(-19, 0), 1, 0.065, 0.020, BARE, 0.0021, 0.030)
	rub(parent, "BillChip", peak(-16, -22), -14, 0.039, 0.017, BARE, 0.0019, 0.018)
	rub(parent, "BillChip", peak(-25, 2), -12, 0.025, 0.015, EDGE, 0.0020, 0.021)
	rub(parent, "BillChip", peak(25, -6), -6, 0.041, 0.017, BARE, 0.0020, 0.025)
	rub(parent, "CapChip", crown(68, -9), 23, 0.062, 0.028, EDGE, 0.0023)
	flake(parent, "CapChip", crown(67, -8), 23, 0.031, 0.016, BARE, -1)
	rub(parent, "CapChip", crown(71, -12), 44, 0.030, 0.017, BARE, 0.0028)
	rub(parent, "CapChip", crown(-151, -16), -9, 0.073, 0.024, BARE, 0.0024)
	flake(parent, "CapChip", crown(-155, -13), -34, 0.026, 0.017, BARE, 1)
	rub(parent, "CapRub", crown(26, 24), 24, 0.086, 0.028, FADED, 0.0019)
	rub(parent, "CapRub", crown(21, 30), 25, 0.054, 0.016, FADED, 0.0018)

	local function arm(side, degrees)
		local model = Instance.new("Model")
		model.Name = side < 0 and "WrenchArm" or "Arm"
		local joint = at * offset(side * 0.178, 0.499, 0) * turn(0, rad(side * 13), 0)
		local function armAt(angle)
			return joint * turn(0, 0, rad(side * angle))
		end
		local base = armAt(degrees)
		put(model, "ShoulderJoint", V(0.105, 0.105, 0.105), base, WOOD, ball)
		put(model, "Arm", V(0.208, 0.105, 0.105), base * offset(0, -0.104, 0) * up, WOOD, round)
		local hand = base * offset(0, -0.208, 0)
		put(model, "Hand", V(0.113, 0.113, 0.113), hand, WOOD, ball)
		local function knuckle(yaw, pitch)
			return skin(hand * turn(0, 0, rad(-side * degrees)), 0.0565, 0.0565, 0.0565, yaw, pitch)
		end
		if side < 0 then
			-- Two compressed spots in a worn patch. Offset the dark centres
			-- towards the top of each light lip to suggest a dent in the grain.
			rub(model, "GripChip", knuckle(74, -8), 67, 0.035, 0.019, EDGE, 0.0021, 0.019)
			rub(model, "GripChip", knuckle(72, 1), 56, 0.030, 0.018, BARE, 0.0028, 0.016)
			rub(model, "ToothLip", knuckle(44, 6), 31, 0.026, 0.021, SHIRT, 0.0020, 0.014)
			rub(model, "ToothPit", knuckle(45, 9), 31, 0.018, 0.014, PIT, 0.0038, 0.015)
			rub(model, "ToothLip", knuckle(24, 17), 19, 0.027, 0.022, SHIRT, 0.0020, 0.014)
			rub(model, "ToothPit", knuckle(25, 20), 19, 0.019, 0.015, PIT, 0.0038, 0.015)
			-- Keep the wrench in the grip as the entire arm swings.
			local tool = hand * turn(0, 0, rad(degrees)) * turn(0, rad(31), 0)
				* turn(0, 0, rad(23)) * offset(0, 0, -0.012)
			put(model, "Handle", V(0.070, 0.292, 0.0245), tool * offset(0, 0.077, 0), STEEL)
			put(model, "Heel", V(0.028, 0.070, 0.070), tool * offset(0, -0.069, 0) * OUT, STEEL, round)
			-- Rounded lower corners and two clipped tips leave the jaw open.
			local jaw = tool * offset(0, 0.222, 0) * turn(0, 0, rad(-8))
			put(model, "Socket", V(0.192, 0.052, 0.035), jaw * offset(0, -0.009, 0), STEEL)
			put(model, "Neck", V(0.104, 0.052, 0.0315), jaw * offset(0, -0.055, 0), STEEL)
			for s = -1, 1, 2 do
				local inward = turn(0, rad(-s * 90), 0)
				put(model, "WrenchCorner", V(0.028, 0.096, 0.096),
					jaw * offset(s * 0.050, -0.033, 0) * OUT, STEEL, round)
				put(model, "Jaw", V(0.057, 0.065, 0.0315), jaw * offset(s * 0.0695, 0.0335, 0), STEEL)
				put(model, "Tip", V(0.028, 0.042, 0.055),
					jaw * offset(s * 0.0705, 0.084, 0) * inward, STEEL, Enum.PartType.Wedge)
				-- Carry the chip over the bevel and onto the back of each tip.
				local bite = s < 0 and 0.021 or 0.028
				local rise = bite * 0.042 / 0.055
				put(model, "JawChip", V(0.032, rise, bite),
					jaw * offset(s * (0.041 + bite / 2), 0.109 - rise / 2, 0) * inward, BARE, Enum.PartType.Wedge)
			end
			rub(model, "JawChip", jaw * offset(-0.051, 0.090, -0.014), 58, 0.028, 0.014, BARE, 0.0025, 0.014)
			rub(model, "JawChip", jaw * offset(0.054, 0.084, -0.014), -35, 0.024, 0.014, BARE, 0.0025, 0.014)
		else
			flake(model, "PalmChip", knuckle(-40, -20), -34, 0.026, 0.016, EDGE, -1)
			rub(model, "PalmChip", knuckle(-29, -27), -18, 0.034, 0.019, BARE, 0.0021, 0.017)
		end
		model.WorldPivot = base
		model.Parent = parent
		return model, armAt
	end
	-- A short wave from 111 to 135 degrees keeps the wrench clear of his cap.
	arm(1, 54)
	return arm(-1, 123)
end
