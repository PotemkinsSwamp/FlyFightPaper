-- What landing a hit sounds and feels like (Alan 2026-12-22: "what we should be hearing is the projectile and then the tearing of the
-- paper every time they hit ... like they're getting closer to destroying it"; "It almost needs to feel physical"). The sound is made
-- of the damage (Alan 2026-12-24, of a set tear on every hit: "it feels like it's just playing a sound"):
--   the shot lands: louder and lower the more of that plane it took;
--   no piece came off: a short crackle of paper, as long as the damage was big;
--   a piece came off: the rip, on the frame the scrap leaves the plane (PaperBites), and nothing over it.
-- What it is made of goes by the plane that is hit (his pick): a light plane crisp paper, a medium one crunchy, a heavy one card.
-- Phones buzz with it: a light tap for a hit, a stronger one for a piece.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Audio = require(script.Parent.Audio)
local Feel = {}

-- The recordings are in Audio, "crisp_land1" and so on: how many of each, taken in turn so a fast gun never repeats itself.
local PAPER = { slim = { key = "crisp", land = 4, tear = 3 }, standard = { key = "crunch", land = 4, tear = 3 }, heavy = { key = "card", land = 3, tear = 3 } }
local PITCH = { light = 1.12, medium = 0.96, heavy = 0.78 } -- a heavier shot lands lower
local LOUD = 0.55 -- of what the recordings are set to (Alan 2026-12-24: "a little too loud")
local BIG = 0.12 -- a hit that takes this share of a plane's health is as loud as one gets
local QUIET = 0.45 -- how loud the smallest hit is against that
local CRACKLE = { 0.05, 0.22 } -- seconds: the smallest hit's crackle, the biggest's
local TOGETHER = 0.25 -- seconds: a piece coming off this close to your hit is that hit's
local TAP_GAP = 0.09 -- seconds between buzzes: a fast gun must not run into one long buzz

local Class = {}
for _, weapon in require(Root:WaitForChild("Generated"):WaitForChild("Catalog")).weapons do Class[weapon.id] = weapon.class end
local turn = { land = 0, tear = 0 }
local struck = setmetatable({}, { __mode = "k" }) -- plane -> { when you last hit it, that hit's crackle }
local ripped = setmetatable({}, { __mode = "k" }) -- plane -> when a piece last came off it that no hit of yours has claimed

local function paperOf(plane)
	if not plane then return PAPER.heavy end -- (the blimp: cardboard)
	local look = plane:FindFirstChild("Appearance")
	return PAPER[string.match(look and look:GetAttribute("Build") or "", "^body_(%l+)")] or PAPER.standard
end
local function play(paper, kind, loud, speed, length)
	local name = paper.key .. "_" .. kind
	if paper[kind] then
		turn[kind] = turn[kind] % paper[kind] + 1
		name ..= turn[kind]
	end
	local sound = Audio.play(name, nil, nil, nil, speed, length)
	if sound then sound.Volume *= LOUD * loud end
	return sound
end

local buzzes, buzzed = nil, 0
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

Feel.buzz = buzz -- ("tap" or "bite")

local function rip(plane)
	buzz("bite")
	play(paperOf(plane), "rip", 1, 0.95 + math.random() * 0.1)
end

-- Your shot of `weapon` took `damage` off `plane`.
function Feel.hit(plane, weapon, damage)
	local much = math.clamp((damage or 0) / math.max(1, plane and plane:GetAttribute("OriginalHealth") or 100) / BIG, 0, 1)
	local paper = paperOf(plane)
	play(paper, "land", QUIET + (1 - QUIET) * much, (PITCH[Class[weapon]] or 1) * (1.06 - 0.16 * much))
	if plane and ripped[plane] and os.clock() - ripped[plane] < TOGETHER then -- the piece came off first (health can arrive before the hit's word)
		ripped[plane] = nil
		rip(plane)
		return
	end
	buzz("tap")
	local crackle = play(paper, "tear", (QUIET + (1 - QUIET) * much) * 0.8, 0.95 + math.random() * 0.15, CRACKLE[1] + (CRACKLE[2] - CRACKLE[1]) * much)
	if plane then struck[plane] = { os.clock(), crackle } end
end
-- A piece came off `plane`, this frame: heard and felt only if you did it.
function Feel.bite(plane)
	local mine = struck[plane]
	if mine and os.clock() - mine[1] < TOGETHER then
		struck[plane] = nil
		if mine[2] then mine[2].Volume = 0 end -- (the rip is this hit's tear)
		rip(plane)
	else
		ripped[plane] = os.clock()
	end
end

return Feel
