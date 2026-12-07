-- The airstream (Alan 2026-12-07; it took the old white streak's place, on the player's own screen only): while the
-- plane flies faster than its build (boost, speed power-ups, dives) thin see-through wind lines stream from ahead of it
-- back past the lens, more and faster the faster it goes. Each line rides with the lens and comes straight at it, so on
-- the screen it only moves outward from where it started, and none starts in the middle where the plane and its booster
-- are. None start once the boost is let go or the speed is back at the build's; the last is gone LINES.life later.
-- Pure numbers; ChaseCamera draws them. Sizes and counts: Claude's first numbers (tried in Play 2026-12-07: lines 40
-- studs out hid behind the town's buildings, and thinner or fainter ones could not be seen against the cream walls),
-- waiting for Alan's word on the film.
local Air = {}
Air.LINES = {
	from = 0.15, -- of the speed scale (0 = the build's speed, 1 = 40% over or more) before any line shows
	rate = 100, -- lines a second at the top of the scale (about 22 out at once, half of them in view); fewer below, in step
	speed = { 40, 64 }, -- studs a second toward the lens, at the scale's bottom and top
	life = 0.3, -- seconds a line lasts at most
	ahead = 16, -- studs in front of the lens a line starts: nearer than the plane (24), so the town cannot hide it
	near = 1.6, -- a line that close to the lens is gone (far off the screen's edge by then)
	-- Where lines start, as slopes off the view's middle line (1 = 45 degrees; x right, y up): anywhere in `wide` x
	-- `tall` either side, but not in the clear box (the plane with its booster, measured in Play: x within 0.34,
	-- y -0.33 to 0, plus room).
	wide = 1.2, tall = 0.6,
	clear = { x = 0.45, down = 0.45, up = 0.3 },
	long = 4, thick = 0.16, -- studs
	solid = 0.65, -- how solid the white is at its strongest
	fadeIn = 0.2, fadeOut = 0.4, -- the shares of its life a line takes to show and to go
	patterns = 64, -- different starting spots before they come round again
}

-- The starting spots, the same every time: { x, y } slopes.
function Air.patterns()
	local L, rng, patterns = Air.LINES, Random.new(11), {}
	while #patterns < L.patterns do
		local x, y = rng:NextNumber(-L.wide, L.wide), rng:NextNumber(-L.tall, L.tall)
		if math.abs(x) > L.clear.x or y < -L.clear.down or y > L.clear.up then table.insert(patterns, { x = x, y = y }) end
	end
	return patterns
end

-- How strongly the airstream blows this frame, 0 to 1: how far over its build's speed the plane flies (`over`, 0 to 1
-- as LINES.from), except that letting go of a boost, or its tank running dry, ends it at once (Alan's beat: gone in
-- about a third of a second) although the plane coasts fast for about three seconds more.
-- ponytail: a dive begun during that coast shows no lines until the speed has been back at the build's; if that is
-- missed, have FlightController publish the dive's own speed.
function Air.scale(state, over, boosting)
	if boosting then state.coasting = false
	elseif state.boosted then state.coasting = true end
	state.boosted = boosting
	if over <= Air.LINES.from then state.coasting = false end
	return state.coasting and 0 or over
end

-- One frame on: the live lines, { age, n = its pattern, speed }. `scale`: Air.scale's. Lines already out play out
-- after it drops.
function Air.step(state, dt, scale)
	local L, lines = Air.LINES, state.lines
	if not lines then
		lines = {}
		state.lines, state.due, state.n = lines, 0, 0
	end
	for i = #lines, 1, -1 do
		local line = lines[i]
		line.age += dt
		if line.age >= L.life or L.ahead - line.speed * line.age <= L.near then table.remove(lines, i) end
	end
	if scale > L.from then
		state.due += dt * L.rate * scale
		while state.due >= 1 do
			state.due -= 1
			state.n = state.n % L.patterns + 1
			table.insert(lines, { age = state.due / (L.rate * scale), n = state.n, speed = L.speed[1] + (L.speed[2] - L.speed[1]) * scale })
		end
	else
		state.due = 0
	end
	return lines
end

-- A line in the lens's own space: studs right, up and ahead of the lens, and how solid it is.
function Air.line(pattern, line)
	local L = Air.LINES
	local part = line.age / L.life
	return pattern.x * L.ahead, pattern.y * L.ahead, L.ahead - line.speed * line.age,
		L.solid * math.min(1, part / L.fadeIn, (1 - part) / L.fadeOut)
end

return Air
