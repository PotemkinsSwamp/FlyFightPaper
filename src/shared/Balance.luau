-- Live balance (Alan 2026-12-20: a safety net for a game-breaking number between updates). The Configs entry "balance"
-- (Creator Hub > Configs) holds only the numbers changed, as { "weapons.pellet.damage": 3, "combat.respawn_seconds": 4 }.
-- The server takes it as each match starts and hands it to every player's game through the root's Balance attribute,
-- so a fight never changes under anyone. A number counts only if it is one listed here and between half and double
-- what the game ships with; anything else is ignored. Every Catalog reads the same entries, so a change reaches all.
local Root = script.Parent.Parent
local Catalog = require(Root.Generated.Catalog)
local Gameplay = require(Root.Generated.Gameplay)

local Balance = { KEY = "balance", RAMS_KEY = "screenRams" }
local FIELDS = {
	weapons = { damage = true, shot_interval = true, burst_period = true, shots_before_cooldown = true, cooldown_seconds = true, projectile_speed = true, kick_deg = true,
		drag = true, drop = true, lifetime = true, fall_drag = true, fall_gravity = true },
	utilities = { boost_seconds = true, speed_factor = true },
	structures = { base_speed = true, base_health = true, base_turn = true, base_lift = true, speed_delta = true, health_delta = true, turn_delta = true, lift_delta = true },
}
local COMBAT = { respawn_seconds = true, spawn_protection_seconds = true }
local shipped = {} -- path -> the game's own number, kept the first time the path is changed

local function find(path) -- the table and field a path names, or nil
	local field = path:match("^combat%.([%w_]+)$")
	if field then return COMBAT[field] and Gameplay.combat or nil, field end
	local group, id, f = path:match("^(%a+)%.([%w_]+)%.([%w_]+)$")
	if not (group and FIELDS[group] and FIELDS[group][f]) then return nil end
	for _, entry in Catalog[group] do
		if entry.id == id then return entry, f end
	end
	return nil
end

-- Puts the game's own numbers back, then makes the changes (path -> number). Returns the changes it made.
function Balance.apply(changes)
	for path, n in shipped do
		local t, f = find(path)
		t[f] = n
	end
	local made = {}
	for path, n in type(changes) == "table" and changes or {} do
		local t, f
		if type(path) == "string" then t, f = find(path) end
		local base = t and (shipped[path] or t[f])
		if type(base) == "number" and base > 0 and type(n) == "number" and n >= base / 2 and n <= base * 2 then
			shipped[path], t[f], made[path] = base, n, n
		end
	end
	return made
end

-- Server only: keeps the Configs entry's newest value in Balance.latest (nil until it comes; then the game's own numbers).
function Balance.watch()
	task.spawn(function()
		local Config = game:GetService("ConfigService")
		local ok, live = pcall(Config.GetConfigAsync, Config)
		while not ok do
			task.wait(60)
			ok, live = pcall(Config.GetConfigAsync, Config)
		end
		live.UpdateAvailable:Connect(function() live:Refresh() end)
		local function take() Balance.latest = live:GetValue(Balance.KEY) end
		live:GetValueChangedSignal(Balance.KEY):Connect(take)
		take()
		-- Plane into plane judged on the player's own screen (docs/plan/PLANE-COLLISION-PLAN.md), on since Alan's go of
		-- 2026-12-22. The way back without a publish: the Configs entry "screenRams" = false, from the next match on.
		local function rams() Balance.screenRams = live:GetValue(Balance.RAMS_KEY) ~= false end
		live:GetValueChangedSignal(Balance.RAMS_KEY):Connect(rams)
		rams()
	end)
end

return Balance
