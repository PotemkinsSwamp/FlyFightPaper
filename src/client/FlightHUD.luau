local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Course = require(game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper").Shared.TrainingCourse)
local HUD = {}

function HUD.start(getPlane, action)
	local gui = Instance.new("ScreenGui")
	gui.Name = "FlightHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local ChalkCloud = require(script.Parent.ChalkCloud)
	local Crayon = require(game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper").Shared.UIAssets).hud
	-- Two reticles: the aim circle (where you want to go) and the nose dot (where the plane and its guns point).
	-- Hollow marks are drawn with a white crayon piece tinted to their colour (the plain outline until it is uploaded).
	local function reticle(name, size, filled, piece)
		local frame = Instance.new("Frame")
		frame.Name, frame.AnchorPoint, frame.Size = name, Vector2.new(0.5, 0.5), UDim2.fromOffset(size, size)
		frame.BackgroundColor3, frame.BackgroundTransparency, frame.BorderSizePixel = Color3.fromRGB(235, 245, 250), filled and 0 or 1, 0
		Instance.new("UICorner", frame).CornerRadius = UDim.new(0.5, 0)
		-- Filled dots get a dark outline so they stand out against the pale room.
		local ring = Instance.new("UIStroke")
		ring.Color, ring.Thickness, ring.Transparency = filled and Color3.fromRGB(10, 20, 15) or Color3.fromRGB(255, 240, 170), 2, filled and 0.2 or 0.1
		ring.Parent = frame
		if piece and piece ~= "" then
			local art = Instance.new("ImageLabel")
			art.Name, art.Image, art.BackgroundTransparency = "Crayon", piece, 1
			art.AnchorPoint, art.Position, art.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1)
			art.Parent, ring.Enabled = frame, false
		end
		frame.Visible = false
		frame.Parent = gui
		return frame
	end
	local function tint(frame, color, transparency)
		frame.UIStroke.Color = color
		local art = frame:FindFirstChild("Crayon")
		if art then art.ImageColor3, art.ImageTransparency = color, transparency or 0 end
	end
	local aimCircle = reticle("AimCircle", 30, false, Crayon.ring)
	aimCircle.UIStroke.Thickness = 3
	-- Settings screen: crosshair colour tints the aim circle; size scales both reticles (nose dot keeps green/red).
	local CROSSHAIR_COLORS = { green = Color3.fromRGB(60, 255, 90), red = Color3.fromRGB(255, 60, 70), blue = Color3.fromRGB(0, 235, 255),
		yellow = Color3.fromRGB(255, 225, 40), purple = Color3.fromRGB(190, 110, 255), white = Color3.fromRGB(250, 250, 250) }
	local CROSSHAIR_SIZES = { Small = 0.75, Medium = 1, Large = 1.4 }
	local Settings = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
	local crosshairScale = 1
	local function applyCrosshair()
		tint(aimCircle, CROSSHAIR_COLORS[Settings:GetAttribute("CrosshairColor")] or CROSSHAIR_COLORS.blue)
		crosshairScale = CROSSHAIR_SIZES[Settings:GetAttribute("CrosshairSize")] or 1
		aimCircle.Size = UDim2.fromOffset(30 * crosshairScale, 30 * crosshairScale)
	end
	Settings:GetAttributeChangedSignal("CrosshairColor"):Connect(applyCrosshair)
	Settings:GetAttributeChangedSignal("CrosshairSize"):Connect(applyCrosshair)
	applyCrosshair()
	-- Bright green; turns red and grows a little only while it sits on an orange lead ring with the target in range.
	-- Phones (Alan 2026-10-23): yellow when the shots land only thanks to the touch aim help (AimHelp), so players
	-- learn what the game does for them.
	local NOSE, NOSE_ON, NOSE_HELPED = Color3.fromRGB(60, 255, 90), Color3.fromRGB(255, 40, 60), Color3.fromRGB(255, 215, 40)
	local noseDot = reticle("NoseDot", 10, true)
	noseDot.BackgroundColor3 = NOSE
	-- Eraser seeker: any enemy inside this circle (and in range) starts locking; a box on it shrinks and turns red.
	-- Four corners, like a camera's finder (Alan 2027-01-01: "I don't like the eraser ring"; picture .planning/modes-fix/marks/marks.png).
	local seeker = reticle("EraserSeeker", 100, false)
	seeker.UIStroke.Enabled = false
	for i = 0, 3 do
		local x, y = i % 2, i // 2
		for _, size in { UDim2.new(0.2, 0, 0, 4), UDim2.new(0, 4, 0.2, 0) } do
			local bar = Instance.new("Frame")
			bar.Name, bar.AnchorPoint, bar.Position, bar.Size = "Corner", Vector2.new(x, y), UDim2.fromScale(x, y), size
			bar.BackgroundColor3, bar.BackgroundTransparency, bar.BorderSizePixel, bar.Parent = Color3.fromRGB(255, 150, 180), 0.15, 0, seeker
			local edge = Instance.new("UIStroke")
			edge.Color, edge.Thickness, edge.Transparency, edge.Parent = Color3.fromRGB(70, 20, 35), 1, 0.45, bar
		end
	end
	local lockBox = reticle("LockBox", 60, false, Crayon.bracket)
	lockBox.UICorner:Destroy()
	local FlightState = require(script.Parent.FlightController).state
	local Glide = require(script.Parent.PlaneGlide)
	-- Aim help: a lead marker for the enemy nearest the nose, with a bracket on that enemy.
	local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
	local Gameplay = require(Root.Generated.Gameplay)
	local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), Gameplay)
	local CombatRules = require(Root.Shared.CombatRules)
	local AimHelp = require(Root.Shared.AimHelp)
	local Aircraft, SkinFit = require(Root.Shared.Aircraft), require(Root.Shared.SkinFit)
	local Touch = require(script.Parent.TouchControls)
	-- The lead marker is the "second crosshair": put the nose dot on it and the shots meet the enemy.
	-- One lead marker per weapon type (Alan): left-click weapon = orange ring, right-click weapon = cyan diamond.
	-- Each fills in when its own shots would hit now.
	local LEAD_LOOKS = {
		{ name = "LeadPipper", size = 26, color = Color3.fromRGB(255, 150, 60), round = true },
		{ name = "LeadPipper2", size = 22, color = Color3.fromRGB(70, 225, 255), round = false },
	}
	local pippers, leadLines = {}, {}
	for group, look in ipairs(LEAD_LOOKS) do
		local pipper = reticle(look.name, look.size, false, look.round and Crayon.ring or Crayon.keyBox)
		pipper.UIStroke.Thickness, pipper.BackgroundColor3 = 3, look.color
		tint(pipper, look.color)
		if not look.round then pipper.UICorner:Destroy(); pipper.Rotation = 45 end
		local line = Instance.new("Frame")
		line.Name, line.AnchorPoint, line.BorderSizePixel = "LeadLine" .. group, Vector2.new(0.5, 0.5), 0
		line.BackgroundColor3, line.BackgroundTransparency, line.Visible = look.color, 0.45, false
		line.Parent = gui
		pippers[group], leadLines[group] = pipper, line
	end
	local motion = {}
	local bracket = reticle("TargetBracket", 34, false, Crayon.bracket)
	bracket.UICorner:Destroy()
	bracket.UIStroke.Transparency = 0.3
	tint(bracket, Color3.fromRGB(255, 150, 60), 0.1)
	local planes = workspace:WaitForChild("Planes")
	local function enemy(me, other)
		if other == me then return false end
		-- Ink Spill: two inky planes can't hurt each other, nor can two clean ones (InkSpillRules.canHurt).
		if require(script.Parent.DayState).mode() == "INK" then return (me:GetAttribute("Inky") == true) ~= (other:GetAttribute("Inky") == true) end
		local team = me:GetAttribute("Team") or ""
		return team == "" or other:GetAttribute("Team") ~= team
	end
	-- Planes that matter more get an outline of their own and a word above the name (Alan 2026-12-16,
	-- docs/plan/PLAYER-INTERACTION-PLAN.md): the first that fits. Everyone sees WANTED and
	-- BOUNTY; DUEL and RIVAL only the one who has them.
	local MARK = require(script.Parent.MatchBoard).COLOURS
	local MARKS = {
		{ word = "WANTED", color = MARK.wanted, pulse = true, fits = function(other) return other:GetAttribute("Wanted") == true end },
		{ word = "BOUNTY", color = MARK.bounty, fits = function(other) return (other:GetAttribute("Bounty") or 0) > 0 end },
		{ word = "DUEL", color = MARK.duel, fits = function(other) return Players.LocalPlayer:GetAttribute("DuelWith") == other.Name end },
		{ word = "RIVAL", color = MARK.rival, fits = function(other) return Players.LocalPlayer:GetAttribute("RivalId") == other.Name end },
	}
	local function markOf(other)
		for _, mark in MARKS do if mark.fits(other) then return mark end end
		return nil
	end
	local function markWord(other, mark, shown)
		local root = other:FindFirstChild("Root")
		local tag = root and root:FindFirstChild("PilotName")
		if not tag then return end
		local label = tag:FindFirstChild("Mark")
		if not label then
			if not (mark and shown) then return end
			tag.ClipsDescendants = false
			label = Instance.new("TextLabel")
			label.Name, label.BackgroundTransparency, label.FontFace, label.TextSize = "Mark", 1, Font.fromEnum(Enum.Font.PermanentMarker), 20
			-- (its box must reach a little into the tag's: Roblox does not draw one that lies wholly outside)
			label.AnchorPoint, label.Position, label.Size = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 0, 4), UDim2.new(1, 0, 0, 27)
			label.TextYAlignment = Enum.TextYAlignment.Top
			label.TextColor3 = Color3.new(1, 1, 1) -- white in the mark's colour: the colour alone was hard to read over the town
			local edge = Instance.new("UIStroke")
			edge.Name, edge.Thickness, edge.Parent = "Edge", 3, label
			label.Parent = tag
		end
		label.Visible = mark ~= nil and shown
		if mark then label.Text, label.Edge.Color = mark.word, mark.color end
	end
	-- A small diamond over every enemy on screen, at any range, so distant planes can be found.
	-- Low health: a pulsing red border around the screen.
	-- Screen-edge warnings are a red crayon scribble around the edges (low health pulses, a lock on you flashes).
	local function scribble(name, color)
		local frame = Instance.new("ImageLabel")
		frame.Name, frame.Image, frame.ImageColor3, frame.BackgroundTransparency = name, Crayon.scribble, color, 1
		frame.Size, frame.ScaleType, frame.Visible, frame.Parent = UDim2.fromScale(1, 1), Enum.ScaleType.Stretch, false, gui
		return frame
	end
	local danger = scribble("LowHealth", Color3.fromRGB(200, 40, 30))
	local markers = {}
	local function markerFor(index)
		local marker = markers[index]
		if not marker then
			marker = Instance.new("Frame")
			marker.Name, marker.AnchorPoint, marker.Size, marker.Rotation = "EnemyMarker", Vector2.new(0.5, 1), UDim2.fromOffset(9, 9), 45
			marker.BackgroundColor3, marker.BackgroundTransparency, marker.BorderSizePixel = Color3.fromRGB(255, 120, 80), 0.15, 0
			marker.Parent = gui
			markers[index] = marker
		end
		return marker
	end
	-- Off-screen arrows: a crayon double chevron (pointing right, turned to aim) at the screen edge.
	local arrows = {}
	local Zone = require(script.Parent.ControlZone)
	local zoneArrow
	local function makeArrow(name)
		local arrow = Instance.new("ImageLabel")
		arrow.Name, arrow.AnchorPoint, arrow.Size, arrow.BackgroundTransparency = name, Vector2.new(0.5, 0.5), UDim2.fromOffset(40, 40), 1
		arrow.Image, arrow.ScaleType, arrow.Visible = Crayon.arrow, Enum.ScaleType.Fit, false
		Instance.new("UIScale").Parent = arrow
		arrow.Parent = gui
		return arrow
	end
	zoneArrow = makeArrow("ZoneArrow")
	-- Who is shooting you: a big red arrow that follows them until SHOT_FOR seconds after their last hit (Alan 2026-12-26: "the arrow
	-- should only pop up if you're being shot at and it's pointing to the person that's shooting at you, not just all the enemies").
	-- And one quiet arrow to the nearest enemy, only when none has been on screen for ALONE_FOR seconds: it finds a new player a fight.
	local SHOT_FOR, ALONE_FOR = 3, 1
	local shooterArrow, quietArrow = makeArrow("ShooterArrow"), makeArrow("NearestArrow")
	local mateArrow = makeArrow("PartnerArrow") -- two a side: always where your partner is (Alan 2027-01-01)
	quietArrow.ImageTransparency = 0.4
	local seenAt, nearestFoe = 0, nil -- when an enemy was last on screen; the one the quiet arrow is on
	-- A first match before its first takedown (FlightState.firstFight, set by MatchTips; Alan 2026-12-29: it "took like 50 seconds to
	-- show up"): the same arrow, bold, from the first moment no enemy is in plain sight: not behind a wall, and within PLAIN studs.
	local PLAIN, FIRST_FOR = 800, 0.3
	local zoneMoveArrow, lastZone, zoneMovedUntil = makeArrow("ZoneMoveArrow"), nil, 0
	local LOST_FOR = 6
	local DuctRules = require(Root.Shared.DuctRules)
	local outArrow, ductSince = makeArrow("WayOutArrow"), nil
	local outWords -- "Way out", beside it (made below, with the lettering)
	local playing = false -- (a round is on)
	local function arrowFor(index)
		local arrow = arrows[index]
		if not arrow then
			arrow = makeArrow("OffscreenArrow")
			arrows[index] = arrow
		end
		return arrow
	end
	-- The aimed (non-homing) weapon on each trigger: { [1] = left-click weapon, [2] = right-click weapon }.
	-- Phones with Settings "Faster gun on FIRE": the faster gun is trigger 1 (the server's word, CombatService:fastFirst).
	local function fastFirst() return Players.LocalPlayer:GetAttribute("FastFirst") == true and Catalog or nil end
	local gunsFor, gunsFound -- the mounts they were worked out from (asked every frame), and the answer
	local function gunWeapons(plane)
		local mounts = plane:GetAttribute("Mounts") or ""
		local key = mounts .. (fastFirst() and "+" or "")
		if key == gunsFor then return gunsFound end
		local found = {}
		local ids=string.split(mounts, ",")
		local groups=assert(CombatRules.triggerGroups({weapon_mounts=ids}, fastFirst()))
		for slot, id in ipairs(ids) do
			local weapon = id ~= "" and Catalog:get(id)
			if weapon and not weapon.homing then found[groups[slot]] = found[groups[slot]] or weapon end
		end
		gunsFor, gunsFound = key, found
		return found
	end
	-- Words on paper (Alan, 2026-10-13: notebook strips and big crayon-marker words, like the menus). Panels are
	-- laid out for 1080p and scaled to the screen height, so the HUD keeps the same share of any screen.
	local ScoreRows = require(Root.Shared.ScoreRows)
	local ScreenFit = require(script.Parent.ScreenFit)
	local Guide = require(script.Parent.Guide)
local PaperUI = require(script.Parent.PaperUI)
	local NameLine = require(script.Parent.NameLine)
	local UIArt = require(Root.Shared.UIAssets)
	local GoldRush = require(Root.Shared.GoldRushRules)
	outWords = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(gui, "WayOut", "Way out", 0, 0, 260, 50, 34)))
	outWords.AnchorPoint, outWords.TextXAlignment, outWords.TextColor3, outWords.Visible = Vector2.new(0.5, 0.5), Enum.TextXAlignment.Center, Color3.new(1, 1, 1), false
	local function panel(name, anchor, position, size)
		local frame = Instance.new("Frame")
		frame.Name, frame.AnchorPoint, frame.BackgroundTransparency = name, anchor, 1
		frame.Position, frame.Size, frame.Parent = position, size, gui
		local scale = Instance.new("UIScale")
		scale.Parent = frame
		-- Phones: a smaller floor (0.4 of 1080p still reads at about 15 points), so the HUD doesn't eat a small screen.
		ScreenFit.watch(function() scale.Scale = ScreenFit.scale(ScreenFit.HUD) end)
		return frame
	end
	-- A paper piece with centred words that shrink to fit and keep clear of the torn ends.
	local function note(parent, name, id, w, h, y, textSize)
		local paper = Instance.new("ImageLabel")
		paper.Name, paper.Image, paper.BackgroundTransparency, paper.ScaleType = name, id, 1, Enum.ScaleType.Stretch
		paper.AnchorPoint, paper.Position, paper.Size, paper.Visible = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, y), UDim2.fromOffset(w, h), false
		local words = PaperUI.loud(PaperUI.words(paper, "Words", "", 0, 0, 0, 0, textSize))
		words.Size, words.TextXAlignment, words.TextScaled, words.RichText = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center, true, true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize, cap.Parent = textSize, words
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = UDim.new(0.07, 0), UDim.new(0.07, 0), UDim.new(0.16, 0), UDim.new(0.1, 0)
		pad.Parent, paper.Parent = words, parent
		return PaperUI.keepShape(paper, id) -- (never squashed soft: a phone's narrower strips)
	end
	-- Top middle: round strip, news note, then either a warning (someone is after you) or your own eraser's lock.
	local top = panel("Top", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 8), UDim2.fromOffset(900, 340))
	-- The match strip: a lilac paper pencil (Alan 2026-12-04, docs/decisions/2026-12-04-match-timer-pencil.md). The tip,
	-- the paper's two ends and the eraser keep their shape; the plain middle repeats (never stretched); the paper grows
	-- to its words, which keep their size (a phone's line is shorter: closer gaps).
	local PENCIL = { tip = { 0, 97 }, left = { 105, 188 }, right = { 301, 188 }, eraser = { 497, 106 } } -- x and width on the 200-tall ends picture
	local MIDDLE_W, FADE, TUCK = 907, 48, 10 -- the middle picture's width; the ends overlap it by FADE (they fade into it); the tip and eraser tuck under the paper
	local round = Instance.new("Frame")
	round.Name, round.BackgroundTransparency, round.AnchorPoint = "Round", 1, Vector2.new(0.5, 0)
	round.Position, round.Size, round.Visible, round.Parent = UDim2.new(0.5, 0, 0, 0), UDim2.fromOffset(600, 92), false, top
	local pencil = {}
	for name, at in PENCIL do
		local piece = Instance.new("ImageLabel")
		piece.Name, piece.Image, piece.BackgroundTransparency = name, UIArt.hud.pencilEnds, 1
		piece.ImageRectOffset, piece.ImageRectSize = Vector2.new(at[1], 0), Vector2.new(at[2], 200)
		piece.ZIndex, piece.Parent = (name == "tip" or name == "eraser") and 1 or 3, round
		pencil[name] = piece
	end
	local paperMiddle = Instance.new("ImageLabel")
	paperMiddle.Name, paperMiddle.Image, paperMiddle.BackgroundTransparency = "Middle", UIArt.hud.pencilMiddle, 1
	paperMiddle.ScaleType, paperMiddle.ZIndex, paperMiddle.Parent = Enum.ScaleType.Tile, 2, round
	-- (a thin dark edge, as the concept: the loud style's second dark stroke made blobs of the coloured letters)
	local roundWords = PaperUI.blackOutline(PaperUI.words(round, "Words", "", 0, 0, 0, 0, 48))
	roundWords.TextXAlignment, roundWords.RichText, roundWords.ZIndex = Enum.TextXAlignment.Center, true, 4
	-- Phones have no Tab: a tap on the score strip opens and closes the scoreboard (Scoreboard).
	local standings = Instance.new("TextButton")
	standings.Name, standings.Text, standings.BackgroundTransparency, standings.Size, standings.Parent = "Standings", "", 1, UDim2.fromScale(1, 1), round
	standings.ZIndex = 6
	local function toggleStandings() Root:SetAttribute("StandingsOpen", not Root:GetAttribute("StandingsOpen") or nil) end
	standings.Activated:Connect(toggleStandings)
	-- ... and a small paper right under the strip always says so (Alan 2026-12-14: he asked for a standings button while
	-- the tap was already there). It takes the tap too, right under the pencil. The Menu button's
	-- paper in blue (Alan 2026-12-15: his pick; the notebook slip was "a really poor asset"), at its own shape; its letters
	-- are about 15 points on a phone. How long they stay open is counted (telemetry, "standings").
	local tapPaper = note(top, "TapStandings", UIArt.mainmenu.strip.blue, 372, 95, 88, 40) -- (3.91 wide to 1 high, the strip's own shape: any narrower and its pins squash)
	local tapButton = standings:Clone()
	tapButton.Parent = tapPaper
	tapButton.Activated:Connect(toggleStandings)
	tapPaper.Words.Text = "Tap for standings"
	local standingsSince
	local star = PaperUI.image(round, "Star", UIArt.results.goldStar, 0, 0, 52, 52)
	star.AnchorPoint, star.Visible, star.ZIndex = Vector2.new(0.5, 0.5), false, 5
	-- Lays the pencil out round its words (and the gold star's room in 1st place). Runs when the words or the place
	-- change; `starRoom` is set by the round's news below.
	-- The paper never shrinks while only the numbers change (Alan 2026-12-04, a phone: the timer "pulsates": Kalam's
	-- digits differ in width, so "4:59" -> "4:58" resized the pencil every second); new words start it afresh.
	local starRoom, laidOut, shape, widest = false, nil, nil, 0
	local climb = require(script.Parent.PlaceLadder).new(round)
	local Day = require(script.Parent.DayStrip) -- (a special mode draws its own content on the strip)
	local function layPencil()
		local h = PaperUI.isPhone() and 88 or 92
		local screen = roundWords.AbsoluteSize.Y > 0 and roundWords.Size.Y.Offset / roundWords.AbsoluteSize.Y or 1
		local textW = math.ceil(roundWords.TextBounds.X * screen)
		local now = string.gsub(roundWords.Text, "%d", "0")
		if now ~= shape then shape, widest = now, 0 end
		textW = math.max(textW, widest)
		widest = textW
		local day = Day.width()
		roundWords.Visible, textW = day == nil, day or textW
		local key = textW .. "|" .. h .. "|" .. tostring(starRoom) .. "|" .. tostring(day ~= nil)
		if key == laidOut then return end
		laidOut = key
		local s, pad, starW = h / 200, h * 0.42, starRoom and h * 0.62 or 0
		local paperW = math.max(textW + pad * 2 + starW, (PENCIL.left[2] + PENCIL.right[2] - FADE) * s)
		local tipW, eraserW, tuck = PENCIL.tip[2] * s, PENCIL.eraser[2] * s, TUCK * s
		local x0 = tipW - tuck
		local width = x0 + paperW + eraserW - tuck
		local function put(piece, x, w) piece.Position, piece.Size = UDim2.fromOffset(x, 0), UDim2.fromOffset(w, h) end
		put(pencil.tip, 0, tipW)
		put(pencil.left, x0, PENCIL.left[2] * s)
		put(pencil.right, x0 + paperW - PENCIL.right[2] * s, PENCIL.right[2] * s)
		put(pencil.eraser, width - eraserW, eraserW)
		local middleW = math.max(1, paperW - (PENCIL.left[2] + PENCIL.right[2] - FADE * 2) * s)
		put(paperMiddle, x0 + (PENCIL.left[2] - FADE) * s, middleW)
		paperMiddle.TileSize = UDim2.fromScale(MIDDLE_W * s / middleW, 1)
		put(roundWords, x0, paperW - starW)
		put(Day.frame, x0, paperW - starW)
		star.Size, star.Position = UDim2.fromOffset(h * 0.57, h * 0.57), UDim2.fromOffset(x0 + paperW - pad * 0.6 - starW / 2, h / 2 + 2)
		round.Size = UDim2.fromOffset(width, h)
	end
	Day.start(round, top, layPencil)
	roundWords:GetPropertyChangedSignal("TextBounds"):Connect(layPencil)
	PaperUI.onPhone(function() laidOut = nil; layPencil() end) -- (a phone's strip is a little lower)
	-- News note: the crumpled tape label tinted yellow (Alan's pick), kept at the label's own shape (7.3:1) so
	-- nothing stretches (Alan: the stretched pinned menu strip looked bad).
	local status = note(top, "Status", UIArt.ingame.tapeLabel, 560, 76, 84, 32)
	status.ImageColor3 = Color3.fromRGB(255, 215, 80)
	-- Pinned at both ends with the kill feed's push pins (separate pieces, so they keep their own shape).
	for _, x in { 0.07, 0.93 } do
		local pin = PaperUI.image(status, "Pin", UIArt.hud.pinRed, 0, 0, 30, 30)
		pin.Position = UDim2.new(x, 0, 0.5, -2)
	end
	status.Words.UIPadding.PaddingLeft, status.Words.UIPadding.PaddingRight = UDim.new(0.12, 0), UDim.new(0.12, 0) -- words stay clear of the pins
	-- Folded by a part you don't have yet (docs/plan/SHOP-MONEY-PLAN.md N): a goal the shop's Featured card picks up (the
	-- fold cam's box offers the part itself: FoldCam).
	local owned = {}
	Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(profile) owned = profile.ownership or owned end)
	Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
		for _, event in events do
			local part = event.kind == "death" and not event.practice and event.victimId == tostring(Players.LocalPlayer.UserId) and event.killer
				and event.killerId ~= event.victimId and event.how and Catalog:get(event.how.weapon or "")
			if part and not owned[part.id] then
				Players.LocalPlayer:SetAttribute("FoldGoal", part.id) -- the shop's Featured card picks it up (this client only)
			end
		end
	end)
	local threat = note(top, "Threat", UIArt.hud.incoming, 600, 198, 150, 56)
	threat.Words.Size, threat.Words.UIPadding.PaddingTop = UDim2.fromScale(1, 0.66), UDim.new(0.2, 0)
	threat.Words.FontFace = Font.fromEnum(Enum.Font.PermanentMarker) -- the heavy marker of concept 2's INCOMING!
	local sub = PaperUI.words(threat, "Sub", "", 0, 0, 0, 0, 28)
	sub.Position, sub.Size, sub.TextXAlignment, sub.TextScaled = UDim2.new(0.12, 0, 0.58, 0), UDim2.fromScale(0.76, 0.26), Enum.TextXAlignment.Center, true
	local subCap = Instance.new("UITextSizeConstraint")
	subCap.MaxTextSize, subCap.Parent = 28, sub
	local lockInfo = note(top, "LockInfo", UIArt.hud.notebook, 640, 62, 158, 32)
	local lockLine -- the lock strip's last line with a name in it (NameLine redraws only on a change)
	-- Airspace Control: a notebook strip under the round strip: red cells | who holds the zone | blue cells, each
	-- side filling toward the control target (whole cells). The notes below it move down to make room.
	local capture = note(top, "Capture", UIArt.hud.notebook, 640, 70, 84, 30)
	capture.Words.Position, capture.Words.Size = UDim2.fromScale(0.35, 0), UDim2.fromScale(0.3, 1)
	capture.Words.UIPadding.PaddingLeft, capture.Words.UIPadding.PaddingRight = UDim.new(0, 0), UDim.new(0, 0)
	local captureCells = { {}, {} }
	for side, colour in { "red", "blue" } do
		for k = 1, 10 do
			local x = side == 1 and 44 + (k - 1) * 18 or 640 - 44 - 16 - (k - 1) * 18 -- both fill from the outside in
			PaperUI.image(capture, "Empty", UIArt.hangar.bar.empty, x, 26, 16, 18)
			captureCells[side][k] = PaperUI.image(capture, "Fill", UIArt.hangar.bar[colour], x, 26, 16, 18)
		end
	end
	local teams = { ["team:1"] = 0, ["team:2"] = 0 }
	-- The screen map's top middle (ScreenFit): the match strip is in the top row; the notes stack under it.
	ScreenFit.inRow(round)
	ScreenFit.inRow(tapPaper) -- (the notes stack under it too)
	ScreenFit.inColumn(capture, 1); ScreenFit.inColumn(status, 2); ScreenFit.inColumn(threat, 4); ScreenFit.inColumn(lockInfo, 4)
	for _, piece in { capture, status, threat, lockInfo } do Instance.new("UIScale", piece).Name = "Fit" end -- shrinks it into a small phone's gap
	-- Top right: the last four knock-downs, oldest on top, one torn notebook slip each (CombatEffects fills and fades them), pinned with a
	-- blue pin when the line is about you and a red one otherwise.
	local feed = panel("KillFeed", Vector2.new(1, 0), UDim2.new(1, -16, 0, 10), UDim2.fromOffset(530, 240))
	ScreenFit.atSide(feed)
	for i = 1, 4 do
		local slip = note(feed, "Slip" .. i, UIArt.hud.slip, 530, 54, (i - 1) * 58, 26) -- 530 (was 450): room for two rank badges at the same word size
		slip.Words.UIPadding.PaddingLeft = UDim.new(0.11, 0)
		local pin = PaperUI.image(slip, "Pin", UIArt.hud.pinRed, 14, -6, 30, 30)
		slip.Words:GetPropertyChangedSignal("Text"):Connect(function()
			local mine = slip.Words.Text:find("%f[%a][Yy]ou%f[%A]") or slip.Words.Text:find("%f[%a][Yy]our%f[%A]")
			pin.Image = mine and UIArt.hud.pinBlue or UIArt.hud.pinRed
		end)
	end
	local alarm = scribble("LockAlarm", Color3.fromRGB(255, 60, 40))
	-- Crayon colours for the round strip's words.
	local function crayon(text, hex) return string.format('<font color="#%s">%s</font>', hex, text) end
	-- The strip hides in the tutorial room (lessons, the Hangar Range). Its round pauses there and sends nothing, so the
	-- room's own flag re-checks it (Alan 2026-11-09: the FFA strip stayed over the Range after a match).
	local stripShown = { match = false, first = false }
	function stripShown.refresh()
		local on = stripShown.match and not Root:GetAttribute("TutorialRoom")
		round.Visible, star.Visible = on, stripShown.first and on
	end
	Root:GetAttributeChangedSignal("TutorialRoom"):Connect(stripShown.refresh)
	-- A duel (DuelScreens): its rounds on the same pencil.
	local Duel = require(script.Parent.DuelScreens)
	Duel.changed.Event:Connect(function()
		local text = Duel.line(crayon)
		local fighting = Duel.view ~= nil and (Duel.view.phase == "FIGHT" or Duel.view.phase == "SHOWN")
		standings.Visible = Duel.view == nil or fighting -- (a tap opens the duel's own board: Scoreboard)
		if Duel.view then playing = fighting end
		if not Duel.view and not Root:GetAttribute("Duel") and text == nil and not stripShown.duel then return end
		stripShown.duel = Duel.view ~= nil
		Day.match(false)
		climb(nil)
		roundWords.Text, stripShown.match, stripShown.first, starRoom, capture.Visible = text or "", text ~= nil, false, false, false
		stripShown.refresh()
		layPencil()
		Duel.icons(round, roundWords)
	end)
	game.ReplicatedStorage.FlyFightPaper:WaitForChild("RoundView").OnClientEvent:Connect(function(snapshot)
		if Duel.view then Day.match(false); return end
		playing = snapshot.phase == "ACTIVE"
		local remaining=snapshot.endsAt and math.max(0,math.ceil(snapshot.endsAt-snapshot.serverTime)) or 0
		local text=crayon(Day.NAMES[snapshot.mode] or snapshot.mode or "","D7282F").."   "..crayon(string.format("%d:%02d",math.floor(remaining/60),remaining%60),"1F5BC8")
		local apart=PaperUI.isPhone() and "  " or "   " -- (a phone: closer, so the line is shorter and its words bigger)
		local first,rung,among,points=false,nil,nil,nil -- (rung: your place on the ladder, free-for-all only)
		if require(Root.Shared.MatchRules).teams(snapshot.mode) and snapshot.teams then
			text..=apart..crayon(string.format("Red %.0f",snapshot.teams["team:1"]),"D22828").." - "..crayon(string.format("Blue %.0f",snapshot.teams["team:2"]),"2850D2")
		elseif snapshot.pilots then
			-- Free-for-all: your points and place (pilots matched by name, like the results sheet).
			local me=Players.LocalPlayer;local mine
			for _,pilot in snapshot.pilots do if pilot.displayName==me.DisplayName or pilot.displayName==me.Name then mine=pilot end end
			if mine then
				local place=table.find(ScoreRows.sorted(snapshot.pilots),mine) -- (the scoreboard's own order)
				local suffix=({"st","nd","rd"})[place] or "th"
				text..=apart..crayon(string.format("%d pts",mine.contribution or 0),"D7282F").."   "..crayon(place..suffix,"7B3FB8")
				rung,among,points=place,#snapshot.pilots,mine.contribution or 0
				first=place==1 and points>0
			end
		end
		-- Between rounds the strip says what comes next (it showed the old round's mode at 0:00), and with more players here when. The
		-- winners' moment hides it.
		if snapshot.phase ~= "ACTIVE" and snapshot.phase ~= "ENDING" then
			local mode = snapshot.phase == "HANGAR" and (Root:GetAttribute("DevMode") or snapshot.nextMode) -- (DevMode: Studio's mode buttons)
			local left = snapshot.phaseEndsAt and math.max(0, math.ceil(snapshot.phaseEndsAt - snapshot.serverTime))
			text = mode and crayon("NEXT", "D7282F") .. "   " .. crayon(Day.NAMES[mode] or mode, "1F5BC8")
				.. (left and apart .. crayon(string.format("%d:%02d", math.floor(left / 60), left % 60), "7B3FB8") or "") or nil
			first, rung = false, nil
		end
		Day.match((snapshot.phase == "ACTIVE" or snapshot.phase == "ENDING") and snapshot.endsAt ~= nil and FlightState.aimPoint == nil)
		if Day.width() then first, rung = false, nil end -- (no ladder or gold star beside a special mode's own strip)
		climb(rung, among, points)
		-- The gold star sits at the strip's right end, so 1st-place words make room for it.
		-- No round running (the Range, the tutorial's own room): no clock, mode or place.
		roundWords.Text, stripShown.match, stripShown.first = text or "", text ~= nil and snapshot.endsAt ~= nil and FlightState.aimPoint == nil, first
		stripShown.refresh()
		local control = snapshot.mode == "CONTROL" and (snapshot.phase == "ACTIVE" or snapshot.phase == "ENDING") -- (it lay behind the report card and the vote)
		teams = snapshot.teams or teams
		capture.Visible = control and not Root:GetAttribute("StandingsOpen")
		starRoom = first -- (the gold star's room at the paper's right end)
		layPencil()
	end)
	-- In the hangar: the crayon hangar menu (service, builds, LAUNCH).
	local desk = require(script.Parent.DeskHangar).new(gui.Parent, { flight = action, round = game.ReplicatedStorage.FlyFightPaper.RoundAction, feed = feed })
	-- The match strip and the kill feed stay up at the desk too (Alan 2026-10-22: the quick menu leaves them in
	-- view), so they live on their own layer that hides only with the rest of the game's HUD.
	local matchInfo = Instance.new("ScreenGui")
	matchInfo.Name, matchInfo.ResetOnSpawn, matchInfo.IgnoreGuiInset, matchInfo.Parent = "MatchInfo", false, true, gui.Parent
	top.Parent, feed.Parent = matchInfo, matchInfo
	-- Whether the kill feed shows is decided here and nowhere else (two scripts setting it made it flash on phones, Alan
	-- 2026-12-17): away in a lesson, under the scoreboard, and while something lies on its corner (FeedAway: Reactions).
	local function showFeed()
		feed.Visible = not (Root:GetAttribute("TutorialOpen") or Root:GetAttribute("StandingsOpen") or Root:GetAttribute("FeedAway"))
	end
	for _, name in { "TutorialOpen", "StandingsOpen", "FeedAway" } do Root:GetAttributeChangedSignal(name):Connect(showFeed) end
	showFeed()
	-- The scoreboard (Scoreboard, layer 8) is up: the match strip lies on top of it, the kill feed and the rest step away.
	Root:GetAttributeChangedSignal("StandingsOpen"):Connect(function()
		local open = Root:GetAttribute("StandingsOpen") == true
		matchInfo.DisplayOrder = open and 9 or 0
		if standingsSince and not open then require(script.Parent.Report).view("standings", os.clock() - standingsSince) end
		standingsSince = open and (standingsSince or os.clock()) or nil
	end)
	Input.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.R then action("fresh") end -- (Space, Enter and A fly from the desk: DeskHangar)
	end)
	-- Crayon bars (Alan, 2026-10-13: hangar crayon cells on notebook strips). Each bar is a paper strip with ten cells;
	-- the last cell fills part-way. Bottom-left: Health, Lift, Boost. Bottom-right: one row per trigger with a pip
	-- per weapon (fills while reloading, or while the eraser locks) or, for guns that overheat, ten heat cells.
	-- Panels are laid out for 1080p and scaled to the screen height.
	local HangarArt = UIArt.hangar
	local function corner(name, anchor, width)
		return panel(name, anchor, UDim2.new(anchor.X, anchor.X == 0 and 20 or -20, 1, -16), UDim2.fromOffset(width, 230))
	end
	-- Ten cells holding `value` out of `max`.
	local function tenths(value, max)
		local fills = {}
		for k = 1, 10 do fills[k] = max > 0 and value / max * 10 - (k - 1) or 0 end
		return fills
	end
	-- Words and cells keep about 30 pixels clear of the strip's torn ends (Alan: no text on the edge of the paper).
	-- Trigger rows (`key` = "L" or "R") show which mouse button in a crayon box before the weapon's name.
	-- d: the row's measures (PC unless given): strip height, cell size and step, the words' box height and value width.
	-- pic: the picture that says which bar it is (fan, heart, bolt: Guide), left of its name.
	local PC = { pic = 56, strip = 70, cellW = 31, cellH = 32, step = 33, wordsH = 60, valueW = 82, valueAt = 128 }
	local function bar(panel, name, y, cellsAt, width, key, d)
		d = d or PC
		local row = { strip = PaperUI.image(panel, name .. "Strip", UIArt.hud.notebook, 0, y, width, d.strip) }
		PaperUI.keepShape(row.strip, UIArt.hud.notebook)
		local nameAt = key and 92 or 42
		if key then
			local box = PaperUI.image(panel, name .. "Key", UIArt.hud.keyBox, 36, y + 11, 48, 48)
			box.ImageColor3 = PaperUI.INK
			PaperUI.mouse(box, key, 36)
		end
		nameAt = d.nameAt or nameAt
		local picture = ({ Health = "heart", Lift = "fan", Boost = "bolt" })[name]
		if picture then
			if not d.nameAt then nameAt = 100 end
			Guide.picture(panel, picture, nameAt - d.pic - 6, y + (d.strip - d.pic) / 2, d.pic).Name = name .. "Picture"
		end
		row.name = PaperUI.words(panel, name .. "Name", key and "" or name:upper(), nameAt, y + (d.strip - d.wordsH) / 2, cellsAt - nameAt - 10, d.wordsH, 38)
		row.name.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize, cap.Parent = 38, row.name
		row.value = PaperUI.words(panel, name .. "Value", "", width - d.valueAt, y + (d.strip - d.wordsH) / 2 + 3, d.valueW, d.wordsH - 4, 36)
		row.value.TextXAlignment, row.value.TextScaled = Enum.TextXAlignment.Right, true
		local valueCap = Instance.new("UITextSizeConstraint")
		valueCap.MaxTextSize, valueCap.Parent = 36, row.value
		row.cells = {}
		local cellY = y + (d.strip - d.cellH) / 2
		for k = 1, 10 do
			local x = cellsAt + (k - 1) * d.step
			local empty = PaperUI.image(panel, name .. "Cell" .. k, HangarArt.bar.empty, x, cellY, d.cellW, d.cellH)
			local clip = Instance.new("Frame")
			clip.Name, clip.BackgroundTransparency, clip.ClipsDescendants = "Fill", 1, true
			clip.Position, clip.Size, clip.Parent = UDim2.fromOffset(x, cellY), UDim2.fromOffset(d.cellW, d.cellH), panel
			local fill = Instance.new("ImageLabel")
			fill.Name, fill.BackgroundTransparency, fill.Size, fill.Parent = "Crayon", 1, UDim2.fromOffset(d.cellW, d.cellH), clip
			row.cells[k] = { empty = empty, clip = clip, fill = fill }
		end
		-- fills[k] = how full cell k is (0..1); missing cells are hidden. Cells from `worn` on are faded out.
		-- (ten looks a second at some fifty cells: only what changed is written)
		function row.show(fills, color, worn)
			for k, cell in row.cells do
				local on = row.on ~= false and fills[k] ~= nil
				if cell.on ~= on then cell.on, cell.empty.Visible, cell.clip.Visible = on, on, on end
				if cell.color ~= color then cell.color, cell.fill.Image = color, HangarArt.bar[color] end
				local share = math.clamp(fills[k] or 0, 0, 1)
				if cell.share ~= share then cell.share, cell.clip.Size = share, UDim2.fromOffset(d.cellW * share, d.cellH) end
				local faded = worn ~= nil and k > worn
				if cell.faded ~= faded then cell.faded, cell.empty.ImageTransparency = faded, faded and 0.75 or 0 end
			end
		end
		function row.visible(on)
			if row.on == on then return end
			row.on = on
			for _, cell in row.cells do cell.on = nil end -- (the line below shows them all: `show` puts them right)
			for _, item in panel:GetChildren() do if item.Name:sub(1, #name) == name then item.Visible = on end end
		end
		return row
	end
	local left = corner("Bars", Vector2.new(0, 1), 688)
	local pcRows = { health = bar(left, "Health", 160, 236, 688), lift = bar(left, "Lift", 85, 236, 688), boost = bar(left, "Boost", 10, 236, 688) }
	-- The key that boosts, on a slip of its own at the bar's end (Alan 2026-12-26: "It needs to say shift"); it follows Settings > Controls.
	do
		local Options = require(script.Parent.Options)
		local slip = PaperUI.keepShape(PaperUI.image(left, "BoostKeySlip", UIArt.hud.slip, 680, 14, 150, 62, 1.5), UIArt.hud.slip)
		local words = PaperUI.words(slip, "Words", "", 26, 8, 104, 46, 34)
		words.TextXAlignment, words.TextScaled = Enum.TextXAlignment.Center, true
		Instance.new("UITextSizeConstraint", words).MaxTextSize = 34
		local function show() words.Text = Options.keyName("boost") end
		Root:GetAttributeChangedSignal("Key_boost"):Connect(show)
		show()
	end
	-- Touch screens (Alan 2026-12-20, live 2340: up top they covered the view, worst with Boost): under the plane in the
	-- bottom middle, slimmer and shorter strips, the words kept at their size (already a phone's smallest).
	local PHONE = { pic = 44, strip = 52, cellW = 24, cellH = 26, step = 26, wordsH = 44, valueW = 74, valueAt = 108, nameAt = 80 }
	local barsTouch = panel("BarsTouch", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -6), UDim2.fromOffset(586, 164))
	local touchRows = { health = bar(barsTouch, "Health", 112, 212, 586, nil, PHONE), lift = bar(barsTouch, "Lift", 56, 212, 586, nil, PHONE), boost = bar(barsTouch, "Boost", 0, 212, 586, nil, PHONE) }
	-- Gold Rush: your next plane, over those bars; on a phone under the Menu button, at the left.
	local nextTouch = panel("NextPlane", Vector2.new(0, 0), UDim2.new(0, 14, 0.2, 0), UDim2.fromOffset(520, 164))
	do
		local over = Instance.new("Frame")
		over.Name, over.BackgroundTransparency, over.Position, over.Size, over.Parent = "NextPlane", 1, UDim2.fromOffset(0, -178), UDim2.fromOffset(520, 164), left
		require(script.Parent.NextPlane).start(over, nextTouch)
	end
	-- Under the middle of the view while the brake (Space) or a phone's speed matching is slowing the plane: the game's
	-- crayon words, no paper (Alan 2026-11-11: white words didn't match; a notebook strip behind them, he didn't like).
	local slowTag = PaperUI.loud(PaperUI.words(panel("Slow", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.66), UDim2.fromOffset(520, 66)), "SlowTag", "", 0, 0, 520, 66, 36))
	slowTag.TextXAlignment = Enum.TextXAlignment.Center
	local right = corner("Weapons", Vector2.new(1, 1), 700)
	local triggerRows = { bar(right, "Left", 85, 308, 700, "L"), bar(right, "Right", 160, 308, 700, "R") }

	local sight = RaycastParams.new()
	sight.FilterType = Enum.RaycastFilterType.Include
	local Rooms = require(Root.Shared.Rooms)
	sight.FilterDescendantsInstances = Rooms.solid()
	-- Where a shot of `weapon` fired now meets `root`, following its current turn (`m`: its tracked motion).
	-- Practice targets fly a set path (TrainingCourse.pathOf), so their lead is exact, read on the synced server
	-- clock (the server judges at the moment you aimed). Guessing from the turn misses them: over a pencil's 1.3 s
	-- flight the Range's swoops beat it every time (measured 2026-10-20).
	local function leadOf(root, m, weapon, body)
		local path, now = Course.pathOf(root.Parent), workspace:GetServerTimeNow()
		return CombatRules.lead(weapon, body.Position, function(t)
			return path and Course.pathAt(path, now + t).Position or root.Position + m.velocity * t + m.acceleration * (0.5 * t * t)
		end)
	end
	local glint = require(script.Parent.ClipGlint).start()
	local SIGHT_EVERY = 0.05
	local sightline = setmetatable({}, { __mode = "k" }) -- plane's Root -> { clear: can the camera see it, again: when to look again }
	-- Where `weapon`'s mark goes on `root`, or nil where it doesn't show: past the furthest its arc can hit (CombatRules.lead). A
	-- mark that shows stays to the very end; a new one needs 10 studs to spare, so it never flickers at the edge.
	local markOn = {} -- group -> the Root its mark is on
	local function markFor(group, weapon, root, m, body)
		local lead, gets = leadOf(root, m, weapon, body)
		return gets and (markOn[group] == root or CombatRules.marked(weapon, (lead - body.Position).Magnitude + 10)) and lead or nil
	end
	local foes, inAir, behind = {}, {}, {} -- this frame's: the enemies flying (their entry in `motion`), those a gun may pick, those off the screen
	local function nearer(a, b) return a.rank < b.rank end
	local aimMemory = {} -- which plane the marker is on and the phone aim guide is hooked onto (AimHelp.pick)
	-- Reticles move every frame, after the camera.
	RunService:BindToRenderStep("FlightReticles", Enum.RenderPriority.Camera.Value + 3, function()
		local plane = getPlane()
		local body = plane and plane.Parent and plane:FindFirstChild("Root")
		local flying = body and gui.Enabled and plane:GetAttribute("State") == "FLYING"
		local camera = workspace.CurrentCamera
		local function place(frame, world)
			local point, visible = camera:WorldToViewportPoint(world)
			frame.Position, frame.Visible = UDim2.fromOffset(point.X, point.Y), visible
		end
		if flying and FlightState.aim then place(aimCircle, camera.CFrame.Position + FlightState.aim * 1000) else aimCircle.Visible = false end
		-- Only planes the pilot can actually see get markers: nothing shows through books or buildings.
		-- (looked at again every SIGHT_EVERY seconds a plane, not all in the same frame)
		local looked = os.clock()
		local function seen(root)
			local line = sightline[root]
			if not line or looked >= line.again then
				local from = camera.CFrame.Position
				local hit = Rooms.raycast(from, root.Position - from, sight)
				line = { again = looked + SIGHT_EVERY * (0.8 + 0.4 * math.random()), clear = not ChalkCloud.blocks(from, root.Position)
					and (not hit or (hit.Instance.Transparency > 0.5 and not hit.Instance:GetAttribute("Solid"))) }
				sightline[root] = line
			end
			return line.clear
		end
		glint(plane, body, flying and not Root:GetAttribute("TutorialOpen"), enemy, seen, camera)
		-- The enemies the marker may go to (AimHelp.pick chooses). Track each plane's turning so the lead curves with it.
		local now = os.clock()
		local guns, armed = flying and gunWeapons(plane) or {}, false
		armed = next(guns) ~= nil
		table.clear(foes); table.clear(inAir); table.clear(behind)
		local screen = camera.ViewportSize
		local look = FlightState.aim or (body and body.CFrame.LookVector)
		-- The Range's card targets (CombatService:addCard) are picked like planes but get no diamond or arrow
		-- (Alan 2026-10-21: the whole stage is in view).
		local candidates = planes:GetChildren()
		local cards = workspace:FindFirstChild("RangeCards")
		for _, card in cards and cards:GetChildren() or {} do
			if card:GetAttribute("DrillOf") == Players.LocalPlayer.UserId then table.insert(candidates, card) end
		end
		for _, other in ipairs(candidates) do
			local root = other:FindFirstChild("Root")
			if root and other ~= plane then
				local m = motion[root]
				local velocity = Glide.velocity(root)
				if not m then m = { velocity = velocity, acceleration = Vector3.zero, at = now, root = root, aim = {} }; motion[root] = m end
				local dt = now - m.at
				if dt > 0 then
					local raw = (velocity - m.velocity) / dt
					if raw.Magnitude > 400 then raw = raw.Unit * 400 end
					m.acceleration = m.acceleration:Lerp(raw, 1 - math.exp(-6 * dt))
					m.velocity, m.at = velocity, now
				end
				-- What the marker, the diamonds and the arrows all ask, once a plane.
				if not flying or other:GetAttribute("State") ~= "FLYING" or not enemy(plane, other) then continue end
				local at = root.Position
				local point, onScreen = camera:WorldToViewportPoint(at)
				m.point, m.ahead, m.model = point, onScreen, other
				if other.Parent == planes then table.insert(foes, m) end
				if armed and (root == aimMemory.hook or seen(root)) then
					local away = at - body.Position
					-- Only a plane a gun can reach is picked, by the lead of the first gun that does.
					local way, reach = away.Unit, 0
					for group = 1, 2 do
						local lead = guns[group] and markFor(group, guns[group], root, m, body)
						if lead then way, reach = (lead - body.Position).Unit, math.huge; break end
					end
					local aim, straight, nose = m.aim, away.Unit, body.CFrame.LookVector
					aim.angle, aim.body = math.acos(math.clamp(look:Dot(way), -1, 1)), math.acos(math.clamp(look:Dot(straight), -1, 1))
					aim.nose = math.acos(math.clamp(math.max(nose:Dot(way), nose:Dot(straight)), -1, 1))
					aim.range, aim.reach, aim.seen, aim.onScreen = away.Magnitude, reach, seen(root), onScreen
					inAir[root] = aim
				end
			end
		end
		for root in pairs(motion) do if not root.Parent then motion[root] = nil end end
		local target = AimHelp.pick(AimHelp.eased(Gameplay.combat, Players.LocalPlayer:GetAttribute("EasyAim") or 0), aimMemory, FlightState, now, inAir)
		FlightState.target = target
		local shown = 0
		local hit = FlightState.hitBy
		local shooter = hit and now - hit.at < SHOT_FOR and hit.id or nil
		for _, m in foes do
			if m.ahead and seen(m.root) then
				shown += 1
				if body and (m.root.Position - body.Position).Magnitude < PLAIN then FlightState.plainAt = now end
				local marker = markerFor(shown)
				marker.Position, marker.Visible = UDim2.fromOffset(m.point.X, m.point.Y - 14), true
				local mark = markOf(m.model)
				marker.BackgroundColor3 = m.model.Name == shooter and Color3.fromRGB(255, 50, 40) or mark and mark.color or Color3.fromRGB(255, 120, 80)
				marker.Size = m.model.Name == shooter and UDim2.fromOffset(15, 15) or UDim2.fromOffset(9, 9)
			end
		end
		if shown > 0 or not flying then seenAt, nearestFoe = now, nil end
		if not flying then FlightState.plainAt = now end
		for index = shown + 1, #markers do markers[index].Visible = false end
		-- Off-screen arrows, red: whoever is locking on to you, and whoever is shooting you.
		local shotFrom, near, nearGap = nil, nil, math.huge
		for _, m in foes do
			local point = m.point
			if not (m.ahead and point.X >= 0 and point.X <= screen.X and point.Y >= 0 and point.Y <= screen.Y) then
				local locker = m.model:GetAttribute("LockTarget") == plane.Name
				if m.model.Name == shooter then shotFrom = m.root
				elseif locker then
					m.rank = (m.root.Position - body.Position).Magnitude
					table.insert(behind, m)
				end
			end
			local gap = (m.root.Position - body.Position).Magnitude * (m.root == nearestFoe and 0.8 or 1) -- (it stays on one plane until another is clearly nearer)
			if gap < nearGap then near, nearGap = m.root, gap end
		end
		table.sort(behind, nearer)
		-- Puts an edge arrow on the screen's rim pointing at `world`.
		local function pointAt(arrow, world, color)
			-- Direction on screen (x right, y down); straight behind points down.
			local relative = camera.CFrame:PointToObjectSpace(world)
			local direction = Vector2.new(relative.X, -relative.Y)
			direction = direction.Magnitude > 0.01 and direction.Unit or Vector2.new(0, 1)
			-- Ride a box inset from the edges, kept above the bottom bars.
			local size, scale = camera.ViewportSize, ScreenFit.scale(ScreenFit.NOTE)
			-- Below the top strips.
			local roof = 190 * scale
			local function edge(down)
				local halfX, up = size.X / 2 - 70 * scale, size.Y / 2 - roof
				return size / 2 + direction * math.min(halfX / math.max(math.abs(direction.X), 1e-3), (direction.Y < 0 and up or down) / math.max(math.abs(direction.Y), 1e-3))
			end
			-- Bottom edge between the bar panels; if that lands on a panel, stop above it.
			local at = edge(size.Y / 2 - 100 * scale)
			if at.Y > size.Y - 250 * scale and (at.X < 640 * scale or at.X > size.X - 740 * scale) then at = edge(size.Y / 2 - 280 * scale) end
			if barsTouch.Visible then -- (a touch screen: the bars are in the bottom middle; stop above them)
				local top = barsTouch.AbsolutePosition - gui.AbsolutePosition
				if at.Y > top.Y - 40 * scale and at.X > top.X - 40 * scale and at.X < top.X + barsTouch.AbsoluteSize.X + 40 * scale then at = edge(top.Y - 40 * scale - size.Y / 2) end
			end
			arrow.Position, arrow.Rotation = UDim2.fromOffset(at.X, at.Y), math.deg(math.atan2(direction.Y, direction.X))
			arrow.UIScale.Scale = scale * 1.7
			arrow.ImageColor3 = color
		end
		for index = 1, math.max(#arrows, math.min(#behind, 4)) do
			local entry = index <= 4 and behind[index]
			local arrow = entry and arrowFor(index) or arrows[index]
			arrow.Visible = entry ~= nil and entry ~= false
			if arrow.Visible then
				pointAt(arrow, entry.root.Position, Color3.fromRGB(255, 50, 40))
			end
		end
		shooterArrow.Visible = shotFrom ~= nil
		if shotFrom then
			pointAt(shooterArrow, shotFrom.Position, Color3.fromRGB(255, 50, 40))
			shooterArrow.UIScale.Scale *= 1.6
		end
		nearestFoe = near
		local bold = FlightState.firstFight == true
		-- (not in a duel: it told you where the only other plane was all the time, Alan 2027-01-01; whoever shoots you still gets the red one)
		quietArrow.Visible = flying and near ~= nil and not Root:GetAttribute("Duel") and (bold and now - (FlightState.plainAt or 0) > FIRST_FOR or now - seenAt > ALONE_FOR) and not FlightState.tipArrow and not shotFrom and #behind == 0 and not ductSince and not FlightState.aimPoint
		if quietArrow.Visible then
			pointAt(quietArrow, near.Position, Color3.fromRGB(255, 150, 90))
			quietArrow.UIScale.Scale *= bold and 1.4 or 0.8
			quietArrow.ImageTransparency = bold and 0 or 0.4
			local m = motion[near]
			if bold and m.ahead then -- (far off or behind a wall, but in the view: the arrow stands over it)
				quietArrow.Position, quietArrow.Rotation = UDim2.fromOffset(m.point.X, m.point.Y - 60 * quietArrow.UIScale.Scale), 90
			end
		end
		local mate = flying and require(script.Parent.DuelSight).partner()
		mateArrow.Visible = mate ~= nil and mate ~= false
		if mateArrow.Visible then
			pointAt(mateArrow, mate.Root.Position, Color3.fromRGB(80, 225, 90))
			local point, ahead = camera:WorldToViewportPoint(mate.Root.Position)
			if ahead and point.X >= 0 and point.X <= screen.X and point.Y >= 0 and point.Y <= screen.Y then -- (in the view: it stands over the plane)
				mateArrow.Position, mateArrow.Rotation = UDim2.fromOffset(point.X, point.Y - 46 * mateArrow.UIScale.Scale), 90
			end
		end
		-- Airspace Control: a yellow arrow to the zone while it is off screen (to the next spot once it is about to move).
		local zoneState = Zone.state
		local goal = zoneState.zone and (zoneState.moveIn <= Gameplay.rounds.control_warning_seconds and zoneState.nextZone or zoneState.zone)
		local goalAt = goal and Vector3.new(table.unpack(goal.center))
		local goalSeen = false
		if goalAt then _, goalSeen = camera:WorldToViewportPoint(goalAt) end
		-- When the zone moves, a bigger green arrow flashes toward the new spot for a moment, on screen or not, so the
		-- player can turn toward it (Alan 2026-10-14).
		if zoneState.zone ~= lastZone then
			if lastZone and zoneState.zone then zoneMovedUntil = os.clock() + 2.5 end
			lastZone = zoneState.zone
		end
		zoneMoveArrow.Visible = flying and goalAt ~= nil and os.clock() < zoneMovedUntil
		if zoneMoveArrow.Visible then
			pointAt(zoneMoveArrow, goalAt, Color3.fromRGB(60, 220, 90))
			zoneMoveArrow.UIScale.Scale *= 1.4
		end
		zoneArrow.Visible = flying and goalAt ~= nil and not goalSeen and not zoneMoveArrow.Visible
		if zoneArrow.Visible then pointAt(zoneArrow, goalAt, Color3.fromRGB(255, 205, 40)) end
		-- Lost in the ceiling ducts for LOST_FOR seconds: a green arrow to the next turn on the way to the nearest vent (DuctRules.wayOut).
		local outAt = flying and DuctRules.wayOut(body.Position, body.CFrame.LookVector) or nil
		ductSince = outAt and (ductSince or now) or nil
		outArrow.Visible = outAt ~= nil and now - ductSince > LOST_FOR
		if outArrow.Visible then
			pointAt(outArrow, outAt, Color3.fromRGB(60, 220, 90))
			local point, ahead = camera:WorldToViewportPoint(outAt)
			if ahead and point.X > 0 and point.X < screen.X and point.Y > 0 and point.Y < screen.Y then outArrow.Position, outArrow.Rotation = UDim2.fromOffset(point.X, point.Y - 34 * outArrow.UIScale.Scale), 90 end
			outArrow.UIScale.Scale *= 1.3
			outWords.Position = outArrow.Position + UDim2.fromOffset(0, (outArrow.Rotation == 90 and -34 or 34) * outArrow.UIScale.Scale)
		end
		outWords.Visible = outArrow.Visible
		local noseRange = 300
		if target then
			-- Where the target will be when a shot fired now reaches it, following its current turn.
			local m = motion[target]
			-- Shared with the gun assist, which leads each weapon by its own speed, drag and drop.
			-- nil past that weapon's reach: it has no mark there, so nothing pulls its shots onto one.
			FlightState.leadFor = function(weapon)
				local lead, gets = leadOf(target, m, weapon, body)
				return gets and lead or nil
			end
			local path = Course.pathOf(target.Parent)
			place(bracket, path and Course.pathAt(path, workspace:GetServerTimeNow()).Position or target.Position)
			-- The nose dot sits at the left-click lead's range, so dot-on-marker means the guns really point there.
			local anyHit, anyHelped, b = false, false, bracket.Position
			FlightState.lands[1], FlightState.lands[2] = false, false -- each weapon's mark is red or yellow (its shots land): phone auto-fire (CombatController)
			FlightState.leadPoint = nil -- the first mark that shows
			FlightState.leadPoint2 = nil -- the secondary's diamond, when both weapons' marks show (the phone aim guide)
			for group, pipper in ipairs(pippers) do
				local weapon, line = guns[group], leadLines[group]
				local lead = weapon and markFor(group, weapon, target, m, body)
				markOn[group] = lead and target or nil
				if lead then
					place(pipper, lead)
					if FlightState.leadPoint then FlightState.leadPoint2 = lead
					else noseRange, FlightState.leadPoint = (lead - body.Position).Magnitude, lead end
					-- Red = the shots land if fired now without any aim help (Alan 2026-10-19: red only if you'd hit without the
					-- assist): the nose line passes within 2 studs of the ring's point, where the guns meet.
					local offset = lead - body.Position
					local look = body.CFrame.LookVector
					local lands = (body.Position + look * offset.Magnitude - lead).Magnitude <= 2
					local angle = math.deg(math.acos(math.clamp(look:Dot(offset.Unit), -1, 1)))
					local helped = not lands and Touch.active() and AimHelp.bend(Gameplay.combat, angle, offset.Magnitude, true, weapon) >= 1
					local onTarget = pipper.Visible and lands
					helped = pipper.Visible and helped
					anyHit, anyHelped = anyHit or onTarget, anyHelped or helped
					FlightState.lands[group] = onTarget or helped
					pipper.BackgroundTransparency = onTarget and 0.35 or helped and 0.65 or 1
					local a = pipper.Position
					local dx, dy = a.X.Offset - b.X.Offset, a.Y.Offset - b.Y.Offset
					line.Position = UDim2.fromOffset((a.X.Offset + b.X.Offset) / 2, (a.Y.Offset + b.Y.Offset) / 2)
					line.Size, line.Rotation = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), 2), math.deg(math.atan2(dy, dx))
					line.Visible = pipper.Visible and bracket.Visible
				else
					pipper.Visible, line.Visible = false, false
				end
			end
			local on = anyHit or anyHelped
			noseDot.BackgroundColor3, noseDot.Size = anyHit and NOSE_ON or anyHelped and NOSE_HELPED or NOSE, UDim2.fromOffset((on and 11 or 10) * crosshairScale, (on and 11 or 10) * crosshairScale)
		else
			FlightState.leadFor, FlightState.leadPoint, FlightState.leadPoint2, FlightState.lands[1], FlightState.lands[2] = nil, nil, nil, false, false
			table.clear(markOn)
			noseDot.BackgroundColor3, noseDot.Size = NOSE, UDim2.fromOffset(10 * crosshairScale, 10 * crosshairScale)
			bracket.Visible = false
			for group, pipper in ipairs(pippers) do pipper.Visible, leadLines[group].Visible = false, false end
		end
		-- The Range: the plane points at the spot under the aim circle (FlightController), so the dot goes at that spot's
		-- range and sits on the circle once the plane has turned (Alan 2026-10-19: they didn't line up and it drifted).
		if FlightState.aimPoint and body then noseRange = (FlightState.aimPoint - body.Position).Magnitude end
		if flying then place(noseDot, body.Position + body.CFrame.LookVector * noseRange) else noseDot.Visible = false end
		local carriesEraser = flying and string.find(plane:GetAttribute("Mounts") or "", "eraser") ~= nil
		if carriesEraser then
			-- Circle radius on screen for the lock cone around the nose.
			local Combat = Gameplay.combat
			local radius = math.tan(math.rad(Combat.eraser_lock_cone_deg)) / math.tan(math.rad(camera.FieldOfView / 2)) * camera.ViewportSize.Y / 2
			place(seeker, body.Position + body.CFrame.LookVector * 300)
			seeker.Size = UDim2.fromOffset(radius * 2, radius * 2)
		else
			seeker.Visible = false
		end
		local lockId = plane and plane:GetAttribute("LockTarget") or ""
		local locked = carriesEraser and (planes:FindFirstChild(lockId) or workspace:FindFirstChild("RangeCards") and workspace.RangeCards:FindFirstChild(lockId))
		local progress = plane and plane:GetAttribute("LockProgress") or 0
		if locked and locked:FindFirstChild("Root") and progress > 0 then
			local path = Course.pathOf(locked) -- a Range card: where it's drawn
			place(lockBox, path and Course.pathAt(path, workspace:GetServerTimeNow()).Position or locked.Root.Position)
			local size = 70 - 30 * progress
			lockBox.Size = UDim2.fromOffset(size, size)
			tint(lockBox, progress >= 1 and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(255, 220, 90))
			lockBox.UIStroke.Thickness = progress >= 1 and 3 or 2
		else
			lockBox.Visible = false
		end
	end)
	-- Health, Lift and Boost change on the frame their number does (Alan 2026-12-26: these "have to be instant"), each redrawing only
	-- itself; the ten looks a second below also call them (a new plane, a finger where there was a mouse).
	local function rowsNow() return Touch.active() and touchRows or pcRows end
	local draw = {}
	function draw.health(plane)
		local rows, health = rowsNow(), plane:GetAttribute("Health") or 0
		local cap, full = plane:GetAttribute("MaxHealth") or 120, plane:GetAttribute("OriginalHealth") or 120
		-- Worn maximum: repairs can't reach the faded cells.
		rows.health.show(tenths(health, full), "red", cap < full and cap / full * 10 or nil)
		rows.health.value.Text = tostring(math.max(0, math.ceil(health)))
	end
	function draw.lift(plane)
		local rows, lift = rowsNow(), plane:GetAttribute("Lift") or 0
		rows.lift.show(tenths(lift, plane:GetAttribute("LiftMax") or 90), "orange")
		rows.lift.value.Text = string.format("%ds", math.ceil(lift))
		rows.lift.name.TextColor3 = lift <= 0 and Color3.fromRGB(200, 40, 20) or PaperUI.INK -- out of Lift
	end
	function draw.boost(plane)
		local rows, most = rowsNow(), plane:GetAttribute("BoostMax") or 0
		rows.boost.visible(most > 0)
		rows.boost.show(tenths(plane:GetAttribute("Boost") or 0, most), "blue")
		rows.boost.value.Text = string.format("%.1fs", plane:GetAttribute("Boost") or 0)
	end
	local listening, ears = nil, {}
	local function listen(plane)
		if plane == listening then return end
		for _, ear in ears do ear:Disconnect() end
		listening = plane
		table.clear(ears)
		for attribute, bar in { Health = "health", MaxHealth = "health", Lift = "lift", Boost = "boost" } do
			table.insert(ears, plane:GetAttributeChangedSignal(attribute):Connect(function() if gui.Enabled then draw[bar](plane) end end))
		end
	end
	local TINT = { from = 150, full = 450, most = 0.5 } -- studs from the camera: none before `from`, `most` of the colour from `full` on
	local outlines = {} -- plane -> its outline
	-- What the outline goes round: the paper with its skin, in a group of its own. Roblox draws all it goes round a second time, and the guns
	-- and booster were nine tenths of that (2026-12-26: 13,000 to 20,000 triangles a plane, the paper 1,300 to 1,900). The big skins that
	-- stand in for the whole plane keep it round everything: their own pieces stay where their motion looks for them.
	local gear = {} -- piece name -> is it a gun's or a booster's
	local function paperOf(plane)
		local look = plane:FindFirstChild("Appearance")
		if not look then return plane end
		local group = look:FindFirstChild(Aircraft.GROUP)
		if SkinFit.has(plane:GetAttribute("Skin")) then
			if group then
				for _, part in group:GetChildren() do part.Parent = look end
				group:Destroy()
			end
			return plane
		end
		if not group then
			group = Instance.new("Model")
			group.Name, group.Parent = Aircraft.GROUP, look
		end
		for _, part in look:GetChildren() do
			local name = part.Name
			if gear[name] == nil then gear[name] = string.match(name, "^Mount") ~= nil or string.match(name, "^Booster") ~= nil end
			if not gear[name] and part:IsA("BasePart") then part.Parent = group end
		end
		return group
	end
	local update, noteAt = 0, 0
	Root:GetAttributeChangedSignal("Cutscene"):Connect(function() update = 1 end) -- (the launch throw: the desk menu goes on the same frame)
	RunService.RenderStepped:Connect(function(dt)
		update += dt
		if update < 0.1 then return end
		update = 0
		local plane = getPlane()
		local shown=plane~=nil and plane.Parent~=nil and not Root:GetAttribute("OverlayOpen") and not Root:GetAttribute("PhotoMode") and not Root:GetAttribute("Cutscene") and not Root:GetAttribute("MenuView")
		-- In the hangar the hangar menu shows Lift, health, score and buttons, so the flight HUD steps aside.
		local inHangar=shown and plane:GetAttribute("State")=="DESK" and not Root:GetAttribute("InBox")
		desk.update(plane,inHangar)
		-- The fold cam: only the match strip and the kill feed stay over the shot (Alan 2026-12-04: no Lift, Health,
		-- weapons or news note; its box says what happens next).
		-- After a crash too, once Launch and Hangar are up (QuickLaunch): on a phone they stand where the bars are.
		local foldCam,quick=Players.LocalPlayer.PlayerGui:FindFirstChild("FoldCam"),Players.LocalPlayer.PlayerGui:FindFirstChild("QuickLaunch")
		local watching=foldCam~=nil and foldCam.Enabled or quick~=nil and quick.Enabled and not inHangar or Root:GetAttribute("DuelWatch")==true or Root:GetAttribute("InBox")==true
		gui.Enabled=shown and not inHangar and not Root:GetAttribute("HangarBreak") and not Root:GetAttribute("WinnersMoment") and not watching and not Root:GetAttribute("StandingsOpen") -- (the report card's row sits where the weapon slip is)
		matchInfo.Enabled=shown and not Root:GetAttribute("FirstDesk") -- (a first visit's desk: only the plane and its note)
		-- The match strip stays in the middle (Alan 2026-12-04); where that would run into the Menu strip (phones) it
		-- shrinks to clear it, never moving off the middle, so it never meets the kill feed either.
		-- The kill feed starts level with the match strip, four slips, on a phone too (Alan 2026-10-29); at the desk too.
		local touch, phone = Touch.active(), ScreenFit.kind() == "phone"
		local menu = Players.LocalPlayer.PlayerGui:FindFirstChild("GameMenu")
		local menuButton = menu and menu:FindFirstChild("OpenMenu")
		local menuRight = menuButton and menuButton.Visible and not Root:GetAttribute("StandingsOpen") and menuButton.AbsolutePosition.X + menuButton.AbsoluteSize.X or 0
		local middle, normal = workspace.CurrentCamera.ViewportSize.X / 2, ScreenFit.scale(ScreenFit.HUD)
		-- With the voice button on, Roblox's own buttons push Menu nearly to the middle and the strip was unreadable (2026-12-26): it, with the
		-- ladder at its left end, then takes the room between Menu and the kill feed, a little off the middle.
		local ladder = round:FindFirstChild("Ladder")
		local wide = round.Size.X.Offset
		local toLeft = wide / 2 + (ladder and ladder.Visible and 72 or 0)
		local least = phone and math.clamp((feed.AbsolutePosition.X - menuRight - ScreenFit.GAP * 2) / (toLeft + wide / 2), 0.2, 0.34) or 0.2
		top.UIScale.Scale = math.clamp((middle - menuRight - ScreenFit.GAP * 2) / toLeft, least, phone and (Root:GetAttribute("StandingsOpen") and math.min(0.6, ScreenFit.scale(0) * 1.65) or math.max(normal, 0.6)) or normal) -- (on the open scoreboard it stays above its column heads: the board shrinks on a small phone)
		-- (not beside the report card, where only "Tap for standings" shows, lower than Menu)
		top.Position = UDim2.fromOffset(middle + (Root:GetAttribute("CardUp") and 0 or 1) * math.max(0, menuRight + ScreenFit.GAP - (middle - math.max(toLeft, 186) * top.UIScale.Scale)), 8) -- (186: half of "Tap for standings")
		feed.Position = phone and UDim2.new(1, -8, 0, 8) or UDim2.new(1, -16, 0, 10)
		-- (what a flight earned stands right under the feed's second slip: the older two step away meanwhile)
		local payout = Players.LocalPlayer.PlayerGui:FindFirstChild("GoingDown")
		local two = payout ~= nil and payout.Enabled
		feed.ClipsDescendants, feed.Size = two, UDim2.fromOffset(530, two and 112 or 240)
		-- A small computer screen: the slips take the room up to the match strip (Airspace's is the widest), or a long
		-- line's words are 10 pixels (1366 x 768, 2026-12-19).
		feed.UIScale.Scale = phone and normal or math.max(normal, math.min(0.82, ScreenFit.view().X * (capture.Visible and 0.29 or 0.32) / feed.Size.X.Offset))
		-- (and between matches, to mute somebody: from the report card on; a team round's two cards leave no room)
		tapPaper.Visible = touch and (round.Visible and (playing or Root:GetAttribute("HangarBreak")) or Root:GetAttribute("CardUp") == true and not Root:GetAttribute("Cutscene") and (plane:GetAttribute("Team") or "") == "") and not watching and not Root:GetAttribute("StandingsOpen")
		for _, piece in { capture, status, threat, lockInfo } do
			local x, y, fit = ScreenFit.place(piece)
			piece.Position, piece.Fit.Scale = UDim2.new(0.5, x, 0, y), fit
		end
		-- At the desk only the match strip shows up top: the desk's own note carries the news.
		if inHangar or watching then status.Visible, threat.Visible, lockInfo.Visible = false, false, false end
		if Root:GetAttribute("StandingsOpen") then status.Visible, threat.Visible, lockInfo.Visible, capture.Visible = false, false, false, false end -- (they lay on its title)
		if not gui.Enabled then return end
		-- Outline other planes so they read at range: orange for enemies (or their mark's colour), blue for teammates.
		for _, other in ipairs(planes:GetChildren()) do
			if other ~= plane then
				local outline = outlines[other]
				if not outline then
					outline = Instance.new("Highlight")
					outlines[other] = outline
					other.Destroying:Once(function() outlines[other] = nil; outline:Destroy() end)
				end
				outline.OutlineTransparency = 0.15
				local mark = markOf(other)
				-- A duel (DuelSight): your partner always shows through the walls, the others for a moment when the planes glow.
				local mate, duel = not enemy(plane, other), Duel.view
				local through = duel ~= nil and duel.phase == "FIGHT" and (mate and duel.size > 1 or not mate and duel.pulse == true)
				local shows = through or other:GetAttribute("Outlined") == true -- (through the walls: a duel's, or the day's mode marks it)
				local depth = shows and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
				if outline.DepthMode ~= depth then outline.DepthMode = depth end
				outline.OutlineColor = through and not mate and Color3.fromRGB(255, 214, 60) or mate and Color3.fromRGB(110, 190, 255) or mark and mark.color or Color3.fromRGB(255, 120, 80)
				-- The red is close to the enemies' orange, so it also beats slowly.
				if mark and mark.pulse then outline.OutlineTransparency = 0.25 + 0.25 * math.sin(os.clock() * 6) end
				local root = other:FindFirstChild("Root")
				-- A far plane also gets a light tint of the outline's colour (Alan 2026-12-26: "make the enemies more visible"), none up close,
				-- so skins show. In steps: only what changed is written.
				local gap = root and (root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude or 0
				local tint = math.round(math.clamp((gap - TINT.from) / (TINT.full - TINT.from), 0, 1) * 10) / 10
				local fill = 1 - (Root:GetAttribute("DevTint") or TINT.most) * tint
				if outline.FillTransparency ~= fill then outline.FillTransparency = fill end
				if outline.FillColor ~= outline.OutlineColor then outline.FillColor = outline.OutlineColor end
				-- The chalk cloud hides outlines like a wall (Alan 2026-10-15); outlines only stop at real walls.
				local tag = root and root:FindFirstChild("PilotName")
				if tag and tag.AlwaysOnTop ~= shows then tag.AlwaysOnTop = shows end
				local seen = other:GetAttribute("State") == "FLYING"
					and (shows or not (root and ChalkCloud.blocks(workspace.CurrentCamera.CFrame.Position, root.Position)))
				if other:GetAttribute("Side") ~= outline.OutlineColor then other:SetAttribute("Side", outline.OutlineColor) end -- (LightMode)
				-- (away, not switched off: an outline that is off still costs. Light mode paints its far planes instead; every plane near enough
				-- to fight keeps its outline on every phone: Alan 2026-12-26, none was "game breaking")
				local lit = seen and (shows or not other:GetAttribute("Far"))
				if lit then outline.Adornee = paperOf(other) end
				outline.Parent = if lit then other else nil
				markWord(other, mark, seen)
			else
				markWord(other, markOf(other), other:GetAttribute("State") == "FLYING") -- you, when you are the one wanted or hunted
			end
		end
		local state = plane:GetAttribute("State")
		danger.Visible = state == "FLYING" and (plane:GetAttribute("Health") or 0) < (plane:GetAttribute("OriginalHealth") or plane:GetAttribute("MaxHealth") or 1) * 0.3
		danger.ImageTransparency = 0.35 + 0.25 * math.sin(os.clock() * 8)
		-- The top note shows only real news (the controls are taught by the tutorial, not a standing note).
		-- In flight a note fades after 4 seconds; at the desk or when shot down it stays.
		local message = plane:GetAttribute("Message") or ""
		if message ~= status.Words.Text then status.Words.Text, noteAt = message, os.clock() end
		-- During a lesson the news note and the kill feed stay hidden: the lesson's own note is the only text (Alan).
		local lesson = Root:GetAttribute("TutorialOpen") == true
		status.Visible = message ~= "" and (state ~= "FLYING" or os.clock() - noteAt < 4) and not lesson
		if capture.Visible then
			local target, zone = Gameplay.rounds.control_target, Zone.state
			for side, team in { "team:1", "team:2" } do
				for k, cell in captureCells[side] do cell.Visible = (teams[team] or 0) >= target * k / 10 end
			end
			local words = { ["team:1"] = { "RED HOLDS", "D22828" }, ["team:2"] = { "BLUE HOLDS", "2850D2" }, contested = { "CONTESTED!", "7B3FB8" } }
			local holder = words[zone.holder] or { "ZONE OPEN", "1C1A1E" }
			capture.Words.Text = zone.zone and zone.moveIn <= Gameplay.rounds.control_warning_seconds
				and string.format("MOVING IN %d", math.ceil(zone.moveIn)) or crayon(holder[1], holder[2])
		end
		local touchNow = Touch.active()
		local pinned = plane:GetAttribute("Pinned") -- the Range: nothing hurts you and Lift never runs out
		left.Visible, barsTouch.Visible = not touchNow and not pinned, touchNow and not pinned and state ~= "DESTROYED";nextTouch.Visible = barsTouch.Visible -- (down: Launch and Hangar stand there)
		listen(plane)
		draw.health(plane)
		draw.lift(plane)
		draw.boost(plane)
		local flyingNow = plane:GetAttribute("State") == "FLYING"
		local slow = flyingNow and (plane:GetAttribute("Braking") and "BRAKE" or FlightState.matching and "SPEED MATCH") or ""
		slowTag.Text, slowTag.Visible = slow, slow ~= ""
		local ids=string.split(plane:GetAttribute("Mounts") or "",",")
		local groups=assert(CombatRules.triggerGroups({weapon_mounts=ids},fastFirst()));local eraserButton="right-click"
		for slot,id in ipairs(ids) do if id=="eraser" then eraserButton=(groups[slot]==1 and "left" or "right").."-click" end end
		local progress=plane:GetAttribute("LockProgress") or 0
		for group, row in triggerRows do
			local name = group == 1 and "Primary" or "Alternate"
			local weapon = plane:GetAttribute(name .. "Name") or "None"
			local boost = group == 1 and plane:GetAttribute("Gold") == true -- (Gold Rush's golden ram: its gold boost stands in the gun's place)
			if boost then weapon = "Gold Boost" end
			row.visible(weapon ~= "None")
			row.name.Text = weapon
			local button = group == 1 and "Fire" or "Fire2" -- phones: the same state fills the touch button (TouchControls)
			if boost then
				local ready = math.clamp(1 - ((plane:GetAttribute("DashReady") or 0) - workspace:GetServerTimeNow()) / GoldRush.NUMBERS.dash_every, 0, 1)
				row.show(tenths(ready, 1), ready < 1 and "orange" or "green")
				if touch then Touch.gauge(button, ready, ready < 1 and "orange" or "green", weapon) end
				continue
			end
			if plane:GetAttribute(name .. "HasHeat") then
				-- Guns that overheat: ten green cells while cool, emptying as the gun heats; red while it cools down.
				local cool, color = 1 - (plane:GetAttribute(name .. "Heat") or 0), plane:GetAttribute(name .. "Cooling") and "red" or "green"
				row.show(tenths(cool, 1), color)
				if touch then Touch.gauge(button, cool, color, weapon, color == "red" and "Too hot" or nil) end -- (a button that can't be used says why)
			else
				-- One pip per weapon on this trigger: orange while reloading, green when ready; a ready eraser's pip
				-- fills blue while it locks and turns red once locked.
				local fills, color = {}, "green"
				for slot, id in ids do
					if groups[slot] ~= group or id == "" then continue end
					local ready = plane:GetAttribute("MountReady" .. slot) or 1
					if ready < 1 then color = "orange" elseif id == "eraser" and progress > 0 then ready, color = progress, progress >= 1 and "red" or "blue" end
					table.insert(fills, ready)
				end
				row.show(fills, color)
				local total = 0
				for _, share in fills do total += share end
				-- "Reloading" once the wait is long enough to read: said at once, a fast gun's button would flicker.
				row.waitSince = color == "orange" and (row.waitSince or os.clock()) or nil
				if touch then Touch.gauge(button, #fills > 0 and total / #fills or 0, color, weapon, row.waitSince and os.clock() - row.waitSince > 0.6 and "Reloading" or nil) end
			end
		end
		-- Phones: the FIRE and 2 buttons stand where the weapons panel was and show its state; Health, Lift and Boost are
		-- under the plane (BarsTouch).
		right.Visible = not touch
		-- Threats to you: once locked on or an eraser is coming, the screen edge flashes red.
		local serverNow=workspace:GetServerTimeNow()
		local incoming=serverNow<(plane:GetAttribute("EraserIncomingUntil") or 0)
		local lockedOn=serverNow<(plane:GetAttribute("IncomingLockUntil") or 0)
		local locking=serverNow<(plane:GetAttribute("LockingUntil") or 0)
		local loud=incoming or lockedOn
		alarm.Visible=loud and state=="FLYING"
		alarm.ImageTransparency=math.floor(os.clock()*6)%2==0 and 0 or .6
		-- Someone after you: the yellow INCOMING note (Alan's pick), small while they lock, big and shaking once
		-- locked or an eraser is coming. Otherwise your own eraser's lock shows on a notebook strip.
		local gap=plane:GetAttribute("EraserDistance") or 0
		local headline, line
		if incoming and gap<Gameplay.combat.eraser_break_studs then headline, line = "BREAK NOW!", "Turn hard!"
		elseif incoming then headline, line = "INCOMING!", string.format("Eraser %d studs away: break hard when it's close", gap)
		elseif lockedOn then headline, line = "LOCKED ON!", "Shake them off!"
		elseif locking then headline, line = "WATCH OUT!", "Someone is locking on to you" end
		threat.Visible, threat.Words.Text, sub.Text = headline ~= nil, headline or "", line or ""
		threat.Size = loud and UDim2.fromOffset(600, 198) or UDim2.fromOffset(450, 149)
		threat.Rotation = loud and (math.floor(os.clock()*8)%2==0 and -3 or 2) or -2
		-- In a lesson it sits under the lesson's note (ScreenFit's column), a size smaller (Alan 2026-10-19).
		if lesson then threat.Size = UDim2.fromOffset(450, 149) end
		local target=plane:GetAttribute("LockName") or ""
		local mine=os.clock()-(Players.LocalPlayer:GetAttribute("EraserAwayAt") or -9)<1.2 and "ERASER AWAY"
			or progress>=1 and string.format("LOCKED: \1  (%s)",eraserButton)
			or progress>0 and string.format("Locking %d%%: \1  (hold %s)",math.floor(progress*100),eraserButton) or nil
		lockInfo.Visible, lockInfo.Words.Text = headline==nil and mine~=nil, mine and mine:gsub("\1",function() return target end) or ""
		lockInfo.Words.TextColor3 = progress>=1 and Color3.fromRGB(200, 40, 20) or PaperUI.INK
		-- The target's rank badge before its name (NameLine), redrawn only when the line changes.
		local marked=mine and plane:GetAttribute("LockRank") and mine:find("\1") and mine or nil
		if marked~=lockLine then
			lockLine=marked
			NameLine.draw(lockInfo.Words,marked and NameLine.parts(marked,{["\1"]={target,plane:GetAttribute("LockRank"),plane:GetAttribute("LockPrestige")}}),640*.86)
		end
	end)
end
return HUD
