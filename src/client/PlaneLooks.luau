-- Skins drawn on each player's own screen only (skins plan, "Keeping skins cheap"): the server marks a plane with a
-- Skin attribute; here every paper and trim piece of it swaps, on this screen, to its printed-sheet copy
-- (assets/models/planes/skin-sheet) wearing the skin's picture plus the piece's own creases. The server's pieces and
-- hitbox never change. Boosters wear it too. Selected accessory paper takes the same print.
-- Skins that change the plane's shape (the Origami Crane) are fitted by SkinShapes. A Rare's moving layers are Decals over
-- the sheet, slid, turned and lit here (SkinMotion has the sums).
local AssetService = game:GetService("AssetService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Looks = require(Root.Shared.LooksRules)
local SkinFit = require(Root.Shared.SkinFit)
local Aircraft = require(Root.Shared.Aircraft)
local Pieces = require(Root:WaitForChild("Generated"):WaitForChild("SkinPieces")).pieces
local Bent = require(Root.Generated.PartConditions) -- the pieces' looks by condition (docs/plan/PART-UPGRADES-PLAN.md)
local Upgrades = require(Root.Shared.PartUpgrades)
local SkinShapes = require(script.Parent.SkinShapes)
local AccessoryPrint = require(script.Parent.AccessoryPrint)
local SkinMotion = require(Root.Shared.SkinMotion)
local InView = require(Root.Shared.InView)
local PlaneLooks = {}
local meshes = {} -- piece -> MeshPart carrying the copy's mesh
local mine = Players.LocalPlayer and tostring(Players.LocalPlayer.UserId) -- nil when a server test loads the menus

-- One load per key, shared by every plane that asks at the same time (false = loading).
local function once(cache, key, make)
	while cache[key] == false do task.wait() end
	if cache[key] == nil then
		cache[key] = false
		local ok, made = pcall(make)
		if not ok then warn("PlaneLooks " .. key .. ": " .. tostring(made)) end
		cache[key] = ok and made or nil
	end
	return cache[key]
end
local function asset(id) return Content.fromUri("rbxassetid://" .. id) end
-- A part of this shape, its shape already in memory. ApplyMesh stops the whole game until a shape that isn't there is fetched (120 ms a
-- piece in Play; made by its id alone still 94 now and then; fetched first 0.04, 2026-12-26).
local function shaped(uri)
	local part = AssetService:CreateMeshPartAsync(uri, { CollisionFidelity = Enum.CollisionFidelity.Box })
	game:GetService("ContentProvider"):PreloadAsync({ part })
	return part
end

-- Rares move (skins plan, "Moving Rares"): every piece wearing one carries a Decal a layer, in the layers' order.
-- Each Decal projects from one face of a piece's box (SkinMotion.decal): a twin facing down moves the underside in step
-- (Alan 2026-12-07: a still underside "ruins the chrome effect"). Words stay on top: they would read backwards below.
-- ponytail: words are told by their kind; a "top only" mark in config/skin-motion.json if a wordless slam or spray comes.
local WORDS = { slam = true, spray = true }
local moving = {} -- piece -> { spec, look (its sheet), decals, piece (where its box lies on the sheet) }
local boxes = {} -- piece name -> SkinMotion.piece(...)
local sides = {} -- piece name -> 1 or -1 for a right or left wing piece, 0 for the rest
-- Graffiti's words are fitted to each plane's own wings and body (SkinMotion.fit); its name makes planes differ.
local fitted = setmetatable({}, { __mode = "k" }) -- plane -> { fit, seed }
local function fitOf(model)
	local got = fitted[model]
	if got then return got[1], got[2] end
	local wings, body
	for _, p in Aircraft.pieces(model:FindFirstChild("Appearance") or model) do
		local id = string.match(p.Name, "^[^-]+%-([^-]+)")
		if id and string.sub(id, 1, 5) == "wings" then wings = if id == "wings" then "wings_0" else id
		elseif id and string.sub(id, 1, 4) == "body" then body = if id == "body" then "body_standard" else id end
	end
	local fit = wings and body and SkinMotion.fit(wings, body)
	if not fit then return nil end -- its wings or body are not here yet: the word keeps its usual place for now
	local seed = 0
	for i = 1, #model.Name do seed += string.byte(model.Name, i) end
	fitted[model] = { fit, seed }
	return fit, seed
end
local function place(decal, bottom, layer, piece, a, b, tx, c, d, ty, solid, glow)
	if not a then
		decal.Transparency = 1
		if bottom then bottom.Transparency = 1 end
		return
	end
	local sx, sy, ox, oy, rot = SkinMotion.decal(piece, a, b, tx, c, d, ty)
	decal.UVScale, decal.UVOffset, decal.Rotation, decal.Transparency = Vector2.new(sx, sy), Vector2.new(ox, oy), rot, 1 - solid
	if layer.glow then decal.EmissiveStrength = glow end
	if bottom then
		-- Seen from below, a piece's box runs the other way across (U), not along (measured on test tiles in Play,
		-- 2026-12-07, lessons.md "Moving skin layers"). Flip it about its middle before the turn, so one spot of paper
		-- shows the same thing on either face, as if the ink soaked through.
		bottom.UVScale, bottom.UVOffset = Vector2.new(-sx, sy), Vector2.new(ox + sx, oy)
		bottom.Rotation, bottom.Transparency = rot, 1 - solid
		if layer.glow then bottom.EmissiveStrength = glow end
	end
end
local function layersOn(part, name, skin, look, model)
	for _, old in part:GetChildren() do if old.Name == "SkinLayer" then old:Destroy() end end
	local spec = skin and SkinMotion.skins[skin.id]
	moving[part] = nil
	if not spec then return end
	local piece = boxes[name]
	if not piece then -- the piece as it sits on the plane the sheet was drawn for
		local made = Root.Assets.AircraftPieces:FindFirstChild(name, true)
		if not made then return end
		piece = SkinMotion.piece(made.CFrame, made.Size); boxes[name] = piece
		sides[name] = if string.sub(name, 1, 5) ~= "wings" then 0 elseif made.CFrame.X < 0 then -1 else 1
	end
	-- Each layer's Decal (pictures, glow picture and colour) is made ahead by tools/art/skin_looks.py: a game script may
	-- not set a Decal's glow picture. Edit-mode tests have plugin rights and never see that; only real Play does.
	local ahead = Root.Assets.SkinLooks[skin.id].Layers
	local decals, undersides, hid = {}, {}, {}
	for i, layer in spec.layers do
		local decal = ahead[layer.name]:Clone()
		decal.Name = "SkinLayer"
		if not WORDS[layer.kind] then
			local bottom = decal:Clone()
			bottom.Face = Enum.NormalId.Bottom
			bottom.Parent = part
			undersides[i] = bottom
		end
		place(decal, undersides[i], layer, piece, SkinMotion.state(layer, 0))
		hid[i] = decal.Transparency == 1
		decal.Parent = part
		decals[i] = decal
	end
	local preview = part:FindFirstAncestorWhichIsA("ViewportFrame")
	moving[part] = { spec = spec, look = look, decals = decals, undersides = undersides, hid = hid, piece = piece,
		plane = model, side = sides[name],
		preview = preview, screen = preview and preview:FindFirstAncestorWhichIsA("ScreenGui") }
end
-- A preview marked `Still` keeps its look and stops moving: a 3D picture with anything moving in it is drawn anew every
-- frame, 4 to 6 ms (Hangar.warmSkins, 2026-12-21). Every motion module skips it too.
-- One pass a frame: each layer's place is worked out once, then given to every near piece that wears it. Far pieces keep
-- their layers standing still (Alan: planes are too fast to read a skin from far away).
local function move()
	local t, camera, now = os.clock(), workspace.CurrentCamera, {}
	if not camera then return end
	local eye = camera.CFrame.Position
	SkinShapes.step(t, eye, SkinMotion.near)
	for part, worn in moving do
		if not part.Parent then moving[part] = nil
		elseif (worn.preview and worn.preview.Visible and worn.screen and worn.screen.Enabled and not worn.plane:GetAttribute("Still"))
			or (not worn.preview and (part.Position - eye).Magnitude <= SkinMotion.near and InView.sees(part.Position, 20)) then -- (SkinShapes.step looked)
			local spec = worn.spec
			if spec.glow and (spec.glow.pulse or spec.glow.flash) then worn.look.EmissiveStrength = SkinMotion.glow(spec.glow, t) end
			for i, layer in spec.layers do
				if layer.kind ~= "still" or (layer.glow and (layer.glow.pulse or layer.glow.flash)) then
					local set = now[layer]
					if not set then set = table.pack(SkinMotion.state(layer, t)); now[layer] = set end
					if set[1] and layer.word and worn.plane then -- a sprayed word takes this plane's own place
						local fit, seed = fitOf(worn.plane)
						if fit then
							local mine = now[worn.plane]
							if not mine then mine = { [-1] = {}, [0] = {}, [1] = {} }; now[worn.plane] = mine end
							set = mine[worn.side][layer]
							if not set then set = table.pack(SkinMotion.state(layer, t, fit, worn.side, seed)); mine[worn.side][layer] = set end
						end
					end
					-- a layer that stays hidden is not touched again (Graffiti's letters are hidden most of the time)
					if set[1] or not worn.hid[i] then
						place(worn.decals[i], worn.undersides[i], layer, worn.piece, set[1], set[2], set[3], set[4], set[5], set[6], set[7], set[8])
						worn.hid[i] = not set[1]
					end
				end
			end
		end
	end
end

local function skinOf(model)
	if model.Name == mine and PlaneLooks.devSkin ~= nil then return Looks.item(PlaneLooks.devSkin) end
	return Looks.item(model:GetAttribute("Skin"))
end
PlaneLooks.skinOf = skinOf -- (RefoldShow prints its sheet with it)

-- The printed sheet a plane's pieces wear now: its skin's id, or nil (no skin, or a skin with no picture yet).
local function sheetOf(model)
	local skin = skinOf(model)
	return skin and skin.picture and skin.id or nil, skin
end

local function isTeamMark(part)
	return part:GetAttribute("TeamSticker") or part:GetAttribute("Region") == "sticker"
end
-- A part's condition (the plane's Conditions: body nose wings tail, "0312") swaps its pieces for bent copies, on this screen only,
-- like a skin's: the hit shape stays today's. Returns the piece's name with its condition ("wings-paper-L@0"), nil = as it is.
-- ponytail: a skinned plane keeps today's shape until the skin's own bent copies are made.
local SLOTS = { body = 1, nose = 2, wings = 3, tail = 4 }
-- A slow device (light mode) sees today's pieces on every flying plane, so conditions cost it nothing in the air; the menus' planes (fold)
-- still show them (Alan 2026-12-25: "whatever choice that prioritizes fps"; no slow phone to measure on, 2026-12-26).
local function bentName(model, part, name)
	if Root:GetAttribute("LightMode") and not model:GetAttribute("OnShow") then return nil end
	local digits, i = model:GetAttribute("Conditions"), SLOTS[string.match(part.Name, "^[^-]+")]
	return digits and i and not sheetOf(model) and name .. "@" .. string.sub(digits, i, i) or nil
end
-- Where a bent piece (or a sticker on one) sits, from where today's sits; nil key = the same place.
local function moved(key, plain, scale)
	local bent, lies = Bent.pieces[key], Bent.stickers[key]
	if bent then
		return CFrame.new(plain.CFrame:PointToObjectSpace(Vector3.new(table.unpack(bent.centre))) * scale)
	elseif lies then -- lifted and tilted as the paper under it
		local up, turn = Vector3.new(-lies[2], 1, -lies[3]).Unit, plain.CFrame.Rotation
		local axis = Vector3.yAxis:Cross(up)
		-- (Lying flat it has no axis to tilt about: "0 / 0" there took the whole plane off the screen, Creased Swept Wings 2026-12-26.)
		local tilt = axis.Magnitude > 1e-4 and CFrame.fromAxisAngle(axis.Unit, math.asin(math.min(axis.Magnitude, 1))) or CFrame.identity
		return turn:Inverse() * CFrame.new(0, lies[1] * scale, 0) * tilt * turn
	end
	return CFrame.identity
end
local function settle(model, part, key, plain)
	local was = part:GetAttribute("Bent")
	if was == key then return end
	local look = model:FindFirstChild("Appearance")
	local scale = (look and look:GetAttribute("Factor") or 1) * model:GetScale()
	if string.match(part.Name, "^wings") then scale *= model:GetAttribute("WingScale") or 1 end
	local to = part.CFrame * moved(was, plain, scale):Inverse() * moved(key, plain, scale)
	-- Never part.CFrame: on a welded piece that moves the whole plane.
	local x, y, z = to:ToOrientation()
	part.Position, part.Orientation = to.Position, Vector3.new(math.deg(x), math.deg(y), math.deg(z))
	if not part:GetAttribute("TeamSticker") and part:GetAttribute("Region") ~= "sticker" then
		local bent = Bent.pieces[key]
		part.Size = (bent and Vector3.new(table.unpack(bent.size)) or plain.Size) * scale
	end
	part:SetAttribute("Bent", key)
end
local function dressPart(model, part)
	if part:IsA("MeshPart") and part:GetAttribute("Look") then
		local skin=skinOf(model)
		AccessoryPrint.apply(part,skin,skin and SkinFit.shapes[skin.id])
	end
	if isTeamMark(part) then
		-- Death and winner scenes clone Transparency and reset LocalTransparencyModifier. Restore from the
		-- paint job's authored value, even when this is the first time we see a respawned or cloned marker.
		local bare = part:GetAttribute("BareStickerTransparency")
		if bare == nil then bare = if part:GetAttribute("TeamSticker") then 0 else 1 end
		part.Transparency = if skinOf(model) then 1 else bare
		local spot = string.match(part:GetAttribute("Spot") or part.Name, "^[^-]+%-(.+)$")
		local key = spot and bentName(model, part, spot)
		if not Bent.stickers[key] then key = nil end
		if part:GetAttribute("Bent") ~= key then settle(model, part, key, Root.Assets.AircraftPieces:FindFirstChild(spot, true)) end
		return true
	end
	local name = part:IsA("MeshPart") and string.match(part.Name, "^[^-]+%-(.+)$")
	local ids = name and Pieces[name]
	local tape = name and not ids and Bent.pieces[name .. "@0"] ~= nil -- (tape wears no skin, but it bends with the paper it is on)
	if not (ids or tape) then return true end
	local want, skin = sheetOf(model)
	if tape then want, skin = nil, nil end
	local pieces = Root:FindFirstChild("Assets") and Root.Assets:FindFirstChild("AircraftPieces")
	local plain = pieces and pieces:FindFirstChild(name, true)
	local key = bentName(model, part, name)
	local bent = key and plain and Bent.pieces[key]
	if not bent then key = nil end
	if part:GetAttribute("Skin") == want and part:GetAttribute("Bent") == key then return true end
	local mesh, face
	if want then
		mesh = once(meshes, name, function() return shaped(asset(ids.mesh)) end)
		-- Made ahead by tools/art/skin_looks.py: runtime-built looks need in-memory pictures (~4 MB each), too heavy.
		local made = Root:WaitForChild("Assets"):FindFirstChild("SkinLooks")
		face = made and made:FindFirstChild(want) and made[want]:FindFirstChild(name)
	else -- skin taken off: today's piece and its own (team-tinted) look
		face = plain and plain:FindFirstChildOfClass("SurfaceAppearance")
		mesh = plain and not bent and once(meshes, name .. " plain", function() return shaped(Content.fromUri(plain.MeshId)) end)
		-- A bent piece wears no paper picture: it would cover the crease shadows painted in the shape, and it is cheaper to
		-- draw without (looked the same from a nose's length away, 2026-12-25).
		if bent then
			mesh = once(meshes, key, function() return shaped(asset(bent.mesh)) end)
		end
	end
	-- The plane may have been rebuilt or re-skinned while the copy loaded.
	if not (mesh and part.Parent and (tape or face and (sheetOf(model)) == want)) then return false end
	if bent and bentName(model, part, name) ~= key then return false end
	local size = part.Size
	part:ApplyMesh(mesh)
	part.Size = size
	if plain then settle(model, part, key, plain) end
	for _, old in part:GetChildren() do if old:IsA("SurfaceAppearance") then old:Destroy() end end
	local look = not key and face and face:Clone() or nil
	if look then
		if not want then look.Color = part.Color end
		look:SetAttribute("SkinLook", true)
		look.Parent = part
	end
	part:SetAttribute("Skin", want)
	layersOn(part, name, want and skin or nil, look, model)
	return true
end

-- Your own planes in the menus wear your parts' conditions. PlaneLooks.upgrades: your profile's (MenuController sets it).
function PlaneLooks.fold(model, loadout)
	model:SetAttribute("OnShow", true)
	model:SetAttribute("Conditions", Upgrades.plane(loadout, PlaneLooks.upgrades))
	PlaneLooks.dress(model)
end

-- A Hangar photo is built once, with all of its plane parts already present. Finish fitting it before the caller
-- preloads the visible meshes and their cloned looks. Flying planes use the streaming path below.
function PlaneLooks.dressPreview(model, skinID)
	local appearance = model:FindFirstChild("Appearance")
	if not appearance or not model.Parent then return false end
	model:SetAttribute("Skin", skinID)
	local shape = SkinFit.shapes[skinID]
	if shape and not SkinShapes.wear(model, skinID) then return false end
	if not appearance.Parent then return false end
	local waitForParts = Instance.new("BindableEvent")
	local waiting, ok = 0, true
	for _, part in appearance:GetChildren() do
		if part:IsA("MeshPart") and (not part:GetAttribute("SkinHidden") or isTeamMark(part)) then
			-- PreloadAsync can fetch a MeshPart's texture. A SurfaceAppearance's processed PBR pack streams only
			-- while drawing. Give the photo's actual hull its matching base colour as well.
			if shape and shape.pictures and part.Name:match("^Skin%-") then
				part.TextureID = "rbxassetid://" .. shape.pictures.color
			end
			waiting += 1
			task.spawn(function()
				local ran, dressed = pcall(dressPart, model, part)
				if not ran or not dressed then ok = false end
				waiting -= 1
				if waiting == 0 then waitForParts:Fire() end
			end)
		end
	end
	if waiting > 0 then waitForParts.Event:Wait() end
	waitForParts:Destroy()
	return ok and appearance.Parent == model and model.Parent ~= nil
end

-- Shape skins (Legendary, Mythical: SkinShapes) go on once a burst of new parts has arrived, one fit at a time.
local busy = setmetatable({}, { __mode = "k" })
local function shape(model)
	if busy[model] then busy[model] = "again"; return end
	busy[model] = true
	task.spawn(function()
		repeat
			busy[model] = true
			task.wait(0.2)
			local skin = skinOf(model)
			if not (skin and SkinShapes.has(skin.id)) then
				SkinShapes.clear(model)
			elseif SkinShapes.wear(model, skin.id) then
				-- The moved booster's copies wear the sheet too, even when copied before their real part was dressed.
				for _, part in model.Appearance:GetChildren() do
					if string.match(part.Name, "^SkinBooster%-") then task.spawn(dressPart, model, part) end
				end
			end
			local appearance=model:FindFirstChild("Appearance")
			if appearance then
				for _,part in Aircraft.pieces(appearance) do
					if part:GetAttribute("Look") then task.spawn(dressPart,model,part) end
				end
			end
		until busy[model] ~= "again" or not model.Parent
		busy[model] = nil
	end)
end

function PlaneLooks.dress(model, fresh) -- fresh: the Appearance just put in (the old one may still be there)
	local appearance = fresh or model:FindFirstChild("Appearance")
	if not appearance then return end
	shape(model)
	for _, part in Aircraft.pieces(appearance) do task.spawn(dressPart, model, part) end
end

local heard = setmetatable({}, { __mode = "k" }) -- the looks already listened to
local function watch(model)
	local function appearance(child)
		if child.Name ~= "Appearance" then return end
		if heard[child] then -- back from far away (LightMode): dressed as it left, unless light mode has just ended
			if not Root:GetAttribute("LightMode") then PlaneLooks.dress(model, child) end
			return
		end
		heard[child] = true
		child.ChildAdded:Connect(function(part)
			if part:GetAttribute("SkinPiece") or part.Name == Aircraft.GROUP then return end -- a shape skin's own piece
			task.spawn(dressPart, model, part)
			local skin = skinOf(model)
			if skin and SkinShapes.has(skin.id) then shape(model) end
		end)
		-- A rebuilt piece can arrive before its own plain paint does. Skin already on by then: the late paint goes, or the
		-- two show through each other (a Lava plane with red and blue edges after a pit stop, 2026-12-19).
		child.DescendantAdded:Connect(function(late)
			if late:IsA("SurfaceAppearance") and not late:GetAttribute("SkinLook") and (late.Parent:GetAttribute("Skin") or late.Parent:GetAttribute("Bent")) then
				task.defer(late.Destroy, late)
			end
		end)
		PlaneLooks.dress(model, child)
	end
	model.ChildAdded:Connect(appearance)
	for _, what in { "Skin", "Conditions" } do model:GetAttributeChangedSignal(what):Connect(function() PlaneLooks.dress(model) end) end
	local current = model:FindFirstChild("Appearance")
	if current then appearance(current) end
end

function PlaneLooks.start()
	RunService.RenderStepped:Connect(move)
	local planes = workspace:WaitForChild("Planes")
	planes.ChildAdded:Connect(watch)
	for _, model in planes:GetChildren() do watch(model) end
	Root:GetAttributeChangedSignal("LightMode"):Connect(function()
		for _, model in planes:GetChildren() do PlaneLooks.dress(model) end
	end)
end

-- Studio dev button: wear a skin on your own plane without owning it (DevTools also tells the server, for hit shapes).
function PlaneLooks.setDevSkin(id)
	PlaneLooks.devSkin = id
	local plane = workspace:FindFirstChild("Planes") and workspace.Planes:FindFirstChild(mine)
	if plane then PlaneLooks.dress(plane) end
end

return PlaneLooks
