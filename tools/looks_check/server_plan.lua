-- Scripted looks check, server half (docs/workshop/tools.md, "looks_check"): run in the Play SERVER after the client
-- half. Workspace attribute ClaudePart picks the plan before it starts: "main" (nothing; all dressed; each trail on all
-- planes; each skin on all planes), "trails", "rares" (each Rare, then Galaxy alone / Circuit Trace alone / both), "under" (each Rare, then nothing / Chrome / Galaxy / Lava / Graffiti three times round), or "ab" (nothing / Confetti / Circuit Trace / all dressed / Galaxy + Circuit
-- Trace, switched every 13 s, four times round: the fair frame-rate comparison), "baseline" (each plane's own looks for
-- two minutes, then every heavy trail and the two heaviest skins weighed one by one) or "worst" (attribute ClaudeWorst
-- "skin|trail" on all 12 for two minutes, then own looks and worst case switched every 20 s) or "profile" (own looks, three heavy, worst,
-- twice round, then own looks for four minutes: for .planning/engine-research/) or "tiers" (bots dressed
-- as regular, experienced and ace pilots really are, twice round). ClaudeBase offsets the step numbers.
-- Runs the timeline. Every plane's Skin and Trail attributes are forced per segment (test rigging only:
-- the server's own hit shapes do not follow), re-applied for respawned planes. Pauses outside the ACTIVE phase.
if workspace:GetAttribute("ClaudeRun") then return "already running" end
workspace:SetAttribute("ClaudeRun", true)
local planes = workspace:WaitForChild("Planes")
local status = game.ServerStorage.MatchStatus
local function phase() local ok, s = pcall(function() return status:Invoke() end) return ok and tostring(s.phase) or "?" end

local TRAILS = { "chalk_dust", "circuit_trace", "confetti", "dragon_embers", "folded_petals", "glitch_pixels", "gold_stars", "goo_bubbles", "rainbow_marker", "mini_planes", "music_notes", "stardust", "storm_sparks" }
local SKINS = { "hazard_stripes", "carbon_fiber", "racing_stripe", "eight_bit", "neon_grid", "flame_decals", "tie_dye", "jungle_camo", "lava", "galaxy", "slime", "holographic", "glitch", "thunderstorm", "circuit_board", "comic_book", "shark_jet", "dragon", "origami_crane" }
local RARES = { "lava", "galaxy", "slime", "holographic", "glitch", "thunderstorm", "circuit_board", "comic_book", "treasure_map", "chrome", "cherry_blossom", "graffiti" }
local MIX = { { "galaxy", "circuit_trace" }, { "dragon", "dragon_embers" }, { "origami_crane", "folded_petals" }, { "comic_book", "confetti" }, { "lava", "gold_stars" }, { "slime", "goo_bubbles" },
	{ "holographic", "rainbow_marker" }, { "glitch", "glitch_pixels" }, { "thunderstorm", "storm_sparks" }, { "circuit_board", "circuit_trace" }, { "tie_dye", "music_notes" }, { "neon_grid", "stardust" } }

local plan = {}
local function add(name, kind, settle, dur, view, pick) table.insert(plan, { name = name, kind = kind, settle = settle, dur = dur, view = view or "", pick = pick }) end
local none = function() return nil, nil end
local mix = function(i) local m = MIX[(i - 1) % #MIX + 1] return m[1], m[2] end
local PART = workspace:GetAttribute("ClaudePart") or "main"
if PART == "main" then
	add("bare", "bare", 5, 45, "", none)
	add("bare-overview", "bare", 3, 18, "over", none)
	add("all-dressed", "mixed", 10, 50, "", mix)
	add("all-dressed-overview", "mixed", 3, 18, "over", mix)
	for _, id in TRAILS do add("trail " .. id, "trail", 3, 14, "", function() return nil, id end) end
	for _, id in SKINS do add("skin " .. id, "skin", 6, 16, "", function() return id, nil end) end
	add("bare-end", "bare", 4, 16, "", none)
elseif PART == "trails" then
	for _, id in TRAILS do add("trail " .. id, "trail", 3, 16, "", function() return nil, id end) end
elseif PART == "rares" then -- each Rare on all 12, then where the worst case's time goes (Galaxy alone, Circuit Trace alone, both)
	for _, id in RARES do add("skin " .. id, "skin", 6, 20, "", function() return id, nil end) end
	for round = 1, 3 do
		add("AB bare", "bare", 3, 12.5, "", none)
		add("AB galaxy x12", "skin", 3, 12.5, "", function() return "galaxy", nil end)
		add("AB circuit_trace x12", "trail", 3, 12.5, "", function() return nil, "circuit_trace" end)
		add("AB galaxy+circuit x12", "mixed", 3, 12.5, "", function() return "galaxy", "circuit_trace" end)
		add("AB all-dressed", "mixed", 3, 12.5, "", mix)
	end
elseif PART == "under" then -- each Rare on all 12 (layers on both faces), then the fair frame-rate rounds for the heaviest
	for _, id in RARES do add("skin " .. id, "skin", 5, 12, "", function() return id, nil end) end
	for round = 1, 3 do
		add("AB bare", "bare", 3, 12.5, "", none)
		for _, id in { "chrome", "galaxy", "lava", "graffiti" } do add("AB " .. id .. " x12", "skin", 3, 12.5, "", function() return id, nil end) end
	end
elseif PART == "ab" then -- same flight, looks switched every 13 s, four times round: cancels out where the plane happens to be
	for round = 1, 4 do
		add("AB bare", "bare", 3, 12.5, "", none)
		add("AB confetti x12", "trail", 3, 12.5, "", function() return nil, "confetti" end)
		add("AB circuit_trace x12", "trail", 3, 12.5, "", function() return nil, "circuit_trace" end)
		add("AB all-dressed", "mixed", 3, 12.5, "", mix)
		add("AB galaxy+circuit x12", "mixed", 3, 12.5, "", function() return "galaxy", "circuit_trace" end)
	end
end
-- Each plane's own looks as the game gave them: remembered by name before anything is forced on it.
local own = {}
for _, plane in planes:GetChildren() do own[plane.Name] = { plane:GetAttribute("Skin"), plane:GetAttribute("Trail") } end
local ownLooks = function(_, plane) own[plane.Name] = own[plane.Name] or { plane:GetAttribute("Skin"), plane:GetAttribute("Trail") }; return own[plane.Name][1], own[plane.Name][2] end
if PART == "baseline" then
	for round = 1, 3 do add("own", "own", 4, 45, "", ownLooks) end
	for _, id in { "circuit_trace", "glitch_pixels", "dragon_embers", "water_spray", "backfire", "silver_chaff", "photo_finish", "tix_sparkles", "rocket_smoke", "pixel_burst", "beam_rings", "shard_dust",
		"spirit_wake", "pollen_bloom", "steam_bolts", "coin_spray", "cherry_petals", "spray_paint", "map_path", "volcano", "dye_swirl", "doodle_line", "leaf_flutter" } do
		add("trail " .. id, "trail", 3, 11, "", function() return nil, id end)
	end
	for _, id in { "dragon", "phantom" } do add("skin " .. id, "skin", 5, 15, "", function() return id, nil end) end
elseif PART == "worst" or PART == "profile" then
	local skin, trail = unpack(string.split(workspace:GetAttribute("ClaudeWorst"), "|"))
	local worst = function() return skin, trail end
	-- a room that could really happen: three bots in a Mythical or Legendary with its own heavy trail, the rest as they came
	local HEAVY = { [2] = { "pixel_invader", "pixel_burst" }, [3] = { "phantom", "spirit_wake" }, [4] = { "dragon", "dragon_embers" } }
	local three = function(i, plane) if HEAVY[i] then return HEAVY[i][1], HEAVY[i][2] end return ownLooks(i, plane) end
	if PART == "profile" then -- for reading the MicroProfiler: a normal room, three heavy planes, the worst room, twice round
		for round = 1, 2 do
			add("own", "own", 4, 40, "", ownLooks)
			add("three heavy", "mixed", 6, 26, "", three)
			add("worst", "mixed", 6, 26, "", worst)
		end
		add("own long", "own", 4, 240, "", ownLooks)
	else
	for round = 1, 2 do add("worst", "mixed", 6, 47, "", worst) end
	for round = 1, 2 do
		add("AB own", "own", 4, 16, "", ownLooks)
		add("AB three heavy", "mixed", 4, 16, "", three)
	end
	for _, id in { "shard_dust", "rocket_smoke", "spirit_wake", "volcano", "doodle_line", "coin_spray", "dragon_embers" } do add("trail " .. id, "trail", 3, 11, "", function() return nil, id end) end
	end
end
if PART == "tiers" then -- the room a good player really meets: bots dress by skill (LooksRules.botLooks), same looks every run
	local Looks = require(game.ReplicatedStorage.FlyFightPaper.Shared.LooksRules)
	local function tier(name)
		local dice, worn = Random.new(7), {}
		return function(i, plane)
			if plane:GetAttribute("ControllerType") == "human" then return ownLooks(i, plane) end
			local w = worn[plane.Name]
			if not w then w = { Looks.botLooks(name, function(n) return dice:NextInteger(1, n) end) }; worn[plane.Name] = w end
			return w[1], w[2]
		end
	end
	local regular, experienced, ace = tier("regular"), tier("experienced"), tier("ace")
	for round = 1, 2 do
		add("regular", "mixed", 6, 22, "", regular)
		add("experienced", "mixed", 6, 30, "", experienced)
		add("ace", "mixed", 6, 30, "", ace)
	end
end
local base = workspace:GetAttribute("ClaudeBase") or 0

local cur
local function apply(seg)
	local list = planes:GetChildren()
	table.sort(list, function(a, b)
		local ha, hb = a:GetAttribute("ControllerType") == "human", b:GetAttribute("ControllerType") == "human"
		if ha ~= hb then return ha end
		return a.Name < b.Name
	end)
	for i, plane in list do
		local skin, trail = seg.pick(i, plane)
		if plane:GetAttribute("Skin") ~= skin then plane:SetAttribute("Skin", skin) end
		if plane:GetAttribute("Trail") ~= trail then plane:SetAttribute("Trail", trail) end
	end
end
task.spawn(function()
	while workspace:GetAttribute("ClaudeRun") do
		if cur then pcall(apply, cur) end
		task.wait(0.3)
	end
end)
task.spawn(function()
	local ok, err = pcall(function()
		local i = 1
		while i <= #plan and workspace:GetAttribute("ClaudeRun") do
			local seg = plan[i]
			local waited = false
			while phase() ~= "ACTIVE" do waited = true; workspace:SetAttribute("ClaudeSeg", "pause"); task.wait(1) end
			if waited then task.wait(10) end
			cur = seg
			apply(seg)
			workspace:SetAttribute("ClaudeSeg", table.concat({ base + i, seg.name, seg.kind, seg.settle, seg.dur, seg.view }, "|"))
			workspace:SetAttribute("ClaudeAt", (base + i) .. "/" .. (base + #plan) .. " " .. seg.name)
			local t0, broken = os.clock(), false
			while os.clock() - t0 < seg.dur + 1.5 do
				task.wait(0.5)
				if phase() ~= "ACTIVE" then broken = true; break end
			end
			if not broken then i += 1 end
		end
	end)
	cur = nil
	workspace:SetAttribute("ClaudeSeg", "done")
	workspace:SetAttribute("ClaudeAt", ok and "done" or ("ERROR " .. tostring(err)))
	workspace:SetAttribute("ClaudeRun", nil)
end)
return "plan started: " .. #plan .. " segments, part " .. PART
