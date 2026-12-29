-- Pages turn the way the device does it (Alan 2026-12-29: "You should be able to use the scroll wheel to scroll through the pages. You
-- should be able to swipe like people do on mobile phones"): the mouse wheel, a swipe (a mouse drag too), a controller's bumpers. The
-- arrows stay. One place for every screen with pages; it listens to the whole screen, not to the pieces under the pointer.
local Input = game:GetService("UserInputService")
local Players = game:GetService("Players")
local PageTurn = {}
local FAR, TURN, REST = 30, 50, 0.25 -- points: from here a press is a swipe, and it turns the page; seconds between two wheel turns
local areas = {}
local swipe -- a finger or the mouse pressed on an area: { area, at, input, far }
local turned, ended = 0, 0 -- when the wheel last turned a page; when a swipe last ended

-- `area` (a GuiObject): a swipe across it turns its page. count() = how many pages there are now (under 2: nothing turns);
-- turn(by) = 1 for the next, -1 for the one before. wide: the bigger piece the wheel works over (else the area).
function PageTurn.on(area, count, turn, wide)
	local entry = { area = area, count = count, turn = turn, wide = wide or area }
	table.insert(areas, entry)
	area.Destroying:Connect(function() table.remove(areas, table.find(areas, entry)) end)
end
-- A press that has become a swipe is no tap on the button it began on (PaperUI.onPress, HangarStage).
function PageTurn.swiping() return swipe ~= nil and swipe.far > FAR or os.clock() - ended < 0.12 end

local function shown(object)
	while object:IsA("GuiObject") do
		if not object.Visible then return false end
		object = object.Parent
		if not object then return false end
	end
	return object:IsA("LayerCollector") and object.Enabled
end
local function inside(object, at)
	local low, size = object.AbsolutePosition, object.AbsoluteSize
	return at.X >= low.X and at.Y >= low.Y and at.X <= low.X + size.X and at.Y <= low.Y + size.Y
end
-- The pages under a point (box: "area" or "wide"), unless something else lies over them there.
local function find(at, box)
	for i = #areas, 1, -1 do
		local entry = areas[i]
		if not (shown(entry.area) and inside(entry[box], at) and entry.count() > 1) then continue end
		local over
		for _, object in Players.LocalPlayer.PlayerGui:GetGuiObjectsAtPosition(at.X, at.Y) do
			if object.Active then over = object; break end
		end
		if not over or over:IsDescendantOf(entry[box].Parent) then return entry end
	end
	return nil
end

Input.InputBegan:Connect(function(input)
	local kind = input.UserInputType
	if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
		if swipe then return end -- (a second finger)
		local entry = #areas > 0 and find(input.Position, "area")
		swipe = entry and { entry = entry, at = input.Position, input = input, far = 0 } or nil
	elseif input.KeyCode == Enum.KeyCode.ButtonL1 or input.KeyCode == Enum.KeyCode.ButtonR1 then
		for i = #areas, 1, -1 do
			local entry = areas[i]
			local middle = entry.area.AbsolutePosition + entry.area.AbsoluteSize / 2
			if find(middle, "area") == entry then entry.turn(input.KeyCode == Enum.KeyCode.ButtonR1 and 1 or -1); return end
		end
	end
end)
Input.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		if #areas == 0 or os.clock() - turned < REST then return end
		local entry = find(input.Position, "wide")
		if entry then turned = os.clock(); entry.turn(input.Position.Z > 0 and -1 or 1) end
	elseif swipe and (input == swipe.input or input.UserInputType == Enum.UserInputType.MouseMovement) then
		swipe.far = math.max(swipe.far, math.abs(input.Position.X - swipe.at.X))
	end
end)
Input.InputEnded:Connect(function(input)
	if not swipe or input ~= swipe.input and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
	local this, way = swipe, input.Position - swipe.at
	swipe = nil
	if this.far > FAR then ended = os.clock() end
	if math.abs(way.X) > TURN and math.abs(way.X) > math.abs(way.Y) and shown(this.entry.area) and this.entry.count() > 1 then this.entry.turn(way.X < 0 and 1 or -1) end
end)

return PageTurn
