local Motion = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.MythicalMotion)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local result, test = Suite.new()
	test("a hovering gun bobs, is thrown by a hard turn, and never leaves its box (clear of the wing and its neighbour)", function()
		local world, model, root, gun = Instance.new("WorldModel"), Instance.new("Model"), Instance.new("Part"), Instance.new("Part")
		model.Parent = world
		root.Name, root.Anchored, root.Parent = "Root", true, model
		gun.Parent = model
		local weld, rest, length = Instance.new("Weld"), CFrame.new(3, 0.2, 1.2) * CFrame.Angles(0, 0.3, 0), 3
		weld.Part0, weld.Part1, weld.C0, weld.Parent = root, gun, rest, gun
		Motion.wear(model, root, { [2] = { weld = weld, length = length } })
		local now, lo, hi = os.clock(), Vector3.one * 9, -Vector3.one * 9
		local rng = Random.new(7)
		for i = 1, 600 do
			now += 1 / 60
			-- flying straight for two seconds (the bob alone), then thrown about far harder than any plane turns
			if i > 120 and i % 20 == 0 then root.AssemblyLinearVelocity = rng:NextUnitVector() * 400 end
			Motion.step(now, root.Position, 1000)
			local off = weld.C0.Position - rest.Position
			lo, hi = lo:Min(off), hi:Max(off)
			if i == 120 then assert(hi.Y - lo.Y > 0.05 * length, "it bobs while the plane flies straight") end
		end
		local eps = 1e-4
		assert(lo.X >= -0.12 * length - eps and hi.X <= 0.12 * length + eps, "sideways: clear of its neighbour")
		assert(hi.Y <= 0.05 * length + eps, "up: clear of the wing")
		assert(lo.Y >= -0.33 * length - eps and lo.Z >= -0.33 * length - eps and hi.Z <= 0.33 * length + eps, "a third of its length at most")
		assert(hi.Z - lo.Z > 0.2 * length, "a hard turn throws it off its spot")
		assert(weld.C0.Rotation == rest.Rotation, "it keeps facing ahead")
		assert(Motion.offset(model, 2).Magnitude > 0 and Motion.offset(model, 3) == Vector3.zero, "the shot leaves from where it is")
		Motion.clear(model)
		assert(Motion.offset(model, 2) == Vector3.zero)
	end)
	return result
end
return Spec
