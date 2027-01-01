-- Everybody looking for a duel, over all servers (docs/systems/duels.md; DuelLobby asks it): one memory store item per duel size, changed
-- only by `step` inside UpdateAsync, so nobody is ever matched twice. A server sends all its parties each time; who is missing has left.
-- The item: { parties = { { id, job, people = { { id, name, level, prestige, rank } }, level, since, refused = {ids}, beat } },
--   groups = { { id, sides = { { { id, job, people } }, {...} }, at, untilAt, said = { [party's id] = true }, off = the party that said no, go = all said yes } } }.
-- A group's id is a new GUID and also the id of the server it will fly in (TeleportOptions.ReservedServerId: the first who goes there opens
-- it), so "all said yes" is the whole of reserving a room: there is one, and every server knows it.
-- ponytail: one item for everybody, so `MOST` parties at a time (32 KB an item) and some dozens of servers looking at once; an item per
-- level when more do. Somebody the list has no room for still meets people of their own server.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.DuelRules)
local ANSWER = require(Root.Generated.Gameplay).duel.rest_seconds + 3 -- (the other server hears of it up to 3 seconds later)
local STALE = 12 -- seconds without a word from its server: gone
local LATE = 3 -- seconds after the time is up that a yes may still be on its way
local KEPT = 15 -- seconds a decided group stays, for every server to read
local MOST = 80
local KEEP_SECONDS = 60 -- the item, once nobody looks
local Queue = {}
Queue.__index = Queue

-- mine: this server's parties that look, or were found here: { id, people, level, since, refused = {ids}, yes = the group they said yes to }.
-- Returns the new item.
function Queue.step(old, job, mine, now, size, newId)
	local parties, groups, looking = {}, {}, {}
	local here, taken, byId = {}, {}, {}
	for _, party in mine do here[party.id] = party end
	for _, group in old and old.groups or {} do
		if now >= group.untilAt + KEPT then continue end
		table.insert(groups, group)
		if not (group.off or group.go) then
			local silent
			for _, side in group.sides do
				for _, each in side do
					local party = each.job == job and here[each.id]
					-- (gone, or looking afresh since: both are a no)
					if each.job == job and (not party or party.since > group.at) then group.off = each.id
					elseif party and party.yes == group.id then group.said[each.id] = true end
					if not group.said[each.id] then silent = silent or each.id end
				end
			end
			if not (silent or group.off) then group.go = true
			elseif now >= group.untilAt + LATE then group.off = group.off or silent end
		end
		for _, side in group.sides do
			for _, each in side do
				local party = here[each.id]
				if not group.off then taken[each.id] = group.at
				elseif party and each.id ~= group.off and party.since <= group.at and not table.find(party.refused, group.off) then table.insert(party.refused, group.off) end -- (never those two again)
			end
		end
	end
	local function add(party, from, beat)
		if taken[party.id] and party.since <= taken[party.id] then return end
		local one = { people = party.people, level = party.level, refused = {},
			row = { id = party.id, job = from, people = party.people, level = party.level, since = party.since, refused = party.refused, beat = beat } }
		table.insert(looking, one);byId[party.id] = one
	end
	for _, party in old and old.parties or {} do
		if party.job ~= job and not here[party.id] and now - party.beat < STALE then add(party, party.job, party.beat) end
	end
	for _, party in mine do add(party, job, now) end
	for _, one in looking do
		for _, id in one.row.refused do if byId[id] then one.refused[byId[id]] = true end end
	end
	table.sort(looking, function(a, b) return a.row.since < b.row.since end)
	while #looking > MOST do table.remove(looking) end
	while true do
		local sides = Rules.match(looking, size)
		if not sides then break end
		local group = { id = newId(), sides = { {}, {} }, at = now + 0.01, untilAt = now + ANSWER, said = {} }
		for side, list in sides do
			for _, one in list do
				table.insert(group.sides[side], { id = one.row.id, job = one.row.job, people = one.people })
				group.at = math.max(group.at, one.row.since + 0.01) -- (servers' clocks differ a little, and the store may cut a number's last digits)
				table.remove(looking, table.find(looking, one))
			end
		end
		table.insert(groups, group)
	end
	for _, one in looking do table.insert(parties, one.row) end
	return { parties = parties, groups = groups }
end

function Queue.newId() return game:GetService("HttpService"):GenerateGUID(false):lower() end

function Queue.new(store, job)
	return setmetatable({ store = store or game:GetService("MemoryStoreService"):GetSortedMap("PPD_DEV_duel_queue"), job = job or game.JobId }, Queue)
end
-- Yields. The item as it is now, or nil when the store didn't answer.
function Queue:sync(size, mine, now)
	local ok, item = pcall(function()
		return (self.store:UpdateAsync("size" .. size, function(old) return Queue.step(old, self.job, mine, now, size, Queue.newId), 0 end, KEEP_SECONDS))
	end)
	return ok and item or nil
end

return Queue
