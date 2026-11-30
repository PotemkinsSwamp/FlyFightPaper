--!nocheck
-- In-town preview: MODE "new" hides today's pieces (LocalTransparencyModifier) and stands a copy of BUILT at the town
-- spot; "old" puts everything back. Nothing is moved or saved. Each building has its own preview model, so several
-- can be checked at once.
local MODE, NAME = "new", "clock-tower"
local BUILT = workspace.PilotCompare.NewClockTower
local TO_TOWN = CFrame.new(490.7, 0.6, -179.4) * CFrame.Angles(0, -math.rad(-90) + math.pi, 0) * CFrame.new(3300, 0.6, 0):Inverse()
local prev = workspace:FindFirstChild("TownPreview-" .. NAME); if prev then prev:Destroy() end
local hidden = 0
for _, p in workspace.Arena.CityToys:GetChildren() do
	if p:IsA("BasePart") and p.Name:sub(1, #NAME + 1) == NAME .. "/" and not p:GetAttribute("Rebuilt") then
		p.LocalTransparencyModifier = MODE == "new" and 1 or 0
		if MODE == "new" then hidden += 1 end
	end
end
if MODE == "new" then
	local f = Instance.new("Model"); f.Name = "TownPreview-" .. NAME
	for _, p in BUILT:GetDescendants() do
		if p:IsA("BasePart") then local q = p:Clone(); q.CFrame = TO_TOWN * p.CFrame; q.Parent = f end
	end
	f.Parent = workspace
end
return MODE .. ": hidden " .. hidden
