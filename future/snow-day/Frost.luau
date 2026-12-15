-- Snow Day FlightTest only. The server owns exposure. The display shares the clock and bounds.
local Blizzard = require(script.Parent.Blizzard)
local Frost = {}
Frost.sites = {
	Vector3.new(-453, 94, -379), Vector3.new(253, 94, -593),
	Vector3.new(283, 94, 562), Vector3.new(-732, 94, 423),
}
Frost.radii = Vector3.new(156, 182, 156)
Frost.core = .59
Frost.loss = .12
Frost.stormLoss = .22
local swap, overlap, warning = 40, 2, 5

function Frost.phase(i, elapsed)
	if not elapsed or elapsed < 0 then return false, 0 end
	local t = (elapsed - (i % 2 == 0 and swap or 0)) % (2 * swap)
	if elapsed < swap and i % 2 == 0 then return false, 0 end
	local left = swap + overlap - t
	return left > 0, math.clamp(left / warning, 0, 1)
end

-- A fast fly-through can cross the whole hot center between position samples.
function Frost.contact(a, b, elapsed, dt)
	local best = 1
	for i, center in Frost.sites do
		local active = Frost.phase(i, elapsed)
		local was = Frost.phase(i, elapsed - dt)
		if not active and not was then continue end
		local start = ((was and a or b) - center) / Frost.radii
		local finish = ((active and b or a) - center) / Frost.radii
		local v = finish - start
		local t = math.clamp(-start:Dot(v) / math.max(1e-8, v:Dot(v)), 0, 1)
		best = math.min(best, (start + v*t).Magnitude)
	end
	return math.clamp((1 - best) / (1 - Frost.core), 0, 1)
end

function Frost.travel(s, pos, dt, elapsed)
	local heat = Frost.contact(s.last or pos, pos, elapsed, dt)
	s.last = pos
	if heat > 0 then
		-- Apply the deepest penetration once per pass, independent of simulation rate.
		s.entry = s.entry or s.seconds
		s.seconds = math.min(s.seconds, s.entry * (1 - heat))
		s.untilTime = elapsed + 1.55
		s.full = s.seconds < .01
	else
		s.entry = nil
		s.seconds = math.min(120, s.seconds + dt*(1+2*Blizzard.cold(elapsed)))
	end
	return math.clamp((s.seconds - 30) / 90, 0, 1)
end

function Frost.step(p, dt, now, epoch, boosting)
	if not epoch or p.pin or p.lessonPlayer then return 1 end
	local s = p.snow
	if not s or s.life ~= p.life or s.epoch ~= epoch then
		s = {seconds = 0, life = p.life, epoch = epoch}
		p.snow = s
	end
	local pos = p.body.Position
	local elapsed = now - epoch
	local amount = math.clamp((s.seconds - 30) / 90, 0, 1)
	if now < (p.spawnProtectionUntil or 0) or pos.Y >= 628 then
		s.last, s.entry = nil, nil
	else
		amount = Frost.travel(s, pos, dt, elapsed)
	end
	local powered = boosting or (p.model:GetAttribute("Lift") or 0) > 0
	local mode = elapsed < (s.untilTime or -1) and (s.full and "Warm" or "Thaw") or ""
	local q = math.round(amount * 200)
	local cap = Frost.loss + (Frost.stormLoss-Frost.loss)*Blizzard.cold(elapsed)
	local penalty = if powered then math.round(cap*q*5) else 0
	if q ~= s.q or mode ~= s.mode or penalty ~= s.penalty then
		p.model:SetAttribute("SnowLoss",penalty/1000)
		s.penalty = penalty
		p.model:SetAttribute("SnowFrost", q / 200)
		p.model:SetAttribute("SnowHeat", mode)
		s.q, s.mode = q, mode
	end
	return 1 - penalty/1000
end

return Frost
