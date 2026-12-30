-- Every pilot's hangar furniture (Alan 2026-12-18, docs/decisions/2026-12-18-hangar-you-can-look-around.md and
-- docs/plan/DESK-HANGAR-OVERHAUL-PLAN.md). The hangar is 95 studs long with the plane parked 35 from its back wall, so
-- the desk camera sits inside it. Built for each occupied desk and kept through the
-- launch throw and when you fly back in. Only the local mechanic waves and has a sign.
-- Left a cork board of today's goals (tap: Missions), right a pegboard with a clipboard page of the plane on the desk (its
-- name, Health and Lift on the Pit stop sheet's scale) and two crayons on hooks, like the picture Alan picked
-- (.planning/hangar-look/boards-concept-on-screenshot.png); and the toy mechanic (tap: the Pit stop sheet). They only
-- show when the place holds Assets.HangarBoards (Cork, Pegboard, Clipboard: free Creator Store models 6798421007,
-- 17236013245, 9329135728; .planning/hangar-look/prep-boards.lua).

local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local Missions = require(script.Parent.MissionsScreen)
local dress = require(script.Parent.TornPaper).dress
local Throw = require(script.Parent.LaunchThrow)
local InView = require(Root.Shared.InView)
local Bench = require(script.Parent.HangarBench)
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local Gameplay = require(Root.Generated.Gameplay)
local Scripts = script.Parent
local function say(text) return require(Root.Shared.TouchWords).say(text, require(Scripts.TouchControls).active()) end -- ("Click" is "Tap" on a phone)

local HangarWalls = {}

local CORK_WIDTH, PEG_WIDTH, TALL = 27.4, 29, 25.6 -- the nearer cork is narrower so its frame fits beside the tote
local PPS = 26 -- keep the largest handwriting under TextScaled's 100-pixel ceiling
local RED, BLUE, YELLOW, GREEN = Color3.fromRGB(215, 45, 40), Color3.fromRGB(40, 95, 205), Color3.fromRGB(240, 185, 30), Color3.fromRGB(45, 160, 75)
local PURPLE = Color3.fromRGB(165, 49, 226) -- (the middle slip's pins: the picture's yellow pin vanishes on golden cork)
local HONEY, CORK = Color3.fromRGB(222, 156, 84), Color3.fromRGB(232, 178, 104) -- the cork's wood frame and its face
local TAN, RIM = Color3.fromRGB(236, 176, 104), Color3.fromRGB(226, 156, 84) -- the pegboard's face and its rim
local FADED = Color3.fromRGB(136, 124, 114)
local TITLE = { w = 22, h = 4.85, x = 0, y = 8.05, size = 97 } -- the cork's title slip (studs; words in pixels)
local GOAL = { w = 24, h = 4.83, top = 2.81, gap = 0.5, size = 90 } -- each goal's slip, the first one's middle `top` up
-- A finished weekly goal's slip, hanging off the cork's bottom edge (the cork shows only today's goals): studs right
-- of the cork's middle and up from it, how far it stands out from the cork's face (clear of the frame), words in pixels.
local WEEKLY = { w = 23, h = 4.5, x = 5.5, y = -13.9, out = 0.9, size = 88 }
-- The chest (Astra's beats, .planning/hangar-chest/NOTES.md): one hop is HOP seconds: a rock, an arc up LIFT studs with
-- the lid bumped open, a landing and a last rock. Two hops, then a rest: every CHEST_EVERY seconds, CHEST_SOON while a
-- Treasure Map prize waits (the Menu board's chest keeps the same times).
-- The shop's stall (Alan 2026-12-23: on the left, where the toolbox was, "just can't be too big"): studs right of the plane and toward
-- the mouth, degrees, its size, its word in pixels, and its turntable: degrees to each side, seconds there and back.
local STALL = { x = -31, z = -43, turn = 0, scale = 1.65, size = 72, sway = 22, slow = 16 }
local HOP, LIFT, CHEST_EVERY, CHEST_SOON = 0.65, 0.86, 10, 3
local ROLL = { { 0, 0 }, { 0.10, -3 }, { 0.15, 0 }, { 0.32, 4 }, { 0.46, -2 }, { 0.49, 0 }, { 0.57, 1.5 }, { 0.65, 0 } } -- seconds, degrees
local LID = { { 0, 0 }, { 0.15, 0 }, { 0.32, 9 }, { 0.46, 0 }, { 0.65, 0 } }
local function along(keys, t) -- the value at `t` on a line through `keys`
	for i = 2, #keys do
		local a, b = keys[i - 1], keys[i]
		if t <= b[1] then return a[2] + (b[2] - a[2]) * (t - a[1]) / (b[1] - a[1]) end
	end
	return keys[#keys][2]
end
local BLINK = Color3.fromRGB(70, 225, 110) -- the cork's green blink while a goal's reward waits
local CALL = Color3.fromRGB(255, 214, 64) -- the first visit's yellow light on the mechanic ("click me")
local SHEEN_EVERY = 10 -- seconds between a phone's passes of light over the things you can tap
local MARGIN, PROGRESS = 1.2, 7.5 -- a slip's clear margin inside its torn edge and its progress column (studs)
local CLIP = { w = 20.1, h = 21, x = -2.75 } -- the clipboard (studs), its middle left of the pegboard's
-- The clipboard's page is the Pit stop sheet's notebook paper (assets/ui/hangarshelf/ready/stats-paper.png, 720 x 800),
-- shown from `top` down at the page's width. In the picture's own pixels: the red margin line and the torn right edge
-- (words stay between `left` and `right`), its ruled lines' fall to the right (`slope`, degrees), and the ruled lines the
-- name and the two rows stand on (their heights halfway across).
local SHEET = { w = 720, h = 800, top = 155, left = 116, right = 677, slope = 1.95, title = 345, rows = { 513, 681 } }
local NAME, ROW, CELL, GAP, DROP = 152, 139, 50, 5, 0.27 -- words and crayon cells (the picture's pixels); a line of words' box ends `DROP` of its size under its ruled line
local CELLS = 5
-- The toy mechanic's height to the top of his head, and his sign's paper (studs; words in pixels). Where they and the
-- boards go is Astra's layout: the frames workshop() returns.
local GUY_TALL = 13
local SIGN = { w = 11.1, h = 5.8, size = 62 }
local FLOOR = 0.3 -- the hangar's card floor above its box's bottom

-- What his sign says, one line at a time (each says what a tap does), a new one every WORDS_EVERY seconds.
-- (two short lines each, so every one is written at the same big size)
local LINES = { "Change planes?\nClick me.", "New weapons?\nClick me.", "Click me to try\nother planes." }
local HURT = "Plane hurt?\nHit Repair."
local WORDS_EVERY = 8
-- His movement (Astra's motion sheet, astra2/NOTES.md): rows of { seconds, the wrench arm's degrees up from hanging, the
-- whole toy's rock in degrees toward the wrench about the sole's wrench-side edge }, eased with a half cosine. He waves
-- while he waits, hops once when tapped, then sways gently.
local WAIT = { { 0, 123, 0 }, { 0.24, 135, 1 }, { 0.67, 111, 0 }, { 1.1, 135, 1 }, { 1.53, 111, 0 }, { 1.78, 123, 0 }, { 2.8, 123, 0 } }
local TAPPED = { { 0.09, 114, 0 }, { 0.26, 135, 2 }, { 0.43, 120, 0 }, { 0.56, 126, 0 }, { 0.76, 117, 0 } }
local IDLE = { { 0, 117, 0 }, { 1.8, 122, 0 }, { 3.6, 117, 0 } }
local ROCK_AT = -0.254 -- the rock's hinge: this share of his height to his own left of his middle, on the floor
local function pose(track, t)
	for i = 2, #track do
		local a, b = track[i - 1], track[i]
		if t <= b[1] then
			local u = (1 - math.cos(math.pi * math.clamp((t - a[1]) / (b[1] - a[1]), 0, 1))) / 2
			return a[2] + (b[2] - a[2]) * u, a[3] + (b[3] - a[3]) * u
		end
	end
	return track[#track][2], track[#track][3]
end

-- A copy of a board model made `width` x `height` across and up its pivot: scaled evenly as far as both allow, then
-- stretched the rest of the way (the clipboard, made for a tall page, holds a wide one; from the desk a stretched
-- pegboard hole is under a pixel).
-- A hangar is furnished a slice a frame, not in one go (some 300 pieces: a stutter for each of the 12 as a match began).
local builder, sliceFrom -- the thread furnishing one now
local function breathe()
	if builder and coroutine.running() == builder and os.clock() - sliceFrom > 0.002 then
		RunService.Heartbeat:Wait()
		sliceFrom = os.clock()
	end
end
local function copy(name, width, height)
	breathe()
	local model = Root.Assets.HangarBoards[name]:Clone()
	local _, size = model:GetBoundingBox()
	local even = math.min(width / size.X, height / size.Y)
	model:ScaleTo(model:GetScale() * even)
	local pivot = model:GetPivot()
	local k = Vector3.new(width / (size.X * even), height / (size.Y * even), 1)
	local function grow(axis) return math.abs(axis.X) > 0.5 and k.X or math.abs(axis.Y) > 0.5 and k.Y or 1 end
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			local at = pivot:ToObjectSpace(p.CFrame)
			local by = Vector3.new(grow(at.XVector), grow(at.YVector), grow(at.ZVector))
			p.Size *= by
			p.CFrame = pivot * (at.Rotation + at.Position * k)
			local mesh = p:FindFirstChildWhichIsA("SpecialMesh")
			if mesh then mesh.Scale *= by end
		end
	end
	return model, (select(2, model:GetBoundingBox()))
end
-- How far in front of `model`'s pivot (along its look) the front face of `part` is.
local function faceDepth(model, part)
	return -model:GetPivot():PointToObjectSpace(part.CFrame * Vector3.new(0, 0, -part.Size.Z / 2)).Z
end
local function paperGui(playerGui, name, part, face, studs)
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Adornee, gui.Face = name, part, face or Enum.NormalId.Front
	gui.SizingMode, gui.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, PPS
	gui.LightInfluence, gui.ResetOnSpawn, gui.ZIndexBehavior = 0.4, false, Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui -- (in PlayerGui: taps reach it and the loader draws packed pictures)
	return gui, studs * PPS
end
local function frame(parent, name, x, y, w, h, rotation)
	local f = Instance.new("Frame")
	f.Name, f.BackgroundTransparency, f.BorderSizePixel = name, 1, 0
	f.Position, f.Size, f.Rotation, f.Parent = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), rotation or 0, parent
	return f
end
local function image(parent, name, id, x, y, w, h, rotation)
	local label = Instance.new("ImageLabel")
	label.Name, label.BackgroundTransparency, label.Image = name, 1, id
	label.Position, label.Size, label.Rotation, label.Parent = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), rotation or 0, parent
	return label
end
-- A crayon line under a title (a plain rounded stroke: the crayon cells' pictures carry a dark outline).
local function crayonLine(parent, colour, x, y, w, h)
	local line = frame(parent, "Underline", x, y, w, h)
	line.BackgroundTransparency, line.BackgroundColor3 = 0.1, colour
	local round = Instance.new("UICorner")
	round.CornerRadius, round.Parent = UDim.new(1, 0), line
	return line
end
-- Words in crayon (PaperUI.ink), shrinking to fit their box.
local function write(parent, name, text, x, y, w, h, size, align)
	breathe()
	local label = PaperUI.ink(parent, name, text, x, y, w, h, size, align or Enum.TextXAlignment.Left)
	-- The ink is already bold. A thick edge closes up the small letters from across the desk.
	label:FindFirstChildOfClass("UIStroke").Thickness = size * 0.009
	label.TextWrapped, label.TextScaled = true, true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.Parent = size, label
	return label
end
local function part(parent, name, size, cf, colour, shape, material)
	breathe()
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cf, colour, material or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = parent
	return p
end
local OUT = CFrame.Angles(0, math.rad(90), 0) -- (a cylinder part's axis is its X: this points it out of the board)
-- A chunky round pushpin through `at` (its look out of the board), its head `size` across.
local function pin(parent, at, colour, size)
	part(parent, "PinHead", Vector3.one * size, at * CFrame.new(0, 0, -(0.2 + size * 0.4)), colour, Enum.PartType.Ball).Reflectance = 0.15
	part(parent, "PinNeck", Vector3.new(0.5, size * 0.45, size * 0.45), at * CFrame.new(0, 0, -0.2) * OUT, colour:Lerp(Color3.new(1, 1, 1), 0.25), Enum.PartType.Cylinder)
end
-- A crayon lying along `at`'s X (its tip to your right, facing the board) on two yellow hooks: wax ends, a paper
-- wrapper with two dark bands, a stepped tip. The town's own crayons (crayon-box-tower) are these plain shapes.
local function crayon(parent, at, colour)
	local round = Enum.PartType.Cylinder
	local function ring(name, long, across, x, tint) return part(parent, name, Vector3.new(long, across, across), at * CFrame.new(x, 0, 0), tint or colour, round) end
	ring("CrayonWax", 5.2, 1.4, 0.5)
	ring("CrayonWrap", 3.6, 1.5, 0.7, colour:Lerp(Color3.new(1, 1, 1), 0.3))
	for _, x in { -0.8, 2.2 } do ring("CrayonBand", 0.3, 1.54, x, colour:Lerp(Color3.new(0, 0, 0), 0.45)) end
	for k, across in { 1.1, 0.8, 0.5 } do ring("CrayonTip", 0.4, across, -2.3 - (k - 1) * 0.4) end
	for _, x in { -1.6, 2.4 } do
		part(parent, "Hook", Vector3.new(1.8, 0.4, 0.4), at * CFrame.new(x, -0.95, 0.1) * OUT, YELLOW, round)
		part(parent, "HookLip", Vector3.new(0.4, 0.9, 0.4), at * CFrame.new(x, -0.7, -0.8), YELLOW)
	end
end

-- The back is the same sheet seen from both sides. Let each cut edge, tape strip and
-- paper fastener show through both faces. LaunchThrow picks up the two sets by name.
local function backFlaps(parent, hangar)
	local V, C = Vector3.new, CFrame.new
	local thick = hangar.Size.Z * (1.2 / 70) -- rear plate in the original 70-stud mesh
	local back = hangar.CFrame * C(0, 0, (hangar.Size.Z - thick) / 2)
	local card = Enum.Material.Plaster
	local cut, fold = Color3.fromRGB(100, 64, 42), Color3.fromRGB(235, 186, 122)
	local tape, brass = Color3.fromRGB(78, 152, 169), Color3.fromRGB(255, 231, 119)
	for side = -1, 1, 2 do
		local prefix = side < 0 and "FlapLeft" or "FlapRight"
		local function strip(name, x, y, w, h, depth, colour, tilt)
			part(parent, prefix .. name, V(w, h, thick + 2 * depth),
				back * C(side * x, y, 0) * CFrame.Angles(0, 0, math.rad(tilt or 0)), colour, nil, card)
		end
		-- A single ball makes a small domed brass head on each face.
		local function brad(name, x, y, diameter)
			part(parent, prefix .. name, Vector3.one * diameter, back * C(side * x, y, 0),
				brass, Enum.PartType.Ball).Reflectance = 0.12
		end

		-- Leave 0.04 studs to X = 0. The front corner travels 0.026 inward as the flap starts to turn.
		strip("Cut", 0.23, -0.27, 0.38, 47.46, 0.06, cut)
		strip("Fold", 0.91, -0.25, 0.98, 47.3, 0.13, fold)

		-- The higher strip stops sooner where the arch curves in. The flat tape
		-- passes behind the workshop walls, leaving room for the rear feet.
		strip("LowerTape", 43.2, -16.2, 20.35, 4.1, 0.1, tape, side < 0 and 2 or -3)
		strip("UpperTape", 41.3, -0.6, 16.7, 4.4, 0.1, tape)
		-- The last two studs follow the slant of the plate's cut edge.
		part(parent, prefix .. "TapeTip", V(thick + 0.2, 4.4, 2.07),
			back * C(side * 50.685, -0.6, 0) * CFrame.Angles(0, -side * math.pi / 2, 0), tape, Enum.PartType.Wedge, card)
		brad("LowerBrad", 35.6, -15.85, 2.46)
		brad("UpperBrad", 35.6, -0.6, 2.46)

		-- A pair of round-ended red card tabs, each pinned to just one flap.
		local y = -4 - side * 0.45
		strip("Pull", 3.6, -4 - side * 0.25, 5.8, 4.6, 0.26, RED, -4)
		part(parent, prefix .. "PullEnd", V(thick + 0.58, 4.6, 4.6),
			back * C(side * 6.5, y, 0) * OUT, RED, Enum.PartType.Cylinder)
		brad("Pin", 6.5, y, 3.1)
	end
end

-- The workshop built inside the hangar (Alan 2026-12-18: card walls a little closer to the plane, the mechanic beside the
-- loadout board, his sign at his waist, spots kept for later benches and posters). Astra 6.3's design from plain parts
-- (order, notes, plan and previews: .planning/hangar-look/workshop/): manila card walls about 9 studs in from the paper
-- sides, turned 3 degrees toward the runway ahead of the plane, pencil rails, wooden feet, a ruler, a tool rack, a red
-- tool tote beside the mechanic (Alan 2026-12-23), and the sign's little wooden holder. The folded ends meet the paper sleeve.
local workshop
do
	-- floor.LookVector points toward the runway. Frames face the aisle with -Z.
	-- Board mounts are back centres. The mechanic stands on his sole centre.
	-- sign is the centre of the paper. The small wooden holder is built here.
	-- See NOTES.md for the camera, panel sizes and reserved spaces.
	function workshop(parent, floor)
		local V, C, turn, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
		local rgb, mat = Color3.fromRGB, Enum.Material
		local block, round, wedge = Enum.PartType.Block, Enum.PartType.Cylinder, Enum.PartType.Wedge
		-- Distances forward from the parked plane. The stripe starts at 49.14, the mouth is at 60
		-- and the moving back plate's inside face is at -33.37 on the 95-stud sleeve.
		local angle, startZ, endZ, tailZ = rad(3.25), 6, 48.4, -33.15
		local innerX, height, thickness, tailHeight = 41.55, 30.1, 0.68, 20
		-- From the still desk view the left board comes first, with the shop's stall beyond it.
		local boardY, goalsZ, loadoutZ = 16.15, 25.2, 32.65
		local skirting, batten, rail = 2.32, 1.12, 1.64
		local benchZ, benchDepth, posterY = -6, 5.4, 14.4
		local badgeY, toolZ = 19, -21
		local manX, manZ, manTurn = 38.9, 14.9, 110
		local signX, signZ, signY, signTurn = 34.15, 8.55, 3.48, 106
		local trayX, trayZ, trayYaw, trayScale = 36.5, 25, 62, 0.855
		local trayW, trayD, trayH = 12.8, 6.4, 3.7
		local length = (endZ - startZ) / math.cos(angle)
		local rearX = innerX + length * math.sin(angle)
		-- The side sheets end under the same flat of the vault. Inside profile measured from
		-- the uploaded shell (desk-hangar/doors/mesh-faces.txt), relative to the card floor.
		local function ceiling(x)
			return 32.867 + (44.484 - x) * (38.095 - 32.867) / (44.484 - 37.83)
		end
		local card, wood, flat = mat.Plaster, mat.Wood, mat.SmoothPlastic
		local straw, honey, edge = rgb(255, 221, 176), rgb(211, 148, 86), rgb(150, 89, 51)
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
			BrushStick = traySize(0.91, 7.2, 0.77),
			BrushBand = traySize(2.22, 1.4, 0.91),
			Bristles = traySize(2.08, 1.95, 0.81),
			BluePaint = traySize(2.13, 0.8, 0.86),
			Glue = traySize(5.28, 2.43, 2.43),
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
				put("Fold", V(width, 0.84, 1.38), at * C(0, 0.42, -0.66), lip, wood)
			end
			-- Tuck the cut edges just inside the roof. One sloping cut follows the wall's
			-- turn. Fold both ends out to the sleeve so even an open back hides the void.
			local high = ceiling(rearX) + 0.25
			local rise = ceiling(innerX) - ceiling(rearX)
			run(front(length / 2, 0, 0), length, high, straw)
			put("SlopedCut", V(thickness, rise, length),
				front(length / 2, high + rise / 2, -thickness / 2) * turn(0, side * math.pi / 2, 0), straw, card, wedge)
			run(back((tailZ + startZ) / 2, 0, 0), startZ - tailZ, high,
				left and rgb(255, 216, 174) or rgb(255, 219, 178))

			local function closeEnd(z, x)
				local tint = rgb(246, 206, 153)
				local top = ceiling(x)
				for _, corner in { {44.484, 32.867}, {49.428, 26.903}, {52.472, 20.431}, {53.5, 13.7} } do
					local nextX, y = corner[1], corner[2]
					local span = nextX - x
					local base = floor * C(side * ((x + nextX) / 2 + 0.11), 0, -z) * turn(0, -side * math.pi / 2, 0)
					put("EndFold", V(thickness, y + 0.18, span), base * C(0, (y + 0.18) / 2, 0), tint, card)
					put("EndCut", V(thickness, top - y, span), base * C(0, (top + y) / 2 + 0.18, 0), tint, card, wedge)
					x, top = nextX, y
				end
			end
			closeEnd(endZ - thickness / 2, innerX)
			closeEnd(tailZ + thickness / 2, rearX)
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
			post(back(tailZ + sizes.Foot.X / 2, 0, 0), tailHeight) -- the whole foot clears the swinging back plate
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
			mounts.slots[name .. "Badge"] = front(left and 37.2 or 13, badgeY, 0)
		end

		-- The tote stands at the mechanic's side, a little behind him. Let the brush and bottle show above the rim from the desk.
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
		local brush = tray * trayOffset(2.25, 4, -1.3) * turn(0, 0, rad(-14))
		put("BrushStick", sizes.BrushStick, brush, honey, wood)
		put("BrushBand", sizes.BrushBand, brush * trayOffset(0, 3.24, 0), ferrule, flat)
		put("Bristles", sizes.Bristles, brush * trayOffset(0, 4.87, 0), cream, card)
		put("BluePaint", sizes.BluePaint, brush * trayOffset(0, 5.65, 0), BLUE, flat)
		local pot = tray * trayOffset(-2.4, 0, -1.38)
		local orange = rgb(255, 137, 32)
		put("Glue", sizes.Glue, pot * trayOffset(0, 3.16, 0) * up, cream, flat, round)
		put("Cap", sizes.Cap, pot * trayOffset(0, 6.15, 0) * up, orange, flat, round)
		put("Nozzle", sizes.Nozzle, pot * trayOffset(0, 7.1, 0) * up, orange, flat, round)

		-- One low counter sign, like a card slotted into a scrap of wood.
		local stand = mounts.sign * C(0, -signY, 0)
		put("TicketFoot", sizes.TicketFoot, stand * C(0, 0.23, 0), honey, wood)
		put("TicketStem", sizes.TicketStem, stand * C(0, 1.93, 0.29), edge, wood)
		put("TicketLip", sizes.TicketLip, stand * C(0, signY - SIGN.h / 2, 0), blue, wood)
		-- The paper only draws on the front. Give it a stiff card back visible from the runway.
		put("TicketBack", V(SIGN.w - 1.1, SIGN.h - 0.55, 0.2), mounts.sign, cream, card)
		return mounts
	end
end

-- Treasure Map chest. Local -Z faces the pilot. The sole stays the pivot of the
-- whole toy, while the closed lid has its own X axis along the back of the rim.
local function chest(parent, at, scale, castShadow)
	local V, C, turn = Vector3.new, CFrame.new, CFrame.Angles
	local box, lid = Instance.new("Model"), Instance.new("Model")
	box.Name, lid.Name = "Chest", "Lid"
	local function offset(x, y, z)
		return C(x * scale, y * scale, z * scale)
	end
	local function put(into, name, size, frame, tint, shape, material)
		local p = part(into, name, size * scale, at * frame, tint, shape, material)
		p.CastShadow = castShadow == true
		return p
	end
	local tan, gold = Color3.fromRGB(247, 178, 110), Color3.fromRGB(255, 178, 36)
	local yellow, inner = Color3.fromRGB(255, 203, 52), Color3.fromRGB(74, 40, 24)
	local card = Enum.Material.Plaster
	local w, depth, hinge = 7.6, 4.9, 4
	local body = put(box, "Card", V(7.22, 3.44, 4.52), offset(0, 1.93, 0), tan, nil, card)
	put(box, "Foot", V(w, 0.35, depth), offset(0, 0.175, 0), gold)
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			put(box, "Corner", V(0.54, 3.38, 0.54), offset(sx * 3.46, 1.96, sz * 2.11), gold)
		end
	end
	put(box, "Rim", V(w, 0.56, depth), offset(0, 3.6, 0), yellow)
	put(box, "Inside", V(7.19, 0.14, 4.5), offset(0, 3.93, 0), inner)
	put(box, "Lock", V(1.36, 1.47, 0.32), offset(0, 3.08, -2.48), yellow)
	put(box, "LockTip", V(0.956, 0.956, 0.3), offset(0, 2.38, -2.48) * turn(0, 0, math.rad(45)), yellow)
	put(box, "Keyhole", V(0.1, 0.42, 0.42), offset(0, 3.2, -2.65) * OUT, PaperUI.INK, Enum.PartType.Cylinder)
	put(box, "KeySlot", V(0.23, 0.43, 0.09), offset(0, 2.92, -2.65), PaperUI.INK)

	-- The map's original printed emblems keep their cut edges even at phone size.
	local sheet = require(Scripts.TreasureMapLayout).pieces
	local front, px = paperGui(body, "Stickers", body, Enum.NormalId.Front, Vector2.new(body.Size.X, body.Size.Y))
	for _, name in { "plane", "star" } do
		local pic = sheet[name]
		local size = px.X * (name == "plane" and 0.25 or 0.23)
		local h = size * pic.h / pic.w
		local x = px.X * (name == "plane" and 0.235 or 0.775)
		local sticker = image(front, name, Assets.playtime.map.sheets[pic.sheet], x - size / 2, px.Y * 0.54 - h / 2, size, h)
		sticker.ImageRectOffset, sticker.ImageRectSize = Vector2.new(pic.rx, pic.ry), Vector2.new(pic.w, pic.h)
	end

	-- Fold card over a gold arch, leaving a hoop at each end. The front
	-- fold carries the printed trail and the two raised strips of red tape.
	put(lid, "Lip", V(w, 0.32, depth), offset(0, hinge + 0.16, 0), gold)
	put(lid, "Core", V(7.47, 1.56, 3.4), offset(0, 5.08, 0), yellow, nil, card)
	put(lid, "EndPanel", V(7.52, 1.28, 3.1), offset(0, 4.94, 0), tan, nil, card)
	local function fold(name, rot, y, z, rise, run)
		local mid = rot * offset(0, y + rise / 2, -z + run / 2)
		put(lid, "Hoop", V(7.47, rise, run), mid, yellow, Enum.PartType.Wedge, card)
		local face = mid * turn(math.atan2(run, rise), 0, 0)
		local panel = put(lid, name, V(6.3, math.sqrt(run * run + rise * rise) + 0.03, 0.08), face, tan, nil, card)
		return panel, face
	end
	local map, face = fold("Map", CFrame.identity, 4.3, 2.38, 1.56, 0.68)
	fold("Back", turn(0, math.pi, 0), 4.3, 2.38, 1.56, 0.68)
	for _, rot in { CFrame.identity, turn(0, math.pi, 0) } do
		fold("Crown", rot, 5.86, 1.7, 0.69, 1.7)
		put(lid, "EndPanel", V(7.52, 0.62, 1.55), rot * offset(0, 5.89, -0.775), tan, Enum.PartType.Wedge, card)
	end

	local route, area = paperGui(map, "Trail", map, Enum.NormalId.Front, Vector2.new(map.Size.X, map.Size.Y))
	local angles = { 11, 0, -18, -25, -16, 3, 13 }
	for i, v in { 0.64, 0.7, 0.66, 0.51, 0.36, 0.32, 0.4 } do
		local x, y = (0.09 + (i - 1) * 0.094) * area.X, v * area.Y
		local dash = crayonLine(route, RED, x - area.X * 0.035, y - area.Y * 0.065, area.X * 0.07, area.Y * 0.13)
		dash.Rotation = angles[i]
		local edge = Instance.new("UIStroke")
		edge.Color, edge.Thickness, edge.Parent = Color3.fromRGB(255, 250, 224), area.Y * 0.07, dash
	end
	for i, angle in { -51, 39 } do
		put(lid, "X", V(1.64, 0.38, 0.11), face * offset(-1.74, 0.02, -0.04 - i * 0.02)
			* turn(0, 0, math.rad(angle)), Color3.fromRGB(241, 70, 29))
	end
	lid.WorldPivot = at * offset(0, hinge, depth / 2)
	lid.Parent = box
	box.WorldPivot, box.Parent = at, parent
	return box
end

-- The shop's door (Alan 2026-12-22: "shouldn't we add buy moments in as many places as we can?"; his pick 2026-12-23, after a bag he
-- found ugly: a market stall like a lemonade stand, built to .planning/shop-thing/stall.png). Its front faces `at`'s look. Returns
-- it, its counter's front (for the printed plane), and the sign (for its word).
local function stall(parent, at, castShadow)
	local V, C, turn, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
	local model = Instance.new("Model")
	model.Name = "ShopStall"
	local card, round = Enum.Material.SmoothPlastic, Enum.PartType.Cylinder -- (Plaster came out a fifth darker than the picture, its yellow greenish)
	local PAINT, EDGE, SEAM = Color3.fromRGB(255, 172, 30), Color3.fromRGB(255, 186, 44), Color3.fromRGB(178, 104, 8)
	local AWNING, CREAM, DEEP = Color3.fromRGB(240, 52, 44), Color3.fromRGB(255, 238, 212), Color3.fromRGB(176, 28, 26)
	local UP = turn(0, 0, rad(90)) -- (a cylinder standing up)
	local function put(name, size, frame, tint, shape, material)
		local p = part(model, name, size, at * frame, tint, shape, material)
		p.CastShadow = castShadow == true
		return p
	end
	-- The counter: a planked box between four posts, under a thick top.
	local counter = put("Counter", V(9.6, 3, 4), C(0, 1.5, 0), PAINT, nil, card)
	for _, y in { 1.05, 2.05 } do put("Seam", V(9.62, 0.06, 4.02), C(0, y, 0), SEAM) end
	for x = -1, 1, 2 do for z = -1, 1, 2 do put("Post", V(1, 3, 1), C(x * 4.55, 1.5, z * 1.75), EDGE, nil, card) end end
	put("Top", V(10.9, 0.6, 5), C(0, 3.3, 0), EDGE, nil, card)
	-- The back and the two crayons that hold the awning.
	put("Back", V(10, 9.4, 0.2), C(0, 8.3, 2.2), Color3.fromRGB(196, 138, 78), nil, card)
	for s = -1, 1, 2 do
		local wax = s > 0 and Color3.fromRGB(70, 136, 220) or Color3.fromRGB(255, 190, 34)
		local band = s > 0 and Color3.fromRGB(20, 48, 112) or Color3.fromRGB(214, 40, 30)
		local function ring(name, y, tall, across, tint) put(name, V(tall, across, across), C(s * 4.55, y, -1.3) * UP, tint or wax, round) end
		ring("Crayon", 6.9, 6.6, 1.1)
		for _, y in { 4.4, 4.95, 8.9, 9.45 } do ring("CrayonBand", y, 0.3, 1.14, band) end
		for k, across in { 0.95, 0.78, 0.6, 0.42 } do ring("CrayonTip", 10.2 + k * 0.32 - 0.16, 0.34, across, wax:Lerp(Color3.new(0, 0, 0), 0.12)) end
	end
	-- The awning: a gabled roof in seven stripes, each ending in a round scallop.
	local EAVE, RIDGE, DEEPNESS, WIDE = 12.6, 14.9, 3.3, 11.2
	local run, stripe = math.sqrt((RIDGE - EAVE) ^ 2 + DEEPNESS ^ 2) + 0.1, WIDE / 7
	for i = 1, 7 do
		local x, tint = (i - 4) * stripe, i % 2 == 1 and AWNING or CREAM
		for s = -1, 1, 2 do
			put("Awning", V(stripe, 0.3, run), CFrame.lookAt(V(x, (EAVE + RIDGE) / 2, s * DEEPNESS / 2), V(x, EAVE, s * DEEPNESS)), tint, nil, card)
		end
		put("Valance", V(stripe, 0.75, 0.26), C(x, EAVE - 0.3, -DEEPNESS), tint, nil, card)
		put("Scallop", V(0.26, stripe, stripe), C(x, EAVE - 0.65, -DEEPNESS) * OUT, tint, round, card)
	end
	for s = -1, 1, 2 do
		put("Gable", V(0.2, RIDGE - EAVE, DEEPNESS), C(s * (WIDE / 2 - 0.2), (EAVE + RIDGE) / 2, -DEEPNESS / 2), DEEP, Enum.PartType.Wedge, card)
		put("Gable", V(0.2, RIDGE - EAVE, DEEPNESS), C(s * (WIDE / 2 - 0.2), (EAVE + RIDGE) / 2, DEEPNESS / 2) * turn(0, math.pi, 0), DEEP, Enum.PartType.Wedge, card)
		put("Eave", V(0.3, 0.3, DEEPNESS * 2), C(s * (WIDE / 2 - 0.15), EAVE - 0.1, 0), AWNING, nil, card)
	end
	-- The lamp over the turntable.
	put("LampStem", V(3.4, 0.16, 0.16), C(0, 10.7, -0.6) * UP, DEEP, round)
	for k, across in { 0.7, 1.2, 1.7, 2 } do put("LampShade", V(0.22, across, across), C(0, 9.1 - (k - 1) * 0.2, -0.6) * UP, Color3.fromRGB(122, 116, 108), round) end
	local bulb = put("Bulb", V(0.16, 1.7, 1.7), C(0, 8.34, -0.6) * UP, Color3.fromRGB(255, 226, 150), round, Enum.Material.Neon)
	if castShadow then
		local light = Instance.new("SpotLight")
		light.Face, light.Angle, light.Range, light.Brightness, light.Color, light.Parent = Enum.NormalId.Left, 120, 9, 4, Color3.fromRGB(255, 214, 140), bulb
		-- A soft warm light on its front, so it stands out in the room.
		local spot, warm = Instance.new("Attachment"), Instance.new("PointLight")
		spot.CFrame, spot.Parent = C(0, 6.5, -9), counter
		warm.Range, warm.Brightness, warm.Color, warm.Parent = 20, 0.45, Color3.fromRGB(255, 226, 180), spot
	end
	local plate = put("Turntable", V(0.45, 5.4, 5.4), C(0, 3.82, -0.7) * UP, Color3.fromRGB(44, 92, 168), round, card)
	put("Turntable", V(0.1, 4.9, 4.9), C(0, 4.08, -0.7) * UP, Color3.fromRGB(150, 170, 196), round, card)
	put("Stem", V(1.3, 0.6, 0.6), C(0, 4.7, -0.7) * UP, PaperUI.INK, round)
	local sign = put("Sign", V(7.2, 2.9, 0.16), C(0, 10.4, -DEEPNESS + 0.35), Color3.fromRGB(255, 232, 196), nil, card)
	model.WorldPivot, model.Parent = at, parent
	return model, counter, sign
end
-- A plane in a skin, `wide` studs across: its middle is its Root. Waits while its skin goes on; nil if it couldn't. (As
-- HangarStage makes its own: a whole-shape skin goes on again once it has its size.)
local function dealPlane(parent, at, skin, wide)
	local Looks = require(Scripts.PlaneLooks)
	local catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), Gameplay)
	local model = Instance.new("Model")
	model.Name = "DealPlane"
	local root = part(model, "Root", Vector3.one, at, Color3.new(1, 1, 1))
	root.Transparency, model.PrimaryPart, model.Parent = 1, root, parent
	if not require(Root.Shared.Aircraft).build(model, catalog:starterLoadout(), catalog, true) or not Looks.dressPreview(model, skin) then model:Destroy(); return nil end
	local size = model:GetExtentsSize()
	model:ScaleTo(wide / math.max(size.X, size.Z))
	if require(Root.Shared.SkinFit).has(skin) then Looks.dressPreview(model, skin) end
	-- A model on show: its skin's own flying movements and effects stop once it has its shape (they took the turning plate for hard
	-- turns in the air, and its stones and panels jittered: Alan 2026-12-23), and so small a plane's shadows only flicker on itself.
	task.wait(0.3)
	if not model.Parent then model:Destroy(); return nil end
	model:SetAttribute("Still", true)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then d.CastShadow = false
		elseif d:IsA("ParticleEmitter") or d:IsA("Light") or d:IsA("Trail") or d:IsA("Beam") then d.Enabled = false end
	end
	local middle = model:GetBoundingBox()
	root.PivotOffset = root.CFrame:ToObjectSpace(CFrame.new(middle.Position) * root.CFrame.Rotation)
	return model
end

-- What stands in the stall is what the shop's Featured page shows (Alan 2026-12-23: "it should be synced with the featured items in
-- the shop"): its big one on the turntable, the two beside it on strings (Deals.shown, the shop's own order). Each is its printed
-- card (`print(name, id, wide)`: a part) until its plane has its skin on; a trail, and everything on a first
-- visit's desk, stays a card (not with the plainer picture on, LightMode: cards alone looked like skins that never loaded, Alan 2026-12-23). While `parked()` in your own hangar the turntable eases from
-- side to side with the plane's top always to you (all the way round it was a thin line half the time), and the strings barely sway: a plane that flew out and looped drew the eye "in a bad way" (Alan, the same day).
local function showFeatured(folder, model, at, parked, owns, print)
	local S = STALL.scale
	local slots = {
		{ foot = Vector3.new(0, 5.75, -0.7) * S, wide = 5.9 * S, card = 4.6 * S },
		{ top = Vector3.new(2.65, 11.2, -0.3) * S, long = 3 * S, wide = 3.7 * S, card = 2.9 * S, yaw = -62 },
		{ top = Vector3.new(-2.65, 11.2, -0.3) * S, long = 3 * S, wide = 3.7 * S, card = 2.9 * S, yaw = -48 },
	}
	for i, slot in slots do
		if slot.top then slot.string = part(folder, "String", Vector3.new(slot.long, 0.12, 0.12), at, Color3.fromRGB(250, 244, 230), Enum.PartType.Cylinder) end
		slot.phase = i * 2.1
	end
	local Deals = require(Scripts.Deals)
	local shown, fill = "", 0
	-- Puts up the week's three; again when the week turns, or when you buy one and the shop moves it to the end.
	local function stock(plain)
		local list = Deals.shown(owns)
		local key = tostring(plain)
		for i in slots do key ..= " " .. (list[i] and list[i].id or "") end
		if key == shown then return end
		shown, fill = key, fill + 1
		local mine = fill
		for i, slot in slots do
			if slot.thing then slot.thing:Destroy() end
			slot.plane, slot.thing = nil, list[i] and print("Featured" .. i, list[i].id, slot.card)
		end
		if plain then return end
		task.spawn(function()
			for _ = 1, 3 do -- (one that fails to load is tried again)
				local missed = false
				for i, slot in slots do
					local item = list[i]
					if item and item.kind == "skin" and not slot.plane then
						local ok, plane = pcall(dealPlane, folder, at * CFrame.new(0, -80, 0), item.id, slot.wide) -- (dressed out of sight, under the desk)
						if mine ~= fill or not folder.Parent then if ok and plane then plane:Destroy() end return end
						if ok and plane then
							if slot.thing then slot.thing:Destroy() end
							slot.thing, slot.plane = plane, true
						else missed = true; warn("Shop stall plane: " .. item.id .. " " .. tostring(plane)) end
					end
				end
				if not missed then return end
				task.wait(5)
			end
		end)
	end
	-- Their tops lean to you: that is where the skin is.
	local LEAN, STAND = CFrame.Angles(math.rad(-24), 0, 0), CFrame.Angles(math.rad(-36), 0, 0) * CFrame.Angles(0, math.rad(-58), 0)
	local function draw(clock)
		for _, slot in slots do
			local thing = slot.thing
			if slot.top then
				local line = at * CFrame.new(slot.top) * CFrame.Angles(0, 0, math.rad(1.2 * math.sin(clock * 0.7 + slot.phase)))
				slot.string.CFrame = line * CFrame.new(0, -slot.long / 2, 0) * CFrame.Angles(0, 0, math.rad(90))
				if thing then
					local low = line * CFrame.new(0, -slot.long - (slot.plane and 0.3 or 0.8) * S, 0)
					thing:PivotTo(slot.plane and low * LEAN * CFrame.Angles(0, math.rad(slot.yaw), 0) or low)
				end
			elseif thing then
				local foot = at * CFrame.new(slot.foot)
				if slot.plane then thing:PivotTo(foot * CFrame.Angles(0, math.rad(STALL.sway * math.sin(clock * 2 * math.pi / STALL.slow)), 0) * STAND)
				else thing:PivotTo(foot * CFrame.new(0, -0.6 * S, -0.5 * S) * CFrame.Angles(math.rad(-6), 0, 0)) end
			end
		end
	end
	draw(0)
	local clock, checked = 0, nil
	local link
	-- Its time is the frames' own (`dt`): read off os.clock its speed changed a third from frame to frame, which showed.
	link = RunService.PreRender:Connect(function(dt)
		if not model.Parent then link:Disconnect(); return end -- (its hangar was cleared)
		if not parked() then checked = nil; return end
		if not checked or clock - checked > 5 then checked = clock; stock(Root:GetAttribute("FirstDesk") == true) end
		clock += dt
		draw(clock)
	end)
	return link
end

-- A freestanding die-cut mark. Both layers taper, with a separate round dot
-- and a thick coloured edge that shows as the mark turns.
local function bang(parent, at)
	local mark = Instance.new("Model")
	mark.Name = "Bang"
	local V, C = Vector3.new, CFrame.new
	local function layer(name, bottom, top, height, dot, z, thickness, colour, material)
		local stem = at * C(0, 0.94, z)
		part(mark, name .. "Stem", V(bottom, height, thickness), stem, colour, nil, material)
		local wing = (top - bottom) / 2
		for s = -1, 1, 2 do
			local edge = CFrame.fromMatrix(Vector3.zero, V(0, 0, s), V(s, 0, 0), Vector3.yAxis)
			part(mark, name .. "Taper", V(thickness, wing, height), stem * C(s * (bottom + wing) / 2, 0, 0) * edge, colour, Enum.PartType.Wedge, material)
		end
		part(mark, name .. "Dot", V(thickness, dot, dot), at * C(0, -1.7, z) * OUT, colour, Enum.PartType.Cylinder, material)
	end
	layer("Edge", 1.04, 1.72, 3.02, 1.5, 0.1, 0.62, Color3.fromRGB(184, 40, 25))
	layer("Face", 0.62, 1.28, 2.6, 1.08, -0.28, 0.26, Color3.fromRGB(148, 122, 61), Enum.Material.Neon)
	mark.WorldPivot, mark.Parent = at, parent
	return mark
end

-- The peg doll, designed by Astra 6.3 from plain parts (Alan 2026-12-18; orders, notes and previews in
-- .planning/hangar-look/mechanic/astra/ and astra2/): a turned peg in blue overalls whose straps go over his shoulders
-- and down his back, a buttercream shirt, a round wooden head with a peaked cap, a card wrench in his own left hand.
-- Carved wood under the paint (Roblox's Wood grain), with an old toy's wear: chips to bare wood, rubbed paint, two tooth
-- marks on the wrench hand. 110 parts.
local mechanic
do
	local DENIM = Color3.fromRGB(52, 98, 190)
	local PEAK = Color3.fromRGB(42, 80, 161)
	local SHIRT = Color3.fromRGB(255, 228, 165)
	local WOOD = Color3.fromRGB(255, 207, 158)
	local SOLE = Color3.fromRGB(178, 117, 65)
	local CHEEK = Color3.fromRGB(236, 138, 128)
	local YELLOW = Color3.fromRGB(240, 185, 30)
	local STEEL = Color3.fromRGB(94, 108, 134)
	local BARE = Color3.fromRGB(246, 202, 139)
	local EDGE = Color3.fromRGB(193, 133, 79)
	local FADED = Color3.fromRGB(91, 137, 211)
	local PIT = Color3.fromRGB(151, 94, 48)

	-- (HangarWalls.figure: the Crash Course stands him on the runway with three guns.)
	-- tall is sole to bare crown. Feet on at, facing -Z, his own right is +X.
	-- Returns the wrench arm and its shoulder frame for any angle up from hanging.
	function mechanic(parent, at, tall)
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
end

-- api.goals(): the goals board was tapped. api.rewards(): the treasure chest was tapped. api.shop(): the shop's stall was tapped. api.owns(id): is this look yours. api.pit(): the mechanic or his sign was tapped. api.name(): the name of the plane on the desk. api.boxes(stat, value): how
-- many of the Pit stop sheet's five boxes that much Health or Lift fills.
-- The hangar on the desk named `desk` ("DeskSouth3": a plane's Desk attribute, its pilot's own seat), or nil.
local hangars = {}
function HangarWalls.hangarOf(desk)
	if hangars[desk] and hangars[desk].Parent then return hangars[desk] end
	local part = workspace:FindFirstChild("Arena") and workspace.Arena:FindFirstChild(desk)
	if not part then return nil end
	-- (the pilot's home, as the server makes it: FlightService)
	local home = CFrame.new(part.Position + Vector3.new(0, part.Size.Y / 2 + 2.8, 0)) * CFrame.Angles(0, desk:find("North") and math.pi or 0, 0)
	hangars[desk] = Throw.hangarAt((home * CFrame.new(0, 0, Gameplay.service.hangar_back_studs)).Position)
	return hangars[desk]
end
local FAR = 450 -- another pilot's boards are written only within this many studs of your camera
local FAR_MINE = 900 -- your own: a board is a dozen pixels tall there, and one without a limit costs the same from anywhere in town
local WAVE_SEEN = 700 -- studs: past this the mechanic is a few pixels tall, and his wave rests
local GONE = 200 -- a hangar whose pilot has had no plane for this many refreshes (20 s) is cleared

function HangarWalls.new(playerGui, api)
	-- Every pilot's hangar is furnished on every screen (Alan 2026-12-18: its things are real parts of the hangar, seen
	-- from outside and in the launch). rooms[hangar] = { hangar, mine, folder, guis, slipsAt, slips, cells, name, words,
	-- wave, list, goals, gone }: `mine` is your own seat's hangar (it has the sign, your own goals and your plane's name;
	-- another pilot's shows their goals and their name).
	local rooms = {}
	local missions
	local missionsKey = "" -- what your own cork shows, as words: the slips are redrawn only when this changes
	local parkedIn -- the hangar your plane is parked in now, or nil

	-- Under the mouse pointer a thing you can click lights up a little (Alan 2026-12-18: "so that we can know that
	-- they're clickable"; a phone has no pointer, its help notes say it instead). `allowed()`: can it be clicked now.
	-- Returns blink(): the same light flashing green twice, to say "something here is waiting for you" without the
	-- pointer (Alan 2026-12-18: "it blinks one, blinks twice whenever you get to your hangar ... every 10 seconds").
	-- green(): true while something waits there, and the pointer's light is green too (Alan, the same night).
	-- call: a Root attribute's name; while it is set (and the thing can be clicked) the light stays on in yellow and
	-- breathes: the first visit pointing at the mechanic in his own shape, no square (Alan 2026-12-18; FirstVisit).
	-- A clear pane that takes taps (the pointer's ray has to find it): `does` runs for a plane parked in this hangar.
	local function tapPane(room, name, size, at, allowed, does)
		local pane = part(room.folder, name, size, at, Color3.new(1, 1, 1))
		pane.Transparency, pane.CanQuery = 1, true
		local gui = paperGui(playerGui, "Hangar" .. name, pane, Enum.NormalId.Front, Vector2.zero)
		table.insert(room.guis, gui)
		local button = Instance.new("TextButton")
		button.Name, button.Text, button.BackgroundTransparency, button.Size, button.Parent = "Open", "", 1, UDim2.fromScale(1, 1), gui
		button.Activated:Connect(function() if allowed() then does() end end)
		return button, pane
	end
	local sheens = 0 -- (how many lights were made: each thing's place in its hangar's pass)
	local function glow(buttons, model, allowed, green, call)
		local white = Color3.new(1, 1, 1)
		local light = Instance.new("Highlight")
		light.OutlineTransparency = 0
		light.DepthMode, light.Enabled = Enum.HighlightDepthMode.Occluded, false
		-- Only there while it shines: switched off but still in its model, it had Roblox draw that model piece by piece, even hidden (61 of
		-- them: 917 of 1,581 draw calls and 130,000 triangles, 2026-12-26).
		light:GetPropertyChangedSignal("Enabled"):Connect(function() light.Parent = if light.Enabled then model else nil end)
		model.Destroying:Once(function() light:Destroy() end)
		local over, blinking, calling = false, false, false
		local function paint() -- as the pointer has it
			if calling then return end
			local tint = green ~= nil and green() and BLINK or white
			light.FillColor, light.OutlineColor, light.FillTransparency, light.Enabled = tint, tint, tint == white and 0.82 or 0.6, over
		end
		paint()
		if call then
			local breathe = game:GetService("TweenService"):Create(light,
				TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { FillTransparency = 0.3 })
			Root:GetAttributeChangedSignal(call):Connect(function()
				calling = Root:GetAttribute(call) == true and allowed()
				if calling then
					light.FillColor, light.OutlineColor, light.FillTransparency, light.OutlineTransparency, light.Enabled = CALL, CALL, 0.72, 0, true
					breathe:Play()
				else
					breathe:Cancel()
					paint()
				end
			end)
		end
		for _, button in buttons do
			button.MouseEnter:Connect(function() over = allowed(); if not blinking then paint() end end)
			button.MouseLeave:Connect(function() over = false; if not blinking then paint() end end)
		end
		-- A phone has no pointer: about every 10 s a soft white light passes over each thing you can tap, one after the
		-- other (Alan 2026-12-18: "a gliding sheen ... maybe like every like 10 seconds"). A shape's light cannot show a
		-- band moving inside it, so the glide is the light travelling from thing to thing: goals, clipboard, chest, shop stall, mechanic.
		sheens += 1
		local turn = (sheens - 1) % 5
		local pass = game:GetService("TweenService"):Create(light,
			TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true), { FillTransparency = 0.5, OutlineTransparency = 0 })
		task.spawn(function()
			while model.Parent do
				task.wait(SHEEN_EVERY)
				if UserInputService.PreferredInput == Enum.PreferredInput.Touch and allowed() then
					task.wait(turn * 0.3)
					if not (over or blinking or calling) then
						light.FillColor, light.OutlineColor, light.FillTransparency, light.OutlineTransparency, light.Enabled = white, white, 1, 1, true
						pass:Play()
						pass.Completed:Wait()
						light.OutlineTransparency = 0
						if not (blinking or calling) then paint() end
					end
				end
			end
		end)
		return function()
			if blinking then return end
			blinking = true
			task.spawn(function()
				pass:Cancel()
				light.OutlineTransparency = 0
				for _ = 1, 2 do
					light.FillColor, light.OutlineColor, light.FillTransparency, light.Enabled = BLINK, BLINK, 0.55, true
					task.wait(0.24)
					light.Enabled = false
					task.wait(0.18)
				end
				blinking = false
				paint()
			end)
		end, light
	end

	-- A spot on the cork as you see it: `x` studs right of its middle, `y` up, turned `turn` degrees.
	local function onCork(room, x, y, turn) return room.slipsAt * CFrame.new(-x, y, 0) * CFrame.Angles(0, 0, math.rad(turn or 0)) end
	-- A torn cream slip of `w` x `h` studs at `at` on the cork, with its picture canvas (pixels).
	local function slip(room, name, at, w, h, turn)
		local p = part(room.folder, name, Vector3.new(w, h, 0.05), at, Color3.new(1, 1, 1))
		p.Transparency = 1
		local gui, px = paperGui(playerGui, "Hangar" .. name, p, Enum.NormalId.Front, Vector2.new(w, h))
		gui.MaxDistance = room.mine and FAR_MINE or FAR
		local paper = frame(gui, "Paper", 0, 0, px.X, px.Y)
		dress(paper, "cream", turn)
		return p, gui, paper, px
	end

	-- When a pilot has no shared goals, pin up a flight doodle. No invented progress.
	local function flightSketch(room)
		local p, gui, paper, px = slip(room, "FlightSketch", onCork(room, 0, -2.6, -2), 23, 13.8, 1)
		local function stroke(colour, x1, y1, x2, y2, weight)
			local a, b = Vector2.new(x1, y1) * px, Vector2.new(x2, y2) * px
			local mid, delta = (a + b) / 2, b - a
			local w, h = delta.Magnitude + weight, weight
			crayonLine(paper, colour, mid.X - w / 2, mid.Y - h / 2, w, h).Rotation = math.deg(math.atan2(delta.Y, delta.X))
		end
		-- Two folded wings and the crease, with a loop of dashed crayon behind the tail.
		stroke(BLUE, 0.41, 0.39, 0.88, 0.18, 12)
		stroke(BLUE, 0.88, 0.18, 0.69, 0.76, 12)
		stroke(BLUE, 0.69, 0.76, 0.56, 0.52, 12)
		stroke(BLUE, 0.56, 0.52, 0.41, 0.39, 12)
		stroke(BLUE, 0.56, 0.52, 0.88, 0.18, 9)
		stroke(BLUE, 0.56, 0.52, 0.54, 0.68, 9)
		stroke(BLUE, 0.54, 0.68, 0.61, 0.62, 9)
		for _, dash in { {0.1, 0.72, 0.16, 0.74}, {0.2, 0.72, 0.25, 0.66}, {0.27, 0.6, 0.26, 0.52},
			{0.23, 0.49, 0.19, 0.53}, {0.18, 0.59, 0.2, 0.65}, {0.25, 0.72, 0.3, 0.77},
			{0.34, 0.78, 0.39, 0.75}, {0.43, 0.71, 0.48, 0.64} } do
			stroke(RED, dash[1], dash[2], dash[3], dash[4], 10)
		end
		pin(p, p.CFrame * CFrame.new(10, 5.5, 0), BLUE, 1.2)
		pin(p, p.CFrame * CFrame.new(-10, 5.5, 0), GREEN, 1.2)
		room.slips = { p, gui }
	end

	-- The goals: three wide slips stacked under the title, the goal written on the left, its progress in a column on the
	-- right (crayon tallies up to 10, a box for a one-off, "120 / 350" beyond, a gold star once done); a big pin at each
	-- slip's left end and a small one at its right.
	local function drawGoals(room)
		for _, g in room.slips do g:Destroy() end
		room.slips = {}
		local list = room.list or {}
		if #list == 0 then flightSketch(room); return end
		for i = 1, math.min(3, #list) do
			local m = list[i]
			local w, h = GOAL.w, GOAL.h
			local at = onCork(room, 0, GOAL.top - (i - 1) * (h + GOAL.gap), ({ -0.8, 0.6, -0.4 })[i])
			local p, gui, paper, px = slip(room, "Goal" .. i, at, w, h, i - 1)
			local now, target = Missions.counts(m)
			-- Leave room for the wording when only a few tallies, a star or a box are needed.
			local column = PROGRESS * PPS
			if now >= target or target == 1 then column = 4 * PPS
			elseif target <= 10 then column = math.clamp(20 * target + 12, 4 * PPS, column) end
			local inset = MARGIN * PPS
			local tall = px.Y * 0.82
			local text = Missions.describe(m):gsub(" in one match", "\nin one match")
			local words = write(paper, "Words", text, inset * 1.83, px.Y * 0.085, px.X - 3.34 * inset - column, px.Y * 0.84, GOAL.size)
			words.TextYAlignment, words.LineHeight = Enum.TextYAlignment.Center, 0.9
			local cx, cy = px.X - inset - column / 2, px.Y / 2 -- the column's middle
			if now >= target then
				image(paper, "Star", Assets.results.goldStar, cx - 34, cy - 32, 68, 64, 8)
			elseif target == 1 then
				local tick = frame(paper, "Box", cx - 22, cy - 22, 44, 44, 3)
				local edge = Instance.new("UIStroke")
				edge.Color, edge.Thickness, edge.Parent = PaperUI.INK, 4, tick
			elseif target <= 10 then
				local step = math.min(20, column / target)
				for k = 1, target do
					local mark = write(paper, "Tally" .. k, "|", cx + (k - 1 - (target - 1) / 2) * step - 10, cy - 35, 20, 70, 65, Enum.TextXAlignment.Center)
					if k > now then mark.TextColor3 = FADED; mark:FindFirstChildOfClass("UIStroke").Color = FADED end
				end
			else
				local progress = PaperUI.commas(now) .. " / " .. PaperUI.commas(target)
				write(paper, "Count", progress, cx - column / 2, cy - tall / 2, column, tall, GOAL.size, Enum.TextXAlignment.Center)
			end
			local colour = ({ BLUE, PURPLE, GREEN })[i]
			pin(p, p.CFrame * CFrame.new(w / 2 - 0.85, h / 2 - 0.86, 0), colour, 1.05)
			pin(p, p.CFrame * CFrame.new(-(w / 2 - 1.02), h / 2 - 0.78, 0), colour, 0.84)
			table.insert(room.slips, p)
			table.insert(room.slips, gui)
		end
	end

	local function build(hangar, planeZ, mine)
		local folder = Instance.new("Folder")
		folder.Name = "HangarWalls"
		local guis = {}
		local half = hangar.Size / 2
		local floor = hangar.CFrame * CFrame.new(0, -half.Y + FLOOR, planeZ) -- the floor under the parked plane, looking at the mouth
		local spots = workshop(folder, floor)
		backFlaps(folder, hangar)
		-- Left: the cork board of today's goals, golden in a honey wood frame.
		local cork, size = copy("Cork", CORK_WIDTH, TALL)
		local corkAt = spots.cork * CFrame.new(0, 0, -size.Z / 2)
		cork:PivotTo(corkAt)
		cork.Parent = folder
		local face
		for _, d in cork:GetDescendants() do
			if d:IsA("Decal") then face, d.Color3 = d.Parent, Color3.fromRGB(255, 205, 140) -- (warmer: the model's cork is pale)
			elseif d:IsA("BasePart") and d.Material == Enum.Material.Wood then d.Color = HONEY
			elseif d:IsA("BasePart") and d.Transparency > 0 then d.Transparency = 1 -- (the model's brown glaze over the cork)
			end
		end
		face.Color = CORK
		local slipsAt = corkAt * CFrame.new(0, 0, -(faceDepth(cork, face) + 0.06))
		local room = { hangar = hangar, mine = mine, folder = folder, guis = guis, slipsAt = slipsAt, slips = {} }
		local title, gui, paper, px = slip(room, "GoalsTitle", onCork(room, TITLE.x, TITLE.y, 2), TITLE.w, TITLE.h, 2)
		table.insert(guis, gui)
		local words = write(paper, "Words", "Today's goals", px.X * 0.08, px.Y * 0.03, px.X * 0.84, px.Y * 0.74, TITLE.size, Enum.TextXAlignment.Center)
		words.TextYAlignment = Enum.TextYAlignment.Bottom
		crayonLine(paper, RED, px.X * 0.18, px.Y * 0.74, px.X * 0.64, 9).Rotation = -1.5
		pin(folder, title.CFrame * CFrame.new(TITLE.w / 2 - 1.1, TITLE.h / 2 - 0.8, 0), RED, 1.3)
		pin(folder, title.CFrame * CFrame.new(-(TITLE.w / 2 - 0.7), -0.4, 0), RED, 1)
		-- (a tap anywhere on the cork opens Missions: the mouse's ray must find the cork's part)
		face.CanQuery = true
		local tapGui = paperGui(playerGui, "HangarGoalsTap", face, Enum.NormalId.Front, Vector2.zero)
		table.insert(guis, tapGui)
		local tap = Instance.new("TextButton")
		tap.Name, tap.Text, tap.BackgroundTransparency, tap.Size = "Open", "", 1, UDim2.fromScale(1, 1)
		tap.Parent = tapGui
		tap.Activated:Connect(function() if mine or parkedIn == hangar then api.goals() end end)
		room.blink = glow({ tap }, cork, function() return mine or parkedIn == hangar end, function() return mine and Missions.waiting(missions) > 0 end)

		-- Right: the tan pegboard (its dark back shows through the holes; a tan rim over the back's edge, blue caps on
		-- the corners), your plane's clipboard on it and two crayons on hooks.
		local peg, pegSize = copy("Pegboard", PEG_WIDTH, TALL)
		local pegAt = spots.pegboard * CFrame.new(0, 0, -pegSize.Z / 2)
		peg:PivotTo(pegAt)
		peg.Parent = folder
		for _, d in peg:GetDescendants() do
			if d:IsA("PartOperation") and d.Material ~= Enum.Material.Wood then d.UsePartColor, d.Color, d.Material = true, TAN, Enum.Material.SmoothPlastic end
		end
		local front = pegSize.Z / 2
		local rim, deep = 1.5, pegSize.Z + 0.5
		for _, s in { -1, 1 } do
			part(folder, "PegRim", Vector3.new(pegSize.X, rim, deep), pegAt * CFrame.new(0, s * (pegSize.Y - rim) / 2, -0.25), RIM, nil, Enum.Material.Wood)
			part(folder, "PegRim", Vector3.new(rim, pegSize.Y - 2 * rim, deep), pegAt * CFrame.new(s * (pegSize.X - rim) / 2, 0, -0.25), RIM, nil, Enum.Material.Wood)
			for _, t in { -1, 1 } do
				part(folder, "PegCap", Vector3.new(0.5, 1.5, 1.5), pegAt * CFrame.new(s * (pegSize.X - rim) / 2, t * (pegSize.Y - rim) / 2, -(front + 0.7)) * OUT, BLUE, Enum.PartType.Cylinder)
			end
		end
		local clip, clipSize = copy("Clipboard", CLIP.w, CLIP.h)
		clip:PivotTo(pegAt * CFrame.new(-CLIP.x, -0.2, -(front + clipSize.Z / 2 + 0.05)))
		clip.Parent = folder
		crayon(folder, pegAt * CFrame.new(-10.25, 7.15, -(front + 0.85)), RED)
		crayon(folder, pegAt * CFrame.new(-10.25, 3, -(front + 0.85)), BLUE)
		-- The whole board opens the Pit stop sheet, as the mechanic does: the goals board across from it can be tapped, and
		-- a tap on your plane's name did nothing (the click check, 2026-12-20).
		local function here() return parkedIn == hangar end
		local plan = tapPane(room, "PlaneTap", Vector3.new(pegSize.X, pegSize.Y, 0.05), pegAt * CFrame.new(0, 0, -(front + 2)), here, api.pit)
		glow({ plan }, clip, here)
		-- The page: a flat piece of its own on the clipboard's paper, upright, so its picture is cut at the page's edges (a
		-- turned picture frame is never cut, and the paper's own faces would need a quarter turn).
		local sheet = clip:FindFirstChild("Paper", true)
		local pageSize = Vector2.new(CLIP.w - 1, sheet.Size.Z - 0.1) -- (wider than the model's paper: most of the board)
		local pageAt = clip:GetPivot().Rotation + sheet.Position + clip:GetPivot().LookVector * 0.04 + clip:GetPivot().UpVector * 0.1
		local pagePart = part(folder, "Page", Vector3.new(pageSize.X, pageSize.Y, 0.05), pageAt, Color3.new(1, 1, 1))
		pagePart.Transparency = 1
		gui, px = paperGui(playerGui, "HangarPlane", pagePart, Enum.NormalId.Front, pageSize)
		gui.MaxDistance = mine and FAR_MINE or FAR
		table.insert(guis, gui)
		local page = frame(gui, "Page", 0, 0, px.X, px.Y)
		page.ClipsDescendants = true
		-- The page, written on the notebook paper: the plane's name on a ruled line with a blue crayon line under it, then
		-- Health and Lift two ruled lines apart, each its name and five crayon cells, right of the red margin line.
		-- (Nothing here sits in a turned frame: a turned frame's pictures are never cut, and the cells fill by being cut.)
		local s = px.X / SHEET.w -- the picture's pixels to the page's
		image(page, "Paper", Assets.hangarShelf.statsPaper, 0, -SHEET.top * s, px.X, SHEET.h * s)
		local fall = math.tan(math.rad(SHEET.slope))
		-- Where the ruled line `foot` is at `x` across (the picture's pixels), down the page (the page's).
		local function ruled(foot, x) return (foot - SHEET.top + (x - SHEET.w / 2) * fall) * s end
		-- Words standing on the ruled line `foot` from `x`, `w` wide, turned with the line (the picture's pixels).
		local function words(name, text, foot, x, w, size, align)
			local label = write(page, name, text, x * s, ruled(foot, x + w / 2) - size * (1.25 - DROP) * s, w * s, size * 1.25 * s, size * s, align)
			label.TextYAlignment, label.Rotation = Enum.TextYAlignment.Bottom, SHEET.slope
			return label
		end
		local wide, mid = SHEET.right - SHEET.left, (SHEET.left + SHEET.right) / 2
		local name = words("Name", "", SHEET.title, SHEET.left, wide, NAME, Enum.TextXAlignment.Center)
		-- Leave room under the metal clip when a long name needs two ruled lines.
		name.LineHeight = 0.94
		local under = crayonLine(page, BLUE, 0, ruled(SHEET.title, mid) + 8 * s, 0, 12 * s)
		under.Rotation = SHEET.slope
		name:GetPropertyChangedSignal("TextBounds"):Connect(function() -- (the crayon line is as long as the name)
			local w = math.min(wide * s, name.TextBounds.X * 1.05)
			under.Position, under.Size = UDim2.fromOffset(mid * s - w / 2, under.Position.Y.Offset), UDim2.fromOffset(w, 12 * s)
		end)
		local cell = CELL * s
		local first = SHEET.right - (CELLS * (CELL + GAP) - GAP)
		local cells = {}
		for n, row in { { "Health", "red" }, { "Lift", "orange" } } do
			local stat, colour = row[1], row[2]
			local foot = SHEET.rows[n]
			words(stat, stat, foot, SHEET.left, first - 12 - SHEET.left, ROW)
			local list = {}
			for k = 1, CELLS do
				local x = first + (k - 1) * (CELL + GAP)
				local y = ruled(foot, x + CELL / 2) - (CELL + 6) * s
				local empty = image(page, stat .. "Cell" .. k, Assets.hangar.bar.empty, x * s, y, cell, cell)
				local fill = frame(page, stat .. "Fill" .. k, x * s, y, cell, cell)
				fill.ClipsDescendants = true
				image(fill, "Crayon", Assets.hangar.bar[colour], 0, 0, cell, cell)
				local hatch = frame(page, stat .. "Hatch" .. k, x * s, y, cell, cell)
				hatch.Visible = false
				for j = -1, 1 do -- three red crayon strokes across the cell: health a Repair gives back
					local long = (j == 0 and 0.8 or 0.42) * cell
					local stroke = frame(hatch, "Stroke", (0.5 + j * 0.22) * cell - long / 2, (0.5 + j * 0.22 - 0.06) * cell, long, cell * 0.12, -45)
					stroke.BackgroundTransparency, stroke.BackgroundColor3 = 0.15, RED
				end
				list[k] = { empty = empty, clip = fill, hatch = hatch, size = cell }
			end
			cells[stat] = list
		end
		room.cells, room.name = cells, name

		-- Nearest end of the cork. Offset the mark toward the pilot so it clears the goal pins.
		local treasure = floor * CFrame.new(-34, 0, -6.65) * CFrame.Angles(0, math.rad(-107), 0)
		local box = chest(folder, treasure, 0.86, mine)
		local above = floor * Vector3.new(-34.75, 10.4, -5.19)
		local mark = bang(folder, CFrame.lookAt(above, floor * Vector3.new(0, 10.5, 22.8)) * CFrame.Angles(0, math.rad(-20), math.rad(-10)))
		-- The chest is the Treasure Map's door (Alan 2026-12-18). While your plane is parked here: a tap opens the map (a
		-- clear pane in front of it, facing the desk camera, takes the tap; the pointer lights it up), it hops twice
		-- with its lid bumping, and while a prize waits the mark shows over it, bobbing and turning. Nobody else sees
		-- your mark; in every other hangar the chest just stands there.
		local eye = floor * Vector3.new(0, 10, 24)
		local sole = treasure.Position
		local chestPane = part(folder, "ChestTap", Vector3.new(8.6, 7.4, 0.05), CFrame.lookAt(sole, Vector3.new(eye.X, sole.Y, eye.Z)) * CFrame.new(0, 3.2, -3.6), Color3.new(1, 1, 1))
		chestPane.Transparency, chestPane.CanQuery = 1, true
		local chestGui = paperGui(playerGui, "HangarChestTap", chestPane, Enum.NormalId.Front, Vector2.zero)
		table.insert(guis, chestGui)
		local open = Instance.new("TextButton")
		open.Name, open.Text, open.BackgroundTransparency, open.Size, open.Parent = "Open", "", 1, UDim2.fromScale(1, 1), chestGui
		open.Activated:Connect(function() if parkedIn == hangar then api.rewards() end end)
		glow({ open }, box, function() return parkedIn == hangar end)
		-- (the mark over it is the chest's too: its own pane, there while the mark is)
		local _, markPane = tapPane(room, "MarkTap", Vector3.new(4.5, 6, 0.05), mark:GetPivot() * CFrame.new(0, 0, -0.6), function() return parkedIn == hangar end, api.rewards)
		local lid = box.Lid
		local lidHome, markHome, markParts = treasure:ToObjectSpace(lid:GetPivot()), mark:GetPivot(), mark:GetChildren()
		local shown, resting, began, here = true, true, os.clock(), false
		room.chest = RunService.Heartbeat:Connect(function()
			if not box.Parent then room.chest:Disconnect(); return end -- (its hangar was cleared)
			local now, parked = os.clock(), parkedIn == hangar
			if not parked and resting and not shown then here = false; return end -- (nobody parked: nothing here moves)
			local me = Players.LocalPlayer -- (nil in the editor's preview)
			local waiting = parked and me ~= nil and (me:GetAttribute("PlaytimeReady") or 0) > 0
			local every = waiting and CHEST_SOON or CHEST_EVERY
			if parked and not here then began = now - every + 1 end -- (a second after you arrive, the first hops)
			here = parked
			if now - began >= every then began = now end
			local t, lift = now - began, 0
			if parked and t < 2 * HOP then
				local h = t % HOP
				lift = h > 0.15 and h < 0.49 and LIFT * (1 - ((h - 0.32) / 0.17) ^ 2) or 0
				local at = treasure * CFrame.new(0, lift, 0) * CFrame.Angles(0, 0, math.rad(along(ROLL, h)))
				box:PivotTo(at)
				lid:PivotTo(at * lidHome * CFrame.Angles(math.rad(along(LID, h)), 0, 0))
				resting = false
			elseif not resting then
				resting = true
				box:PivotTo(treasure)
				lid:PivotTo(treasure * lidHome)
			end
			if waiting ~= shown then
				shown = waiting
				for _, p in markParts do p.Transparency = waiting and 0 or 1 end
				markPane.CanQuery = waiting
			end
			if waiting then
				local turn = now / 1.6 * 2 * math.pi
				mark:PivotTo(markHome * CFrame.new(0, 0.2 - 0.2 * math.cos(turn) + lift * 0.25, 0)
					* CFrame.Angles(0, math.rad(13 * math.sin(turn)), math.rad(4 * math.sin(turn + 1))))
			end
		end)

		-- The shop: its stall on the floor past the goals board, turned to the pilot. In every hangar; it opens the shop for whoever
		-- is parked here, and is stocked in your own only.
		local S = STALL.scale
		local stallFeet = floor * Vector3.new(STALL.x, 0, STALL.z)
		local stallAt = CFrame.lookAt(stallFeet, Vector3.new(eye.X, stallFeet.Y, eye.Z)) * CFrame.Angles(0, math.rad(STALL.turn), 0)
		local shop, counter, sign = stall(folder, stallAt, mine)
		shop:ScaleTo(S)
		local function onStall(name, on)
			local made, size = paperGui(playerGui, name, on, Enum.NormalId.Front, Vector2.new(on.Size.X, on.Size.Y))
			made.PixelsPerStud = PPS / S -- (its words grow with it)
			made.MaxDistance = mine and FAR_MINE or FAR
			table.insert(guis, made)
			return made, size / S
		end
		gui, px = onStall("HangarShopSign", sign)
		write(gui, "Words", "SHOP", 0, px.Y * 0.16, px.X, px.Y * 0.84, STALL.size, Enum.TextXAlignment.Center).TextYAlignment = Enum.TextYAlignment.Center
		gui, px = onStall("HangarShopCounter", counter)
		local pic = require(Scripts.TreasureMapLayout).pieces.plane
		local wide = px.X * 0.27
		local sticker = image(gui, "Plane", Assets.playtime.map.sheets[pic.sheet], px.X * 0.52, px.Y * 0.5 - wide * pic.h / pic.w / 2, wide, wide * pic.h / pic.w)
		sticker.ImageRectOffset, sticker.ImageRectSize = Vector2.new(pic.rx, pic.ry), Vector2.new(pic.w, pic.h)
		for i, dash in { { 0.17, 0.76, -8 }, { 0.235, 0.62, -42 }, { 0.305, 0.52, 0 }, { 0.375, 0.6, 38 }, { 0.44, 0.72, 10 }, { 0.505, 0.66, -30 } } do
			crayonLine(gui, Color3.fromRGB(255, 250, 235), (dash[1] - 0.022) * px.X, (dash[2] - 0.03) * px.Y, px.X * 0.044, px.Y * 0.06).Rotation = dash[3]
		end
		local shopTap, stallPane = tapPane(room, "ShopTap", Vector3.new(11.2 * S, 14.9 * S, 0.05), stallAt * CFrame.new(0, 7.45 * S, -4 * S), function() return parkedIn == hangar end, api.shop)
		room.stallPane = stallPane
		glow({ shopTap }, shop, function() return parkedIn == hangar end)
		if mine then
			room.show = showFeatured(folder, shop, stallAt, function() return parkedIn == hangar and (not api.finished or api.finished() >= 3) end, api.owns, function(name, id, across)
				local sheet, cell, at = require(Scripts.ChestOpening).print(id)
				if not sheet then return nil end
				local paper = part(folder, name, Vector3.new(across, across * cell.Y / cell.X, 0.12), stallAt, Color3.fromRGB(255, 248, 232))
				local face, size = onStall("Hangar" .. name, paper)
				local shot = image(face, "Print", sheet, 0, 0, size.X, size.Y)
				shot.ImageRectSize, shot.ImageRectOffset = cell, at
				paper.Destroying:Connect(function() face:Destroy() end)
				return paper
			end)
		end

		-- The mechanic: in every hangar. His wave, his shadow and his sign are in your own only ("only yours talks").
		local guy = Instance.new("Model")
		guy.Name = "Mechanic"
		local stand = spots.mechanic
		local feet = stand.Position
		local wrench, armAt = mechanic(guy, stand, GUY_TALL)
		guy.Parent = folder
		local camera = floor * Vector3.new(0, 10, 24) -- (about the desk camera's eye)
		guy.WorldPivot = stand
		local tapped -- when he was last tapped (os.clock), nil while he still waves for attention
		local targets = {}
		if mine then
			local hinge = CFrame.new(ROCK_AT * GUY_TALL, 0, 0)
			local angle, rock, rocked = 123, 0, 0
			local was = stand
			room.wave = RunService.Heartbeat:Connect(function()
				if not guy.Parent then room.wave:Disconnect(); return end -- (his hangar was cleared)
				InView.look()
				if not room.walk and not InView.sees(feet, 30) or (workspace.CurrentCamera.CFrame.Position - feet).Magnitude > WAVE_SEEN then return end
				local now = os.clock()
				if not tapped then angle, rock = pose(WAIT, now % 2.8)
				elseif now - tapped < 0.76 then angle, rock = pose(room.hop, now - tapped)
				else angle, rock = pose(IDLE, (now - tapped - 0.76) % 3.6) end
				-- (bolting a gun on: over to the plane and back, HangarBench)
				local at, arm = stand, angle
				if room.walk then
					at, arm = room.walk(now)
					if not at then room.walk, at, arm = nil, stand, angle end
				end
				local lean = at * hinge * CFrame.Angles(0, 0, math.rad(rock)) * hinge:Inverse()
				if rock ~= rocked or at ~= was then rocked, was = rock, at; guy:PivotTo(lean) end
				wrench:PivotTo(lean * stand:ToObjectSpace(armAt(arm)))
			end)
			room.tapped = function() -- the hop starts from wherever his arm is
				room.hop = { { 0, angle, rock }, table.unpack(TAPPED) }
				tapped = os.clock()
			end
			-- (his sign: a paper in the little wooden holder at his waist)
			local signPart = part(folder, "Sign", Vector3.new(SIGN.w, SIGN.h, 0.05), spots.sign * CFrame.new(0, 0, -0.12), Color3.new(1, 1, 1))
			signPart.Transparency, signPart.CanQuery = 1, true
			gui, px = paperGui(playerGui, "HangarMechanicSign", signPart, Enum.NormalId.Front, Vector2.new(SIGN.w, SIGN.h))
			table.insert(guis, gui)
			local signPaper = frame(gui, "Paper", 0, 0, px.X, px.Y)
			dress(signPaper, "row", 1)
			room.words = write(signPaper, "Words", "", px.X * 0.1, px.Y * 0.12, px.X * 0.8, px.Y * 0.76, SIGN.size, Enum.TextXAlignment.Center)
			room.words.TextYAlignment = Enum.TextYAlignment.Center
			table.insert(targets, gui)
			-- The Crash Course's mechanic holds out three guns before the desk: this one, his holder and his sign step out meanwhile (two of him
			-- stood there, 2026-12-24).
			local sign = gui
			local away = Root:GetAttributeChangedSignal("DeskAway"):Connect(function()
				local gone = Root:GetAttribute("DeskAway") == true
				local pieces = guy:GetDescendants()
				for _, d in folder:GetChildren() do if d.Name:match("^Ticket") then table.insert(pieces, d); for _, each in d:GetDescendants() do table.insert(pieces, each) end end end
				for _, d in pieces do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = gone and 1 or 0 end end
				sign.Enabled = not gone
			end)
			guy.Destroying:Once(function() away:Disconnect() end)
		else
			for _, d in guy:GetDescendants() do if d:IsA("BasePart") then d.CastShadow = false end end
			for _, d in folder:GetChildren() do if d.Name:match("^Ticket") then d:Destroy() end end -- (no sign, no holder)
		end
		-- (taps: the sign, and a clear pane in front of him, bigger than he is, facing the camera; they open the Pit stop
		-- sheet in your own hangar, and in anyone's while your plane is parked in it)
		local pane = part(folder, "MechanicTap", Vector3.new(GUY_TALL * 0.8, GUY_TALL * 1.15, 0.05), CFrame.lookAt(feet, Vector3.new(camera.X, feet.Y, camera.Z)) * CFrame.new(0, GUY_TALL * 0.55, -GUY_TALL * 0.26), Color3.new(1, 1, 1))
		pane.Transparency, pane.CanQuery = 1, true
		table.insert(targets, pane)
		room.pane = pane
		local buttons = {}
		for _, target in targets do
			-- (The sign's button lies on the sign's own paper: as a second layer on the same face it never got a tap, and the
			-- sign stands in front of the pane. Alan 2026-12-20: "the sign is part of him".)
			local over = target
			if target == pane then over = paperGui(playerGui, "HangarMechanicTap", pane, Enum.NormalId.Front, Vector2.zero); table.insert(guis, over) end
			local button = Instance.new("TextButton")
			button.Name, button.Text, button.BackgroundTransparency, button.Size, button.ZIndex = "Open", "", 1, UDim2.fromScale(1, 1), 10
			button.Parent = over
			table.insert(buttons, button)
			button.Activated:Connect(function()
				if parkedIn ~= hangar then return end
				if room.tapped then room.tapped() end
				api.pit()
			end)
		end
		glow(buttons, guy, function() return parkedIn == hangar end, nil, "MechanicCall")
		-- The workbench (HangarBench): in every hangar; in yours, what FirstVisit says comes next stands on it.
		local benchFeet = floor * Vector3.new(Bench.AT.X, 0, -Bench.AT.Z)
		local benchAt = CFrame.lookAt(benchFeet, Vector3.new(eye.X, benchFeet.Y, eye.Z))
		local table_ = Bench.build(folder, benchAt, part, mine)
		if mine then
			room.bench = Bench.new(table_, floor, folder)
			local take, benchPane = tapPane(room, "BenchTap", Vector3.new(9.4, 11, 0.05), benchAt * CFrame.new(0, 5.6, -3), function() return parkedIn == hangar and room.bench.thing() ~= nil end, api.bench)
			room.benchPane, benchPane.CanQuery = benchPane, false
			local _, light = glow({ take }, table_, function() return parkedIn == hangar and room.bench.thing() ~= nil end)
			room.benchGlow = light
			room.take = function(plane, fix, done) room.bench.take(plane, fix, done, function(walk) room.walk = walk end, stand) end
		end
		folder.Parent = workspace
		return room
	end
	-- Low mode (LightMode): another pilot's hangar far off goes without its furniture (22,000 triangles, most of it the pegboard's holes).
	local FAR, BACK = 450, 400 -- studs from the camera: put away, and out again
	local function putAway(room)
		local away = Root:GetAttribute("LightMode") == true and not Root:GetAttribute("WinnersMoment") and not room.mine
			and (room.hangar.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > (if room.away then BACK else FAR)
		if away == (room.away ~= nil) then return end
		for _, d in room.away or room.folder:GetDescendants() do
			if not (d:IsA("BasePart") or d:IsA("Decal")) then continue end
			d.LocalTransparencyModifier = if away then 1 else 0
		end
		room.away = if away then room.folder:GetDescendants() else nil
		return true
	end
	local function unbuild(room)
		for _, g in room.guis do g:Destroy() end
		for _, s in room.slips do s:Destroy() end
		if room.wave then room.wave:Disconnect() end
		if room.chest then room.chest:Disconnect() end
		if room.show then room.show:Disconnect() end
		for _, w in room.weekly or {} do w:Destroy() end
		room.folder:Destroy()
	end

	-- A row's five cells for a plane that has `own` of them (the Pit stop sheet's boxes; the rest are faint): `share` of
	-- its own are coloured in; with `cap` (the share wear leaves, health only) the empty cells under it are hatched in
	-- red: what a Repair gives back.
	local function show(row, own, share, cap)
		for k, cell in row do
			local f = math.clamp(share * own - (k - 1), 0, 1)
			cell.clip.Size = UDim2.fromOffset(cell.size * f, cell.size)
			cell.empty.ImageTransparency = k > own and 0.5 or 0
			cell.hatch.Visible = cap ~= nil and f < 1 and k - 1 < cap * own - 0.01
		end
	end

	-- The goals a room's cork shows: your own missions in your hangar; another pilot's first three, as the server
	-- shares them (the player's HangarGoals attribute; a bot has none).
	local function goalsOf(room, model)
		if room.mine then return missions and missions.daily or {}, missionsKey end
		local player = Players:GetPlayerByUserId(model:GetAttribute("OwnerId") or 0)
		local shared = player and player:GetAttribute("HangarGoals")
		if shared == room.goals then return room.list, shared end
		local ok, list = pcall(HttpService.JSONDecode, HttpService, shared or "[]")
		return ok and list or {}, shared
	end
	-- Your own cork while a reward waits in Missions: it blinks green as you arrive and every 10 seconds; and a finished
	-- weekly goal (or the week's 15-goals prize), which the cork doesn't list, hangs its own slip off the bottom edge.
	local function waitingMarks(room, visible)
		local weekly = missions ~= nil and (Missions.waiting({ daily = {}, weekly = missions.weekly }) > 0
			or (missions.dailiesDone or 0) >= 15 and not missions.fixedClaimed)
		if weekly ~= (room.weekly ~= nil) then
			for _, w in room.weekly or {} do w:Destroy() end
			room.weekly = nil
			if weekly then
				local at = onCork(room, WEEKLY.x, WEEKLY.y, -3) * CFrame.new(0, 0, -WEEKLY.out)
				local p, gui, paper, px = slip(room, "Weekly", at, WEEKLY.w, WEEKLY.h, 3)
				p.CanQuery = true
				image(paper, "Star", Assets.results.goldStar, px.X * 0.07, px.Y * 0.5 - 34, 72, 68, -8)
				local words = write(paper, "Words", "Weekly goal done!", px.X * 0.07 + 84, px.Y * 0.1, px.X * 0.86 - 84, px.Y * 0.8, WEEKLY.size, Enum.TextXAlignment.Center)
				words.TextYAlignment = Enum.TextYAlignment.Center
				pin(p, p.CFrame * CFrame.new(-(WEEKLY.w / 2 - 1), WEEKLY.h / 2 - 0.6, 0), YELLOW, 1.05)
				local tap = Instance.new("TextButton") -- (it opens Missions, as the cork does)
				tap.Name, tap.Text, tap.BackgroundTransparency, tap.Size, tap.Parent = "Open", "", 1, UDim2.fromScale(1, 1), gui
				tap.Activated:Connect(function() if parkedIn == room.hangar then api.goals() end end)
				room.weekly = { p, gui }
			end
		end
		local waiting = visible and parkedIn == room.hangar and Missions.waiting(missions) > 0
		if not waiting then room.blinkAt = nil
		elseif not room.blinkAt then room.blinkAt = os.clock() + 1.2 -- (a moment after you arrive, then every 10 s)
		elseif os.clock() >= room.blinkAt then
			room.blinkAt = os.clock() + 10
			room.blink()
		end
	end
	local self = {}
	function self.missions(list)
		missions = list
		-- (the server re-sends the whole profile often; redrawing the slips each time made them flicker: Alan's Play 2026-12-18)
		local shown = {}
		for i = 1, math.min(3, list and list.daily and #list.daily or 0) do
			local now, target = Missions.counts(list.daily[i])
			shown[i] = Missions.describe(list.daily[i]) .. now .. "/" .. target
		end
		missionsKey = table.concat(shown, "|")
	end
	-- The clear pane over your own mechanic while you're parked in your hangar (the first visit's ring goes round it).
	function self.mechanic()
		local room = parkedIn and rooms[parkedIn]
		return room and room.pane
	end
	-- One thing at a time (Alan 2026-12-29): until a save has finished two matches its hangar has no treasure chest and no mechanic's sign,
	-- until three no shop. They are only hidden, so each is simply there at its break.
	local LATER = { { from = 2, parts = { "^Chest", "^Bang$", "^MarkTap$", "^Sign$", "^Ticket" }, guis = { "HangarChestTap", "HangarMarkTap", "HangarMechanicSign" } },
		{ from = 3, parts = { "^Stall", "^Shop", "^String$", "^Featured", "^DealPlane$" }, guis = { "HangarShopSign", "HangarShopCounter", "HangarShopTap", "HangarFeatured1", "HangarFeatured2", "HangarFeatured3" } } }
	local function tidy(room)
		room.later = room.later or {} -- (its own name: `room.away` is putAway's list, and sharing it froze a new player's desk over the flight, 2026-12-29)
		for i, group in LATER do
			local away = api.finished ~= nil and api.finished() < group.from
			if not away and not room.later[i] then continue end
			room.later[i] = away
			for _, name in group.guis do
				for _, gui in room.guis do if gui.Name == name then gui.Enabled = not away end end
				local gui = playerGui:FindFirstChild(name)
				if gui and name:find("Featured") then gui.Enabled = not away end
			end
			for _, thing in room.folder:GetChildren() do
				for _, name in group.parts do
					if not thing.Name:find(name) then continue end
					local pieces = thing:GetDescendants()
					table.insert(pieces, thing)
					for _, d in pieces do
						if (d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture")) and d.LocalTransparencyModifier ~= (away and 1 or 0) then d.LocalTransparencyModifier = away and 1 or 0 end
					end
				end
			end
		end
	end
	-- The clear pane over the shop's stall there (a wide plane's launch area stops short of it).
	function self.stall()
		local room = parkedIn and rooms[parkedIn]
		return room and room.stallPane
	end
	-- What stands on your workbench while you're parked there: its clear pane and its model, or nil. take(plane, fix, done): it goes onto
	-- the plane (HangarBench).
	function self.bench()
		local room = parkedIn and rooms[parkedIn]
		if not (room and room.bench and room.bench.thing()) then return nil end
		return room.benchPane, room.bench.model()
	end
	function self.take(plane, fix, done)
		local room = parkedIn and rooms[parkedIn]
		if room and room.bench and room.bench.thing() then room.take(plane, fix, done); return true end
	end
	-- LAUNCH: a gun still being bolted on is on at once.
	function self.cut()
		for _, room in rooms do if room.bench and room.bench.cut then room.bench.cut() end end
	end
	-- Called by the HUD every 0.1 s with your plane: furnishes the hangar of every pilot who has a plane (one at a time,
	-- a slice a frame), and keeps each one's words current.
	function self.update(live, visible)
		local body = live and live.Parent and live:FindFirstChild("Root")
		parkedIn = body and live:GetAttribute("State") == "DESK" and Throw.hangarAt(body.Position) or nil
		if not Root.Assets:FindFirstChild("HangarBoards") then return end
		local planes = workspace:FindFirstChild("Planes")
		local models = planes and planes:GetChildren() or {}
		local at = live and table.find(models, live)
		if at then models[1], models[at] = live, models[1] elseif live then table.insert(models, 1, live) end -- (your own hangar first)
		local me = Players.LocalPlayer
		local seen = {}
		for _, model in models do
			local desk = model:GetAttribute("Desk")
			local hangar = desk and HangarWalls.hangarOf(desk)
			if hangar then
				seen[hangar] = true
				local mine = model == live or (me ~= nil and model:GetAttribute("OwnerId") == me.UserId)
				local room = rooms[hangar]
				if room and room.mine ~= mine then unbuild(room); room, rooms[hangar] = nil, nil end
				if not room and not builder then
					task.spawn(function()
						builder, sliceFrom = coroutine.running(), os.clock()
						local ok, made = pcall(build, hangar, 60 - hangar.Size.Z / 2, mine) -- (the parking spot, 60 studs from the mouth, along the hangar)
						builder = nil
						if ok then rooms[hangar] = made else warn("HangarWalls: " .. tostring(made)) end
					end)
				end
				if room then
					room.gone = nil
					local full, liftMax = model:GetAttribute("OriginalHealth") or 120, model:GetAttribute("LiftMax") or 90
					show(room.cells.Health, api.boxes("Health", full), (model:GetAttribute("Health") or 0) / full, (model:GetAttribute("MaxHealth") or full) / full)
					show(room.cells.Lift, api.boxes("Lift", liftMax), (model:GetAttribute("Lift") or 0) / liftMax)
					room.name.Text = mine and api.name() or model:GetAttribute("DisplayName") or ""
					local list, key = goalsOf(room, model)
					if key ~= room.goals or not room.drawn then
						room.list, room.goals, room.drawn = list, key, true
						drawGoals(room)
					end
					if mine then
						waitingMarks(room, visible)
						tidy(room)
						room.bench.show(visible and parkedIn == hangar and api.onBench() or nil)
						local on = room.bench.thing() ~= nil
						room.benchPane.CanQuery = on
						if not on then room.benchGlow.Enabled = false end -- (the pointer never says it left)
					end
					if room.words then
						local hurt = (model:GetAttribute("Health") or full) < (model:GetAttribute("MaxHealth") or full) - 0.5
						-- (a first visit's desk: a tap anywhere flies, his sign too)
						local line = say(Root:GetAttribute("FirstDesk") and mine and "Good luck,\npilot!" or hurt and HURT or LINES[math.floor(os.clock() / WORDS_EVERY) % #LINES + 1])
						if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then line = line:gsub("Click me", "Press Y") end -- (a controller can't tap him: DeskHangar)
						room.words.Text = line
					end
				end
			end
		end
		for _, room in rooms do if putAway(room) and not Root:GetAttribute("WinnersMoment") then break end end -- (one at a time; all of them back for the winners' scene)
		for hangar, room in rooms do
			if not seen[hangar] then
				room.gone = (room.gone or 0) + 1
				if room.gone > GONE then unbuild(room); rooms[hangar] = nil end
			end
		end
	end
	return self
end

HangarWalls.figure = mechanic
return HangarWalls
