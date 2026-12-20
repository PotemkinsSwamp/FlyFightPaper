-- The classroom ceiling in Studio's EDIT mode, in the match's light, with no Play. Stored in Studio as the ModuleScript
-- ServerStorage.ClaudeCeilingPreview. Used through look.py. Everything it makes is in workspace.ClaudeCeiling or marked
-- Archivable = false; clean puts the place's own light back.
local MATCH = {
	ClockTime = 12.7, GeographicLatitude = 15, Brightness = 2.1, ExposureCompensation = 0.3,
	Ambient = Color3.new(0.66, 0.62, 0.56), OutdoorAmbient = Color3.new(0.74, 0.7, 0.64),
	EnvironmentDiffuseScale = 0.2, EnvironmentSpecularScale = 0.5, ShadowSoftness = 0.55,
	ColorShift_Top = Color3.new(1, 0.94, 0.86),
}
local EFFECTS = {
	Bloom = { Intensity = 0.3, Size = 36, Threshold = 2 },
	SunRays = { Intensity = 0.12, Spread = 0.6 },
	WarmTint = { Contrast = 0.08, Saturation = 0.2, Brightness = 0, TintColor = Color3.new(1, 0.96, 0.9) },
}
local HAZE = { Density = 0.05, Offset = 0, Haze = 0, Glare = 0, Color = Color3.fromRGB(240, 212, 176), Decay = Color3.fromRGB(240, 212, 176) }
local OWN = { -- the place's own numbers (read 2026-12-19, before the first preview)
	ClockTime = 15.5, GeographicLatitude = 41.733299255371094, Brightness = 2.0999999046325684, ExposureCompensation = 0,
	EnvironmentDiffuseScale = 0.30000001192092896, EnvironmentSpecularScale = 0.5, ShadowSoftness = 0.30000001192092896,
}
local Lighting = game:GetService("Lighting")
local function light(on)
	local kept = _G.ClaudeCeilingOwn
	if on and not kept then
		kept = {}
		local function keep(object, values) for property in values do table.insert(kept, { object, property, object[property] }) end end
		keep(Lighting, MATCH)
		for name, values in EFFECTS do keep(Lighting[name], values) end
		keep(Lighting:FindFirstChildOfClass("Atmosphere"), HAZE)
		_G.ClaudeCeilingOwn = kept
	end
	if on then
		for property, value in MATCH do Lighting[property] = value end
		for name, values in EFFECTS do for property, value in values do Lighting[name][property] = value end end
		for property, value in HAZE do Lighting:FindFirstChildOfClass("Atmosphere")[property] = value end
	elseif kept then
		for _, k in kept do k[1][k[2]] = k[3] end
		_G.ClaudeCeilingOwn = nil
	end
end
local function ceiling()
	local pieces = {}
	for _, part in workspace.Arena.Ducts:GetChildren() do if part.Name == "Ceiling" then table.insert(pieces, part) end end
	return pieces
end
local function clean()
	local folder = workspace:FindFirstChild("ClaudeCeiling"); if folder then folder:Destroy() end
	for _, piece in ceiling() do for _, x in piece:GetChildren() do x:Destroy() end end
	for _, part in workspace.Arena.CityToys:GetChildren() do
		local panel = part.Name == "ceiling-light" and part:FindFirstChild("LampPanel"); if panel then panel:Destroy() end
	end
end
-- today's first try, for the "before" picture
local function old()
	for _, part in ceiling() do
		local under = part.Position.Y - part.Size.Y / 2 - 1.5
		for axis, across in { X = "Z", Z = "X" } do
			local low, long = part.Position[axis] - part.Size[axis] / 2, part.Size[axis]
			for at = math.ceil(low / 70) * 70, low + long, 70 do
				local strip = Instance.new("Part")
				strip.Anchored, strip.CanCollide, strip.CastShadow, strip.Archivable = true, false, false, false
				strip.Material, strip.Color = Enum.Material.SmoothPlastic, Color3.fromRGB(205, 194, 170)
				strip.Size = axis == "X" and Vector3.new(3, 3, part.Size[across]) or Vector3.new(part.Size[across], 3, 3)
				strip.Position = axis == "X" and Vector3.new(at, under, part.Position.Z) or Vector3.new(part.Position.X, under, at)
				strip.Parent = part
			end
		end
		local glow = Instance.new("SurfaceGui")
		glow.Face, glow.LightInfluence, glow.Archivable = Enum.NormalId.Bottom, 0.35, false
		glow.SizingMode, glow.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, 1
		local paint = Instance.new("Frame")
		paint.Size, paint.BorderSizePixel, paint.BackgroundColor3, paint.Parent = UDim2.fromScale(1, 1), 0, Color3.fromRGB(214, 206, 188), glow
		glow.Parent = part
	end
end
return function(o)
	o = o or {}
	clean()
	if o.clean then
		light(false)
		local wrong = {}
		for property, value in OWN do if math.abs(Lighting[property] - value) > 1e-4 then table.insert(wrong, property) end end
		return #wrong == 0 and "clean, the place's own light is back" or "NOT the place's own light: " .. table.concat(wrong, ", ")
	end
	light(o.match ~= false)
	local folder = Instance.new("Folder"); folder.Name, folder.Archivable, folder.Parent = "ClaudeCeiling", false, workspace
	local said = ""
	if o.old then old() else
		local source = game.StarterPlayer.StarterPlayerScripts.FlyFightPaper:FindFirstChild("CeilingLook")
		if not source then return "no CeilingLook in Studio yet (is Rojo connected?)" end
		local clone = source:Clone(); clone.Parent = folder
		local ok, Look = pcall(require, clone)
		if not ok then return "require failed: " .. tostring(Look) end
		local built, set = pcall(Look.build, ceiling(), o.pick)
		if not built then return "build failed: " .. tostring(set) end
		local done, err = pcall(set, o.match ~= false)
		if not done then return "set failed: " .. tostring(err) end
	end
	local made, pictures = 0, {}
	for _, piece in ceiling() do for _, x in piece:GetDescendants() do
		x.Archivable = false
		if x:IsA("BasePart") then made += 1 elseif x:IsA("Decal") then table.insert(pictures, x) end
	end end
	for _, fixture in workspace.Arena.CityToys:GetChildren() do
		if fixture.Name == "ceiling-light" and o.match ~= false then
			local panel = Instance.new("SurfaceGui")
			panel.Name, panel.Face, panel.LightInfluence, panel.Brightness, panel.Archivable = "LampPanel", Enum.NormalId.Bottom, 0, 2.5, false
			local glow = Instance.new("Frame")
			glow.AnchorPoint, glow.Position, glow.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.86, 0.7)
			glow.BorderSizePixel, glow.BackgroundColor3, glow.Parent = 0, Color3.fromRGB(255, 250, 238), panel
			panel.Parent = fixture
		end
	end
	if o.plane then -- { x, y, z, climb in degrees, heading in degrees }: a starter plane, seen by the game's own chase camera
		local Root = game.ReplicatedStorage.FlyFightPaper
		local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
		local model = Instance.new("Model"); model.Name = "Plane"
		local root = Instance.new("Part"); root.Name, root.Anchored, root.Size, root.Transparency = "Root", true, Vector3.new(8, 0.4, 8), 1
		root.CanCollide, root.CanQuery, root.Parent = false, false, model
		model.PrimaryPart, model.Parent = root, folder
		require(Root.Shared.Aircraft).build(model, Catalog:starterLoadout(), Catalog, true)
		local p = o.plane
		local at = CFrame.new(p[1], p[2], p[3]) * CFrame.Angles(0, math.rad(p[5] or 0), 0) * CFrame.Angles(math.rad(p[4] or 0), 0, 0)
		model:PivotTo(at)
		local eye = at.Position - at.LookVector * 24 + at.UpVector * 6
		local look = at.Position + at.LookVector * 60
		said = string.format(" cam %.2f %.2f %.2f look %.2f %.2f %.2f", eye.X, eye.Y, eye.Z, look.X, look.Y, look.Z)
	end
	workspace.CurrentCamera.FieldOfView = o.fov or 72
	if #pictures > 0 then game:GetService("ContentProvider"):PreloadAsync(pictures) end
	task.wait(0.6)
	return "ok, " .. made .. " parts, " .. #pictures .. " pictures" .. said
end
