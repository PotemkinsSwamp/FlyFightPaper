local Motion = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.FittedMotion)
local Shapes = require(game.ReplicatedStorage.FlyFightPaper.Generated.SkinShapes).shapes
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local result, test = Suite.new()
	-- Alan 2026-12-19: the ray guns "are kind of moving around inside of it": the hull hovered, what was fixed to it did not.
	test("what is fixed to the UFO's hull goes with it, in a picture and while it brakes in flight", function()
		for _, preview in { true, false } do
			local world, model, root = Instance.new("WorldModel"), Instance.new("Model"), Instance.new("Part")
			model.Parent = world
			root.Name, root.Anchored, root.Parent = "Root", true, model
			model:SetAttribute("State", "FLYING")
			model:SetAttribute("Braking", true)
			local function put(name, cf)
				local part = Instance.new("Part")
				part.Name, part.Anchored, part.CFrame, part.Parent = name, true, cf, model
				if preview then return part end
				local weld = Instance.new("Weld")
				weld.Part0, weld.Part1, weld.C0, weld.Parent = root, part, cf, part
				return part, weld
			end
			local parts, placed = {}, {}
			for name, piece in Shapes.ufo.pieces do
				local low, high = Vector3.new(table.unpack(piece.min)), Vector3.new(table.unpack(piece.max))
				placed[name] = { CFrame.new((low + high) / 2), high - low }
				parts[name] = put(name, placed[name][1])
				parts[name].Size = placed[name][2]
			end
			Motion.wear(model, Shapes.ufo, parts, placed, nil, preview)
			local at = CFrame.new(-1.4, -0.05, -0.8) * CFrame.Angles(0, 0.1, 0)
			local gun, weld = put("Skin-gun1", at)
			Motion.carry(model, gun, at, weld)
			local function now(part) return if preview then part.CFrame else part:FindFirstChildOfClass("Weld").C0 end
			local rest, low, high, clock = now(parts.body):ToObjectSpace(now(gun)), math.huge, -math.huge, 100
			for _ = 1, 240 do
				clock += 1 / 60
				Motion.step(clock, Vector3.zero, 1000)
				local slid = now(parts.body):ToObjectSpace(now(gun))
				assert((slid.Position - rest.Position).Magnitude < 1e-3 and slid.LookVector:Dot(rest.LookVector) > 0.9999, "the gun stays where it is on the hull")
				low, high = math.min(low, now(parts.body).Y), math.max(high, now(parts.body).Y)
			end
			assert(high - low > (if preview then 0.1 else 0.3), "and the hull did move: " .. high - low)
			local lift = now(parts.body).Y - placed.body[1].Y
			assert(math.abs(Motion.lifted(model, root).Y - lift) < 0.1, "the drawn shot goes up with it")
			Motion.clear(model)
			assert(Motion.lifted(model, root) == Vector3.zero)
		end
	end)
	return result
end
return Spec
