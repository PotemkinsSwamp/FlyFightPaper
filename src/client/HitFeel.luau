-- What landing a hit sounds and feels like (Alan 2026-12-22: "what we should be hearing is the projectile and then the tearing of the
-- paper every time they hit ... like they're getting closer to destroying it"; "It almost needs to feel physical"): the shot landing in
-- paper, then a tear that gets longer as that plane weakens; the longest when a bite comes off it (PaperBites). Phones buzz: a light tap
-- for a hit, a stronger one for a bite. Alan picks among SETS by ear (Dev > Marks and bonuses > "Hit sound").
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Audio = require(script.Parent.Audio)
local Feel = {}

-- Each set's recordings are in Audio, "crisp_land1" and so on: how many of each, taken in turn so a fast gun never repeats itself.
local SETS = { { name = "Crisp paper", key = "crisp", land = 4, tear = 3 }, { name = "Crunchy paper", key = "crunch", land = 4, tear = 3 },
	{ name = "Heavy card", key = "card", land = 3, tear = 3 } }
local PITCH = { light = 1.12, medium = 0.96, heavy = 0.78 } -- a heavier shot lands lower
local TEAR = { 0.12, 0.34 } -- seconds a hit's tear lasts: on a whole plane, on one nearly gone
local RECENT = 0.8 -- seconds after your hit that a bite off that plane is yours
local TAP_GAP = 0.09 -- seconds between buzzes: a fast gun must not run into one long buzz

local Class = {}
for _, weapon in require(Root:WaitForChild("Generated"):WaitForChild("Catalog")).weapons do Class[weapon.id] = weapon.class end
local turn = { land = 0, tear = 0 }
local struck = setmetatable({}, { __mode = "k" }) -- plane -> when you last hit it
local buzzes, buzzed = nil, 0

local function set() return SETS[Root:GetAttribute("DevHitSound") or 1] end
local function nextOf(kind)
	local s = set()
	turn[kind] = turn[kind] % s[kind] + 1
	return s.key .. "_" .. kind .. turn[kind]
end

local function buzz(kind)
	if Root:GetAttribute("Vibration") == false or kind == "tap" and os.clock() - buzzed < TAP_GAP then return end
	buzzed = os.clock()
	if buzzes == nil then
		buzzes = {}
		for name, wave in { tap = { 0.35, 35 }, bite = { 0.9, 110 } } do -- how strong, how many milliseconds
			local ok, effect = pcall(function()
				local e = Instance.new("HapticEffect")
				e.Type = Enum.HapticEffectType.Custom
				e:SetWaveformKeys({ FloatCurveKey.new(0, wave[1], Enum.KeyInterpolationMode.Linear), FloatCurveKey.new(wave[2], 0, Enum.KeyInterpolationMode.Linear) })
				e.Parent = workspace
				return e
			end)
			if ok then buzzes[name] = effect end
		end
	end
	if buzzes[kind] then buzzes[kind]:Play() end
end

-- Your shot of `weapon` hit `plane`, which has this share of its health left.
function Feel.hit(plane, weapon, share)
	if plane then struck[plane] = os.clock() end
	buzz("tap")
	if not set() then Audio.play("hit") return end
	Audio.play(nextOf("land"), nil, nil, nil, PITCH[Class[weapon]] or 1)
	Audio.play(nextOf("tear"), nil, nil, nil, 0.95 + math.random() * 0.15, TEAR[1] + (TEAR[2] - TEAR[1]) * (1 - math.clamp(share, 0, 1)))
end
-- A bite came off `plane`: heard and felt only if you did it.
function Feel.bite(plane)
	if not struck[plane] or os.clock() - struck[plane] > RECENT then return end
	buzz("bite")
	if set() then Audio.play(set().key .. "_rip", nil, nil, nil, 0.95 + math.random() * 0.1) end
end

-- The Dev button: the next set (the last is the old ping), played as six hits on a plane that gets weaker.
function Feel.try()
	local now = (Root:GetAttribute("DevHitSound") or 1) % (#SETS + 1) + 1
	Root:SetAttribute("DevHitSound", now)
	task.spawn(function()
		for i = 1, 6 do
			if Root:GetAttribute("DevHitSound") ~= now then return end
			Feel.hit(nil, "pellet", 1 - i / 7)
			if i % 3 == 0 and set() then Audio.play(set().key .. "_rip") end
			task.wait(0.22)
		end
	end)
end
function Feel.name() return set() and set().name or "old ping" end

return Feel
