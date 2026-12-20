-- Players' feedback (docs/plan/BUG-REPORT-PLAN.md, Alan 2026-12-19): what they typed on the Feedback page, kept with the
-- facts they needn't type until tools/read_feedback.py fetches it. One entry per player per day (UTC), so the ten a day
-- hold across servers and a finished day's entry never changes under the reader. Each player has their own data store,
-- BugReports_<account number> (keys: the days), so a deletion request takes it all (the Data Stores Manager's template
-- BugReports_{UserId}, 2026-12-20; until then one store BugReports, keys <day>_<account number>).
-- The words are NOT filtered (Alan's ruling): no player may ever be shown a report. Show one in the game and it has to go
-- through TextService first.
local Run = game:GetService("RunService")
local Http = game:GetService("HttpService")
local Telemetry = require(script.Parent.Telemetry)

local Feedback = { LEAST = 3, MOST = 2000, WAIT = 60, A_DAY = 10, recent = {} }
local KINDS = { bug = true, idea = true }
local studio = Run:IsStudio() -- (Studio keeps its reports in memory, mirrored on ServerStorage's FeedbackRecent, and never touches the live store)
local function storeOf(userId)
	local ok, store = pcall(function() return not studio and game:GetService("DataStoreService"):GetDataStore("BugReports_" .. userId) or nil end)
	return ok and store or nil
end

-- Text from a client, at most `most` bytes, cut back to whole letters (a data store refuses broken ones).
local function clean(text, most)
	if type(text) ~= "string" then return nil end
	text = text:sub(1, most)
	local fine, bad = utf8.len(text)
	return fine and text or text:sub(1, bad - 1)
end

-- What is kept of one report, or nil when it isn't one. facts: the client's, untrusted. known: the server's own.
function Feedback.entry(kind, text, facts, known, now)
	if not KINDS[kind] or type(text) ~= "string" or #text > Feedback.MOST * 4 then return nil end
	text = text:gsub("^%s+", ""):gsub("%s+$", "")
	local letters = utf8.len(text)
	if not letters or letters < Feedback.LEAST or letters > Feedback.MOST then return nil end
	facts = type(facts) == "table" and facts or {}
	local entry = { at = now, kind = kind, text = text, device = clean(facts.device, 60), screens = clean(facts.screens, 120), errors = {} }
	if type(facts.fps) == "number" and facts.fps == facts.fps then entry.fps = math.clamp(math.round(facts.fps), 0, 999) end
	for i = 1, 5 do
		local line = type(facts.errors) == "table" and clean(facts.errors[i], 200)
		if line then table.insert(entry.errors, line) end
	end
	for key, value in known or {} do entry[key] = value end
	return entry
end

-- A day's list with the entry added; nil when the day is full.
function Feedback.added(list, entry)
	list = type(list) == "table" and list or {}
	if #list >= Feedback.A_DAY then return nil end
	table.insert(list, entry)
	return list
end
function Feedback.day(now) return os.date("!%Y-%m-%d", now) end

local function keep(userId, entry, now)
	local key, full, store = Feedback.day(now), false, storeOf(userId)
	if not store then
		if not studio then return "failed" end
		key ..= "_" .. userId
		local list = Feedback.added(Feedback.recent[key], entry)
		if not list then return "full" end
		Feedback.recent[key] = list
		game:GetService("ServerStorage"):SetAttribute("FeedbackRecent", Http:JSONEncode(Feedback.recent))
		return "sent"
	end
	local saved = pcall(store.UpdateAsync, store, key, function(list)
		local new = Feedback.added(list, entry)
		full = new == nil
		return new, { userId }
	end)
	return not saved and "failed" or full and "full" or "sent"
end

-- The player's plane, the room and how the line is: what the server knows itself.
local function known(player)
	local planes = workspace:FindFirstChild("Planes")
	local plane = planes and planes:FindFirstChild(tostring(player.UserId))
	local root = game.ReplicatedStorage.FlyFightPaper
	return {
		version = game.PlaceVersion, level = player:GetAttribute("Level"), room = root:GetAttribute("RoomClass"),
		inMatch = player:GetAttribute("InMatch") == true, plane = plane and plane:GetAttribute("State") or nil,
		loadout = plane and clean(plane:GetAttribute("LoadoutData"), 400) or nil, ping = math.round(player:GetNetworkPing() * 1000),
	}
end

-- The page's Send. Answers "sent", "wait" (one a minute), "full" (ten today), "empty" or "failed".
function Feedback.start(root)
	local remote = Instance.new("RemoteFunction")
	remote.Name = "FeedbackSend"
	local last = setmetatable({}, { __mode = "k" }) -- player -> when their last report went
	remote.OnServerInvoke = function(player, kind, text, facts)
		local clock, before = os.clock(), last[player]
		if before and clock - before < Feedback.WAIT then return "wait" end
		local now = os.time()
		local entry = Feedback.entry(kind, text, facts, known(player), now)
		if not entry then return "empty" end
		last[player] = clock -- (before the save yields, so two quick taps make one report)
		local answer = keep(player.UserId, entry, now)
		if answer == "sent" then Telemetry.event(player, "FeedbackSent", 1, "Kind - " .. kind, entry.inMatch and "Where - match" or "Where - menu")
		else last[player] = before end
		return answer
	end
	remote.Parent = root
end

return Feedback
