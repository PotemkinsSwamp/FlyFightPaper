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

-- For the match record (server MatchRecord): in a match, every 30 s, how it is played and the frame rate (average, worst second), and
-- this visit's flying before and after it was found slow: frames a second (0: not flown so), the longest frame after, in ms, and
-- whether light mode was held back (LightMode, COIN).
function Report.perf()
	local frames = 0
	game:GetService("RunService").PreRender:Connect(function() frames += 1 end)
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
		if seconds == 30 then
			local Light = require(script.Parent.LightMode)
			local lit, longest = Light.rate(true)
			send("perf", game:GetService("UserInputService").PreferredInput.Name, { total / seconds, low, Light.rate(false) or 0, lit or 0, longest, Light.held() })
		end
	end
end

return Report
