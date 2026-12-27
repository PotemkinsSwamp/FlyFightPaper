-- Every change to the plane on your desk is a refold you can watch (Alan 2026-12-11, backlog B12: after a Hangar
-- change LAUNCH did nothing for 3 s and only a line of words said why; 2026-12-12: "there's never an instant swap",
-- a new skin showed bare first and then blinked on). Whenever the plane at your desk changes (a paid refold, a plane
-- swapped before the first launch, a skin put on or taken off) the old plane presses down flat into a sheet of
-- card printed with the new plane's colours, the sheet folds itself into a dart in four quick folds, and the dart
-- pops into the new plane (Alan 2026-12-13: the folds, "looks good, build"; then "what if the blank paper started
-- out as a piece of paper with all the colors the skin is made up of so it looks like the paper folds up into the
-- plane", and "yes" to the beats).
-- On this screen only, on copies (LaunchThrow.planeCopy); the real plane hides meanwhile, as in the launch throw.
-- While it plays Root's Refolding is set, and the desk's plate says so. A launch ends it at once (Refold.finish; Alan 2026-12-23).
local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Gameplay = require(Root.Generated.Gameplay)
local Aircraft = require(Root.Shared.Aircraft)
local Shapes = require(Root.Generated.SkinShapes)
local Throw = require(script.Parent.LaunchThrow)
local PlaneLooks = require(script.Parent.PlaneLooks)
-- The sheet's card, under its print: off-white. Plaster's faint mottling reads as card stock from the desk's camera (looked at beside
-- Cardboard and Concrete, which went grey, Fabric, a dark weave, Sand, ripples, and SmoothPlastic, flat and bright).
local CARD = { material = Enum.Material.Plaster, colour = Color3.fromRGB(226, 217, 198) }

local Refold = {}
local FLATTEN, FLAT = 0.5, 0.04 -- seconds down, the pressed plane's share of its height
local FOLD, POP = 1 / 6, 0.2 -- seconds: each of the four folds, the dart popping into the plane
local INK = 0.8 -- the pressed plane waits up to this long for the sheet's picture before the sheet shows
local SETTLED, LONGEST = 0.4, 8 -- the dart waits until the new look has stood still SETTLED s; LONGEST s in all
local SWAP, NEWBORN = 0.6, 1 -- a new plane this soon after the last was a swap; its own first changes in NEWBORN s are it arriving
-- Where the plane presses flat and the sheet lies, in the plane's own frame: about its wings' height, a little toward
-- the runway. Not its belly or the hangar's floor (1.4 studs under a plain plane's belly): from the desk's camera the
-- note and LAUNCH cover everything that low (Play 2026-12-12: a sheet at the belly showed its far third, one on the
-- floor a sliver). At this height the whole sheet shows above the note.
local LEVEL, AHEAD = 1, -1.5
-- The new plane pops up from SMALL of its size, and that small stands RAISED studs higher for each tenth it is short
-- of full size: where the dart stood. Grown about its own middle the small plane was behind the note, and the pop
-- was a quarter second of nothing (Play 2026-12-13).
local SMALL, RAISED = 0.55, 0.45
-- The new plane's copy is made EARLY s after its look last changed and waits under the sheet at SPECK of its
-- size: a pattern skin's pieces are new shapes, and a shape first drawn at the pop showed late and half at a time.
local EARLY, SPECK = 0.15, 0.05

-- A copy of the plane that can be pressed flat: press(k, floor) draws it k times as tall above `floor` (a height in
-- the plane's own frame). low, high: its box in that frame.
local function pressable(plane)
	local copy = Throw.planeCopy(plane)
	if not copy then return nil end
	local root = copy.PrimaryPart
	local pieces, low, high = {}, Vector3.one * math.huge, -Vector3.one * math.huge
	for _, piece in copy:GetChildren() do
		if piece == root then continue end
		local at, size = root.CFrame:ToObjectSpace(piece.CFrame), piece.Size
		local x, y, z = at.XVector, at.YVector, at.ZVector
		local reach = Vector3.new(math.abs(x.X) * size.X + math.abs(y.X) * size.Y + math.abs(z.X) * size.Z,
			math.abs(x.Y) * size.X + math.abs(y.Y) * size.Y + math.abs(z.Y) * size.Z,
			math.abs(x.Z) * size.X + math.abs(y.Z) * size.Y + math.abs(z.Z) * size.Z) / 2
		low, high = low:Min(at.Position - reach), high:Max(at.Position + reach)
		table.insert(pieces, { part = piece, at = at, size = size, up = Vector3.new(x.Y, y.Y, z.Y) }) -- up: how far each side points up
	end
	local function press(k, floor)
		-- A side that points up shrinks to k, a side that lies flat keeps its length, one in between by its slope.
		local function side(up) return math.sqrt(1 - up * up * (1 - k * k)) end
		for _, p in pieces do
			local pos = p.at.Position
			p.part.Size = p.size * Vector3.new(side(p.up.X), side(p.up.Y), side(p.up.Z))
			p.part.CFrame = root.CFrame * (p.at.Rotation + Vector3.new(pos.X, floor + (pos.Y - floor) * k, pos.Z))
		end
	end
	return { model = copy, press = press, root = root, low = low, high = high }
end

-- What the sheet is printed with, for its right (1) and left (-1) half: { texture, colour }. A pattern skin: its own
-- printed sheet. A skin that is a whole shape: its colour picture, every colour it is made of in patches. (Pictures
-- the plane itself wears: nothing new to load.) No skin: each half is the colour of that side's wing, no picture (a
-- game script may not read which picture a bare piece wears: "cannot read 'ColorMap'", Play 2026-12-13; in Edit it
-- could).
local function printOf(plane)
	local skin = PlaneLooks.skinOf(plane)
	local shape = skin and Shapes.shapes[skin.id]
	local id = shape and shape.pictures and shape.pictures.color or skin and skin.picture
	if id then
		local ink = { texture = "rbxassetid://" .. id, colour = Color3.new(1, 1, 1) }
		return { [1] = ink, [-1] = ink }
	end
	local print, look = {}, plane:FindFirstChild("Appearance")
	for _, part in look and Aircraft.pieces(look) or {} do
		if part:IsA("MeshPart") and string.find(part.Name, "wings") and string.find(part.Name, "paper") then
			print[plane.Root.CFrame:PointToObjectSpace(part.Position).X >= 0 and 1 or -1] = { colour = part.Color }
		end
	end
	return print
end

-- The sheet as flat hinged pieces that fold themselves into a paper dart: W wide, L long, its nose toward -Z, printed
-- on both sides with `print` (printOf). fold(base, f, grown), f from 0 (flat) to 4: creased down the middle (up and
-- open again), the two front corners in, the sides in again, the middle pinched into a keel with the wings left out
-- level. A flap that has landed is hidden: it lies in the pieces under it. grown (0 to 1): the flat sheet's size;
-- at 0 it is a speck, still drawn, so its picture is on the way before it is wanted (the first sheet grew blank and
-- turned into tiger stripes at the first fold, Play 2026-12-13). inked(): has its picture arrived?
local function dart(W, L, print)
	local model = Instance.new("Model")
	model.Name = "RefoldDart"
	local h, k, e = W / 2, W * 0.12, W * 1.2071 -- half the width; the keel's depth; where the second crease meets the edge
	local KEEL, DIHEDRAL = math.rad(80), math.rad(8)
	local nose = Vector3.new(0, 0, -L / 2)
	local sides, inks, inked = {}, {}, false
	for _, s in { 1, -1 } do
		local ink = print[s]
		local function at(u, v) return Vector3.new(s * u, 0, v - L / 2) end
		local function add(group, part, cf, size)
			part.Size, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = size, true, false, false, false
			part.Material, part.Color = CARD.material, ink and not ink.texture and ink.colour or CARD.colour
			local piece = { part = part, at = cf, size = size, ink = {}, grown = 1, hidden = false }
			if ink and ink.texture then
				-- One picture runs unbroken over every piece: each face shows its own patch of it, turned to lie as the
				-- sheet lies (lessons.md "Where a Decal's picture lands"). A wedge's flat sides are its Right and Left.
				local wedge = part:IsA("WedgePart")
				local across = if not wedge then -cf.XVector elseif cf.XVector.Y > 0 then -cf.ZVector else cf.ZVector
				local sx, sy = (wedge and size.Z or size.X) / L, (wedge and size.Y or size.Z) / L
				for _, face in (wedge and { Enum.NormalId.Right, Enum.NormalId.Left } or { Enum.NormalId.Top, Enum.NormalId.Bottom }) do
					local decal = Instance.new("Decal")
					decal.Face, decal.Texture, decal.Color3 = face, ink.texture, ink.colour
					decal.UVScale = Vector2.new(sx, sy)
					decal.UVOffset = Vector2.new(0.5 + cf.X / L - sx / 2, 0.5 + cf.Z / L - sy / 2)
					decal.Rotation = math.deg(-math.atan2(across.Z, across.X)) % 360
					decal.Parent = part
					table.insert(piece.ink, decal)
					if #inks == 0 then table.insert(inks, decal) end
				end
			end
			part.Parent = model
			table.insert(group, piece)
		end
		local function rect(group, u0, u1, v0, v1)
			add(group, Instance.new("Part"), CFrame.new((at(u0, v0) + at(u1, v1)) / 2), Vector3.new(u1 - u0, 0.05, v1 - v0))
		end
		local function tri(group, a, b, c) -- any flat triangle as two wedges, split at the foot of its height
			local ab, ac, bc = (b - a).Magnitude, (c - a).Magnitude, (c - b).Magnitude
			if ab > ac and ab > bc then a, c = c, a elseif ac > bc and ac > ab then a, b = b, a end
			local right = (c - a):Cross(b - a).Unit
			local back = (c - b).Unit
			local up = back:Cross(right)
			local tall = math.abs((b - a):Dot(up))
			for _, half in { { b, right, back }, { c, -right, -back } } do
				local long = math.abs((half[1] - a):Dot(back))
				if long > 0.02 then
					add(group, Instance.new("WedgePart"), CFrame.fromMatrix((a + half[1]) / 2, half[2], up, half[3]), Vector3.new(0.05, tall, long))
				end
			end
		end
		local side = { s = s, keel = {}, wing = {}, flap = {}, corner = {} }
		tri(side.keel, at(0, 0), at(0, 2.4142 * k), at(k, 2.4142 * k)); rect(side.keel, 0, k, 2.4142 * k, L)
		tri(side.wing, at(k, 2.4142 * k), at(k, e), at(h, e)); rect(side.wing, k, h, e, L)
		tri(side.flap, at(0, 0), at(h, h), at(h, e))
		tri(side.corner, at(0, 0), at(h, 0), at(h, h))
		table.insert(sides, side)
	end
	local function put(group, cf, hidden, grown)
		for _, p in group do
			p.part.CFrame = cf * (p.at.Rotation + p.at.Position * grown)
			if grown ~= p.grown then p.grown = grown; p.part.Size = p.size * grown end
			if hidden ~= p.hidden then
				p.hidden = hidden
				p.part.Transparency = hidden and 1 or 0
				for _, decal in p.ink do decal.Transparency = hidden and 1 or 0 end -- (a Decal shows on a see-through part)
			end
		end
	end
	local function ease(x) return TweenService:GetValue(math.clamp(x, 0, 1), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut) end
	local function hinge(slope, turn) -- a turn about the crease that leaves the nose at this slope from the middle line
		return CFrame.new(nose) * CFrame.fromAxisAngle(Vector3.new(math.sin(slope), 0, math.cos(slope)), turn) * CFrame.new(-nose)
	end
	local function fold(base, f, grown)
		local crease, corner, flap, keel = math.sin(math.clamp(f, 0, 1) * math.pi) * math.rad(35), ease(f - 1), ease(f - 2), ease(f - 3)
		grown = math.max(grown, 0.01)
		for _, side in sides do
			local s = side.s
			local half = base * CFrame.Angles(0, 0, s * (crease + keel * KEEL))
			put(side.keel, half, false, grown)
			put(side.wing, half * CFrame.new(s * k, 0, 0) * CFrame.Angles(0, 0, -s * keel * (KEEL - DIHEDRAL)) * CFrame.new(-s * k, 0, 0), false, grown)
			put(side.flap, half * hinge(s * math.rad(22.5), s * flap * math.pi), flap >= 1, grown)
			put(side.corner, half * hinge(s * math.rad(45), s * corner * math.pi), corner >= 1, grown)
		end
	end
	task.spawn(function()
		pcall(function() ContentProvider:PreloadAsync(inks) end)
		inked = true
	end)
	return { model = model, fold = fold, inked = function() return inked end }
end

-- A copy of the new plane that can pop up: grow(k, up) draws it at k of its size, `up` studs higher (each piece sized
-- and placed by hand, as the press does).
local function fresh(plane)
	local worn = Throw.planeCopy(plane)
	if not worn then return nil end
	local root, pieces = worn.PrimaryPart, {}
	for _, d in worn:GetDescendants() do
		if d:IsA("BasePart") and d ~= root then
			local mesh = d:FindFirstChildWhichIsA("SpecialMesh") -- (the Noob Blade's head: a mesh inside a part keeps its own size)
			if mesh and mesh.MeshType ~= Enum.MeshType.FileMesh then mesh = nil end
			table.insert(pieces, { part = d, at = root.CFrame:ToObjectSpace(d.CFrame), size = d.Size, mesh = mesh, scale = mesh and mesh.Scale })
		end
	end
	local function grow(k, up)
		for _, p in pieces do
			p.part.Size = p.size * k
			p.part.CFrame = root.CFrame * (p.at.Rotation + p.at.Position * k + Vector3.new(0, up, 0))
			if p.mesh then p.mesh.Scale = p.scale * k end
		end
	end
	return { worn = worn, grow = grow }
end

-- What the plane looks like right now, as one word: it keeps changing while a skin or new parts are still going on.
local function looks(plane)
	local look = plane:FindFirstChild("Appearance")
	if not look then return "" end
	local words = {}
	for _, part in Aircraft.pieces(look) do
		if part:IsA("BasePart") then
			table.insert(words, part.Name .. tostring(part:GetAttribute("Skin")) .. (part:GetAttribute("SkinHidden") and "h" or "") .. (part:IsA("MeshPart") and part.MeshId or ""))
		end
	end
	table.sort(words)
	return table.concat(words, "|")
end

-- getPlane() returns your plane model; play = Audio.play.
function Refold.start(getPlane, play)
	local show -- the refold on screen: { plane, copy, base (where the sheet lies), dart, new, full, print, floor, stage = "down" | "fold" | "pop", at, began, slot, folds, word, wordAt }
	local spare -- the plane as it last stood finished on the desk: { copy, word }, kept off screen to press when it changes
	local seen = {} -- the plane last seen at the desk: { plane, at, key, born }
	local idle = { word = "", at = 0, checked = 0 }
	local pending -- when a change was noticed that hasn't been shown yet (a menu was over the desk, or nothing looks different so far)
	local awayAt = 0 -- when a menu last covered the desk

	local function drop()
		if show.copy then show.copy.model:Destroy() end
		if show.dart then show.dart.model:Destroy() end
		if show.new then show.new.worn:Destroy() end
		-- (a launch throw that began meanwhile has the plane hidden for itself, and shows it again when it ends)
		if show.plane.Parent and not Root:GetAttribute("Cutscene") then
			Throw.show(show.plane, false)
			show.plane:SetAttribute("InHand", nil)
		end
		show = nil
		Root:SetAttribute("Refolding", nil)
	end
	-- LAUNCH: nothing waits for the show. (A pit stop's refold is still the server's: its show ends as the plane takes off.)
	function Refold.finish()
		pending = nil
		if show and not show.plane:GetAttribute("ServiceBusy") then drop() end
	end
	local function begin(plane, now)
		local old = spare and spare.copy or pressable(plane)
		spare = nil
		if not old then return end
		local body = plane.Root.CFrame
		old.root.CFrame = body -- (a swapped plane stands where the last one stood; the copy's pieces follow on the first press)
		local wide = math.clamp((old.high.X - old.low.X) * 0.7, 8, 16)
		old.model.Parent = workspace
		show = { plane = plane, copy = old, base = body * CFrame.new(0, LEVEL + 0.06, AHEAD), full = Vector2.new(wide, wide * 1.3), floor = LEVEL, stage = "down", at = now, began = now, word = "", wordAt = now }
		-- The sheet is card printed with the plane it is about to become (the card itself off-white with a little grain,
		-- Alan 2026-12-12: not notebook paper, no tape; smooth and near white was "very jarring").
		show.print = printOf(plane)
		show.dart = dart(wide, wide * 1.3, show.print)
		show.dart.fold(show.base, 0, 0)
		show.dart.model.Parent = workspace
		Root:SetAttribute("Refolding", true)
		play("pageOpen")
	end

	local function frame()
		local plane, now = getPlane(), os.clock()
		local state = plane and plane.Parent and plane:GetAttribute("State")
		local atDesk = state == "DESK" and plane:FindFirstChild("Root") ~= nil
		if show and not atDesk then
			-- A swapped plane is away for a frame or two: the show waits for it. A plane that took off or folded ends it.
			if state == "TAKEOFF" or state == "FLYING" or state == "DESTROYED" or now - seen.at > SWAP then drop() end
			return
		end
		if not atDesk then return end
		-- What changed? A different plane right after the last one (a swap), or this plane's skin or parts.
		local busy = plane:GetAttribute("ServiceBusy") and plane:GetAttribute("Service") == "refold"
		local key = tostring(PlaneLooks.devSkin) .. "/" .. tostring(plane:GetAttribute("Skin")) .. "/" .. tostring(plane:GetAttribute("LoadoutData"))
		-- The mechanic is bolting a gun on (HangarBench): that is the show.
		if Root:GetAttribute("Bolting") then
			if spare then spare.copy.model:Destroy(); spare = nil end
			seen.plane, seen.at, seen.key, pending = plane, now, key, nil
			return
		end
		local changed = busy
		if seen.plane ~= plane then
			changed = changed or (seen.plane ~= nil and now - seen.at < SWAP)
			seen.born = changed and 0 or now
		elseif key ~= seen.key and now - seen.born > NEWBORN then
			changed = true
		end
		seen.plane, seen.at, seen.key = plane, now, key
		if show and show.plane ~= plane then show.plane = plane end -- (the swapped-in plane is the one that hides and rises)

		if not show then
			-- A change made while a menu covers the desk (the Hangar: a skin tried on, Save & fly) waits, with the copy of
			-- the plane as you left it, and plays once you are looking at the desk again (Alan 2026-12-12: it played
			-- behind the Hangar, "the new plane was already there, and then it redid it").
			if changed then pending = pending or now end
			if Root:GetAttribute("OverlayOpen") or Root:GetAttribute("PhotoMode") then awayAt = now; return end
			if pending then
				-- Only if the plane looks different from the one you left (a pit stop's refold always shows).
				if busy or not spare or looks(plane) ~= spare.word then
					pending = nil
					begin(plane, now)
				elseif now - math.max(pending, awayAt) > 0.5 then
					pending = nil
				end
			elseif now - idle.checked > 0.25 then
				-- Standing finished: keep a copy of it for the next change (the old plane is gone by the time a swap shows).
				idle.checked = now
				local word = looks(plane)
				if word ~= idle.word then idle.word, idle.at = word, now end
				if now - idle.at > SETTLED and now - seen.born > NEWBORN and not (spare and spare.word == word) then
					if spare then spare.copy.model:Destroy() end
					local copy = pressable(plane)
					spare = copy and { copy = copy, word = word } or nil
				end
			end
			if not show then return end
		elseif changed and show.stage == "pop" then -- changed again as it popped: back to the folded dart, to pop again
			show.new.worn:Destroy()
			show.new, show.dart, show.stage, show.at, show.slot, show.wordAt = nil, dart(show.full.X, show.full.Y, show.print), "fold", now - 4 * FOLD, FOLD, now
			show.dart.model.Parent = workspace
		end

		plane:SetAttribute("InHand", true) -- its guns' moving pieces hide with it (WeaponMotion), as in the launch throw
		Throw.show(plane, true) -- (every frame: the parts a refold or a skin puts on arrive unhidden)
		local word = looks(plane)
		if word ~= show.word then show.word, show.wordAt = word, now end
		local t = now - show.at
		if show.stage == "down" then
			-- (the plane stops just short of flat until the sheet's picture is here: the sheet shows printed or not yet)
			if t > 0.6 * FLATTEN and not show.dart.inked() and now - show.began < 0.6 * FLATTEN + INK then
				show.at = now - 0.6 * FLATTEN
				t = 0.6 * FLATTEN
			end
			local k = math.min(t / FLATTEN, 1)
			show.copy.press(1 + (FLAT - 1) * TweenService:GetValue(k, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), show.floor) -- (Quad In left it standing for 0.7 s, then dropped)
			show.dart.fold(show.base, 0, math.clamp((k - 0.6) / 0.4, 0, 1))
			if k >= 1 then
				show.copy.model:Destroy()
				-- A paid refold takes the desk 3 s: its folds are spaced out to fill them, crease by crease.
				show.slot = busy and (Gameplay.service.refold_seconds - FLATTEN - FOLD) / 3 or FOLD
				show.copy, show.stage, show.at, show.folds = nil, "fold", now, 0
			end
		elseif show.stage == "fold" then
			local f = 0
			for i = 0, 3 do f += math.clamp((t - i * show.slot) / FOLD, 0, 1) end
			show.dart.fold(show.base, f, 1)
			if show.folds and show.folds < 4 and t >= show.folds * show.slot then
				show.folds += 1
				play("foldFlap")
			end
			local late = now - show.began > LONGEST
			if (late or (not busy and now - show.wordAt >= EARLY)) and not (show.new and show.new.word == word) then
				if show.new then show.new.worn:Destroy() end
				show.new = fresh(plane)
				if not show.new then drop(); return end
				show.new.word = word
				show.new.grow(SPECK, LEVEL - 0.5)
				show.new.worn.Parent = workspace
			end
			-- It pops once it is folded, the desk is done and the new plane has stopped changing.
			if (f >= 4 and not busy and now - show.wordAt >= SETTLED) or late then
				show.dart.model:Destroy()
				show.new.grow(SMALL, (1 - SMALL) * 10 * RAISED)
				show.dart, show.stage, show.at = nil, "pop", now
				play("pop")
			end
		elseif show.stage == "pop" then
			local k = math.min(t / POP, 1)
			local size = SMALL + (1 - SMALL) * TweenService:GetValue(k, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			show.new.grow(size, (1 - size) * 10 * RAISED)
			if k >= 1 then drop() end
		end
	end
	RunService.RenderStepped:Connect(function()
		local ok, problem = pcall(frame)
		if not ok then -- never leave the plane hidden
			warn("RefoldShow: " .. tostring(problem))
			if show then pcall(drop) end
			show = nil
			Root:SetAttribute("Refolding", nil)
		end
	end)
end

return Refold
