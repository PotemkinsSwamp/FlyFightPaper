local Root = game.ReplicatedStorage.FlyFightPaper
local Moves = require(Root.Shared.LaunchThrowMoves)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}

-- A boxy R15 kid about as big as the plain body at the desks (140 studs standing), sitting: thighs forward, shins down.
-- `arm` scales the arms (1 = 44 studs from shoulder to wrist).
local function rig(arm)
	local function at(x, y, z) return CFrame.new(x, y, z) end
	local joints = {
		LowerTorso = { parent = "HumanoidRootPart", c0 = at(0, -10, 0), c1 = at(0, 0, 0) },
		UpperTorso = { parent = "LowerTorso", c0 = at(0, 5, 0), c1 = at(0, -15, 0) },
		Head = { parent = "UpperTorso", c0 = at(0, 20, 0), c1 = at(0, -16, 0) },
	}
	for side, x in { Right = 1, Left = -1 } do
		joints[side .. "UpperArm"] = { parent = "UpperTorso", c0 = at(27 * x, 12, 0), c1 = at(0, 10 * arm, 0) }
		joints[side .. "LowerArm"] = { parent = side .. "UpperArm", c0 = at(0, -12 * arm, 0), c1 = at(0, 10 * arm, 0) }
		joints[side .. "Hand"] = { parent = side .. "LowerArm", c0 = at(0, -12 * arm, 0), c1 = at(0, 4, 0) }
		joints[side .. "UpperLeg"] = { parent = "LowerTorso", c0 = at(10 * x, -5, 0), c1 = at(0, 12, 0) }
		joints[side .. "LowerLeg"] = { parent = side .. "UpperLeg", c0 = at(0, -12, 0), c1 = at(0, 12, 0) }
	end
	local seated = {}
	for _, side in { "Right", "Left" } do
		seated[side .. "UpperLeg"], seated[side .. "LowerLeg"] = CFrame.Angles(math.rad(90), 0, 0), CFrame.Angles(math.rad(-90), 0, 0)
	end
	return { joints = joints, seated = seated, sizes = { Head = Vector3.one * 33, RightHand = Vector3.new(12, 9, 12), RightUpperArm = Vector3.new(12, 22, 12),
		UpperTorso = Vector3.new(55, 40, 25), LowerTorso = Vector3.new(50, 12, 25) } }
end
-- The desk as the game measures it from the kid's root (Arena.DeskNorth3): the plane 96 studs ahead of the seat point
-- and 20 above it, the hangar's opening 61 ahead, the desk's back edge 55 ahead, the chair's back 29 behind.
local function stage()
	return { rest = CFrame.new(0, 3.8, -96), plane = Vector3.new(15, 4, 17), hips = Vector3.new(0, -16, 0), backrest = 29, opening = -61,
		leftRest = Vector3.new(-28, 6, -55), behind = 62, view = { back = 24, up = 6, ahead = 60, fov = 72 } }
end

function Spec.run()
	local result, test = Suite.new()
	test("LT1 the hand lands on the plane at the grab and holds it until the release", function()
		local moves = Moves.new(rig(1), stage())
		local numbers = moves.check()
		assert(numbers.reach <= 1.5, "the plain-sized body reaches without a big lean: x" .. numbers.reach)
		assert(numbers.grabGap < 0.5, "hand to grip at the grab: " .. numbers.grabGap)
		local _, before = moves.pose(Moves.GRAB - 0.01)
		local turn, after = moves.pose(Moves.GRAB + 0.01)
		assert((before.Position - after.Position).Magnitude < 1.5, "the plane doesn't jump as the hand closes on it")
		for _, t in { 0.7, 1.0, 1.3, 1.6, 1.74 } do
			local turn_, plane = moves.pose(t)
			assert((plane.Position - (moves.build(turn_).RightHand * moves.grip).Position).Magnitude < 1e-3, "the plane rides in the hand at " .. t)
		end
		assert(select(2, moves.pose(Moves.RELEASE + 0.01)) == nil, "after the release the hand is empty")
		assert(turn.RightHand ~= nil)
	end)
	test("LT2 a body with short arms leans in further", function()
		assert(Moves.new(rig(0.7), stage()).reach > Moves.new(rig(1), stage()).reach)
	end)
	test("LT3 the lens keeps clear of the head until the throw, and the hand out of the chair's back", function()
		local moves = Moves.new(rig(1), stage())
		for n = 8, 60 do
			local t = n / 40
			local at, _, lens = moves.frame(t)
			assert((lens.Position - at.Head.Position).Magnitude >= moves.clear * 0.99, "lens too near the head at " .. t)
			assert(at.RightHand.Position.Z <= stage().backrest, "hand in the chair's back at " .. t)
		end
		local big = stage()
		big.headReach = 40
		assert(Moves.new(rig(1), big).clear > moves.clear, "a bigger head gets more room")
	end)
	test("LT4 the thrown plane leaves the hand where it was, clears the roof and ends on the real plane", function()
		local released, forward = CFrame.new(10, 40, 0), -Vector3.zAxis
		local function real(u) return CFrame.new(0, 2, -60 - 100 * u) end
		local first, off = Moves.thrown(0, 1.5, released, real(0), forward, 50)
		assert((first.Position - released.Position).Magnitude < 1e-3 and off.Magnitude > 60)
		assert(Moves.thrown(0.2, 1.5, released, real(0.2), forward, 50).Position.Y >= 49.9, "over the hangar it is above the roof")
		local last = math.huge
		for n = 0, 30 do
			local u = n / 20
			local at, gap = Moves.thrown(u, 1.5, released, real(u), forward, 50)
			assert(at.Position.Z < last, "it never flies backwards")
			last = at.Position.Z
			assert(at.Position.Y >= 2 - 1e-3, "it never drops under the real plane's path")
			if u >= 1.5 then assert(gap.Magnitude < 1e-3, "it is on the real plane by the end") end
		end
		local _, hurried = Moves.thrown(0.6, 3, released, real(0.6), forward, 50, 1)
		assert(hurried.Magnitude < 1e-3, "hurried, it closes the gap at once")
	end)
	test("LT5 the doors are shut on the click and open before the hand comes in", function()
		assert(Moves.doors(0) == 0 and math.abs(Moves.doors(0.38) - 1) < 1e-6 and Moves.streaks(1.0) == 0 and Moves.streaks(Moves.RELEASE + Moves.HOLD + 0.2) == 1)
	end)
	test("LT6 the slowed clock runs from the click to the release without a jump, and back", function()
		assert(Moves.clock(0) == 0 and math.abs(Moves.clock(Moves.RELEASE_AT) - Moves.RELEASE) < 1e-9)
		assert(Moves.RELEASE_AT > Moves.RELEASE * 1.4, "the throw plays slower than it was keyed")
		local last = -1
		for n = 0, 80 do
			local now = n / 20
			local t = Moves.clock(now)
			assert(t > last and math.abs(Moves.seconds(t) - now) < 1e-6, "clock at " .. now)
			last = t
		end
		assert(math.abs(Moves.clock(Moves.RELEASE_AT + 0.5) - (Moves.RELEASE + 0.5)) < 1e-9, "after the release the clocks run together")
	end)
	test("LT7 only the arm goes into the hangar: the head stays at its opening", function()
		assert(Moves.new(rig(1), stage()).check().headIn < 4)
	end)
	return result
end

return Spec
