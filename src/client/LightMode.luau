-- Light mode (Alan 2026-12-22 and 23, docs/decisions/2026-12-22-weak-devices-may-look-plainer.md): what a slow device sees instead
-- of the full room, on its own screen only. Settings > Screen > Graphics quality: Low is light mode, Medium and High never are, and Auto
-- (everybody's, Alan 2026-12-24: "It shouldn't have to load in for them ... automatically. Like from the start") decides by itself:
--  before the first flight, by how long this device takes over a small sum (Light.weak: Roblox doesn't tell a game what it runs on, and a
--   slow phone is held up by its processor: docs/decisions/2026-12-22-weak-devices-may-look-plainer.md);
--  in the air, when the middle frame of six seconds is slower than 50 a second. It then stays on for the visit, through room moves too.
-- Dev > Room > "Light mode" decides instead, once pressed.
--  The room: the uploaded plain copy (config/light-town.json) shows. The town's own pieces move to a hidden world that is never drawn
--   (Rooms.hidden): planes still crash into the very same ones. Only making them invisible left 13% of a frame behind (2026-12-30,
--   docs/playtests/2026-12-30-what-slows-the-slow-phones.md). What is more than a painted piece is made invisible where it stands.
--   The winners' scene keeps it too, with the real desks and kids (Light.scene).
--  A pupil's desk (with its chair, hangar, runway and ring) is its own piece: the real one within DESK_NEAR studs, where the launch
--   throw opens the hangar's doors and planes land; the copy's from further off, where Roblox may not draw the real one.
--  Planes: within NEAR studs of the camera each is whole, skin, trail and moving parts (Alan: "if they're close to them, they need to be
--   able to see their trails and their skin"). Further off its drawn parts are taken out and one uploaded shape flies in its place, in
--   the skin's main colour, wearing the outline: Roblox draws that from 1,000 studs and more even at its lowest level, a real plane to 500.
--  Decoration further off than REST stands still (InView.reach).
--  What was still drawn whole (counted 2026-12-26: up to 860,000 triangles, the copy only 100,000 of them): big decoration has Roblox's own
--   simplest shape (SIMPLE), a far kid only body, hair and one hat (KID), a far pilot's hangar no furniture (HangarWalls), planes no outline
--   (FlightHUD: the far shape wears its side's colour), and lamps that light nothing are off.
-- The room alone, for whoever set Roblox's graphics by hand to about the middle or lower (Alan 2026-12-23: "half of the world's not going to
-- be rendered in"): Roblox then stops drawing what is 1,500 studs off, and the room is 2,000 across. The copy is drawn whole from anywhere.
-- Shadows, planes and trails stay as they are. On Automatic the level can't be read, so nothing changes there.
-- Others read Root's LightMode and a plane's Far (both set on this client only).
local AssetService = game:GetService("AssetService")
local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Config = require(Root:WaitForChild("Generated"):WaitForChild("LightTown"))
local Aircraft = require(Root.Shared.Aircraft)
local InView = require(Root.Shared.InView)
local Rooms = require(Root.Shared.Rooms)
local Options = require(script.Parent.Options)
local TeleportService = game:GetService("TeleportService")

local SLOW = 1 / 50 -- seconds a frame: Alan's bar ("the nose is not a problem if the frames stay above 50")
local SETTLE, WINDOW, WINDOWS = 1, 3, 2 -- seconds after take-off left out; seconds a look lasts; this many slow looks in a row switch it on
-- Milliseconds over the sum (`work`), the best of TRIES: a phone or tablet slower than this starts in light mode (a PC only once it is slow in the air: 21 of 26 were not). A fast PC takes 0.75 (Alan's in Play,
-- 2026-12-24); this is 2.3 times that, about an iPhone XR by published one-core scores (an iPhone 11 is 1.9 times slower, a cheap Android 7).
-- ponytail: worked out, not measured on phones; the match record keeps every player's (light.cpu), so move it once those are in.
local WEAK, TRIES = 1.75, 15
local NEAR, SLACK = 300, 40 -- studs from the camera; a plane that is whole stays whole this much further, so it never flickers at the edge
local REST = 300
local SIDE = 0.65 -- how much of its side's colour a far plane wears
local SIGN = 300 -- a board or sign in the room is written only this near
local BOARD = 450 -- the leaderboard: its own writing this near, the copy's far version beyond (Roblox stops drawing the real one at about 500)
-- The builder's rule (tools/studio/light_town.lua): what the copy shows, or is too small to miss. These stay real: they move.
local MOVES = { ["floor-fan-blades"] = true, Seconds = true, Minutes = true, Hours = true, MonorailTrain = true }
local DESK = { ["school-desk"] = true, ["school-chair"] = true, ["desk-hangar"] = true, ["desk-runway-droop"] = true,
	["landing-ring"] = true, ["runway-light"] = true, ["runway-light-tip"] = true }
local DESK_NEAR = 400
-- The vents above the ceiling: the copy ends at CEILING (light_town.lua `sort`), so what reaches higher stays real (Alan 2026-12-24: "You can
-- see outside the map ... run into a wall that you can't see"). Only the walls' rivets and creases go: most of the pieces up there.
local CEILING = 640
local TRIM = { Rivet = true, DuctCrease = true }
-- Decoration the copy doesn't have, with thousands of triangles each: these stand-ins take a tenth to a quarter. A planet is five balls, one
-- in another, four of them see-through: the ground and one of clouds are enough.
local SIMPLE = { FloorPlant1 = true, FloorPlant2 = true, Earth = true, PlanetSkin2 = true, PlanetSkin3 = true, Globe = true, Jupiter = true }
local SHELL = { Clouds2 = true, Atmosphere1 = true, Atmosphere2 = true }
local KID = 300 -- a kid further off than this wears only these, and its biggest hat (600 studs and every hat and back until 2026-12-30)
local WORN = { [Enum.AccessoryType.Hair] = true, [Enum.AccessoryType.Unknown] = true }
local REAL = {}
for _, id in Config.real do REAL[tostring(id)] = true end

local Light = {}
local byHand = false -- the Dev button decided: the game no longer does
local weak = false -- this device is slow: by the sum, or found so in the air
local seen = { [false] = { frames = 0, secs = 0, worst = 0 }, [true] = { frames = 0, secs = 0, worst = 0 } } -- flying: before it was found slow, and after (light mode on)
local on = false -- light mode is wanted
local short = false -- the player's own graphics setting doesn't draw the whole room: the copy, without the rest of light mode
local ending = false -- the winners' scene is up
local copy, board -- the copy's folder, and the leaderboard's far writing in it
local shown = false -- the copy stands in for the room now
local working = false
local hidden = {} -- every piece and picture this module hid
local away = {} -- { piece, where it belongs }: the town's pieces that are in the hidden world
local signs = {} -- sign -> how far it was written before
local simpler = {} -- the real decoration the stand-ins take the place of
local boards = {} -- the leaderboard's own signs: BoardDetail switches them on and off, so they are only told how far to show
local desks = {} -- { part = the copy's desk, at = where, kit = the real pieces there, away = the copy's shows }
local footShadows
local lamps = {} -- lamps this module put out
local kids = {} -- a seated kid -> { at = where, away = plain now, small = the pieces it then goes without }
local far, spare = {}, {} -- plane -> { look = its drawn parts, shadow = its hull's (HullMotion), part = the shape in its place }; shapes not in use
local stand, folder

-- Are these frames (seconds each) too slow? By the middle one, so a stutter while something loads does not count.
function Light.slow(times)
	local sorted = table.clone(times)
	table.sort(sorted)
	return #sorted > 0 and sorted[(#sorted + 1) // 2] > SLOW
end

-- The sum: plain script work, as the game's own is. The best of a few tries, one a frame, so what else is loading doesn't count.
local function work()
	local list, x = table.create(256, 1), 0
	for i = 1, 40000 do
		local k = i % 256 + 1
		x += list[k] * 1.0001
		list[k] = x % 7
	end
	return x
end
local function measure()
	local best = math.huge
	for _ = 1, TRIES do
		local from = os.clock()
		work()
		best = math.min(best, (os.clock() - from) * 1000)
		task.wait()
	end
	return best
end
function Light.weak(ms) return ms > WEAK end
function Light.took() return Root:GetAttribute("DeviceMs") or 0 end
-- Light mode on? `choice`: the Graphics quality picked, `slow`: this is a slow device.
function Light.wanted(choice, slow) return choice == "Low" or choice == "Auto" and slow end

-- Does Roblox stop drawing before the far wall at this SavedQualityLevel (0 Automatic, 1 to 10 by hand)? Measured in Studio 2026-12-23: its inner
-- levels up to 12 of 21 draw 1,500 studs, 13 over 2,100, 14 and up everything.
-- ponytail: the slider's 6 is taken as inner level 12 or 13; ask for the drawing distance instead if Roblox ever tells it.
function Light.short(level) return level >= 1 and level <= 6 end

-- Is a plane (or what turns plain at `near` studs) this far off drawn plain? `was`: it already is.
function Light.far(distance, was, near) return distance > (near or NEAR) + (if was then 0 else SLACK) end

-- Does the copy show this piece of the room?
function Light.covers(d)
	if not d:IsA("BasePart") or MOVES[d.Name] or DESK[d.Name] or d:IsA("PartOperation") then return false end
	if d.Transparency >= 0.6 then return false end
	if d:IsA("MeshPart") then return not REAL[string.match(d.MeshId, "%d+") or ""] end
	local drawn = d:FindFirstChildWhichIsA("DataModelMesh")
	return not (drawn and drawn:IsA("FileMesh") and drawn.MeshId ~= "")
end

-- Is this piece of the vents above what the copy shows?
function Light.aloft(d)
	if TRIM[d.Name] then return false end
	local half = d.Size / 2
	local reach = math.abs(d.CFrame.RightVector.Y) * half.X + math.abs(d.CFrame.UpVector.Y) * half.Y + math.abs(d.CFrame.LookVector.Y) * half.Z
	return d.Position.Y + reach > CEILING
end

local function load(id, name, picture, simple)
	local part = AssetService:CreateMeshPartAsync(Content.fromUri(if simple then id else "rbxassetid://" .. id),
		{ CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = if simple then Enum.RenderFidelity.Performance else Enum.RenderFidelity.Precise })
	part.Name, part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = name, true, false, false, false, false
	part.Material, part.Color = Enum.Material.SmoothPlastic, Color3.new(1, 1, 1)
	if picture then part.TextureID = "rbxassetid://" .. picture end
	return part
end

-- The copy, loaded once, the first time it is needed. False if a piece won't come: then the real room stays.
local function build()
	if copy then return true end
	local made, left, failed, plain = {}, #Config.pieces, nil, {}
	for i, piece in Config.pieces do
		task.spawn(function()
			local ok, part = pcall(load, piece.mesh, piece.name, piece.picture)
			if ok then
				part.Size = Vector3.new(table.unpack(piece.size))
				part.CFrame = CFrame.new(table.unpack(piece.at)) * CFrame.Angles(0, math.rad(piece.turn), 0)
				made[i] = part
			else failed = part end
			left -= 1
		end)
	end
	local tables = {}
	for _, kind in Config.desks do
		left += 1
		task.spawn(function()
			local ok, part = pcall(load, kind.mesh, "desk")
			if ok then
				part.Size = Vector3.new(table.unpack(kind.size))
				for i, spot in kind.spots do -- { x, y, z, degrees about Y }; its box is turned another 45 (light_town.lua)
					local one = if i == 1 then part else part:Clone()
					one.CFrame = CFrame.new(spot[1], spot[2], spot[3]) * CFrame.Angles(0, math.rad(spot[4] + 45), 0)
					table.insert(tables, { part = one, at = one.Position, kit = {}, away = true })
				end
			else failed = part end
			left -= 1
		end)
	end
	for _, thing in workspace.Arena.ClassroomDecor:GetChildren() do
		if not SIMPLE[thing.Name] then continue end
		local own = thing:GetDescendants()
		table.insert(own, thing)
		for _, d in own do
			if not d:IsA("MeshPart") or d.Transparency >= 1 or Light.covers(d) then continue end
			if SHELL[d.Name] then table.insert(simpler, d); continue end
			left += 1
			task.spawn(function()
				local ok, part = pcall(load, d.MeshId, d.Name, nil, true)
				if ok then -- (one that won't come: the real one just stays)
					part.Size, part.CFrame, part.Color, part.Material, part.TextureID = d.Size, d.CFrame, d.Color, d.Material, d.TextureID
					part.Transparency, part.Reflectance = d.Transparency, d.Reflectance
					for _, child in d:GetChildren() do if child:IsA("SurfaceAppearance") or child:IsA("Decal") then child:Clone().Parent = part end end
					table.insert(simpler, d); table.insert(plain, part)
				end
				left -= 1
			end)
		end
	end
	while left > 0 do task.wait() end
	if failed then warn("LightMode: the plain room didn't load: " .. tostring(failed)); return false end
	ContentProvider:PreloadAsync(made)
	copy = Instance.new("Folder")
	copy.Name = "LightTown"
	for _, part in made do
		if part.Name == "board" then board = part end
		part.Parent = copy
	end
	for _, part in plain do part.Parent = copy end
	desks = tables
	for _, desk in desks do desk.part.Parent = copy end
	return true
end

local function hide(item)
	if item.LocalTransparencyModifier >= 1 then return end
	item.LocalTransparencyModifier = 1
	table.insert(hidden, item)
end
local function hideWhole(d)
	hide(d)
	for _, child in d:GetChildren() do if child:IsA("Decal") then hide(child) end end -- (a hidden piece's pictures still show)
end
-- May this piece of the town go to the hidden world? Not if it holds a lamp, a sign, a sound or another piece.
function Light.moves(d)
	for _, own in d:GetDescendants() do
		if not (own:IsA("Decal") or own:IsA("SurfaceAppearance") or own:IsA("DataModelMesh") or own:IsA("SelectionBox")) then return false end
	end
	return true
end
local function hidePiece(d)
	if d.Parent == Rooms.hidden or not Light.covers(d) then return end
	local vents = workspace.Arena:FindFirstChild("Ducts")
	if vents and d:IsDescendantOf(vents) and Light.aloft(d) then return end
	hideWhole(d)
end
-- In the menu or at the desk: a long frame there costs nobody a crash.
local function resting()
	local plane = workspace.Planes:FindFirstChild(tostring(Players.LocalPlayer.UserId))
	return not plane or plane:GetAttribute("State") == "DESK"
end
local function lists() -- what the builder read, and the schoolyard: the copy has a hedge outside the windows instead
	local arena, rug = workspace.Arena, workspace:FindFirstChild("CityRug")
	local all = { arena:GetChildren() }
	for name, whole in { CityToys = false, ClassroomDecor = true, Ducts = true, Schoolyard = true } do
		local place = arena:FindFirstChild(name)
		if place then table.insert(all, if whole then place:GetDescendants() else place:GetChildren()) end
	end
	if rug then table.insert(all, rug:GetDescendants()) end
	return all
end

local function writeBoard(eye) -- the leaderboard far off: the copy's plain version
	local face
	for _, board in CollectionService:GetTagged("ChalkLeaderboard") do if board:IsDescendantOf(workspace.Arena) then face = board end end -- (a small map has one too)
	local away = shown and not ending and face ~= nil and (face.Position - eye).Magnitude > BOARD
	if board then board.LocalTransparencyModifier = if away then 0 else 1 end
	for _, gui in boards do gui.MaxDistance = if away then 0.01 else 0 end
end

-- A kid far off goes without the small things it wears.
local function setKid(kid, away)
	kid.away = away
	for _, piece in kid.small do piece.LocalTransparencyModifier = if away then 1 else 0 end
end
local function wholeKids()
	for _, kid in kids do setKid(kid, false) end
	table.clear(kids)
end
local function dressKids(eye)
	for _, model in Rooms.kids() do
		if kids[model] or not model:GetAttribute("SeatedPoseLoaded") then continue end
		local kid = { at = model:GetPivot().Position, away = false, small = {} }
		for _, item in model:GetChildren() do
			local handle = item:IsA("Accessory") and not WORN[item.AccessoryType] and item:FindFirstChild("Handle")
			if handle then table.insert(kid.small, handle) end
		end
		local hat, at = 0, nil
		for i, handle in kid.small do
			if handle.Parent.AccessoryType == Enum.AccessoryType.Hat and handle.Size.Magnitude > hat then hat, at = handle.Size.Magnitude, i end
		end
		if at then table.remove(kid.small, at) end
		kids[model] = kid
	end
	for model, kid in kids do
		if not model.Parent then kids[model] = nil; continue end
		local away = Light.far((kid.at - eye).Magnitude, kid.away, KID)
		if away ~= kid.away then setKid(kid, away) end
	end
end

local function setDesk(desk, away)
	desk.away = away
	desk.part.LocalTransparencyModifier = if away then 0 else 1
	for _, piece in desk.kit do piece.LocalTransparencyModifier = if away then 1 else 0 end
end

-- 23,000 pieces at once freeze the picture (0.18 s on Alan's PC, 2026-12-23; Roblox's own work after it is three times ours), so a
-- small share of every frame goes to it. `still`: go on? Returns false when it was called off.
local function sweep(list, each, still)
	local from, slice = os.clock(), 0
	for _, d in list do
		each(d)
		if os.clock() - from > slice then
			slice = RunService.Heartbeat:Wait() * (if resting() then 0.3 else 0.08)
			from = os.clock()
			if still and not still() then return false end
		end
	end
	return true
end
local function wanted() return on or short end

-- The town's pieces go to the hidden world, once the copy stands; until then they are only invisible. One leaving costs up to 0.4 ms on Alan's PC
-- (Roblox keeps a list of what must always stay loaded; 3 s for all of it), so they go a few a frame and only while the player rests: what is
-- left when the plane flies off goes at the next desk. Never all at once (0.3 s), never by changing ModelStreamingMode (Roblox forbids it here).
local stowed, stowing = false, false
local function stow()
	stowing = true
	local done = true
	for _, place in { workspace:FindFirstChild("CityRug"), workspace.Arena:FindFirstChild("CityToys") } do
		done = done and sweep(place:GetChildren(), function(d)
			if d.Parent ~= place or not Light.covers(d) or not Light.moves(d) then return end
			table.insert(away, { d, place })
			d.Parent = Rooms.hidden
			Rooms.moved += 1
		end, function() return shown and wanted() and resting() end)
	end
	stowed, stowing = done, false
end
local function sign(gui)
	if not gui:IsA("SurfaceGui") then return end
	if string.match(gui.Name, "^TopPilots") then table.insert(boards, gui)
	elseif gui.MaxDistance == 0 or gui.MaxDistance > SIGN then signs[gui] = gui.MaxDistance; gui.MaxDistance = SIGN end
end

local function showLight() -- the copy stands first, so nothing is ever missing
	copy.Parent = workspace
	shown = true
	for _, desk in desks do table.clear(desk.kit) end
	for _, d in workspace.Arena.CityToys:GetChildren() do
		if not DESK[d.Name] then continue end
		local nearest
		for _, desk in desks do
			if not nearest or (desk.at - d.Position).Magnitude < (nearest.at - d.Position).Magnitude then nearest = desk end
		end
		table.insert(nearest.kit, d)
	end
	for _, desk in desks do setDesk(desk, false) end -- (step picks the far ones)
	sweep(simpler, hideWhole)
	for _, holder in workspace.Arena:GetChildren() do
		if holder.Name ~= "CeilingLight" and holder.Name ~= "ClassroomDecor" then continue end
		for _, d in holder:GetDescendants() do if d:IsA("Light") and d.Enabled then d.Enabled = false; table.insert(lamps, d) end end
	end
	for _, list in lists() do if not sweep(list, hidePiece, wanted) then return end end
	for _, place in { workspace.Arena, Players.LocalPlayer:FindFirstChild("PlayerGui") } do
		if not sweep(place:GetDescendants(), sign, wanted) then return end
	end
	footShadows = workspace:FindFirstChild("MatchLook") -- RoomLook's 240 soft strips at the foot of the buildings
	if footShadows then footShadows.Parent = nil end
end
local function showReal() -- and the copy goes last
	shown = false
	if footShadows then footShadows.Parent, footShadows = workspace, nil end
	for _, desk in desks do setDesk(desk, false) end
	for _, lamp in lamps do lamp.Enabled = true end
	table.clear(lamps)
	for gui, was in signs do gui.MaxDistance = was end
	writeBoard(Vector3.zero)
	table.clear(signs); table.clear(boards)
	sweep(away, function(gone) if gone[1].Parent == Rooms.hidden then gone[1].Parent = gone[2] end end)
	table.clear(away)
	Rooms.moved, stowed = 0, false
	sweep(hidden, function(item) item.LocalTransparencyModifier = 0 end)
	table.clear(hidden)
	copy.Parent = nil
end
local function room()
	if working then return end -- (the one at work looks again when it is done)
	working = true
	while shown ~= wanted() do
		if shown then showReal() elseif not build() then break elseif wanted() then showLight() end
	end
	working = false
end

-- The winners' scene: the plain town stays (Alan 2026-12-30: "it's not really necessary that the real town comes back"), but every desk and kid is
-- the real one, for the scene moves and hides them itself. The winners are never plain.
function Light.scene(up)
	ending = up
	wholeKids()
	if shown then for _, desk in desks do setDesk(desk, false) end end
end

local function colourOf(model)
	local rgb = Config.colours[model:GetAttribute("Skin") or ""]
	return if rgb then Color3.fromRGB(table.unpack(rgb)) else Aircraft.colours(model:GetAttribute("Team"), "wings-L").paper
end

-- A plane is whole again: before it dies, is thrown or is at its desk, and when it comes near.
function Light.whole(model)
	local f = far[model]
	if not f then return end
	far[model] = nil
	model:SetAttribute("Far", nil)
	f.part.Parent = nil
	table.insert(spare, f.part)
	-- (a plane folded anew in the air, Gold Rush: what was put aside is gone for good, the new look is in the model)
	pcall(function() f.look.Parent = model end)
	if f.shadow then pcall(function() f.shadow.Parent = model end) end
end

local parts, frames, kidsAt = {}, {}, 0
local function step()
	if shown and not stowed and not stowing and not working and resting() then task.spawn(stow) end
	local eye, me = workspace.CurrentCamera.CFrame.Position, tostring(Players.LocalPlayer.UserId)
	table.clear(parts); table.clear(frames)
	for _, model in workspace.Planes:GetChildren() do
		local body, f = model:FindFirstChild("Root"), far[model]
		local plain = on and stand and body and model.Name ~= me and model:GetAttribute("State") == "FLYING" and not model:GetAttribute("InHand")
			and Light.far((body.Position - eye).Magnitude, f ~= nil)
		if not plain then
			Light.whole(model)
			continue
		end
		if not f then
			local look = model:FindFirstChild("Appearance")
			if not look or require(script.Parent.PlaneDeaths).dying(model) then continue end
			f = { look = look, shadow = model:FindFirstChild("SkinShadow"), part = table.remove(spare) or stand:Clone() }
			far[model] = f
			look.Parent = nil
			if f.shadow then f.shadow.Parent = nil end
			model:SetAttribute("Far", true) -- (PlaneTrails: no trail)
			f.paper, f.part.Parent = colourOf(model), folder
		end
		local fresh = model:FindFirstChild("Appearance") -- folded anew while it was far
		if fresh then
			if f.shadow then f.shadow:Destroy() end
			f.look, f.shadow, f.paper = fresh, nil, colourOf(model)
			fresh.Parent = nil
		end
		-- (no outline here: the shape itself says whose side it is on, in the outline's colour)
		local side = model:GetAttribute("Side") -- (FlightHUD)
		local colour = if side then f.paper:Lerp(side, SIDE) else f.paper
		if f.part.Color ~= colour then f.part.Color = colour end
		table.insert(parts, f.part); table.insert(frames, body.CFrame)
	end
	if #parts > 0 then workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged) end
	if os.clock() - kidsAt < 0.25 then return end -- (what stands still is looked at four times a second)
	kidsAt = os.clock()
	if on and not ending then dressKids(eye) end
	if shown then
		writeBoard(eye)
		for _, desk in if ending then {} else desks do
			local away = Light.far((desk.at - eye).Magnitude, desk.away, DESK_NEAR)
			if away ~= desk.away then setDesk(desk, away) end
		end
	end
end

function Light.on() return on end
function Light.set(wanted)
	if wanted == on then return end
	on = wanted
	Root:SetAttribute("LightMode", on or nil)
	Options.light(on)
	InView.reach = if on then REST else math.huge
	task.spawn(room)
	if on and not stand then
		task.spawn(function()
			local ok, made = pcall(load, Config.plane.mesh, "FarPlane")
			if ok then stand = made else warn("LightMode: the far plane didn't load: " .. tostring(made)) end
		end)
	end
	if not on then -- (every plane and kid whole again)
		step()
		wholeKids()
	end
end

-- Frames a second while flying so far (nil: hardly flown) and the longest frame in ms, with light mode off or on.
function Light.rate(lit)
	local s = seen[lit]
	if s.secs < 2 then return nil, 0 end
	return s.frames / s.secs, s.worst * 1000
end
function Light.readout()
	local function say(lit)
		local rate, worst = Light.rate(lit)
		return if rate then ("%.0f (longest %.0f ms)"):format(rate, worst) else "-"
	end
	return "Frames, off: " .. say(false) .. ", on: " .. say(true) .. (", sum %.1f ms"):format(Light.took())
end

local function decide()
	if not byHand then Light.set(Light.wanted(Root:GetAttribute("Graphics") or "Auto", weak)) end
end

-- Watches the player's own flying, and only that: menus and loading say little about a match.
local function sense()
	local times, sum, slow, since, away = {}, 0, 0, 0, false
	local input = game:GetService("UserInputService")
	input.WindowFocusReleased:Connect(function() away = true end) -- (a window at the back may be drawn slowly on a fast PC)
	input.WindowFocused:Connect(function() away = false end)
	local me = tostring(Players.LocalPlayer.UserId)
	RunService.RenderStepped:Connect(function(dt)
		local plane = workspace.Planes:FindFirstChild(me)
		if away or not plane or plane:GetAttribute("State") ~= "FLYING" then since = 0; return end
		since += dt
		if since < SETTLE then return end
		local s = seen[on]
		s.frames += 1; s.secs += dt; s.worst = math.max(s.worst, dt)
		if on or weak or byHand then return end
		table.insert(times, dt); sum += dt
		if sum < WINDOW then return end
		slow = if Light.slow(times) then slow + 1 else 0
		table.clear(times); sum = 0
		if slow < WINDOWS then return end
		slow = 0
		weak = true
		pcall(TeleportService.SetTeleportSetting, TeleportService, "SlowDevice", true) -- (the next room starts in light mode)
		decide()
	end)
end

function Light.start()
	sense()
	task.spawn(function()
		local _, known = pcall(TeleportService.GetTeleportSetting, TeleportService, "SlowDevice")
		local took = measure()
		Root:SetAttribute("DeviceMs", took)
		weak = weak or known == true or game:GetService("UserInputService").TouchEnabled and Light.weak(took)
			or RunService:IsStudio() and workspace:GetAttribute("DevSlow") == true -- (a test of a slow phone)
		decide()
	end)
	Root:GetAttributeChangedSignal("Graphics"):Connect(decide)
	folder = Instance.new("Folder")
	folder.Name, folder.Parent = "FarPlanes", workspace
	RunService.RenderStepped:Connect(function() if on or shown then step() end end)
	workspace:WaitForChild("Planes").ChildRemoved:Connect(Light.whole)
	local player = Players.LocalPlayer -- (the Dev button; a Studio test sets it too)
	player:GetAttributeChangedSignal("DevLight"):Connect(function()
		byHand = player:GetAttribute("DevLight") ~= nil
		Light.set(player:GetAttribute("DevLight") == true)
	end)
	-- The graphics set by hand (Studio: the player attribute DevGraphics stands in for the slider).
	local options = UserSettings():GetService("UserGameSettings")
	local function look()
		local level = RunService:IsStudio() and player:GetAttribute("DevGraphics") or options.SavedQualityLevel.Value
		short = Light.short(level) and player:GetAttribute("ClassroomLoaded") == true
		task.spawn(room)
	end
	options:GetPropertyChangedSignal("SavedQualityLevel"):Connect(look)
	for _, name in { "ClassroomLoaded", "DevGraphics" } do player:GetAttributeChangedSignal(name):Connect(look) end
	look()
	-- Pieces that arrive late.
	local function late(d) task.defer(function() if shown and d:IsA("BasePart") and d:IsDescendantOf(workspace) then hidePiece(d) end end) end -- (nothing moves while it is only just being put in)
	for _, name in { "CityToys", "ClassroomDecor", "Ducts", "Schoolyard" } do
		local place = workspace.Arena:FindFirstChild(name)
		if place then place.DescendantAdded:Connect(function(d) if name ~= "CityToys" or d.Parent == place then late(d) end end) end
	end
end

return Light
