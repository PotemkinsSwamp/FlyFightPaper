-- A plane's photo: the desk menu's photo piece with the plane itself in its sky-blue area, as a real 3D model in its
-- own skin. Used by the desk's Pit stop sheet (DeskHangar) and by WearPicker (which loadouts a prize goes on).
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
local Aircraft = require(Root.Shared.Aircraft)
local PlaneLooks = require(script.Parent.PlaneLooks)
local PlanePhoto = {}

-- A camera framing a model in a ViewportFrame like the Hangar's cubbies: from above and behind, nose away and a
-- little to the side. room: camera distance as a share of "whole model just fits" (smaller = bigger plane).
-- tilt: the photo's turn in degrees; the camera rolls with it (a ViewportFrame itself can't turn).
local function frame(view, model, room, tilt)
	local camera = Instance.new("Camera")
	camera.FieldOfView, camera.Parent, view.CurrentCamera = 40, view, camera
	local box, size = model:GetBoundingBox()
	local distance = math.max(size.X, size.Z) / 2 * 1.1 / math.sin(math.rad(20)) * room
	camera.CFrame = CFrame.new(box.Position) * CFrame.Angles(0, 0.5, 0) * CFrame.Angles(-0.6, 0, 0) * CFrame.new(0, 0, distance)
		* CFrame.Angles(0, 0, math.rad(tilt))
end

function PlanePhoto.viewport(parent, name, x, y, w, h)
	local view = Instance.new("ViewportFrame")
	view.Name, view.BackgroundTransparency = name, 1
	view.Position, view.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	view.Ambient, view.LightColor, view.LightDirection = Color3.fromRGB(140, 140, 150), Color3.fromRGB(255, 250, 235), Vector3.new(-0.6, -1, -0.4)
	view.Parent = parent
	return view
end

-- A fresh copy of a build's 3D plane in a view (the old one goes), wearing `skin` (each plane's own, like the
-- Hangar's pegboard).
function PlanePhoto.show(view, loadout, room, tilt, skin)
	view:ClearAllChildren()
	local world = Instance.new("WorldModel")
	world.Parent = view
	local model = Instance.new("Model")
	model.Parent = world
	if Aircraft.build(model, loadout, Catalog, true) then frame(view, model, room, tilt) end
	if skin and skin ~= "" then model:SetAttribute("Skin", skin) end
	PlaneLooks.fold(model, loadout)
end

-- A build's plane on its own, in `skin`, for a kid's hand (the Emotes page, a duel's winners). Nil when it cannot be built.
function PlanePhoto.copy(loadout, skin)
	local model = Instance.new("Model")
	local ok, built = pcall(Aircraft.build, model, loadout, Catalog, true)
	if not ok or not built then model:Destroy(); return nil end
	if skin and skin ~= "" then model:SetAttribute("Skin", skin) end
	pcall(PlaneLooks.fold, model, loadout)
	-- Its front is where a flying plane's is (that one's Root). Left to Roblox, a model with no main part takes a
	-- piece's own turn, half a circle round: every emote flew it tail first (Alan 2026-11-25, Test Flight).
	model.WorldPivot = CFrame.identity
	return model
end

-- The photo piece's sky-blue picture area, as shares of the piece (measured on assets/ui/deskmenu/ready/photo.png).
PlanePhoto.BLUE = { 41 / 464, 50 / 384, 422 / 464, 306 / 384 }
PlanePhoto.RATIO = 384 / 464

return PlanePhoto
