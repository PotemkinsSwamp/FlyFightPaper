-- Plane hits (HitShapes.cast): a shot whose box already overlaps the plane where a server step starts still hits
-- (a cast alone never reports a part it starts touching), and the normal sweep still hits and misses as before.
local HitShapes = require(game.ServerScriptService.FlyFightPaper.HitShapes)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
local SHOT = Vector3.new(0.5, 0.5, 2)

function Spec.run()
	local result, test = Suite.new()
	-- A plane stand-in: one 10 x 2 x 10 piece round its middle (no mesh, so its own box is the hit shape).
	local model = Instance.new("Model")
	local body = Instance.new("Part");body.Name = "Root";body.Size = Vector3.one;body.Parent = model
	local appearance = Instance.new("Folder");appearance.Name = "Appearance";appearance.Parent = model
	local wing = Instance.new("MeshPart");wing.Size = Vector3.new(10, 2, 10);wing.Parent = appearance
	local plane = { id = "hitshapes-spec", model = model, body = body }
	local pose = CFrame.new(40, 300, -20) * CFrame.Angles(0, 0.6, 0)
	local function cast(from, delta) return HitShapes.cast(plane, pose, pose * from, pose:VectorToWorldSpace(delta), SHOT, CFrame.identity) end
	test("a shot starting inside the plane hits at once", function()
		assert(cast(Vector3.new(0, 0, 3), Vector3.new(0, 0, 20)) == 0)
	end)
	test("a shot from outside hits where it reaches the plane", function()
		local t = cast(Vector3.new(0, 0, -30), Vector3.new(0, 0, 60))
		assert(t and math.abs(t * 60 - 24) < 0.1, tostring(t)) -- 30 out, minus 5 to the edge, minus 1 (half the shot)
	end)
	test("a shot passing above misses", function()
		assert(cast(Vector3.new(0, 4, -30), Vector3.new(0, 0, 60)) == nil)
	end)
	HitShapes.forget(plane)
	model:Destroy()
	-- Plane against plane (HitShapes.touch): a paper wing 13.6 x 0.2 x 6.1 and a body 2 x 2 x 12 under it.
	local function paperPlane(id, withBody)
		local m = Instance.new("Model")
		local root = Instance.new("Part");root.Name = "Root";root.Size = Vector3.one;root.Parent = m
		local look = Instance.new("Folder");look.Name = "Appearance";look.Parent = m
		local w = Instance.new("MeshPart");w.Name = "wings";w.Size = Vector3.new(13.6, 0.2, 6.1);w.Parent = look
		if withBody then local b = Instance.new("MeshPart");b.Name = "body";b.Size = Vector3.new(2, 2, 12);b.CFrame = CFrame.new(0, -1.2, 0);b.Parent = look end
		return { id = id, model = m, body = root }
	end
	local a, b = paperPlane("touch-a"), paperPlane("touch-b")
	local c, d = paperPlane("touch-c", true), paperPlane("touch-d", true)
	local home = CFrame.new(0, 5000, 0)
	test("two paper wings that crossed between server steps touch; the same pass 3 studs higher does not", function()
		-- Head-on at 250 studs/s, b climbing 40 past a, 6 studs apart sideways: a step (1/60 s) after the wings met
		-- they no longer overlap, so only the sweep finds it.
		local sweep = Vector3.new(0, 40, -250) / 60
		local passed = home * CFrame.new(6, 40 / 60, -250 / 60)
		assert(HitShapes.touch(a, home, b, home * CFrame.new(6, 40 / 60, -250 / 60), Vector3.zero) == nil, "this instant alone misses it")
		local mine, theirs = HitShapes.touch(a, home, b, passed, sweep)
		assert(mine == "wings" and theirs == "wings", "the swept wings met: " .. tostring(mine) .. "," .. tostring(theirs))
		assert(not HitShapes.core(mine) and not HitShapes.core(theirs), "wing on wing is a graze")
		assert(HitShapes.touch(a, home, b, passed + Vector3.new(0, 3, 0), sweep) == nil, "a pass that stayed clear")
	end)
	test("a body in another plane is a solid hit; planes 15 studs apart don't touch", function()
		local mine, theirs = HitShapes.touch(c, home, d, home * CFrame.new(0, 1.2, 4), Vector3.zero)
		assert(mine and (HitShapes.core(mine) or HitShapes.core(theirs)), "solid: " .. tostring(mine) .. "," .. tostring(theirs))
		assert(HitShapes.touch(c, home, d, home * CFrame.new(15, 0, 0) * CFrame.Angles(0, math.pi, 0), Vector3.zero) == nil, "apart")
	end)
	for _, x in ipairs({ a, b, c, d }) do HitShapes.forget(x);x.model:Destroy() end
	return result
end
return Spec
