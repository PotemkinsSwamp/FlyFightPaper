-- Legendary and Mythical skins that change the plane's shape (skins plan): one model cut into a few pieces, each placed
-- and sized from this plane's own parts, on each player's screen only. The real body, nose, wings and tail hide under it;
-- guns move under the wings (Alan 2026-11-13: nothing on top of a Mythical) and the booster up against the belly. The
-- measuring and fitting is shared with the server (src/shared/SkinFit.luau), which turns the wings' hit and crash shapes
-- and moves the guns' and booster's to match; the plane's flight and where shots leave never change.
-- A Mythical with its own gun (config/skin-shapes.json "gun") hides the plane's guns and draws that gun at its fixed
-- spots instead, sized by the weapon's weight; the drawn shot starts at it. A gun that hovers (the Dragon's
-- hatchlings) is held by a Weld that MythicalMotion moves each frame. A skin or gun with a "flap" entry is drawn with
-- its boned model (same shape) and MythicalMotion flaps its wings, in the hangar's pictures too (Alan 2026-12-09).
-- A gun with an "opens" entry (the Crane's blossom) is closed until it fires; MythicalMotion opens and closes it.
-- A gun with a "screen" entry (the Pixel Invader's cube) is unlit until it fires; MythicalMotion lights it. In the
-- hangar's pictures it is lit.
local AssetService = game:GetService("AssetService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local SkinFit = require(Root:WaitForChild("Shared"):WaitForChild("SkinFit"))
local Aircraft = require(Root.Shared.Aircraft)
local InView = require(Root.Shared.InView)
local NinjaMotion = require(script.Parent.NinjaMotion)
local PaperMotion = require(script.Parent.PaperMotion)
local FittedMotion = require(script.Parent.FittedMotion)
local LegendarySkinMotion = require(script.Parent.LegendarySkinMotion)
local MythicalMotion = require(script.Parent.MythicalMotion)
local NoobRider = require(script.Parent.NoobRider)
local NoobGuns = require(script.Parent.NoobGuns)
local Shapes = SkinFit.shapes
local SkinShapes = {}
local meshes = {} -- mesh id -> MeshPart to copy (false while loading)

SkinShapes.has = SkinFit.has
function SkinShapes.step(t, eye, near)
	InView.look() -- (each of these rests a plane that is out of view)
	FittedMotion.step(t, eye, near)
	PaperMotion.step(t, eye, near)
	NinjaMotion.step(t, eye, near)
	LegendarySkinMotion.step(t, eye, near)
	MythicalMotion.step(t, eye, near)
	NoobRider.step(t, eye, near)
end

local function meshOf(id)
	while meshes[id] == false do task.wait() end
	if meshes[id] == nil then
		meshes[id] = false
		local ok, made = pcall(function()
			return AssetService:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. id), { CollisionFidelity = Enum.CollisionFidelity.Box })
		end)
		if not ok then warn("SkinShapes mesh " .. id .. ": " .. tostring(made)) end
		meshes[id] = ok and made or nil
	end
	return meshes[id]
end

-- A Rojo sync can deliver the bone hierarchy before the template's mesh content.
-- Load the actual asset in that case, keeping the bind frames from the template.
local function rigPiece(template, id, needsBones)
	local expected = "rbxassetid://" .. id
	if not needsBones and template.MeshId == expected then return template:Clone() end
	local loaded = meshOf(id)
	if not loaded then return nil end
	local part = loaded:Clone()
	if needsBones then
		for _, child in part:GetChildren() do
			if child:IsA("Bone") then child:Destroy() end
		end
		for _, child in template:GetChildren() do
			if child:IsA("Bone") then child:Clone().Parent = part end
		end
	end
	return part
end

-- Take the shape off: the real parts, guns and booster come back, the pieces and moved copies go.
function SkinShapes.clear(model)
	FittedMotion.clear(model)
	PaperMotion.clear(model)
	NinjaMotion.clear(model)
	LegendarySkinMotion.clear(model)
	MythicalMotion.clear(model)
	NoobRider.clear(model)
	local appearance = model:FindFirstChild("Appearance")
	if not appearance then return end
	for _, part in Aircraft.pieces(appearance) do
		if part:GetAttribute("SkinPiece") then part:Destroy()
		elseif part:GetAttribute("SkinHidden") then
			part.LocalTransparencyModifier = 0
			part:SetAttribute("SkinHidden", nil)
		end
	end
	for slot = 1, 8 do model:SetAttribute("SkinGunMove" .. slot, nil) end
end

-- Put shape `id` on `model` (a flying plane or the hangar photo). Returns false if the plane's parts aren't there yet.
function SkinShapes.wear(model, id)
	SkinShapes.clear(model)
	local shape, appearance = Shapes[id], model:FindFirstChild("Appearance")
	if not (shape and appearance) then return false end
	local rootPart = model:FindFirstChild("Root")
	-- Where the plane is right now: asked again at each use, as it flies on while the pieces load (2026-12-16: a Shark Jet
	-- put on in flight stayed 13 studs behind its guns).
	local function frame() return rootPart and rootPart.CFrame or CFrame.identity end
	local fitted = SkinFit.plane(id, appearance, frame()) -- the same fit the server's hit and crash shapes use
	if not fitted then return false end
	-- Its look is made ahead (tools/art/skin_looks.py writes SkinLooks/<id>/Shape): scripts can't set a look's pictures.
	local assets = Root:WaitForChild("Assets")
	local looks = assets:FindFirstChild("SkinLooks")
	local look = looks and looks:FindFirstChild(id) and looks[id]:FindFirstChild("Shape")
	local layers = shape.layers and looks and looks:FindFirstChild(id) and looks[id]:FindFirstChild("Layers")
	if shape.layers and not (look and layers) then return false end
	local rig = shape.rig and assets:WaitForChild(shape.rig, 5)
	if shape.rig and not rig then return false end
	local pieces, wings = {}, {}
	local flap = shape.flap
	local preview = rootPart == nil or (appearance:FindFirstChildWhichIsA("BasePart") and appearance:FindFirstChildWhichIsA("BasePart").Anchored)
	local paper = id=="origami_crane" and PaperMotion.new(model,shape,fitted.placed,preview)
	local function attach(part, cf, moving) -- moving: held by a Weld a motion module moves (returned), not fixed
		moving = moving or paper or shape.motionKind == "ufo"
		part.CFrame = frame() * cf
		part.Anchored, part.Massless, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = preview, true, false, false, false, true
		part.Parent = appearance
		if rootPart and not preview then
			local weld = Instance.new(moving and "Weld" or "WeldConstraint")
			weld.Part0, weld.Part1 = rootPart, part
			if moving then weld.C0 = cf end
			weld.Parent = part
			if paper then PaperMotion.add(paper,part,cf,weld) end
			if shape.motionKind == "ufo" then FittedMotion.carry(model, part, cf, weld) end -- (its own pieces come before FittedMotion.wear: not these)
			return weld
		end
		if paper then PaperMotion.add(paper,part,cf,nil) end
		if shape.motionKind == "ufo" then FittedMotion.carry(model, part, cf) end
		return nil
	end
	for name, at in fitted.placed do
		if name == shape.hitPiece then continue end
		local part, template
		if rig then
			template = rig:WaitForChild(name, 5)
			if template and template:IsA("MeshPart") then
				part = rigPiece(template, shape.pieces[name].mesh, name == "body")
			end
			if not (part and model.Parent and appearance.Parent) then
				if part then part:Destroy() end
				SkinShapes.clear(model)
				return false
			end
		else
			local mesh = meshOf(if flap and flap.piece == name then flap.mesh else shape.pieces[name].mesh)
			if not (mesh and model.Parent and appearance.Parent) then
				SkinShapes.clear(model)
				return false
			end
			part = mesh:Clone()
		end
		part.Name = "Skin-" .. name
		if template and name == "body" then
			NinjaMotion.fitBones(part, template, at[2])
		else
			part.Size = at[2]
		end
		part:SetAttribute("SkinPiece", id) -- (whose piece it is: PaperBites)
		local surface = look
		if shape.floatPictures and (name=="flames" or name:match("^stone")) then surface=looks[id].Floating end
		if surface then surface:Clone().Parent = part end
		if shape.motionKind=="bee" and name~="body" then part.Transparency=.4 end
		attach(part, at[1], shape.motionKind~=nil)
		pieces[name] = part
		if flap and flap.piece == name then wings = MythicalMotion.bones(part, flap) end
	end
	if shape.rider and pieces[shape.rider.piece] then -- someone riding it (the Noob Blade's noob): drawn parts only
		local box = shape.pieces[shape.rider.piece]
		NoobRider.wear(model, pieces[shape.rider.piece], (Vector3.new(table.unpack(box.min)) + Vector3.new(table.unpack(box.max))) / 2, preview)
	end
	if shape.motionKind then
		FittedMotion.wear(model,shape,pieces,fitted.placed,looks[id],preview)
	elseif id == "ninja" then
		local foil = looks and looks:FindFirstChild("holographic")
		local layers = foil and foil:FindFirstChild("Layers")
		NinjaMotion.wear(model, rootPart, pieces, shape, layers and layers:FindFirstChild("glint"), preview)
	elseif layers then
		LegendarySkinMotion.wear(model, id, pieces.body, shape, layers, preview)
	end
	-- Hide what the shape covers; guns hang under the wings and the booster tucks up to the belly (SkinFit.plane): the real
	-- part hides, a copy (with its look, PlaneLooks dresses late ones) shows at the new spot.
	for _, part in Aircraft.pieces(appearance) do
		local slot = part:IsA("BasePart") and not part:GetAttribute("SkinPiece") and string.match(part.Name, "^(%a+)")
		if slot == "body" or slot == "nose" or slot == "wings" or slot == "tail" then
			part.LocalTransparencyModifier = 1
			part:SetAttribute("SkinHidden", true)
		end
	end
	for mount, offset in fitted.offsets do model:SetAttribute("SkinGunMove" .. mount, offset) end -- the drawn bullet starts from the gun you see
	for _, moves in { fitted.guns, fitted.boosters } do
		for part, move in moves do
			if part.Parent ~= appearance then continue end -- rebuilt while the pieces loaded
			if fitted.themed and moves == fitted.guns then -- the skin draws its own gun: the real one only hides
				part.LocalTransparencyModifier = 1
				part:SetAttribute("SkinHidden", true)
				continue
			end
			local copy = part:Clone()
			local printLayer = copy:FindFirstChild("PaperPrint")
			if printLayer then printLayer:Destroy() end
			for _, child in copy:GetChildren() do if child:IsA("WeldConstraint") then child:Destroy() end end
			copy.Name = "Skin" .. part.Name -- "SkinBooster-boost_twin-labels": PlaneLooks finds the piece's printed copy by name
			copy:SetAttribute("SkinPiece", true)
			copy.LocalTransparencyModifier = 0
			part.LocalTransparencyModifier = 1
			part:SetAttribute("SkinHidden", true)
			attach(copy, move * frame():ToObjectSpace(part.CFrame))
		end
	end
	-- A Mythical's own gun at each spot that holds one (its look is made ahead too: SkinLooks/<id>/Gun).
	local gunLook = looks and looks:FindFirstChild(id) and looks[id]:FindFirstChild("Gun")
	-- A gun that opens to fire (the Crane's blossom) is all its stages at the one spot, one shown at a time: closed in
	-- flight until it fires (MythicalMotion), open in the hangar's pictures.
	local hovering, opening, screens = {}, {}, {}
	local screen = shape.gun and shape.gun.screen
	for mount, gun in fitted.themed or {} do
		if gun.kit then -- built from plain parts (the Noob Blade's old Roblox tools)
			for i, piece in NoobGuns.build(gun.kit, gun.scale) do
				piece.part.Name = "Skin-gun" .. mount .. "-" .. i
				piece.part:SetAttribute("SkinPiece", true)
				local weld = attach(piece.part, gun.hang * piece.cf, piece.from ~= nil) -- (its shot piece moves: NoobGuns.fired)
				if weld and piece.from then NoobGuns.loaded(model, mount, piece.part, weld, gun.hang * (piece.cf + piece.from)) end
			end
			continue
		end
		local gunFlap = shape.gun.flap
		local stages = {}
		for i, stage in gun.stages or { gun } do
			local mesh = meshOf(if gunFlap then gunFlap.mesh else stage.mesh)
			if not (mesh and model.Parent and appearance.Parent) then break end
			local part = mesh:Clone()
			part.Name = "Skin-gun" .. mount .. (if gun.stages then "-" .. i else "")
			part.Size = stage.size
			part:SetAttribute("SkinPiece", true)
			local worn = gunLook and gunLook:Clone()
			if worn then worn.Parent = part end
			if worn and screen and not preview then
				local orb -- a glowing ball on the gun's tip while it fires (MythicalMotion): unseen until then
				if screen.orb then
					orb = Instance.new("Part")
					orb.Name, orb.Shape, orb.Material, orb.Transparency = "Skin-orb" .. mount, Enum.PartType.Ball, Enum.Material.Neon, 1
					orb.Color = Color3.new(screen.orb.color[1], screen.orb.color[2], screen.orb.color[3])
					orb.Size = Vector3.one * (stage.size.Z * screen.orb.width)
					orb:SetAttribute("SkinPiece", true)
					-- centred a quarter of its width behind the gun's front: on the tip ball, which is half its size
					attach(orb, stage.cf * CFrame.new(0, 0, -stage.size.Z / 2 + orb.Size.X / 4), shape.gun.hover)
					orb.CastShadow = false
				end
				screens[mount] = { look = worn, dim = Color3.new(screen.dim[1], screen.dim[2], screen.dim[3]), rest = screen.rest or 0, orb = orb, fade = screen.fade, flicker = screen.flicker }
			end
			if gun.stages then part.Transparency = if i == (if preview then #gun.stages else 1) then 0 else 1 end
			local moves = shape.gun.hover or shape.gun.swing -- (swing: hung by its top, the Phantom's lanterns)
			local weld = attach(part, stage.cf, moves)
			if weld and moves then hovering[mount] = { weld = weld, length = stage.size.Z, swing = shape.gun.swing and stage.size.Y / 2 } end
			if gunFlap then
				for _, wing in MythicalMotion.bones(part, gunFlap, mount) do table.insert(wings, wing) end
			end
			stages[i] = part
		end
		if gun.stages and #stages == #gun.stages and not preview then opening[mount] = { parts = stages, shown = 1 } end
	end
	if next(hovering) or #wings > 0 or next(opening) or next(screens) then MythicalMotion.wear(model, rootPart, hovering, wings, preview, opening, screens) end
	return true
end

return SkinShapes
