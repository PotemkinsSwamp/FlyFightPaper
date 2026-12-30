-- Tally marks carved into each pilot's desk top, on the pilot's left of the runway beside the hangar, seen by everyone
-- (Alan 2026-12-02, docs/plan/TALLY-MARKS-PLAN.md): only the marks held, scratched rough (TallyMarks.carve), two
-- bundles a row. The server keeps each desk's TallyMarks attribute: a player's own marks, or a match bot's (bots carry
-- them so they look like real players; FlightService). None, or an empty desk, takes the carving away.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local TallyMarks = require(Root.Shared.TallyMarks)
local BoardDetail = require(script.Parent.BoardDetail)

local SIZE = Vector2.new(100, 90) -- studs: across the desk, along the runway
local PIXELS = 20 -- canvas pixels a stud
local SPOT = CFrame.new(-107, 6.03, 43) -- from the desk's middle, facing out of the hangar: on its top, left of the runway
local SHARP = { 4, 0 } -- the full cuts show while a scratch is this many screen pixels wide, plain strokes after
local WOOD = Color3.fromRGB(235, 199, 125) -- the desk top as it renders (measured on a capture)

local DeskTally = {}

function DeskTally.start()
	local room = workspace:WaitForChild("Arena")
	local function watch(desk)
		local carving, sets -- made the first time the desk has marks, then kept
		local function update()
			local marks = desk:GetAttribute("TallyMarks") or 0
			if marks > 0 and not carving then
				-- North desks face the other way (FlightService turns their pilots round the same way)
				local facing = CFrame.new(desk.Position) * CFrame.Angles(0, desk.Name:find("North") and math.pi or 0, 0)
				carving = Instance.new("Part")
				carving.Name, carving.Anchored, carving.CanCollide, carving.CanQuery, carving.CanTouch = "TallyCarving", true, false, false, false
				carving.Transparency, carving.Size = 1, Vector3.new(SIZE.Y, 0.05, SIZE.X)
				-- (a Top-face SurfaceGui runs along the part's Z: long side on Z, turned -90 so it reads left to right; lessons)
				carving.CFrame = facing * SPOT * CFrame.Angles(0, math.rad(-90), 0)
				local seed = 0 -- every desk its own scratches
				for i = 1, #desk.Name do seed += desk.Name:byte(i) * i end
				local guis, wide = {}, nil
				sets = {}
				for detail = 1, #SHARP do
					local gui = Instance.new("SurfaceGui")
					gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.PixelsPerStud, PIXELS, 1
					gui.MaxDistance, gui.Enabled, gui.Parent = 0, false, carving
					guis[detail] = gui
					sets[detail], wide = TallyMarks.carve(gui, SIZE.X * PIXELS, SIZE.Y * PIXELS, seed, WOOD, detail > 1)
				end
				carving.Parent = workspace
				BoardDetail.watch(carving, guis, SHARP, wide / PIXELS)
			end
			for _, set in sets or {} do set(marks) end
		end
		desk:GetAttributeChangedSignal("TallyMarks"):Connect(update)
		desk.Destroying:Connect(function() if carving then carving:Destroy() end end) -- (a small town taken away)
		update()
	end
	local function found(desk) -- (DeskSouth1..6, DeskNorth1..6; not their Base parts or the neutral desks)
		if desk:IsA("BasePart") and desk.Name:match("^Desk%a+%d+$") then watch(desk) end
	end
	room.ChildAdded:Connect(found) -- (in case a desk arrives after the room)
	for _, desk in room:GetChildren() do found(desk) end
	local towns = workspace:WaitForChild("SmallTowns", 10)
	if towns then towns.DescendantAdded:Connect(found) end
end

return DeskTally
