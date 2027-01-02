-- The cardboard blimp on the server (docs/systems/day-modes.md, "The blimp"): shots and planes that touch it, its guns, its wind, and how
-- bots go at it. BlimpRules keeps the score, BlimpBody the shape; there is no part in the world for it, each screen draws its own.
-- DayModes makes one as the mode begins; CombatService, FlightService and BotService ask it (`day.blimp`).
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.BlimpRules)
local Body = require(Root.Shared.BlimpBody)
local CombatRules = require(Root.Shared.CombatRules)
local Catalog = require(Root.Shared.Catalog)
local Rating = require(Root.Shared.PilotRating)
local World = require(Root.Generated.Gameplay).world
local N = Rules.NUMBERS

local Blimp = {}
Blimp.__index = Blimp

-- What a pilot does to it a second: the guns' damage a second fired without a pause, times this share (in range, on the trigger, hitting).
-- It sets what every part holds, so that a usual room has it down in four to five minutes.
local SHARE = 0.075 -- (measured 2027-01-02: eleven bots did 69 a second, 0.076)
local BY_LEVEL = { 0.5, 0.8, 1, 1.25 } -- times that, by the pilot's level (PilotRating, 1 to 4; bots by their tier)
local UNKNOWN = 2 -- the level of a player without a number yet

local SEEN = 700 -- studs from its middle: further off no gun looks
local STAPLE_GAP = 0.09 -- seconds between the shots of a burst
local MISS = { 18, 40 } -- studs a miss goes past the plane
local DODGE = 14 -- studs: a plane this far from where the shot was aimed has flown out of its way
local WIND_FOR = 0.25 -- seconds one push lasts (it is given anew ten times a second)

local NEAR = 300 -- studs from the middle: planes further off can't touch it (it is 400 long)
-- Bots: they fly at a part, turn off this near to it, and come back from this far or after so many seconds.
local TURN_OFF, COME_BACK, AWAY_SECONDS = 150, 330, 3
local BOT_ROOM, BOT_LOOK = 45, 190 -- studs they keep from the hull, and how far ahead they mind it (further, and they never get to shoot)
local RIVAL, RIVAL_KEPT = 50, 90 -- a rival this near is fought first, and until this far (120 and 220 until Alan 2027-01-02: "none of the bots are focusing on the blimp")
-- It has won: who comes down when (people first), and how long one gun after the other goes on firing.
local FALL_FROM, FALL_EACH, FIRES_FOR = 0.35, 0.12, 6
local REACH = 30 -- studs from a plane's middle to its furthest corner, at most

function Blimp.new(day)
	local part = Instance.new("Part")
	part.Name = "blimp" -- (for the crash's reason only: never in the world)
	return setmetatable({ day = day, rules = day.rules, flight = day.flight, combat = day.combat, lost = 0, loose = 0, random = Random.new(), part = part, errands = {} }, Blimp)
end

-- What this room is expected to do to it a second (BlimpRules' `skill`).
function Blimp.skill(flight, ids)
	local total = 0
	for _, id in ids do
		local p = flight.byId[id]
		local dps = 0
		for _, weapon in p and p.loadout.weapon_mounts or {} do
			if weapon and weapon ~= "" then dps += Catalog.weaponDPS(flight.catalog:get(weapon)) end
		end
		local rating = p and p.player and p.player:GetAttribute("PilotRating")
		local level = p and not p.player and table.find(Rating.TIERS, p.tier or "") or type(rating) == "number" and Rating.level(rating) or UNKNOWN
		total += dps * SHARE * BY_LEVEL[math.clamp(math.round(level), 1, #BY_LEVEL)]
	end
	return total
end

function Blimp:solid() return not self.day.over and Body.solid(self.rules.phase) end
-- Where it is now (worked out once a frame).
function Blimp:frame()
	local seconds = self.day:now() - self.rules.startedAt
	if not self.seconds or math.abs(seconds - self.seconds) > 0.008 then 
		self.seconds = seconds
		self.place = self.rules.phase == "WON" and Body.wonPose(seconds - N.endAt, self.lost, self.loose) or Body.pose(seconds, self.lost, self.loose)
	end
	return self.place
end

-- SHOTS AT IT (CombatService:step) -----------------------------------------------------------------------------------------------------------

function Blimp:cast(from, delta, radius)
	if not self:solid() then return nil end
	return Body.cast(self:frame(), from, delta, radius, self.rules.offed)
end
function Blimp:hit(attacker, part, amount, at, weapon)
	local result = part and self.rules:damage(attacker.id, part, amount, self.day:now())
	if not result or result.dealt <= 0 then return end
	self.flight.records[attacker.id].hits += 1
	self.combat:emit({ kind = "hit", owner = attacker.id, target = "blimp", damage = result.dealt, position = at, weapon = weapon,
		part = part, left = math.round((self.rules.health[part] or 0) / self.rules.max[part] * 100), weak = result.inner or nil })
end

-- PLANES THAT FLY INTO IT (FlightService:step): the way out, or nil ----------------------------------------------------------------------------

function Blimp:touch(p)
	if p.area or p.practice or not self:solid() then return nil end
	local frame = self:frame()
	if (p.body.Position - frame.Position).Magnitude > NEAR or not Body.near(frame, p.body.Position, REACH) then return nil end
	local points = { p.body.Position }
	local colliders = p.model:FindFirstChild("Colliders")
	for _, piece in colliders and colliders:GetChildren() or {} do
		for i = 0, 7 do table.insert(points, piece.CFrame * (piece.Size * Vector3.new(i % 2 - 0.5, i // 2 % 2 - 0.5, i // 4 - 0.5))) end
	end
	return Body.touch(frame, points, self.rules.offed)
end

-- TEN TIMES A SECOND (DayModes:step) ---------------------------------------------------------------------------------------------------------

function Blimp:step(planes, now, dt)
	local rules = self.rules
	self.lost = Body.follow(self.lost, rules:_lost(), dt)
	self.loose = Body.follow(self.loose, Body.loose(rules.health.balloon / rules.max.balloon), dt)
	self.seconds = nil
	if not self:solid() then return end
	local frame, server = self:frame(), workspace:GetServerTimeNow()
	if rules.phase == "WON" then self:finale(planes, self.seconds - N.endAt, frame);return end
	self:shoot(planes, now, server, frame)
	for id, plane in planes do
		local push = plane.flying and Body.wind(frame, plane.position, self.seconds, rules.offed)
		-- ponytail: bots aren't blown about, their steering doesn't read Knock
		if push then
			local model = self.flight.byId[id].model
			model:SetAttribute("Knock", push);model:SetAttribute("KnockUntil", server + WIND_FOR)
		end
	end
end

-- Nobody brought it down (Alan 2027-01-02): all its guns fire and every plane in the air comes down, for show: no crash on anybody's card.
-- One gun a step, so a message never carries too many shots to arrive.
function Blimp:finale(planes, u, frame)
	local order = {}
	for id, plane in planes do if plane.flying then table.insert(order, id) end end
	local function person(id) return self.flight.byId[id].player ~= nil end
	table.sort(order, function(a, b) if person(a) ~= person(b) then return person(a) end;return a < b end)
	if not self.falls then
		self.flight:setSafe(true)
		self.falls, self.gun = {}, 0
		for i, id in order do self.falls[id] = FALL_FROM + (i - 1) * FALL_EACH end
	end
	if u < FIRES_FOR then
		for _ = 1, N.guns do
			self.gun = self.gun % N.guns + 1
			if not self.rules.offed["gun" .. self.gun] then
				local from, facing = Body.axle(frame, self.gun)
				local p = self.flight.byId[order[1]]
				local way = p and p.body.Position - from
				if not way or way.Unit:Dot(facing) < 0.2 then way = facing + Vector3.new(0, -0.35, 0) + self.random:NextUnitVector() * 0.35 end
				self:show(self.gun, self.flight.catalog:get(N.weapons[(self.gun - 1) % #N.weapons + 1].id), from, way.Unit)
				break
			end
		end
	end
	for _, id in order do
		if u >= (self.falls[id] or 0) then self.flight:destroy(self.flight.byId[id], { kind = "won" }, "weapon") end
	end
end

-- A shot of its own, as the screens draw it.
function Blimp:show(slot, weapon, from, way, seconds)
	local now, combat = workspace:GetServerTimeNow(), self.combat
	combat.serial += 1
	combat:emit({ kind = "shot", id = combat.serial, owner = "blimp", slot = slot, weapon = weapon.id, position = from + way * Body.BARREL, direction = way,
		speed = weapon.projectile_speed, expires = now + (seconds or weapon.lifetime), time = now })
end

function Blimp:shoot(planes, now, server, frame)
	local rules, muzzles, targets = self.rules, {}, {}
	for i = 1, N.guns do
		if not rules.offed["gun" .. i] then
			local position, facing = Body.axle(frame, i)
			muzzles["gun" .. i] = { position = position, facing = facing }
		end
	end
	if not next(muzzles) then return end
	for id, plane in planes do
		-- (a roof between them is cover: one look from its middle for all six guns)
		if plane.flying and (plane.position - frame.Position).Magnitude < SEEN and not self.flight:protected(self.flight.byId[id], server)
			and self.combat:visible(frame.Position, plane.position) then targets[id] = { position = plane.position, flying = true } end
	end
	local burst = {}
	for _, shot in rules:shots(now, targets, muzzles) do
		local wait = (burst[shot.gun] or 0) * STAPLE_GAP
		burst[shot.gun] = (burst[shot.gun] or 0) + 1
		if wait == 0 then self:fire(shot) else task.delay(wait, self.fire, self, shot) end
	end
end

-- One shot of its guns: told to the screens like a plane's; whether it hits is already settled, the damage comes when it gets there.
function Blimp:fire(shot)
	local p, combat = self.flight.byId[shot.target], self.combat
	if self.day.blimp ~= self or not self:solid() or not p or self.rules.offed[shot.gun] then return end
	local weapon, slot = self.flight.catalog:get(shot.weapon), tonumber(string.sub(shot.gun, 4))
	local from = Body.axle(self:frame(), slot)
	local aim, seconds = p.body.Position, 0
	for _ = 1, 2 do
		seconds = math.min(CombatRules.travelTime(weapon, (aim - from).Magnitude), weapon.lifetime)
		aim = p.body.Position + p.body.AssemblyLinearVelocity * seconds
	end
	local way = (aim - from).Unit
	if not shot.hit then
		local side = way:Cross(self.random:NextUnitVector())
		way = (aim + (side.Magnitude > 0.01 and side.Unit or Vector3.yAxis) * self.random:NextNumber(MISS[1], MISS[2]) - from).Unit
	end
	self:show(slot, weapon, from, way, shot.hit and seconds or math.min(seconds * 1.6, weapon.lifetime))
	if not shot.hit then return end
	local life = p.life
	task.delay(seconds, function()
		if self.day.blimp ~= self or self.day.over or self.flight.byId[p.id] ~= p or p.life ~= life or p.model:GetAttribute("State") ~= "FLYING" then return end
		if (p.body.Position - aim).Magnitude > DODGE then return end
		local at = p.body.Position
		local dealt = self.flight:damage(p, shot.damage, "weapon", nil, { kind = "weapon", weapon = weapon.id })
		if dealt > 0 then combat:emit({ kind = "hit", owner = "blimp", target = p.id, damage = dealt, position = at, weapon = weapon.id }) end
	end)
end

-- BOTS ------------------------------------------------------------------------------------------------------------------------------------

-- How far until a bot flying that way comes too near the hull, or nil. `flown`: what it has looked along already.
function Blimp:ahead(from, delta, radius, flown)
	if not self:solid() then return nil end
	local far = Body.ahead(self:frame(), from, delta, radius + BOT_ROOM)
	return far and flown + far < BOT_LOOK and far or nil
end

-- The part this bot goes for: near, on its side, and best through a hole or at a propeller.
function Blimp:pick(p, position, frame)
	local rules = self.rules
	local best, least = nil, math.huge
	local function look(part, name, bonus)
		local place = frame * Body.PLACES[name]
		local out = place.Position - frame * Vector3.new(0, 0, Body.PLACES[name].Position.Z)
		local way = position - place.Position
		local cost = way.Magnitude + (out:Dot(way) < 0 and 500 or 0) - bonus + rules.health[part] / rules.max[part] * 250 + (p.seat * 37 + #name * 61 + string.byte(name, -1) * 53) % 120 -- (what is torn already first; they spread out a little)
		if cost < least then best, least = { part = part, place = name }, cost end
	end
	for i = 1, N.plates do
		local name = "plate" .. i
		if rules.offed[name] then look("balloon", name, 250) else look(name, name, 120) end
	end
	for i = 1, N.guns do if not rules.offed["gun" .. i] then look("gun" .. i, "gun" .. i, -60) end end
	for i = 1, 2 do if not rules.offed["prop" .. i] then look("prop" .. i, "prop" .. i, 100) end end
	return best
end

-- DayModes:bot. { spot, aim } to shoot at it, { spot } to turn away for the next run, nil: fight as ever.
function Blimp:bot(p, position)
	local rules = self.rules
	local bots = self.day.rounds.bots
	if not self:solid() then return nil end
	local brain = bots.brains[p.id]
	for _, other in self.flight.pilots do
		local near = brain and brain.target == other and RIVAL_KEPT or RIVAL
		if other ~= p and (other.body.Position - position).Magnitude < near and other.model:GetAttribute("State") == "FLYING"
			and self.combat:enemy(p, other) and bots:sees(p, other) then return nil end
	end
	local frame, now = self:frame(), workspace:GetServerTimeNow()
	local errand = self.errands[p.id]
	if not errand or errand.life ~= p.life then errand = { life = p.life };self.errands[p.id] = errand end
	if errand.away then
		if now < errand.till and (position - frame * errand.from).Magnitude < COME_BACK then return { spot = errand.away } end
		errand.away, errand.goal = nil, nil
	end
	local goal = errand.goal
	if goal and (goal.part == "balloon") ~= (rules.offed[goal.place] == true) then goal = nil end -- (it came off meanwhile)
	goal = goal or self:pick(p, position, frame)
	errand.goal = goal
	if not goal then return nil end
	local place = Body.PLACES[goal.place].Position
	local at = frame * place
	if (position - at).Magnitude < TURN_OFF then
		-- Past it: on along the way it flies, out to the side it came from.
		local side = frame:PointToObjectSpace(position)
		local out = frame:VectorToWorldSpace(Vector3.new(side.X >= 0 and 1 or -1, 0, 0))
		local ahead = p.body.CFrame.LookVector * Vector3.new(1, 0, 1)
		local away = position + out * 350 + ahead * 200
		local x, z = World.width_studs / 2 - 180, World.depth_studs / 2 - 180
		errand.away = Vector3.new(math.clamp(away.X, -x, x), math.clamp(position.Y, 200, 520), math.clamp(away.Z, -z, z))
		errand.from, errand.till = place, now + AWAY_SECONDS
		return { spot = errand.away }
	end
	return { spot = at, aim = at }
end

return Blimp
