-- Fly the player's plane round a rectangle that touches nothing (checked with thick rays: y 260, x +-1150, z +-750).
-- Steers through the game's own test hook (player attribute DevAim). _G.Route.stop() ends it.
local rs = game:GetService("RunService")
local lp = game.Players.LocalPlayer
if _G.Route then _G.Route.stop() end
lp:SetAttribute("DevAutopilot", nil)
local Y, HX, HZ = 260, 1150, 750
local points = { Vector3.new(-HX, Y, -HZ), Vector3.new(HX, Y, -HZ), Vector3.new(HX, Y, HZ), Vector3.new(-HX, Y, HZ) }
local target, last
local conn = rs.Heartbeat:Connect(function()
	local plane = workspace.Planes:FindFirstChild(tostring(lp.UserId))
	local root = plane and plane:FindFirstChild("Root")
	if not root or plane:GetAttribute("State") ~= "FLYING" then target = nil return end
	local pos = root.Position
	if not target then
		-- join at the corner ahead of the nearest side, so the first leg is never a dive across the town
		local best, d = 1, math.huge
		for i, p in points do local m = (p - pos).Magnitude if m < d then best, d = i, m end end
		target = best
	end
	if (points[target] - pos).Magnitude < 230 then target = target % #points + 1 end
	local aim = (points[target] - pos).Unit
	if not last or (aim - last).Magnitude > 0.01 then last = aim lp:SetAttribute("DevAim", aim) end
end)
_G.Route = { stop = function() conn:Disconnect() lp:SetAttribute("DevAim", nil) _G.Route = nil end }
return "route on"
