-- Your own hangar while your plane is parked in it (Alan 2026-12-18, docs/decisions/2026-12-18-hangar-you-can-look-around.md).
-- The plane parks 15 studs further back to make room on the side walls ahead of it, so the desk camera (24 behind the
-- plane) sits just past the hangar's back wall: on your screen only, your hangar is drawn without its back (the launch
-- throw's cut shell, LaunchThrow.HANGAR_PIECES) while you are parked. The back is behind the camera, so nothing looks
-- different. The boards on the side walls come next (today's goals, tap: Missions; your plane's bars).
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Throw = require(script.Parent.LaunchThrow)

local HangarWalls = {}

-- The desk-hangar under the plane (as LaunchThrow.stage finds it), nil away from a desk.
local function hangarAt(position)
	local toys = workspace:FindFirstChild("Arena") and workspace.Arena:FindFirstChild("CityToys")
	for _, toy in toys and toys:GetChildren() or {} do
		if toy.Name == "desk-hangar" and toy:IsA("BasePart") and ((toy.Position - position) * Vector3.new(1, 0, 1)).Magnitude < 20 then return toy end
	end
	return nil
end

-- api.goals(): the goals board was tapped.
function HangarWalls.new(_playerGui, _api)
	local open -- { hangar, shell, at }: your hangar drawn without its back
	local function close()
		if not open then return end
		open.shell:Destroy()
		-- (during the launch throw the throw has the hangar hidden and shows it again itself)
		if open.hangar.Parent and not Root:GetAttribute("Cutscene") then Throw.show(open.hangar, false) end
		open = nil
	end
	local loading = false
	local self = {}
	function self.missions(_list) end
	-- Called with the desk (every 0.1 s, from RenderStepped). Open while parked, pop-ups over the desk included (the
	-- camera stays put under them); not during the launch throw (it shows its own cut) or photo mode (the camera roams).
	function self.update(live, _visible)
		local body = live and live.Parent and live:FindFirstChild("Root")
		if not body or live:GetAttribute("State") ~= "DESK" or Root:GetAttribute("Cutscene") or Root:GetAttribute("PhotoMode") then close(); return end
		if loading or open and (open.at - body.Position).Magnitude < 1 then return end
		close()
		local hangar = hangarAt(body.Position)
		if not hangar then return end
		loading = true -- (the cut loads once when the game starts, LaunchThrow.start; a first desk before that waits here)
		local pieces = Throw.hangarPieces(hangar)
		loading = false
		if not pieces then return end
		pieces.left:Destroy()
		pieces.right:Destroy()
		pieces.shell.Name, pieces.shell.Parent = "HangarOpenBack", workspace
		Throw.show(hangar, true)
		open = { hangar = hangar, shell = pieces.shell, at = body.Position }
	end
	return self
end

return HangarWalls
