-- The match look (Alan 2026-12-13, "give it the full pass"): Roblox's Realistic light, the classroom lit by its
-- ceiling lights with the sun on top, and a lamp in every desk hangar. Roblox lamps reach 60 studs and the ceiling is
-- about 600 up, so the room-wide light from the ceiling lights is the indoor light (Ambient), the standard way.
-- Only while you are in a match: the main menu and its screens keep the place's own Lighting numbers (today's), never
-- changed here. The style itself (Realistic, was Soft) is the place's Lighting.LightingStyle: a game script may not
-- set it. To undo all of it: LightingStyle back to Soft in Studio and remove RoomLook's line in Bootstrap.
-- Dev menu > Room > "Look" puts today's numbers back while flying, to compare.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RoomLook = {}

local MATCH = {
	Brightness = 2.6, ExposureCompensation = -0.1,
	Ambient = Color3.new(0.74, 0.72, 0.68), OutdoorAmbient = Color3.new(0.74, 0.71, 0.66),
	EnvironmentDiffuseScale = 0.4, EnvironmentSpecularScale = 1, ShadowSoftness = 0.3,
	ColorShift_Top = Color3.new(1, 0.86, 0.66),
}
local EFFECTS = {
	Bloom = { Intensity = 0.5, Size = 28, Threshold = 1.2 },
	SunRays = { Intensity = 0.08 },
	WarmTint = { Contrast = 0.08, Saturation = -0.05 },
}
-- ponytail: Low graphics (Options) sets the haze to 0; that is left alone, and leaving a match puts back the haze it
-- found, so a quality change made mid-match shows only after the next match.
local HAZE = 0.15

local undo, lamps = {}, {}
local function set(object, property, value)
	table.insert(undo, { object, property, object[property] })
	object[property] = value
end

local function apply(on)
	for i = #undo, 1, -1 do
		local u = undo[i]
		u[1][u[2]] = u[3]
	end
	table.clear(undo)
	for _, lamp in lamps do lamp.Enabled = on end
	if not on then return end
	for property, value in MATCH do set(Lighting, property, value) end
	for name, values in EFFECTS do
		local effect = Lighting:FindFirstChild(name)
		if effect then for property, value in values do set(effect, property, value) end end
	end
	local air = Lighting:FindFirstChildOfClass("Atmosphere")
	if air and air.Density > 0 then set(air, "Density", HAZE) end
end

function RoomLook.start()
	for _, hangar in workspace.Arena.CityToys:GetChildren() do
		if hangar.Name == "desk-hangar" then
			local spot = Instance.new("Attachment")
			spot.Name, spot.Position = "HangarLamp", Vector3.new(0, 8, 0)
			-- Pointing down: a lamp with no shadows that shines all round lights the hangar's roof from inside.
			local lamp = Instance.new("SpotLight")
			lamp.Face, lamp.Angle, lamp.Range, lamp.Brightness = Enum.NormalId.Bottom, 140, 40, 1.1
			lamp.Color, lamp.Shadows, lamp.Enabled, lamp.Parent = Color3.new(1, 0.93, 0.82), false, false, spot
			spot.Parent = hangar
			table.insert(lamps, lamp)
		end
	end
	local player = Players.LocalPlayer
	local function update() apply(player:GetAttribute("InMatch") == true and not player:GetAttribute("DevTodayLook")) end
	player:GetAttributeChangedSignal("InMatch"):Connect(update)
	player:GetAttributeChangedSignal("DevTodayLook"):Connect(update)
	update()
end

return RoomLook
