-- Tally marks carved into each pilot's desk top, on the pilot's left of the runway beside the hangar, seen by everyone
-- (Alan 2026-12-02, docs/plan/TALLY-MARKS-PLAN.md): only the marks held, scratched rough (TallyMarks.carve), two
-- bundles a row. The server names each player's desk (player attribute Desk, FlightService) and their marks
-- (TallyMarks, ProfileRuntime); marks rubbed out or a desk left takes the carving away.
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local TallyMarks = require(Root.Shared.TallyMarks)

local SIZE = Vector2.new(100, 90) -- studs: across the desk, along the runway
local PIXELS = 20 -- canvas pixels a stud
local SPOT = CFrame.new(-107, 6.03, 43) -- from the desk's middle, facing out of the hangar: on its top, left of the runway
local WOOD = Color3.fromRGB(235, 199, 125) -- the desk top as it renders (measured on a capture)

local DeskTally = {}

function DeskTally.start()
	local room = workspace:WaitForChild("Arena")
	local carvings = {} -- player -> { part, set, desk }
	local function clear(player)
		if carvings[player] then carvings[player].part:Destroy(); carvings[player] = nil end
	end
	local function update(player)
		local deskName, marks = player:GetAttribute("Desk"), player:GetAttribute("TallyMarks") or 0
		if carvings[player] and carvings[player].desk ~= deskName then clear(player) end
		local desk = deskName and room:FindFirstChild(deskName)
		if not desk or marks <= 0 then clear(player); return end
		if not carvings[player] then
			-- North desks face the other way (FlightService turns their pilots round the same way)
			local facing = CFrame.new(desk.Position) * CFrame.Angles(0, deskName:find("North") and math.pi or 0, 0)
			local part = Instance.new("Part")
			part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = "TallyCarving", true, false, false, false
			part.Transparency, part.Size = 1, Vector3.new(SIZE.Y, 0.05, SIZE.X)
			-- (a Top-face SurfaceGui runs along the part's Z: long side on Z, turned -90 so it reads left to right; lessons)
			part.CFrame = facing * SPOT * CFrame.Angles(0, math.rad(-90), 0)
			local gui = Instance.new("SurfaceGui")
			gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.PixelsPerStud, PIXELS, 1
			gui.Parent = part
			local seed = 0 -- every desk its own scratches
			for i = 1, #deskName do seed += deskName:byte(i) * i end
			carvings[player] = { part = part, desk = deskName, set = TallyMarks.carve(gui, SIZE.X * PIXELS, SIZE.Y * PIXELS, seed, WOOD) }
			part.Parent = workspace
		end
		carvings[player].set(marks)
	end
	local function watch(player)
		player:GetAttributeChangedSignal("Desk"):Connect(function() update(player) end)
		player:GetAttributeChangedSignal("TallyMarks"):Connect(function() update(player) end)
		update(player)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(clear)
	for _, player in Players:GetPlayers() do watch(player) end
end

return DeskTally
