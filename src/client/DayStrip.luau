-- A special mode on the match's pencil strip (FlightHUD; pictures .planning/beta-05/06 and 20 to 24): its own icons and numbers in
-- place of the usual line, the short note under the strip, and the mode's card as it begins. Nothing runs on other days.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local LastPlane = require(Root.Shared.LastPlaneRules)
local World = require(Root.Generated.Gameplay).world
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local DayState = require(script.Parent.DayState)
local ModeCard = require(script.Parent.ModeCard)
local dress = require(script.Parent.TornPaper).dress

local DayStrip = { State = DayState, NAMES = { CONTROL = "AIRSPACE", FFA = "FREE-FOR-ALL", TDM = "TEAM DOGFIGHT",
	GRAB = "PAPER GRAB", INK = "INK SPILL", HOMEWORK = "HOMEWORK TURN-IN", GOLD = "GOLD RUSH", LAST = "LAST PLANE FLYING", BLIMP = "BLIMP BATTLE" } }

local NOTE_SECONDS = 2.5
local WRONG_SECONDS = 2 -- carrying the homework away from your fort this long: "Wrong way!"
local NOTES = { ["Wrong way!"] = "wrong", ["Into the light!"] = "light", ["The dark is coming!"] = "light soon" }
local NEAR_BALL = 250 -- studs: "Collect the paper!" ponytail: picked without a Play, tune there
local ICON, TEXT = 64, 48
local TEAM = { ["team:1"] = "red", ["team:2"] = "blue" }
local RED, BLUE, GOLD = Color3.fromRGB(214, 48, 48), Color3.fromRGB(40, 80, 208), Color3.fromRGB(255, 196, 30)

local frame, note, noteWords, noteBulb, noteArrow, relay
local built, items, update, total -- the mode drawn, its pieces left to right, what writes them, their width
local live, loop, cardMode = false, nil, nil
local said, saidRound, noteUntil, noteKey, carried, wasGold = {}, nil, 0, nil, nil, false
local away, red = nil, false -- since when it flies the wrong way; is the note on red paper

local function on() return live and DayState.view ~= nil and update ~= nil end
function DayStrip.width() return on() and total or nil end

local function measured(label)
	local k = label.AbsoluteSize.Y > 0 and label.Size.Y.Offset / label.AbsoluteSize.Y or 1
	return math.ceil(label.TextBounds.X * k)
end

local function arrange()
	local gap = PaperUI.isPhone() and 18 or 28
	local sum = -gap
	for _, item in items do sum += item.Size.X.Offset + gap end
	local x = -sum / 2
	for _, item in items do
		item.Position = UDim2.new(0.5, x, 0.5, 0)
		x += item.Size.X.Offset + gap
	end
	total = sum
	if relay then relay() end
end

-- A piece of the strip, w wide.
local function add(w, piece)
	if not piece then
		piece = Instance.new("Frame")
		piece.BackgroundTransparency, piece.ZIndex = 1, 5
	end
	piece.AnchorPoint, piece.Size, piece.Parent = Vector2.new(0, 0.5), UDim2.fromOffset(w, piece.Size.Y.Offset > 0 and piece.Size.Y.Offset or ICON), frame
	table.insert(items, piece)
	return piece
end
local function icon(key, color) return add(ICON, ModeCard.icon(frame, key, ICON, color)) end
local function words(parent, w, h, size)
	local label = PaperUI.blackOutline(PaperUI.words(parent, "Words", "", 0, 0, w, h, size))
	label.AnchorPoint, label.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	label.TextXAlignment, label.ZIndex = Enum.TextXAlignment.Center, 5
	label.TextColor3 = Color3.new(1, 1, 1) -- (white with the black edge: black on black smudged)
	return label
end
-- A number in a slot that never changes width (the digits differ: the pencil would resize every second).
local function slot(w) return words(add(w), w, ICON, TEXT) end
-- Words as wide as they are (a name).
local function free()
	local item = add(10)
	local label = words(item, 420, ICON, TEXT)
	label:GetPropertyChangedSignal("TextBounds"):Connect(function()
		local w = measured(label)
		if item.Parent and w ~= item.Size.X.Offset then item.Size = UDim2.fromOffset(w, ICON); arrange() end
	end)
	return label
end
local shown = {} -- label -> the value it was written from, so a string is built only on a change
local function write(label, value, format)
	if shown[label] == value then return end
	shown[label] = value
	label.Text = format and format(value) or tostring(value)
end
local function clock(seconds) return string.format("%d:%02d", seconds // 60, seconds % 60) end
local function tick(label, at) write(label, math.ceil(DayState.left(at)), clock) end

local function dots(count, color)
	local list, last = {}, nil
	for i = 1, count do
		local item = add(44)
		local full, empty = ModeCard.icon(item, "dotFull", 44, color), ModeCard.icon(item, "dotEmpty", 44)
		for _, piece in { full, empty } do piece.AnchorPoint, piece.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5) end
		list[i] = { full = full, empty = empty, pop = Instance.new("UIScale", full) }
	end
	return function(round)
		if round == last then return end
		last = round
		for i, dot in list do
			dot.full.Visible, dot.empty.Visible = i <= round, i > round
			if i == round then
				dot.pop.Scale = 1.6
				TweenService:Create(dot.pop, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
			end
		end
	end
end

local function cut(name)
	local at = utf8.offset(name, 13)
	return at and name:sub(1, at - 1) or name
end

local BUILD = {}
function BUILD.GRAB()
	icon("ballRed")
	local red, time, blue = slot(80), slot(120), slot(80)
	icon("ballBlue")
	return function(view) write(red, view.red); tick(time, view.endsAt); write(blue, view.blue) end
end
function BUILD.INK()
	icon("inkPlane")
	local clean, time = slot(56), slot(120)
	local rounds = dots(2)
	return function(view)
		write(clean, view.clean)
		tick(time, view.phase == "ROUND" and view.endsAt)
		rounds(view.round)
	end
end
function BUILD.HOMEWORK()
	icon("flagRed")
	local red = slot(56)
	local middle = add(210)
	middle.Size = UDim2.fromOffset(210, ICON + 20)
	local time = words(middle, 230, 52, 42)
	time.Position = UDim2.new(0.5, 0, 0, 24)
	local sheet = ModeCard.icon(middle, "aPlus", 48)
	sheet.Position = UDim2.fromOffset(81, 40)
	-- The frame round the sheet says who carries it.
	local holds = Instance.new("Frame")
	holds.BackgroundTransparency, holds.Position, holds.Size, holds.ZIndex, holds.Parent = 1, UDim2.fromOffset(79, 48), UDim2.fromOffset(52, 32), 6, middle
	local edge = Instance.new("UIStroke")
	edge.Thickness, edge.Parent = 4, holds
	local blue = slot(56)
	icon("flagBlue")
	return function(view)
		write(red, view.red); write(blue, view.blue)
		if view.overtime then write(time, "NEXT WINS") else tick(time, view.endsAt) end
		local team = view.state == "CARRIED" and view.team or nil
		holds.Visible = team ~= nil
		if team then edge.Color = team == "red" and RED or BLUE end
	end
end
function BUILD.GOLD()
	icon("crown")
	local first = free()
	local bar = add(6)
	bar.Size, bar.BackgroundTransparency, bar.BackgroundColor3, bar.BorderSizePixel = UDim2.fromOffset(6, ICON), 0, Color3.fromRGB(120, 72, 30), 0
	local mine = free()
	return function(view)
		-- (on the first plane nobody leads yet)
		write(first, view.leader and ((view.score or 0) <= 1 and "Best" or cut(DayState.name(view.leader))) .. " " .. view.score or "")
		write(mine, view.points and view.points[DayState.me] or 0, function(n) return "You " .. n end)
	end
end
function BUILD.LAST()
	icon("planeWhite")
	local left = slot(56)
	icon("bulb")
	local time = slot(110)
	local rounds = dots(LastPlane.NUMBERS.rounds, GOLD)
	return function(view)
		write(left, view.left)
		tick(time, view.stepAt)
		rounds(view.round)
	end
end

function BUILD.BLIMP()
	icon("blimp")
	-- What is left of it: the balloon or the propellers, whichever is nearer to bringing it down.
	local bar = add(300)
	local edge = Instance.new("Frame")
	edge.AnchorPoint, edge.Position, edge.Size, edge.ZIndex = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(300, 30), 5
	edge.BackgroundColor3, edge.BorderSizePixel, edge.Parent = Color3.fromRGB(70, 46, 30), 0, bar
	local line = Instance.new("UIStroke", edge)
	line.Thickness, line.Color = 4, PaperUI.INK
	local fill = Instance.new("Frame", edge)
	fill.BorderSizePixel, fill.ZIndex, fill.BackgroundColor3 = 0, 6, Color3.fromRGB(190, 80, 225)
	local time = slot(120)
	return function(view)
		local left = math.min(view.health.balloon or 1, 1 - view.lost)
		if shown[fill] ~= left then
			shown[fill] = left
			fill.Size = UDim2.fromScale(left, 1)
		end
		tick(time, view.endsAt)
	end
end

local function build(mode)
	if mode == built then return end
	built, update, total = mode, nil, nil
	for _, item in items or {} do item:Destroy() end
	items, shown = {}, {}
	if not BUILD[mode] then return end
	update = BUILD[mode]()
	arrange()
end

-- The note's paper, as wide as what is on it.
local function fitNote()
	local high = noteWords.TextSize + 34
	local bulb, arrow = noteBulb.Visible and 70 or 0, noteArrow.Visible and 70 or 0
	local wide = measured(noteWords) + 76 + bulb + arrow
	noteWords.Position, noteWords.Size = UDim2.fromOffset(38 + bulb, 0), UDim2.fromOffset(wide - 76 - bulb - arrow, high)
	noteBulb.Position = UDim2.fromOffset(32, (high - 62) / 2)
	noteArrow.Position = UDim2.fromOffset(wide - 68, high / 2)
	if note.Size.X.Offset == wide and note.Size.Y.Offset == high and red == (noteKey == "wrong") then return end
	red = noteKey == "wrong"
	note.Size = UDim2.fromOffset(wide, high)
	note:SetAttribute("Paper", nil) -- (dress lays it again for the new shape)
	dress(note, noteKey == "wrong" and "red" or built == "INK" and "paleBlue" or "row", 1)
end

local function say(text, key, big)
	if noteKey == key then return end
	noteKey = key
	noteWords.Text, noteWords.TextSize = text, big and 56 or 42
	noteBulb.Visible, noteArrow.Visible = key == "light" or key == "light soon", key == "light" or key == "light soon" or key == "wrong"
	fitNote()
end
local function timed(text, key, big)
	noteUntil = os.clock() + NOTE_SECONDS
	say(text, key or text, big)
end
local function once(key, text, big)
	if said[key] then return end
	said[key] = true
	timed(text, key, big)
end

-- What matters now. Returns the words that should stand while it lasts, and the way their arrow points.
local function news(view, plane)
	local body = plane and plane:FindFirstChild("Root")
	local flying = body ~= nil and plane:GetAttribute("State") == "FLYING"
	local me = DayState.me
	if view.round ~= saidRound then said, saidRound = {}, view.round end -- (a new round says its notes again)
	if view.mode == "GRAB" then
		if flying and not said.ball then
			local team = view.teams and view.teams[me]
			for _, ball in view.balls do
				if ball.team ~= team and (body.Position - Vector3.new(ball.x, ball.y, ball.z)).Magnitude < NEAR_BALL then once("ball", "Collect the paper!") end
			end
		end
	elseif view.mode == "INK" and view.phase == "PAUSE" then
		once("pause", view.clean == 0 and "Round over! Everybody is inked" or "Round over! Still clean: " .. view.clean, true)
	elseif view.mode == "INK" and view.phase == "ROUND" then
		if not said.round then once("round", view.round > 1 and "Round " .. view.round .. ": everybody is clean again!" or "One plane has the ink!", true) end
		if view.clean == 1 and view.outlined[1] then
			if not said.lastClean then once("lastClean", view.outlined[1] == me and "YOU ARE THE LAST CLEAN PLANE!" or "ONE CLEAN PLANE LEFT: " .. cut(DayState.name(view.outlined[1])), true) end
		end
		if flying and not table.find(view.inky, me) then said.wasClean = true end
		if flying and os.clock() >= noteUntil then
			if not table.find(view.inky, me) then once("clean", "Stay clean! Keep away from them")
			elseif said.wasClean then once("inky", "You are inked! Popper only: get close", true)
			else once("inky", "You have the ink! Popper only: get close", true) end
		end
	elseif view.mode == "HOMEWORK" then
		if view.overtime then once("overtime", "Overtime!") end
		if view.state ~= "CARRIED" then
			carried = nil
		elseif flying and carried ~= view.carrier then
			carried = view.carrier
			timed(view.carrier == me and "Fly it home!" or view.team == TEAM[plane:GetAttribute("Team")] and "Guard it!" or "Stop them!")
			away = nil
		end
		-- Carrying it and flying away from your own fort for a while: say so, with an arrow (Alan 2027-01-01).
		if flying and view.carrier == me and view.desks[view.team] then
			local desk = view.desks[view.team]
			local to = (Vector3.new(desk[1], desk[2], desk[3]) - body.Position) * Vector3.new(1, 0, 1)
			if to.Magnitude < 250 or body.CFrame.LookVector:Dot(to.Unit) > -0.2 then away = nil else away = away or os.clock() end
			if away and os.clock() - away > WRONG_SECONDS then return "Wrong way!", to end
		end
	elseif view.mode == "GOLD" then
		if DayState.left(view.bellAt) == 0 then once("bell", "School's out! Ram to win!") end
		local gold = table.find(view.gold, me) ~= nil
		if not gold then wasGold = false elseif flying and not wasGold then
			wasGold = true
			timed("Gold Boost! Press fire and ram somebody", "ram", true)
		end
	elseif view.mode == "BLIMP" then
		if view.phase == "WON" then once("won", "The blimp wins!", true) end
		if view.phase ~= "FIGHT" then return end
		local holes, motors = false, 0
		for part, share in view.health do
			if share <= 0 and part:sub(1, 5) == "plate" then holes = true elseif share <= 0 and part:sub(1, 4) == "prop" then motors += 1 end
		end
		if not said.blimp then once("blimp", "Bring the blimp down!", true)
		elseif motors == 2 then once("falling", "It is going down!", true)
		elseif os.clock() < noteUntil then return
		elseif (view.health.balloon or 1) < 0.25 then once("nearly", "It is nearly done!")
		elseif DayState.left(view.endsAt) < 30 and not said.hurry then once("hurry", "30 seconds! Bring it down!", true)
		elseif motors == 1 then once("motor", "One propeller left!")
		elseif holes then once("hole", "A hole! Shoot inside for double", true) end
	elseif view.mode == "LAST" then
		if view.phase ~= "FIGHT" then
			return -- (LastShot celebrates the last plane)
		end
		local t = workspace:GetServerTimeNow() - view.startedAt
		if flying and t >= LastPlane.NUMBERS.overtime_at then once("oneHit", "One hit!") end
		if not flying or not table.find(view.flying, me) then return end
		if t < 3 then once("oneLife", "One life! Stay in the light") end
		if t >= LastPlane.NUMBERS.desks_shut_at then once("shut", "Desks closed! Plasters mend you now") end
		local room = { x = World.width_studs, z = World.depth_studs }
		local light = LastPlane.lightAt(t, view.light, room)
		local coming, moving = LastPlane.comingAt(t, view.light, room)
		if coming and not moving and (coming.x - body.Position.X) ^ 2 + (coming.z - body.Position.Z) ^ 2 > coming.radius ^ 2 then
			return "The dark is coming!", Vector3.new(coming.x - body.Position.X, 0, coming.z - body.Position.Z)
		end
		local x, z = light.x - body.Position.X, light.z - body.Position.Z
		if light.radius == 0 or x * x + z * z <= light.radius ^ 2 then return end
		return "Into the light!", Vector3.new(x, 0, z)
	end
	return
end

local skip = false
local function step()
	-- Light mode: every second frame.
	skip = Root:GetAttribute("LightMode") == true and not skip
	if skip then return end
	local view = DayState.view
	if not view or view.mode ~= built then return end -- (gone, and `refresh` not yet told)
	update(view)
	local plane = DayState.plane(DayState.me)
	local stands, way = news(view, plane)
	if way then -- (up is straight ahead; the crayon arrow is drawn pointing right)
		local to = workspace.CurrentCamera.CFrame:VectorToObjectSpace(way)
		noteArrow.Rotation = math.deg(math.atan2(to.X, -to.Z)) - 90
	end
	local timedUp = os.clock() < noteUntil
	if not timedUp then
		if stands then say(stands, NOTES[stands], stands == "Wrong way!")
		elseif view.mode == "LAST" and view.phase == "BREAK" then
			say("Round " .. view.round + 1 .. " next. You have " .. (view.points and view.points[DayState.me] or 0) .. " points", "break")
		else noteKey = nil end
	end
	note.Visible = noteKey ~= nil and not (Root:GetAttribute("StandingsOpen") or Root:GetAttribute("TutorialOpen") or Root:GetAttribute("TutorialRoom"))
	Root:SetAttribute("DayNote", note.Visible or nil) -- (MatchTips waits)
	if note.Visible then
		local x, y, fit = ScreenFit.place(note)
		note.Position, note.Fit.Scale = UDim2.new(0.5, x, 0, y), fit
	end
end

local function refresh()
	if not frame then return end
	local view = DayState.view
	if view then build(view.mode) end
	local run = on()
	frame.Visible = run
	if run and not loop then
		loop = RunService.Heartbeat:Connect(step)
	elseif not run and loop then
		loop:Disconnect()
		loop, note.Visible, noteKey, noteUntil = nil, false, nil, 0
		Root:SetAttribute("DayNote", nil)
	end
	if run then update(view) end
	relay()
end

-- FlightHUD: is the strip showing a match of this room (not a duel, the Range or the break)?
function DayStrip.match(isLive)
	if live == isLive then return end
	live = isLive
	refresh()
end

-- strip: FlightHUD's pencil; column: its top middle panel; layout: lays the pencil out again (it reads width() and places the frame).
function DayStrip.start(strip, column, layout)
	relay = layout
	frame = Instance.new("Frame")
	frame.Name, frame.BackgroundTransparency, frame.ZIndex, frame.Visible, frame.Parent = "Day", 1, 5, false, strip
	DayStrip.frame = frame
	note = Instance.new("Frame")
	note.Name, note.BackgroundTransparency, note.AnchorPoint, note.Visible, note.Parent = "DayNote", 1, Vector2.new(0.5, 0), false, column
	Instance.new("UIScale", note).Name = "Fit"
	noteWords = PaperUI.blackOutline(PaperUI.words(note, "Words", "", 0, 0, 900, 90, 42))
	noteWords.TextXAlignment, noteWords.ZIndex, noteWords.TextColor3 = Enum.TextXAlignment.Center, 5, Color3.new(1, 1, 1)
	noteBulb = ModeCard.icon(note, "bulb", 62)
	noteArrow = PaperUI.image(note, "Arrow", Assets.hud.arrow, 0, 0, 52, 52)
	noteArrow.ImageColor3, noteArrow.ZIndex, noteArrow.Visible, noteBulb.Visible = PaperUI.INK, 5, false, false
	for _, x in { 0, 1 } do
		local pin = PaperUI.image(note, "Pin", Assets.hud.pinRed, 0, 0, 28, 28)
		pin.Position, pin.ZIndex = UDim2.new(x, x == 0 and 14 or -14, 0, 8), 6
	end
	noteWords:GetPropertyChangedSignal("TextBounds"):Connect(fitNote)
	ScreenFit.inColumn(note, 2.5) -- (under the plane's own news)
	local function changed()
		local view = DayState.view
		local mode = view and view.mode
		if mode ~= cardMode then
			cardMode, said, carried, wasGold, noteKey, noteUntil = mode, {}, nil, false, nil, 0
			if not mode then build(nil) end
			if mode and not view.over and not (Root:GetAttribute("Duel") or Root:GetAttribute("TutorialRoom")) then ModeCard.show(mode) end
		end
		refresh()
	end
	DayState.changed.Event:Connect(changed)
	changed()
end

return DayStrip
