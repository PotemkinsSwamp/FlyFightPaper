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
	test("the Propeller Booster sits at its measured spot on every body, rests at 45 degrees, and its spare bands are not on the plane", function()
		local Root = game.ReplicatedStorage.FlyFightPaper
		local Aircraft = require(Root.Shared.Aircraft)
		local catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog))
		-- How far the propeller's middle sits behind (+) or ahead of (-) the body's back end, studs at game size: measured
		-- in Blender on the body meshes (docs/decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md).
		local BEHIND = { body_standard = 0.15, body_slim = 0.13, body_slim_mk2 = 0.13, body_heavy_mk2 = 0.22, body_heavy = -1.22, body_standard_mk2 = -0.77 }
		local FITTED = { "stick", "tape", "strap-L", "strap-R", "wire", "propeller", "band-tight" }
		for bodyId, behind in BEHIND do
			local loadout = catalog:starterLoadout()
			loadout.body, loadout.utility = bodyId, "boost_spool"
			local built = Instance.new("Model")
			local root = Instance.new("Part")
			root.Name, root.Anchored, root.CFrame, root.Parent = "Root", true, CFrame.new(5, 80, 9) * CFrame.Angles(0.2, -0.7, 0.1), built
			assert(Aircraft.build(built, loadout, catalog, true))
			local frame, back, count = root.CFrame, -math.huge, 0
			for _, part in built.Appearance:GetChildren() do
				if string.match(part.Name, "^body") then back = math.max(back, frame:PointToObjectSpace(part.Position).Z + part.Size.Z / 2) end
				if string.match(part.Name, "^Booster") then count += 1 end
			end
			local at = {}
			for _, name in FITTED do at[name] = frame:ToObjectSpace(assert(built.Appearance:FindFirstChild("Booster-boost_spool-" .. name), bodyId .. " has no " .. name).CFrame) end
			assert(count == #FITTED, bodyId .. ": " .. count .. " booster parts")
			assert(math.abs(at.propeller.Z - back - behind) < 0.03, bodyId .. ": propeller " .. (at.propeller.Z - back) .. " behind the body's end, not " .. behind)
			local axis, angle = at.stick:ToObjectSpace(at.propeller):ToAxisAngle()
			assert(math.abs(math.abs(axis.Z) - 1) < 1e-3 and math.abs(angle - math.rad(45)) < 1e-3, bodyId .. ": propeller rests at " .. math.deg(angle))
			-- Free-for-all: the strap's left half is red and its right half blue, like the paper; nothing else is tinted.
			for name, colour in { ["strap-L"] = Aircraft.colours(nil, "x-L").paper, ["strap-R"] = Aircraft.colours(nil, "x-R").paper, stick = Color3.new(1, 1, 1) } do
				local part = built.Appearance["Booster-boost_spool-" .. name]
				assert(part.Color == colour and part:FindFirstChildOfClass("SurfaceAppearance").Color == colour, bodyId .. ": " .. name .. " is the wrong colour")
			end
			-- What can be hit or crash: the fitted pieces only.
			local shapes, parts = HitShapes.place(built.Appearance, frame, nil)
			local hit = 0
			for i, shape in shapes do
				if string.match(parts[i].Name, "^Booster") then
					hit += 1
					assert(shape.Size == parts[i].Size and (shape.CFrame.Position - frame:ToObjectSpace(parts[i].CFrame).Position).Magnitude < 1e-3)
				end
				shape:Destroy()
			end
			assert(hit == #FITTED, bodyId .. ": " .. hit .. " booster hit shapes")
			built:Destroy()
		end
	end)
	test("the Balloon Booster is on every body at its planned size, its limp balloon is not on the plane, and shots pass its balloon", function()
		local Root = game.ReplicatedStorage.FlyFightPaper
		local Aircraft = require(Root.Shared.Aircraft)
		local catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog))
		local FITTED = { "balloon", "neck", "clip", "straw", "tape", "strap-L", "strap-R" }
		for _, bodyId in { "body_standard", "body_slim", "body_heavy", "body_standard_mk2", "body_slim_mk2", "body_heavy_mk2" } do
			local loadout = catalog:starterLoadout()
			loadout.body, loadout.utility = bodyId, "boost_band"
			local built = Instance.new("Model")
			local root = Instance.new("Part")
			root.Name, root.Anchored, root.CFrame, root.Parent = "Root", true, CFrame.new(5, 80, 9) * CFrame.Angles(0.2, -0.7, 0.1), built
			assert(Aircraft.build(built, loadout, catalog, true))
			local frame, count, lo, hi = root.CFrame, 0, Vector3.one * math.huge, -Vector3.one * math.huge
			for _, part in built.Appearance:GetChildren() do
				if string.match(part.Name, "^Booster") then
					count += 1
					local at = frame:PointToObjectSpace(part.Position)
					lo, hi = lo:Min(at - part.Size / 2), hi:Max(at + part.Size / 2)
				end
			end
			for _, name in FITTED do assert(built.Appearance:FindFirstChild("Booster-boost_band-" .. name), bodyId .. " has no " .. name) end
			assert(count == #FITTED, bodyId .. ": " .. count .. " booster parts")
			-- On the starter's body: 2.64 studs long and 1.51 wide (the decision note's plan).
			if bodyId == "body_standard" then
				assert(math.abs(hi.Z - lo.Z - 2.64) < 0.03 and math.abs(hi.X - lo.X - 1.51) < 0.03, "the booster's box is " .. tostring(hi - lo))
			end
			-- Free-for-all: the strap's left half is red and its right half blue, like the paper; the balloon keeps its own red.
			for name, colour in { ["strap-L"] = Aircraft.colours(nil, "x-L").paper, ["strap-R"] = Aircraft.colours(nil, "x-R").paper, balloon = Color3.new(1, 1, 1) } do
				local part = built.Appearance["Booster-boost_band-" .. name]
				assert(part.Color == colour and part:FindFirstChildOfClass("SurfaceAppearance").Color == colour, bodyId .. ": " .. name .. " is the wrong colour")
			end
			-- What can be hit or crash: every fitted piece but the balloon, which each screen draws at its own size.
			local shapes, parts = HitShapes.place(built.Appearance, frame, nil)
			local hit = 0
			for i, shape in shapes do
				if string.match(parts[i].Name, "^Booster") then
					hit += 1
					assert(parts[i].Name ~= "Booster-boost_band-balloon", bodyId .. ": the balloon can be hit")
				end
				shape:Destroy()
			end
			assert(hit == #FITTED - 1, bodyId .. ": " .. hit .. " booster hit shapes")
			built:Destroy()
		end
	end)
	HitShapes.forget(plane)
	model:Destroy()
	return result
end
return Spec
