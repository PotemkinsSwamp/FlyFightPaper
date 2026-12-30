-- Moves the new town's toy monorail train on this client only (no network traffic): its three cars
-- (workspace ...MonorailTrain, parts car-1..car-3, from tools/town_toys.py build v4) follow MonorailRules on server
-- time, the same clock the server judges hits with.
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local MonorailRules = require(Root.Shared.MonorailRules)
local Mono = require(Root.Generated.Gameplay).world.monorail

-- The uploaded car meshes should face +Z in Roblox (every Open Cloud FBX arrives turned 180 degrees,
-- docs/workshop/lessons.md; check the nose leads when the new town is in Studio); a CFrame looks along -Z, so turn
-- them. The back nose car is left unturned, so it faces backwards.
local MESH_TURN = CFrame.Angles(0, math.pi, 0)

local TrainMotion = {}

function TrainMotion.start()
	if not Mono.enabled then return end
	local parts
	local function move(cars, list)
		for i, car in ipairs(list) do
			local part = cars[i]
			if part then part.CFrame = car.cframe * (car.turned and CFrame.identity or MESH_TURN) end
		end
	end
	local function carsOf(train)
		local list = {}
		for i = 1, #Mono.cars do list[i] = train:FindFirstChild("car-" .. i) end
		return list
	end
	RunService.RenderStepped:Connect(function()
		local arena, towns, now = workspace:FindFirstChild("Arena"), workspace:FindFirstChild("SmallTowns"), workspace:GetServerTimeNow()
		if not parts then
			local train = arena and arena:FindFirstChild("MonorailTrain", true)
			parts = train and carsOf(train)
		end
		if parts then move(parts, MonorailRules.cars(now)) end
		for _, town in towns and towns:GetChildren() or {} do -- (the small maps' own, straight from wall to wall)
			local train, from, to = town:FindFirstChild("MonorailTrain"), town:GetAttribute("TrainFrom"), town:GetAttribute("TrainTo")
			if train and from and to then move(carsOf(train), MonorailRules.straight(from, to, now)) end
		end
	end)
end

return TrainMotion
