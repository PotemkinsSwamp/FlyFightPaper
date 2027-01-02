-- The crowd in the winners' scene (Alan 2026-12-16, docs/plan/PLAYER-INTERACTION-PLAN.md piece 4), from the first
-- landing until the results card:
--   the pilots who watch get a Clap button (a press is a clap) and "Tap a winner to throw paper!": a tap on a winner throws
--   a crumpled ball at them; it bounces off and stays on the deck. A winner who was hit gets Throw back: the ball goes to the
--   last one who hit them and smacks the glass of their screen.
-- Everyone sees it all: claps pop up left of the three, balls on the right, each with a name.
-- The winners are small copies right at the lens (WinnersCutscene), so a ball lives in the big room and is drawn where
-- the winner it belongs to is: at eye + (place - eye) / their scale. It never touches a winner's own movement.
-- The server says who may do what (RoundRuntime, openCrowd) and gives each ball its seed: every screen throws the same one.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Gameplay = require(Root.Generated.Gameplay)
local PaperUI = require(script.Parent.PaperUI)
local NameLine = require(script.Parent.NameLine)
local Audio = require(script.Parent.Audio)
local Report = require(script.Parent.Report)
local Touch = require(script.Parent.TouchControls)
local Cutscene = require(script.Parent.WinnersCutscene)

local Crowd = {}
local player = Players.LocalPlayer
local CELL = 256 -- the pictures' cells: clapping hands, a paper ball (tools/art/crowd.py)
local SECONDS = Gameplay.rounds.crowd.ball_seconds
local TALL = Gameplay.avatar_display.standing_height_studs -- a winner's height in the big room
local FLIGHT, BACK = 0.5, 0.45 -- seconds a thrown ball flies; one thrown back
local BALL, FALL = 0.15, 3 -- the ball's size and its fall (winner heights, heights a second squared: a light paper ball)
local KEEP = 24 -- balls left lying at most
local KRAFT, WHITE, BLUE = Color3.fromRGB(214, 176, 128), Color3.fromRGB(246, 244, 238), Color3.fromRGB(198, 216, 236)
local STAY = 1.8 -- seconds a name stays after its last clap or ball
local PLATE = 313 / 90 -- the label paper's own shape
local gui, here -- here: this scene's { state, mine, balls, rows, ... }, nil outside it

local function unit()
	local view = workspace.CurrentCamera.ViewportSize
	return math.min(view.Y / 1080, view.X / 1400) * (PaperUI.isPhone() and 1.45 or 1)
end
local function tween(thing, seconds, goal, style, way)
	local t = TweenService:Create(thing, TweenInfo.new(seconds, style or Enum.EasingStyle.Back, way or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

-- ===== The names at the two sides =====
local function picture(parent, cell, size)
	local label = Instance.new("ImageLabel")
	label.Name, label.BackgroundTransparency, label.Image = "Picture", 1, Assets.ingame.crowd or ""
	label.ImageRectSize, label.ImageRectOffset = Vector2.one * CELL, Vector2.new(cell * CELL, 0)
	label.AnchorPoint, label.Position, label.Size, label.Parent = Vector2.new(0.5, 0.5), UDim2.fromOffset(size / 2, size / 2), UDim2.fromOffset(size, size), parent
	return label
end
-- A line at a side: the picture and the pilot's name on a tag. The same pilot again bumps their line instead of adding one.
local function say(side, id, name)
	local rows = here.rows[side]
	for _, row in rows do
		if row.id == id then
			row.till = os.clock() + STAY
			row.bump.Scale = 1.35
			tween(row.bump, 0.18, { Scale = 1 })
			return
		end
	end
	local frame = Instance.new("Frame")
	frame.Name, frame.BackgroundTransparency, frame.AnchorPoint, frame.Size = "Line", 1, Vector2.new(0.5, 1), UDim2.fromOffset(250, 72)
	local pop = Instance.new("UIScale")
	pop.Scale, pop.Parent, frame.Parent = 0.2 * unit(), frame, gui
	local tag = PaperUI.image(frame, "Tag", Assets.hangarShelf.statLabel, 66, 12, 48 * PLATE, 48, side == 1 and -1.5 or 1.5)
	tag.ScaleType, tag.ImageColor3 = Enum.ScaleType.Stretch, KRAFT
	local words = PaperUI.loud(PaperUI.words(tag, "Name", name, 0, 0, 10, 10, 30))
	words.Size, words.TextXAlignment = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center
	NameLine.draw(words, { name }, 48 * PLATE * 0.84)
	local drawn = picture(frame, side - 1, 78)
	local bump = Instance.new("UIScale")
	bump.Parent = drawn
	tween(pop, 0.2, { Scale = math.min(unit(), (here.room or 250) / 250) })
	table.insert(rows, { id = id, frame = frame, pop = pop, bump = bump, till = os.clock() + STAY, y = 0 })
	while #rows > 4 do table.remove(rows, 1).frame:Destroy() end
end

-- ===== The balls =====
-- A few paper-white cubes turned every which way read as a crumpled sheet (PlaneDeaths' paper ball).
-- `fine`: more and flatter ones, for the ball that fills your screen.
local function newBall(seed, fine)
	local dice = Random.new(seed)
	local ball = { dice = dice, cubes = {}, spin = CFrame.Angles(dice:NextNumber(0, 6), dice:NextNumber(0, 6), 0),
		turning = Vector3.new(dice:NextNumber(4, 9), dice:NextNumber(-5, 5), dice:NextNumber(-4, 4)), size = BALL * TALL, born = os.clock(), grow = 1 }
	for i = 1, fine and 22 or 6 do
		local cube = Instance.new("Part")
		cube.Name, cube.Anchored, cube.CanCollide, cube.CanQuery, cube.CanTouch, cube.CastShadow = "WinnerBall", true, false, false, false, false
		cube.Material, cube.Color = Enum.Material.SmoothPlastic, i % 7 == 3 and BLUE or WHITE:Lerp(Color3.new(0.8, 0.8, 0.78), i % 3 * 0.25)
		cube.Parent = here.state.set
		ball.cubes[i] = { part = cube, turn = CFrame.Angles(dice:NextNumber(0, 6.3), dice:NextNumber(0, 6.3), dice:NextNumber(0, 6.3)),
			shape = fine and Vector3.new(dice:NextNumber(0.35, 1.1), dice:NextNumber(0.7, 1.15), dice:NextNumber(0.8, 1.2)) or Vector3.one }
	end
	table.insert(here.balls, ball)
	return ball
end
local function drop(ball)
	for _, cube in ball.cubes do cube.part:Destroy() end
	local at = table.find(here.balls, ball)
	if at then table.remove(here.balls, at) end
end
local function chest(w) -- where a winner's chest is now, in the big room, and the eye
	local eye = workspace.CurrentCamera.CFrame.Position
	local part = w.model:FindFirstChild("UpperTorso") or w.model:FindFirstChild("Torso") or w.model:FindFirstChild("HumanoidRootPart")
	return eye + ((part and part.Position or w.spot + w.shift) - eye) * w.scale, eye
end
-- Just out of the picture at the bottom, where the one who throws sits: `across` -1 to 1.
local function seat(w, across)
	local camera = workspace.CurrentCamera
	local view = camera.CFrame
	local deep = (w.here - view.Position):Dot(view.LookVector) * 0.45
	local tall = deep * math.tan(math.rad(camera.FieldOfView / 2))
	return view.Position + view.LookVector * deep - view.UpVector * tall * 1.25 + view.RightVector * tall * across * 0.9
end

local function throwAt(place, seed)
	local w = here.state.winners[place]
	if not w or not w.shift then return end
	local ball = newBall(seed)
	ball.w, ball.from = w, seat(w, ball.dice:NextNumber(-1, 1))
	ball.aim = Vector3.new(ball.dice:NextNumber(-0.1, 0.1), ball.dice:NextNumber(-0.12, 0.16), 0.2) * TALL -- across, up, in front of them
	Audio.play("crowdThrow", nil, nil, nil, ball.dice:NextNumber(0.9, 1.15))
	local lying = {}
	for _, each in here.balls do if each.rest then table.insert(lying, each) end end
	if #lying >= KEEP then drop(lying[1]) end
end
local function throwBack(place, to, seed)
	local w = here.state.winners[place]
	if not w or not w.shift then return end
	local atMe = to == tostring(player.UserId)
	local ball = newBall(seed, atMe)
	ball.w, ball.back, ball.atMe = w, true, atMe
	ball.from = chest(w)
	ball.to = not ball.atMe and seat(w, ball.dice:NextNumber(-1, 1)) or nil
	Audio.play("crowdThrow")
end

local function hit(ball, at, eye)
	local dice = ball.dice
	local look = Vector3.new(eye.X - at.X, 0, eye.Z - at.Z).Unit
	ball.at, ball.out = at, look
	ball.going = (look * dice:NextNumber(0.45, 0.75) + Vector3.yAxis:Cross(look) * dice:NextNumber(-0.5, 0.5) + Vector3.yAxis * dice:NextNumber(0.35, 0.7)) * TALL
	ball.bounces = 0
	ball.edge = ball.w.edge - ball.size * 0.6 -- they stay on the deck: its front edge, from where the winner stands
	Audio.play("crowdHit", nil, nil, nil, dice:NextNumber(0.9, 1.2))
end
local function stepBall(ball, dt)
	local w, eye = ball.w, workspace.CurrentCamera.CFrame.Position
	-- (the camera circles: where the winner stands in the big room slides with it, and the ball's places with them)
	local slid = w.here - (ball.base or w.here)
	ball.base = w.here
	ball.from += slid
	if ball.to then ball.to += slid end
	if ball.at then ball.at += slid end
	local camera = workspace.CurrentCamera
	local t = (os.clock() - ball.born) / (ball.back and BACK or FLIGHT)
	local small = 1 / w.scale
	local at
	if ball.back then
		if ball.atMe then
			-- To the glass: it grows until it fills two fifths of the picture, smacks it, sticks a moment and slides down.
			local view = camera.CFrame
			local near = ball.size * small / (2 * math.tan(math.rad(camera.FieldOfView / 2)) * 0.4)
			local lens = eye + (view.LookVector * near + view.RightVector * near * 0.06 + view.UpVector * near * 0.05) * w.scale
			at = ball.from:Lerp(lens, math.min(t, 1) ^ 1.4)
			if t >= 1 then
				if not ball.smacked then ball.smacked = os.clock(); Audio.play("crowdSmack"); ball.turning *= 0 end
				local stuck = os.clock() - ball.smacked
				ball.grow = 1 + 0.22 * math.exp(-9 * stuck) * math.cos(22 * stuck)
				local slide = math.max(stuck - 0.35, 0)
				at -= view.UpVector * (0.25 * slide + 1.1 * slide * slide) * near * w.scale
				ball.turning = Vector3.new(0, 0, slide > 0 and 0.8 or 0)
				if slide > 1.1 then drop(ball); return end
			end
		else
			at = ball.from:Lerp(ball.to, math.min(t, 1)) + Vector3.yAxis * math.sin(math.min(t, 1) * math.pi) * TALL * 0.25
			if t >= 1 then drop(ball); return end
		end
	elseif not ball.going then
		local target = chest(w)
		local view = camera.CFrame
		target += view.RightVector * ball.aim.X + Vector3.yAxis * ball.aim.Y - view.LookVector * ball.aim.Z
		at = ball.from:Lerp(target, math.min(t, 1)) + Vector3.yAxis * math.sin(math.min(t, 1) * math.pi) * TALL * 0.3
		if t >= 1 then hit(ball, at, eye) end
	else
		if not ball.rest then
			ball.going -= Vector3.yAxis * FALL * TALL * dt
			ball.at += ball.going * dt
			local floor = w.here.Y + ball.size * 0.42
			local forward = (ball.at - w.here):Dot(ball.out)
			if forward > ball.edge then
				ball.at -= ball.out * (forward - ball.edge)
				ball.going -= ball.out * ball.going:Dot(ball.out)
			end
			if ball.at.Y < floor then
				ball.at += Vector3.yAxis * (floor - ball.at.Y)
				ball.bounces += 1
				ball.going = Vector3.new(ball.going.X * 0.55, -ball.going.Y * 0.35, ball.going.Z * 0.55)
				ball.turning *= 0.5
				if ball.bounces >= 3 then ball.rest = true end
			end
		end
		at = ball.at
	end
	if not ball.rest then
		ball.spin = CFrame.Angles(ball.turning.X * dt, ball.turning.Y * dt, ball.turning.Z * dt) * ball.spin
	end
	local place = eye + (at - eye) * small
	local edge = ball.size * small * 0.66 * ball.grow
	for _, cube in ball.cubes do cube.part.Size, cube.part.CFrame = cube.shape * edge, CFrame.new(place) * ball.spin * cube.turn end
end

-- ===== What you may do =====
local function act(...) Root.RoundAction:FireServer(...) end
local function claps(n, speed)
	for i = 1, n do task.delay((i - 1) * 0.16, function() if here then Audio.play("crowdClap", nil, nil, nil, (speed or 1) * (0.92 + math.random() * 0.2)) end end) end
end
local function clap() -- yours is heard at once; the server hears them in batches (its budget of menu presses)
	here.clapped += 1
	claps(1)
	say(1, "me", "You")
	if here.sending then return end
	here.sending = true
	task.delay(0.3, function()
		if not here then return end
		act("clap", here.clapped)
		here.clapped, here.sending = 0, false
	end)
end
local function throw(place)
	if not here.mayThrow or os.clock() - here.thrown < SECONDS or here.state.covered then return end
	here.thrown = os.clock()
	local seed = math.random(1, 999999)
	act("throw", { place = place, seed = seed })
	throwAt(place, seed)
	say(2, "me", "You")
end

local function build()
	local u = unit()
	local function holder(name, w, h)
		local frame = Instance.new("Frame")
		frame.Name, frame.BackgroundTransparency, frame.AnchorPoint, frame.Size, frame.Visible = name, 1, Vector2.new(0.5, 0.5), UDim2.fromOffset(w, h), false
		local pop = Instance.new("UIScale")
		pop.Scale, pop.Parent, frame.Parent = u, frame, gui
		return { frame = frame, pop = pop, wide = w }
	end
	-- Mute all, for everybody who can hear voices (Alan 2026-12-17: on a phone nobody could mute until the break). One pilot
	-- alone: the scoreboard, from the report card on.
	here.mute = holder("Mute", 270, 84)
	for key, look in { on = { Assets.mainmenu.strip.red, "Mute all" }, off = { Assets.mainmenu.strip.blue, "Unmute all" } } do
		here.mute[key] = PaperUI.button(here.mute.frame, key, look[1], look[2], 0, 0, 270, 84, 1, function()
			Root.RoundAction:FireServer("mute", { id = "all", on = key == "on" })
		end, 46)
	end
	if here.mine then -- a winner: shown once somebody has hit them
		here.back = holder("Back", 300, 78)
		PaperUI.button(here.back.frame, "ThrowBack", Assets.mainmenu.strip.red, "Throw back!", 0, 0, 300, 78, -1, function()
			if os.clock() - here.thrown < SECONDS then return end
			here.thrown = os.clock()
			act("throwBack", { seed = math.random(1, 999999) })
		end, 44)
		return
	end
	here.clap = holder("Clap", 250, 78)
	PaperUI.button(here.clap.frame, "Clap", Assets.mainmenu.strip.yellow, "Clap!", 0, 0, 250, 78, 1, clap, 50)
	here.slip = holder("Slip", 340, 340 / PLATE) -- (two lines: on one, a phone's were 11 points high)
	local slip = PaperUI.image(here.slip.frame, "Paper", Assets.hangarShelf.statLabel, 0, 0, 340, 340 / PLATE, -0.8)
	slip.ScaleType = Enum.ScaleType.Stretch
	for i, text in { (Touch.active() and "Tap" or "Click") .. " a winner", "to throw paper!" } do
		local words = PaperUI.loud(PaperUI.words(slip, "Words" .. i, text, 0, i == 1 and 8 or 47, 340, 42, 38))
		words.TextXAlignment = Enum.TextXAlignment.Center
	end
	here.zones = {}
	for place = 1, 3 do
		local zone = Instance.new("TextButton")
		zone.Name, zone.Text, zone.BackgroundTransparency, zone.AutoButtonColor, zone.ZIndex = "Winner" .. place, "", 1, false, 0
		zone.AnchorPoint, zone.Visible, zone.Parent = Vector2.new(0.5, 0), false, gui
		zone.MouseButton1Down:Connect(function() throw(place) end)
		here.zones[place] = zone
	end
	Report.offer("crowd", "seen")
end

-- Each frame after the scene has placed its camera and its winners.
local function step(dt)
	local state = Cutscene.now()
	if not here or state ~= here.state or not state.set or not state.set.Parent then Crowd.stop(); return end
	local lit = false
	for _, w in state.winners do lit = lit or w.lit == true end
	local open = state.stage == "group" and lit
	if state.stage == "card" or state.stage == "group" and not lit then
		for _, ball in table.clone(here.balls) do drop(ball) end
	end
	here.mayThrow = open
	gui.Enabled = open and not state.covered and Root:GetAttribute("OverlayOpen") ~= true
	if not open then return end
	if not here.built then here.built = true; build() end
	for _, ball in table.clone(here.balls) do stepBall(ball, dt) end
	-- The name plates say where the winners are on this screen; what is left beside them is ours (between them it covered them).
	local view, u = workspace.CurrentCamera.ViewportSize, unit()
	local at, top, tall = { view.X / 2, view.X * 0.88, view.X * 0.12 }, view.Y * 0.82, 100 * view.Y / 1080
	for place, plate in state.plates do
		if plate.frame.Position.Y.Offset > 0 then at[place], top = plate.frame.Position.X.Offset, plate.frame.Position.Y.Offset end
	end
	local all = player:GetAttribute("MutedAll") == true
	here.mute.frame.Visible, here.mute.on.Visible, here.mute.off.Visible = player:GetAttribute("VoiceOn") == true, not all, all
	here.mute.frame.Position = UDim2.fromOffset(view.X - (PaperUI.isPhone() and 64 or 20) - here.mute.wide / 2 * u, 14 + 42 * u)
	local inset = PaperUI.isPhone() and 50 or 14 -- (clear of a phone's round corners)
	local half = 145 * view.Y / 1080 + 12 -- a plate's
	local room = math.max(math.min(at[3], view.X - at[2]) - half - inset, 120)
	here.room = room
	local gaps = { inset + room / 2, view.X - inset - room / 2 } -- (3rd on the left, 2nd on the right)
	local function put(piece, gap)
		if not piece then return end
		local fit = math.min(u, room / piece.wide)
		piece.pop.Scale, piece.frame.Visible = fit, true
		piece.frame.Position = UDim2.fromOffset(gaps[gap], math.min(top + tall / 2, view.Y - 46 * fit))
	end
	put(here.clap, 1)
	put(here.slip, 2)
	if here.hitMe then put(here.back, 1) end
	for place, zone in here.zones or {} do
		local wide = math.min(at[1] - at[3], at[2] - at[1]) * 0.62
		zone.Visible = state.winners[place] ~= nil
		zone.Position, zone.Size = UDim2.fromOffset(at[place], view.Y * 0.1), UDim2.fromOffset(wide, top - view.Y * 0.1)
	end
	for side, rows in here.rows do
		local low = top - 14 * u
		for i = #rows, 1, -1 do
			local row = rows[i]
			if os.clock() > row.till then
				table.remove(rows, i)
				tween(row.pop, 0.16, { Scale = 0.05 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Once(function() row.frame:Destroy() end)
			else
				row.y = row.y == 0 and low or row.y + (low - row.y) * (1 - math.exp(-14 * dt))
				row.frame.Position = UDim2.fromOffset(gaps[side], row.y)
				low -= 70 * u
			end
		end
	end
end

-- The scene has just started (RoundEnd). winners: the top three's rows, 1st first.
function Crowd.start(winners)
	Crowd.stop()
	local state = Cutscene.now()
	if not state or not Assets.ingame.crowd then return end
	gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "WinnersCrowd", true, false, 10, false -- (over the name plates)
	gui.ZIndexBehavior, gui.Parent = Enum.ZIndexBehavior.Sibling, player:WaitForChild("PlayerGui")
	here = { state = state, balls = {}, rows = { {}, {} }, thrown = -math.huge, clapped = 0 }
	for place, row in winners do if row.actorId == tostring(player.UserId) then here.mine = place end end
	PaperUI.warm(Assets.ingame.crowd, 8, player.PlayerGui)
	RunService:BindToRenderStep("WinnersCrowd", Enum.RenderPriority.Camera.Value + 4, step)
end
function Crowd.stop()
	if not here then return end
	RunService:UnbindFromRenderStep("WinnersCrowd")
	for _, ball in table.clone(here.balls) do drop(ball) end
	here = nil
	gui:Destroy()
end

task.spawn(function()
	Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
		for _, event in events do
			if not here or not here.mayThrow then continue end
			local mine = event.from == tostring(player.UserId)
			if event.kind == "crowdClap" and not mine then
				claps(event.n)
				say(1, event.from, event.name)
			elseif event.kind == "crowdBall" then
				if not mine then throwAt(event.place, event.seed); say(2, event.from, event.name) end
				if event.place == here.mine then here.hitMe = true end
			elseif event.kind == "crowdBack" then
				throwBack(event.place, event.to, event.seed)
				say(2, event.from, mine and "You" or event.name)
			end
		end
	end)
end)

return Crowd
