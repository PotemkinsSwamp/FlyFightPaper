-- Other planes over a gap in the connection (client PlaneGlide): they fly on, and are eased to where they are.
local Glide = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.PlaneGlide)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
local DT, SPEED = 1 / 60, Vector3.new(0, 0, -100)
local function yes() return true end

-- A plane flying straight on, with no word from it between `from` and `to` seconds; `late`: how far behind the real one it is after.
-- Gives the biggest and the smallest step it is drawn to make in a frame, how far off it ends, its track, and the frames it stood still.
local function fly(from, to, late)
	local real
	local t, shown, last, most, least, stops = {}, nil, nil, 0, math.huge, 0
	for i = 0, 240 do
		local now = i * DT
		if now <= from or now >= to then real = CFrame.new(SPEED * (now - (now >= to and late or 0))) end
		shown = Glide.step(t, real, SPEED, Vector3.zero, DT, yes) or real
		if last then
			local step = (last - shown.Position).Z
			most, least = math.max(most, step), math.min(least, step)
			if step < 0.3 then stops += 1 end
		end
		last = shown.Position
	end
	return most, least, (last - SPEED * (240 * DT - late)).Magnitude, t, stops
end

function Spec.run()
	local result, test = Suite.new()
	test("with word every frame no plane is touched", function()
		local t = {}
		for i = 0, 60 do assert(Glide.step(t, CFrame.new(SPEED * i * DT), SPEED, Vector3.zero, DT, yes) == nil, "touched at " .. i) end
	end)
	test("half a second without word: it flies on, with no stop and no jump", function()
		local most, least, off, t, stops = fly(1, 1.5, 0)
		assert(most < 100 * DT * 1.6, "a jump of " .. most)
		assert(off < 0.5 and not t.on, "it is Roblox's again at the end, off by " .. off)
		assert(least >= 0, "it flew backwards: " .. least)
		assert(stops <= 4, "it stood still for " .. stops .. " frames")
	end)
	test("a plane whose word stays late is eased back without flying backwards", function()
		local most, least, off, _, stops = fly(1, 1.4, 0.3)
		assert(least >= 0 and stops <= 4 and most < 100 * DT * 1.6 and off < 0.5, least .. " " .. stops .. " " .. most .. " " .. off)
	end)
	test("a jump with no stop before it is eased over, and another flight is not", function()
		for _, case in { { 40, false }, { 400, true } } do
			local t, most, last = {}, 0, nil
			for i = 0, 120 do
				local real = CFrame.new(SPEED * i * DT + Vector3.new(0, 0, i > 30 and -case[1] or 0))
				local at = (Glide.step(t, real, SPEED, Vector3.zero, DT, yes) or real).Position
				most, last = math.max(most, last and (last - at).Z or 0), at
				if i == 120 then assert((at - real.Position).Magnitude < 0.5, "still off at the end") end
			end
			assert((most > 100) == case[2], case[1] .. " studs: a step of " .. most)
		end
	end)
	test("Roblox creeping on with no speed after a gap is not word of the plane", function()
		local t, real, last = {}, nil, nil
		for i = 0, 40 do
			real = CFrame.new(SPEED * DT * (i <= 10 and i or 10 + (i - 10) * 0.05))
			local at = (Glide.step(t, real, i <= 10 and SPEED or Vector3.zero, Vector3.zero, DT, yes) or real).Position
			assert(i < 16 or (last - at).Z > 0.8, "it crept too, frame " .. i)
			last = at
		end
	end)
	test("it waits after a while, and at a wall", function()
		local t, at = {}, nil
		for i = 0, 200 do at = Glide.step(t, CFrame.identity, SPEED, Vector3.zero, DT, yes) end
		assert(at.Position.Magnitude < 130, "flew on " .. at.Position.Magnitude)
		t = {}
		for i = 0, 60 do at = Glide.step(t, CFrame.identity, SPEED, Vector3.zero, DT, function(_, to) return to.Z > -30 end) end
		assert(at.Position.Magnitude < 31, "through the wall: " .. at.Position.Magnitude)
	end)
	return result
end
return Spec
