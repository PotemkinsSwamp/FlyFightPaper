-- Last Plane Flying, out and waiting (GlassBox): the Watch button, and behind it a pilot who still flies, from close
-- behind, with two arrows to the others and Back to the glass box. Camera and "Watching ..." paper are DuelSight's.
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local Touch = require(script.Parent.TouchControls)
local DayState = require(script.Parent.DayState)
local DuelSight = require(script.Parent.DuelSight)
local dress = require(script.Parent.TornPaper).dress
local WatchPilot = {}
local NEXT = 1.4 -- seconds a fallen pilot stays in view before the next one

local function button(parent, name, text, x, y, w, h, size, press)
	local made = PaperUI.button(parent, name, "", text, x, y, w, h, 0, press, size)
	dress(made, "cream", 0)
	return made
end

-- Those still in the air, in the server's order.
local function flying()
	local list = {}
	for _, id in DayState.view and DayState.view.flying or {} do
		local model = DayState.plane(id)
		if model and model:FindFirstChild("Root") and model:GetAttribute("State") == "FLYING" then table.insert(list, id) end
	end
	return list
end

-- gui: GlassBox's. step(camera, dt) every frame in the box: true while you watch (the camera is then this module's).
function WatchPilot.new(gui)
	local eye = DuelSight.watcher(gui)
	local watching, target, lostAt, shown = false, nil, nil, nil
	local index = 1 -- where `target` stood among the flying: whoever stands there once it fell is the next one
	local function turn(by)
		local list = flying()
		if #list == 0 then return end
		index = (index - 1 + by) % #list + 1
		target, lostAt = list[index], nil
	end

	-- Bottom left, as in the picture. A phone's stick takes the left 40% of the screen, so there Watch stands just right of it
	-- (Back may sit in the corner: walking and its stick are off while you watch).
	local corner = Instance.new("Frame")
	corner.Name, corner.BackgroundTransparency, corner.AnchorPoint, corner.Parent = "Corner", 1, Vector2.new(0, 1), gui
	local scale = Instance.new("UIScale")
	scale.Parent = corner
	local watch, back
	local function place()
		scale.Scale = ScreenFit.scale({ phone = 0.42, tablet = 0.55, pc = 0.6 })
		corner.Size = UDim2.fromOffset(watching and 260 or 360, 120)
		corner.Position = if Touch.active() and not watching then UDim2.new(0.4, 12, 1, -14) else UDim2.new(0, 24, 1, -20)
		watch.Visible, back.Visible = not watching, watching
	end
	watch = button(corner, "Watch", "Watch", 0, 0, 360, 120, 70, function()
		if #flying() == 0 then return end
		watching = true
		turn(0)
		place()
	end)
	PaperUI.image(watch, "GooglyEye", Assets.hud.googlyEye, 20, 10, 100, 100).ZIndex = 3
	watch:FindFirstChild("Label").Position += UDim2.fromOffset(50, 0)
	for _, x in { -6, 326 } do PaperUI.image(watch, "Pin", Assets.hud.pinBlue, x, -16, 44, 44).ZIndex = 4 end
	local function close()
		watching, lostAt = false, nil
		eye.reset()
		place()
	end
	back = button(corner, "Back", "Back", 0, 0, 260, 120, 70, close)
	-- (on the paper's own sheet, so they shrink and hide with it; 140 of its units is 47 points on a phone)
	button(eye.card, "Previous", "<", -152, 18, 140, 140, 90, function() turn(-1) end)
	button(eye.card, "Next", ">", 872, 18, 140, 140, 90, function() turn(1) end)
	place()
	ScreenFit.watch(place)

	local api = { close = close }
	function api.step(camera, dt)
		if Touch.active() ~= shown then shown = Touch.active(); place() end -- (Studio's DevTouch)
		if not watching then return false end
		local list = flying()
		local at = table.find(list, target)
		if at then
			index, lostAt = at, nil
			eye.follow(camera, DayState.plane(target), "Watching " .. DayState.name(target), dt)
		else
			eye.hold(camera)
			lostAt = lostAt or os.clock()
			if os.clock() - lostAt >= NEXT then turn(0) end
		end
		eye.card.Visible = at ~= nil
		return true
	end
	return api
end

return WatchPilot
