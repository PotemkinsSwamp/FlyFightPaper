-- Plane into plane on this player's own screen (docs/plan/PLANE-COLLISION-PLAN.md): every frame, does your paper touch a
-- bot's as both are drawn (Rules.planesMet)? Then the server is told, and it agrees if it could be true
-- (FlightService:rammed). Only while the Root's ScreenRams says so: "on", or "silent" (told, nothing happens: measuring).
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.FlightRules)
local Combat = require(Root.Generated.Gameplay).combat
local Deaths = require(script.Parent.PlaneDeaths)
local Glide = require(script.Parent.PlaneGlide)

local AGAIN = 0.6 -- seconds: planes that stay in touch count once in this long (as the server's own rule)
local FREEZE = 0.15 -- seconds: across a longer frame nobody saw the planes move, so only where they are now counts
local SURE = 1.2 -- this much over the speed that makes a ram, it is one on the server too: crumple without waiting

local Rams = {}

local function flying(model) return model:GetAttribute("State") == "FLYING" and not Deaths.dying(model) end

-- The touch as you see it: the plane that folds by the rule (less health; both when equal) crumples in this frame, as at
-- a wall. The server's word follows; without it the plane comes back (PlaneDeaths).
local function crumple(mine, other)
	if (mine.Root.AssemblyLinearVelocity - other.Root.AssemblyLinearVelocity).Magnitude < Combat.ram_closing_speed * SURE then return end
	local health, theirs = mine:GetAttribute("Health"), other:GetAttribute("Health")
	if theirs <= health and not other:GetAttribute("Protected") then Deaths.predict(other) end
	if health <= theirs and not mine:GetAttribute("Protected") then Deaths.predict(mine) end
end

-- Between two matches nothing hurts (WallsSafe), but a duel or a lesson in its own small map goes on.
function Rams.calm()
	local me = game:GetService("Players").LocalPlayer
	return Root:GetAttribute("WallsSafe") == true and not me:GetAttribute("Duel") and not me:GetAttribute("OwnLesson")
end

function Rams.start(getPlane)
	local planes = workspace:WaitForChild("Planes")
	local seen = {} -- a bot's plane -> { mine, theirs }: where the two were last frame
	local quiet = {} -- a bot's plane -> os.clock() until when its touch has been told
	planes.ChildRemoved:Connect(function(model) seen[model], quiet[model] = nil, nil end)
	RunService.PreRender:Connect(function(dt)
		local mode, mine = Root:GetAttribute("ScreenRams"), getPlane()
		local root = mode and mine and mine.Parent and flying(mine) and mine:FindFirstChild("Root")
		if not root or mine:GetAttribute("Practice") or mine:GetAttribute("Gentle") or Rams.calm() then
			table.clear(seen)
			return
		end
		local team, now = mine:GetAttribute("Team") or "", os.clock()
		for _, other in planes:GetChildren() do
			local body = other:GetAttribute("ControllerType") == "bot" and flying(other) and other:FindFirstChild("Root")
			if not body or Glide.gliding[other] or (team ~= "" and other:GetAttribute("Team") == team) then seen[other] = nil; continue end
			local was = dt < FREEZE and seen[other] or { root.CFrame, body.CFrame }
			seen[other] = { root.CFrame, body.CFrame }
			if now < (quiet[other] or 0) then continue end
			local way = (root.Position - body.Position) - (was[1].Position - was[2].Position)
			if (root.Position - body.Position).Magnitude > Rules.planeReach(mine) + Rules.planeReach(other) + way.Magnitude then continue end
			if Rules.planesMet(mine, other, was[1], was[2]) then
				quiet[other] = now + AGAIN
				Root.FlightAction:FireServer("rammed", other)
				if mode == "on" then crumple(mine, other) end
				if not flying(mine) then return end
			end
		end
	end)
end

return Rams
