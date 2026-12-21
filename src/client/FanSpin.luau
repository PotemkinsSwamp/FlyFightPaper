-- Turns the floor fans' blades on this client only (no network traffic). The blades are their own mesh
-- (tools/art/split_parts.py); AXIS is where they turn, from the mesh's bounding-box centre
-- (assets/models/toys/floor-fan-blades/checks.json "axis": Blender x, y -> Roblox x, z).
-- Also the ceiling ducts' fans (on server time, so the blades match the server's clip check) and the blower.
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local DuctRules = require(Root.Shared.DuctRules)
local InView = require(script.Parent.InView)
local Ducts = require(Root.Generated.Gameplay).world.ducts

local AXIS = CFrame.new(0.477, 0, -2.05)
local TURNS_PER_SECOND = 1.5 -- ponytail: slow enough to read as spinning at 60 FPS; a real fan would just blur

local FanSpin = {}

function FanSpin.start(watch)
	local blades = {} -- part -> { axle, blade relative to axle }
	local ductBlades = {} -- part -> { blade relative to fan, fan frame, fan index (nil for the blower) }
	local blower = DuctRules.blowerFrame()
	local function track(part)
		if part.Name == "floor-fan-blades" then
			local axis = part.CFrame * AXIS
			blades[part] = { axis, axis:ToObjectSpace(part.CFrame) }
		else
			local index = part:GetAttribute("DuctFan")
			local frame = index and DuctRules.fanFrame(Ducts.fans.spots[index]) or blower
			ductBlades[part] = { frame:ToObjectSpace(part.CFrame), frame, index }
		end
	end
	watch({ "floor-fan-blades", "DuctFanBlade" }, track, function(part) blades[part] = nil; ductBlades[part] = nil end)
	local parts, frames = {}, {}
	RunService.RenderStepped:Connect(function()
		table.clear(parts); table.clear(frames)
		InView.look()
		local function move(part, cf) table.insert(parts, part); table.insert(frames, cf) end
		local turn = CFrame.Angles(0, os.clock() * TURNS_PER_SECOND * math.pi * 2, 0)
		for part, entry in pairs(blades) do
			if InView.sees(entry[1].Position, part.Size.Magnitude) then move(part, entry[1] * turn * entry[2]) end
		end
		local now = workspace:GetServerTimeNow()
		for part, entry in pairs(ductBlades) do
			local offset, frame, index = entry[1], entry[2], entry[3]
			if not InView.sees(frame.Position, part.Size.Magnitude) then continue end
			local spin = index and CFrame.Angles(0, 0, DuctRules.fanAngle(now, index)) or CFrame.Angles(0, 0, (now % math.pi) * 2) -- wrapped: see DuctRules.fanAngle
			move(part, frame * spin * offset)
		end
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

return FanSpin
