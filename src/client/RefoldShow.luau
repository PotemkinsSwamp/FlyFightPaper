-- Every change to the plane on your desk is a refold you can watch (Alan 2026-12-11, backlog B12: after a Hangar
-- change LAUNCH did nothing for 3 s and only a line of words said why; 2026-12-12: "there's never an instant swap",
-- a new skin showed bare first and then blinked on). Whenever the plane at your desk changes (a paid refold, a plane
-- swapped before the first launch, a skin put on or taken off) the old plane presses down flat,
-- a sheet of off-white card lies there, and the new plane, already wearing what it wears, springs up out of it.
-- On this screen only, on copies (LaunchThrow.planeCopy); the real plane hides meanwhile, as in the launch throw.
-- While it plays Root's Refolding is set: LAUNCH is greyed and waits (DeskHangar, Bootstrap).
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Throw = require(script.Parent.LaunchThrow)
local PlaneLooks = require(script.Parent.PlaneLooks)
-- The sheet: off-white card. Plaster's faint mottling reads as card stock from the desk's camera (looked at beside
-- Cardboard and Concrete, which went grey, Fabric, a dark weave, Sand, ripples, and SmoothPlastic, flat and bright).
local CARD = { material = Enum.Material.Plaster, colour = Color3.fromRGB(226, 217, 198) }

local Refold = {}
local FLATTEN, RISE, FLAT = 1, 0.45, 0.04 -- seconds down, seconds up, the pressed plane's share of its height
local LIE, SETTLED, LONGEST = 0.6, 0.4, 8 -- the sheet lies at least LIE s, until the new look has stood still SETTLED s; LONGEST s in all
local SWAP, NEWBORN = 0.6, 1 -- a new plane this soon after the last was a swap; its own first changes in NEWBORN s are it arriving
-- Where the plane presses flat and the sheet lies, in the plane's own frame: about its wings' height, a little toward
-- the runway. Not its belly or the hangar's floor (1.4 studs under a plain plane's belly): from the desk's camera the
-- note and LAUNCH cover everything that low (Play 2026-12-12: a sheet at the belly showed its far third, one on the
-- floor a sliver). At this height the whole sheet shows above the note.
local LEVEL, AHEAD = 1, -1.5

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

-- What the plane looks like right now, as one word: it keeps changing while a skin or new parts are still going on.
local function looks(plane)
	local look = plane:FindFirstChild("Appearance")
	if not look then return "" end
	local words = {}
	for _, part in look:GetChildren() do
		if part:IsA("BasePart") then
			table.insert(words, part.Name .. tostring(part:GetAttribute("Skin")) .. (part:GetAttribute("SkinHidden") and "h" or "") .. (part:IsA("MeshPart") and part.MeshId or ""))
		end
	end
	table.sort(words)
	return table.concat(words, "|")
end

-- getPlane() returns your plane model; play = Audio.play.
function Refold.start(getPlane, play)
	local show -- the refold on screen: { plane, copy, sheet, full, floor, stage = "down" | "flat" | "up", at, began, word, wordAt }
	local spare -- the plane as it last stood finished on the desk: { copy, word }, kept off screen to press when it changes
	local seen = {} -- the plane last seen at the desk: { plane, at, key, born }
	local idle = { word = "", at = 0, checked = 0 }
	local pending -- when a change was noticed that hasn't been shown yet (a menu was over the desk, or nothing looks different so far)
	local awayAt = 0 -- when a menu last covered the desk

	local function drop()
		if show.copy then show.copy.model:Destroy() end
		show.sheet:Destroy()
		-- (a launch throw that began meanwhile has the plane hidden for itself, and shows it again when it ends)
		if show.plane.Parent and not Root:GetAttribute("Cutscene") then
			Throw.show(show.plane, false)
			show.plane:SetAttribute("InHand", nil)
		end
		show = nil
		Root:SetAttribute("Refolding", nil)
	end
	local function paper(grow) -- the sheet at `grow` of its size (0: gone)
		show.sheet.Size = Vector3.new(show.full.X * grow, 0.05, show.full.Y * grow)
		show.sheet.Transparency = grow > 0 and 0 or 1
	end
	local function begin(plane, now)
		local old = spare and spare.copy or pressable(plane)
		spare = nil
		if not old then return end
		local body = plane.Root.CFrame
		old.root.CFrame = body -- (a swapped plane stands where the last one stood; the copy's pieces follow on the first press)
		local floor = LEVEL
		local sheet = Instance.new("Part")
		sheet.Name, sheet.Anchored, sheet.CanCollide, sheet.CanQuery, sheet.CanTouch = "RefoldSheet", true, false, false, false
		-- Plain off-white card with a little grain (Alan 2026-12-12: not notebook paper, no tape, "the planes aren't even
		-- made in notebook paper"; the first one, smooth and near white, was "very jarring").
		sheet.Material, sheet.Color, sheet.CastShadow = CARD.material, CARD.colour, false
		sheet.CFrame = body * CFrame.new(0, floor + 0.06, AHEAD)
		sheet.Parent = workspace
		local wide = math.clamp((old.high.X - old.low.X) * 0.7, 8, 16)
		old.model.Parent = workspace
		show = { plane = plane, copy = old, sheet = sheet, full = Vector2.new(wide, wide * 1.3), floor = floor, stage = "down", at = now, began = now, word = "", wordAt = now }
		paper(0)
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
				-- Only if the plane looks different from the one you left (a paid refold always shows: LAUNCH waits for it).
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
		elseif changed and show.stage == "up" then -- changed again as it rose: back to the sheet
			show.copy.model:Destroy()
			show.copy, show.stage, show.at = nil, "flat", now
			paper(1)
		end

		plane:SetAttribute("InHand", true) -- its guns' moving pieces hide with it (WeaponMotion), as in the launch throw
		Throw.show(plane, true) -- (every frame: the parts a refold or a skin puts on arrive unhidden)
		local word = looks(plane)
		if word ~= show.word then show.word, show.wordAt = word, now end
		local t = now - show.at
		if show.stage == "down" then
			local k = math.min(t / FLATTEN, 1)
			show.copy.press(1 + (FLAT - 1) * TweenService:GetValue(k, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), show.floor) -- (Quad In left it standing for 0.7 s, then dropped)
			paper(math.clamp((k - 0.6) / 0.4, 0, 1))
			if k >= 1 then
				show.copy.model:Destroy()
				show.copy, show.stage, show.at = nil, "flat", now
			end
		elseif show.stage == "flat" then
			-- Up again once the desk is done, the sheet has lain a moment and the new plane has stopped changing.
			if (not busy and t >= LIE and now - show.wordAt >= SETTLED) or now - show.began > LONGEST then
				local copy = pressable(plane)
				if not copy then drop(); return end
				copy.model.Parent = workspace
				copy.press(FLAT, show.floor)
				show.copy, show.stage, show.at = copy, "up", now
				play("pageOpen")
			end
		else
			local k = math.min(t / RISE, 1)
			show.copy.press(FLAT + (1 - FLAT) * TweenService:GetValue(k, Enum.EasingStyle.Back, Enum.EasingDirection.Out), show.floor)
			paper(1 - math.clamp(k / 0.5, 0, 1))
			if k >= 1 then drop() end
		end
	end
	RunService.RenderStepped:Connect(function()
		local ok, problem = pcall(frame)
		if not ok then -- never leave the plane hidden or LAUNCH waiting
			warn("RefoldShow: " .. tostring(problem))
			if show then pcall(drop) end
			show = nil
			Root:SetAttribute("Refolding", nil)
		end
	end)
end

return Refold
