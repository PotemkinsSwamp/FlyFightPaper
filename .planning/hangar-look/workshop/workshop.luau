-- floor.LookVector points toward the runway. Frames face the aisle with -Z.
-- Board mounts are back centres. The mechanic stands on his sole centre.
-- sign is the centre of the paper. The small wooden holder is built here.
-- See NOTES.md for the camera, panel sizes and reserved spaces.
local function workshop(parent, floor)
	local V, C, turn, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
	local rgb, mat = Color3.fromRGB, Enum.Material
	local block, round, wedge = Enum.PartType.Block, Enum.PartType.Cylinder, Enum.PartType.Wedge
	local angle, startZ, endZ, tailZ = rad(3.25), 6, 59.1, -28
	local innerX, height, thickness, tailHeight = 41.55, 24.2, 0.68, 20
	local boardY, goalsZ, loadoutZ = 13.15, 40.65, 42.9
	local skirting, batten, rail = 2.32, 1.12, 1.64
	local benchZ, benchDepth, posterY = -6, 5.4, 14.4
	local badgeY, toolZ = 19, -21
	local manX, manZ, manTurn = 38.35, 13.45, 110
	local signX, signZ, signY, signTurn = 33.68, 8.35, 3.66, 99
	local trayX, trayZ, trayYaw, trayScale = -38.6, 10.6, -71, 0.77
	local trayW, trayD, trayH = 12.8, 6.4, 3.7
	local length = (endZ - startZ) / math.cos(angle)
	local rearX = innerX + length * math.sin(angle)
	local card, wood, flat = mat.Cardboard, mat.Wood, mat.SmoothPlastic
	local straw, honey, edge = rgb(249, 221, 169), rgb(211, 148, 86), rgb(150, 89, 51)
	local blue, lip, line = rgb(75, 141, 158), rgb(39, 87, 110), rgb(195, 226, 213)
	local yellow, lead, pink = rgb(246, 178, 55), rgb(52, 54, 67), rgb(224, 105, 96)
	local brass, ferrule = rgb(246, 190, 87), rgb(143, 159, 165)
	local red, brick, cream = rgb(192, 76, 51), rgb(147, 57, 46), rgb(255, 237, 192)
	local out, up = turn(0, math.pi / 2, 0), turn(0, 0, math.pi / 2)

	local function traySize(x, y, z)
		return V(x, y, z) * trayScale
	end
	-- Fixed sizes in studs, with the tote scaled as one piece.
	local sizes = {
		RearBinding = V(startZ - tailZ, 0.85, 1.08),
		Foot = V(1.86, 0.54, 4.4),
		Gusset = V(0.65, 3.65, 3.05),
		BrassBrad = V(0.19, 0.67, 0.67),
		Sharpening = V(0.98, rail / 2, 4.2),
		Graphite = V(1.01, 0.25, 1.21),
		Yardstick = V(17.16, 2.85, 0.46),
		Hanger = V(0.79, 0.72, 0.72),
		ToolRail = V(9.5, 1.76, 0.6),
		Peg = V(2.42, 0.56, 0.56),
		HammerHead = V(4.1, 1.73, 1.77),
		HammerFace = V(0.53, 2.13, 2.13),
		HammerStem = V(1.06, 8.35, 1.03),
		HammerGrip = V(1.33, 3.58, 1.34),
		Handle = V(3.86, 1.95, 1.95),
		Collar = V(0.51, 2.09, 2.09),
		Shaft = V(6.43, 0.59, 0.59),
		Bit = V(1.01, 1.45, 0.37),
		TrayBottom = traySize(trayW - 0.12, 0.52, trayD - 0.12),
		Dowel = traySize(trayW + 0.43, 1, 1),
		End = traySize(0.56, trayH - 0.02, trayD),
		Arch = traySize(0.56, 3.68, 2.6),
		TraySlope = traySize(0.56, 3.68, 1.9),
		Slat = traySize(trayW - 1.12, trayH - 0.49, 0.5),
		Rim = traySize(trayW - 1.12, 0.39, 0.63),
		Rivet = traySize(0.24, 0.51, 0.51),
		BrushStick = traySize(0.91, 7.74, 0.77),
		BrushBand = traySize(2.22, 1.4, 0.91),
		Bristles = traySize(2.08, 1.95, 0.81),
		BluePaint = traySize(2.13, 0.8, 0.86),
		Glue = traySize(4.35, 2.43, 2.43),
		Cap = traySize(0.7, 1.77, 1.77),
		Nozzle = traySize(1.22, 0.79, 0.79),
		TicketFoot = V(6.8, 0.46, 2.1),
		TicketStem = V(1.15, 3.1, 0.42),
		TicketLip = V(6.1, 0.37, 0.72),
	}

	local mounts = {
		mechanic = floor * C(manX, 0, -manZ) * turn(0, rad(manTurn), 0),
		sign = floor * C(signX, signY, -signZ) * turn(0, rad(signTurn), 0),
		slots = {},
	}
	local function put(name, size, frame, colour, material, shape)
		part(parent, name, size, frame, colour, shape or block, material)
	end

	for side = -1, 1, 2 do
		local left = side < 0
		local name = left and "Port" or "Starboard"
		local root = floor * C(side * rearX, 0, -startZ)
		local wall = root * turn(0, side * (math.pi / 2 + angle), 0)
		local rear = root * turn(0, side * math.pi / 2, 0)
		-- Measure along each sheet toward the mouth. Positive depth is into the aisle.
		local function front(d, y, depth)
			return wall * C(side * d, y, -depth)
		end
		local function back(z, y, depth)
			return rear * C(side * (z - startZ), y, -depth)
		end
		local function run(at, width, h, tint)
			put("Manila", V(width, h, thickness), at * C(0, h / 2, thickness / 2), tint, card)
			put("Sill", V(width, skirting, 0.18), at * C(0, skirting / 2, -0.09), blue, card)
			put("Pinstripe", V(width, 0.18, 0.06), at * C(0, skirting - 0.32, -0.2), line, flat)
			put("Fold", V(width, 0.38, 1.38), at * C(0, 0.19, -0.66), lip, wood)
		end
		run(front(length / 2, 0, 0), length, height, straw)
		run(back((tailZ + startZ) / 2, 0, 0), startZ - tailZ, tailHeight,
			left and rgb(235, 196, 143) or rgb(243, 207, 155))
		put("RearBinding", sizes.RearBinding,
			back((tailZ + startZ) / 2, tailHeight, -0.26), honey, wood)

		local function post(base, h)
			put("Stick", V(batten, h, 1.23), base * C(0, h / 2, 0.12), honey, wood)
			put("CutEdge", V(0.23, h, 1.26), base * C(side * 0.52, h / 2, 0.12), edge, wood)
			put("Foot", sizes.Foot, base * C(0, 0.27, -1.42), honey, wood)
			put("Gusset", sizes.Gusset, base * C(0, 2.33, -1.99), blue, card, wedge)
			for _, y in ipairs({4.45, h - 1.25}) do
				put("BrassBrad", sizes.BrassBrad, base * C(0, y, -0.55)
					* turn(0, math.pi / 2, 0), brass, flat, round)
			end
		end
		post(back(tailZ + 0.52, 0, 0), tailHeight)
		post(front(0, 0, 0), height)
		post(front(length - 0.42, 0, 0), height)

		-- A school pencil caps each tall folded sheet. Paired wedges form the point.
		local function pencil(a, b, diameter, colour, material)
			put("Pencil", V(b - a, diameter, diameter),
				front((a + b) / 2, height + 0.46, 0.22), colour, material, round)
		end
		pencil(0.1, 3.2, rail, pink, flat)
		pencil(3.2, 5.7, rail + 0.12, ferrule, flat)
		for _, d in ipairs({3.52, 5.18}) do
			pencil(d, d + 0.2, rail + 0.22, lip, flat)
		end
		pencil(5.7, length - 4.2, rail, yellow, wood)
		local point = front(length - 4.2, height + 0.46, 0.22) * turn(0, -side * math.pi / 2, 0)
		for flip = 0, 1 do
			local half = point * turn(0, 0, flip * math.pi)
			put("Sharpening", sizes.Sharpening, half * C(0, rail / 4, -2.1), straw, wood, wedge)
			put("Graphite", sizes.Graphite, half * C(0, 0.125, -3.61), lead, flat, wedge)
		end

		local centre = left and goalsZ or loadoutZ
		mounts[left and "cork" or "pegboard"] = front((centre - startZ) / math.cos(angle), boardY, 0)
		mounts.slots[name .. "Bench"] = back(benchZ, 0, benchDepth)
		mounts.slots[name .. "Poster"] = back(benchZ, posterY, 0)
		-- Keep the two rear corners different. Only the left carries a ruler.
		if left then
			local rule = back(toolZ, 10.91, 0.36) * turn(0, 0, rad(-7))
			put("Yardstick", sizes.Yardstick, rule * turn(0, 0, math.pi / 2), honey, wood)
			for i = -7, 7 do
				local w = i % 5 == 0 and 1.38 or 0.72
				put("Measure", V(w, 0.115, 0.075), rule * C(w / 2 - 1.43, i * 1.08, -0.25), edge, flat)
			end
			put("Hanger", sizes.Hanger, rule * C(0, 7.49, 0) * out, lip, flat, round)
		else
			local rack = back(toolZ, 14.6, 0)
			put("ToolRail", sizes.ToolRail, rack * C(0, 0, -0.29), lip, wood)
			for _, x in ipairs({-2.2, 2.2}) do
				for _, dx in ipairs({-0.84, 0.84}) do
					put("Peg", sizes.Peg, rack * C(x + dx, 0, -1.45) * out, brass, flat, round)
				end
			end
			local hammer = rack * C(-2.2, 0, -1.48)
			put("HammerHead", sizes.HammerHead, hammer * C(0, 1.15, 0), ferrule, flat)
			put("HammerFace", sizes.HammerFace, hammer * C(-2.21, 1.15, 0), lip, flat, round)
			put("HammerStem", sizes.HammerStem, hammer * C(0, -3.7, 0), honey, wood)
			put("HammerGrip", sizes.HammerGrip, hammer * C(0, -6.44, 0), red, flat)
			local driver = rack * C(2.2, 0, -1.48)
			put("Handle", sizes.Handle, driver * C(0, 2.21, 0) * up, blue, flat, round)
			put("Collar", sizes.Collar, driver * C(0, 0.53, 0) * up, yellow, flat, round)
			put("Shaft", sizes.Shaft, driver * C(0, -2.77, 0) * up, ferrule, flat, round)
			put("Bit", sizes.Bit, driver * C(0, -6.53, 0), lead, flat)
		end
		mounts.slots[name .. "Badge"] = front(left and 8.5 or 13, badgeY, 0)
	end

	-- A small open tool tote below the left badge, clear of the goals.
	local tray = floor * C(trayX, 0, -trayZ) * turn(0, rad(trayYaw), 0)
	local function trayOffset(x, y, z)
		return C(x * trayScale, y * trayScale, z * trayScale)
	end
	put("TrayBottom", sizes.TrayBottom, tray * trayOffset(0, 0.26, 0), brick, wood)
	put("Dowel", sizes.Dowel, tray * trayOffset(0, 6.34, 0), honey, wood, round)
	for s = -1, 1, 2 do
		local cheek = tray * trayOffset(s * (trayW / 2 - 0.28), 0, 0)
		put("End", sizes.End, cheek * trayOffset(0, trayH / 2 + 0.01, 0), red, wood)
		put("Arch", sizes.Arch, cheek * trayOffset(0, trayH + 1.84, 0), red, wood)
		for j = -1, 1, 2 do
			put("TraySlope", sizes.TraySlope, cheek * trayOffset(0, trayH + 1.84, -j * 2.25)
				* turn(0, j < 0 and math.pi or 0, 0), red, wood, wedge)
		end
		local face = tray * trayOffset(0, 0, s * (trayD / 2 - 0.25))
		put("Slat", sizes.Slat, face * trayOffset(0, (trayH + 0.49) / 2, 0), red, wood)
		put("Rim", sizes.Rim, face * trayOffset(0, trayH, 0), honey, wood)
		for j = -1, 1, 2 do
			put("Rivet", sizes.Rivet, face * trayOffset(j * 5.08, 2.02, s * 0.31) * out, brass, flat, round)
		end
	end
	local brush = tray * trayOffset(-3, 4.23, -1.49) * turn(0, 0, rad(17))
	put("BrushStick", sizes.BrushStick, brush, honey, wood)
	put("BrushBand", sizes.BrushBand, brush * trayOffset(0, 3.51, 0), ferrule, flat)
	put("Bristles", sizes.Bristles, brush * trayOffset(0, 5.14, 0), cream, card)
	put("BluePaint", sizes.BluePaint, brush * trayOffset(0, 5.92, 0), lip, flat)
	local pot = tray * trayOffset(2.44, 0, -1.38)
	put("Glue", sizes.Glue, pot * trayOffset(0, 2.68, 0) * up, cream, flat, round)
	put("Cap", sizes.Cap, pot * trayOffset(0, 5.13, 0) * up, yellow, flat, round)
	put("Nozzle", sizes.Nozzle, pot * trayOffset(0, 6, 0) * up, yellow, flat, round)

	-- One low counter sign, like a card slotted into a scrap of wood.
	local stand = mounts.sign * C(0, -signY, 0)
	put("TicketFoot", sizes.TicketFoot, stand * C(0, 0.23, 0), honey, wood)
	put("TicketStem", sizes.TicketStem, stand * C(0, 1.93, 0.29), edge, wood)
	put("TicketLip", sizes.TicketLip, stand * C(0, signY - 3, 0), blue, wood)
	return mounts
end
