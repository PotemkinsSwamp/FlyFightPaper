-- First visit (Alan 2026-12-02, docs/plan/FIRST-MINUTES-PLAN.md pieces 1 and 3; it replaces the "Want a quick
-- tutorial?" question): a brand-new account is led, not asked. The tutorial's crayon frame breathes round the one thing
-- to press, the crayon arrow sits beside it, and one line on a sticky note waits in the free space beside that. Nothing
-- freezes or moves (a help note never moves the screen, Alan 2026-12-02).
-- The order (Alan 2026-12-23, docs/decisions/2026-12-23-the-first-sixty-seconds.md): loading ends at the desk of a running
-- match (MenuController.straight: no menu, no pages), and there is one thing to do: "Tap your plane to fly!". While that
-- shows (Root attribute FirstDesk) nothing else is on the screen and a tap anywhere flies (DeskHangar). Flying (or
-- Space, Enter, A) ends it, saved as tipFirstVisit, with tipDesk (the desk's match tip says the same thing).
-- New = the server's player attribute NewPilot: no match finished yet (ProfileRuntime:update).
-- Then, at the desk after the first match, the mechanic's call: everything dims but a round light on the toy
-- mechanic ("Click me to try a different plane"), then Presets, Fighter and Fly this on his sheet, with a Skip button all the
-- way. Fly this, closing the sheet or Skip ends it, saved as tipMechanic; flying off instead leaves it for the next
-- time at the desk. It is offered while a save has finished one or two matches.
-- In the first match itself (Alan 2026-12-23: "they're just not seeing it"; without this 7 of 107 flew a second plane, 121 of 210 before): once the
-- welcome chest is over the note and arrow point at him, no dimming, and whoever opens his sheet is shown the Presets tab until they have opened it.
-- Studio's pretend save: Dev > Account > "Brand-new player", or the workspace attribute DevNewPlayer set before Play.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Art = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local ChanceBar = require(script.Parent.ChanceBar)
local Unlock = require(script.Parent.UnlockMoment)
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
	-- The pit stop desk (Alan 2026-12-17): the toy mechanic (he opens the Pit stop sheet; the button is gone, Alan
	-- 2026-12-18), then Presets, Fighter and Fly this on its sheet. His note sits on the wall above him; notes over the
	-- sheet sit in the open below what they point at, never on it.
	pit = { text = "Click me to try\na different plane.", turn = -2, place = function(low, high, size, s)
		return Vector2.new((low.X + high.X) / 2, low.Y - GAP * s - size.Y / 2) end },
	-- (why presets: planes built for you, with weapons you don't own yet; your own loadouts work too: Alan 2026-12-03)
	switch = { text = "Try ready-made planes with new weapons!", turn = -2, place = function(low, high, size, s)
		return Vector2.new((low.X + high.X) / 2, high.Y + GAP * s + size.Y / 2) end },
	fighter = { text = "Pick a plane. Fighter is a good first one.", turn = 2, place = function(low, high, size, s)
		return Vector2.new(low.X + size.X / 2, high.Y + GAP * s + size.Y / 2) end },
	fly = { text = "Fly this puts it on your desk.", turn = -2, place = function(low, high, size, s)
		return Vector2.new(high.X - size.X / 2, low.Y - GAP * s - size.Y / 2) end },
	-- A weapon just won and not put on yet (UnlockMoment.prize; Alan 2026-12-23: "shows them how to go through the hangar"): him, then Customize.
	gun = { text = "Click me to put on\nyour new weapon!", turn = -2, place = function(low, high, size, s)
		return Vector2.new((low.X + high.X) / 2, low.Y - GAP * s - size.Y / 2) end },
	custom = { text = "Customize puts on your new weapon.", turn = 2, place = function(low, high, size, s)
		return Vector2.new(high.X - size.X / 2, low.Y - GAP * s - size.Y / 2) end },
	-- (the ring goes round the plane and its plate: DeskHangar's tap area, Alan 2026-12-18)
	-- big: its words and paper this much bigger (the only thing to read before the first flight).
	launch = { text = "Click your plane to fly!", turn = -2, big = 1.5, place = function(low, high, size, s)
		return Vector2.new((low.X + high.X) / 2, low.Y - GAP * s - size.Y / 2) end },
}
local profile, done = nil, false
local first = false -- in the first match, from its first launch until its last goal is ticked off
local wasNew = false -- new at some point this visit (Studio's save is never "old": there the mechanic calls only then)
local called, inSheet = false, false -- the mechanic's call is over; his sheet was opened in it
local seenPresets = false -- they have opened the Presets tab this visit
local CALL_MATCHES = 3 -- the mechanic's call is offered while a save has finished fewer matches than this

local function isNew()
	return not done and Players.LocalPlayer:GetAttribute("NewPilot") == true
end

-- A new player still has to be shown the presets: by the mechanic's call or by "Try a different plane!" (TryPlanes), whichever comes first.
local function early()
	if RunService:IsStudio() and not wasNew then return false end
	local stats = profile and profile.statistics
	return type(stats) == "table" and stats.matches < CALL_MATCHES
end
function FirstVisit.owed()
	local lessons = profile and profile.lessons
	return not called and early() and type(lessons) == "table" and lessons.tipMechanic ~= true
end
function FirstVisit.looks() return profile and profile.looks end
-- The mechanic's call is due: the first match is behind you and the call was never finished or skipped.
local function mechanicDue()
	if not FirstVisit.owed() then return false end
	-- (not in the break, nor before the first match's chest and "What next?" are done with: MenuController)
	if FirstVisit.firstMatch or FirstVisit.after or Root:GetAttribute("WinnersMoment") or Root:GetAttribute("VoteOpen") or Root:GetAttribute("NextRoundUp") then return false end
	return profile.statistics.matches > 0
end
-- The call is over: Fly this was pressed, the sheet was closed, or Skip.
local function endCall()
	called, inSheet = true, false
	Root.RoundAction:FireServer("lessonDone", "tipMechanic")
end

function FirstVisit.presetsShown() if FirstVisit.owed() then endCall() end end

-- The step showing now, the button it rings, and whether it is the mechanic's call (dimmed, with Skip); or nil.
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
	if not mechanicDue() then
		local prize = early() and Unlock.prize()
		if not sheet then
			if FirstVisit.chestDone and FirstVisit.owed() then return "pit", desk.mechanic end
			if prize then return "gun", desk.mechanic end
		elseif prize and sheet.tab == "mine" and not sheet.locked then return "custom", sheet.custom
		elseif early() and not seenPresets then
			if sheet.tab ~= "presets" then return "switch", sheet.tabs[2] end
			seenPresets = true
			FirstVisit.presetsShown()
		end
		return nil
	end
	if not sheet then
		if inSheet then endCall(); return nil end -- (Fly this, or the sheet's own X)
		return "pit", desk.mechanic, true
	end
	inSheet = true
	if sheet.tab ~= "presets" then return "switch", sheet.tabs[2], true end
	local fighter
	for i, plane in sheet.list do if plane.pick[2] == "fighter" then fighter = i end end
	if sheet.sel ~= fighter then return "fighter", fighter and sheet.slots[fighter].front, true end
	return "fly", sheet.fly, true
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
	local function new() if player:GetAttribute("NewPilot") then done, called, inSheet, seenPresets, wasNew = false, false, false, false, true end end
	player:GetAttributeChangedSignal("NewPilot"):Connect(new)
	new()
	-- The mechanic's call: the screen dims but for a round light on him (a see-through disc whose very thick dark edge
	-- covers the rest of the screen), and a Skip strip waits in the bottom left corner through all its steps.
	local dim = Instance.new("Frame")
	dim.Name, dim.BackgroundTransparency, dim.AnchorPoint, dim.ZIndex, dim.Visible, dim.Parent = "Dim", 1, Vector2.new(0.5, 0.5), 0, false, gui
	Instance.new("UICorner", dim).CornerRadius = UDim.new(0.5, 0)
	local dark = Instance.new("UIStroke")
	dark.Color, dark.Transparency, dark.Thickness, dark.Parent = Color3.fromRGB(20, 14, 10), 0.42, 4000, dim
	local skip = PaperUI.button(gui, "Skip", Art.unlock.buttonCream, "Skip", 0, 0, 230, 80, -2, endCall, 46, true)

	RunService.RenderStepped:Connect(function()
		Root:SetAttribute("FirstDesk", isNew() and player:GetAttribute("InMatch") == true or nil) -- (only the plane and its note: DeskHangar, FlightHUD, MenuController)
		local key, target, calling = current(player)
		local origin = gui.AbsolutePosition
		local low, high
		if type(target) == "function" then -- (the toy mechanic: his box on the screen, straight from the camera)
			low, high = target()
			-- The camera's points into this screen's own pixels: on a notched phone this screen starts at the glass's edge,
			-- the camera's points at the notch's inner side (seen in a phone-size Play 2026-12-18: light and arrow 62 left of him).
			local shift = (game:GetService("GuiService"):GetGuiInset()) + origin
			if low then low, high = low - shift, high - shift end
		elseif key and target then low = target.AbsolutePosition - origin; high = low + target.AbsoluteSize end
		gui.Enabled = (key and low and widths[key] and high.X > low.X) == true
		-- The mechanic is a toy in the room, not a flat button: no square round him. He lights up in his own shape instead
		-- (HangarWalls' light on him, Alan 2026-12-18: "form-fitting ... wrapped around it"); the note and arrow still point.
		Root:SetAttribute("MechanicCall", gui.Enabled and (key == "pit" or key == "gun") or Root:GetAttribute("LessonMechanic") or nil) -- (Flight School's last step lights him too)
		frame.Visible = key ~= "pit" and key ~= "gun"
		if not gui.Enabled then return end
		local s = ScreenFit.scale(ScreenFit.NOTE)
		local t = os.clock()
		dim.Visible, skip.Visible = calling and key == "pit" or false, calling == true
		if dim.Visible then
			local across = math.max(high.X - low.X, high.Y - low.Y) * 1.3
			dim.Position, dim.Size = UDim2.fromOffset((low.X + high.X) / 2, (low.Y + high.Y) / 2), UDim2.fromOffset(across, across)
		end
		if calling then
			local screen = gui.AbsoluteSize
			skip.Size, skip.Position = UDim2.fromOffset(230 * s, 80 * s), UDim2.fromOffset(-origin.X + 155 * s, screen.Y - 80 * s) -- (clear of a phone's notch)
			skip.Label.TextSize = math.floor(46 * s)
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
	end)
end

-- DeskHangar's pieces: { cover, mechanic() (the toy mechanic's box on the screen: two corners, or nil), launch, sheet() (the open Pit stop sheet: tab, tabs, list, slots, sel, fly) }.
function FirstVisit.desk(pieces)
	desk = pieces
end

-- The plane was launched (tapped, flicked, or Space, Enter or A): the first visit is over.
function FirstVisit.launched()
	FirstVisit.chestDone = nil
	if not isNew() then return end
	done, first = true, true
	FirstVisit.firstMatch = true -- this match is the first: "What next?" at its end (MenuController)
	Root:SetAttribute("FirstDesk", nil)
	Root.RoundAction:FireServer("lessonDone", "tipFirstVisit")
	Root.RoundAction:FireServer("lessonDone", "tipDesk")
end

-- Piece 5 (Alan 2026-12-02): one goal on screen in the first match, the main goal only: "Take a plane down", then "Win a new weapon!" with
-- a bar that fills to its level and its picture at the end, once for each free weapon (Alan 2026-12-23), then "Finish the match"; a crayon tick slapped on as each is done (a match that ends first ticks "Finish the match"). A sticky note in
-- the top left (ScreenFit.topLeft) while you're out of the desk in a running round, once the "how to steer" and "how to
-- shoot" lines have gone (FirstVisit.teaching, set by MatchTips: one line at a time, Alan 2026-12-23).
local GOALS = { "Take a plane down", "Win a new weapon!", "Finish the match" } -- (not "fold": a new player doesn't know our word yet)
local GOAL_WORDS, GOAL_PAD, GOAL_TOP, GOAL_BOTTOM = 48, 44, 70, 40 -- at 1080p: letters, side margins, under the title, bottom
local BAR = Vector2.new(470, 46) -- the weapon goal's bar, its picture over the end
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
	local bar = ChanceBar.plain(note, "Bar", BAR.X, BAR.Y)
	local barScale = Instance.new("UIScale")
	barScale.Parent = bar
	local winning, filled, picture -- the weapon the bar is for (Unlock.nextWeapon's item); how full it is drawn; its picture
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
			-- (a weapon won: the next one, while the next level has one)
			step, tickedAt, slide, winning = if step == 2 and Unlock.nextWeapon() then 2 else step + 1, nil, 0, nil
			if step > #GOALS then first = false end
			shown = false -- (the next goal pops in)
		end
		local next = step == 2 and not tickedAt and Unlock.nextWeapon()
		if step == 2 and not tickedAt then
			if winning and (not next or next.item.part.id ~= winning.part.id) then tickIt()
			elseif not next then step += 1
			elseif not winning then
				winning, filled = next.item, 0
				if picture then picture:Destroy() end
				picture = Unlock.view(bar, winning, BAR.X - 74, BAR.Y / 2 - 37, 74, 74)
				picture.ZIndex = 7
			end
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
		local barred = step == 2 and winning ~= nil
		local width = math.max(GOAL_PAD + measured.X + 16 + TICK.X + GOAL_PAD, (760 + 144) * 0.33, barred and BAR.X + 2 * GOAL_PAD or 0) -- (no narrower than the slice's ends)
		local size = Vector2.new(width, GOAL_TOP + measured.Y + (barred and BAR.Y + 18 or 0) + GOAL_BOTTOM) * s
		note.Size, note.SliceScale = UDim2.fromOffset(size.X, size.Y), 0.33 * s
		-- "Goal" left of the tape; the goal under it, centred; when the tick lands the words slide left to make room.
		title.Position, title.Size, title.TextSize = UDim2.fromOffset(GOAL_PAD * s, 16 * s), UDim2.fromOffset(150 * s, 44 * s), math.floor(34 * s)
		words.Text, words.TextSize = GOALS[step], math.floor(GOAL_WORDS * s)
		slide += ((tickedAt and 1 or 0) - slide) * math.min(1, 12 / 60)
		local left = (width - measured.X) / 2 - slide * (16 + TICK.X) / 2
		words.Position, words.Size = UDim2.fromOffset(left * s, GOAL_TOP * s), UDim2.fromOffset(measured.X * s, measured.Y * s)
		bar.Visible = barred
		if barred then
			filled += ((next and next.share or 1) * 100 - filled) * math.min(1, 6 / 60)
			ChanceBar.set(bar, filled, "rare", "", true)
			bar.Position, barScale.Scale = UDim2.fromOffset((width - BAR.X) / 2 * s, (GOAL_TOP + measured.Y + 12) * s), s
		end
		tick.Visible = tickedAt ~= nil
		tick.Position = UDim2.fromOffset((left + measured.X + 16 + TICK.X / 2) * s, (GOAL_TOP + measured.Y / 2) * s)
		tick.Size = UDim2.fromOffset(TICK.X * s, TICK.Y * s)
		local x, y = ScreenFit.topLeft(gui, size)
		note.Position = UDim2.fromOffset(x + size.X / 2, y + size.Y / 2)
	end)
end

return FirstVisit
