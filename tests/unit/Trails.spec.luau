local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Config = require(Root.Generated.Trails)
local PlaneTrails = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.PlaneTrails)
local EffectSpares = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.EffectSpares)
local HangarPreview = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.HangarTrailPreview)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local result, test = Suite.new()
	test("unused shot and trail parts drain gradually across pools without touching live parts", function()
		local spares, a, b = EffectSpares.new(), {}, {}
		local function piece()
			return { Destroy = function(self) assert(not self.gone); self.gone = true end }
		end
		for _, pool in { a, b } do
			assert(not spares:take(pool))
			for i = 1, 40 do pool[i] = piece() end
		end
		spares:step(0)
		spares:step(14)
		assert(#a + #b == 80)
		spares:step(15)
		assert(#a + #b == 76)
		local live = {}
		for i = 1, 35 do live[i] = assert(spares:take(a)) end
		for i = 1, 20 do spares:step(15 + i / 60) end
		assert(#a <= 5 and #b == 8)
		for _, part in live do assert(not part.gone); table.insert(a, part) end
		local returned = #a
		spares:step(30)
		assert(#a == returned, "recently reused parts must stay warm")
		for i = 1, 20 do spares:step(45 + i / 60) end
		assert(#a == 8 and #b == 8)
	end)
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
	test("Dragon gold clusters with pauses while keeping its average rate", function()
		local random = Random.new(917)
		local total, close, pauses = 0,0,0
		for _ = 1,4096 do
			local gap = PlaneTrails.goldGap(random)
			total += gap
			if gap < .4 then close += 1 end
			if gap > 2 then pauses += 1 end
		end
		assert(close > 1500 and pauses > 400 and math.abs(total/4096-1) < .07)
	end)
	test("Dragon gold splits to both sides at different speeds and falls away", function()
		local trail = Config.trails.dragon_embers
		local coin = trail.pieces[1]
		assert(trail.effect == "dragon_embers" and coin.model == "coin" and coin.travel < 0.25)
		for _, piece in trail.pieces do assert(piece.model ~= "soft", "keep the connected ash cloud") end
		local anchor = Instance.new("Folder", workspace)
		local E = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.LegendaryTrailEffects)
		local wake = E.new(trail.effect,anchor,{},nil,0)
		assert(wake.lavaScale and not wake.rocks, "Dragon needs ash without meteors")
		wake.history = {
			{time = 0, frame = CFrame.identity, growth = 1},
			{time = 1, frame = CFrame.new(0,0,-100), growth = 1},
		}
		local previousZ
		for _, side in {-1,1} do
			local part = Instance.new("Part", anchor)
			local q = PlaneTrails.newPiece(coin,part,{unit=Vector3.one},Vector3.zero,CFrame.identity,0,1)
			q.wake,q.offset,q.seed = wake,Vector3.zero,side
			PlaneTrails.piecePose(q,1,1,.4,nil)
			assert(q.at.X*side > 1.5 and q.at.Z > -90 and q.at.Z < -79)
			if previousZ then assert(math.abs(previousZ-q.at.Z)>1) end
			previousZ=q.at.Z
			PlaneTrails.piecePose(q,1,2,.95,nil)
			assert(q.at.Y < 0)
		end
		E.destroy(wake)
		anchor:Destroy()
	end)
	test("the Noob Blade's tickets and old Roblox things circle the path as they ride it", function()
		local trail = Config.trails.tix_sparkles
		local E = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.LegendaryTrailEffects)
		local anchor = Instance.new("Folder", workspace)
		local wake = E.new(trail.effect, anchor, {}, nil, 0)
		wake.history = {{time = 0, frame = CFrame.identity, growth = 1}, {time = 10, frame = CFrame.identity, growth = 1}}
		for _, spec in trail.pieces do
			if not spec.travel then continue end
			assert(spec.swirl > 0, spec.model)
			local q = PlaneTrails.newPiece(spec, Instance.new("Part", anchor), {unit = Vector3.one}, Vector3.zero, CFrame.identity, 0, 1)
			q.wake, q.offset, q.vel = wake, Vector3.new(0.1, 0, 0), Vector3.zero
			PlaneTrails.piecePose(q, 5, 0, 0.5, nil)
			local a = q.at
			PlaneTrails.piecePose(q, 5, 0.5 / spec.swirl, 0.5, nil) -- half a turn later: the other side of the path
			assert(a.Magnitude > spec.spread * 0.3 and a:Dot(q.at) < 0, spec.model)
		end
		E.destroy(wake)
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
	test("Leaves flutter green and only selected leaves turn yellow near the end", function()
		local trail = Config.trails.leaf_flutter
		local spec = trail.pieces[1]
		assert(trail.effect=="leaves" and spec.flutter and Config.meshes.leaf>0)
		local part = Instance.new("Part")
		local q = PlaneTrails.newPiece(spec,part,{unit=Vector3.one},Vector3.zero,CFrame.identity,0,1)
		local green = part.Color
		assert(green.G>green.R and q.life>3)
		assert(q.unit.Y>2*q.unit.X,"preserve the deeper fold relative to the imported proportions")
		q.turnsGold = true
		local a = PlaneTrails.piecePose(q,0,0,0.5,nil)
		assert(part.Color==green)
		local b = PlaneTrails.piecePose(q,2,2,0.8,nil)
		assert(a.Rotation~=b.Rotation and part.Color.R>part.Color.G)
		part.Color,q.turnsGold = green,false
		PlaneTrails.piecePose(q,2,2,0.8,nil)
		assert(part.Color==green)
		part:Destroy()
	end)
	test("Leaves carries forked twigs and attached foliage through the same moving wake", function()
		local world = Instance.new("WorldModel")
		local model = Instance.new("Model",world)
		local body = Instance.new("Part",model)
		body.Name,body.Size = "Root",Vector3.new(12,2,16)
		local camera = Instance.new("Camera")
		local preview = HangarPreview.new(world,model,"leaf_flutter")
		local template = {part=body,unit=Vector3.one}
		preview.effect.shapes = {leaf=template,bar=template}
		preview:step(0.1,camera)
		local wind = assert(preview.effect.air[3][6]).line
		assert(wind.Transparency>0 and wind.Transparency<1)
		local breeze = wind.Position
		local sprigs = preview.effect.sprigs
		assert(#sprigs==6 and #sprigs[1]==6 and #sprigs[2]==3)
		local stem,leaf = sprigs[3][1].part,sprigs[3][4].part
		local start = stem.Position
		local attached = stem.CFrame:PointToObjectSpace(leaf.Position)/stem.Size.X
		preview:step(0.15,camera)
		assert(stem.Position~=start and wind.Position~=breeze)
		assert((stem.CFrame:PointToObjectSpace(leaf.Position)/stem.Size.X-attached).Magnitude<0.001)
		preview:destroy()
		assert(not stem.Parent and not leaf.Parent and not wind.Parent)
		camera:Destroy()
		world:Destroy()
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
	test("Doodles mirrors two connected moving spirals and cleans up", function()
		assert(Config.trails.doodle_line.effect == "pencil")
		local world = Instance.new("WorldModel")
		local model = Instance.new("Model",world)
		local body = Instance.new("Part",model)
		body.Name,body.Size = "Root",Vector3.new(12,2,16)
		local camera = Instance.new("Camera")
		local preview = HangarPreview.new(world,model,"doodle_line")
		preview:step(0.1,camera)
		for _ = 1,400 do if preview.effect.wirePart or preview.effect.lines then break end task.wait() end
		assert(preview.effect.wirePart or preview.effect.lines,"neither the one shape nor the loose strokes came")
		preview:step(0.04,camera) -- (a redraw: thirty a second at most)
		local lines,mirror = table.unpack(preview.effect.strokePoints)
		assert(#lines==72 and #mirror==72)
		if preview.effect.wirePart then
			local rows = preview.effect.wireRows
			assert(#rows[1]==72 and #rows[2]==72 and rows[1][20].alpha>0.9 and rows[2][72].alpha<0.05,"solid near the plane, gone at the end")
		end
		local function across()
			local widest = Vector3.zero
			for i,point in lines do
				local span = point-mirror[i]
				if span.Magnitude>widest.Magnitude then widest = span end
			end
			return widest.Unit
		end
		local oldAxis = across()
		local before = lines[20]
		preview:step(0.1,camera)
		assert(lines[20] ~= before)
		local low,high = lines[1],lines[1]
		for _,point in lines do low,high = low:Min(point),high:Max(point) end
		assert(high.X-low.X>0.4 and high.Y-low.Y>0.4,"stroke must bounce in both directions")
		local axis = across()
		assert(math.abs(oldAxis:Dot(axis))<0.9999,"mirror plane must rotate")
		assert(math.abs(axis.Z)<0.001)
		for i,a in lines do
			local b = mirror[i]
			assert((a-2*a:Dot(axis)*axis-b).Magnitude<0.001,"strokes must stay mirrored as they roll")
		end
		local times,used = {},{}
		for _,m in preview.effect.marks do
			table.insert(times,m.time)
			used[m.strand] = true
		end
		assert(used[1] and used[2])
		table.sort(times)
		local shortest,longest = math.huge,0
		for i=2,#times do
			local gap = times[i]-times[i-1]
			shortest,longest = math.min(shortest,gap),math.max(longest,gap)
		end
		assert(#times>=43 and longest-shortest>0.1,"expected a dense, irregular sequence")
		for i = 2,#lines do
			assert((lines[i-1]-lines[i]).Magnitude<4,"a spiral breaks")
		end
		-- A known open stroke tests the tip placement without loading assets.
		local template = Instance.new("Part")
		local path = {Vector3.zero,Vector3.xAxis*0.3,Vector3.zAxis*0.4}
		preview.effect.shapes = {
			drawing_pencil={part=template,unit=Vector3.new(0.1,1,0.1)},
			curl={part=template,unit=Vector3.one,path=path},
		}
		local touched = {}
		for _=1,60 do
			for _,m in preview.effect.marks do m.name="curl" end
			preview:step(0.016,camera)
			for i,pen in preview.effect.pens do
				if pen.used>0 then
					local last = pen.ink[pen.used]
					local tip = pen.part.Position+pen.part.CFrame.UpVector*pen.part.Size.Y/2
					local finish = last.Position+last.CFrame.LookVector*last.Size.Z/2
					assert((tip-finish).Magnitude<0.05,"lead detached from fresh graphite")
					touched[i] = true
				end
			end
		end
		assert(touched[1] and touched[2],"both pencils must draw")
		local pens,anchor = preview.effect.pens,preview.effect.anchor
		template:Destroy()
		preview:destroy()
		assert(not pens[1].part.Parent and not pens[2].part.Parent)
		assert(not anchor.Parent and #anchor:GetChildren()==0)
		camera:Destroy()
		world:Destroy()
	end)
	test("Tie-Dye has nested rigid cells that turn in opposite directions independently of the camera", function()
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
		for _ = 1,400 do
			preview:step(1/30,camera)
			if effect.cells[24] then break end -- (all of them: it is built over several frames)
			task.wait()
		end
		local effects = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.LegendaryTrailEffects)
		local function pose(t,eye)
			effects.step(effect,t,preview.frame,1,eye)
		end
		pose(0.21,Vector3.new(0,8,32))
		local cell = effect.cells[4]
		if cell.outer then
			assert(cell.inner.Size.X < cell.outer.Size.X and cell.inner.Size.Z == cell.outer.Size.Z)
			assert(#effect.dyeMeshes == 4 and effect.dyeImage)
			for _,mesh in effect.dyeMeshes do
				local faces = mesh:GetFaces()
				assert(#faces > 200 and #mesh:GetFaceUVs(faces[1]) == 3)
			end
			assert(cell.outer.Transparency > cell.inner.Transparency and cell.outer.Transparency < 1)
			local outer,inner = cell.outer.CFrame,cell.inner.CFrame
			pose(0.21,Vector3.new(40,0,0))
			assert(cell.outer.CFrame:FuzzyEq(outer) and cell.inner.CFrame:FuzzyEq(inner))
			pose(0.29,Vector3.new(40,0,0))
			local a = outer.RightVector:Cross(cell.outer.CFrame.RightVector)
			local b = inner.RightVector:Cross(cell.inner.CFrame.RightVector)
			assert(a:Dot(b)<0)
		else
			assert(#cell==4 and cell[1]:IsA("WedgePart"))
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
			assert(trail.ribbons == nil and (#trail.pieces > 0 or trail.effect == "cloak" or trail.effect == "map" or trail.effect == "dye" or trail.effect == "pencil" or trail.effect == "rocket_smoke" or trail.effect == "pixel_burst" or trail.effect == "beam_rings" or trail.effect == "shard_dust" or trail.effect == "spirit_wake"), id .. ": missing pieces or continuous wake")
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
	test("the Noob Blade's collection never has two of one item out, and takes only loaded models", function()
		local trail = Config.trails.tix_sparkles
		local row
		for _, spec in trail.pieces do if spec.items then row = spec end end
		assert(trail.preview_skin == "noob_blade" and row and row.show < #row.items, "needs more items than it shows at once")
		local shapes, was = PlaneTrails.meshShapes, {}
		for _, name in row.items do
			assert(Config.meshes[name] > 0 and Config.meshTextures[name] > 0, name)
			was[name] = shapes[name]
			shapes[name] = was[name] or {} -- (stand-ins: the test loads no models)
		end
		local out = {}
		for _ = 1, #row.items do
			local pick = assert(PlaneTrails.pickItem(row, out), "an item is free")
			assert(not out[pick.model] and pick.items == row.items and pick.size == row.size)
			out[pick.model] = true
		end
		assert(PlaneTrails.pickItem(row, out) == nil, "all out: none to give")
		local first = row.items[1]
		out[first] = nil
		local loaded = shapes[first]
		shapes[first] = nil
		assert(PlaneTrails.pickItem(row, out) == nil, "a model that has not loaded is not picked")
		shapes[first] = loaded
		assert(PlaneTrails.pickItem(row, out).model == first)
		for _, name in row.items do shapes[name] = was[name] end
	end)
	test("the hangar's picture of the Noob Blade's trail shows tickets and the collection, no two items the same", function()
		local row
		for _, spec in Config.trails.tix_sparkles.pieces do if spec.items then row = spec end end
		local shapes, was, names = PlaneTrails.meshShapes, {}, table.clone(row.items)
		table.insert(names, "tix")
		for _, name in names do -- (stand-ins: the test loads no models)
			was[name] = shapes[name]
			if not was[name] then
				local part = Instance.new("Part")
				part.Anchored = true
				shapes[name] = { part = part, unit = Vector3.one, long = "X" }
			end
		end
		local world, model, body = Instance.new("WorldModel"), Instance.new("Model"), Instance.new("Part")
		model.Parent = world
		body.Size, body.Anchored, body.Parent = Vector3.new(12, 2, 16), true, model
		local camera = Instance.new("Camera")
		camera.CFrame = CFrame.lookAt(Vector3.new(0, 60, 0), Vector3.zero, Vector3.zAxis)
		local preview = HangarPreview.new(world, model, "tix_sparkles")
		local most, tickets = 0, 0
		for _ = 1, 120 do -- four seconds: every slot is filled and has come round again
			preview:step(1 / 30, camera)
			for _, shown in preview.rows do
				if shown.spec.model == "tix" then tickets = math.max(tickets, #shown.slots) end
				if not shown.spec.items then continue end
				local seen = {}
				for _, slot in shown.slots do
					assert(slot.item and slot.part and not seen[slot.item], "two of one item in the picture")
					seen[slot.item] = true
				end
				most = math.max(most, #shown.slots)
			end
		end
		assert(most == row.show and tickets > 5, "the collection and the tickets are drawn")
		preview:destroy()
		for _, name in names do shapes[name] = was[name] end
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
	test("a trail nobody can see is redrawn five times a second, and at once when it comes into view", function()
		local E = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.LegendaryTrailEffects)
		local size, ahead = Vector2.new(1920, 1080), CFrame.identity
		local s = { kind = "rocket_smoke", history = { { frame = CFrame.new(0, 0, 300) } } } -- behind you
		assert(E.due(s, 10, ahead, 70, size) and not E.due(s, 10.1, ahead, 70, size) and E.due(s, 10.25, ahead, 70, size))
		s.history[1].frame = CFrame.new(0, 0, -60)
		assert(E.due(s, 10.26, ahead, 70, size) and E.due(s, 10.265, ahead, 70, size), "in view: every frame")
		s.history[1].frame = CFrame.new(900, 0, -60)
		assert(E.due(s, 10.27, ahead, 70, size) and not E.due(s, 10.28, ahead, 70, size), "off to the side is out of view")
		local far = { kind = "sea", history = { { frame = CFrame.new(0, 0, -400) } } }
		assert(E.due(far, 5, ahead, 70, size) and not E.due(far, 5.02, ahead, 70, size) and E.due(far, 5.08, ahead, 70, size), "far surfaces take turns")
		local room, drawn = {}, 0
		for i = 1, 11 do room[i] = { kind = "sea", history = { { frame = CFrame.new(i * 5, 0, -120) } } } end
		for f = 1, 240 do
			for _, other in room do if E.due(other, 20 + f / 60, ahead, 70, size) and f > 60 then drawn += 1; other.drawn = (other.drawn or 0) + 1 end end
		end
		assert(drawn / 180 < 3, "a crowd shares the turns: " .. drawn / 180)
		for _, other in room do assert(other.drawn > 15, "everyone gets a turn") end
	end)
	test("Rocket Smoke is a few joined clumps with no gap between them, and loose balls until those are built", function()
		local Rocket = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.RocketSmoke)
		local home, plane, root = Instance.new("Folder"), Instance.new("Model"), Instance.new("Part")
		home.Parent, plane.Parent, root.Parent = workspace, workspace, plane
		root.Name, root.Anchored, root.Size = "Root", true, Vector3.new(14, 2, 15)
		local t, now = Rocket.new(home, plane), 0
		t.previewEye = Vector3.new(500, 2000, 0) -- well away: nothing fades for the camera
		local function fly(frames)
			for _ = 1, frames do now += 1 / 60; root.CFrame = CFrame.new(0, 2000, -110 * now); Rocket.step(t, now, 1 / 60, root) end
		end
		fly(1)
		for _ = 1, 400 do if t.joined then break end task.wait() fly(1) end
		fly(120)
		assert(#t.puffs > 0 and #t.flame == (if t.joined then 6 else 60))
		if t.joined then
			assert(#t.puffs < 60, "clumps, not single puffs: " .. #t.puffs)
			table.sort(t.puffs, function(a, b) return a.at.Z < b.at.Z end)
			for i = 2, #t.puffs do
				local a, b = t.puffs[i - 1].b, t.puffs[i].b
				assert(b.Position.Z - a.Position.Z < (a.Size.Z + b.Size.Z) / 2, "the plume breaks")
			end
			local first, last = t.puffs[4].b, t.puffs[#t.puffs].b
			assert(first.Transparency < 0.2 and last.Transparency > 0.6 and last.Size.X > first.Size.X * 1.5, "it swells and fades")
			assert(math.abs(last.Size.X / last.Size.Z - first.Size.X / first.Size.Z) < 0.05, "its puffs stay round")
		end
		Rocket.destroy(t)
		assert(#home:GetChildren() == 0)
		home:Destroy(); plane:Destroy()
	end)
	test("Pixel Burst flies as ready-made bursts and clumps of crumbs, one shape in a burst's place at a time", function()
		local E = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.LegendaryTrailEffects)
		local home, now = Instance.new("Folder"), 0
		home.Parent = workspace
		local s = E.new("pixel_burst", home, {}, nil, 0)
		local function fly(frames)
			for _ = 1, frames do now += 1 / 60; s.nextPose = 0; E.step(s, now, CFrame.new(0, 2000, -105 * now), 1) end
		end
		local function shown()
			local joined, loose, back = 0, 0, 0
			for _, d in home:GetDescendants() do
				if d:IsA("BasePart") and d.Transparency < 1 and d.Position.Y < 5000 then
					if d:IsA("MeshPart") then joined += 1 else loose += 1 end
					back = math.max(back, d.Position.Z + 105 * now)
				end
			end
			return joined, loose, back
		end
		fly(90)
		local joined, loose, back = shown()
		assert(loose + joined > 30, "nothing flies: " .. loose .. " " .. joined)
		for _ = 1, 400 do if joined > 0 then break end task.wait(); fly(1); joined, loose = shown() end
		if joined > 0 then
			fly(90)
			joined, loose, back = shown()
			assert(loose == 0, "no loose cube left: " .. loose)
			assert(joined >= 40 and joined <= 50, "17 bursts and 32 clumps at most: " .. joined)
			assert(back > 80 and back < 110, "a second of flight long: " .. back)
		end
		E.destroy(s)
		assert(#home:GetChildren() == 0)
		home:Destroy()
	end)
	test("pieces that fly joined: only plain balls and chips, born one after the other, gone when the last one is", function()
		local Joined = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.JoinedPieces)
		local rows = 0
		for id, trail in Config.trails do
			for _, spec in trail.pieces do
				if not spec.join then continue end
				rows += 1
				assert(spec.model == "ball" or spec.model == "chip", id)
				for _, key in { "swirl", "jump", "run", "align", "lattice", "upright", "level", "flash", "light", "finish", "vanish", "items", "pattern" } do
					assert(spec[key] == nil, id .. ": a clump does not do " .. key)
				end
				local last = spec.life[2] / (spec.travel or 1) + spec.join / spec.rate
				local function alive(age)
					local n, ahead = 0, 0
					Joined.pieces(spec, 1, age, PlaneTrails.sizeAt, function(at, size, _, tint)
						n += 1
						ahead = math.min(ahead, at.Z)
						assert(size > 0 and size <= spec.size[2] + 1e-6 and spec.colors[tint], id)
						assert(math.sqrt(at.X ^ 2 + at.Y ^ 2) < spec.spread * 1.42 + 6, id .. " flies off")
					end)
					return n, ahead
				end
				local early, middle = alive(spec.join / spec.rate / 2), alive(spec.join / spec.rate)
				assert(early > 0 and early < spec.join and middle > early, id .. ": they come out one by one")
				local _, ahead = alive(spec.join / spec.rate)
				local long = spec.join / spec.rate * Joined.speed * (spec.travel or 1)
				assert(ahead < -long * 0.6 and ahead > -long - spec.drift, id .. ": a clump reaches the next one")
				assert(alive(last) == 0, id .. ": something is left")
			end
		end
		assert(rows == 6, "joined rows: " .. rows)
	end)
	test("Leaf Flutter's wind is one shape, or beams where there can be none", function()
		local E = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.LegendaryTrailEffects)
		local home, now = Instance.new("Folder"), 0
		home.Parent = workspace
		local s = E.new("leaves", home, {}, nil, 0)
		for _ = 1, 400 do if s.airRows or s.air then break end task.wait() end
		for _ = 1, 90 do now += 1 / 60; s.nextPose = 0; E.step(s, now, CFrame.new(0, 2000, -105 * now), 1) end
		local beams = 0
		for _, d in home:GetDescendants() do if d:IsA("Beam") then beams += 1 end end
		assert(if s.airRows then beams == 0 and s.volume ~= nil else beams > 0, "beams: " .. beams)
		E.destroy(s)
		assert(#home:GetChildren() == 0)
		home:Destroy()
	end)
	test("a piece is told only what changed enough to be seen, and a hidden one shows again", function()
		local Thrift = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.EffectThrift)
		local part = Instance.new("Part")
		Thrift.pose(part, CFrame.new(1, 0, 0), Vector3.one * 2, 0.5)
		Thrift.pose(part, CFrame.new(2, 0, 0), Vector3.one * 2.01, 0.52)
		Thrift.flush(true)
		assert(math.abs(part.Transparency - 0.5) < 0.001 and math.abs(part.Size.X - 2) < 0.001 and part.Position.X == 2)
		Thrift.pose(part, CFrame.new(3, 0, 0), Vector3.one * 3, 0.995)
		assert(part.Transparency == 1, "nearly gone is gone")
		Thrift.pose(part, CFrame.new(4, 0, 0), Vector3.one * 3, 0.97)
		Thrift.flush(true)
		assert(math.abs(part.Transparency - 0.97) < 0.001 and part.Size.X == 3 and part.Position.X == 4)
		Thrift.hide(part)
		assert(part.Transparency == 1)
		part:Destroy()
	end)
	return result
end
return Spec
