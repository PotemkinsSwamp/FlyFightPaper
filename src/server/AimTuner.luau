-- How much aim help each player gets, tuned all the time (Alan 2026-12-23: "it needs to be constantly tuning it to kind of bring everyone
-- around the same level ... even the best player should still be the best"; docs/decisions/2026-12-23-easier-aim-that-eases-off.md).
-- Every player has a hidden aim skill on the pilot rating's scale. Everything they do in a match nudges it: planes folded and being
-- folded (each by how good the other one was), streaks, assists, crashes, how many shots land, long spells without a hit, and where they
-- finish. The help is the way that number has left to go: all of it at `from`, none at `to` (config combat.aim_tuning).
-- Why the best stay the best: the help follows how well a player DOES, help included. Two who do equally well get equal help, so the
-- better of them pulls ahead again; it narrows the gap and never turns it round.
-- Kept 45 days in a MemoryStore every server shares (not the save: a server of the older version can't read a new field in it); without
-- one it starts from the save's folds, times folded and pilot rating.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Config = require(Root.Generated.Gameplay)
local Rating = require(Root.Shared.PilotRating)
local T = Config.combat.aim_tuning
local KEEP = 45 * 24 * 3600 -- (the longest a MemoryStore holds anything)

local Tuner = {}
Tuner.__index = Tuner

-- Where a player starts: from their save, believed by folds / (folds + sure_folds), so a new one starts at full help.
function Tuner.start(stats)
	local rating = math.clamp((stats.rating - T.from) / (T.to - T.from), 0, 1)
	local ratio = math.clamp(((stats.eliminations + 10) / (stats.deaths + 10) - 1) / (T.start_ratio_top - 1), 0, 1)
	return T.from + (T.to - T.from) * (rating + ratio) / 2 * stats.eliminations / (stats.eliminations + T.start_sure_folds)
end
function Tuner.help(skill)
	return math.clamp((T.to - skill) / (T.to - T.from), 0, 1)
end
-- The share of shots a plane of this skill lands (the bots' in the match records, by their rating).
function Tuner.lands(skill)
	local list = T.lands
	if skill <= list[1][1] then return list[1][2] end
	for i = 2, #list do
		local a, b = list[i - 1], list[i]
		if skill <= b[1] then return a[2] + (b[2] - a[2]) * (skill - a[1]) / (b[1] - a[1]) end
	end
	return list[#list][2]
end

-- One thing that happened to `me` ({ skill, streak, shots, hits, quiet }). `other`: the other plane's rating, or for "air" the seconds.
function Tuner.event(me, kind, other)
	local by = 0
	if kind == "fold" then
		me.streak += 1; me.quiet = 0
		by = T.fold * (1 - Rating.expected(me.skill, other)) * math.min(1 + T.streak_more * (me.streak - 1), T.streak_most)
	elseif kind == "down" then
		me.streak, me.quiet = 0, 0
		by = -T.fold * Rating.expected(me.skill, other)
	elseif kind == "crash" then
		me.streak, me.quiet = 0, 0
		by = -T.crash
	elseif kind == "assist" then
		by = T.assist
	elseif kind == "hit" then
		me.hits += 1; me.quiet = 0
	elseif kind == "shot" then
		me.shots += 1
		if me.shots > T.shots then -- (the shot after a full batch, so its last hits have landed)
			by = T.aim * (math.min(me.hits / T.shots, 1) - Tuner.lands(me.skill))
			me.shots, me.hits = 1, 0
		end
	elseif kind == "air" then
		me.quiet += other
		if me.quiet >= T.quiet_s then me.quiet = 0; by = -T.quiet end
	end
	me.skill = math.clamp(me.skill + by, T.from - T.past, T.to + T.past)
end
-- The end of a match: the ratings of everyone who finished above and below.
function Tuner.finish(me, above, below)
	local by = 0
	for _, other in below do by += T.place * (1 - Rating.expected(me.skill, other)) end
	for _, other in above do by -= T.place * Rating.expected(me.skill, other) end
	me.skill = math.clamp(me.skill + by, T.from - T.past, T.to + T.past)
end
function Tuner.fresh(skill)
	return { skill = skill, streak = 0, shots = 0, hits = 0, quiet = 0 }
end

-- The server's players. `store`: a MemoryStore map, or nil (Studio, tests).
function Tuner.new(store)
	return setmetatable({ of = {}, store = store }, Tuner)
end
-- Their device reads EasyAim in hundredths: small enough that no step can be felt.
local function show(player, me)
	player:SetAttribute("EasyAim", math.round(Tuner.help(me.skill) * 100) / 100)
end
function Tuner:join(player, stats)
	local me = self.of[player]
	if not me then
		local start = Tuner.start(stats)
		me = Tuner.fresh(start)
		self.of[player] = me
		if self.store then
			task.spawn(function()
				local ok, saved = pcall(self.store.GetAsync, self.store, tostring(player.UserId))
				if ok and type(saved) == "number" and saved == saved and self.of[player] == me then
					me.skill = math.clamp(saved + me.skill - start, T.from - T.past, T.to + T.past)
					show(player, me)
				end
				me.loaded = ok
			end)
		end
	end
	show(player, me)
end
function Tuner:note(player, kind, other)
	local me = player and self.of[player]
	if not me then return end
	Tuner.event(me, kind, other)
	show(player, me)
end
function Tuner:finished(player, above, below)
	local me = player and self.of[player]
	if not me then return end
	Tuner.finish(me, above, below)
	show(player, me)
	self:save(player)
end
function Tuner:save(player)
	local me = self.of[player]
	if not (me and self.store and me.loaded) then return end -- (not read: never written over)
	task.spawn(pcall, self.store.SetAsync, self.store, tostring(player.UserId), math.round(me.skill * 10) / 10, KEEP)
end
function Tuner:leave(player)
	self:save(player)
	self.of[player] = nil
end

return Tuner
