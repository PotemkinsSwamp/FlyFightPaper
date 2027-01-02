-- Puts the 0.5 modes' uploaded models into the open place (Edit, plugin rights): ReplicatedStorage.FlyFightPaper.Assets, as DayParts and BlimpParts
-- (the server puts away whatever else lies beside Assets).
-- The upload records are in assets/models/day-modes/upload; sizes and places from assets/models/blimp/parts.json. Run it again to replace them.
local V, Root = Vector3.new, game.ReplicatedStorage.FlyFightPaper.Assets
local Insert, turned = game:GetService("InsertService"), CFrame.Angles(0, math.pi, 0) -- (FBX comes in turned round)
local PARTS = { plate1={V(-40.220558,45.923241,-81.0),V(43.004192,45.601837,176.799988)}, plate2={V(-37.986893,51.661507,76.199997),V(42.530334,36.165325,142.0)}, plate3={V(-46.9328,-43.542007,-83.099998),V(34.011395,39.081947,135.800003)}, plate4={V(-45.565994,-42.993752,68.064995),V(35.867588,40.092861,143.729996)}, plate5={V(40.220558,45.923241,-81.0),V(43.004192,45.601837,176.799988)}, plate6={V(37.986893,51.661507,76.199997),V(42.530334,36.165325,142.0)}, plate7={V(46.9328,-43.542007,-83.099998),V(34.011395,39.081947,135.800003)}, plate8={V(45.565994,-42.993752,68.064995),V(35.867588,40.092861,143.729996)}, frame={V(0.0,3.130219,-4.429996),V(117.684433,122.358536,264.160004)}, shell={V(0.0,0.81102,-13.0),V(134.0,136.930664,374.0)}, balloon={V(0.0,0.708326,-13.0),V(123.599998,126.570328,368.0)}, burst={V(-1.312477,-41.883926,-18.67202),V(85.347206,35.767849,240.647598)}, fins={V(0.0,24.5,155.5),V(4.2,143.0,89.0)}, light_plate1={V(-40.433956,46.173374,-82.445),V(42.900169,46.259544,173.389999)}, light_plate2={V(-38.402718,52.298286,76.394997),V(42.788834,36.439892,140.049988)}, light_plate3={V(-47.285294,-44.064796,-84.010002),V(34.3941,39.059422,132.680008)}, light_plate4={V(-45.999527,-43.47065,69.299995),V(36.168865,40.209988,141.259995)}, light_plate5={V(40.433956,46.173374,-82.445),V(42.900169,46.259544,173.389999)}, light_plate6={V(38.402718,52.298286,76.394997),V(42.788834,36.439892,140.049988)}, light_plate7={V(47.285294,-44.064796,-84.010002),V(34.3941,39.059422,132.680008)}, light_plate8={V(45.999527,-43.47065,69.299995),V(36.168865,40.209988,141.259995)}, light_shell={V(0.0,14.128342,-0.0),V(134.0,163.743317,400.0)}, mountFoot={V(-75.304947,-19.32,-108.0),V(46.0,17.360001,52.0)}, mountRoll={V(-80.304947,-9.2,-108.0),V(23.270004,5.39,21.5)}, mountFork={V(-80.304947,0.9,-108.0),V(5.100006,16.549999,21.519989)}, mountHolder={V(-80.304947,7.5,-108.0),V(13.189995,18.489998,15.0)}, motor={V(0.0,46.430229,168.1203),V(26.2376,31.039543,62.759415)}, prop={V(0.0,52.0,200.0),V(22.410198,52.099854,6.924988)} }
local function load(id, name)
	local old = Root:FindFirstChild(name)
	if old then old:Destroy() end
	local from, folder = Insert:LoadAsset(id), Instance.new("Folder")
	folder.Name = name
	for _, part in from:GetDescendants() do
		if part:IsA("MeshPart") then
			part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
			part.Material, part.Color, part.CollisionFidelity = Enum.Material.SmoothPlastic, Color3.new(1, 1, 1), Enum.CollisionFidelity.Box
			part.Parent = folder
		end
	end
	from:Destroy()
	folder.Parent = Root
	return folder
end
local day = load(71939496031708, "DayParts")
for _, part in day:GetChildren() do
	part.CFrame = turned
	if part.Name == "ball" then part.Size = V(9, 9, 9)
	elseif string.match(part.Name, "^slice") then part.TextureID, part.Size = "rbxassetid://103960273649153", V(13 / 3, 16, 0.2)
	else part.TextureID, part.Size = "rbxassetid://109101893890547", part.Size * (5 / math.max(part.Size.X, part.Size.Z)) end
end
local blimp = load(127230146264852, "BlimpParts")
for _, part in blimp:GetChildren() do
	part.CFrame, part.Size = CFrame.new(PARTS[part.Name][1]) * turned, PARTS[part.Name][2]
	part.TextureID = part.Name == "balloon" and "rbxassetid://117629728658398" or "rbxassetid://103174280294662"
end
local skin = blimp.balloon:Clone() -- the empty skin at the end: the balloon pressed flat
skin.Name, skin.CFrame, skin.Size, skin.Parent = "burst", turned, V(85, 7, 240), blimp
-- Thin sheets are seen from both sides (through a torn plate's hole); the plates' own shape, so a torn hole lies on the cardboard (BlimpWorld).
blimp.shell.DoubleSided, skin.DoubleSided = true, true
for i = 1, 8 do blimp["plate" .. i].DoubleSided, blimp["plate" .. i].CollisionFidelity = true, Enum.CollisionFidelity.PreciseConvexDecomposition end
return #day:GetChildren() .. " day parts, " .. #blimp:GetChildren() .. " blimp parts"
