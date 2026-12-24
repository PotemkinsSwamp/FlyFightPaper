-- Come-back notes (Alan 2026-12-07, docs/plan/COMEBACK-REMINDERS-PLAN.md). When a player who arrived today leaves,
-- a note is booked in a MemoryStore list every server shares (key: their id; sorted by when it is due;
-- CommerceRules.comebackNote says when and what). Joining again takes it off. Each server looks about once a minute for
-- notes now due, claims each one (so only one server sends it) and sends it through Roblox's OpenCloudService, which a
-- game server may call with no API key (what Roblox's own "Open Cloud" package does, read 2026-12-07). Roblox delivers
-- it only to players 13+ who turned notifications on, one a day. Off until config economy comeback.message_id is set
-- (the Creator Dashboard's `DailyGift` string). ponytail: sent only while some server is running; a late note is
-- dropped at its day's end (the words would be false), the plan's outside scheduler is the upgrade.
local Players = game:GetService("Players")
local Memory = game:GetService("MemoryStoreService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.CommerceRules)
local unix = require(Root.Shared.DevClock).unix
local Telemetry = require(script.Parent.Telemetry)
local Config = require(Root.Generated.Economy).comeback

local Notes = {}
local map

local function send(userId, note)
	local OpenCloud = game:GetService("OpenCloudService")
	local body = { payload = { messageId = Config.message_id, type = "MOMENT", analyticsData = { category = "Comeback" },
		parameters = { day = { stringValue = tostring(note.day) }, prize = { stringValue = note.prize } } } }
	for _ = 1, 10 do
		local ok, reply = pcall(OpenCloud.InvokeAsync, OpenCloud, "v2", "userNotification", { user = userId, userNotification = body })
		if ok then return typeof(reply) == "table" and reply.StatusCode or 500, typeof(reply) == "table" and reply.Body or reply end
		if reply ~= "Open Cloud not loaded." then return 500, reply end
		task.wait(0.5)
	end
	return 500, "Open Cloud not loaded."
end

-- The notes now due: claim each (moved out of the due range, marked with this server), send, take it off.
local function sendDue()
	local now = unix()
	local ok, items = pcall(map.GetRangeAsync, map, Enum.SortDirection.Ascending, 20, nil, { sortKey = now })
	if not ok then return end
	for _, item in items do
		local claimed, note = pcall(map.UpdateAsync, map, item.key, function(old)
			if type(old) ~= "table" or old.sent or old.due > now or now >= old.expires then return nil end
			old.sent = game.JobId
			return old, old.expires + 1e9
		end, 3600)
		if claimed and type(note) == "table" and note.sent == game.JobId then
			local status, reply = send(tonumber(item.key), note)
			if status ~= 200 then warn("Come-back note not sent", item.key, status, reply) end
			Telemetry.event(nil, "ComebackNote", status, "Day - " .. note.day)
			pcall(map.RemoveAsync, map, item.key)
		end
	end
end

-- profiles: ProfileRuntime (its onLeave hook gives the leaving player's view while it can still be read).
function Notes.start(profiles)
	if not (Config and type(Config.message_id) == "string" and Config.message_id ~= "") then return end
	map = Memory:GetSortedMap("ComebackNotes")
	Players.PlayerAdded:Connect(function(player) pcall(map.RemoveAsync, map, tostring(player.UserId)) end)
	profiles.onLeave = function(player, view)
		local now = unix()
		local note = view and Rules.comebackNote(view.dailyGift, now, player:GetAttribute("DayOffset"))
		if note then
			task.spawn(pcall, map.SetAsync, map, tostring(player.UserId), note, math.max(60, note.expires - now), note.due)
		end
	end
	task.spawn(function()
		while true do
			task.wait(55 + math.random() * 10) -- (servers spread out)
			sendDue()
		end
	end)
end

return Notes
