-- What players do to each other, told on the screen (Alan 2026-12-16, docs/plan/PLAYER-INTERACTION-PLAN.md), on MatchBoard's
-- charcoal boards under the match strip, one at a time:
--   bounty: everyone sees who put how much on whom (his pick: torn black paper on red with a classic target mark);
--   bountyBack: only who set it: the Paper is theirs again;
--   challenge: the invitation (Accept / No, Y / N on a keyboard), that it is on, and how it ended; the winner may GLOAT or
--   say GOOD GAME, and the loser sees the winner's avatar do it;
--   unlock: what your new level just gave you (UnlockMoment; Alan 2026-12-23: "a small pop down ... but doesn't take up the whole field of view").
-- The server's side: RoundRuntime (the events on CombatEvents).
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Input = game:GetService("UserInputService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Clips = require(Root.Generated.Gameplay).rounds.emote_clips
local PaperUI = require(script.Parent.PaperUI)
local NameLine = require(script.Parent.NameLine)
local MatchBoard = require(script.Parent.MatchBoard)
local Audio = require(script.Parent.Audio)

local MatchNotices = {}
local player = Players.LocalPlayer
local GOLD, RED, GREEN = Color3.fromRGB(255, 222, 40), Color3.fromRGB(255, 70, 80), Color3.fromRGB(140, 235, 160)
local TOP, PHONE_TOP = 112, 130 -- px at 1080p: just under the match strip; a phone's has "Tap for standings" under it
local HOLD = 3 -- seconds a bounty notice stays (Alan)
local ANSWER = 15 -- seconds to answer a challenge (the server waits a little longer)
-- Roblox's own moves for the gloat; they work on blocky hands.
local POINT, LAUGH = "rbxassetid://507770453", "rbxassetid://507770818"
local gui

local function unit()
	local view = workspace.CurrentCamera.ViewportSize
	return math.min(view.Y / 1080, view.X / 1400) * (PaperUI.isPhone() and 1.25 or 1) -- (a phone's smallest words were 11 points)
end
local function tween(thing, seconds, goal, style, way)
	local t = TweenService:Create(thing, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, way or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end
-- Something else has the screen: a menu, the fold cam, the winners' scene, the vote, the "Next round" banner. Beside the report card there is room.
local function busy()
	local fold = player.PlayerGui:FindFirstChild("FoldCam")
	return Root:GetAttribute("OverlayOpen") == true or Root:GetAttribute("Cutscene") == true or Root:GetAttribute("VoteOpen") == true
		or Root:GetAttribute("NextRoundUp") == true or Root:GetAttribute("WinnersMoment") == true and not Root:GetAttribute("CardUp")
		or fold ~= nil and fold.Enabled
end
MatchNotices.busy = busy

-- One at a time: a notice that can't show within `patience` seconds is dropped.
local line, running = {}, false
local function queue(patience, show)
	table.insert(line, { patience = patience, since = os.clock(), show = show })
	if running then return end
	running = true
	task.spawn(function()
		while line[1] do
			local next = table.remove(line, 1)
			while busy() and os.clock() - next.since < next.patience do task.wait(0.2) end
			if not busy() then
				local ok, problem = pcall(next.show)
				if not ok then warn("Match notice: " .. tostring(problem)) end
			end
		end
		running = false
	end)
end

-- A board slams down from 1.6 times its size; `at`: how far across the screen. leave(): crumples away.
local function slam(name, width, kind, tab, at, drop)
	local board = MatchBoard.new(gui, name, width)
	local u = unit() * (drop and PaperUI.isPhone() and 0.76 or 1) -- (a phone's full-size board reached the plane)
	board.paint(kind, tab)
	local mine = workspace.Planes:FindFirstChild(tostring(player.UserId))
	local desk = mine and mine:GetAttribute("State") == "DESK" -- a little right of the middle there: clear of the stats sheet
	local phone = PaperUI.isPhone()
	if at and phone then at -= 0.035 end -- (the bigger board lay on the report card's edge)
	board.frame.Position = UDim2.new(at or desk and (phone and 0.62 or 0.54) or 0.5, 0, 0, ((phone and PHONE_TOP or TOP) + (tab and 40 or 0)) * unit())
	board.pop.Scale, board.frame.Visible = drop and u or 1.6 * u, true
	Root:SetAttribute("NoticeUp", true) -- (MatchTips waits: its tip lay under the board)
	if drop then -- (comes down from over the screen's edge)
		local to = board.frame.Position
		board.frame.Position = to - UDim2.fromOffset(0, 420 * u)
		tween(board.frame, 0.45, { Position = to }, Enum.EasingStyle.Back)
	else tween(board.pop, 0.13, { Scale = u }, Enum.EasingStyle.Quad, Enum.EasingDirection.In) end
	function board.leave()
		Audio.play("chestPaper")
		tween(board.pop, 0.28, { Scale = 0.1 * u }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		tween(board.frame, 0.28, { Rotation = 40, Position = board.frame.Position + UDim2.fromOffset(0, 90 * u) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Wait()
		board.frame:Destroy()
		Root:SetAttribute("NoticeUp", nil)
	end
	return board
end
-- A board stays this long, but goes when the vote opens: it would lie on the vote cards.
local function hold(seconds)
	local start = os.clock()
	while os.clock() - start < seconds and not Root:GetAttribute("VoteOpen") do task.wait(0.1) end
end
-- A piece on a board pops in from twice its size.
local function popIn(piece, from)
	local grow = Instance.new("UIScale")
	grow.Scale, grow.Parent = from or 1.8, piece
	piece.Visible = true
	tween(grow, 0.16, { Scale = 1 }, Enum.EasingStyle.Back)
end

-- The bounty, in Alan's order: the paper slams on with a low boom, the target spins in and locks with a click, the words
-- land with the target's name last, it holds, then crumples away.
local function bounty(event)
	local me = tostring(player.UserId)
	local board = slam("Bounty", 780, "bounty")
	local boom = Audio.play("comboSlam")
	if boom then boom.PlaybackSpeed *= 0.55 end
	local X, WIDE, HIGH = 218, 520, board.height
	local target = PaperUI.image(board.frame, "Target", Assets.ingame.bountyTarget or "", 36, HIGH / 2 - 82, 164, 164)
	local by = board.say("By", "", X, 16, WIDE, 66, 60)
	local middle = Instance.new("Frame")
	middle.Name, middle.BackgroundTransparency, middle.Position, middle.Size = "Middle", 1, UDim2.fromOffset(X, 84), UDim2.fromOffset(WIDE, 48)
	local row = Instance.new("UIListLayout")
	row.FillDirection, row.HorizontalAlignment, row.VerticalAlignment, row.Padding = Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center, UDim.new(0, 10)
	row.SortOrder, row.Parent, middle.Parent = Enum.SortOrder.LayoutOrder, middle, board.frame
	for i, part in { { event.byId == me and "have put a" or "has put a", 34 }, { PaperUI.commas(event.amount), 48, GOLD }, { "Paper bounty on", 34 } } do
		local words = PaperUI.words(middle, "Part" .. i, part[1], 0, 0, 0, 48, part[2])
		words.AutomaticSize, words.TextColor3, words.LayoutOrder = Enum.AutomaticSize.X, part[3] or Color3.new(1, 1, 1), i
	end
	local on = board.say("On", "", X, 136, WIDE, 66, 60, RED)
	NameLine.draw(by, { event.byId == me and "You" or event.by }, WIDE)
	NameLine.draw(on, { event.targetId == me and "YOU!" or event.target }, WIDE)
	by.Visible, middle.Visible, on.Visible, target.Visible = false, false, false, false
	task.wait(0.2)
	target.Visible, target.Rotation = true, -200
	local grow = Instance.new("UIScale")
	grow.Scale, grow.Parent = 0.2, target
	tween(grow, 0.32, { Scale = 1 }, Enum.EasingStyle.Back)
	tween(target, 0.32, { Rotation = 0 }, Enum.EasingStyle.Quad).Completed:Wait()
	Audio.play("plate")
	popIn(by)
	task.wait(0.18)
	popIn(middle, 1.3)
	task.wait(0.28)
	popIn(on, 2.2)
	Audio.play("chestKnock")
	task.wait(HOLD)
	board.leave()
end

-- Your bounty came back: nobody claimed it, or the pilot left. At the round's end it waits for the winners' scene, then
-- shows beside the report card, or as the next round starts if a help note had the screen (Alan 2026-12-16: an unclaimed bounty goes back to who set it; this is how they know).
local function back(event)
	local board = slam("BountyBack", 540, "bounty", nil, Root:GetAttribute("CardUp") and 0.48 or nil) -- (between the stats sheet and the card)
	Audio.play("plate")
	board.say("Words", "Your bounty came back!", 20, 26, 500, 54, 44)
	board.say("Paper", "+" .. PaperUI.commas(event.amount) .. " Paper", 20, 76, 500, 62, 54, GOLD)
	hold(HOLD)
	board.leave()
end

local function action(...) Root.RoundAction:FireServer(...) end
-- Two paper buttons on a board's lower half; press(n) once, or nil when `seconds` run out. Y and N answer on a keyboard
-- (the mouse is the aim in flight). ponytail: a player who put Boost on Y or N does both; they are only read while it asks.
local function choose(board, seconds, options, keys)
	local answer
	local function pick(n) answer = answer or n end
	for n, option in options do
		local typed = keys and not Input.TouchEnabled and option.key
		PaperUI.button(board.frame, option.name, Assets.mainmenu.strip[option.strip], option.text .. (typed and " (" .. typed .. ")" or ""),
			n == 1 and 150 or 430, board.height - 92, 240, 62, 0, function() pick(n) end, 38)
	end
	local heard = keys and Input.InputBegan:Connect(function(input, taken)
		if taken then return end
		for n, option in options do if input.KeyCode == Enum.KeyCode[option.key] then pick(n) end end
	end)
	local start = os.clock()
	while not answer and os.clock() - start < seconds and player:GetAttribute("InMatch") and not Root:GetAttribute("VoteOpen") do task.wait() end
	if heard then heard:Disconnect() end
	return answer
end

local function asked(event)
	local board = slam("Challenge", 820, "challenge", "CHALLENGE")
	Audio.play("chestKnock")
	NameLine.draw(board.say("Who", "", 40, 34, 740, 66, 54), { event.name, { text = " challenges you!", colour = GREEN } }, 720)
	board.say("Rule", "Most folds by the end of the round wins.", 40, 96, 740, 40, 32)
	local answer = choose(board, math.max(2, ANSWER - (os.clock() - event.at)), { { name = "Accept", text = "Accept", strip = "green", key = "Y" }, { name = "No", text = "No", strip = "red", key = "N" } }, true)
	action("challengeAnswer", answer == 1)
	board.leave()
end
local function on(event)
	local board = slam("Challenge", 720, "challenge", "CHALLENGE")
	Audio.play("chestKnock")
	NameLine.draw(board.say("Who", "", 40, 46, 640, 80, 66), { "You vs ", { text = event.name, colour = GREEN } }, 620)
	board.say("Rule", "Most folds by the end of the round wins.", 40, 126, 640, 40, 30)
	task.wait(2.4)
	board.leave()
end
-- How it ended, between the plane's photo and the report card; the winner's two buttons.
local function ended(event)
	local board = slam("Challenge", 820, "challenge", "CHALLENGE", 0.41)
	Audio.play("chestKnock")
	local score = string.format("%d - %d", event.me, event.them)
	local words = event.won == nil and { "You and ", { text = event.name, colour = GREEN }, " tied " .. score }
		or event.won and { "You beat ", { text = event.name, colour = GREEN }, " " .. score .. "!" }
		or { { text = event.name, colour = GREEN }, " beat you " .. score }
	NameLine.draw(board.say("Who", "", 40, event.won and 40 or 70, 740, 80, 60), words, 720)
	if event.won then
		local answer = choose(board, 12, { { name = "Gloat", text = "GLOAT", strip = "red" }, { name = "GoodGame", text = "GOOD GAME", strip = "blue" } })
		if answer then action("challengeDone", answer == 1 and "gloat" or "goodgame") end
	else hold(4) end
	board.leave()
end

-- The winner's own avatar, copied from their desk, doing it in a picture on the loser's screen. A gloat holds up the
-- loser's plane crumpled into a ball, points and laughs; good game is the Good Game emote's wave.
local function said(event)
	local desk
	local room = workspace:FindFirstChild("Arena") or workspace:FindFirstChild("GreyboxRoom") -- (AvatarService puts them there)
	for _, model in room and room:GetChildren() or {} do
		if model:IsA("Model") and model:GetAttribute("SeatedAvatar") and model:GetAttribute("PilotId") == event.from then desk = model break end
	end
	local gloat = event.said == "gloat"
	local board = slam("Said", 820, "challenge", gloat and "GLOAT" or "GOOD GAME", 0.41)
	NameLine.draw(board.say("Who", "", 300, 60, 480, 110, 54), { { text = event.name, colour = GREEN }, gloat and " is gloating!" or ": good game!" }, 470)
	local view = Instance.new("ViewportFrame")
	view.Name, view.BackgroundTransparency, view.Position, view.Size = "Picture", 1, UDim2.fromOffset(40, -70), UDim2.fromOffset(260, 330)
	view.Ambient, view.LightColor, view.Parent = Color3.fromRGB(190, 180, 170), Color3.fromRGB(255, 245, 230), board.frame
	local copy = desk and desk:Clone()
	local human = copy and copy:FindFirstChildOfClass("Humanoid")
	local root = copy and copy:FindFirstChild("HumanoidRootPart")
	if human and root then
		for _, thing in copy:GetDescendants() do if thing:IsA("LuaSourceContainer") or thing.Name == "Collision" then thing:Destroy() end end
		local world = Instance.new("WorldModel")
		world.Parent = view
		root.Anchored = true
		copy:ScaleTo(1) -- (as EmoteShop: on a scaled-up avatar Roblox scales a move's hip travel twice, and it left the picture)
		for _, joint in copy:GetDescendants() do
			if joint:IsA("Motor6D") or joint:IsA("AnimationConstraint") then joint.Transform = CFrame.identity end
		end
		copy:PivotTo(CFrame.new())
		copy.Parent = world
		local tall = desk:GetExtentsSize().Y / desk:GetScale() -- (the copy's own box is still the giant's just after ScaleTo)
		local camera = Instance.new("Camera")
		camera.FieldOfView, camera.Parent, view.CurrentCamera = 40, view, camera
		camera.CFrame = CFrame.lookAt(root.Position + root.CFrame.LookVector * tall * 1.7 + Vector3.yAxis * tall * 0.15, root.Position + Vector3.yAxis * tall * 0.08)
		local animator = human:FindFirstChildOfClass("Animator") or Instance.new("Animator", human)
		local function play(id, looped)
			local clip = Instance.new("Animation")
			clip.AnimationId = id
			local ok, track = pcall(animator.LoadAnimation, animator, clip)
			if ok then track.Priority, track.Looped = Enum.AnimationPriority.Action4, looped; track:Play(0.1) end
			return ok and track or nil
		end
		local hand = copy:FindFirstChild("LeftHand") or copy:FindFirstChild("Left Arm")
		if gloat and hand then -- (PlaneDeaths' paper ball: white blocks turned every which way)
			for i = 1, 4 do
				local piece = Instance.new("Part")
				piece.Size, piece.Color, piece.Material, piece.CanCollide = Vector3.one * tall * 0.11, Color3.fromRGB(240, 238, 232), Enum.Material.SmoothPlastic, false
				piece.CFrame = hand.CFrame * CFrame.new(0, -tall * 0.07, 0) * CFrame.Angles(i * 1.1, i * 0.7, i * 1.9)
				local weld = Instance.new("WeldConstraint")
				weld.Part0, weld.Part1, weld.Parent = hand, piece, piece
				piece.Parent = copy
			end
		end
		if gloat then
			play(POINT, false)
			task.delay(1.6, function() if copy.Parent then play(LAUGH, true) end end)
		else play(Clips.GoodGameWave, true) end
	else view:Destroy() end
	hold(4.5)
	board.leave()
end

-- `item`: the new gun or plane, else the token; view: UnlockMoment.view; tokens: "1 Upgrade Token" when the level brought one.
function MatchNotices.unlock(level, item, view, tokens)
	queue(60, function()
		local board = slam("Unlock", 540, "unlock", "LEVEL " .. level .. "!", nil, true)
		Audio.play("ding")
		local plate = PaperUI.image(board.frame, "Plate", Assets.shop.circlePale, 18, board.height / 2 - 61, 122, 122)
		plate.ZIndex = 2
		local picture, turn = view(board.frame, item, 26, board.height / 2 - 53, 106, 106)
		picture.ZIndex = 3
		turn(0.6)
		local token = item.kind == "token"
		local what = token and "You got" or (item.conditions and "New upgrades" or item.kind == "class" and "New plane" or item.kind == "weapons" and "New weapon" or "New booster") .. (tokens and ", and " .. tokens:lower() or "") .. "!"
		local how = (token or item.conditions) and "Use it in the Hangar." or item.kind == "class" and "Fly it: Hangar, then Ready-made planes." or item.free and "It's on your hangar's workbench." or "Buy it with Paper in the Hangar."
		for i, row in { { what, 20, 38, 33, GOLD }, { item.part.name, 53, 54, 48 }, { how, 108, 34, 26 } } do
			local label = board.say("Line" .. i, row[1], 146, row[2], 376, row[3], row[4], row[5])
			PaperUI.fitWords(label, 376)
		end
		hold(4.5)
		board.leave()
	end)
end

local SHOW = {
	bounty = { 8, bounty }, bountyBack = { 150, back }, challengeAsk = { ANSWER - 3, asked }, challengeOn = { 6, on },
	challengeEnd = { 60, ended }, challengeSaid = { 30, said }, -- (they wait for the winners' scene to end)
}
function MatchNotices.show(event)
	local how = SHOW[event.kind]
	if not how then return end
	event.at = os.clock()
	-- (a bounty given back at the round's end arrives just before the winners' scene takes the screen: let that start first)
	task.delay(event.kind == "bountyBack" and 1.5 or 0, queue, how[1], function() how[2](event) end)
end

function MatchNotices.start()
	gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "MatchNotices", false, true, 12
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
		for _, event in events do MatchNotices.show(event) end
	end)
end

return MatchNotices
