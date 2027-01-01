-- Match Tips (docs/plan/TUTORIAL-PLAN.md "Lesson 5"; Alan OK'd the plan 2026-10-23): a small sticky note the first
-- time something happens in a real match, each tip once per account. The match never pauses: a tip goes after six
-- seconds on screen or on Got it (Space), one at a time, at least 20 seconds apart, so it never nags; only while a
-- round is on (the break has its own cards: Alan 2026-10-23, the tip covered the vote lap's). Tips a finished
-- lesson already taught are skipped. Settings > Match tips turns them off. Seen tips save in `lessons` (Schema.TIPS).
-- Three more help a player who seems lost at the desk in a save's first three matches (LOST below).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local Input = game:GetService("UserInputService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Art = require(Root.Shared.UIAssets)
local Lines = require(Root.Shared.Lines)
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local Options = require(script.Parent.Options)
local FlightState = require(script.Parent.FlightController).state
local Touch = require(script.Parent.TouchControls)
local Zone = require(script.Parent.ControlZone).state
local Gameplay = require(Root.Generated.Gameplay)
local Reactions = require(script.Parent.Reactions)
local FlightRules = require(Root.Shared.FlightRules)
local FirstVisit = require(script.Parent.FirstVisit)
local Hand = require(script.Parent.Hand)
local Tips = {}

local SHOW_SECONDS, GAP_SECONDS, RECENT_SECONDS = 6, 20, 8 -- on screen; between tips; how long an event (a fold, a scrape) stays tip-worthy
local TIP_WORDS, TIP_WIDE, TIP_PAD, TIP_TOP, TIP_BOTTOM = 56, 860, 54, 74, 44 -- at 1080p: letters, widest line, side margins, under the title, bottom
-- Flying, the slim strip (Alan 2026-12-04, his pick: in flight a tip keeps off the view): no title, a smaller tape,
-- tight paper. Its margins and the tape's size (the note's SliceScale) at 1080p.
local SLIM_PAD, SLIM_TOP, SLIM_BOTTOM, SLIM_TAPE = 34, 40, 24, 0.33
local TEAM_NAMES = { ["team:1"] = "Red", ["team:2"] = "Blue" }
-- Hints (docs/plan/FIRST-MINUTES-PLAN.md piece 4, Alan 2026-12-02): a hint goes after 8 s or once done; the enemy hint
-- comes after 10 s with no enemy plane on screen.
local HINT_SECONDS, ENEMY_WAIT = 8, 10
-- A first match before its first takedown (Alan 2026-12-23: one short line at a time): only the tips marked `basic`. How
-- to steer, gone after STEER_SEEN s on screen with STEER_DONE s of steering; then how to shoot, gone after SHOOT_DONE s of
-- shooting; then, with no enemy in plain sight for BASIC_ENEMY s, the way to one (the bare arrow is there from the start: FlightHUD).
-- Lift once, early (Alan 2026-12-29): at LIFT_SHOW of the bar with nobody about, at LIFT_LATE anyway.
local STEER_SEEN, STEER_DONE, SHOOT_DONE, BASIC_ENEMY = 2.5, 1, 1, 1.5
local LIFT_SHOW, LIFT_LATE = 0.75, 0.5
local SECOND_WAIT = 5
-- Tips for a player who seems lost at the desk (Alan 2026-12-18, docs/decisions/2026-12-18-hangar-you-can-look-around.md):
-- shown in a save's first EARLY_MATCHES matches only, each once a match, never saved (`early`). Numbers to tune:
-- seconds parked without flying, taps on nothing within tapWindow seconds, folds in a row in the same plane, seconds
-- parked with a hurt plane.
local EARLY_MATCHES = 3
local GRADUATE_MATCHES = 5 -- out of the beginner rooms, where walls forgive: told so until this many matches
local LOST = { parked = 12, taps = 3, tapWindow = 10, folds = 2 }
local FANS = {} -- the floor fans (the bottom of each column of air, where the fan itself stands)
for _, fan in Gameplay.world.fans do
	if fan.kind == "upward" then table.insert(FANS, Vector3.new(fan.center[1], fan.center[2] - fan.halfsize[2] + 30, fan.center[3])) end
end

local function dayWhen(mode) return function(c) return c.flying and c.mode == mode end end
local function autoFire() return Touch.active() and Root:GetAttribute("AutoFire") ~= false end
local function LOCK_TIP(n)
	return { key = "tipLock" .. n, group = "tipLock", once = true,
		text = "Steer over to the blue diamond, or tap 2: your aim locks there.",
		when = function(c) return c.flying and FlightState.leadPoint2 ~= nil and c.thumbOn >= 1 end }
end
-- Phones (Alan 2026-12-14, 2026-12-15, 2026-12-17): the aim guide helps only a thumb that steers toward the ring, close to
-- it, which nobody guesses. Once a match, after 4 s chasing with the ring in reach and no thumb down, or 3 hard pushes away from
-- one plane in 10 s; learned once it has been used for 3 s after showing, in three matches.
local function THUMB_TIP(n)
	local key = "tipThumb" .. n
	return { key = key, group = "tipThumb", hint = true, once = true, point = "stick",
		text = "Steer toward the orange ring. Get close and it pulls your aim on.",
		when = function(c) return c.thumbOff >= 4 or c.flying and c.fights >= 3 end,
		done = function(c) return c.shownRound.tipThumb == key and c.thumbOn >= 3 end }
end
-- In priority order. when(c) = this tip fits right now; skip = a lesson that already taught it; point = what the
-- arrow points at ("lift" bar or the "zone"), if anything.
-- A hint (hint = true) is shown again (at most every GAP_SECONDS, not held back by other tips) until the player has
-- done(c) the thing once; only then is it saved. Its arrow points at a place in the town (target): on screen at it, off
-- screen from the screen's edge the way to turn. Hints replace the old Lift tip (tipLift, kept in saves).
-- gone(c) = its words are no longer true: it goes at once.
-- early = true (or a number): only while the save has finished fewer matches than EARLY_MATCHES (or that number), never
-- saved. now = true: not held back by the tip before it.
local TIPS = {
	-- The first flight ever (Alan 2026-12-22): nothing outside Training said how to steer, and a phone's stick shows only
	-- under a thumb (so it waits there faintly until one lands: Touch.restStick).
	{ key = "steer", early = 1, basic = true, once = true, now = true, point = "stick", hand = "drag", picture = "steer", text = "Move the mouse to steer.", when = function(c) return c.flying end,
		gone = function(c) return not c.flying or c.shownFor >= STEER_SEEN and c.steeredFor >= STEER_DONE end },
	-- (again every GAP_SECONDS until the first second of shooting)
	{ key = "shoot", early = 1, basic = true, now = true, point = "fire", hand = "hold", picture = "shoot", text = function() return autoFire() and "Aim at the orange ring. Your guns shoot by themselves!" or "Hold left click to shoot." end, when = function(c) return c.flying and c.shownRound.steer ~= nil and c.firedFor < SHOOT_DONE end,
		gone = function(c) return not c.flying or c.shownFor >= 1.5 and c.firedFor >= SHOOT_DONE end },
	-- (the bar glows, the arrow goes to the nearest fan)
	{ key = "liftFirst", early = 1, basic = true, once = true, hint = true, target = "fan", pulse = "lift", text = "Lift keeps you up. Fly through a fan to fill it.",
		when = function(c) return c.flying and c.fan ~= nil and (c.lift < LIFT_SHOW and c.unseenFor >= 1 or c.lift < LIFT_LATE) end,
		gone = function(c) return (c.plane:GetAttribute("Updraft") or 0) > 0 end },
	-- Two kinds of gun aboard (Alan 2026-12-24: on PC people "might not know that you can hold the right click to fire"): said after
	-- SECOND_WAIT s of flying without it, again every GAP_SECONDS, until the second one has been fired once; then never again.
	{ key = "tipSecond", hint = true, point = "second", hand = "hold", picture = "second", text = function(c) return "Hold right click to fire the " .. c.second .. "." end,
		when = function(c) return c.flying and c.second ~= nil and c.withSecond >= SECOND_WAIT end,
		done = function(c) return c.flying and c.second ~= nil and FlightState.firing2 == true end },
	-- Out of the beginner rooms (Alan 2026-12-22): from here a head-on hit ends the plane.
	{ key = "realWalls", early = GRADUATE_MATCHES, once = true, now = true, text = "Walls fold you now. Turn early.", when = function(c)
		return c.flying and c.graduate end, gone = function(c) return not c.flying end },
	{ key = "tipEdge", text = "Stay out there too long and your plane unfolds. Turn back!", when = function(c)
		return c.flying and Lines.is("turnBack", c.plane:GetAttribute("Message") or "") end },
	{ key = "tipRefill", skip = "flight", hint = true, text = "Land at your desk to refill and repair.", target = "home",
		when = function(c) return c.flying and c.home ~= nil and (c.torn or c.lowLift and not c.fanNearer) end,
		done = function(c) return c.state == "LANDING" end },
	{ key = "tipFan", skip = "flight", hint = true, text = "Fly through the fan for Lift.", target = "fan",
		when = function(c) return c.flying and c.lowLift and c.fanNearer end,
		done = function(c) return c.flying and (c.plane:GetAttribute("Updraft") or 0) > 0 end },
	THUMB_TIP(1), THUMB_TIP(2), THUMB_TIP(3),
	-- Phones with two weapon types (Alan 2026-12-15: "it would have to say this in the match tip. Probably a few times"):
	-- the aim guide's switch, in three matches, while the guide is at work (three saved keys; one a match: `group`).
	LOCK_TIP(1), LOCK_TIP(2), LOCK_TIP(3),
	-- Auto-fire is on for everybody (Alan 2026-12-26: "tell them they can turn it off"); told once, after the first match.
	{ key = "tipAuto", text = "Your guns shoot by themselves on target. Turn it off in Settings.", when = function(c) return c.flying and autoFire() and not c.basics end },
	{ key = "tipFold", text = "Folded one! Every fold is points.", when = function(c) return c.recent(c.foldedAt) end },
	{ key = "tipWall", text = "Scrapes tear your paper. Turn early.", when = function(c) return c.flying and c.recent(FlightState.scrapedAt) end },
	{ key = "tipControl", text = "Hold the zone with your team.", point = "zone", when = function(c) return c.flying and c.mode == "CONTROL" end },
	-- The day's modes, in the mode card's words. Paper Grab's and Ink Spill's are already DayStrip's notes, so they have none.
	{ key = "tipHomework", text = "Fly it to your desk!", when = dayWhen("HOMEWORK") },
	{ key = "tipGold", text = "Every takedown, a new plane!", when = dayWhen("GOLD") },
	{ key = "tipLast", text = "Be the last plane flying!", when = dayWhen("LAST") },
	{ key = "tipTeam", text = function(c) return "You're on " .. TEAM_NAMES[c.plane:GetAttribute("Team")] .. ". Blue outlines are your team: fold the orange ones." end,
		when = function(c) return c.flying and c.mode == "TDM" and TEAM_NAMES[c.plane:GetAttribute("Team")] ~= nil end },
	{ key = "tipFfa", text = "Fold enemy planes for points. Most points wins.", when = function(c) return c.flying and c.mode == "FFA" end },
	-- (done = a first fold: by then they know how to find one)
	{ key = "tipEnemy", basic = true, hint = true, text = "Enemy planes are this way!", target = "enemy",
		when = function(c) return c.flying and c.enemy ~= nil and c.unseenFor >= (c.basics and BASIC_ENEMY or ENEMY_WAIT) end,
		done = function(c) return c.foldedAt ~= nil end },
	-- Phones have no Tab (Alan 2026-12-14): the score strip opens the standings. Not after it has been opened once.
	{ key = "tipStandings", text = "Tap the score at the top to see the standings.", point = "score",
		when = function(c) return c.flying and Touch.active() and not Root:GetAttribute("StandingsOpen") end },
	{ key = "lostTaps", early = true, once = true, when = function(c) return c.state == "DESK" and c.emptyTaps >= LOST.taps end,
		text = function() return Touch.active() and "Tap your plane to fly. Tap the mechanic to change it." or "Click your plane to fly. Click the mechanic to change it." end },
	{ key = "lostFolds", early = true, once = true, text = "Folded again? The mechanic has other planes to try.",
		when = function(c) return c.state == "DESK" and c.foldsSame >= LOST.folds and not FirstVisit.firstMatch end },
	{ key = "lostParked", basic = true, early = true, once = true, point = "plane", when = function(c) return c.state == "DESK" and c.parkedFor >= LOST.parked end,
		text = function() return Touch.active() and "Tap or flick your plane to fly." or "Click or flick your plane to fly." end },
	{ key = "tipDesk", skip = "flight", text = function() -- (no LAUNCH or Pit stop button since 2026-12-18: the plane and the toy mechanic)
			return game:GetService("UserInputService").PreferredInput == Enum.PreferredInput.Gamepad and "Your desk: Y changes your plane, A flies."
				or "Your desk: the mechanic changes your plane. Flick your plane to fly."
		end, when = function(c) return c.state == "DESK" end },
}

function Tips.start(getPlane)
	local player = Players.LocalPlayer
	local myId = tostring(player.UserId)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "MatchTips", true, false, 6, false
	gui.Parent = player:WaitForChild("PlayerGui")
	-- The tutorial's sticky note: "Match tip" left of the tape, the tip under it. Just under the match strip, clear of the
	-- middle of the view. Restyled 2026-12-03 (Alan: yes to the reviewer's notes): centred, one size for every tip (the paper grows round them, never the words shrinking), and no Got it button:
	-- a tap on the note or the Got it key still closes it, else it goes by itself.
	local note = Instance.new("ImageButton")
	note.Name, note.Image, note.BackgroundTransparency, note.AutoButtonColor = "Note", Art.ingame.stickyWide, 1, false
	note.ScaleType, note.SliceCenter, note.SliceScale = Enum.ScaleType.Slice, Rect.new(760, 120, 880, 280), 0.5 -- (the tape keeps its size: only plain paper right of it stretches)
	note.AnchorPoint, note.Position, note.Size, note.Rotation, note.Parent = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 130), UDim2.fromOffset(600, 212), 1, gui
	local scale = Instance.new("UIScale")
	scale.Parent = note
	-- Under the match strip, between the corner pieces (Alan 2026-12-04: never over other pieces, the kill feed too):
	-- its words rewrap to the free width, the paper grows down, the letters keep their size.
	ScreenFit.inColumn(note, 5)
	local title = PaperUI.loud(PaperUI.words(note, "Title", "Match tip", TIP_PAD, 22, 260, 44, 32))
	title.TextColor3 = Color3.fromRGB(150, 60, 40)
	-- Dark letters with a white edge (Alan 2026-12-04: white on the yellow note looked bad).
	local words = PaperUI.loud(PaperUI.words(note, "Text", "", TIP_PAD, TIP_TOP, 560, 80, TIP_WORDS))
	words.TextXAlignment, words.TextWrapped = Enum.TextXAlignment.Center, true
	-- Each tip's words measured once at TIP_WORDS for each wrap width (in steps of 40), a guess until the measure comes back.
	local measured = {}
	local function measure(text, width)
		local key = text .. "|" .. width
		if not measured[key] then
			measured[key] = Vector2.new(math.min(#text * TIP_WORDS * 0.5, width), TIP_WORDS * 1.35 * math.ceil(#text * TIP_WORDS * 0.5 / width))
			task.spawn(function()
				local params = Instance.new("GetTextBoundsParams")
				params.Text, params.Font, params.Size, params.Width = text, PaperUI.font, TIP_WORDS, width
				local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
				if ok then measured[key] = bounds end
			end)
		end
		return measured[key]
	end
	local current, shownFor, lastEnded = nil, 0, -math.huge
	note.Activated:Connect(function() shownFor = math.huge end)
	-- A hint's arrow is the first visit's size with a soft dark edge behind it (it must show on a light wall or a yellow
	-- tower), and the lessons' crayon ring breathes round the thing when it's on screen.
	local halo = PaperUI.image(gui, "ArrowEdge", Art.tutorial.arrow, 0, 0, 150, 94)
	halo.ImageColor3, halo.ImageTransparency, halo.ZIndex = Color3.new(0, 0, 0), 0.3, 1
	local ring = PaperUI.image(gui, "Ring", Art.tutorial.frameRing, 0, 0, 10, 10)
	local arrow = PaperUI.image(gui, "Arrow", Art.tutorial.arrow, 0, 0, 120, 75)
	arrow.ZIndex = 2
	local glow = PaperUI.image(gui, "BarGlow", Art.tutorial.frameBox, 0, 0, 10, 10) -- round a HUD bar the tip is about, as in the lessons
	glow.ScaleType, glow.SliceCenter = Enum.ScaleType.Slice, Rect.new(64, 64, 448, 192)
	-- The hand (Hand): on a touch screen on the stick or the button itself; with a mouse, on a mouse drawn on the note, and beside it for
	-- steering a little plane that leans with it.
	local hand = Hand.new(gui, 6)
	local lesson, teach = Hand.lesson(note)
	local arrowScale, haloScale = Instance.new("UIScale"), Instance.new("UIScale")
	arrowScale.Parent, haloScale.Parent = arrow, halo
	local dodge = ScreenFit.dodger(note) -- out of the fight's way (Alan 2026-10-28)

	local lessons, profileLoaded, seen = {}, false, {}
	local matches = math.huge -- matches this save has finished (the lost-player tips stop at EARLY_MATCHES)
	Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(profile)
		if type(profile) == "table" and type(profile.lessons) == "table" then profileLoaded, lessons = true, profile.lessons end
		if type(profile) == "table" and type(profile.statistics) == "table" and type(profile.statistics.matches) == "number" then matches = profile.statistics.matches end
	end)
	local foldedAt
	-- The lost-player tips' counts: at the desk now; seconds parked, and parked hurt; when each tap on nothing landed;
	-- the plane you were last folded in and how many times in a row.
	local atDesk, parkedFor, taps, foldClass, foldsSame = false, 0, {}, nil, 0
	-- Which once-a-match hint showed this round, by group (cleared between rounds), and the thumb tip's two clocks: seconds
	-- in a row the chased plane's orange ring sat in the aim guide's reach with no thumb on the stick, and with one not
	-- pushing away. `fights`: the hard pushes away from one plane in the last 10 s (FlightState.push), newest last.
	local shownRound, thumbOff, thumbOn, fights = {}, 0, 0, {}
	local withSecond = 0 -- seconds in the air with a second kind of gun, this flight
	local steeredFor, firedFor = 0, 0 -- seconds of steering and of shooting, this visit (the first match's two lines)
	-- Dev "tips again" button (FlightHUD's dev panel): every tip and hint shows again this session, seen or not.
	Root:GetAttributeChangedSignal("DevTipsAgain"):Connect(function() seen, foldedAt = {}, nil; table.clear(shownRound) end)
	local snapshot = {}
	Root:WaitForChild("RoundView").OnClientEvent:Connect(function(s) if type(s) == "table" then snapshot = s end end)
	local planes = workspace:WaitForChild("Planes")
	local home, lastSeen, lastShown = nil, os.clock(), {} -- where the plane sat at its desk; an enemy last on screen; each hint last shown
	Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
		for _, event in ipairs(events) do
			if event.kind == "death" and event.killerId == myId and event.victimId ~= myId and not event.practice then foldedAt = os.clock() end
			if event.kind == "death" and event.victimId == myId and not event.practice then
				local class = player:GetAttribute("SelectedClass")
				foldClass, foldsSame = class, class == foldClass and foldsSame + 1 or 1
			end
		end
	end)
	Input.InputBegan:Connect(function(input, processed)
		if not processed and current and gui.Enabled and input.KeyCode == Options.keys.gotIt then shownFor = math.huge end
		-- A click or tap at the desk that no button took (the plane and the mechanic are buttons).
		if not processed and atDesk and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			table.insert(taps, os.clock())
		end
	end)

	local function recent(at) return at ~= nil and os.clock() - at < RECENT_SECONDS end
	-- The box (screen pixels) the arrow points at, or nil.
	local function pointAt(what)
		if what == "zone" and Zone.zone then
			local centre = Zone.zone.center
			local point, onScreen = workspace.CurrentCamera:WorldToViewportPoint(Vector3.new(centre[1], centre[2], centre[3]))
			if onScreen then return Vector2.new(point.X, point.Y), Vector2.new(point.X, point.Y) end
		elseif Touch.active() and (what == "stick" or what == "fire" and autoFire()) then
			-- Where a left thumb rests (the stick appears under it, anywhere on the left half: TouchControls).
			local at = gui.AbsoluteSize * Vector2.new(0.18, 0.72)
			return at - Vector2.new(50, 50), at + Vector2.new(50, 50)
		elseif what == "second" and not Touch.active() then -- the mouse on its row, bottom right
			local hud = player.PlayerGui:FindFirstChild("FlightHUD")
			local row = hud and hud.Enabled and hud:FindFirstChild("RightKey", true)
			if row and row.Visible then
				local low = row.AbsolutePosition - gui.AbsolutePosition
				return low, low + row.AbsoluteSize
			end
		elseif (what == "fire" or what == "second") and Touch.active() then
			local controls = player.PlayerGui:FindFirstChild("TouchControls")
			local button = controls and controls.Enabled and controls:FindFirstChild(what == "fire" and "Fire" or "Fire2")
			if button then
				local low = button.AbsolutePosition - gui.AbsolutePosition
				return low, low + button.AbsoluteSize
			end
		elseif what == "score" then
			local info = player.PlayerGui:FindFirstChild("MatchInfo")
			local strip = info and info.Enabled and info:FindFirstChild("Round", true)
			if strip and strip.Visible then
				local low = strip.AbsolutePosition - gui.AbsolutePosition
				local paper = info:FindFirstChild("TapStandings", true) -- (its "Tap for standings" paper too: the arrow ends under it)
				local tall = paper and paper.Visible and paper.AbsolutePosition.Y + paper.AbsoluteSize.Y - strip.AbsolutePosition.Y or strip.AbsoluteSize.Y
				return low, low + Vector2.new(strip.AbsoluteSize.X, tall)
			end
		elseif what == "plane" then -- the desk's plane (its tap area)
			local hangar = player.PlayerGui:FindFirstChild("DeskHangar")
			local piece = hangar and hangar.Enabled and hangar:FindFirstChild("Launch", true)
			if piece and piece.Visible and piece.AbsoluteSize.X > 0 then
				local low = piece.AbsolutePosition - gui.AbsolutePosition
				return low, low + piece.AbsoluteSize
			end
		elseif what == "lift" then
			local hud = player.PlayerGui:FindFirstChild("FlightHUD")
			local strip -- (a PC's and a touch screen's bars both have one: the one showing)
			for _, item in hud and hud.Enabled and hud:GetDescendants() or {} do
				if item.Name == "LiftStrip" and item.Parent.Visible then strip = item end
			end
			if strip then
				local low = strip.AbsolutePosition - gui.AbsolutePosition
				return low, low + strip.AbsoluteSize
			end
		end
		return nil
	end
	-- A hint's place in the town, by its target.
	-- How big each kind of place is (studs across, about), so the ring circles all of it on screen.
	local ACROSS = { fan = 170, home = 220, enemy = 40 }
	local function targetOf(c, what)
		return what == "home" and c.home or what == "fan" and c.fan or what == "enemy" and c.enemy or nil
	end
	-- Off screen: the arrow at the screen's edge, pointing the way to turn (the side the place is on, seen from the camera).
	local function edgeArrow(world, s)
		local rel = workspace.CurrentCamera.CFrame:PointToObjectSpace(world)
		local way = Vector2.new(rel.X, -rel.Y)
		way = way.Magnitude > 1e-3 and way.Unit or Vector2.new(0, 1)
		-- At the screen's edge, out of the corners where the flight HUD sits (the menu and kill feed up top, Lift and
		-- Health and the weapons along the bottom): the sides' middle band, the bottom's middle third, and for "up" under
		-- the match tip's note.
		local screen = gui.AbsoluteSize
		local middle = screen / 2
		local x0, x1, y0, y1 = 80 * s, screen.X - 80 * s, screen.Y * 0.33, screen.Y - 70 * s
		local reach = math.min(way.X > 1e-3 and (x1 - middle.X) / way.X or way.X < -1e-3 and (x0 - middle.X) / way.X or math.huge,
			way.Y > 1e-3 and (y1 - middle.Y) / way.Y or way.Y < -1e-3 and (y0 - middle.Y) / way.Y or math.huge)
		local at = middle + way * reach
		if at.X <= x0 + 1 or at.X >= x1 - 1 then at = Vector2.new(at.X, math.clamp(at.Y, y0, screen.Y * 0.7))
		else at = Vector2.new(math.clamp(at.X, screen.X / 3, screen.X * 2 / 3), at.Y) end
		arrow.Position, arrow.Rotation = UDim2.fromOffset(at.X, at.Y), math.deg(math.atan2(way.Y, way.X))
	end

	local waited, moved = 0, 0 -- seconds since the last look; of those, how long the mouse was moving
	RunService.RenderStepped:Connect(function(dt)
		-- Until a tip shows, ten looks a second are enough (every frame it cost as much as a third of the flight screen, 2026-12-26).
		waited += dt
		if Input:GetMouseDelta().Magnitude > 0 then moved += dt end
		if not current and waited < 0.1 then return end
		dt, waited = waited, 0
		local mouse = moved
		moved = 0
		local plane = getPlane()
		-- Your desk: where your plane sits before LAUNCH (every plane starts there; noted even while tips are hidden).
		if plane and plane.Parent and plane:GetAttribute("State") == "DESK" and plane.PrimaryPart then home = plane.PrimaryPart.Position end
		-- A real match only: not the Range, a lesson, the tutorial's own room, a menu, photo mode or the winners' show.
		local inMatch = plane ~= nil and plane.Parent ~= nil and player:GetAttribute("InMatch") == true and plane:GetAttribute("Pinned") == nil
			and not Root:GetAttribute("TutorialOpen") and not Root:GetAttribute("TutorialRoom")
		-- (and not over the tutorial's own questions, "Leave this match?")
		local tutorial = player.PlayerGui:FindFirstChild("Tutorial")
		local asking = tutorial ~= nil and tutorial:FindFirstChild("Ask") ~= nil and tutorial.Ask.Visible
		local guided = player.PlayerGui:FindFirstChild("FirstVisit") -- (a first visit's arrows at the desk say it already)
		asking = asking or guided ~= nil and guided.Enabled
		local foldCam = player.PlayerGui:FindFirstChild("FoldCam") -- (its box says what happens next; no tip over the shot)
		local hidden = not inMatch or asking or (snapshot.phase ~= "ACTIVE" and snapshot.phase ~= nil) or Root:GetAttribute("OverlayOpen") or Root:GetAttribute("OneLitThing") or Root:GetAttribute("PhotoMode") or Root:GetAttribute("Cutscene")
			or foldCam ~= nil and foldCam.Enabled or Reactions.overTip() or Root:GetAttribute("NoticeUp") or Root:GetAttribute("DayNote")
			or Root:GetAttribute("Duel") and plane:GetAttribute("State") == "DESK" -- (between a duel's rounds its board is there, and Ready starts you, not a flick)
			or player.PlayerGui:FindFirstChild("ModeCard") ~= nil -- (a day's mode's card has the middle of the screen)
		if snapshot.phase ~= nil and snapshot.phase ~= "ACTIVE" then table.clear(shownRound); foldClass, foldsSame = nil, 0 end
		if hidden or Root:GetAttribute("MatchTips") == false or not profileLoaded then
			hand.hide(); teach(nil); Touch.shown.tip = nil
			FlightState.firstFight, FlightState.tipArrow = nil, nil
			gui.Enabled, lastSeen, thumbOff, thumbOn, atDesk, parkedFor = false, os.clock(), 0, 0, false, 0
			return
		end
		local state = plane:GetAttribute("State")
		local now, body, camera = os.clock(), plane.PrimaryPart, workspace.CurrentCamera
		atDesk = state == "DESK"
		parkedFor = atDesk and parkedFor + dt or 0
		if not atDesk then table.clear(taps) end
		while taps[1] and now - taps[1] > LOST.tapWindow do table.remove(taps, 1) end
		local c = { plane = plane, state = state, flying = state == "FLYING", mode = snapshot.mode, phase = snapshot.phase, foldedAt = foldedAt, recent = recent }
		-- What the hints need: your desk, Lift and paper, the nearest fan and enemy.
		c.home = home
		c.lift = (plane:GetAttribute("Lift") or 1) / (plane:GetAttribute("LiftMax") or 90)
		c.lowLift = c.lift < 0.25
		c.torn = (plane:GetAttribute("Health") or 0) < (plane:GetAttribute("OriginalHealth") or 1) * 0.3 -- (the HUD's red edge)
		if body then
			local best = math.huge
			for _, at in FANS do
				if (at - body.Position).Magnitude < best then c.fan, best = at, (at - body.Position).Magnitude end
			end
			c.fanNearer = c.fan ~= nil and (home == nil or best < (home - body.Position).Magnitude) -- (else the desk)
			local team, seenOne = plane:GetAttribute("Team") or "", false
			best = math.huge
			for _, other in planes:GetChildren() do
				local part = other ~= plane and other:GetAttribute("State") == "FLYING" and (team == "" or other:GetAttribute("Team") ~= team) and other.PrimaryPart
				if part then
					local _, onScreen = camera:WorldToViewportPoint(part.Position)
					seenOne = seenOne or onScreen
					if (part.Position - body.Position).Magnitude < best then c.enemy, best = part.Position, (part.Position - body.Position).Magnitude end
				end
			end
			if seenOne or not c.flying then lastSeen = now end -- ponytail: on screen counts as seen, even behind a wall
		end
		c.basics = matches < 1 and foldedAt == nil and player:GetAttribute("NewPilot") == true
		c.unseenFor = now - (c.basics and FlightState.plainAt or lastSeen)
		FlightState.firstFight = c.basics
		c.graduate = not FlightRules.forgivingRoom() and player:GetAttribute("PilotBeginner") == false
		if Touch.restStick == nil and c.flying and matches < 1 then Touch.restStick = true end
		local inReach = false
		if c.flying and body and Touch.active() and FlightState.leadPoint and Root:GetAttribute("AimGuide") ~= false then
			local to = FlightState.leadPoint - body.Position
			inReach = to.Magnitude > 1 and to.Magnitude <= Gameplay.combat.touch_assist_max_range_studs
				and body.CFrame.LookVector:Dot(to.Unit) > math.cos(math.rad(Gameplay.combat.touch_guide_keep_deg))
		end
		local steering = Touch.steering or RunService:IsStudio() and typeof(Root:GetAttribute("DevStick")) == "Vector2" -- (DevStick: FlightController)
		if c.flying then steeredFor += steering and dt or not Touch.active() and mouse or 0 end
		if c.flying and FlightState.firing then firedFor += dt end
		c.steeredFor, c.firedFor, c.shownFor = steeredFor, firedFor, shownFor
		local second = plane:GetAttribute("AlternateName")
		c.second = second ~= "None" and second or nil
		withSecond = c.flying and withSecond + dt or 0
		c.withSecond = withSecond
		thumbOff = inReach and not steering and thumbOff + dt or 0
		thumbOn = inReach and steering and thumbOn + dt or 0
		local push = FlightState.push
		if push and push ~= fights[#fights] and now - push.at < 1 then
			if #fights > 0 and fights[#fights].plane ~= push.plane then table.clear(fights) end
			table.insert(fights, push)
			thumbOn = math.min(thumbOn, 0)
		end
		while fights[1] and now - fights[1].at > 10 do table.remove(fights, 1) end
		c.thumbOff, c.thumbOn, c.fights, c.shownRound = thumbOff, thumbOn, #fights, shownRound
		c.parkedFor, c.emptyTaps, c.foldsSame = parkedFor, #taps, foldsSame
		local known = Root:GetAttribute("DevTipsAgain") and {} or lessons
		-- A hint whose thing is done is saved, and goes if it's showing.
		for _, tip in TIPS do
			if tip.done and not seen[tip.key] and known[tip.key] ~= true and tip.done(c) then
				seen[tip.key] = true
				Root.RoundAction:FireServer("lessonDone", tip.key)
			end
		end
		-- (a hint also goes the moment your plane stops flying: no arrow to your desk over the fold cam)
		if current and (shownFor >= (current.hint and HINT_SECONDS or SHOW_SECONDS) or current.hint and (seen[current.key] or not c.flying)
			or current.gone and current.gone(c)) then
			lastShown[current.key], current, lastEnded = now, nil, now
		end
		if not current then
			for _, tip in TIPS do
				if c.basics and not tip.basic then continue end
				local ready = if tip.hint or tip.now then now - (lastShown[tip.key] or -math.huge) >= GAP_SECONDS else now - lastEnded >= GAP_SECONDS
				if ready and not seen[tip.key] and known[tip.key] ~= true and not (tip.skip and known[tip.skip] == true) and not (tip.once and shownRound[tip.group or tip.key])
					and not (tip.early and matches >= (tip.early == true and EARLY_MATCHES or tip.early)) and tip.when(c) then
					current, shownFor = tip, 0
					shownRound[tip.group or tip.key] = tip.key
					thumbOn = -2 -- (the thumb tip: time to read it before using the guide counts)
					words.Text = type(tip.text) == "function" and tip.text(c) or tip.text
					if tip.early then table.clear(taps) -- (never saved: once a match, by shownRound)
					elseif not tip.hint then
						seen[tip.key] = true
						Root.RoundAction:FireServer("lessonDone", tip.key)
					end
					break
				end
			end
		end
		gui.Enabled = current ~= nil
		FlightState.tipArrow = current ~= nil and current.target ~= nil -- (one arrow at a time: the enemy one in FlightHUD waits)
		FirstVisit.teaching = c.basics and (shownRound.steer == nil or firedFor < SHOOT_DONE and c.flying) -- (the goal note waits)
		if not current then hand.hide(); teach(nil); Touch.shown.tip = nil; return end
		shownFor += dt
		-- Last in the top middle's column (ScreenFit): under the match strip and any news, warning or lock note (a bit
		-- smaller on a phone: Alan 2026-10-24).
		local s = ScreenFit.scale(ScreenFit.NOTE) * (ScreenFit.kind() == "phone" and 0.85 or 1)
		-- The paper round the words: as wide as the widest line (and the title), as tall as the lines. The words wrap at
		-- the free width between the corner pieces (never narrower than the plain paper beside the tape).
		local slim = c.flying
		local pad, top, bottom = if slim then SLIM_PAD else TIP_PAD, if slim then SLIM_TOP else TIP_TOP, if slim then SLIM_BOTTOM else TIP_BOTTOM
		local _, _, _, room = ScreenFit.place(note, s)
		local shows = not Touch.active() and current.picture or nil
		local extra = shows and Hand.WIDE[shows] or 0 -- the pictures' room, left of the words
		local wrap = math.clamp(math.floor((room / s - pad * 2 - 12 - extra) / 40) * 40, 320, TIP_WIDE)
		local bounds = measure(words.Text, wrap)
		local wide = math.max(bounds.X + 12, if slim then 240 else 300)
		title.Visible, note.SliceScale = not slim, if slim then SLIM_TAPE else 0.5
		local tall = math.max(bounds.Y, shows and Hand.TALL or 0)
		note.Size = UDim2.fromOffset(wide + extra + pad * 2, top + tall + bottom)
		words.Position, words.Size = UDim2.fromOffset(pad + extra, top + (tall - bounds.Y) / 2), UDim2.fromOffset(wide, bounds.Y)
		lesson.Position = UDim2.fromOffset(pad, top + (tall - Hand.TALL) / 2)
		teach(shows)
		local x, y, fit = ScreenFit.place(note, s)
		y += 18 * s -- (clear air under the match strip and its tape)
		local low, high = nil, nil
		if current.point then low, high = pointAt(current.point) end
		local target = current.target and targetOf(c, current.target)
		local offScreen = false
		ring.Visible = false
		local barLow, barHigh
		if current.pulse then barLow, barHigh = pointAt(current.pulse) end
		glow.Visible = barLow ~= nil
		if barLow then
			local grow = 8 + (math.sin(now * 6) + 1) * 5
			glow.Position, glow.Size = UDim2.fromOffset((barLow.X + barHigh.X) / 2, (barLow.Y + barHigh.Y) / 2), UDim2.fromOffset(barHigh.X - barLow.X + grow * 2, barHigh.Y - barLow.Y + grow * 2)
			glow.SliceScale = 0.45 * s
		end
		if target then
			local point, onScreen = camera:WorldToViewportPoint(target)
			local box = Vector2.new(55, 55) * s
			if onScreen then
				-- (as big as the thing looks from here: never smaller than the lessons' ring, never most of the screen)
				local edge = camera:WorldToViewportPoint(target + camera.CFrame.RightVector * ACROSS[current.target] / 2)
				local across = math.clamp((Vector2.new(edge.X, edge.Y) - Vector2.new(point.X, point.Y)).Magnitude * 2.3, 110 * s, gui.AbsoluteSize.Y * 0.5)
				box = Vector2.new(across, across) / 2
				low, high = Vector2.new(point.X, point.Y) - box, Vector2.new(point.X, point.Y) + box
				local round = across * (1 + 0.06 * math.sin(now * 5.5))
				ring.Visible, ring.Position, ring.Size = true, UDim2.fromOffset(point.X, point.Y), UDim2.fromOffset(round, round)
			else
				offScreen = true
			end
		end
		local boxes = c.flying and ScreenFit.matters(plane) or {} -- at the desk it stays home (its buttons)
		table.insert(boxes, { low, high })
		local size = Vector2.new(note.Size.X.Offset, note.Size.Y.Offset) * s
		local px, py, turn, spot, f = dodge(Vector2.new(gui.AbsoluteSize.X / 2 + x, y), function(at) return size * (at == "home" and fit or 1) end, current.key, boxes, 1, dt)
		scale.Scale, arrowScale.Scale = s * (spot == "home" and fit or f), s
		note.Position, note.Rotation = UDim2.fromOffset(px, py), turn
		local handed = Touch.active() and current.hand and low ~= nil
		arrow.Visible = (low ~= nil or offScreen) and not handed
		if handed then
			-- Guns that shoot by themselves: the thumb steers, so the hand shows that again, not a press on FIRE.
			local reach = (high.X - low.X) * 0.45
			local kind = current.key == "shoot" and autoFire() and "drag" or current.hand
			if kind == "drag" and Touch.steering then hand.hide() -- (their own thumb is there now)
			else
				local _, way = hand.show(kind, (low + high) / 2, 230 * s, reach)
				Touch.shown.tip = way * reach
			end
		else hand.hide() end
		arrow.Size = current.hint and UDim2.fromOffset(150, 94) or UDim2.fromOffset(120, 75)
		local from = note.AbsolutePosition - gui.AbsolutePosition + note.AbsoluteSize / 2
		if low and current.point == "second" and not Touch.active() then from = Vector2.new(low.X - 400, (low.Y + high.Y) / 2) end -- (level, so the first gun's mouse above it shows)
		if low then PaperUI.pointArrow(arrow, from, low, high, s)
		elseif offScreen then edgeArrow(target, s) end
		if current.hint and arrow.Visible then -- (a hint's arrow nudges the way it points, like the first visit's)
			local way = math.rad(arrow.Rotation)
			local nudge = Vector2.new(math.cos(way), math.sin(way)) * (8 * s * math.sin(now * 6))
			arrow.Position += UDim2.fromOffset(nudge.X, nudge.Y)
		end
		halo.Visible = current.hint == true and arrow.Visible
		halo.Position, halo.Rotation, halo.Size, haloScale.Scale = arrow.Position, arrow.Rotation, UDim2.fromOffset(150 * 1.14, 94 * 1.2), s
	end)
end

return Tips
