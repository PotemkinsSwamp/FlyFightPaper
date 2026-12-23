-- How much aim help each player gets, 1 down to no less than `least` (Alan 2026-12-23: it should "bring everyone around kind of the same
-- skill level" with the best still the best, "so gradual that you don't really notice it", never under 50%, and "the player should never
-- know what's happening"; docs/decisions/2026-12-23-easier-aim-that-eases-off.md; numbers: config combat.aim_tuning).
-- A match gives a score, 0 to 1, from the player's own flying only: folds and times down a minute, shots landed, longest streak, finishing
-- place. A strong score draws the help down and a weak one up, a little (at most `step`), and only between matches: never while they fly.
-- Why the best stay the best: the help follows how well a player DOES, help included. Two who do equally well get equal help, so the
-- better of them pulls ahead again.
-- Kept 45 days in a MemoryStore every server shares (not the save: a server of the older version can't read a new field in it). A new
-- player, or one with nothing kept, starts with all of it.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local T = require(Root.Generated.Gameplay).combat.aim_tuning
local KEEP = 45 * 24 * 3600 -- (the longest a MemoryStore holds anything)

local Tuner = {}
Tuner.__index = Tuner

function Tuner.fresh()
	return { air = 0, folds = 0, downs = 0, assists = 0, shots = 0, hits = 0, streak = 0, best = 0 }
end
-- One thing that happened in the match so far; `seconds` for "air".
function Tuner.event(match, kind, seconds)
	if kind == "fold" then
		match.folds += 1; match.streak += 1; match.best = math.max(match.best, match.streak)
	elseif kind == "down" then
		match.downs += 1; match.streak = 0
	elseif kind == "assist" then
		match.assists += 1
	elseif kind == "shot" then
		match.shots += 1
	elseif kind == "hit" then
		match.hits += 1
	elseif kind == "air" then
		match.air += seconds
	end
end
-- How well the match went, 0 to 1. `place`: 1 finished first, 0 last, nil when they left before the end.
function Tuner.score(match, place)
	local minutes = math.max(match.air, 1) / 60
	local parts = {
		folds = (match.folds + match.assists * T.assist) / minutes / T.folds_top,
		downs = 1 - match.downs / minutes / T.downs_top,
		aim = match.hits / math.max(match.shots, 20) / T.lands_top,
		streak = match.best / T.streak_top,
		place = place,
	}
	local sum, share = 0, 0
	for name, part in parts do
		sum += T.shares[name] * math.clamp(part, 0, 1); share += T.shares[name]
	end
	return sum / share
end
-- The help after a match, from the help before it. A short stay in the air counts for less.
function Tuner.after(help, match, place)
	local goal = 1 - (1 - T.least) * math.clamp((Tuner.score(match, place) - T.weak) / (T.strong - T.weak), 0, 1)
	return math.clamp(help + math.clamp((goal - help) * T.toward, -T.step, T.step) * math.min(match.air / T.full_s, 1), T.least, 1)
end

-- The server's players. `store`: a MemoryStore map, or nil (Studio, tests).
function Tuner.new(store)
	return setmetatable({ of = {}, store = store }, Tuner)
end
-- Their device reads EasyAim, in hundredths.
local function show(player, me)
	player:SetAttribute("EasyAim", math.round(me.help * 100) / 100)
end
function Tuner:join(player)
	if self.of[player] then return end
	local me = { help = 1, match = Tuner.fresh() }
	self.of[player] = me
	show(player, me)
	if self.store then
		task.spawn(function()
			local ok, saved = pcall(self.store.GetAsync, self.store, tostring(player.UserId))
			if ok and type(saved) == "number" and saved == saved and self.of[player] == me then
				me.help = math.clamp(saved, T.least, 1)
				show(player, me)
			end
			me.loaded = ok
		end)
	end
end
function Tuner:note(player, kind, seconds)
	local me = self.of[player]
	if me then Tuner.event(me.match, kind, seconds) end
end
-- The match is over for them (`place` nil: they left it).
function Tuner:finished(player, place)
	local me = self.of[player]
	if not me or me.match.air < T.least_s then return end -- (too short to say anything: it counts with what comes next)
	me.help, me.match = Tuner.after(me.help, me.match, place), Tuner.fresh()
	show(player, me)
	if self.store and me.loaded then -- (not read: never written over)
		task.spawn(pcall, self.store.SetAsync, self.store, tostring(player.UserId), math.round(me.help * 1000) / 1000, KEEP)
	end
end
function Tuner:leave(player)
	self:finished(player)
	self.of[player] = nil
end

return Tuner
