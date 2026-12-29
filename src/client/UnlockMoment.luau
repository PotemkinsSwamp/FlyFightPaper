-- The unlock moment (docs/plan/UNLOCK-PLAN.md, Alan 2026-11-11). Leveling up in a match drops a small board from the top with what you
-- got (MatchNotices.unlock, Alan 2026-12-23: or, with nothing new, the taped note with what comes next), and the small taped note with confetti at a new rank. A new free
-- weapon can be put on the next time you are down (Unlock.prize: the hangar's workbench, FirstVisit.bench). Opening the Menu with unlocks waiting plays the backpack: drag its zipper (right
-- to left), the things you unlocked pop out, each turning in 3D with Use it / Put it on / See it and Later. What's been opened
-- is saved (profile.unlocksSeen, schema 8), so unopened unlocks pile up until the Menu is opened.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Input = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Art = Assets.unlock
local Economy = require(Root.Shared.EconomyRules)
local Ranks = require(Root.Shared.Ranks)
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
local Aircraft = require(Root.Shared.Aircraft)
local Upgrades = require(Root.Shared.PartUpgrades)
local PaperUI = require(script.Parent.PaperUI)
local PlaneLooks = require(script.Parent.PlaneLooks)
local MatchNotices = require(script.Parent.MatchNotices)
local TokenBadge = require(script.Parent.TokenBadge)
local ScreenFit = require(script.Parent.ScreenFit)
local Audio = require(script.Parent.Audio)
local Unlock = {}

local INK = PaperUI.INK
local MID, ROW_Y = 985, 532 -- the card's middle across (the page's writing area); its arrows-and-dots row
-- "Bag Zipper From Nylon Bag Backpack Luggage 5" (Pro Sound Effects, Roblox library): one unbroken zip from 1.0 s to
-- 2.3 s (measured), long enough to play straight through as you pull (Alan 2026-11-11: a looped zip sounded like a car starting).
local ZIP_SOUND, ZIP_FROM, ZIP_LONG = "rbxassetid://9113260940", 1.0, 1.3
local ZIP_PER_PULL = 2 -- seconds of zip sound a whole pull along the zipper is worth
local NOTE_SECONDS, HINT_AFTER, HINT_UP_TO = 4, 2, 4 -- level-up note on screen; drag hint after idle seconds, while seen <= this level
local NEARLY = 0.8 -- pulled this far (0 shut, 1 open) the zip runs the last bit by itself
local FRAMES = 12 -- in-between zipper pictures (tools/art/unlock_pieces.py)
local FRAME_BOX = { 0.0336, 0.1508, 0.9444, 0.4535 } -- where they sit on the bag (shares of the bag picture)
-- The pull's path from the closed pull (right) to the open pull (left), as shares of the bag picture.
local PATH = { {0.8452, 0.3731}, {0.8244, 0.3444}, {0.8049, 0.3138}, {0.7796, 0.2866}, {0.7493, 0.2634}, {0.7148, 0.2454},
	{0.6772, 0.2331}, {0.6390, 0.2238}, {0.6004, 0.2180}, {0.5620, 0.2144}, {0.5237, 0.2118}, {0.4854, 0.2119}, {0.4467, 0.2125},
	{0.4077, 0.2152}, {0.3680, 0.2194}, {0.3279, 0.2265}, {0.2877, 0.2366}, {0.2495, 0.2521}, {0.2136, 0.2720}, {0.1821, 0.2971},
	{0.1559, 0.3265}, {0.1351, 0.3589}, {0.1194, 0.3932}, {0.1082, 0.4284}, {0.1000, 0.4637} }

function Unlock.levelOf(profile)
	return (Economy.levelForXP(math.max(0, math.floor((profile and profile.xp or 0) * 1000)))) or 1
end

-- The newest free weapon you have but no loadout wears yet, with the plane it makes: { item, slot, loadout }; nil once put on, or
-- once the backpack showed it. And the next one to win: { item, share } (how far its level is), nil when none comes next level.
local mine, tookLevel -- the last save the server sent; the level of the last weapon put on from here
function Unlock.prize()
	if not mine or not mine.presets then return nil end
	local level = Unlock.levelOf(mine)
	if mine ~= Unlock.asked then
		Unlock.asked, Unlock.answer = mine, nil
		for _, item in Unlock.items(math.max(mine.unlocksSeen or level, 1), level) do
			if item.kind == "weapons" and item.free and (not Unlock.answer or item.part.min_level > Unlock.answer.item.part.min_level) then
				local worn = false
				for _, preset in mine.presets do worn = worn or table.find(preset.loadout.weapon_mounts, item.part.id) ~= nil end
				local slot = Players.LocalPlayer:GetAttribute("SelectedPreset") or 1
				local loadout = not worn and mine.presets[slot] and Catalog:withWeapon(mine.presets[slot].loadout, item.part.id, mine.ownership, level)
				Unlock.answer = loadout and { item = item, slot = slot, loadout = loadout } or nil
			end
		end
	end
	local answer = Unlock.answer
	return answer and answer.item.part.min_level > (tookLevel or 0) and answer or nil
end
function Unlock.took(prize) tookLevel = prize.item.part.min_level end
function Unlock.nextWeapon()
	if not mine then return nil end
	local level, into, needed = Economy.levelForXP(math.max(0, math.floor((mine.xp or 0) * 1000)))
	for _, item in Unlock.items(level, level + 1) do
		if item.kind == "weapons" and item.free then return { item = item, share = into / needed } end
	end
	return nil
end

-- Everything unlocked above level `from` up to `to`: the upgrade tokens those levels bring, a condition they open (Crisp, Mint), then free things (the
-- presets too), then by level and price. From 0 it is the whole list, without these (the shop, the fold cam).
function Unlock.items(from, to)
	local list = {}
	local function add(part, kind)
		if part.min_level > from and part.min_level <= to then
			table.insert(list, { part = part, kind = kind, free = kind == "class" or part.paper_price == 0 })
		end
	end
	for _, w in Catalog.weapons do add(w, "weapons") end
	for _, u in Catalog.utilities do add(u, "boost") end
	for slot, parts in Catalog.structuresBySlot do for _, s in parts do add(s, slot) end end
	for _, c in Catalog:classes() do add(c, "class") end
	table.sort(list, function(a, b)
		if a.free ~= b.free then return a.free end
		if a.part.min_level ~= b.part.min_level then return a.part.min_level < b.part.min_level end
		if (a.part.paper_price or 0) ~= (b.part.paper_price or 0) then return (a.part.paper_price or 0) < (b.part.paper_price or 0) end
		return a.part.name < b.part.name
	end)
	local at = from > 0 and from or math.huge
	while true do
		local words, level, opens = Upgrades.nextAt(at)
		if not level or level > to then break end
		if opens then
			table.insert(list, 1, { kind = "wings", free = true, conditions = "00" .. opens .. "0", part = { id = "wings_0", min_level = level, name = words,
				description = string.format("Any %s part can now be made %s.", Upgrades.CONDITIONS[opens], Upgrades.CONDITIONS[opens + 1]) } })
		end
		at = level
	end
	local n = from > 0 and Upgrades.earned(to) - Upgrades.earned(from) or 0
	if n > 0 then
		table.insert(list, 1, { kind = "token", free = true, part = { id = "token", min_level = to, name = n == 1 and "1 Upgrade Token" or n .. " Upgrade Tokens",
			description = "Takes any part to its next condition." } })
	end
	return list
end

-- The unlocked thing in 3D: the whole plane for a preset, otherwise the plane's pieces of that one part.
local arrived = {} -- parts whose 3D picture has been fetched once this visit
local KEEP = { body = "body", nose = "nose", wings = "wings", tail = "tail", weapons = "Mount1", boost = "Booster" }
local function view(parent, item, x, y, w, h)
	if item.kind == "token" then -- its badge, clear of the arrows and dots under it
		local holder = PaperUI.image(parent, "Item", "", x, y, w, h)
		local round = Instance.new("Frame")
		round.BackgroundTransparency, round.AnchorPoint, round.Position, round.Size = 1, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.45), UDim2.fromScale(0.8, 0.8)
		Instance.new("UIAspectRatioConstraint", round)
		round.Parent = holder
		TokenBadge.fill(round)
		return holder, function() end, Vector3.one
	end
	-- A weapon is a drawn picture, not its Blender model (Alan 2026-12-04: the models "look stupid" here). Same box, a
	-- turn that does nothing, a stand-in size.
	local drawn = item.kind == "weapons" and Assets.weapons[item.part.id]
	if drawn then
		local image = Instance.new("ImageLabel")
		image.Name, image.BackgroundTransparency, image.Image, image.ScaleType = "Item", 1, drawn, Enum.ScaleType.Fit
		image.Size, image.AnchorPoint, image.Position = UDim2.fromOffset(w, h), Vector2.new(0.5, 0.5), UDim2.fromOffset(x + w / 2, y + h / 2)
		image.Parent = parent
		return image, function() end, Vector3.one
	end
	local frame = Instance.new("ViewportFrame")
	frame.Name, frame.BackgroundTransparency, frame.Size = "Item", 1, UDim2.fromOffset(w, h)
	frame.AnchorPoint, frame.Position = Vector2.new(0.5, 0.5), UDim2.fromOffset(x + w / 2, y + h / 2)
	frame.Ambient, frame.LightColor, frame.LightDirection = Color3.fromRGB(140, 140, 150), Color3.fromRGB(255, 250, 235), Vector3.new(-0.6, -1, -0.4)
	frame.Parent = parent
	local world = Instance.new("WorldModel")
	world.Parent = frame
	local model = Instance.new("Model")
	model.Parent = world
	local loadout
	if item.kind == "class" then
		loadout = Catalog:classLoadout(item.part.id, item.part.min_level)
	else
		loadout = Catalog:starterLoadout()
		if item.kind == "weapons" then loadout.weapon_mounts = { item.part.id }
		elseif item.kind == "boost" then loadout.utility = item.part.id
		else loadout[item.kind] = item.part.id end
	end
	Aircraft.build(model, loadout, Catalog, true)
	PlaneLooks.fold(model, loadout)
	if item.conditions then model:SetAttribute("Conditions", item.conditions); PlaneLooks.dress(model) end -- (the token card's before and after)
	local look = model:FindFirstChild("Appearance") or model
	local keep = KEEP[item.kind]
	if keep then
		for _, piece in look:GetChildren() do
			if piece.Name ~= keep and piece.Name:sub(1, #keep + 1) ~= keep .. "-" then piece:Destroy() end
		end
	end
	local camera = Instance.new("Camera")
	camera.FieldOfView, camera.Parent, frame.CurrentCamera = 40, frame, camera
	-- Close enough that it fills most of its box as it turns: its widest turn across 85% of the width, its height 85% of
	-- the height, measured from its near side.
	local center, size = look:GetBoundingBox()
	local across, tan = math.max(size.X, size.Z), math.tan(math.rad(20))
	local distance = math.max(across / 2 / (tan * w / h * 0.85), size.Y / 2 / (tan * 0.85)) + across / 2
	local parts = {}
	for _, piece in look:GetDescendants() do if piece:IsA("BasePart") then table.insert(parts, piece) end end
	-- The pieces' corners as seen from cf, in screen units (1 = tan of the angle from the middle).
	local function spread(cf)
		local lo, hi = Vector2.new(math.huge, math.huge), -Vector2.new(math.huge, math.huge)
		for _, part in parts do
			for i = 0, 7 do
				local corner = part.Size / 2 * Vector3.new(i % 2 * 2 - 1, i // 2 % 2 * 2 - 1, i // 4 * 2 - 1)
				local p = cf:PointToObjectSpace(part.CFrame:PointToWorldSpace(corner))
				local s = Vector2.new(p.X, p.Y) / -p.Z
				lo, hi = lo:Min(s), hi:Max(s)
			end
		end
		return lo, hi
	end
	-- yaw and pitch in radians; far: the camera's distance (default: fills the box as it turns); fill instead: the share
	-- of the box the picture fills as seen (for still pictures with no circle to stay inside).
	local function turn(yaw, pitch, far, fill)
		far = far or distance
		local aim = CFrame.new(center.Position) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch or -0.35, 0, 0)
		local cf = aim * CFrame.new(0, 0, far)
		for _ = 1, fill and 2 or 0 do
			local lo, hi = spread(cf)
			far *= math.max((hi.X - lo.X) / (2 * tan * w / h), (hi.Y - lo.Y) / (2 * tan)) / fill
			cf = aim * CFrame.new(0, 0, far)
		end
		-- Centre what you see, not the box's middle: the near end looks bigger, which pushed the picture off its circle
		-- (Alan 2026-11-12). Slide the camera until the corners' on-screen spread is even (twice is plenty).
		for _ = 1, 2 do
			local lo, hi = spread(cf)
			local mid = (lo + hi) / 2
			cf *= CFrame.new(mid.X * far, mid.Y * far, 0)
		end
		camera.CFrame = cf
	end
	turn(0.6)
	-- Whole or not at all (Alan 2026-12-12: a part "being built piece by piece"): the first picture of a part stays
	-- unseen until its shapes and paint are in (3 s at most: some pieces never report back), then fades in.
	local key = item.kind .. item.part.id .. model:GetAttribute("Conditions")
	if not arrived[key] then
		frame.ImageTransparency = 1
		task.spawn(function()
			local back, began = false, os.clock()
			task.spawn(function() pcall(PlaneLooks.dressPreview, model); pcall(function() game:GetService("ContentProvider"):PreloadAsync({ look }) end); back = true end)
			while not back and os.clock() - began < 3 do task.wait() end
			arrived[key] = true
			TweenService:Create(frame, TweenInfo.new(0.15), { ImageTransparency = 0 }):Play()
		end)
	end
	return frame, turn, size
end
Unlock.view = view -- (the shop shows a part the same way)

function Unlock.start(api)
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local image, words = PaperUI.image, PaperUI.words

	-- ===== The backpack (over the Menu) =====
	local cover, sheet = PaperUI.screen(playerGui, "UnlockMoment", {})
	-- Over the menus and the tutorial's questions (20), under the loading screen (100); the menu underneath can't be clicked.
	cover.Parent.DisplayOrder, cover.BackgroundTransparency, cover.Active = 25, 0.55, true
	-- Ink strokes (Path2D) don't follow a UIScale: their points are shares of their parent's box (w x h units) and
	-- their thickness follows the sheet's scale.
	local function ink(parent, points, thickness, w, h)
		local path = Instance.new("Path2D")
		path.Color3, path.ZIndex, path.Parent = INK, 6, parent
		local controls = {}
		for _, pt in points do
			local tangent = UDim2.fromScale((pt[3] or 0) / w, 0)
			table.insert(controls, Path2DControlPoint.new(UDim2.fromScale(pt[1] / w, pt[2] / h), UDim2.new() - tangent, tangent))
		end
		path:SetControlPoints(controls)
		local function thick() path.Thickness = thickness * sheet.UIScale.Scale end
		sheet.UIScale:GetPropertyChangedSignal("Scale"):Connect(thick); thick()
		return path
	end
	local group = Instance.new("Frame") -- the paper and everything on it (shakes while you drag)
	group.Name, group.BackgroundTransparency, group.Size, group.Parent = "Paper", 1, UDim2.fromOffset(PaperUI.W, PaperUI.H), sheet
	local paper = image(group, "Sheet", Art.sheet, 585, 30, 750, 1020)
	local tape = image(group, "Tape", Art.tape, 610, 52, 700, 193, -2)
	local title = PaperUI.loud(words(group, "Title", "", 616, 92, 700, 120, 118))
	title.TextXAlignment, title.Rotation = Enum.TextXAlignment.Center, -2
	PaperUI.fitWords(title, 540)
	local tapes = image(group, "CornerTapes", Art.sheetTapes, 585, 30, 750, 153) -- hold the strip down (Alan 2026-11-11)
	paper.ZIndex, tape.ZIndex, title.ZIndex, tapes.ZIndex = 1, 2, 3, 4

	-- The backpack sits on the screen's bottom edge on any screen (its bottom never shows): its own frame, scaled like the sheet.
	local bottom = Instance.new("Frame")
	bottom.Name, bottom.BackgroundTransparency, bottom.AnchorPoint = "Bottom", 1, Vector2.new(0.5, 1)
	bottom.Position, bottom.Size, bottom.Parent = UDim2.fromScale(0.5, 1), UDim2.fromOffset(PaperUI.W, 700), cover
	local bottomScale = Instance.new("UIScale")
	bottomScale.Parent = bottom
	local function rescale() bottomScale.Scale = sheet.UIScale.Scale end
	sheet.UIScale:GetPropertyChangedSignal("Scale"):Connect(rescale); rescale()
	local BAG_X, BAG_Y = 626, 281
	local bag = image(bottom, "Bag", Art.bagClosed, BAG_X, BAG_Y, 667, 634)
	bag.ScaleType = Enum.ScaleType.Stretch -- drawn 1.2x wider than the picture (Alan: bigger and wider)
	local function overlay(name, id)
		local o = Instance.new("ImageLabel")
		o.Name, o.BackgroundTransparency, o.Image = name, 1, id or ""
		o.Position, o.Size = UDim2.fromScale(FRAME_BOX[1], FRAME_BOX[2]), UDim2.fromScale(FRAME_BOX[3], FRAME_BOX[4])
		o.ImageRectSize, o.Visible, o.Parent = Vector2.new(512, 280), false, bag
		return o
	end
	local frameA, frameB = overlay("FrameA"), overlay("FrameB")
	local opened = Instance.new("ImageLabel") -- the open bag, faded in over the last step
	opened.Name, opened.BackgroundTransparency, opened.Image, opened.Size = "Open", 1, Art.bagOpen, UDim2.fromScale(1, 1)
	opened.Visible, opened.ZIndex, opened.Parent = false, 3, bag
	frameA.ZIndex, frameB.ZIndex = 1, 2
	local pull = Instance.new("ImageLabel")
	pull.Name, pull.BackgroundTransparency, pull.Image, pull.AnchorPoint = "Pull", 1, Art.pull, Vector2.new(0.42, 0.12)
	pull.Size, pull.Visible, pull.ZIndex, pull.Parent = UDim2.fromOffset(92, 124), false, 4, bag
	local open, exit, finger, auto = nil, nil, nil, false -- the Open button and the X (set below); the touch on the zipper; Open pressed or nearly there: it runs by itself

	-- "Drag to unzip" with an ink arrow along the zipper (right to left), after a moment idle, the first few times.
	local hint = Instance.new("Frame")
	hint.Name, hint.BackgroundTransparency, hint.Size, hint.Visible, hint.Parent = "Hint", 1, UDim2.fromOffset(PaperUI.W, PaperUI.H), false, group
	PaperUI.loud(words(hint, "Words", "Drag to unzip", 630, 432, 660, 76, 64)).TextXAlignment = Enum.TextXAlignment.Center
	ink(hint, { { 1150, 560 }, { 960, 522, -110 }, { 785, 552 } }, 9, PaperUI.W, PaperUI.H)
	ink(hint, { { 812, 528 }, { 772, 556 }, { 814, 578 } }, 9, PaperUI.W, PaperUI.H)

	-- The card for each unlocked thing.
	local card = Instance.new("Frame")
	card.Name, card.BackgroundTransparency, card.Size, card.Visible, card.Parent = "Card", 1, UDim2.fromOffset(PaperUI.W, PaperUI.H), false, group
	card.ZIndex = 5
	local dots = Instance.new("Frame")
	dots.Name, dots.BackgroundTransparency, dots.Size, dots.Parent = "Dots", 1, UDim2.fromOffset(PaperUI.W, 30), card
	-- Everything on the card is centred on the page's writing area (MID: between its red margin line and its right
	-- edge), clear of the binder holes (Alan 2026-11-11).
	local you = PaperUI.loud(words(card, "YouUnlocked", "You unlocked", MID - 300, 560, 600, 54, 44))
	local name = PaperUI.loud(words(card, "Name", "", MID - 300, 606, 600, 96, 88))
	local desc = words(card, "Description", "", MID - 280, 712, 560, 108, 32)
	local status = words(card, "Status", "", MID - 300, 824, 600, 46, 34)
	local counter = PaperUI.loud(words(card, "Counter", "", MID - 90, ROW_Y - 24, 180, 48, 34)) -- "3 of 18" when dots won't fit
	counter.TextXAlignment = Enum.TextXAlignment.Center
	for _, label in { you, name, desc, status } do label.TextXAlignment = Enum.TextXAlignment.Center end
	PaperUI.fitWords(name, 560); PaperUI.fitWords(status, 560)
	desc.TextScaled, desc.TextWrapped = true, true
	local most = Instance.new("UITextSizeConstraint")
	most.MaxTextSize, most.Parent = 32, desc
	PaperUI.onPhone(function(phone) most.MaxTextSize = phone and 40 or 32 end)
	PaperUI.phone(you, { TextSize = 52 }); PaperUI.phone(status, { TextSize = 42 })

	-- The token's card: what one does, Crumpled wings to Creased (the approved picture, 2026-12-25). Made the first time it is needed.
	local steps = Instance.new("Frame")
	steps.Name, steps.BackgroundTransparency, steps.Size, steps.Parent = "Steps", 1, UDim2.fromOffset(PaperUI.W, PaperUI.H), card
	local function drawSteps()
		if #steps:GetChildren() > 0 then return end
		for side, one in { [-1] = { "0000", "Crumpled" }, [1] = { "0010", "Creased" } } do
			local wings, turn = view(steps, { kind = "wings", part = { id = "wings_0" }, conditions = one[1] }, MID + side * 160 - 125, 748, 250, 104)
			wings.ZIndex = 6
			turn(0, -1.15, nil, 0.98)
			local label = words(steps, one[2], one[2], MID + side * 160 - 125, 848, 250, 42, 38)
			label.TextXAlignment = Enum.TextXAlignment.Center
			PaperUI.phone(label, { TextSize = 42 })
		end
		ink(steps, { { MID - 28, 802 }, { MID + 26, 800 } }, 8, PaperUI.W, PaperUI.H)
		ink(steps, { { MID + 8, 784 }, { MID + 28, 800 }, { MID + 8, 817 } }, 8, PaperUI.W, PaperUI.H)
	end

	-- ===== State =====
	local items, index, level, stage = {}, 1, 1, nil -- stage: nil (closed), "zip", "pop", "card"
	local p, dragging, lastMove, idle, offered = 0, false, 0, 0, false
	local seenLocal, testing = 0, false -- the level opened this session (until the server's word comes back); a Studio test
	local turnMain, mainView, sideViews, spin = nil, nil, {}, 0
	local blur

	local function pathAt(t)
		local x = math.clamp(t, 0, 1) * (#PATH - 1)
		local i = math.min(math.floor(x) + 1, #PATH - 1)
		local f, a, b = x - (i - 1), PATH[i], PATH[i + 1]
		return Vector2.new(a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f)
	end
	local function setFrame(o, k)
		o.Image = k <= 6 and Art.unzip1 or Art.unzip2
		local n = (k - 1) % 6
		o.ImageRectOffset = Vector2.new((n % 2) * 512, math.floor(n / 2) * 280)
	end
	-- Draws the bag at progress p (0 shut, 1 open): the in-between pictures cross-fade so the gap grows smoothly.
	local function drawZip()
		local x = p * (FRAMES + 1)
		local k0, t = math.floor(x), x - math.floor(x)
		frameA.Visible = k0 >= 1 and k0 <= FRAMES
		if frameA.Visible then setFrame(frameA, k0) end
		frameB.Visible = k0 + 1 <= FRAMES and t > 0
		if frameB.Visible then setFrame(frameB, k0 + 1); frameB.ImageTransparency = 1 - t end
		opened.Visible = k0 >= FRAMES
		opened.ImageTransparency = k0 >= FRAMES + 1 and 0 or 1 - t
		local at = pathAt(p)
		pull.Position, pull.Visible = UDim2.fromScale(at.X, at.Y), p > 0 and p < 1
	end

	-- The zipper's sound: one long zip at its own pitch. Moving the pull, either way, earns zip sound for the distance
	-- moved (Alan 2026-11-11: stop and it pauses, carry on and it carries on, back and forth zips too); stopped, it
	-- pauses where it is. At the zip's end it starts the zip again; it plays out as the bag pops open.
	local zipSound = Instance.new("Sound")
	zipSound.Name, zipSound.SoundId, zipSound.Looped, zipSound.Volume = "Zipper", ZIP_SOUND, false, 0
	local zipBudget = 0 -- seconds of zip the pull has earned and not yet played
	zipSound.Parent = game:GetService("SoundService")
	task.spawn(function() game:GetService("ContentProvider"):PreloadAsync({ zipSound }) end)
	local haptic = Instance.new("HapticEffect")
	haptic.Type, haptic.Parent = Enum.HapticEffectType.UIClick, cover.Parent
	local function buzz() pcall(function() haptic:Play() end) end

	local function showCard()
		local item = items[index]
		if not item then return end
		if mainView then mainView:Destroy() end
		for _, v in sideViews do v:Destroy() end
		sideViews = {}
		mainView, turnMain = view(card, item, MID - 260, 250, 520, 262)
		mainView.ZIndex = 6
		-- Its neighbours peek past the paper's edges (the concept's frame 7; Alan: fine with the background this dark).
		for side, k in { [-1] = index - 1, [1] = index + 1 } do
			local other = items[k]
			if other then
				local v, turn = view(card, other, side < 0 and 250 or 1370, 290, 300, 190)
				v.ImageTransparency = 0.35; turn(0.6 + side * 0.4)
				table.insert(sideViews, v)
			end
		end
		name.Text, desc.Text = item.part.name, item.part.description or ""
		local token = item.kind == "token"
		you.Text = token and "You got" or "You unlocked"
		if token then drawSteps() end
		for _, thing in steps:GetChildren() do thing.Visible = token end
		desc.Position, desc.Size = UDim2.fromOffset(desc.Position.X.Offset, token and 700 or 712), UDim2.fromOffset(560, token and 46 or 108)
		status.Text = token and "" or item.conditions and "Open in your Hangar" or item.free and "Now in your Hangar" or "Now available for purchase in the Hangar"
		card.Action.Label.Text = token and "Use it" or item.free and not item.conditions and "Put it on" or "See it"
		card.Back.Visible, card.Next.Visible = #items > 1, #items > 1
		dots:ClearAllChildren()
		counter.Text = #items > 8 and (index .. " of " .. #items) or ""
		for i = 1, #items <= 8 and #items or 0 do
			local dot = Instance.new("Frame")
			dot.BorderSizePixel, dot.Size = 0, UDim2.fromOffset(16, 16)
			dot.Position = UDim2.fromOffset(MID - (#items - 1) * 12 + (i - 1) * 24 - 8, ROW_Y - 8)
			dot.BackgroundColor3 = i == index and INK or Color3.fromRGB(190, 180, 165)
			Instance.new("UICorner", dot).CornerRadius = UDim.new(0.5, 0)
			dot.Parent = dots
		end
		dots.Visible, counter.Visible = #items > 1, #items > 1
		spin = 0
	end

	local function close()
		stage, dragging, auto = nil, false, false
		cover.Visible = false
		Audio.quiet("unlock", false)
		if blur then blur:Destroy(); blur = nil end
		if mainView then mainView:Destroy(); mainView = nil end
		for _, v in sideViews do v:Destroy() end
		sideViews = {}
	end

	local function counted()
		if not testing and level > seenLocal then seenLocal = level; api.seen(level) end
	end
	-- The bag is open: it counts as seen, the first thing pops out turning once, then the card shows.
	local function popOut()
		if stage ~= "zip" then return end
		stage, dragging, auto, p = "pop", false, false, 1
		drawZip()
		hint.Visible, open.Visible, exit.Visible = false, false, false
		counted()
		Audio.play("ding"); buzz()
		local item = items[index]
		if not item then close(); return end
		local shown, why = pcall(showCard) -- (a picture that can't be built must not leave the player at an open bag)
		if not shown then warn("The backpack's card: " .. tostring(why)); close(); return end
		card.Visible = true
		for _, label in { you, name, desc, status, counter, steps } do label.Visible = false end
		card.Action.Visible, card.Later.Visible, card.Back.Visible, card.Next.Visible, dots.Visible = false, false, false, false, false
		mainView.Position, mainView.Size = UDim2.fromOffset(960, 700), UDim2.fromOffset(120, 70)
		TweenService:Create(mainView, TweenInfo.new(0.9, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Position = UDim2.fromOffset(960, 400), Size = UDim2.fromOffset(520, 290) }):Play()
		task.delay(0.25, function() Audio.play("purchase") end)
		task.delay(1.2, function()
			if stage ~= "pop" then return end
			stage = "card"
			TweenService:Create(bag, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ Position = UDim2.fromOffset(BAG_X + 667 / 2, BAG_Y + 317 + 700) }):Play()
			for _, label in { you, name, desc, status, counter, steps } do label.Visible = true end
			card.Action.Visible, card.Later.Visible, card.Back.Visible, card.Next.Visible, dots.Visible = true, true, #items > 1, #items > 1, #items > 1
		end)
	end

	-- Opens the backpack for these unlocks (a test from Studio passes its own list and doesn't save).
	local function play(list, newLevel, test)
		if stage or #list == 0 then return end
		-- Ready at the zip's start, paused (Resume later continues from here).
		zipSound.Volume = 0; zipSound:Play(); zipSound:Pause(); zipSound.TimePosition = ZIP_FROM
		zipBudget = 0
		items, index, level, stage, testing = list, 1, newLevel, "zip", test == true
		title.Text = "LEVEL " .. newLevel .. "!"
		p, dragging, auto, idle = 0, false, false, 0
		bag.Image, bag.Position = Art.bagClosed, UDim2.fromOffset(BAG_X + 667 / 2, BAG_Y + 317 + 420)
		card.Visible, hint.Visible, open.Visible, exit.Visible = false, false, true, true
		drawZip()
		blur = Instance.new("BlurEffect")
		blur.Name, blur.Size, blur.Parent = "UnlockBlur", 16, Lighting
		cover.Visible = true
		Audio.quiet("unlock", true) -- the music turns right down under a moment like this (Audio; Alan 2026-11-13)
		-- The backpack rises from the bottom edge.
		TweenService:Create(bag, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Position = UDim2.fromOffset(BAG_X + 667 / 2, BAG_Y + 317) }):Play()
	end
	Unlock.play = play

	-- Open, on the bag's front pocket, for anyone who'd rather not drag (Alan 2026-12-17): the zipper runs by itself. It
	-- took the place of a small Skip beside the bag, which did the same job.
	open = PaperUI.button(bag, "Open", Assets.hangar.buttonGreen, "Open", 333 - 150, 296, 300, 95, -1, function() auto = stage == "zip" end, 56)
	open.ZIndex = 5
	-- The way out while the bag is shut (a tester was stuck here, 2026-12-24); the card has its Later. It counts as seen, or
	-- the menu would bring the bag straight back.
	exit = PaperUI.button(group, "Close", Assets.mainmenu.boxRed, "X", 1226, 212, 76, 76, 2, function()
		if stage == "zip" then counted(); close() end
	end, 46)
	exit.ZIndex = 5
	local function step(d)
		if stage ~= "card" or #items < 2 then return end
		index = (index - 1 + d) % #items + 1
		showCard()
	end
	-- Back and next: ink chevrons drawn on the page either side of the dots (Alan 2026-11-11: paper tags over the
	-- binder holes looked bad).
	local function chevron(name, x, dir)
		local b = Instance.new("TextButton")
		b.Name, b.Text, b.BackgroundTransparency, b.AutoButtonColor = name, "", 1, false
		b.AnchorPoint, b.Position, b.Size, b.ZIndex, b.Parent = Vector2.new(0.5, 0.5), UDim2.fromOffset(x, ROW_Y), UDim2.fromOffset(70, 70), 6, card
		ink(b, { { 35 - 10 * dir, 14 }, { 35 + 12 * dir, 35 }, { 35 - 10 * dir, 56 } }, 10, 70, 70)
		local grow = Instance.new("UIScale")
		grow.Parent = b
		b.MouseEnter:Connect(function() grow.Scale = 1.15 end)
		b.MouseLeave:Connect(function() grow.Scale = 1 end)
		local hit = PaperUI.tapArea(b)
		for _, target in { b, hit } do target.Activated:Connect(function() step(dir) end) end
		return b
	end
	chevron("Back", MID - 150, -1)
	chevron("Next", MID + 150, 1)
	require(script.Parent.PageTurn).on(card, function() return stage == "card" and #items or 1 end, step)
	PaperUI.button(card, "Action", Assets.hangar.buttonGreen, "Put it on", MID - 268, 885, 240, 76, -1, function()
		local item = items[index]
		close()
		if not item then return end
		local flown = mine and mine.presets and mine.presets[player:GetAttribute("SelectedPreset") or 1]
		api.open(item.kind == "token" and Upgrades.first((flown or { loadout = Catalog:starterLoadout() }).loadout, mine and mine.upgrades) or item.kind ~= "class" and item.kind or nil)
	end, 42)
	PaperUI.button(card, "Later", Art.buttonCream, "Later", MID + 28, 885, 240, 76, -1, close, 42) -- (the whole backpack, not one card: Alan 2026-12-17; the arrows go through the cards)

	-- Dragging the zipper: grab near the pull, and it follows your finger along the zipper's path. An input's Position and
	-- a GUI's AbsolutePosition are measured from the same corner: adding the top bar's height put every touch 58 points too
	-- low, past the 50 a phone's zipper takes, so it never moved there (Alan's phone, 2026-12-17).
	local function screenPoint(input) return Vector2.new(input.Position.X, input.Position.Y) end
	local function nearest(point)
		local origin, size = bag.AbsolutePosition, bag.AbsoluteSize
		local best, bestDistance = p, math.huge
		for i = 1, #PATH - 1 do
			local a = origin + size * Vector2.new(PATH[i][1], PATH[i][2])
			local b = origin + size * Vector2.new(PATH[i + 1][1], PATH[i + 1][2])
			local ab = b - a
			local t = math.clamp((point - a):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1)
			local distance = (a + ab * t - point).Magnitude
			if distance < bestDistance then best, bestDistance = (i - 1 + t) / (#PATH - 1), distance end
		end
		return best
	end
	local function pullTo(q)
		local before = math.floor(p * (FRAMES + 1))
		zipBudget = math.min(zipBudget + math.abs(q - p) * ZIP_PER_PULL, 0.3)
		p, lastMove = q, os.clock()
		if math.floor(p * (FRAMES + 1)) ~= before then buzz() end
		drawZip()
		-- The end of the zip curves down: a drag straight across, or along the drawn arrow, stopped at 0.86 to 0.958 of the way
		-- and the bag looked open but never opened (a paid tester, 2026-12-24).
		if p >= 0.96 then popOut() elseif p >= NEARLY then auto = true end
	end
	local swipeFrom
	Input.InputBegan:Connect(function(input)
		local press = input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
		if not press or not cover.Visible then return end
		local point = screenPoint(input)
		if stage == "zip" then
			local at = bag.AbsolutePosition + bag.AbsoluteSize * pathAt(p)
			if (point - at).Magnitude < math.max(150 * bottomScale.Scale, 50) then dragging, idle, finger = true, 0, input end
		elseif stage == "card" then
			swipeFrom = point
		end
	end)
	Input.InputChanged:Connect(function(input)
		if not dragging or auto then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input ~= finger then return end
		pullTo(p + math.clamp(nearest(screenPoint(input)) - p, -0.3, 0.3)) -- (a quick flick: it catches up, where it used to stop)
	end)
	Input.InputEnded:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		if input == finger or input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end -- (another finger lifting doesn't let go)
		if swipeFrom and stage == "card" then
			local dx = screenPoint(input).X - swipeFrom.X
			if math.abs(dx) > 80 * sheet.UIScale.Scale then step(dx < 0 and 1 or -1) end
		end
		swipeFrom = nil
	end)
	Input.InputBegan:Connect(function(input, processed)
		if processed or stage ~= "card" then return end
		if input.KeyCode == Enum.KeyCode.Left then step(-1) elseif input.KeyCode == Enum.KeyCode.Right then step(1) end
	end)

	RunService.RenderStepped:Connect(function(dt)
		if not stage then return end
		-- A small shake while the zipper moves; the hint after a moment idle, for your first few backpacks.
		if auto and stage == "zip" then pullTo(math.min(1, p + dt / 0.5)) end
		local moving = dragging or auto
		local shaking = moving and os.clock() - lastMove < 0.1
		group.Position = shaking and UDim2.fromOffset(math.random(-3, 3), math.random(-3, 3)) or UDim2.new()
		bottom.Position = shaking and UDim2.new(0.5, math.random(-3, 3), 1, math.random(-3, 3)) or UDim2.fromScale(0.5, 1)
		if stage == "zip" then
			if zipSound.IsPlaying then zipBudget -= dt end
			if moving and zipBudget > 0.05 and not zipSound.IsPlaying then
				if zipSound.TimePosition >= ZIP_FROM + ZIP_LONG - 0.05 then zipSound.TimePosition = ZIP_FROM end
				zipSound.Volume = 0.6 * (Root:GetAttribute("SoundVolume") or 1)
				zipSound:Resume()
			elseif zipSound.IsPlaying and (zipBudget <= 0 or not moving) then
				zipSound:Pause()
			elseif zipSound.IsPlaying and zipSound.TimePosition >= ZIP_FROM + ZIP_LONG then
				zipSound:Pause(); zipSound.TimePosition = ZIP_FROM; zipSound:Resume() -- the zip again
			end
		elseif zipSound.TimePosition < ZIP_FROM + ZIP_LONG - 0.05 and zipSound.TimePosition > ZIP_FROM then
			if not zipSound.IsPlaying then zipSound:Resume() end -- the bag is open: the zip plays out
		elseif zipSound.IsPlaying then
			zipSound:Stop()
		end
		if stage == "zip" then
			idle = moving and 0 or idle + dt
			hint.Visible = not moving and idle > HINT_AFTER and api.seenLevel() <= HINT_UP_TO
		end
		-- The item turns all the way round as it pops out, then keeps turning slowly.
		if turnMain then
			spin += dt
			local angle = stage == "pop" and 0.6 + math.pi * 2 * math.min(spin / 1.2, 1) ^ 0.7 or 0.6 + (spin - 1.2) * 0.6
			turnMain(angle)
		end
	end)

	-- ===== The level-up note (in a match) =====
	-- Small and tilted at the top left (Alan 2026-11-11): it flies in folded, unfolds with a burst of confetti, stays,
	-- then folds and flies back out.
	local noteGui = Instance.new("ScreenGui")
	noteGui.Name, noteGui.IgnoreGuiInset, noteGui.ResetOnSpawn, noteGui.DisplayOrder, noteGui.Enabled = "LevelUpNote", true, false, 7, false
	noteGui.Parent = playerGui
	local note = Instance.new("Frame")
	note.Name, note.BackgroundTransparency, note.Size = "Note", 1, UDim2.fromOffset(640, 196)
	note.Parent = noteGui
	local noteScale = Instance.new("UIScale")
	noteScale.Parent = note
	local inner = Instance.new("Frame")
	inner.Name, inner.BackgroundTransparency, inner.Size, inner.Parent = "Inner", 1, UDim2.fromOffset(640, 196), note
	-- The index card three ruled lines shorter (Alan 2026-11-11: too tall): its top and bottom, the rows between cut out
	-- whole so the lines stay evenly spaced (35 pixels apart in the 1024 x 414 picture), nothing stretched.
	local cardTop = image(inner, "CardTop", Assets.ingame.indexCard, 10, 8, 620, 106)
	local cardBottom = image(inner, "CardBottom", Assets.ingame.indexCard, 10, 114, 620, 80.5)
	cardTop.ImageRectSize, cardBottom.ImageRectOffset, cardBottom.ImageRectSize = Vector2.new(1024, 175), Vector2.new(0, 281), Vector2.new(1024, 133)
	cardTop.ScaleType, cardBottom.ScaleType = Enum.ScaleType.Stretch, Enum.ScaleType.Stretch
	local noteTape = image(inner, "Tape", Art.tape, 60, 18, 300, 83, -3)
	local noteTitle = PaperUI.loud(words(inner, "Title", "", 70, 28, 280, 60, 54))
	noteTitle.TextXAlignment, noteTitle.Rotation = Enum.TextXAlignment.Center, -3
	PaperUI.fitWords(noteTitle, 250)
	local bits = { image(inner, "Bit1", Assets.ingame.tapeLabel, 40, 14, 80, 22, 35), image(inner, "Bit2", Assets.ingame.tapeLabel, 318, 8, 80, 22, -30) }
	local line1 = PaperUI.loud(words(inner, "Line1", "", 30, 103, 580, 44, 40))
	local line2 = words(inner, "Line2", "", 30, 147, 580, 36, 32)
	line1.TextXAlignment, line2.TextXAlignment = Enum.TextXAlignment.Center, Enum.TextXAlignment.Center
	PaperUI.fitWords(line1, 570); PaperUI.fitWords(line2, 570)
	cardTop.ZIndex, cardBottom.ZIndex, noteTape.ZIndex, noteTitle.ZIndex, bits[1].ZIndex, bits[2].ZIndex = 1, 1, 2, 3, 4, 4
	-- Every fifth level the note is a rank-up (shared/Ranks): the new badge stuck on the card's top right. A level with nothing new
	-- gets the plain note: its number and what comes next.
	local noteBadge = Ranks.badge(1, 0)
	noteBadge.Position, noteBadge.Size, noteBadge.Rotation, noteBadge.ZIndex = UDim2.fromOffset(440, 12), UDim2.fromOffset(92, 92), 6, 4
	noteBadge.Parent = inner
	-- The unfold: the part below the fold swings down to face you and keeps a faint crease. (No dark shade on it while it
	-- opens: Alan 2026-11-30 saw a grey box.)
	local FOLDED = 104 -- the fold: what shows while it flies (the title tape and the card's top)
	local crease = Instance.new("Frame")
	crease.Name, crease.BorderSizePixel, crease.BackgroundColor3, crease.BackgroundTransparency = "Crease", 0, Color3.fromRGB(90, 70, 50), 0.82
	crease.Position, crease.Size, crease.ZIndex, crease.Parent = UDim2.fromOffset(14, FOLDED), UDim2.fromOffset(612, 2), 5, inner
	-- The part below the fold grows down from it, the card stretching; its words show once it's down.
	-- (A CanvasGroup clipped it before, but in a match Roblox drew that group's card see-through: Alan 2026-11-30.)
	local LOWER = 92
	local lower = Instance.new("Frame")
	lower.Name, lower.BackgroundTransparency, lower.Position, lower.Size, lower.Parent = "Lower", 1, UDim2.fromOffset(0, FOLDED), UDim2.fromOffset(640, LOWER), inner
	local lowerWords = Instance.new("Frame")
	lowerWords.Name, lowerWords.BackgroundTransparency, lowerWords.Parent = "Words", 1, inner
	for _, piece in { cardBottom, crease } do
		local at, size = piece.Position, piece.Size
		piece.Parent, piece.Position = lower, UDim2.new(0, at.X.Offset, (at.Y.Offset - FOLDED) / LOWER, 0)
		if piece ~= crease then piece.Size = UDim2.new(0, size.X.Offset, size.Y.Offset / LOWER, 0) end
	end
	line1.Parent, line2.Parent = lowerWords, lowerWords
	local confetti = Instance.new("Frame")
	confetti.Name, confetti.BackgroundTransparency, confetti.Size, confetti.ZIndex, confetti.Parent = "Confetti", 1, UDim2.fromScale(1, 1), 2, noteGui
	local COLOURS = { Color3.fromRGB(230, 60, 50), Color3.fromRGB(40, 110, 220), Color3.fromRGB(250, 200, 30), Color3.fromRGB(60, 170, 70), Color3.fromRGB(240, 130, 30), Color3.fromRGB(170, 80, 200) }
	local TILT, LIFE = -4, 1.8 -- the note's tilt; a confetti bit's seconds
	-- Its moments in seconds (Alan 2026-11-11: see it come in, then unfold, then sit 4 s, then leave).
	local IN, BEAT, UNFOLD, FOLD, OUT = 0.8, 0.15, 0.7, 0.4, 0.55
	local OPEN = IN + BEAT + UNFOLD
	local noteAt, popped, pieces = -math.huge, true, {}

	-- Confetti shoots up out of the note as it unfolds, then tumbles down and fades.
	local function burst()
		local s = noteScale.Scale
		local from, w = note.AbsolutePosition - noteGui.AbsolutePosition, note.AbsoluteSize.X
		for _ = 1, 45 do
			local bit = Instance.new("Frame")
			bit.BorderSizePixel, bit.BackgroundColor3, bit.AnchorPoint = 0, COLOURS[math.random(#COLOURS)], Vector2.new(0.5, 0.5)
			bit.Size, bit.Rotation, bit.Parent = UDim2.fromOffset(math.random(16, 26) * s, math.random(9, 14) * s), math.random(0, 180), confetti
			local x = math.random()
			table.insert(pieces, { bit = bit, age = 0, wave = math.random() * 6, spin = math.random(-500, 500),
				at = from + Vector2.new(x * w, FOLDED * s), v = Vector2.new((x - 0.5) * 700 + math.random(-120, 120), math.random(-1050, -550)) * s })
		end
	end

	local function levelNote(newLevel, unlocked)
		local rankUp = Ranks.isRankUp(newLevel)
		noteBadge.Visible = rankUp
		noteTitle.Text = rankUp and "RANK UP!" or "LEVEL UP!"
		if rankUp then Ranks.set(noteBadge, newLevel, player:GetAttribute("Prestige")) end
		line1.Text = rankUp and "Level " .. newLevel .. ": you're a " .. Ranks.name(newLevel) .. " now!" or "You're level " .. newLevel .. "!"
		line2.Text = unlocked[1] and unlocked[1].kind == "token" and "And you got an upgrade token." or require(script.Parent.LevelBar).nextLine(newLevel)
		noteAt, popped = os.clock(), false
		noteGui.Enabled = true
		Audio.play("ding")
	end
	Unlock.levelNote = levelNote

	local function ease(a, style, direction) return TweenService:GetValue(math.clamp(a, 0, 1), style, direction) end
	RunService.RenderStepped:Connect(function(dt)
		for i = #pieces, 1, -1 do
			local c = pieces[i]
			c.age += dt
			c.v = c.v * (1 - 1.6 * dt) + Vector2.new(0, 2000 * noteScale.Scale * dt) -- air and gravity
			c.at += (c.v + Vector2.new(math.sin(c.age * 9 + c.wave) * 90 * noteScale.Scale, 0)) * dt -- a flutter side to side
			c.bit.Position, c.bit.Rotation = UDim2.fromOffset(c.at.X, c.at.Y), c.bit.Rotation + c.spin * dt
			c.bit.BackgroundTransparency = math.clamp((c.age - (LIFE - 0.6)) / 0.6, 0, 1)
			if c.age > LIFE then c.bit:Destroy(); table.remove(pieces, i) end
		end
		if not noteGui.Enabled then return end
		local t = os.clock() - noteAt
		local leave = OPEN + NOTE_SECONDS -- when it starts folding up
		if t > leave + FOLD + OUT then noteGui.Enabled = false; return end
		-- 20% smaller than first built on a PC (Alan 2026-11-11); a phone keeps its size so the words stay readable.
		local s = ScreenFit.kind() == "phone" and ScreenFit.scale(ScreenFit.NOTE) * 0.85 or math.max(0.48, ScreenFit.scale(ScreenFit.NOTE) * 0.52) -- (its small line was 9 pixels at 1366 x 768)
		local x, y = ScreenFit.topLeft(noteGui, Vector2.new(640, 196) * s)
		local fly = t < IN and 1 - ease(t / IN, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			or ease((t - leave - FOLD) / OUT, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local open = ease((t - IN - BEAT) / UNFOLD, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			* (1 - ease((t - leave) / FOLD, Enum.EasingStyle.Quad, Enum.EasingDirection.In))
		noteScale.Scale, note.Rotation = s, TILT - 18 * fly
		lower.Size, lower.Visible, lowerWords.Visible = UDim2.fromOffset(640, (196 - FOLDED) * open), open > 0.02, open > 0.9
		note.Position = UDim2.fromOffset(x - fly * (x + 640 * s + 40), y)
		if t >= OPEN - 0.25 and not popped then popped = true; burst() end
	end)

	-- A level-up while playing says so at once (the backpack waits for the Menu). The save comes every 3 s, and right after your own takedowns.
	-- (never in or right after a first match: nothing pops up there, the unlock card comes after the podium: MenuController)
	local function tell(newLevel, unlocked)
		local First = require(script.Parent.FirstVisit)
		if First.firstMatch or First.after then return end
		local token = unlocked[1] and unlocked[1].kind == "token" and unlocked[1] or nil
		local new, rankUp = unlocked[token and 2 or 1], Ranks.isRankUp(newLevel)
		if new or token and not rankUp then MatchNotices.unlock(newLevel, new or token, view, token and token.part.name) end
		if rankUp or not (new or token) then levelNote(newLevel, unlocked) end -- (it says the token too)
	end
	Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
		for _, event in events do
			if event.kind == "death" and event.killerId == tostring(player.UserId) and event.victimId ~= event.killerId then
				task.delay(0.4, function() Root.RoundAction:FireServer("profile") end)
			end
		end
	end)
	local lastLevel
	Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(profile)
		if type(profile) ~= "table" then return end
		local now = Unlock.levelOf(profile)
		if lastLevel and now > lastLevel and player:GetAttribute("InMatch") then tell(now, Unlock.items(lastLevel, now)) end
		mine, lastLevel = profile, now
	end)

	-- Studio test: while DevLevelUp is set, only its pretend level-up waits (your saved unlocks don't), and it isn't saved.
	local testList, testLevel = {}, 0
	local function pretend() return RunService:IsStudio() and Root:GetAttribute("DevLevelUp") ~= nil end
	-- What's waiting to be opened: things above the level already opened, up to yours.
	function Unlock.waiting(profile)
		if pretend() then return testList end
		if type(profile) ~= "table" or type(profile.unlocksSeen) ~= "number" then return {} end
		if profile.unlocksSeen >= seenLocal then seenLocal = 0 end -- the server has caught up (or a prestige started over)
		return Unlock.items(math.max(profile.unlocksSeen, seenLocal), Unlock.levelOf(profile))
	end
	-- The Menu opened: plays the backpack if anything is waiting.
	function Unlock.offer(profile)
		if stage then return end
		local list = Unlock.waiting(profile)
		if pretend() then testList = {} end
		if #list > 0 then play(list, pretend() and testLevel or Unlock.levelOf(profile), pretend()) end
	end
	function Unlock.playing() return stage ~= nil end

	-- Studio tests: DevUnlock = a level opens a backpack with everything up to it (not saved); DevLevelNote = a level
	-- shows that level's note; DevLevelUp = a level is a pretend level-up to it (the note, then the backpack in the Menu).
	if RunService:IsStudio() then
		Root:GetAttributeChangedSignal("DevLevelUp"):Connect(function()
			local n = Root:GetAttribute("DevLevelUp")
			if type(n) == "number" and n > 1 then testList, testLevel = Unlock.items(n - 1, n), n; tell(n, testList) end
		end)
		Root:GetAttributeChangedSignal("DevUnlock"):Connect(function()
			local n = Root:GetAttribute("DevUnlock")
			if type(n) == "number" then close(); play(Unlock.items(1, n), n, true) end
		end)
		Root:GetAttributeChangedSignal("DevLevelNote"):Connect(function()
			local n = Root:GetAttribute("DevLevelNote")
			if type(n) == "number" then tell(n, Unlock.items(n - 1, n)) end
		end)
	end
end

return Unlock
