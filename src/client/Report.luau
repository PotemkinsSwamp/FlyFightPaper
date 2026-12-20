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

return Report
