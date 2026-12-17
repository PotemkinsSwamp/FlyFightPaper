-- Reactions (Alan 2026-12-16, docs/plan/PLAYER-INTERACTION-PLAN.md piece 5): after a fold each of the two may send the
-- other one of our six crayon drawings. Pick one and the sheet folds into a paper airplane and flies off your screen; on
-- theirs it flies in, opens up at the side and shows the drawing with your name on a tag, then folds up and flies away.
--   The one who was folded picks in the fold cam (its React button) and may still pick at the desk, until LAUNCH; the one
--   who folded them gets the six at the side of the screen for a few seconds (1 to 6 on a keyboard, a tap on a phone).
--   A reaction that arrives while you are folded waits until you are back at your desk.
-- The pictures: tools/art/reactions.py. The server decides who may send what to whom (RoundRuntime, Reactions).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Input = game:GetService("UserInputService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local KINDS = require(Root.Generated.Gameplay).rounds.reactions.kinds
local PaperUI = require(script.Parent.PaperUI)
local NameLine = require(script.Parent.NameLine)
local Audio = require(script.Parent.Audio)
local Report = require(script.Parent.Report)
local Touch = require(script.Parent.TouchControls)
local blocked = require(script.Parent.MatchNotices).busy -- (a menu, the fold cam, the winners' scene, the vote)

local Reactions = {}
local player = Players.LocalPlayer
local Art = Assets.reactions
-- The pictures' cells: an open sheet's, a folding step's, how many steps, and how much of each cell a sheet fills.
local BIG, CELL, STEPS, OPEN_FILL, FOLD_FILL = 341, 204, 8, 331 / 341, 0.9
local STEP = 0.055 -- seconds a folding step shows
local AIR = 6 -- seconds the six stay up in flight
local HOLD = 3 -- seconds an opened drawing stays (Alan)
local LATE = 60 -- a reaction that could not show for this long is dropped
local SHEET, SIZE = 122, 270 -- 1080p sizes: a sheet to pick, one that has arrived
local GAP, TITLE, PLATE = 12, 76, 313 / 90 -- between the sheets, the title plate's height, the label paper's own shape
local W, H = SHEET * 3 + GAP * 2, TITLE + 8 + SHEET * 2 + GAP
local KRAFT, CHARCOAL, YELLOW = Color3.fromRGB(214, 176, 128), Color3.fromRGB(58, 54, 52), Color3.fromRGB(255, 222, 40)
local KEYS = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.Four] = 4, [Enum.KeyCode.Five] = 5, [Enum.KeyCode.Six] = 6 }

local gui, tray, phase
local tickets = {} -- [pilot's id] = true: a fold between you two, and yours for them is still unused
local arrivals, opening = {}, false
local corner = false -- a phone's top right corner is taken by one that has arrived at the desk

local function unit()
	local view = workspace.CurrentCamera.ViewportSize
	return math.min(view.Y / 1080, view.X / 1400) * (PaperUI.isPhone() and 1.3 or 1)
end
local function state()
	local planes = workspace:FindFirstChild("Planes")
	local mine = planes and planes:FindFirstChild(tostring(player.UserId))
	return mine and mine:GetAttribute("State")
end
local function atDesk(now) return now == "DESK" or now == "LANDING" end
local function outCubic(x) x = 1 - x; return 1 - x * x * x end
local function inQuad(x) return x * x end
local function tween(thing, seconds, goal, style, way)
	local t = TweenService:Create(thing, TweenInfo.new(seconds, style or Enum.EasingStyle.Back, way or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

-- One sheet `size` wide, centred on its Position: show(0) is the open drawing, show(1) to show(STEPS) it folding.
local function paper(parent, kind, size)
	local n = table.find(KINDS, kind) - 1
	local frame = Instance.new("Frame")
	frame.Name, frame.BackgroundTransparency, frame.AnchorPoint, frame.Size = "Paper", 1, Vector2.new(0.5, 0.5), UDim2.fromOffset(size, size)
	local pop = Instance.new("UIScale")
	pop.Parent = frame
	local function picture(name, id, cell, fill)
		local label = Instance.new("ImageLabel")
		label.Name, label.Image, label.BackgroundTransparency, label.AnchorPoint = name, id, 1, Vector2.new(0.5, 0.5)
		label.Position, label.Size, label.ImageRectSize = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1 / fill, 1 / fill), Vector2.one * cell
		label.Parent = frame
		return label
	end
	local open = picture("Open", Art.sheets, BIG, OPEN_FILL)
	open.ImageRectOffset = Vector2.new(n % 3, n // 3) * BIG
	local folded = picture("Folded", Art.folds[n // 3 + 1], CELL, FOLD_FILL)
	folded.Visible, frame.Parent = false, parent
	return { frame = frame, pop = pop, show = function(step)
		open.Visible, folded.Visible = step == 0, step > 0
		local at = n % 3 * STEPS + step - 1
		if step > 0 then folded.ImageRectOffset = Vector2.new(at % 5, at // 5) * CELL end
	end }
end
local function fold(sheet, from, to)
	Audio.play("reactFold")
	for step = from, to, from < to and 1 or -1 do sheet.show(step); task.wait(STEP) end
end
-- The airplane along a bend, nose first.
local function fly(sheet, from, bend, to, seconds, ease)
	Audio.play("reactFly")
	local began, x = os.clock(), 0
	while x < 1 do
		x = math.min((os.clock() - began) / seconds, 1)
		local e = ease(x)
		local at, way = from:Lerp(bend, e):Lerp(bend:Lerp(to, e), e), (bend - from):Lerp(to - bend, e)
		sheet.frame.Position, sheet.frame.Rotation = UDim2.fromOffset(at.X, at.Y), math.deg(math.atan2(way.X, -way.Y))
		RunService.RenderStepped:Wait()
	end
end

-- ===== The six to pick from =====
function Reactions.can(id) return Art ~= nil and tickets[id] == true and phase == "ACTIVE" end
function Reactions.isOpen(id) return tray ~= nil and (id == nil or tray.id == id) end
-- (a phone at the desk: the six lie where the match tips go, so the tip waits)
function Reactions.overTip() return tray ~= nil and not tray.air and PaperUI.isPhone() end
function Reactions.close()
	if tray then tray.frame:Destroy(); tray = nil end
end
-- The right side of the screen (its right edge and its middle), at the desk over the buttons that start halfway down there.
-- A phone has no room there: at the desk the six sit between the stats sheet and the buttons; in flight they are smaller,
-- in the top right corner over the touch buttons, and the kill messages that live there wait (see the Heartbeat).
local function place(now)
	local view, u = workspace.CurrentCamera.ViewportSize, unit()
	local flying = now == "FLYING" or now == "TAKEOFF"
	if not PaperUI.isPhone() then -- (a tablet's narrow screen: smaller in flight, clear of "+100 FOLD")
		return view.X - 24, view.Y * (atDesk(now) and 0.32 or 0.42), flying and view.X / view.Y < 1.5 and u * 0.8 or u
	end
	if atDesk(now) then return view.X * 0.56 + W / 2 * u, view.Y * 0.39, u end
	if flying then
		u = math.max(u * 0.8, PaperUI.TAP / SHEET)
		return view.X - 16, 6 + H / 2 * u, u
	end
	return view.X - 16, view.Y * 0.36, u
end

local function send(kind)
	local id, spot, size, u = tray.id, nil, nil, unit()
	for _, child in tray.frame:GetChildren() do
		if child.Name == kind then spot, size = child.AbsolutePosition + child.AbsoluteSize / 2 - gui.AbsolutePosition, child.AbsoluteSize.X / SHEET end
	end
	tickets[id] = nil
	Reactions.close()
	Root.RoundAction:FireServer("react", { to = id, kind = kind })
	local sheet = paper(gui, kind, SHEET)
	sheet.pop.Scale, sheet.frame.Position = size, UDim2.fromOffset(spot.X, spot.Y)
	tween(sheet.pop, 0.16, { Scale = u * 1.5 }).Completed:Wait()
	fold(sheet, 1, STEPS)
	fly(sheet, spot, spot + Vector2.new(0, -120 * u), Vector2.new(spot.X - 260 * u, -160 * u), 0.55, inQuad)
	sheet.frame:Destroy()
end
local function pick(n)
	local kind = KINDS[n]
	if tray and kind and gui.Enabled then task.spawn(send, kind) end
end

-- The six coming up by themselves; Settings > Screen > React menu turns that off (Alan 2026-12-17). The fold cam's React
-- button still opens them, and reactions still arrive.
local function popUp(id, name)
	if Root:GetAttribute("ReactMenu") ~= false then Reactions.offer(id, name) end
end

function Reactions.offer(id, name)
	if not Reactions.can(id) then return end
	Reactions.close()
	local now = state()
	local frame = Instance.new("Frame")
	frame.Name, frame.BackgroundTransparency, frame.AnchorPoint, frame.Size = "Pick", 1, Vector2.new(1, 0.5), UDim2.fromOffset(W, H)
	local pop = Instance.new("UIScale")
	local x, y, u = place(now)
	frame.Position, pop.Scale, pop.Parent, frame.Parent = UDim2.fromOffset(x, y), 0.2 * u, frame, gui
	tray = { id = id, frame = frame, pop = pop, air = now == "FLYING" or now == "TAKEOFF", ends = math.huge }
	if tray.air then tray.ends = os.clock() + AIR end
	local title = PaperUI.image(frame, "Title", Assets.hangarShelf.statLabel, (W - TITLE * PLATE) / 2 - (tray.air and 0 or 30), 0, TITLE * PLATE, TITLE, -1.5)
	title.ScaleType, title.ImageColor3 = Enum.ScaleType.Stretch, CHARCOAL
	local words = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(title, "Words", "", 0, 0, 10, 10, 38)))
	words.Size, words.TextXAlignment, words.TextColor3 = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center, Color3.new(1, 1, 1)
	NameLine.draw(words, { "React to ", { text = name or "them", colour = YELLOW } }, TITLE * PLATE * 0.84)
	if not tray.air then PaperUI.button(frame, "Close", Assets.mainmenu.boxRed, "X", W - 62, 8, 58, 58, 2, Reactions.close, 36) end
	for n, kind in KINDS do
		local x, y = (n - 1) % 3 * (SHEET + GAP), TITLE + 8 + (n - 1) // 3 * (SHEET + GAP)
		local button = Instance.new("TextButton")
		button.Name, button.Text, button.AutoButtonColor, button.BackgroundTransparency = kind, "", false, 1
		button.Position, button.Size, button.Parent = UDim2.fromOffset(x, y), UDim2.fromOffset(SHEET, SHEET), frame
		local sheet = paper(button, kind, SHEET)
		sheet.frame.Position, sheet.frame.Rotation = UDim2.fromScale(0.5, 0.5), n % 2 == 0 and 2 or -2
		if not Touch.active() then -- (the flight display's own key box)
			local key = PaperUI.image(button, "Key", Assets.hud.keyBox, 2, 2, 34, 34)
			key.BackgroundTransparency, key.BackgroundColor3, key.BorderSizePixel = 0, Color3.fromRGB(250, 248, 240), 0
			local number = PaperUI.words(key, "Number", tostring(n), 0, 0, 34, 34, 26)
			number.Size, number.TextXAlignment = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center
		end
		button.MouseEnter:Connect(function() tween(sheet.pop, 0.12, { Scale = 1.12 }) end)
		button.MouseLeave:Connect(function() tween(sheet.pop, 0.12, { Scale = 1 }) end)
		button.Activated:Connect(function() pick(n) end)
	end
	tween(pop, 0.22, { Scale = u })
	Audio.opened()
	Report.offer("reaction", "seen")
end

-- ===== One that has arrived =====
-- In flight at the left, away from the aim and the six (a phone: under Health and Lift); at the desk beside where the six come up.
local function arrive(event)
	local u, view, phone, desk = unit(), workspace.CurrentCamera.ViewportSize, PaperUI.isPhone(), atDesk(state())
	if phone then u *= desk and 0.84 or 0.8 end
	corner = phone and desk
	local half = SIZE / 2 * u
	local far = half + 20
	local at = if desk then (if phone then Vector2.new(view.X * 0.82, view.Y * 0.2) else Vector2.new(view.X - 24 - (W + 60) * u - far, view.Y * 0.34))
		elseif phone then Vector2.new(70 + half, view.Y * 0.51)
		else Vector2.new(far + 24, view.Y * 0.42)
	local side = desk and view.X + far or -far -- the edge it comes from and leaves by
	local sheet = paper(gui, event.picture, SIZE)
	sheet.pop.Scale = u * 0.8
	sheet.show(STEPS)
	fly(sheet, Vector2.new(side, at.Y + 40 * u), Vector2.new(at.X, at.Y + 260 * u), at, 0.8, outCubic)
	sheet.frame.Rotation = 0
	tween(sheet.pop, STEP * STEPS, { Scale = u }, Enum.EasingStyle.Quad)
	fold(sheet, STEPS, 0)
	tween(sheet.frame, 0.25, { Rotation = -3 })
	local high = 58
	local tag = PaperUI.image(sheet.frame, "Tag", Assets.hangarShelf.statLabel, (SIZE - high * PLATE) / 2, SIZE - high * 0.72, high * PLATE, high, 2)
	tag.ScaleType, tag.ImageColor3 = Enum.ScaleType.Stretch, KRAFT
	local words = PaperUI.loud(PaperUI.words(tag, "Name", event.name or "", 0, 0, 10, 10, 36))
	words.Size, words.TextXAlignment = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center
	NameLine.draw(words, { event.name or "" }, high * PLATE * 0.84)
	local tagPop = Instance.new("UIScale")
	tagPop.Scale, tagPop.Parent = 0.2, tag
	tween(tagPop, 0.18, { Scale = 1 })
	if event.answer then -- (yours for them is still unused: send it back)
		if not tray then popUp(event.from, event.name)
		elseif tray.id == event.from and tray.air then tray.ends = os.clock() + AIR end
	end
	task.wait(HOLD)
	tag:Destroy()
	sheet.frame.Rotation = 0
	fold(sheet, 1, STEPS)
	fly(sheet, at, at + Vector2.new(0, -200 * u), Vector2.new(side, -160 * u), 0.55, inQuad)
	sheet.frame:Destroy()
	corner = false
end
local function nextArrival()
	if opening then return end
	opening = true
	task.spawn(function()
		while arrivals[1] do
			local event = table.remove(arrivals, 1)
			local now = state()
			while os.clock() - event.at < LATE and (blocked() or not (atDesk(now) or now == "FLYING" or now == "TAKEOFF")) do
				task.wait(0.2)
				now = state()
			end
			if phase == "ACTIVE" and not blocked() and os.clock() - event.at < LATE then
				task.wait(0.4) -- (your desk comes into view first)
				local ok, problem = pcall(arrive, event)
				if not ok then corner = false; warn("Reaction: " .. tostring(problem)) end
			end
		end
		opening = false
	end)
end

-- Studio: each press shows the next one arriving, as if a bot sent it.
local shown = 0
function Reactions.demo()
	if not Art then return end
	shown = shown % #KINDS + 1
	table.insert(arrivals, { picture = KINDS[shown], name = "jxke", at = os.clock() })
	nextArrival()
end

function Reactions.start()
	if not Art then return end -- (the pictures aren't uploaded yet)
	gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "Reactions", false, true, 11
	gui.ZIndexBehavior, gui.Parent = Enum.ZIndexBehavior.Sibling, player:WaitForChild("PlayerGui")
	local me = tostring(player.UserId)
	Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
		for _, event in events do
			if event.kind == "reaction" and table.find(KINDS, event.picture) then
				event.at = os.clock()
				table.insert(arrivals, event)
				nextArrival()
			elseif event.kind == "death" and not event.practice and event.killerId and event.killerId ~= event.victimId then
				if event.victimId == me then tickets[tostring(event.killerId)] = true
				elseif tostring(event.killerId) == me then
					local id = tostring(event.victimId)
					tickets[id] = true
					task.delay(0.6, function() if not blocked() then popUp(id, event.victim) end end) -- (the fold's own pictures first)
				end
			end
		end
	end)
	Root:WaitForChild("RoundView").OnClientEvent:Connect(function(snap)
		if snap.phase ~= phase then
			phase = snap.phase
			table.clear(tickets)
			Reactions.close()
		end
	end)
	Input.InputBegan:Connect(function(input, taken)
		if not taken and KEYS[input.KeyCode] then pick(KEYS[input.KeyCode]) end
	end)
	RunService.Heartbeat:Connect(function()
		gui.Enabled = Root:GetAttribute("OverlayOpen") ~= true and Root:GetAttribute("Cutscene") ~= true
		-- A phone's kill feed lives in the corner the six come up in: it goes while they're there (FlightHUD showFeed).
		Root:SetAttribute("FeedAway", (corner or tray ~= nil and PaperUI.isPhone() and not atDesk(state())) or nil)
		if not tray then return end
		local now = state()
		if not now then return end -- (your new plane is on its way to the desk: the six wait for it)
		local flying = now == "FLYING" or now == "TAKEOFF"
		-- In flight it goes by itself; opened in the fold cam or at the desk, it goes with LAUNCH.
		if os.clock() > tray.ends or flying ~= tray.air or Root:GetAttribute("VoteOpen") or Root:GetAttribute("WinnersMoment") or not player:GetAttribute("InMatch") then
			Reactions.close()
			return
		end
		local x, y = place(now)
		tray.frame.Position = UDim2.fromOffset(x, y)
	end)
	-- Drawn once, faintly, as the first match starts: the first one to arrive is there at once.
	task.spawn(function()
		while not player:GetAttribute("InMatch") do task.wait(1) end
		for _, id in { Art.sheets, Art.folds[1], Art.folds[2] } do PaperUI.warm(id, 20, player.PlayerGui).Size = UDim2.fromOffset(512, 512) end
	end)
end

return Reactions
