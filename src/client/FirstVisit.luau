-- First visit (Alan 2026-12-02, docs/plan/FIRST-MINUTES-PLAN.md pieces 1 and 3; it replaces the "Want a quick
-- tutorial?" question): a brand-new account is led, not asked. The tutorial's crayon frame breathes round the one thing
-- to press, the crayon arrow sits beside it, and one line on a sticky note waits in the free space beside that. Nothing
-- freezes or moves (a help note never moves the screen, Alan 2026-12-02).
-- The order (Alan 2026-12-23, docs/decisions/2026-12-23-the-first-sixty-seconds.md): loading ends at the desk of a running
-- match (MenuController.straight: no menu, no pages), and there is one thing to do: "Tap your plane to fly!". While that
-- shows (Root attribute FirstDesk) nothing else is on the screen and a tap anywhere flies (DeskHangar). Flying (or
-- Space, Enter, A) ends it, saved as tipFirstVisit, with tipDesk (the desk's match tip says the same thing).
-- New = the server's player attribute NewPilot: no match finished yet (ProfileRuntime:update).
-- Nothing pops up in the first match. After its podium, card and chest: the gun it unlocked ("Equip it", UnlockCard), then the
-- hangar, where one thing at a time is lit and moving and the rest of the room is dim, with no words (Alan 2026-12-24,
-- docs/decisions/2026-12-24-one-lit-thing.md): the gun on the workbench (`FirstVisit.bench`, HangarBench), and once it is on, the
-- plane. The next times at the desk a ready-made plane stands there the same way, a different one each time, until one is taken or
-- all three have been (saved as tipMechanic) or three matches are finished. Flying off is always fine: it is there again next time.
-- Studio's pretend save: Dev > Account > "Brand-new player", or the workspace attribute DevNewPlayer set before Play.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Art = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local Unlock = require(script.Parent.UnlockMoment)
local Report = require(script.Parent.Report)
local Care = require(script.Parent.DeskCare)
local FirstVisit = { atMenu = false }
local function say(text) return require(Root.Shared.TouchWords).say(text, require(script.Parent.TouchControls).active()) end -- ("Click" is "Tap" on a phone)

local WORDS, PAD, TOP, BOTTOM = 44, 54, 70, 44 -- at 1080p: letters, the note's side margins, under its tape, its bottom
local GAP = 70 + 75 + 34 -- at 1080p: a note beside its button stays clear of the arrow between them

local desk -- DeskHangar's pieces (FirstVisit.desk)

-- Each step's words, where its note sits (its middle, from the button's box low-high, the note's size and the screen's
-- scale s) and its tilt. Placed by hand, a little turned, so it doesn't look rigid (Alan 2026-12-03: the menu's note up
-- by the title's star, the arrow coming down at Play).
local STEPS = {
	play = { text = "Press Play\nto fly!", turn = 4, place = function(low, high, size, s)
		return Vector2.new(high.X + 130 * s, low.Y - 26 * s - size.Y / 2) end },
	-- (the ring goes round the plane and its plate: DeskHangar's tap area, Alan 2026-12-18)
	-- big: its words and paper this much bigger (the only thing to read before the first flight).
	launch = { text = "Click your plane to fly!", turn = -2, big = 1.5, place = function(low, high, size, s)
		return Vector2.new((low.X + high.X) / 2, low.Y - GAP * s - size.Y / 2) end },
}
local profile, done = nil, false
local first = false -- in the first match, from its first launch until its last goal is ticked off
local wasNew = false -- new at some point this visit (Studio's save is never "old": there the hangar guides only then)
local TRY = { "fighter", "striker", "scout" } -- the ready-made planes, in the order they stand on the workbench
local TRIES = 3 -- they stand there while a save has finished fewer matches than this
local called, tried = false, 0 -- a ready-made plane was taken, or all were shown; how many were
local stay = {} -- this time at the desk (until the next launch): plane = the one on the workbench; used; ready = what was taken is on

local function isNew()
	return not done and Players.LocalPlayer:GetAttribute("NewPilot") == true and not Root:GetAttribute("TutorialRoom") and not Root:GetAttribute("TutorialOpen") -- (nor in the quick lesson's room)
end
-- The first desk asks before the first flight: "Play now, learn later" or "Quick lesson now" (Alan 2026-12-29; BeginnerRules.asked: half of
-- the new players). Tapping the plane, Space or A still just flies.
local answered, asked = false, false
function FirstVisit.asking() return not answered and isNew() and Players.LocalPlayer:GetAttribute("AskStart") == true end

local function early()
	if RunService:IsStudio() and not wasNew then return false end
	local stats = profile and profile.statistics
	return type(stats) == "table" and stats.matches < TRIES
end
-- The ready-made planes are still to be shown.
local function owed()
	local lessons = profile and profile.lessons
	return not called and early() and type(lessons) == "table" and lessons.tipMechanic ~= true
end
local function endCall()
	called = true
	Root.RoundAction:FireServer("lessonDone", "tipMechanic")
end

-- What stands on your workbench now (HangarBench), or nil: { kind = "gun" or "plane", id, key, slot and prize (a gun's) }. A free gun
-- you unlocked and haven't put on, whoever you are; else, for a new player, a ready-made plane they aren't flying.
function FirstVisit.bench()
	if stay.pretend then return stay.pretend end
	if stay.used or isNew() or FirstVisit.firstMatch or FirstVisit.after or FirstVisit.finished() < 2 then return nil end -- (the first break is for the shape and its upgrade: BuildLesson; Alan 2026-12-29)
	local prize = Unlock.prize()
	if prize then
		local id = prize.item.part.id
		return { kind = "gun", id = id, key = id, slot = table.find(prize.loadout.weapon_mounts, id), prize = prize }
	end
	if not stay.plane then
		if not owed() then return nil end
		if TRY[tried + 1] == Players.LocalPlayer:GetAttribute("SelectedClass") then tried += 1 end
		tried += 1
		stay.plane = TRY[tried]
		if not stay.plane then endCall(); return nil end
	end
	return { kind = "plane", id = stay.plane, key = stay.plane }
end
-- It was tapped and is on its way (DeskHangar); it is on the plane.
function FirstVisit.taken(thing)
	stay.used, stay.pretend = true, nil
	Report.offer("bench " .. thing.kind, "tapped")
	if thing.kind == "plane" and not called then endCall() end
end
function FirstVisit.ready() stay.ready = stay.used end
-- Build your plane is done: the plane is the lit thing until it flies, and nothing else comes up this time.
function FirstVisit.built() stay = { used = true, ready = true } end
-- How many matches this save has finished; a very big number until it is known (and in Studio, unless it was brand-new this visit).
function FirstVisit.finished()
	local stats = profile and profile.statistics
	if RunService:IsStudio() and not wasNew or type(stats) ~= "table" then return math.huge end
	return stats.matches or 0
end
-- Studio's dev buttons: the next weapon, or the Fighter, on the workbench (Dev > Rewards).
function FirstVisit.pretend(kind)
	local slot = Players.LocalPlayer:GetAttribute("SelectedPreset") or 1
	local item, mine = Unlock.nextWeapon(), profile and profile.presets and profile.presets[slot]
	wasNew, stay = true, {}
	if kind == "plane" then stay.pretend = { kind = "plane", id = "fighter", key = "fighter" }
	elseif item and mine then
		local loadout = table.clone(mine.loadout)
		loadout.weapon_mounts = table.clone(loadout.weapon_mounts)
		loadout.weapon_mounts[1] = item.item.part.id
		stay.pretend = { kind = "gun", id = item.item.part.id, key = "pretend", slot = 1, prize = { item = item.item, slot = slot, loadout = loadout } }
	end
end

-- The step showing now and what it is about (a button, or a function giving two corners on the screen), or nil. "bench" and "plane"
-- have no words: the room is dim but for a round light on it, and it glows (`shape`: the model).
local function current(player)
	if player:GetAttribute("Routing") then return nil end
	local new = isNew()
	if FirstVisit.atMenu and not player:GetAttribute("InMatch") then
		local board = player.PlayerGui:FindFirstChild("MenuBoard")
		local play = new and board and board:FindFirstChild("Play", true)
		return play and play.Visible and "play", play
	end
	if not desk or not desk.cover.Visible or Root:GetAttribute("OverlayOpen") or Root:GetAttribute("TutorialOpen") then return nil end
	local sheet = desk.sheet()
	if new then -- fly first: only the plane
		if sheet then return nil end
		return "launch", desk.launch
	end
	if sheet then
		if sheet.tab == "presets" and owed() then endCall() end -- (found them on their own)
		return nil
	end
	if Root:GetAttribute("WinnersMoment") or not (early() or stay.pretend) then return nil end
	local shape = desk.onBench()
	if shape and FirstVisit.bench() then return "bench", desk.bench, shape end
	local plane = desk.plane()
	if stay.ready and plane and not Root:GetAttribute("Refolding") and not plane:GetAttribute("ServiceBusy") then return "plane", desk.launch, plane:FindFirstChild("Appearance") end
	return nil
end

function FirstVisit.start(playerGui)
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "FirstVisit", true, false, 12, false -- over the menu board (10)
	gui.ScreenInsets, gui.Parent = Enum.ScreenInsets.None, playerGui
	local frame = PaperUI.image(gui, "Frame", Art.tutorial.frameBox, 0, 0, 10, 10)
	frame.ScaleType, frame.SliceCenter = Enum.ScaleType.Slice, Rect.new(64, 64, 448, 192)
	local arrow = PaperUI.image(gui, "Arrow", Art.tutorial.arrow, 0, 0, 150, 94)
	local note = PaperUI.image(gui, "Note", Art.ingame.stickyWide, 0, 0, 10, 10, -1.5)
	note.ScaleType, note.SliceCenter = Enum.ScaleType.Slice, Rect.new(120, 120, 880, 280) -- (tape and peeled corner keep their shape)
	-- The game's usual white letters with a dark edge (Alan 2026-12-02).
	local words = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(note, "Words", "", 0, 0, 10, 10, WORDS)))
	words.TextColor3, words.TextXAlignment = Color3.new(1, 1, 1), Enum.TextXAlignment.Center
	for _, piece in { frame, arrow, note, words } do piece.AnchorPoint = Vector2.new(0.5, 0.5) end
	-- The hand taps the button, and the plane on the first desk hops at each tap: that is what flies.
	local hand = require(script.Parent.Hand).new(gui, 5)
	-- The question: two buttons under the plane, nothing else (yellow flies, green is the course: QuickLaunch's colours).
	local ask = Instance.new("ScreenGui")
	ask.Name, ask.IgnoreGuiInset, ask.ResetOnSpawn, ask.DisplayOrder, ask.Enabled, ask.Parent = "StartQuestion", true, false, 12, false, playerGui
	local row, fit = Instance.new("Frame"), Instance.new("UIScale")
	row.Name, row.BackgroundTransparency, row.AnchorPoint, row.Position, row.Size, row.Parent = "Row", 1, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.86), UDim2.fromOffset(1190, 150), ask
	fit.Parent = row
	PaperUI.button(row, "PlayNow", Art.mainmenu.strip.yellow, "Play now, learn later", 0, 0, 620, 150, -1, function() desk.fly() end, 66)
	PaperUI.button(row, "QuickLesson", Art.mainmenu.strip.green, "Quick lesson now", 660, 10, 530, 130, 1, function()
		if not FirstVisit.asking() or require(script.Parent.Loading).holding then return end
		answered = true
		Report.offer("start question", "lesson")
		Root.RoundAction:FireServer("lessonDone", "tipFirstVisit")
		require(script.Parent.Tutorial).begin("quick")
	end, 58)

	-- Each step's words measured at 1080p, once (they never change).
	local widths = {}
	task.spawn(function()
		for key, step in STEPS do
			local params = Instance.new("GetTextBoundsParams")
			params.Text, params.Font, params.Size, params.Width = say(step.text), PaperUI.font, WORDS, 1e5
			local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
			widths[key] = ok and bounds or Vector2.new(#say(step.text) * WORDS * 0.5, WORDS * 1.35)
		end
	end)

	Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(view)
		if type(view) == "table" then profile = view end
	end)
	local function new() if player:GetAttribute("NewPilot") then done, called, tried, stay, wasNew, answered = false, false, 0, {}, true, false end end
	player:GetAttributeChangedSignal("NewPilot"):Connect(new)
	new()
	-- The one lit thing: the screen dims but for a round light on it (a see-through disc whose very thick dark edge covers the
	-- rest of the screen), and it glows yellow in its own shape, breathing.
	local dim = Instance.new("Frame")
	dim.Name, dim.BackgroundTransparency, dim.AnchorPoint, dim.ZIndex, dim.Visible, dim.Parent = "Dim", 1, Vector2.new(0.5, 0.5), 0, false, gui
	Instance.new("UICorner", dim).CornerRadius = UDim.new(0.5, 0)
	local dark = Instance.new("UIStroke")
	dark.Color, dark.Transparency, dark.Thickness, dark.Parent = Color3.fromRGB(20, 14, 10), 0.42, 4000, dim
	local glow = Instance.new("Highlight")
	glow.Name, glow.FillColor, glow.OutlineColor, glow.DepthMode = "OneLitThing", Color3.fromRGB(255, 214, 64), Color3.fromRGB(255, 214, 64), Enum.HighlightDepthMode.Occluded
	glow.Enabled, glow.Parent = false, gui
	local light = 0 -- how far the room has dimmed, 0 to 1
	local seen -- the thing last counted as shown

	RunService.RenderStepped:Connect(function(dt)
		Root:SetAttribute("FirstDesk", isNew() and player:GetAttribute("InMatch") == true or nil) -- (only the plane and its note: DeskHangar, FlightHUD, MenuController)
		local key, target, shape = current(player)
		local question = key == "launch" and FirstVisit.asking()
		if question and not asked then asked = true; Report.offer("start question", "seen") end
		ask.Enabled = question
		if question then key, target = nil, nil; fit.Scale = ScreenFit.scale(ScreenFit.NOTE) end
		local origin = target and gui.AbsolutePosition or Vector2.zero -- (asking makes the engine lay the screen out: only when there's need)
		local low, high
		if type(target) == "function" then -- (the toy mechanic: his box on the screen, straight from the camera)
			low, high = target()
			-- The camera's points into this screen's own pixels: on a notched phone this screen starts at the glass's edge,
			-- the camera's points at the notch's inner side (seen in a phone-size Play 2026-12-18: light and arrow 62 left of him).
			local shift = (game:GetService("GuiService"):GetGuiInset()) + origin
			if low then low, high = low - shift, high - shift end
		elseif key and target then low = target.AbsolutePosition - origin; high = low + target.AbsoluteSize end
		local lit = shape ~= nil and low ~= nil
		gui.Enabled = (key and low and (lit or widths[key]) and high.X > low.X) == true
		Root:SetAttribute("MechanicCall", Root:GetAttribute("LessonMechanic") or nil) -- (Flight School's last step lights the mechanic: HangarWalls)
		-- "bench", "plane", or "bolt" while the thing goes onto the plane: the vote waits (RoundEnd), and the desk's own words (DeskHangar).
		Root:SetAttribute("OneLitThing", lit and key or Root:GetAttribute("Bolting") and "bolt" or nil)
		frame.Visible, arrow.Visible, note.Visible, dim.Visible, glow.Enabled = not lit, not lit, not lit, lit, lit
		if not lit then light = 0 end
		Care.hop = nil
		if not gui.Enabled or lit then hand.hide() end
		if not gui.Enabled then return end
		local s = ScreenFit.scale(ScreenFit.NOTE)
		local t = os.clock()
		if lit then
			local word = key == "bench" and FirstVisit.bench().key or key
			if seen ~= word then
				seen = word
				if key == "bench" then Report.offer("bench " .. FirstVisit.bench().kind, "seen") end
			end
			light += (1 - light) * math.min(1, dt * 5)
			local across = math.max(high.X - low.X, high.Y - low.Y) * 1.2
			dim.Position, dim.Size = UDim2.fromOffset((low.X + high.X) / 2, (low.Y + high.Y) / 2), UDim2.fromOffset(across, across)
			dark.Transparency = 1 - 0.55 * light
			if glow.Adornee ~= shape then glow.Adornee = shape end
			glow.FillTransparency = 0.92 - 0.06 * math.sin(t * 3)
			return
		end
		-- The ring: round the button with a little room, breathing and wobbling to catch the eye (the lessons' look).
		local room, breathe = (STEPS[key].room or Vector2.new(22, 22)) * s, 1 + 0.035 * math.sin(t * 5.5)
		local box = (high - low + room * 2) * breathe
		frame.Position, frame.Size = UDim2.fromOffset((low.X + high.X) / 2, (low.Y + high.Y) / 2), UDim2.fromOffset(box.X, box.Y)
		frame.Rotation, frame.SliceScale = 0.8 * math.sin(t * 2.3), 0.45 * s
		-- The note: as big as its words, where its step puts it, a little turned.
		local step = STEPS[key]
		words.Text = say(step.text)
		local measured, plain = widths[key], s
		s *= step.big or 1
		local size = Vector2.new(measured.X + PAD * 2, TOP + measured.Y + BOTTOM) * s
		note.Size, note.SliceScale, note.Rotation = UDim2.fromOffset(size.X, size.Y), 0.5 * s, step.turn -- (the tape's corner stays above the words)
		words.Size, words.Position = UDim2.fromOffset(size.X - PAD * 2 * s, measured.Y * s), UDim2.fromOffset(size.X / 2, (TOP + measured.Y / 2) * s)
		words.TextSize = math.floor(WORDS * s)
		s = plain
		local middle = (low + high) / 2
		local at = step.place(low, high, size, s, origin)
		local screen = gui.AbsoluteSize
		at = Vector2.new(math.clamp(at.X, size.X / 2 + 12, screen.X - size.X / 2 - 12), math.clamp(at.Y, size.Y / 2 + 12, screen.Y - size.Y / 2 - 12))
		note.Position = UDim2.fromOffset(at.X, at.Y)
		-- The arrow by the button, pointing in at it from the note's side, nudging toward it.
		arrow.Size = UDim2.fromOffset(150 * s, 94 * s)
		PaperUI.pointArrow(arrow, at, low, high, s)
		local tip = Vector2.new(arrow.Position.X.Offset, arrow.Position.Y.Offset)
		local toward = (middle - tip).Magnitude > 1 and (middle - tip).Unit or Vector2.zero
		local nudge = toward * (8 * s * math.sin(t * 6))
		arrow.Position = UDim2.fromOffset(tip.X + nudge.X, tip.Y + nudge.Y)
		local _, _, tapped = hand.show("tap", middle + Vector2.new(0, (high.Y - low.Y) * -0.04), math.max(170 * s, 90))
		if key == "launch" then Care.hop = tapped and tapped >= 0 and tapped < 0.42 and 2 * math.sin(tapped / 0.42 * math.pi) or 0 end
	end)
end

-- DeskHangar's pieces: { cover, launch (the plane's tap area), fly() (launches), plane(), sheet() (the open Pit stop sheet, or nil), bench() (the workbench's
-- box on the screen: two corners, or nil), onBench() (the model on it, or nil) }.
function FirstVisit.desk(pieces)
	desk = pieces
end

-- The plane was launched (tapped, flicked, or Space, Enter or A): the first visit is over.
function FirstVisit.launched()
	stay = {}
	if not isNew() then return end
	if FirstVisit.asking() then Report.offer("start question", "play") end
	done, first = true, true
	FirstVisit.firstMatch = true -- this match is the first: its chest and unlock come at the end (MenuController)
	Root:SetAttribute("FirstDesk", nil)
	Root.RoundAction:FireServer("lessonDone", "tipFirstVisit")
	Root.RoundAction:FireServer("lessonDone", "tipDesk")
end

-- Piece 5 (Alan 2026-12-02): one goal on screen in the first match, the main goal only: "Take a plane down", then "Finish the match"; a crayon tick slapped on as each is done (a match that ends first ticks "Finish the match"). A sticky note in
-- the top left (ScreenFit.topLeft) while you're out of the desk in a running round, once the "how to steer" and "how to
-- shoot" lines have gone (FirstVisit.teaching, set by MatchTips: one line at a time, Alan 2026-12-23).
local GOALS = { "Take a plane down", "Finish the match" } -- (not "fold": a new player doesn't know our word yet)
local GOAL_WORDS, GOAL_PAD, GOAL_TOP, GOAL_BOTTOM = 48, 44, 70, 40 -- at 1080p: letters, side margins, under the title, bottom
local TICK, HOLD = Vector2.new(56, 51), 2 -- the tick's size at 1080p; seconds it shows before the next goal (or the end)

function FirstVisit.goal(getPlane)
	local player = Players.LocalPlayer
	local myId = tostring(player.UserId)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "FirstGoal", true, false, 6, false
	gui.Parent = player:WaitForChild("PlayerGui")
	local note = PaperUI.image(gui, "Note", Art.ingame.stickyWide, 0, 0, 10, 10, -2)
	-- (the tape stays whole in the left part of the slice: only plain paper right of it stretches)
	note.ScaleType, note.SliceCenter = Enum.ScaleType.Slice, Rect.new(760, 120, 880, 280)
	local title = PaperUI.loud(PaperUI.words(note, "Title", "Goal", 0, 0, 10, 10, 34))
	title.TextColor3 = Color3.fromRGB(150, 60, 40) -- (the match tip's title colour)
	local words = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(note, "Words", "", 0, 0, 10, 10, GOAL_WORDS)))
	words.TextColor3 = Color3.new(1, 1, 1)
	local tick = PaperUI.image(note, "Tick", Art.trainingboard.tick, 0, 0, 10, 10, -6)
	local tickPop, notePop = Instance.new("UIScale"), Instance.new("UIScale")
	tickPop.Parent, notePop.Parent = tick, note
	-- Each goal's words measured once; the note fits them (each goal pops in on its own note).
	local sizes = {}
	task.spawn(function()
		for i, text in GOALS do
			local params = Instance.new("GetTextBoundsParams")
			params.Text, params.Font, params.Size, params.Width = text, PaperUI.font, GOAL_WORDS, 1e5
			local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
			sizes[i] = ok and bounds or Vector2.new(#text * GOAL_WORDS * 0.5, GOAL_WORDS * 1.35)
		end
	end)

	local step, tickedAt, snapshot, shown, slide = 1, nil, {}, false, 0
	local function tickIt()
		if tickedAt then return end
		tickedAt, tickPop.Scale = os.clock(), 0
		TweenService:Create(tickPop, PaperUI.POP, { Scale = 1 }):Play()
	end
	Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
		for _, event in ipairs(events) do
			if step == 1 and event.kind == "death" and event.killerId == myId and event.victimId ~= myId and not event.practice then tickIt() end
		end
	end)
	Root:WaitForChild("RoundView").OnClientEvent:Connect(function(view)
		if type(view) ~= "table" then return end
		-- The round ended with you in it (its short ENDING may not reach us): the match is finished.
		if view.phase ~= "ACTIVE" and snapshot.phase == "ACTIVE" and step <= #GOALS and first and player:GetAttribute("InMatch") then
			step, tickedAt = #GOALS, nil
			tickIt()
		end
		snapshot = view
	end)

	RunService.RenderStepped:Connect(function()
		if tickedAt and os.clock() - tickedAt >= HOLD then
			step, tickedAt, slide = step + 1, nil, 0
			if step > #GOALS then first = false end
			shown = false -- (the next goal pops in)
		end
		local plane = getPlane()
		local state = plane and plane.Parent and plane:GetAttribute("State")
		-- (the last tick shows over the first moments of the winners' cutscene, wherever your plane is)
		local finished = step == #GOALS and tickedAt ~= nil
		local show = step <= #GOALS and state ~= nil and (state ~= "DESK" and state ~= "DESTROYED" or finished) and first and (not FirstVisit.teaching or tickedAt ~= nil) and player:GetAttribute("InMatch") == true
			and plane:GetAttribute("Pinned") == nil and not Root:GetAttribute("TutorialRoom") and not Root:GetAttribute("TutorialOpen")
			and (snapshot.phase == "ACTIVE" or finished)
			and not Root:GetAttribute("OverlayOpen") and not Root:GetAttribute("PhotoMode") and (finished or not Root:GetAttribute("Cutscene"))
		gui.Enabled = show
		if not show then shown = false; return end
		if not shown then
			shown, notePop.Scale = true, 0.6
			TweenService:Create(notePop, PaperUI.POP, { Scale = 1 }):Play()
		end
		local s = ScreenFit.scale(ScreenFit.NOTE)
		local measured = sizes[step] or Vector2.new(GOAL_WORDS * 8, GOAL_WORDS * 1.35)
		local width = math.max(GOAL_PAD + measured.X + 16 + TICK.X + GOAL_PAD, (760 + 144) * 0.33) -- (no narrower than the slice's ends)
		local size = Vector2.new(width, GOAL_TOP + measured.Y + GOAL_BOTTOM) * s
		note.Size, note.SliceScale = UDim2.fromOffset(size.X, size.Y), 0.33 * s
		-- "Goal" left of the tape; the goal under it, centred; when the tick lands the words slide left to make room.
		title.Position, title.Size, title.TextSize = UDim2.fromOffset(GOAL_PAD * s, 16 * s), UDim2.fromOffset(150 * s, 44 * s), math.floor(34 * s)
		words.Text, words.TextSize = GOALS[step], math.floor(GOAL_WORDS * s)
		slide += ((tickedAt and 1 or 0) - slide) * math.min(1, 12 / 60)
		local left = (width - measured.X) / 2 - slide * (16 + TICK.X) / 2
		words.Position, words.Size = UDim2.fromOffset(left * s, GOAL_TOP * s), UDim2.fromOffset(measured.X * s, measured.Y * s)
		tick.Visible = tickedAt ~= nil
		tick.Position = UDim2.fromOffset((left + measured.X + 16 + TICK.X / 2) * s, (GOAL_TOP + measured.Y / 2) * s)
		tick.Size = UDim2.fromOffset(TICK.X * s, TICK.Y * s)
		local x, y = ScreenFit.topLeft(gui, size)
		note.Position = UDim2.fromOffset(x + size.X / 2, y + size.Y / 2)
	end)
end

return FirstVisit
