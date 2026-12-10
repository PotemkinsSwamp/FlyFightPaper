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
	test("boned wings flap up and down, both together, the tips most", function()
		local world, model, root, body = Instance.new("WorldModel"), Instance.new("Model"), Instance.new("Part"), Instance.new("Part")
		model.Parent = world
		root.Name, root.Anchored, root.Parent = "Root", true, model
		body.Size, body.Parent = Vector3.new(13.7, 3.4, 16.8), model -- twice the uploaded mesh's size
		local flap = require(game.ReplicatedStorage.FlyFightPaper.Generated.SkinShapes).shapes.dragon.flap
		local wings = Motion.bones(body, flap)
		assert(#wings == 4 and #body:GetChildren() == 1 and body.body.wing_a1.wing_a2 and body.body.wing_b1.wing_b2)
		assert(math.abs(body.body.wing_a1.wing_a2.Position.Y - 2 * 1.52074) < 1e-3, "bones scale with the part")
		Motion.wear(model, root, {}, wings)
		-- a tip's height in the mesh's own frame: the outer bone's frame, a wing's length further out
		local function tip(side)
			local b1, b2 = body.body["wing_" .. side .. "1"], body.body["wing_" .. side .. "1"]["wing_" .. side .. "2"]
			return (body.body.CFrame * b1.CFrame * b1.Transform * b2.CFrame * b2.Transform * CFrame.new(0, 3, 0)).Position
		end
		local rest, now, lo, hi, across = tip("a"), os.clock(), math.huge, -math.huge, 0
		for i = 1, 120 do
			now += 1 / 60
			Motion.step(now, root.Position, 1000)
			local a, b = tip("a"), tip("b")
			assert(math.abs(a.Y - b.Y) < 1e-3 and math.abs(a.X + b.X) < 1e-3, "left and right move as one, mirrored")
			lo, hi, across = math.min(lo, a.Y - rest.Y), math.max(hi, a.Y - rest.Y), math.max(across, math.abs(a.Z - rest.Z))
		end
		assert(hi > 0.3 and lo < -0.3, "the tips go above and below their resting height")
		assert(across < 1e-3, "and never fore or aft")
	end)
	test("a gun's screen is off at rest, snaps on when it fires and off half a second after its last shot", function()
		local world, model, root, look = Instance.new("WorldModel"), Instance.new("Model"), Instance.new("Part"), Instance.new("SurfaceAppearance")
		model.Parent = world
		root.Name, root.Anchored, root.Parent = "Root", true, model
		look.Color, look.EmissiveStrength = Color3.new(1, 1, 1), 1.5
		local dim = Color3.new(0.5, 0.1, 0.4)
		local screens = { [2] = { look = look, dim = dim } }
		Motion.wear(model, root, {}, {}, false, {}, screens)
		assert(look.Color == dim and look.EmissiveStrength == 0, "off at rest")
		local now = os.clock()
		Motion.fired(model, 3) -- another gun's shot does not light it
		Motion.step(now + 0.02, root.Position, 1000)
		assert(look.EmissiveStrength == 0)
		Motion.fired(model, 2)
		Motion.step(now + 0.04, root.Position, 1000)
		assert(look.Color == Color3.new(1, 1, 1) and look.EmissiveStrength == 1.5, "lit at once, at its own colour and glow")
		screens[2].last -= 0.6 -- as if its last shot left 0.6 s ago
		Motion.step(now + 0.06, root.Position, 1000)
		assert(look.Color == dim and look.EmissiveStrength == 0, "off again")
		Motion.clear(model)
	end)
	test("a gun's tip orb is unseen at rest, there while it fires and gone within a second of its last shot", function()
		local world, model, root, look, orb = Instance.new("WorldModel"), Instance.new("Model"), Instance.new("Part"), Instance.new("SurfaceAppearance"), Instance.new("Part")
		model.Parent = world
		root.Name, root.Anchored, root.Parent = "Root", true, model
		orb.Transparency = 1
		local screens = { [1] = { look = look, dim = Color3.new(1, 1, 1), rest = 1.2, orb = orb } }
		Motion.wear(model, root, {}, {}, false, {}, screens)
		local now = os.clock()
		Motion.step(now + 0.02, root.Position, 1000)
		assert(orb.Transparency == 1, "unseen at rest")
		Motion.fired(model, 1)
		Motion.step(now + 0.04, root.Position, 1000)
		assert(orb.Transparency == 0, "there at once")
		screens[1].last -= 0.45 -- as if its last shot left 0.45 s ago
		Motion.step(now + 0.06, root.Position, 1000)
		assert(orb.Transparency > 0.3 and orb.Transparency < 0.8, "fading")
		screens[1].last -= 0.5
		Motion.step(now + 0.08, root.Position, 1000)
		assert(orb.Transparency == 1, "gone")
		Motion.clear(model)
	end)
	return result
end
return Spec
