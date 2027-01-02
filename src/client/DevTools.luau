-- Alan's dev menu (DevTools.menu): a small "Dev" button bottom right, for the player the server marks Dev (Studio, or
-- the owner's own account live); F8 hides or shows it. Studio-only checks: Shift+F8: photo mode (cycle 8 fixed viewpoints), F6: back to the live camera.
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

-- Alan's dev menu (2026-12-04): one small "Dev" button in the bottom-right corner opens a list of categories; a
-- category shows only its own buttons. Plain coded buttons (Alan: no art for a dev tool), phone-sized rows. Every
-- request it sends is checked on the server against the player's server-set Dev mark; `studio` rows need Studio's
-- pretend save (the server refuses them live), so they are left out of a live server's menu.
local ROW, WIDTH, GAP = 48, 300, 4
-- A Dev row that steps how much lower a Mythical's shot plays on medium or heavy guns (Audio.deep).
local function deepRow(key, label)
	local steps = { 1, 0.9, 0.85, 0.8, 0.7, 0.6, 0.5 }
	local function deep() return require(script.Parent.Audio).deep end
	return { function() return label .. " pitch: x" .. deep()[key] end, function()
		deep()[key] = steps[(table.find(steps, deep()[key]) or 0) % #steps + 1]
	end, studio = true }
end
function DevTools.menu(initialCategory)
	local player = Players.LocalPlayer
	local studio = RunService:IsStudio()
	local testing = require(Root.Shared.ServiceRules).testing(studio, game.GameId) -- (rows marked `test` work in FFP Test too)
	local function round(action, value) Root:WaitForChild("RoundAction"):FireServer(action, value) end
	local Looks = require(Root.Shared.LooksRules)
	local trailTurn, rankTurn, chest = 0, 0, nil
	-- Studio reviews register only models whose art is loaded in this Play session.
	-- Keep them out of ownership, purchases and the normal hangar catalog.
	local function reviews()
		return player.PlayerScripts:FindFirstChild("ReviewSkins")
	end
	local function currentSkin()
		local review = reviews()
		return (review and review:GetAttribute("Selected")) or player:GetAttribute("DevSkin")
	end
	local function skinChoices()
		local choices = {}
		local review = reviews()
		if review then
			for _, item in review:GetChildren() do
				table.insert(choices, {id=item.Name, name=item.Value, preview=true})
			end
			table.sort(choices, function(a,b) return a.name < b.name end)
		end
		local shapes = require(script.Parent.SkinShapes)
		for _, skin in Looks.config().skins do
			local item = Looks.item(skin.id)
			if item.picture or shapes.has(skin.id) then
				table.insert(choices, {id=skin.id, name=item.name})
			end
		end
		table.insert(choices, {id="", name="Plain"})
		return choices
	end
	local function chooseSkin(choice)
		local review = reviews()
		if review and not review:Invoke(choice.id) then return end
		if choice.preview then return end
		require(script.Parent.PlaneLooks).setDevSkin(choice.id)
		round("devSkin", choice.id)
	end
	local trailIds = {}
	for id in require(Root.Generated.Trails).trails do table.insert(trailIds, id) end
	table.sort(trailIds)
	local loudness -- the "Booster loudness" panel (made below, once the menu's own pieces exist)
	local noobGuns, noobTurn = require(Root.Generated.Catalog).weapons, 1
	local function hearNoob(gun) -- false: another one was started meanwhile
		local Audio = require(script.Parent.Audio)
		if not Audio.hold("old_" .. gun.id, gun.id, 1) then return false end
		if gun.id == "pencil" then task.wait(0.5); Audio.play("old_boom") end
		return true
	end
	local ROOM_MOVES, roomMove = { "look", "tap", "foot", "shrug", "scratch", "chin", "doodle", "draw", "pump", "slump" }, 0
	local function testRow(label, kind)
		return { function()
			if player:GetAttribute("InMatch") then return label .. ": main menu only" end
			return kind == "off" and not player:GetAttribute("TestAccount") and "You're on your real account" or label
		end, function() if not player:GetAttribute("InMatch") then round("devTest", kind) end end }
	end
	local brandNew = testRow("Brand-new player (test)", "new")
	brandNew.test, brandNew.close = true, true
	-- The Codes page as if you had never used a code, on the test account: use one and see all of it, as often as you like. Live too.
	-- And the Boosts page as somebody with both 2x passes and four bought boosts waiting: 3x (Alan 2026-12-30).
	local function testPage(label, kind, ...)
		local row, page = testRow(label, kind), table.pack(...)
		local ask = row[2]
		row.close = true
		row[2] = function()
			if player:GetAttribute("InMatch") then return end
			ask()
			task.delay(0.8, function() require(script.Parent.MenuController).show(table.unpack(page, 1, page.n)) end) -- (the copy is there)
		end
		return row
	end
	local codeAgain, triple = testPage("Try a code again (test)", "code", "shop", false, "Codes"), testPage("2x passes and bought boosts (test)", "triple", "boosts")
	local function stapleKick()
		for _, gun in require(Root.Generated.Catalog).weapons do if gun.id == "staple" then return gun.kick_deg end end
	end
	local BONUSES, bonus = { "rammed", "clutch", "turned_tables", "bodyguard", "beyond_bin", "class_dismissed", "walled_off", "final_bell",
		"avenged", "clean_fold", "teachers_pet", "most_wanted" }, 0
	local RAM_WAYS, ramWay = { "front", "side", "behind" }, 1
	-- A small map, alone in it with your own plane (again: back to the match), and how long it took to arrive here.
	local function smallMap(key)
		local began, towns = os.clock(), workspace:FindFirstChild("SmallTowns")
		local inside = towns and #towns:GetChildren() > 0
		round("devSmallMap", key)
		if inside or not towns then return end
		local town = towns.ChildAdded:Wait()
		local came = os.clock() - began
		while town.Parent and #town:GetDescendants() < (town:GetAttribute("Pieces") or math.huge) do task.wait() end
		local gui = Instance.new("ScreenGui")
		gui.Name, gui.DisplayOrder, gui.ResetOnSpawn, gui.Parent = "TownTime", 60, false, player.PlayerGui
		local words = Instance.new("TextLabel")
		words.AnchorPoint, words.Position, words.Size = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.16), UDim2.fromOffset(420, 34)
		words.BackgroundColor3, words.BackgroundTransparency, words.TextColor3 = Color3.new(), 0.35, Color3.new(1, 1, 1)
		words.Font, words.TextSize, words.Parent = Enum.Font.Code, 15, gui
		words.Text = string.format("%s: %d pieces, first after %.1f s, all after %.1f s", require(Root.Shared.SmallMaps)[key].name, town:GetAttribute("Pieces") or 0, came, os.clock() - began)
		task.delay(12, gui.Destroy, gui)
	end
	local CATEGORIES = {
		{ "Match", {
			-- What the phone says the thumb does, and what the plane makes of it (Alan 2026-12-29: a full push turned like a half one).
			{ "Stick: show the numbers", function()
				local old = player.PlayerGui:FindFirstChild("StickNumbers")
				if old then old:Destroy(); return end
				local Touch, State = require(script.Parent.TouchControls), require(script.Parent.FlightController).state
				local gui = Instance.new("ScreenGui")
				gui.Name, gui.DisplayOrder, gui.ResetOnSpawn, gui.Parent = "StickNumbers", 60, false, player.PlayerGui
				local words = Instance.new("TextLabel")
				words.AnchorPoint, words.Position, words.AutomaticSize = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.16), Enum.AutomaticSize.XY
				words.BackgroundColor3, words.BackgroundTransparency, words.TextColor3 = Color3.new(), 0.35, Color3.new(1, 1, 1)
				words.Font, words.TextSize, words.Parent = Enum.Font.Code, 15, gui
				local room = Instance.new("UIPadding")
				room.PaddingLeft, room.PaddingRight, room.PaddingTop, room.PaddingBottom, room.Parent = UDim.new(0, 10), UDim.new(0, 10), UDim.new(0, 8), UDim.new(0, 8), words
				local Input, from, far, moves, best, turned, nose, since, was, noseWas = game:GetService("UserInputService"), {}, 0, 0, 0, 0, 0, os.clock(), nil, nil
				local links = {
					Input.TouchStarted:Connect(function(touch) from[touch] = touch.Position end),
					Input.TouchMoved:Connect(function(touch) if from[touch] then moves += 1; far = math.max(far, (touch.Position - from[touch]).Magnitude) end end),
					Input.TouchEnded:Connect(function(touch) from[touch] = nil end),
					RunService.RenderStepped:Connect(function()
						best = math.max(best, Touch.stick.Magnitude)
						if was and State.aim then turned += math.deg(math.acos(math.clamp(was:Dot(State.aim), -1, 1))) end
						was = State.aim
						local mine = workspace:FindFirstChild("Planes") and workspace.Planes:FindFirstChild(tostring(player.UserId))
						local look = mine and mine:FindFirstChild("Root") and mine.Root.CFrame.LookVector
						if noseWas and look then nose += math.deg(math.acos(math.clamp(noseWas:Dot(look), -1, 1))) end
						noseWas = look
						local gone = os.clock() - since
						if gone < 0.5 then return end
						words.Text = string.format("finger moved %d points, %d reports\nstick %d%%   aim turns %d, plane %d a second\nsteering speed %.1f   help %d%%   enemy mark: %s", far, moves, best * 100, turned / gone, nose / gone, Root:GetAttribute("Sensitivity") or 1, (player:GetAttribute("EasyAim") or 0) * 100, State.leadPoint and "yes" or "no")
						far, moves, best, turned, nose, since = 0, 0, 0, 0, 0, os.clock()
						for touch in from do far = math.max(far, (touch.Position - from[touch]).Magnitude) end
					end),
				}
				gui.Destroying:Connect(function() for _, link in links do link:Disconnect() end end)
			end, test = true, close = true },
			{ "Small map: Fan Circle (in or out)", function() smallMap("fanCircle") end, test = true, close = true },
			{ "Fold cam (a bot folds you)", function() round("devFoldMe") end, close = true },
			-- The fold cam's weapon card as the buy moment (Alan's pick B, 2026-12-13): folded with a paid gun you don't have.
			{ "Fold cam, paid gun (Buy now)", function() round("devFoldMe", "paid") end, close = true },
			-- You fold the bot ahead of you, or the one with a bounty or WANTED on it: your first fold of the Play shows the FIRST FOLD! stamp (FirstFold).
			{ "Duel a bot (test)", function() round("devDuel") end, close = true },
			{ "Duel 2 v 2, bots (test)", function() round("devDuel", { sides = { { game:GetService("Players").LocalPlayer, "bot" }, { "bot", "bot" } } }) end, close = true },
			{ "Win this duel (while flying)", function() round("devWin") end, close = true },
			{ "Fold a bot (a marked one first)", function() round("devFoldBot") end, close = true },
			{ "End match now", function()
				Root:SetAttribute("DevFirstEmote", nil); Root:SetAttribute("DevRunnerUp", nil)
				round("endMatch")
			end },
			-- The winners' scene from either side (WinnersCrowd): clap and throw paper, or be hit and throw one back.
			{ "End match: you watch the winners", function() round("endMatch", "watch") end, close = true, test = true },
			{ "End match: you win it", function() round("endMatch", "win") end, close = true, test = true },
			-- How hard each staple kicks the aim up, changed in the air (Alan sets it by feel, 2026-12-22).
			{ function() return "Staple kick: " .. stapleKick() .. " degrees" end, function()
				local sizes = { 0.4, 0.5, 0.75, 1, 1.25, 1.5 }
				round("devNumbers", { ["weapons.staple.kick_deg"] = sizes[(table.find(sizes, stapleKick()) or 0) % #sizes + 1] })
			end, test = true },
			{ function() return "Beginner walls: " .. (Root:GetAttribute("RoomClass") == "rookie" and "on" or "off") end, function() round("devForgiving") end, test = true },
			-- How the bots of a beginner room meet you, by your takedowns, the number in brackets (BeginnerRules): 0, 5, 15, then off.
			{ function()
				if Root:GetAttribute("RoomClass") ~= "rookie" then return "Beginner bots: off" end
				local n = player:GetAttribute("Takedowns") or 0
				local rows = require(Root.Generated.Gameplay).bots.beginner.rows
				return "Beginner bots: " .. (n < rows[1].below and "easiest" or n < rows[2].below and "middle" or "normal") .. " (" .. n .. ")"
			end, function() round("devTakedowns") end, test = true },
			-- How much aim help you get right now (AimTuner): only shown, it moves a little between matches.
			{ function() return string.format("Aim help now: %d%%", math.round((player:GetAttribute("EasyAim") or 0) * 100)) end, function() end, test = true },
			-- Plane into plane (docs/plan/PLANE-COLLISION-PLAN.md): your screen decides against bots, or today's rule; and a bot
			-- flown at you from ahead, the side or behind, one after the other.
			{ function() return "Ramming bots: " .. (Root:GetAttribute("ScreenRams") == "on" and "new rule" or "old rule") end, function() round("devRams") end, test = true },
			{ function() return "Send a bot at me: " .. RAM_WAYS[ramWay] end, function()
				round("devRamBot", RAM_WAYS[ramWay])
				ramWay = ramWay % #RAM_WAYS + 1
			end, close = true, test = true },
			{ "Next: free-for-all", function() round("devMode", "FFA") end },
			{ "Next: team match", function() round("devMode", "TDM") end },
			{ "Next: airspace", function() round("devMode", "CONTROL") end },
			{ "Next: Paper Grab", function() round("devMode", "GRAB") end },
			{ "Next: Ink Spill", function() round("devMode", "INK") end },
			{ "Next: Homework", function() round("devMode", "HOMEWORK") end },
			{ "Next: Gold Rush", function() round("devMode", "GOLD") end },
			{ "Next: Last Plane", function() round("devMode", "LAST") end },
			{ "Next: Blimp", function() round("devMode", "BLIMP") end },
			{ "The blimp wins (in 40 s)", function() round("devMode", "BLIMPEND") end },
			{ "Airspace: next zone spot", function() round("devMode", "NEXTSPOT") end },
			-- The combo chain in the Hangar Range (which pays no points): its folds act out the chain on screen (ScorePopups).
			{ function() return "Range combos: " .. (player:GetAttribute("DevRangeCombo") and "on" or "off") end,
				function() player:SetAttribute("DevRangeCombo", not player:GetAttribute("DevRangeCombo") or nil) end, studio = true },
		} },
		{ "Marks and bonuses", {
			-- Every plane torn as if it had lost that many tenths of its health (PaperBites); off again after nine.
			{ function() return "Tear every plane: " .. (Root:GetAttribute("DevTorn") or "off") end, function()
				local n = (Root:GetAttribute("DevTorn") or 0) + 1
				Root:SetAttribute("DevTorn", if n > 9 then nil else n)
			end, studio = true },
			-- The marks and bonuses without earning them (Alan 2026-12-16: "a pain ... to wait for a plane to shoot you down
			-- that many times"). The marks are real: folding the wanted bot pays, the rival's count goes on from there.
			{ "Rival folds you (fold cam)", function() round("devFoldMe", "rival") end, close = true, test = true },
			{ "Mark a bot: RIVAL", function() round("devMark", "rival") end, test = true },
			{ "Mark a bot: WANTED", function() round("devMark", "wanted") end, test = true },
			{ "Mark me: WANTED", function() round("devMark", "me") end, test = true },
			-- A bot puts 300 Paper on the nearest bot, or on you: the notice, the BOUNTY mark, and real Paper when you fold it.
			{ "Bounty: 300 on a bot", function() round("devMark", "bounty") end, close = true, test = true },
			{ "Somebody asks you to a duel", function() round("devMark", "duelMe") end, close = true, test = true },
			-- Every bot that folds you, or that you fold, sends a reaction; and each of the six arriving, without a fold.
			{ function() return "Bots always react: " .. (Root:GetAttribute("DevReact") and "on" or "off") end, function() round("devMark", "reactions") end, test = true },
			{ "Show a reaction (the next of six)", function() require(script.Parent.Reactions).demo() end, studio = true },
			{ "Bounty: 300 on me", function() round("devMark", "bountyMe") end, close = true, test = true },
			{ function() return "Show a bonus: " .. BONUSES[bonus % #BONUSES + 1]:gsub("_", " ") end, function()
				bonus = bonus % #BONUSES + 1
				require(script.Parent.ScorePopups).demo(BONUSES[bonus])
			end, studio = true },
		} },
		{ "Bots", {
			-- A small match to try things on one plane (Alan 2026-12-16): all, 1, 2, 3, 5, none, at once.
			{ function()
					local bots = Root:GetAttribute("DevBots")
					return "Bots in the match: " .. (bots == nil and "all" or bots == 0 and "none" or bots)
				end,
				function() round("devBots") end, test = true },
			-- Easy targets, to try ramming (BotService:steer).
			{ function() return "Bots fly straight: " .. (Root:GetAttribute("DevStraight") and "on" or "off") end, function() round("devStraight") end, test = true },
			-- Every bot a Cardboard Gunship: big targets, to try ramming (BotService.deal).
			{ function() return "Cardboard bots: " .. (Root:GetAttribute("DevCardboard") and "on" or "off") end, function() round("devCardboard") end, test = true },
			-- Regulars, Veterans and Aces only, every build (BotService MIXED_SKILLS).
			{ "High-level bots", function() Root:WaitForChild("FlightAction"):FireServer("mixedBots") end },
			-- Your bot level (PilotRating): 1, 2.5, 4, 5, then your saved one; the bots are dealt again from it.
			{ function()
					return "Your bot level: " .. (player:GetAttribute("DevPilotLevel") or "saved") .. " (" .. (Root:GetAttribute("DevBotMix") or "?") .. ")"
				end,
				function() round("devPilotLevel") end, test = true },
		} },
		-- Marketing clips (Director): record the match, then replay it exactly with a scripted camera. The replay is
		-- one-way: the live planes stay hidden until Play stops.
		{ "Director", {
			{ function()
					local D = require(script.Parent.Director)
					return D.recording() and "Stop recording" or "Record the match"
				end,
				function() require(script.Parent.Director).record() end, studio = true },
			{ "Replay the take (follow the top pilot)", function() require(script.Parent.Director).replay() end, close = true, studio = true },
			{ "Replay: next pilot", function()
					local D = require(script.Parent.Director)
					D.pick = (D.pick or 0) % math.max(#D.heroes(), 1) + 1
					D.replay({ hero = D.heroes()[D.pick] })
				end, close = true, studio = true },
			{ "Replay: the scene's shots", function()
					local D = require(script.Parent.Director)
					D.replay(D.scene)
				end, close = true, studio = true },
			{ "Stop the replay", function() require(script.Parent.Director).cut() end, studio = true },
		} },
		{ "Room", {
			-- The match look (RoomLook) against today's, while flying.
			{ function() return "Look: " .. (player:GetAttribute("DevTodayLook") and "today's" or "new") end,
				function() player:SetAttribute("DevTodayLook", not player:GetAttribute("DevTodayLook") or nil) end },
			-- What a slow phone sees (LightMode): the plain room, simple far planes, far decoration at rest.
			{ function() return "Light mode: " .. (Root:GetAttribute("LightMode") and "on" or "off") end,
				function() player:SetAttribute("DevLight", not Root:GetAttribute("LightMode")) end },
			{ function() return require(script.Parent.LightMode).readout() end, function() end },
			-- The kids at the desks (RoomLife): off shows the old frozen sitting pose, to compare.
			{ function() return "Room life: " .. (player:GetAttribute("DevRoomLifeOff") and "off" or "on") end,
				function() player:SetAttribute("DevRoomLifeOff", not player:GetAttribute("DevRoomLifeOff") or nil) end, studio = true },
			-- Every kid does this move now; each click shows the next one.
			{ function() return "Show a move: " .. ROOM_MOVES[roomMove % #ROOM_MOVES + 1] end, function()
				roomMove = roomMove % #ROOM_MOVES + 1
				player:SetAttribute("DevRoomMove", ROOM_MOVES[roomMove]); player:SetAttribute("DevRoomMoveAt", os.clock())
			end, studio = true },
			-- At your desk in a match: the 3 s refold on the plane you have (pressed flat, folded into a dart, popped; RefoldShow).
			{ "Refold show (at your desk)", function() round("devRefold") end, studio = true, close = true },
		} },
		{ "Account", {
			-- The owner's test account (server ProfileRuntime:testAccount): a copy in the server's memory, live too. The real
			-- profile is never touched; only at the main menu.
			testRow("Unlock everything (test)", "all"),
			testRow("+100,000 Paper (test)", "paper"),
			codeAgain,
			triple,
			testRow("Back to my real account", "off"),
			-- The old Customize binder, to compare with the board in the room (Alan 2026-12-24); open Customize again after a press.
			{ function() return "Customize: " .. (Root:GetAttribute("OldHangar") and "old binder" or "new board") end,
				function() Root:SetAttribute("OldHangar", not Root:GetAttribute("OldHangar") or nil) end },
			{ function()
				return player:GetAttribute("DevAll") == false and "Account: level " .. (player:GetAttribute("Level") or "?")
					or "Account: everything unlocked"
			end, function() round("devAll") end, studio = true },
			-- What a flight earned (GoingDown), with every kind of slip and a level gained, wherever you are; nothing is paid.
			{ "Going down (show)", function()
				require(script.Parent.GoingDown).show({ slips = { air = { paper = 4, xp = 8 }, hit = { paper = 6, xp = 12 }, lift = { paper = 3, xp = 6 }, bolt = { paper = 2, xp = 4 }, down = { paper = 5, xp = 10 }, fold = { paper = 18.2, xp = 68 } }, xp = 320, stay = true })
			end, studio = true, close = true },
			{ "Going down (long flight)", function() -- twelve planes and six levels
				require(script.Parent.GoingDown).show({ slips = { air = { paper = 24, xp = 48 }, hit = { paper = 40, xp = 80 }, bolt = { paper = 10, xp = 20 }, down = { paper = 5, xp = 10 }, fold = { paper = 330, xp = 1450, n = 12 } }, xp = 1660, stay = true })
			end, studio = true, close = true },
			-- The next rank's "RANK UP!" note (5, 10 ... 45, then round again); nothing saved.
			{ "Rank up note", function() rankTurn = rankTurn % 9 + 1; Root:SetAttribute("DevLevelNote", rankTurn * 5) end, studio = true },
			-- A save nobody has played on, straight to the desk as a first visit goes (server testAccount "new"); Studio and
			-- FFP Test. "Back to my real account" ends it.
			brandNew,
			-- The first match's last card, on its own (normally once, after the report card and the Gift Calendar).
			{ "Unlock card", function() local U = require(script.Parent.UnlockMoment); local n = U.nextWeapon(); if n then task.spawn(require(script.Parent.MenuController).unlocked, n.item) end end, close = true },
			-- The server says no to your next save, gift claim or chest prize, to see where each screen says why
			-- (Settings, Save & fly, the Gift Calendar's Claim, "Pick one!").
			{ function() return player:GetAttribute("DevRefuse") and "Refuse next (set)" or "Refuse next" end,
				function() round("devRefuse") end, studio = true, close = true },
		} },
		{ "Looks", {
			-- The shortcut and the named buttons use the same list.
			{ function()
				local id = currentSkin()
				for _, choice in skinChoices() do
					if choice.id == id then return "Skin: " .. choice.name end
				end
				return "Skin: yours"
			end, function()
				local choices, id, index = skinChoices(), currentSkin(), 0
				for i, choice in choices do
					if choice.id == id then index = i break end
				end
				chooseSkin(choices[index % #choices + 1])
			end, studio = true },
			-- The beta reward as its owner flies it: the Noob Blade on your plane, its trail on every plane; unsaved.
			-- (Press "Skin" and "Trail" above and below to go back.)
			{ "Noob Blade + its trail", function()
				chooseSkin({ id = "noob_blade" })
				player:SetAttribute("DevTrail", "tix_sparkles")
			end, studio = true, close = true },
			-- Every plane wears each drawn trail in turn, then each its own again; unsaved.
			{ function()
				local item = Looks.item(player:GetAttribute("DevTrail"))
				return "Trail: " .. (item and item.name or player:GetAttribute("DevTrail") or "each its own") -- (a trail that is no item yet shows its id)
			end, function()
				trailTurn = (trailTurn + 1) % (#trailIds + 1)
				player:SetAttribute("DevTrail", trailIds[trailTurn])
			end, studio = true },
		} },
		{ "Sound", {
			-- A booster's sound on a loop with a slider for how loud it is (Alan 2026-12-07); press again to close.
			{ "Booster loudness", function() loudness() end, close = true },
			-- How much lower every Mythical's shot plays on medium and heavy guns (x1 = same as a light gun), a step a
			-- press, heard on the next shot (Alan 2026-12-11). Studio keeps nothing: he reads the two numbers out, Claude
			-- writes them into Audio.deep and these rows go.
			deepRow("medium", "Medium guns"), deepRow("heavy", "Heavy guns"),
			-- The Noob Blade's ten gun sounds from the menu, no match (Alan 2026-12-11): each as if fire were held for a
			-- second at the gun's own rate. The first row plays the gun it names, then names the next; the second plays
			-- all ten in turn, the Pencil's rocket with its boom, and the oof last.
			{ function() return "Hear Noob gun: " .. noobGuns[noobTurn].name end, function()
				local gun = noobGuns[noobTurn]
				noobTurn = noobTurn % #noobGuns + 1
				task.spawn(hearNoob, gun)
			end, studio = true },
			{ "Hear all ten Noob guns + oof", function()
				task.spawn(function()
					for _, gun in noobGuns do
						if not hearNoob(gun) then return end
						task.wait(0.6)
					end
					require(script.Parent.Audio).play("oof")
				end)
			end, studio = true },
			-- What a Noob Blade's pilot hears on folding someone: the two hits, in place of the explosion.
			{ "Hear Noob sword (fold someone)", function() require(script.Parent.Audio).play("old_slash") end, studio = true },
		} },
		{ "Rewards", {
			{ "+1 tally mark", function() round("devTally", 1) end, studio = true },
			{ "20 tally marks", function() round("devTally", 20) end, studio = true },
			{ "Rub out tally marks", function() round("devTally", 0) end, studio = true },
			{ "Next day (daily gift)", function() round("devNextDay") end, studio = true },
			{ "Next week (shop deals)", function() round("devNextDay", 7) end, studio = true },
			-- One treasure map stop's worth of match time (the map is 2 hours long).
			{ "+7.5 min playtime", function() round("devPlaytime") end, studio = true },
			{ "Get two boosts", function() round("devBoosts") end, studio = true },
			-- All 16 stops, 0.3 s apart (the server's click budget drops quicker ones).
			{ "Fill the treasure map", function()
				for _ = 1, 16 do round("devPlaytime"); task.wait(0.3) end
			end, studio = true },
			-- The chest opening, whatever the map says; a prize only if the chest really is ready.
			{ "Open chest", function()
				chest = chest or require(script.Parent.PickOne).new(player:WaitForChild("PlayerGui"), {
					take = function(choice) round("takePlaytime", choice) end,
					openChest = function() end,
				})
				chest.shut()
				chest.open()
			end, close = true },
			-- The first match's welcome chest (WelcomeChest): a real chest every press, the moment, its opening and prize.
			{ "Welcome chest", function() round("devWelcomeChest"); workspace:SetAttribute("DevWelcomeChest", os.clock()) end, studio = true, close = true },
			-- What stands on your hangar's workbench (FirstVisit.bench): the next weapon, then the ready-made planes; at your desk.
			{ "Bench: gun", function() require(script.Parent.FirstVisit).pretend("gun") end, studio = true, close = true },
			{ "Bench: plane", function() require(script.Parent.FirstVisit).pretend("plane") end, studio = true, close = true },
			-- The main menu's Free chest for joining the group, shown again; a tap pays a real chest and opens it as a trail.
			-- The phone's stick, three ways (docs/decisions/2026-12-24-smoother-stick-same-flying.md): today's, then gentler small pushes. Its name says which is on.
			{ "Stick: next feel", function()
				local curve = ({ [1.5] = 2, [2] = 2.5, [2.5] = 1.5 })[Root:GetAttribute("DevStickCurve") or 1.5]
				Root:SetAttribute("DevStickCurve", curve)
				local note = require(script.Parent.PaperUI).loud(Instance.new("TextLabel"))
				local gui = Instance.new("ScreenGui")
				gui.DisplayOrder, gui.Parent = 50, player:WaitForChild("PlayerGui")
				note.BackgroundTransparency, note.Size, note.Position, note.TextSize = 1, UDim2.new(1, 0, 0, 60), UDim2.fromScale(0, 0.3), 36
				note.Text, note.Parent = ({ [1.5] = "Stick: today's", [2] = "Stick: A, softer", [2.5] = "Stick: B, softest" })[curve], gui
				game:GetService("Debris"):AddItem(gui, 2.5)
			end, test = true, close = true },
			-- The Crash Course's offer card, as after a first match (CrashOffer). The course itself is on the Training board.
			{ "Build your plane", function() workspace:SetAttribute("DevBuildPlane", os.clock()) end, close = true },
			{ "Crash Course offer", function() workspace:SetAttribute("DevCrashOffer", os.clock()) end, close = true },
			{ "Free chest (group)", function() workspace:SetAttribute("DevFreeChest", true) end, studio = true, close = true },
			-- Two pretend gifts from pretend friends, shown at the main menu (only here; nothing is given).
			{ "Send me a gift", function() require(script.Parent.GiftMoment).pretend("xp_boost_60m,paper_pack_5000") end, close = true },
			-- A backpack with everything up to level 6, live too (Alan 2026-12-17: to try the zipper on his phone with no level
			-- to gain); only shown, nothing is given or saved.
			{ "Backpack to unzip", function()
				local Unlock = require(script.Parent.UnlockMoment)
				Unlock.play(Unlock.items(1, 6), 6, true)
			end, close = true },
		} },
		-- The beta time capsule (shared/Capsule): its goals without the matches. A goal done shows its note at the main menu.
		{ "Time capsule", {
			{ "Next goal done", function() round("devCapsule", "next") end, studio = true },
			{ "All goals done", function() round("devCapsule", "all") end, studio = true },
			{ "Start over", function() round("devCapsule", "reset") end, studio = true },
			-- The beta's two welcome papers (BetaWelcome), as a first visit shows them, with the goals done so far ticked.
			{ "Beta welcome", function() workspace:SetAttribute("DevBetaWelcome", os.clock()) end, close = true },
			-- The question a beginner with a friend in a players' room gets (BeginnerMatch; the server's real answer path).
			{ "Friend message", function() round("devBeginnerOffer") end, studio = true, close = true },
		} },
		{ "Missions", {
			{ "Finish missions", function() round("devFinishMissions") end, studio = true },
			-- One daily at a time (Alan 2026-12-04: press twice for the day's gold star).
			{ "Finish one daily", function() round("devFinishOneDaily") end, studio = true },
			-- The next match you finish also finishes one daily mission (the report card's tick, the real way).
			{ function()
				return player:GetAttribute("DevMissionNextMatch") and "Mission next match (set)" or "Mission next match"
			end, function() round("devMissionNextMatch") end, studio = true },
			-- Same as Rewards' "Next day": unclaimed finished dailies are paid and told at the main menu ("we kept it").
			{ "Next day (kept rewards)", function() round("devNextDay") end, studio = true },
		} },
		-- Kept in case Alan wants them back (2026-12-04).
		{ "Old", {
			-- Every bot a Veteran, one in four an Ace (DevBotTier ace_mix); "High-level bots" covers this now.
			{ "Ace bots", function() Root:WaitForChild("FlightAction"):FireServer("aceBots") end, studio = true },
		} },
	}
	-- A listed tester (server: Testers) gets the test account's three rows and nothing else; the server checks every press.
	local dev = player:GetAttribute("Dev") == true
	if not dev then
		CATEGORIES = { { "Test account", { testRow("Unlock everything", "all"), testRow("+100,000 Paper", "paper"), testRow("Back to my real account", "off") } } }
	end
	-- Only the rows that work here; a category with none is left out.
	local categories = {}
	for _, category in CATEGORIES do
		local rows = {}
		for _, row in category[2] do if studio or not row.studio and (testing or not row.test) then table.insert(rows, row) end end
		if #rows > 0 then table.insert(categories, { name = category[1], rows = rows }) end
	end

	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "DevMenu", false, true, 95
	gui:SetAttribute("NamedSkinPicker", true)
	gui.Parent = player:WaitForChild("PlayerGui")
	local function button(parent, text, colour)
		local b = Instance.new("TextButton")
		b.BackgroundColor3, b.TextColor3, b.Font, b.TextSize, b.TextWrapped = colour, Color3.new(1, 1, 1), Enum.Font.GothamBold, 18, true
		b.AutoButtonColor, b.Text, b.Parent = true, text, parent
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
		return b
	end
	local BROWN, BLUE, OPEN = Color3.fromRGB(45, 32, 26), Color3.fromRGB(40, 60, 100), Color3.fromRGB(90, 60, 30)
	local corner = button(gui, "Dev", BROWN)
	corner.Name, corner.AnchorPoint, corner.Position, corner.Size = "Dev", Vector2.new(1, 1), UDim2.fromScale(1, 1), UDim2.fromOffset(64, ROW)
	local function mark() -- the corner says so all the while the test account is on
		local on = player:GetAttribute("TestAccount") == true
		corner.Text, corner.BackgroundColor3 = on and "TEST" or dev and "Dev" or "Test", on and Color3.fromRGB(170, 40, 30) or BROWN
	end
	player:GetAttributeChangedSignal("TestAccount"):Connect(mark)
	mark()
	local list = Instance.new("ScrollingFrame")
	list.Name, list.AnchorPoint, list.Position, list.Visible = "List", Vector2.new(1, 1), UDim2.new(1, -4, 1, -ROW - 6), false
	list.BackgroundColor3, list.BackgroundTransparency, list.BorderSizePixel = Color3.fromRGB(20, 15, 12), 0.2, 0
	list.ScrollBarThickness, list.CanvasSize, list.AutomaticCanvasSize = 6, UDim2.new(), Enum.AutomaticSize.Y
	list.Parent = gui
	Instance.new("UICorner", list).CornerRadius = UDim.new(0, 10)
	local layout = Instance.new("UIListLayout")
	layout.Padding, layout.SortOrder, layout.Parent = UDim.new(0, GAP), Enum.SortOrder.LayoutOrder, list
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom, pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 12)
	pad.Parent = list

	-- "Booster loudness": the sound named on the top button plays on a loop (the button steps to the next booster); the
	-- bar under it is the slider (drag it, or [ and ] while the mouse flies the plane). All three numbers show, so
	-- Alan can read them out: Studio keeps nothing, Claude writes them into Audio's table.
	local BOOSTERS = { { "boostBalloon", "Balloon" }, { "boostPropeller", "Propeller" }, { "boostBottles", "Bottles" } }
	local panel
	function loudness()
		local Audio = require(script.Parent.Audio)
		if panel then panel.shut(); return end
		local frame = Instance.new("Frame")
		frame.Name, frame.AnchorPoint = "Loudness", Vector2.new(1, 1)
		frame.Position = UDim2.new(1, -WIDTH - 12, 1, -ROW - 6) -- beside the menu's list, never under it
		frame.Size = UDim2.fromOffset(WIDTH, 4 * ROW + 3 * GAP + 56)
		frame.BackgroundColor3, frame.BackgroundTransparency, frame.BorderSizePixel = Color3.fromRGB(20, 15, 12), 0.2, 0
		frame.Parent = gui
		Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
		local rows = Instance.new("UIListLayout")
		rows.Padding, rows.SortOrder, rows.Parent = UDim.new(0, GAP), Enum.SortOrder.LayoutOrder, frame
		local edge = Instance.new("UIPadding")
		edge.PaddingTop, edge.PaddingBottom, edge.PaddingLeft, edge.PaddingRight = UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 6)
		edge.Parent = frame
		local turn = 1
		local was = {}
		for _, booster in BOOSTERS do was[booster[1]] = Audio.level(booster[1]) end
		local pick = button(frame, "", BLUE)
		pick.LayoutOrder, pick.Size = 1, UDim2.new(1, 0, 0, ROW)
		local bar = button(frame, "", BROWN) -- the slider: its lighter part is how loud
		bar.LayoutOrder, bar.Size, bar.AutoButtonColor, bar.ClipsDescendants = 2, UDim2.new(1, 0, 0, ROW), false, true
		local fill = Instance.new("Frame")
		fill.BackgroundColor3, fill.BorderSizePixel, fill.Parent = Color3.fromRGB(150, 100, 50), 0, bar
		local number = Instance.new("TextLabel")
		number.BackgroundTransparency, number.Size, number.ZIndex = 1, UDim2.fromScale(1, 1), 2
		number.TextColor3, number.Font, number.TextSize, number.Parent = Color3.new(1, 1, 1), Enum.Font.GothamBold, 18, bar
		local all = Instance.new("TextLabel")
		all.LayoutOrder, all.Size, all.BackgroundTransparency = 3, UDim2.new(1, 0, 0, ROW + 44), 1
		all.TextColor3, all.Font, all.TextSize, all.TextWrapped, all.Parent = Color3.new(1, 1, 1), Enum.Font.GothamBold, 18, true, frame
		local close = button(frame, "Stop and close", OPEN)
		close.LayoutOrder, close.Size = 4, UDim2.new(1, 0, 0, ROW)
		local function show()
			local name, said = BOOSTERS[turn][1], {}
			local level = Audio.level(name)
			pick.Text = "Playing: " .. BOOSTERS[turn][2] .. "  >"
			fill.Size = UDim2.fromScale(level, 1)
			number.Text = string.format("%.2f  (was %.2f)", level, was[name])
			for _, booster in BOOSTERS do table.insert(said, string.format("%s %.2f", booster[2], Audio.level(booster[1]))) end
			all.Text = table.concat(said, "\n") .. "\n[ quieter     ] louder"
		end
		local function set(level)
			Audio.level(BOOSTERS[turn][1], math.clamp(math.round(level * 100) / 100, 0, 1))
			show()
		end
		pick.Activated:Connect(function()
			turn = turn % #BOOSTERS + 1
			Audio.audition(BOOSTERS[turn][1])
			show()
		end)
		local dragging = false
		local function drag(input) set((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X) end
		local function pointer(input) return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch end
		bar.InputBegan:Connect(function(input) if pointer(input) then dragging = true; drag(input) end end)
		local links = {
			Input.InputChanged:Connect(function(input)
				if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then drag(input) end
			end),
			Input.InputEnded:Connect(function(input) if pointer(input) then dragging = false end end),
			Input.InputBegan:Connect(function(input)
				local step = input.KeyCode == Enum.KeyCode.LeftBracket and -0.01 or input.KeyCode == Enum.KeyCode.RightBracket and 0.01
				if step and not Input:GetFocusedTextBox() then set(Audio.level(BOOSTERS[turn][1]) + step) end
			end),
		}
		panel = { shut = function()
			for _, link in links do link:Disconnect() end
			Audio.audition(nil)
			frame:Destroy()
			panel = nil
		end }
		close.Activated:Connect(panel.shut)
		Audio.audition(BOOSTERS[turn][1])
		show()
	end

	local open = not dev and categories[1] or nil -- the category showing, or nil for the list of categories
	if not dev then -- (only at the main menu, and gone the moment the name is off the list)
		local function show() gui.Enabled = player:GetAttribute("Tester") == true and not player:GetAttribute("InMatch") end
		player:GetAttributeChangedSignal("Tester"):Connect(show)
		player:GetAttributeChangedSignal("InMatch"):Connect(show)
		show()
	end
	local function draw()
		for _, child in list:GetChildren() do if child:IsA("TextButton") then child:Destroy() end end
		local rows = {}
		if open then
			table.insert(rows, { text = "< " .. open.name, colour = OPEN, press = function() open = nil end })
			for _, row in open.rows do
				table.insert(rows, { text = type(row[1]) == "function" and row[1]() or row[1], colour = BROWN, press = function()
					if row.close then list.Visible = false end
					task.spawn(row[2])
				end })
			end
			if studio and open.name == "Looks" then
				for _, choice in skinChoices() do
					table.insert(rows, {
						text=choice.name, colour=if currentSkin()==choice.id then OPEN else BLUE,
						press=function()
							list.Visible=false
							task.spawn(chooseSkin,choice)
						end,
					})
				end
			end
		else
			for _, category in categories do
				table.insert(rows, { text = category.name .. "  >", colour = BLUE, press = function() open = category end })
			end
		end
		for index, row in rows do
			local b = button(list, row.text, row.colour)
			b.LayoutOrder, b.Size = index, UDim2.new(1, 0, 0, ROW)
			b.Activated:Connect(function()
				local before = open
				row.press()
				if before ~= open then list.CanvasPosition = Vector2.zero end
				if list.Visible then draw(); task.delay(0.4, function() if list.Visible then draw() end end) end -- labels that follow the server
			end)
		end
		local tall = #rows * (ROW + GAP) - GAP + 12
		list.Size = UDim2.fromOffset(WIDTH, math.min(tall, workspace.CurrentCamera.ViewportSize.Y - ROW - 20))
	end
	if studio and initialCategory then
		for _, category in categories do
			if category.name == initialCategory then open = category break end
		end
		list.Visible = true
		draw()
	end
	corner.Activated:Connect(function()
		list.Visible = not list.Visible
		if list.Visible then draw() end
	end)
	-- F8 hides or shows the whole dev menu (a clean screen for pictures and phone tests).
	Input.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.F8 and not Input:IsKeyDown(Enum.KeyCode.LeftShift) then gui.Enabled = not gui.Enabled end
	end)
end

function DevTools.start(menu)
	-- The dev menu only for a player the server marked Dev (Studio, or the owner's own account live), and its test account
	-- rows for a listed tester.
	local player = Players.LocalPlayer
	local made = false
	local function make()
		if made or not (player:GetAttribute("Dev") or player:GetAttribute("Tester")) then return end
		made = true
		DevTools.menu()
	end
	player:GetAttributeChangedSignal("Dev"):Connect(make)
	player:GetAttributeChangedSignal("Tester"):Connect(make)
	make()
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

	-- The fold cam without being folded, for Claude's test runs only (DevFoldCam: on the pilot named, or the nearest for
	-- ""). Alan's menu button is a real fold instead (DevTools.menu).
	local function foldCam(named)
		local mine = workspace.Planes:FindFirstChild(tostring(player.UserId))
		local from = mine and mine:FindFirstChild("Root") and mine.Root.Position or workspace.CurrentCamera.CFrame.Position
		local pick, nearest = nil, math.huge
		for _, model in workspace.Planes:GetChildren() do
			local body = model:FindFirstChild("Root")
			local far = body and model ~= mine and model:GetAttribute("State") == "FLYING" and (body.Position - from).Magnitude
			if far and (model:GetAttribute("DisplayName") == named or far < nearest and not (pick and pick:GetAttribute("DisplayName") == named)) then
				pick, nearest = model, far
			end
		end
		local weapon -- (a dev showing has no fold: the first paid weapon stands in)
		for _, each in require(script.Parent.UnlockMoment).items(0, 999) do if each.kind == "weapons" and not each.free then weapon = weapon or each.part.id end end
		if pick then require(script.Parent.FoldCam).show(pick, { pick:GetAttribute("DisplayName"), player:GetAttribute("Level") or 1, 0 }, nil, weapon) end
	end
	player:GetAttributeChangedSignal("DevFoldCam"):Connect(function()
		if player:GetAttribute("DevFoldCam") then foldCam(player:GetAttribute("DevFoldCam")) end
	end)
	player:GetAttributeChangedSignal("DevScreen"):Connect(function()
		-- "shop", "hangar:customize", or "hangar:customize:skin:dragon" (screen, page, Customize tab, item to open trying on)
		local at = string.split(player:GetAttribute("DevScreen") or "", ":")
		if menu and at[1] ~= "" then menu.show(at[1], false, at[2] ~= "" and at[2] or nil, at[3], at[4]) end
	end)
	player:GetAttributeChangedSignal("DevPractice"):Connect(function() require(script.Parent.Tutorial).begin() end)
	player:GetAttributeChangedSignal("DevAutopilot"):Connect(function() DevTools.autopilot(player:GetAttribute("DevAutopilot")) end)
	player:GetAttributeChangedSignal("DevAim"):Connect(function()
		local aim = player:GetAttribute("DevAim")
		FlightState.aimOverride = aim and function() return aim end or nil
	end)
	-- DevAimLead (a weapon's id, or true for the Pellet): steer at the HUD's left-click lead ring (the orange ring) when there's clear air to it, else fly the
	-- loop above the city (Alan 2026-10-21: chasing bots through buildings isn't a test). DevFire is held only while the
	-- dot is on the ring by the HUD's own red test (nose line within 2 studs of it), so each shot asks "dot in the
	-- ring: did it hit?"; read the results from DevShotLog.
	player:GetAttributeChangedSignal("DevAimLead"):Connect(function()
		local Root = game.ReplicatedStorage.FlyFightPaper
		local catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
		local gun = catalog:get(player:GetAttribute("DevAimLead")) or catalog:get("pellet") -- (DevAimLead: a weapon's id, or true)
		local solid = RaycastParams.new()
		solid.FilterType = Enum.RaycastFilterType.Include
		solid.FilterDescendantsInstances = require(Root.Shared.Rooms).solid()
		local points, target, changedAt = DevTools.routes.loop, 1, 0
		local function fire(on)
			if (player:GetAttribute("DevFire") == true) ~= on and os.clock() - changedAt > 0.1 then
				changedAt = os.clock()
				player:SetAttribute("DevFire", on)
			end
		end
		if not player:GetAttribute("DevAimLead") then FlightState.aimOverride = nil; fire(false); return end
		FlightState.aimOverride = function(body)
			local lead = FlightState.leadFor and FlightState.leadFor(gun)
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
