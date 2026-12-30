-- Tells the server's telemetry what the player sees (docs/plan/TELEMETRY-PLAN.md): the menu screen shown, and how long
-- the card of an item they don't own was tried on. Sends only changes; the server checks and caps every report.
local Root = game.ReplicatedStorage.FlyFightPaper
local Report = { trail = {} } -- trail: the last screens shown, newest last (the Feedback page sends them along)
local screen, looking, since

local function send(...)
	local remote = Root:FindFirstChild("TelemetryReport")
	if remote then remote:FireServer(...) end
end

-- An item's card tried on (nil: none). The last one's seconds go when it changes.
function Report.looking(id)
	if id == looking then return end
	if looking then send("look", looking, os.clock() - since) end
	looking, since = id, os.clock()
end

-- Something shown over the game for `seconds` ("report card", "fold cam"); an offer's step ("fold weapon", "fold skin",
-- "fold trail": the server's allow-list says which steps); the invite prompt opened.
function Report.view(name, seconds) send("view", name, seconds) end
function Report.offer(name, step) send("offer", name, step) end
function Report.invited() send("invite") end
function Report.notify(step) send("notify", step) end -- Roblox's notification box: shown, and what its check says after

function Report.screen(name)
	if name == screen then return end
	screen = name
	table.insert(Report.trail, name)
	if #Report.trail > 6 then table.remove(Report.trail, 1) end
	if name ~= "customize" then Report.looking(nil) end -- (a card tried on while Customize opens keeps counting)
	send("screen", name)
end

-- The Training lesson and step a player is on (Tutorial); nil when it is finished. How it was left: "menu" or "skipped".
function Report.lesson(key, step) send("lesson", key, step) end
function Report.lessonQuit(how) send("lessonQuit", how) end

-- Three quick taps on one spot of a menu that does nothing: a button that looks like one but isn't, or one that is
-- broken. Not over the game or the 3D Hangar and Customize, where taps steer or turn the plane.
-- Dead: the topmost thing there that takes taps is not a button, or is a page's blocker (a button over the whole screen
-- that catches every tap behind the page and does nothing).
local WORLD = { game = true, hangar = true, customize = true, range = true }
function Report.taps()
	local taps, gui = {}, game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	local function dead(x, y)
		for _, o in gui:GetGuiObjectsAtPosition(x, y) do
			if o:IsA("GuiButton") or o:IsA("TextBox") then
				local size, view = o.AbsoluteSize, workspace.CurrentCamera.ViewportSize
				return size.X >= view.X * 0.9 and size.Y >= view.Y * 0.9
			end
			if o.Active then return true end
		end
		return true
	end
	game:GetService("UserInputService").InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if not screen or WORLD[screen] or kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
		if not dead(input.Position.X, input.Position.Y) then return end
		local now, at = os.clock(), Vector2.new(input.Position.X, input.Position.Y)
		for i = #taps, 1, -1 do if now - taps[i][1] > 1.5 or (taps[i][2] - at).Magnitude > 60 then table.remove(taps, i) end end
		table.insert(taps, { now, at })
		if #taps >= 3 then table.clear(taps); send("deadtap", screen) end
	end)
end

-- Do the other planes stop on this screen (Alan 2026-12-23: "all the bots are lagging ... they just freeze")? Called every frame with where each
-- flying plane is. memory.count: how often one stood still over 0.2 s; memory.one: the longest, in ms; memory.all: the longest all of
-- them (two or more) stood still together, which is the connection or the server, not one plane; memory.list: when each of those over
-- 0.2 s ended and how long it was, 20 at most. A frame of our own that took long
-- doesn't count.
local STILL = 0.2
function Report.stills(memory, planes, now, dt)
	local was, count, moved = memory.planes or {}, 0, false
	memory.planes = was
	for key in was do if not planes[key] then was[key] = nil end end
	for key, at in planes do
		local p = was[key]
		if not p then p = {}; was[key] = p end
		if p.at ~= at or dt > 0.1 then p.at, p.since, p.told, moved = at, now, nil, true end
		local still = now - p.since
		if still > STILL and not p.told then p.told = true; memory.count = (memory.count or 0) + 1 end
		memory.one = math.max(memory.one or 0, still * 1000)
		count += 1
	end
	local held = now - (memory.movedAt or now)
	if moved and count >= 2 and held > STILL and #(memory.list or {}) < 20 then
		memory.list = memory.list or {}
		table.insert(memory.list, { at = now, ms = held * 1000 })
	end
	if moved or count < 2 then memory.movedAt = now end
	memory.all = math.max(memory.all or 0, (now - (memory.movedAt or now)) * 1000)
end

-- For the match record (server MatchRecord): in a match, every 30 s, how it is played and the frame rate (average, worst second), and
-- this visit's flying before and after it was found slow: frames a second (0: not flown so), the longest frame after, in ms, and
-- how fast this device is (LightMode, the sum's ms).
-- The middle and the slowest 5% of a list, in thousandths of a second with one decimal.
function Report.spread(list)
	if #list == 0 then return nil end
	table.sort(list)
	local slow, from = 0, math.max(1, math.ceil(#list * 0.95))
	for i = from, #list do slow += list[i] end
	return { math.round(list[math.ceil(#list / 2)] * 1e4) / 10, math.round(slow / (#list - from + 1) * 1e4) / 10 }
end
-- Roblox's own clocks, every third frame, and our drawing scripts', in seconds. ours: the steps bound to the frame, first to last. all: those and
-- everything on RenderStepped, which runs after the last bound step and is three quarters of it (found 2026-12-30: `ours` alone hid a quarter
-- of a slow phone's frame).
local CLOCKS = { frame = "FrameTime", cpu = "RenderCPUFrameTime", gpu = "RenderGPUFrameTime", physics = "PhysicsStepTime" }
local function clocks()
	local lists, service, runs, turn, began = { ours = {}, all = {} }, game:GetService("Stats"), game:GetService("RunService"), 0, 0
	for name, property in CLOCKS do
		if pcall(function() return (service :: any)[property] + 0 end) then lists[name] = {} end
	end
	runs:BindToRenderStep("ClockFirst", -1000, function() began = os.clock() end)
	runs:BindToRenderStep("ClockLast", 100000, function()
		turn += 1
		if turn % 3 ~= 0 then return end
		table.insert(lists.ours, os.clock() - began)
		for name, property in CLOCKS do
			if lists[name] then table.insert(lists[name], (service :: any)[property]) end
		end
	end)
	runs.PreRender:Connect(function() if turn % 3 == 0 and began > 0 then table.insert(lists.all, os.clock() - began) end end) -- (after every RenderStepped)
	return function() -- what was gathered since the last call
		local out = {}
		for name, list in lists do
			out[name] = Report.spread(list)
			table.clear(list)
		end
		return out
	end
end
function Report.perf()
	local Glide = require(script.Parent.PlaneGlide)
	local frames = 0
	local gathered = clocks()
	local memory, me, planes = {}, tostring(game:GetService("Players").LocalPlayer.UserId), {}
	game:GetService("RunService").PreRender:Connect(function(dt)
		frames += 1
		local folder = workspace:FindFirstChild("Planes")
		table.clear(planes)
		for _, model in folder and folder:GetChildren() or {} do
			local body = model.Name ~= me and model:GetAttribute("State") == "FLYING" and model:FindFirstChild("Root")
			if body then planes[model] = (Glide.flown[model] or body).Position end -- (the stop itself is counted, not what hides it)
		end
		local before, stats = memory.list and #memory.list or 0, game:GetService("Stats")
		Report.stills(memory, planes, os.clock(), dt)
		local last = memory.list and #memory.list > before and memory.list[#memory.list]
		if last then last.at, last.data, last.physics = workspace:GetServerTimeNow(), stats.DataReceiveKbps, stats.PhysicsReceiveKbps end
	end)
	while true do
		local total, low, seconds = 0, math.huge, 0
		for _ = 1, 30 do
			frames = 0
			local from = os.clock()
			task.wait(1)
			local rate = frames / (os.clock() - from)
			total, low, seconds = total + rate, math.min(low, rate), seconds + 1
			if screen ~= "game" then break end
		end
		if seconds < 30 then gathered() end -- (a menu's frames are not the match's)
		if seconds == 30 then
			local Light = require(script.Parent.LightMode)
			local lit, longest = Light.rate(true)
			send("perf", game:GetService("UserInputService").PreferredInput.Name, { total / seconds, low, Light.rate(false) or 0, lit or 0, longest, Light.took(), memory.count or 0, memory.one or 0, memory.all or 0, memory.list or {}, gathered() })
			memory.count, memory.one, memory.all, memory.list = 0, 0, 0, nil
		end
	end
end

return Report
