local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Body = require(Root.Shared.BlimpBody)
local N = require(Root.Shared.BlimpRules).NUMBERS
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local output, test = Suite.new()
	local HERE = CFrame.new(300, 450, -100) * CFrame.Angles(0, 1.1, 0)
	-- What a shot from there to there (in the blimp's own space) hits.
	local function shoot(from, to, off)
		local a, b = HERE * from, HERE * to
		local t, part = Body.cast(HERE, a, b - a, 0.3, off or {})
		return part, t
	end
	test("blimp: comes in through the west window, misses the bell tower, and joins its way without a jump", function()
		local before, through
		for i = 0, N.armorAt * 10 + 50 do
			local place = Body.pose(i / 10, 0)
			local at = place.Position
			for along = -200, 200, 50 do
				local p = place * Vector3.new(0, 0, along)
				if math.abs(p.X + 1398) < 8 then
					through = true
					assert(math.abs(p.Z + 250) < 60 and at.Y > 300 and at.Y < 390, "not in the window: " .. tostring(p))
				end
				if p.X > -1380 then assert(p.X < 1300 and math.abs(p.Z) < 1000, "in a wall: " .. tostring(p)) end
			end
			if math.abs(at.X) < 100 then assert(math.abs(at.Z) > 195, "in the bell tower") end
			if before then
				assert((at - before.Position).Magnitude < 16, "too fast at " .. i / 10)
				assert(before.LookVector:Dot(place.LookVector) > 0.999, "it jerks round at " .. i / 10)
			end
			before = place
		end
		assert(through, "it never came through the window")
	end)
	test("blimp: the lurch begins and ends softly", function()
		for _, at in { N.balloonAt, N.burstAt } do
			local a, b = Body.pose(at - 0.05, 0.4), Body.pose(at + 0.05, 0.4)
			assert((a.Position - b.Position).Magnitude < 3 and a.UpVector:Dot(b.UpVector) > 0.999)
		end
		assert(Body.pose(290, 0).UpVector.Y > 0.98)
	end)
	test("blimp: each plate, gun and propeller is hit from its own side", function()
		for i = 1, N.plates do
			local at = Body.PLACES["plate" .. i].Position
			assert(shoot(at * Vector3.new(4, 4, 1), at * Vector3.new(0.5, 0.5, 1)) == "plate" .. i, "plate" .. i)
		end
		for i = 1, N.guns do
			local at = Body.PLACES["gun" .. i].Position + Vector3.new(0, 12, 0)
			assert(shoot(at * Vector3.new(3, 1, 1), at) == "gun" .. i, "gun" .. i)
		end
		for i = 1, 2 do
			local at = Body.PLACES["prop" .. i].Position
			assert(shoot(at + Vector3.new(0, 0, 200), at) == "prop" .. i, "prop" .. i)
		end
	end)
	test("blimp: through a hole the balloon, past a gun that is gone the hull, past it nothing", function()
		assert(shoot(Vector3.new(-200, 200, -81), Vector3.new(0, 0, -81), { plate1 = true }) == "balloon")
		local part = shoot(Vector3.new(-250, -4, -108), Vector3.new(0, -4, -108), { gun1 = true })
		assert(part == "plate3", tostring(part))
		local fin, when = shoot(Vector3.new(-100, 85, 160), Vector3.new(100, 85, 160))
		assert(fin == false and when > 0.4 and when < 0.5, "the fins are in the way, and no part of the fight")
		local _, miss = shoot(Vector3.new(-200, 120, 0), Vector3.new(200, 120, 0))
		assert(miss == nil)
	end)
	test("blimp: a plane in the hull is shown the way out, one beside it isn't touched", function()
		local normal = Body.touch(HERE, { HERE * Vector3.new(-300, 0, 0), HERE * Vector3.new(-64, 0, 0) }, {})
		assert(normal and HERE:VectorToObjectSpace(normal).X < -0.9)
		assert(Body.touch(HERE, { HERE * Vector3.new(-72, 40, 50) }, {}) == nil)
		assert(Body.touch(HERE, { HERE * Vector3.new(-95, 0, -108) }, {}) and not Body.touch(HERE, { HERE * Vector3.new(-95, 0, -108) }, { gun1 = true }))
	end)
	test("blimp: a bot sees it ahead, and is free to fly out when it is too near", function()
		local from = HERE * Vector3.new(-267, 1, -13)
		local far = Body.ahead(HERE, from, HERE:VectorToWorldSpace(Vector3.new(300, 0, 0)), 50)
		assert(far and math.abs(far - 150) < 1, tostring(far))
		local near = HERE * Vector3.new(-100, 1, -13)
		assert(Body.ahead(HERE, near, HERE:VectorToWorldSpace(Vector3.new(-50, 0, 0)), 50) == nil)
		assert(Body.ahead(HERE, near, HERE:VectorToWorldSpace(Vector3.new(50, 0, 0)), 50) == 0)
	end)
	test("blimp: the propellers blow backwards until they are off, the leaks outwards", function()
		local behind = HERE * Vector3.new(0, 52, 260)
		local push = Body.wind(HERE, behind, 150, "MOTOR", {})
		assert(push and HERE:VectorToObjectSpace(push).Z > 20 and push.Magnitude < 60)
		assert(Body.wind(HERE, behind, 150, "MOTOR", { prop1 = true }) == nil and Body.wind(HERE, behind, 60, "ARMOR", {}) == nil)
		local blown = 0
		for i = 0, 40 do
			local jet = Body.wind(HERE, HERE * (Body.PLACES.plate1.Position + Body.jetWay(1) * 40), 250 + i / 4, "BALLOON", {})
			if jet then blown += 1;assert(HERE:VectorToObjectSpace(jet).X < 0) end
		end
		assert(blown > 8 and blown < 32, "it comes and goes: " .. blown)
	end)
	test("blimp: it sinks slowly, never in one drop", function()
		local lost = 0
		for _ = 1, 10 do lost = Body.follow(lost, 1, 0.1) end
		assert(math.abs(lost - Body.SINK) < 1e-6 and Body.follow(0.5, 0.5, 1) == 0.5)
	end)
	return output
end
return Spec
