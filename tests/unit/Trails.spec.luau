local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Config = require(Root.Generated.Trails)
local PlaneTrails = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.PlaneTrails)
local HangarPreview = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.HangarTrailPreview)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local result, test = Suite.new()
	test("a stationary hangar plane emits moving rainbow smoke from its own tail and the preview cleans up", function()
		local world, model, body = Instance.new("WorldModel"), Instance.new("Model"), Instance.new("Part")
		model.Parent = world
		body.Size, body.CFrame, body.Anchored, body.Parent = Vector3.new(12, 2, 16), CFrame.new(4, 2, -7), true, model
		local camera = Instance.new("Camera")
		camera.CFrame = CFrame.lookAt(Vector3.new(4, 40, 0), Vector3.new(4, 0, 0), Vector3.zAxis)
		local preview = HangarPreview.new(world, model, "rainbow_marker")
		assert((preview.tail - Vector3.new(4, 2, 1)).Magnitude < 0.001 and preview.length > 10)
		preview:step(1 / 30, camera)
		local nearest = math.huge
		for _, part in preview.folder:GetChildren() do
			if part.Name == "ExhaustSmoke" then nearest = math.min(nearest, (part.Position - preview.tail).Magnitude) end
		end
		assert(nearest < 0.3, "the smoke pictures must overlap the nozzle from the first frame")
		local puff = assert(preview.folder:FindFirstChild("Trail-soft"))
		local start = puff.Position
		local decal = assert(puff:FindFirstChildWhichIsA("Decal"))
		local tint = decal.Color3
		preview:step(1 / 30, camera)
		assert(puff.Position.Z > start.Z and decal.Color3 ~= tint, "the stream should move back and change colour")
		assert(body.CFrame == CFrame.new(4, 2, -7), "the plane must stay in place")
		preview:destroy()
		assert(not world:FindFirstChild("TrailPreview"))
		world:Destroy()
		camera:Destroy()
	end)
	test("Pollen Bloom carries both flowers and grains in a turning wind without smoke puffs", function()
		local trail = Config.trails.pollen_bloom
		assert(trail.effect == "pollen")
		local seen = {}
		for _, piece in trail.pieces do
			assert(piece.wind and piece.model ~= "soft")
			seen[piece.model] = true
		end
		assert(seen.square and seen.spark and seen.ball and seen.daisy and seen.blossom)
		local a = PlaneTrails.wind(CFrame.identity, 0)
		local b = PlaneTrails.wind(CFrame.identity, 0.35)
		assert(a.Magnitude > 0 and a:Dot(b) < 0 and math.abs(a.Magnitude - b.Magnitude) < 1e-4)
		local bank = CFrame.Angles(0.3, 1, 0.4)
		assert((PlaneTrails.wind(bank, 0.35) - bank:VectorToWorldSpace(b)).Magnitude < 1e-4)
	end)
	test("flowers drift more slowly along the bent wake and stay put when it ends", function()
		local anchor = Instance.new("Folder", workspace)
		local part = Instance.new("Part", anchor)
		local wake = {anchor = anchor, history = {
			{time = 0, frame = CFrame.new(0, 0, 0), growth = 1},
			{time = 0.25, frame = CFrame.new(25, 0, 0), growth = 1},
			{time = 0.5, frame = CFrame.new(25, 0, -25), growth = 1},
		}}
		for _, spec in Config.trails.pollen_bloom.pieces do
			if spec.model ~= "daisy" and spec.model ~= "blossom" then continue end
			assert(spec.travel > 0 and spec.travel < 1)
			local q = PlaneTrails.newPiece(spec, part, {unit = Vector3.one}, Vector3.zero, CFrame.identity, 0, 1)
			q.wake, q.offset, q.vel = wake, Vector3.zero, Vector3.zero
			assert(q.life > 2 and q.life * spec.travel <= spec.life[2] + 1e-6)
			local lag = 0.5 * spec.travel
			local t = 0.5 - lag
			local path = Vector3.new(math.min(25, t * 100), 0, -math.max(0, t * 100 - 25))
			PlaneTrails.piecePose(q, 0.5, 0.5, 0.5, nil)
			assert((q.at - path - PlaneTrails.wind(CFrame.identity, t) * lag).Magnitude < 0.001)
			local last = q.at
			anchor.Parent = nil
			PlaneTrails.piecePose(q, 0.6, 0.6, 0.6, nil)
			assert(q.at == last)
			anchor.Parent = workspace
		end
		anchor:Destroy()
	end)
	test("Coin Spray uses continuous water, foam and slow coins with a turning glint", function()
		local trail = Config.trails.coin_spray
		assert(trail.effect == "sea")
		local pieces = {}
		for _, spec in trail.pieces do
			assert(spec.model ~= "soft", "no smoke puffs in the wake")
			pieces[spec.model] = spec
		end
		assert(pieces.ball and pieces.droplet and pieces.coin)
		local coin = pieces.coin
		assert(coin.rate == 5.6 and math.abs(coin.size[2] - 1.9 * 0.67) < 1e-5)
		local part = Instance.new("Part")
		local q = PlaneTrails.newPiece(coin, part, {unit = Vector3.one}, Vector3.zero, CFrame.identity, 0, 1)
		assert(q.life > 3 and q.life * coin.travel <= 0.581)
		q.start, q.spin, q.seed, q.vel = math.pi / 2, math.pi / 2, 0, Vector3.zero
		local eye = Vector3.new(0, 0, 30)
		PlaneTrails.piecePose(q, 0, 0, 0.2, eye)
		assert(q.glint.Enabled and part.Transparency == 0)
		PlaneTrails.piecePose(q, 1, 1, 0.4, eye)
		assert(not q.glint.Enabled)
		PlaneTrails.piecePose(q, 2, 2, 0.6, Vector3.zAxis)
		assert(part.Transparency == 1 and not q.glint.Enabled)
		part:Destroy()
	end)
	test("Cherry Petals uses the uploaded petal and a continuous haze", function()
		local trail = Config.trails.cherry_petals
		assert(trail.effect == "blossom" and #trail.pieces == 1)
		local spec = trail.pieces[1]
		assert(spec.model == "petal" and Config.meshes.petal > 0 and spec.flutter)
		local part = Instance.new("Part")
		local q = PlaneTrails.newPiece(spec, part, {unit = Vector3.one}, Vector3.zero, CFrame.identity, 0, 1)
		assert(q.life > 2)
		local a = PlaneTrails.piecePose(q, 0, 0, 0, Vector3.zAxis * 30)
		local b = PlaneTrails.piecePose(q, 0.35, 0.35, 0.2, Vector3.zAxis * 30)
		assert(a.Rotation ~= b.Rotation and part.Transparency == 0)
		PlaneTrails.piecePose(q, 0.4, 0.4, 0.3, Vector3.zero)
		assert(part.Transparency == 1)
		part:Destroy()
	end)
	test("Tie-Dye has depth and keeps its shape when the camera moves", function()
		local trail = Config.trails.dye_swirl
		assert(trail.effect == "dye" and #trail.colors == 4)
		local world = Instance.new("WorldModel")
		local model = Instance.new("Model",world)
		local body = Instance.new("Part",model)
		body.Name, body.Size = "Root", Vector3.new(12,2,16)
		local camera = Instance.new("Camera")
		camera.CFrame = CFrame.new(0,8,32)
		local preview = HangarPreview.new(world,model,"dye_swirl")
		local effect = preview.effect
		for _ = 1,60 do
			preview:step(1/30,camera)
			if effect.volume or effect.simple then break end
			task.wait()
		end
		preview:step(1/15,camera)
		if effect.volume then
			local effects = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.LegendaryTrailEffects)
			local ring = effect.rings[3][10]
			assert(ring[0].id == ring[#ring].id and #effect.rings == 3)
			local function point(i) return effect.mesh:GetPosition(ring[i].id) end
			local across,up = point(0)-point(10),point(5)-point(15)
			assert(across:Cross(up).Magnitude > 0.1)
			local before = point(3)
			effects.step(effect,effect.now,effect.frame,1,Vector3.new(40,0,0))
			assert((point(3)-before).Magnitude < 0.0001)
			local image = effect.dyeImage
			local pixels = image:ReadPixelsBuffer(Vector2.zero,image.Size)
			local hues,white,clear = {},0,0
			for offset = 0,buffer.len(pixels)-4,28 do
				local alpha = buffer.readu8(pixels,offset+3)
				local c = Color3.fromRGB(buffer.readu8(pixels,offset),buffer.readu8(pixels,offset+1),buffer.readu8(pixels,offset+2))
				local h,s,v = c:ToHSV()
				if alpha < 20 then clear += 1
				elseif alpha > 160 and s < 0.25 and v > 0.9 then white += 1
				elseif alpha > 160 and s > 0.6 then hues[math.floor(h*12)] = true end
			end
			local count = 0
			for _ in hues do count += 1 end
			assert(count >= 4 and white > 10 and clear > 100)
		else
			assert(effect.simple[1].Shape == Enum.PartType.Ball)
		end
		preview:destroy()
		assert(not effect.anchor.Parent)
		camera:Destroy()
		world:Destroy()
	end)
	test("Volcano keeps the hot rocks close to the smoke and clears their tails", function()
		local trail = Config.trails.volcano
		assert(trail.effect == "lava" and #trail.pieces == 2)
		local spray, embers = trail.pieces[1], trail.pieces[2]
		assert(spray.model == "chip" and spray.life[2] < embers.life[1])
		local world = Instance.new("WorldModel")
		local model = Instance.new("Model",world)
		local body = Instance.new("Part",model)
		body.Name, body.Size = "Root", Vector3.new(12,2,16)
		local camera = Instance.new("Camera")
		local preview = HangarPreview.new(world,model,"volcano")
		local visible = 0
		for _ = 1, 45 do
			preview:step(1/30,camera)
			for _, rock in preview.effect.rocks do
				if rock.crust.Transparency < 0.8 then
					local pos = preview.frame:PointToObjectSpace(rock.crust.Position)
					assert(Vector2.new(pos.X,pos.Y).Magnitude < 6*preview.effect.lavaScale)
					assert(rock.flame.line.Transparency < 1)
					visible += 1
				end
			end
		end
		assert(visible > 0)
		local rock = preview.effect.rocks[1]
		preview:destroy()
		assert(not rock.crust.Parent and not rock.flame.line.Parent)
		camera:Destroy()
		world:Destroy()
	end)
	test("Treasure Path uses moving ink on a continuous route and cleans up the preview", function()
		assert(Config.trails.map_path.effect == "map" and Config.meshes.x_mark)
		local world = Instance.new("WorldModel")
		local model = Instance.new("Model", world)
		local body = Instance.new("Part", model)
		body.Name, body.Size = "Root", Vector3.new(12,2,16)
		local camera = Instance.new("Camera")
		local preview = HangarPreview.new(world, model, "map_path")
		-- Stand in for the uploaded X while its mesh loads independently.
		local effect = preview.effect
		local original = effect.shapes
		effect.shapes = {x_mark = {part = body, unit = Vector3.new(1,0.05,1)}}
		for _ = 1, 60 do
			preview:step(1/30, camera)
			if effect.ink.cross[1] then break end
			task.wait()
		end
		local mark = assert(effect.ink.cross[1])
		local dash = effect.ink.dash[1]
		assert(dash.Size.Y < dash.Size.X*0.25 and mark.Size.Y < mark.Size.X*0.1)
		local route = effect.route
		local normal = route[0].up
		assert(normal:Dot(route[11].up) < -0.9)
		local before = mark.Position
		preview:step(1/15, camera)
		assert(#effect.ink.dash > 6 and mark.Position ~= before)
		assert(normal:Dot(route[0].up) < 0.99999)
		effect.shapes = original
		preview:destroy()
		assert(mark.Parent == nil)
		camera:Destroy()
		world:Destroy()
	end)
	test("Spray Paint matches drops to bands and returns the water texture on reuse", function()
		local trail = Config.trails.spray_paint
		assert(trail.effect == "paint" and #trail.pieces == 1)
		local spec = trail.pieces[1]
		local template = Instance.new("MeshPart")
		template.TextureID = "rbxassetid://" .. Config.meshTextures.droplet
		local part = template:Clone()
		local shape = {part = template, unit = Vector3.one, long = "X"}
		local q = PlaneTrails.newPiece(spec, part, shape, Vector3.zero, CFrame.identity, 0, 1)
		assert(part.TextureID == "" and math.abs(q.lane) <= 1)
		local index = math.round((q.lane + 1) * (#spec.colors - 1) / 2) + 1
		local rgb = spec.colors[index]
		assert(part.Color:ToHex() == Color3.fromRGB(rgb[1], rgb[2], rgb[3]):ToHex())
		for _, water in Config.trails.coin_spray.pieces do
			if water.model == "droplet" then
				PlaneTrails.newPiece(water, part, shape, Vector3.zero, CFrame.identity, 0, 1)
			end
		end
		assert(part.TextureID == template.TextureID)
		part:Destroy()
		template:Destroy()
	end)
	test("every trail row is one the game can draw", function()
		local trails = 0
		for id, trail in Config.trails do
			trails += 1
			assert(trail.ribbons == nil and (#trail.pieces > 0 or trail.effect == "cloak" or trail.effect == "map" or trail.effect == "dye"), id .. ": missing pieces or continuous wake")
			for i, spec in trail.pieces do
				local name = id .. " piece " .. i
				-- a particle (one of Roblox's own pictures) with a particle look, or a part (plain shape or uploaded model) with a material
				local particle = PlaneTrails.pictures[spec.model] ~= nil
				assert(particle or PlaneTrails.plain[spec.model] or Config.meshes[spec.model] ~= nil, name .. ": a model the game cannot draw")
				assert(particle and PlaneTrails.lit[spec.look] or not particle and PlaneTrails.materials[spec.look], name .. ": a look the game cannot draw")
				assert(spec.align == nil or spec.align == true or spec.align == "grid", name .. ": align")
				assert(spec.rate > 0 and spec.spread >= 0 and spec.shrink >= 0 and #spec.colors > 0, name .. ": numbers")
				assert(spec.life[1] > 0 and spec.life[1] <= spec.life[2] and spec.life[2] <= Config.life, name .. ": stays within the recorded flight path")
				assert(spec.size[1] > 0 and spec.size[1] <= spec.size[2], name .. ": sizes")
				assert(not spec.rainbow or PlaneTrails.rainbow(spec), name .. ": rainbow")
				assert(not (spec.light or spec.flash or spec.align or spec.upright or spec.jump or spec.level or spec.lattice or spec.run) or not particle, name .. ": only parts flash, light, stand up, jump, race, line up or lie along the path")
				assert(spec.axes == nil or (spec.align == "grid" and #spec.axes == 3 and spec.axes[1] + spec.axes[2] + spec.axes[3] > 0), name .. ": axes")
			end
		end
		assert(trails >= 18)
	end)
	test("Legendary effects have their source shapes, finishes and exhaust positions", function()
		local used = {}
		for _, model in { "ninja_star", "forked_flame", "wavelet", "upper_jaw", "lower_jaw", "droplet", "tread_shred", "cloak_stream" } do
			local mesh = Config.meshes[model]
			assert(type(mesh) == "number" and mesh > 0 and not used[mesh], model)
			used[mesh] = true
			if model ~= "cloak_stream" then assert(Config.meshTextures[model] > 0, model) end
		end
		assert(Config.trails.water_spray.effect == "shark_jet" and Config.trails.photo_finish.effect == "grinding_sparks")
		assert(Config.trails.silver_chaff.effect == "cloak" and #Config.trails.silver_chaff.pieces == 0)
		assert(PlaneTrails.materials.steel == Enum.Material.Metal and PlaneTrails.materials.incandescent == Enum.Material.Neon)
		for _, id in { "smoke_bomb", "backfire", "water_spray", "silver_chaff", "photo_finish" } do
			local tail = Config.trails[id].tail
			assert(#tail == 2 and tail[1] >= 0 and tail[1] < 0.2 and tail[2] > 0.3 and tail[2] <= 0.5, id)
		end
	end)
	test("a jumping piece keeps one of five sideways places for an eighth of a second", function()
		local seen = {}
		for i = 0, 400 do
			local at = PlaneTrails.snap(37.5, i / 8 + 0.01)
			assert(at == PlaneTrails.snap(37.5, i / 8 + 0.11) and at >= -1 and at <= 1 and at * 2 == math.floor(at * 2))
			seen[at] = true
		end
		for _, at in { -1, -0.5, 0, 0.5, 1 } do assert(seen[at], "never at " .. at) end
	end)
	test("a piece grows out of the tail, then shrinks or swells to its end size", function()
		for _, shrink in { 0.2, 1, 1.7 } do
			local spec = { shrink = shrink, size = { 2, 4 } }
			assert(PlaneTrails.sizeAt(spec, 0) == 0 and math.abs(PlaneTrails.sizeAt(spec, Config.grow_in) - 1) < 1e-9)
			assert(math.abs(PlaneTrails.sizeAt(spec, 1) - shrink) < 1e-9)
			local sizes = PlaneTrails.sizes(spec, 1.3).Keypoints
			assert(sizes[1].Time == 0 and sizes[1].Value == 0 and sizes[#sizes].Time == 1 and #sizes <= 20)
			assert(math.abs(sizes[#sizes].Value - 3 * 1.3 * shrink) < 1e-4 and math.abs(sizes[#sizes].Envelope - 1.3 * shrink) < 1e-4)
		end
	end)
	test("a trail grows only when the plane is faster than its build, up to the limit", function()
		assert(PlaneTrails.growth(50, 100) == 1 and PlaneTrails.growth(100, 100) == 1)
		assert(math.abs(PlaneTrails.growth(100 * Config.fast_at, 100) - Config.fast_growth) < 1e-9 and PlaneTrails.growth(900, 100) == Config.fast_growth)
		local half = PlaneTrails.growth(100 * (1 + Config.fast_at) / 2, 100)
		assert(half > 1 and half < Config.fast_growth)
	end)
	test("a rainbow runs through its colours the given times and ends where it began", function()
		local spec = { rainbow = 3, colors = { { 255, 0, 0 }, { 0, 255, 0 }, { 0, 0, 255 } } }
		local points = PlaneTrails.rainbow(spec).Keypoints
		assert(#points == 10 and points[1].Value == points[10].Value and points[1].Value == points[4].Value and points[2].Value == Color3.fromRGB(0, 255, 0))
		spec.rainbow = 7
		assert(not pcall(PlaneTrails.rainbow, spec), "more colour steps than Roblox takes must fail loudly")
	end)
	return result
end
return Spec
