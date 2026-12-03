-- Studio-only checks. F8: show or hide the dev buttons (hidden at start, Alan 2026-11-18: they covered the phone test).
-- Shift+F8: photo mode (cycle 8 fixed viewpoints), F6: back to the live camera.
-- F9: performance overlay. F7: test autopilot that flies a loop of the room with no mouse.
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local FlightState = require(script.Parent.FlightController).state
local DevTools = {}

-- Fixed viewpoints compared against the reference image between changes. No `from` = live chase camera.
-- Screenshots of the latest set live in the git-ignored captures/ folder (overwrite; keep no history).
DevTools.views = {
	{ name = "1-spawn-desk", from = Vector3.new(-160, 175, 640), to = Vector3.new(-225, 125, 880) },
	{ name = "2-city-overview", from = Vector3.new(0, 590, 1080), to = Vector3.new(0, 40, -150) },
	{ name = "3-low-avenue", from = Vector3.new(-20, 45, 620), to = Vector3.new(-20, 60, -350) },
	{ name = "4-fly-through-hole", from = Vector3.new(-120, 180, 560), to = Vector3.new(-120, 180, 250) },
	{ name = "5-window-side", from = Vector3.new(-950, 300, 950), to = Vector3.new(-1404, 330, -250) },
	{ name = "6-chalkboard-wall", from = Vector3.new(120, 380, -640), to = Vector3.new(0, 300, -1097) },
	{ name = "7-chase-dogfight" },
	{ name = "8-hangar", screen = "hangar" },
}
-- Test autopilot routes: a lap above the city, and a lap hugging the walls and ceiling (camera clipping check).
DevTools.routes = {
	loop = { Vector3.new(-1000, 320, -750), Vector3.new(1000, 320, -750), Vector3.new(1000, 320, 650), Vector3.new(-1000, 320, 650) },
	hug = { Vector3.new(-1300, 570, 1000), Vector3.new(-1300, 570, -1000), Vector3.new(1300, 570, -1000), Vector3.new(1300, 250, 1000) },
	-- through the ceiling ducts (config world.ducts rooms): up vent J heading south, west over two light grilles,
	-- north, east, down vent M
	duct = { reach = 70, Vector3.new(-200, 480, 400), Vector3.new(900, 450, 700), Vector3.new(1060, 380, 280), Vector3.new(1060, 560, 10),
		Vector3.new(1060, 700, -170), Vector3.new(1060, 698, -550), Vector3.new(260, 698, -550), Vector3.new(-460, 698, -550),
		Vector3.new(-460, 698, 160), Vector3.new(-460, 698, 740), Vector3.new(140, 698, 740), Vector3.new(380, 480, 740), Vector3.new(600, 350, 400) },
	-- up vent D heading east, south down the long duct and through the round pipe, east, down vent J
	pipe = { reach = 70, Vector3.new(-700, 480, 200), Vector3.new(-1000, 430, 600), Vector3.new(-840, 420, 740), Vector3.new(-660, 470, 740),
		Vector3.new(-480, 640, 740), Vector3.new(-350, 698, 740), Vector3.new(260, 698, 740), Vector3.new(260, 698, 300), Vector3.new(260, 698, 50),
		Vector3.new(260, 698, -300), Vector3.new(260, 698, -550), Vector3.new(700, 698, -550), Vector3.new(1060, 698, -550),
		Vector3.new(1060, 698, -220), Vector3.new(1060, 470, 10), Vector3.new(700, 350, 300) },
	-- up vent M heading east, south through the fan against its air, down vent J
	fan = { reach = 70, Vector3.new(-200, 480, 400), Vector3.new(-300, 430, 740), Vector3.new(80, 470, 740), Vector3.new(240, 640, 740),
		Vector3.new(380, 698, 740), Vector3.new(1060, 698, 740), Vector3.new(1060, 698, -20), Vector3.new(1060, 470, -200), Vector3.new(700, 350, -100) },
}

function DevTools.start(menu)
	-- F8: show or hide every dev button, the corner switch and the hangar's dev panel (FlightHUD) together; hidden at start
	-- (Alan 2026-11-18: they covered the phone test). Wherever the server marks the player Dev (Studio, or the owner live).
	local player = Players.LocalPlayer
	Input.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.F8 and not Input:IsKeyDown(Enum.KeyCode.LeftShift) and player:GetAttribute("Dev") then
			player:SetAttribute("DevShown", not player:GetAttribute("DevShown"))
		end
	end)
	if not RunService:IsStudio() then return end
	local camera = workspace.CurrentCamera
	local view = 0
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.Enabled, gui.DisplayOrder = "DevPerf", false, true, false, 50
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local text = Instance.new("TextLabel")
	text.Size, text.Position, text.BackgroundTransparency = UDim2.fromOffset(330, 74), UDim2.new(1, -350, 0, 60), 0.3
	text.BackgroundColor3, text.TextColor3, text.Font, text.TextSize = Color3.new(0, 0, 0), Color3.new(1, 1, 1), Enum.Font.Code, 14
	text.TextXAlignment, text.Parent = Enum.TextXAlignment.Left, gui

	function DevTools.setView(index)
		view = index
		local entry = DevTools.views[index]
		Root:SetAttribute("PhotoMode", entry ~= nil and entry.from ~= nil)
		Root:SetAttribute("PhotoView", entry and entry.name or nil)
		if entry and entry.screen and menu then menu.show(entry.screen) end
	end
	RunService:BindToRenderStep("PhotoMode", Enum.RenderPriority.Camera.Value + 2, function()
		local entry = DevTools.views[view]
		local custom = Players.LocalPlayer:GetAttribute("DevCamera")
		if custom or entry and entry.from then
			camera.CameraType = Enum.CameraType.Scriptable
			camera.CFrame = custom or CFrame.lookAt(entry.from, entry.to)
			camera.FieldOfView = 70
		end
	end)

	-- Rolling 60-second window of client frame times; server frame time comes from the server.
	local frames, window = {}, 60
	function DevTools.perf()
		local now, total, sorted = os.clock(), 0, {}
		while frames[1] and now - frames[1].at > window do table.remove(frames, 1) end
		for _, frame in ipairs(frames) do total += frame.dt; table.insert(sorted, frame.dt) end
		table.sort(sorted)
		local count = #sorted
		return {
			fps = count > 0 and count / total or 0,
			p95Ms = count > 0 and sorted[math.max(1, math.ceil(count * 0.95))] * 1000 or 0,
			seconds = total,
			serverMs = Root:GetAttribute("ServerFrameMs") or 0,
			serverP95Ms = Root:GetAttribute("ServerFrameP95Ms") or 0,
		}
	end
	local refresh, logged = 0, os.clock()
	RunService.RenderStepped:Connect(function(dt)
		table.insert(frames, { at = os.clock(), dt = dt })
		refresh += dt
		if refresh < 0.5 then return end
		refresh = 0
		local p = DevTools.perf()
		Players.LocalPlayer:SetAttribute("DevPerf", string.format("%.1f,%.2f,%.1f,%.2f,%.0f", p.fps, p.p95Ms, p.serverMs, p.serverP95Ms, p.seconds))
		text.Text = string.format(" FPS %.1f   p95 frame %.1f ms\n server frame %.1f ms  p95 %.1f\n window %.0fs   view %s", p.fps, p.p95Ms, p.serverMs, p.serverP95Ms, p.seconds, Root:GetAttribute("PhotoView") or "-")
		if gui.Enabled and os.clock() - logged >= window then
			logged = os.clock()
			print(string.format("[Perf] %ds: %.1f FPS, p95 %.1f ms, server %.1f ms (p95 %.1f)", window, p.fps, p.p95Ms, p.serverMs, p.serverP95Ms))
		end
	end)

	function DevTools.autopilot(route)
		local points, target = DevTools.routes[route], 1
		FlightState.aimOverride = points and function(body)
			if (points[target] - body.Position).Magnitude < (points.reach or 180) then target = target % #points + 1 end
			return (points[target] - body.Position).Unit
		end or nil
	end

	-- Studio MCP commands run in a separate Lua VM, so they drive these tools through player attributes.
	player:GetAttributeChangedSignal("DevView"):Connect(function() DevTools.setView(player:GetAttribute("DevView") or 0) end)

	-- Alan's dev switch (2026-11-12): bottom right, shown with F8, Studio only (the server checks too): his level
	-- account (workspace DevAccountLevel, default 12) <-> everything unlocked, to look at any part in the Hangar.
	local switchGui = Instance.new("ScreenGui")
	switchGui.Name, switchGui.ResetOnSpawn, switchGui.IgnoreGuiInset, switchGui.DisplayOrder = "DevSwitch", false, true, 90
	switchGui.Parent = player.PlayerGui
	local switch = Instance.new("TextButton")
	switch.Name, switch.AnchorPoint, switch.Position, switch.Size = "Switch", Vector2.new(1, 1), UDim2.new(1, -10, 1, -10), UDim2.fromOffset(230, 40)
	switch.BackgroundColor3, switch.TextColor3, switch.Font, switch.TextSize = Color3.fromRGB(45, 32, 26), Color3.new(1, 1, 1), Enum.Font.GothamBold, 15
	switch.AutoButtonColor, switch.Parent = true, switchGui
	Instance.new("UICorner", switch).CornerRadius = UDim.new(0, 10)
	local function label()
		switchGui.Enabled = player:GetAttribute("DevShown") == true and player:GetAttribute("Dev") == true and player:GetAttribute("DevAll") ~= nil
		switch.Text = player:GetAttribute("DevAll") == false and "Dev: level " .. (player:GetAttribute("Level") or "?") .. " account" or "Dev: everything unlocked"
	end
	for _, key in { "Dev", "DevAll", "Level", "DevShown" } do player:GetAttributeChangedSignal(key):Connect(label) end
	label()
	switch.Activated:Connect(function() Root:WaitForChild("RoundAction"):FireServer("devAll") end)
	-- Above it (Alan 2026-11-13, to see and hear a gift arrive): two pretend gifts from pretend friends, on the main menu.
	local gift = switch:Clone()
	gift.Name, gift.Position, gift.Text, gift.Parent = "Gift", UDim2.new(1, -10, 1, -58), "Dev: send me a gift", switchGui
	gift.Activated:Connect(function()
		local now = require(script.Parent.GiftMoment).pretend("xp_boost_60m,paper_pack_5000")
		gift.Text = now and "Dev: send me a gift" or "Gift waits at the main menu"
		task.delay(3, function() gift.Text = "Dev: send me a gift" end)
	end)
	-- Above that (Alan 2026-11-13, skins test): wear each skin that has a picture or a shape (the crane, the Dragon) on your
	-- own plane, unsaved; the server wears it too, so a shape skin's hits and crashes follow it (HangarService "devSkin").
	local skinButton = switch:Clone()
	skinButton.Name, skinButton.Position, skinButton.Text, skinButton.Parent = "Skin", UDim2.new(1, -10, 1, -106), "Dev: skin: yours", switchGui
	local Looks = require(Root.Shared.LooksRules)
	player:GetAttributeChangedSignal("DevSkin"):Connect(function()
		local id = player:GetAttribute("DevSkin")
		local item = Looks.item(id)
		skinButton.Text = "Dev: skin: " .. (item and item.name or id == "" and "plain" or "yours")
	end)
	local skinTurn = 0
	skinButton.Activated:Connect(function()
		local list = {}
		local SkinShapes = require(script.Parent.SkinShapes)
		for _, skin in Looks.config().skins do
			if Looks.item(skin.id).picture or SkinShapes.has(skin.id) then table.insert(list, skin.id) end
		end
		table.insert(list, "")
		skinTurn = skinTurn % #list + 1
		require(script.Parent.PlaneLooks).setDevSkin(list[skinTurn])
		Root:WaitForChild("RoundAction"):FireServer("devSkin", list[skinTurn])
	end)
	-- Above that (Alan 2026-11-16, trails test): every plane on this screen wears each drawn trail in turn, unsaved.
	local trailButton = switch:Clone()
	trailButton.Name, trailButton.Position, trailButton.Text, trailButton.TextSize, trailButton.Parent = "Trail", UDim2.new(1, -10, 1, -154), "Dev: trail: each its own", 14, switchGui
	local trailTurn, trailIds = 0, {}
	for id in require(Root.Generated.Trails).trails do table.insert(trailIds, id) end
	table.sort(trailIds)
	player:GetAttributeChangedSignal("DevTrail"):Connect(function()
		local item = Looks.item(player:GetAttribute("DevTrail"))
		trailButton.Text = "Dev: trail: " .. (item and item.name or "each its own")
	end)
	trailButton.Activated:Connect(function()
		trailTurn = (trailTurn + 1) % (#trailIds + 1)
		local id = trailIds[trailTurn]
		player:SetAttribute("DevTrail", id)
	end)
	local missionsButton = switch:Clone()
	missionsButton.Name, missionsButton.Position, missionsButton.Text, missionsButton.Parent =
		"Missions", UDim2.new(1, -10, 1, -202), "Dev: finish missions", switchGui
	missionsButton.Activated:Connect(function() Root:WaitForChild("RoundAction"):FireServer("devFinishMissions") end)
	-- The next match you finish also finishes one daily mission, so the report card shows its tick slip through the real
	-- match-end path (Alan 2026-11-18). One press, one mission; the button says when one is waiting.
	local nextButton = switch:Clone()
	nextButton.Name, nextButton.Position, nextButton.Parent = "MissionNextMatch", UDim2.new(1, -10, 1, -250), switchGui
	local function nextText()
		nextButton.Text = player:GetAttribute("DevMissionNextMatch") and "Dev: mission next match (set)" or "Dev: mission next match"
	end
	nextText()
	player:GetAttributeChangedSignal("DevMissionNextMatch"):Connect(nextText)
	nextButton.Activated:Connect(function() Root:WaitForChild("RoundAction"):FireServer("devMissionNextMatch") end)
	-- One treasure map stop's worth of match time per press (the map is 2 hours long).
	local playtimeButton = switch:Clone()
	playtimeButton.Name, playtimeButton.Position, playtimeButton.Text, playtimeButton.Parent =
		"Playtime", UDim2.new(1, -10, 1, -298), "Dev: +7.5 min playtime", switchGui
	playtimeButton.Activated:Connect(function() Root:WaitForChild("RoundAction"):FireServer("devPlaytime") end)
	-- The whole map at once (16 stops), so the chest on the X can be opened.
	local fillButton = switch:Clone()
	fillButton.Name, fillButton.Position, fillButton.Text, fillButton.Parent =
		"PlaytimeFill", UDim2.new(1, -10, 1, -346), "Dev: fill the treasure map", switchGui
	fillButton.Activated:Connect(function()
		-- (0.3 s apart: the server's click budget lets six quick ones through, then one per 0.25 s, and drops the rest)
		for _ = 1, 16 do Root:WaitForChild("RoundAction"):FireServer("devPlaytime"); task.wait(0.3) end
	end)
	-- The chest's opening on its own, whatever the map says (Alan 2026-11-29). A prize is given only if the map's
	-- chest really is ready (fill the map first); Open now on a won chest only closes here.
	local chestButton = switch:Clone()
	chestButton.Name, chestButton.Position, chestButton.Text, chestButton.Parent =
		"OpenChest", UDim2.new(1, -10, 1, -394), "Dev: open chest", switchGui
	local devChest
	chestButton.Activated:Connect(function()
		local PickOne = require(script.Parent.PickOne)
		devChest = devChest or PickOne.new(player:WaitForChild("PlayerGui"), {
			take = function(choice) Root:WaitForChild("RoundAction"):FireServer("takePlaytime", choice) end,
			openChest = function() end,
		})
		devChest.shut()
		devChest.open()
	end)
	-- Alan's ranks playtest (2026-11-30): each press shows the next rank's "RANK UP!" level-up note (5, 10 ... 45, then
	-- round again). Only the note: nothing is saved or unlocked.
	-- The launch throw's sounds, picked by ear (Alan 2026-12-02; docs/playtests/2026-12-02-launch-throw-first-play.md):
	-- a second column, one button a moment. Each click steps to that moment's next candidate (Pro Sound Effects, in
	-- Roblox's licensed library), plays it alone and says which; the next LAUNCH uses it. A candidate is levelled the
	-- first time it comes up: played once in silence to find how loud the recording is and where its sound starts
	-- (library recordings differ tenfold), and its numbers go to the Output for baking into Audio.luau once picked.
	-- To delete, with the candidates not picked, when he has chosen.
	do
		local Audio = require(script.Parent.Audio)
		local quietly = Instance.new("SoundGroup")
		quietly.Name, quietly.Volume, quietly.Parent = "DevMeasure", 0, game:GetService("SoundService")
		-- Round 1 (2026-12-03): doors 2 of 3, the throw 1 of 3, the grab took the pull-back's third; none fitted the
		-- pull-back or the slam. Round 2: five new ones each for those two. The picked three have one entry each: it
		-- is levelled and put in when Play starts, so the throw plays them at a measured loudness in Studio.
		local moments = { -- name in Audio, how loud against the others, candidates { id, what was recorded }
			{ "Doors", "throwDoors", 0.7, { { 9125723307, "Paper Movement Grabs Flips (picked)" } } },
			{ "Grab", "throwGrab", 1.4, { { 9120972321, "Wood Whoosh Slicing Air 4 (picked)" } } },
			{ "Pull", "throwPull", 0.6, { { 9118745348, "Rubber Stretch 10" }, { 9125407239, "Bow Stretches Wood Creaking" }, { 9118158081, "Reversed Whoosh Hissing Burst 1" },
				{ 9119707097, "Swish Suck Reversed Swoosh Impact 1" }, { 9120768247, "Wind Suck Backwards Build Up 4" } } },
			{ "Slam", "throwSlam", 2, { { 9116329674, "Low Impacts 1" }, { 9126087850, "Synth Whomp Boomy 1" }, { 9113551983, "Boom Thump Rattling Impacts 4" },
				{ 9114081009, "Dinosaur Footsteps Boomy Thumps 22" }, { 9117982781, "Pyro Explosion 3" } } },
			{ "Throw", "throwGo", 0.9, { { 9120728815, "Whoosh Heavy Punches 1 (picked)" } } },
		}
		local function levelled(candidate, weight)
			if candidate.definition then return candidate.definition end
			local sound = Instance.new("Sound")
			sound.SoundId, sound.SoundGroup, sound.Parent = "rbxassetid://" .. candidate[1], quietly, quietly
			local waited = os.clock()
			while not sound.IsLoaded and os.clock() - waited < 5 do task.wait() end
			sound:Play()
			local samples, peak = {}, 1
			local began = os.clock()
			while os.clock() - began < math.min(sound.TimeLength, 2) + 0.05 do
				local loud = sound.PlaybackLoudness
				table.insert(samples, { sound.TimePosition, loud })
				peak = math.max(peak, loud)
				task.wait()
			end
			local start, finish = 0, sound.TimeLength
			for _, sample in samples do if sample[2] > peak * 0.12 then start = math.max(0, sample[1] - 0.03); break end end
			for i = #samples, 1, -1 do if samples[i][2] > peak * 0.08 then finish = samples[i][1] + 0.05; break end end
			sound:Destroy()
			local volume = math.clamp(260 / peak, 0.15, 5) * weight
			candidate.definition = { candidate[1], 1, volume, math.clamp(finish - start, 0.15, 1.6), start = start }
			print(string.format("throw sound %s (%d): peak %.0f, volume %.2f, from %.2f s for %.2f s", candidate[2], candidate[1], peak, volume, start, finish - start))
			return candidate.definition
		end
		for row, moment in moments do
			local label, name, weight, candidates = table.unpack(moment)
			local button = switch:Clone()
			button.Name, button.Position, button.Text, button.TextSize, button.Parent =
				"Throw" .. label, UDim2.new(1, -250, 1, -10 - (row - 1) * 48), "Dev: throw " .. label:lower() .. ": as it is", 13, switchGui
			button.Size = UDim2.fromOffset(400, 40) -- (room for the recording's name)
			local index, busy = 0, false
			if #candidates == 1 then -- picked: in from the start
				index = 1
				button.Text = string.format("Dev: throw %s: %s", label:lower(), candidates[1][2])
				task.spawn(function() Audio.define(name, levelled(candidates[1], weight)) end)
			end
			button.Activated:Connect(function()
				if busy then return end
				busy = true
				index = index % #candidates + 1
				Audio.define(name, levelled(candidates[index], weight))
				Audio.play(name)
				button.Text = string.format("Dev: throw %s %d: %s", label:lower(), index, candidates[index][2])
				busy = false
			end)
		end
	end
	local rankButton = switch:Clone()
	rankButton.Name, rankButton.Position, rankButton.Text, rankButton.Parent =
		"RankUp", UDim2.new(1, -10, 1, -442), "Dev: rank up", switchGui
	local rankTurn = 0
	rankButton.Activated:Connect(function()
		rankTurn = rankTurn % 9 + 1
		Root:SetAttribute("DevLevelNote", rankTurn * 5)
	end)
	-- DevScreen "screen" or "screen:page" (e.g. "hangar:customize" opens the binder).
	-- Tally marks and the daily gift without hours of play (Alan 2026-12-02). The red "end" buttons in a match count
	-- as a properly played match for you in Studio (RoundRuntime), so the report card's marks can be seen at once.
	for index, dev in { { "TallyOne", "Dev: +1 tally mark", "devTally", 1 }, { "TallyAll", "Dev: 20 tally marks", "devTally", 20 },
		{ "TallyRub", "Dev: rub out tally marks", "devTally", 0 }, { "NextDay", "Dev: next day (daily gift)", "devNextDay" } } do
		local button = switch:Clone()
		button.Name, button.Position, button.Text, button.Parent = dev[1], UDim2.new(1, -10, 1, -442 - index * 48), dev[2], switchGui
		button.Activated:Connect(function() Root:WaitForChild("RoundAction"):FireServer(dev[3], dev[4]) end)
	end
	player:GetAttributeChangedSignal("DevScreen"):Connect(function()
		local screen, page = string.match(player:GetAttribute("DevScreen") or "", "^([^:]+):?(.*)$")
		if menu and screen then menu.show(screen, false, page ~= "" and page or nil) end
	end)
	player:GetAttributeChangedSignal("DevPractice"):Connect(function() require(script.Parent.Tutorial).begin() end)
	player:GetAttributeChangedSignal("DevAutopilot"):Connect(function() DevTools.autopilot(player:GetAttribute("DevAutopilot")) end)
	player:GetAttributeChangedSignal("DevAim"):Connect(function()
		local aim = player:GetAttribute("DevAim")
		FlightState.aimOverride = aim and function() return aim end or nil
	end)
	-- DevAimLead: steer at the HUD's left-click lead ring (the orange ring) when there's clear air to it, else fly the
	-- loop above the city (Alan 2026-10-21: chasing bots through buildings isn't a test). DevFire is held only while the
	-- dot is on the ring by the HUD's own red test (nose line within 2 studs of it), so each shot asks "dot in the
	-- ring: did it hit?"; read the results from DevShotLog.
	player:GetAttributeChangedSignal("DevAimLead"):Connect(function()
		local Root = game.ReplicatedStorage.FlyFightPaper
		local pellet = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay)):get("pellet")
		local solid = RaycastParams.new()
		solid.FilterType = Enum.RaycastFilterType.Include
		solid.FilterDescendantsInstances = { workspace:FindFirstChild("Arena") or workspace:FindFirstChild("GreyboxRoom") }
		local points, target, changedAt = DevTools.routes.loop, 1, 0
		local function fire(on)
			if (player:GetAttribute("DevFire") == true) ~= on and os.clock() - changedAt > 0.1 then
				changedAt = os.clock()
				player:SetAttribute("DevFire", on)
			end
		end
		if not player:GetAttribute("DevAimLead") then FlightState.aimOverride = nil; fire(false); return end
		FlightState.aimOverride = function(body)
			local lead = FlightState.leadFor and FlightState.leadFor(pellet)
			local look = body.CFrame.LookVector
			local clear = lead and body.Position.Y > 150 and not workspace:Raycast(body.Position, look * 220, solid)
				and not workspace:Raycast(body.Position, lead - body.Position, solid)
			if clear then
				local reach = (lead - body.Position).Magnitude
				fire((body.Position + look * reach - lead).Magnitude <= 2)
				return (lead - body.Position).Unit
			end
			fire(false)
			if (points[target] - body.Position).Magnitude < 180 then target = target % #points + 1 end
			return (points[target] - body.Position).Unit
		end
	end)
	Input.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.F8 and Input:IsKeyDown(Enum.KeyCode.LeftShift) then DevTools.setView(view % #DevTools.views + 1)
		elseif input.KeyCode == Enum.KeyCode.F6 then DevTools.setView(0)
		elseif input.KeyCode == Enum.KeyCode.F9 then gui.Enabled = not gui.Enabled; logged = os.clock()
		elseif input.KeyCode == Enum.KeyCode.F7 then DevTools.autopilot(FlightState.aimOverride == nil and "loop" or nil)
		elseif input.KeyCode == Enum.KeyCode.F10 then DevTools.spectateNext() end
	end)

	-- F10: follow the next bot from behind and show what its brain is doing. F10 past the last bot, F6, Esc,
	-- Tab or opening the menu stops (Alan got stuck with only F6 as the way out).
	local watched
	local label = text:Clone()
	label.Position, label.Size, label.Visible = UDim2.new(0.5, -230, 0, 170), UDim2.fromOffset(460, 96), false
	label.Parent = gui.Parent:FindFirstChild("DevSpectate") or Instance.new("ScreenGui", gui.Parent)
	label.Parent.Name, label.Parent.ResetOnSpawn = "DevSpectate", false
	function DevTools.spectateNext()
		local bots = {}
		for _, model in ipairs(workspace:GetDescendants()) do
			if model:IsA("Model") and model:GetAttribute("BotIntent") then table.insert(bots, model) end
		end
		table.sort(bots, function(a, b) return a.Name < b.Name end)
		local index = table.find(bots, watched) or 0
		watched = bots[index + 1] -- nil after the last bot: back to your own view
		if not watched then DevTools.stopSpectating() end
	end
	function DevTools.stopSpectating()
		watched = nil
		camera.CameraType = Enum.CameraType.Custom -- your plane's camera takes over again if you are flying
	end
	Input.InputBegan:Connect(function(input)
		if watched and (input.KeyCode == Enum.KeyCode.F6 or input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Tab) then
			DevTools.stopSpectating()
		end
	end)
	Root:GetAttributeChangedSignal("OverlayOpen"):Connect(function() if watched then DevTools.stopSpectating() end end)
	RunService:BindToRenderStep("DevSpectate", Enum.RenderPriority.Camera.Value + 3, function()
		local root = watched and watched.Parent and watched:FindFirstChild("Root")
		label.Visible = root ~= nil
		if not root then return end
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.lookAt(root.CFrame:PointToWorldSpace(Vector3.new(0, 12, 45)), root.Position + root.CFrame.LookVector * 80)
		label.Text = string.format(" %s  (%s)\n %s  [%s]\n health %d  %s\n F10 next bot   F6 or Esc: stop", watched:GetAttribute("DisplayName") or watched.Name,
			tostring(watched:GetAttribute("Loadout")), tostring(watched:GetAttribute("BotIntent")), tostring(watched:GetAttribute("BotStyle")),
			watched:GetAttribute("Health") or 0, tostring(watched:GetAttribute("State")))
	end)
end
return DevTools
