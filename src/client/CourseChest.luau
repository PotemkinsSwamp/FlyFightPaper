-- The Crash Course's prize, flying ahead of you the whole way (Alan 2026-12-29): the chest hangs on eight strings, each pulled by a small
-- paper plane, in the top right corner. Every part you finish cuts one string: its plane shoots off, the chest dips. Eight cut: it is yours.
-- Tutorial calls step() every frame with how many are cut (nil: put it away).
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local Audio = require(script.Parent.Audio)
local CourseChest = {}

CourseChest.STRINGS = 8
local W, H, CHEST = 330, 300, 116 -- 1080p sizes
local KNOT = Vector2.new(W / 2, H - CHEST + 8) -- where the strings meet, on its lid
local PLANE = Vector2.new(50, 43)
local GONE = 0.9 -- seconds a cut plane takes to leave
local APART = 0.3 -- between two cuts that come at once
local STRING = Color3.fromRGB(250, 244, 230)

local gui, sheet, fit, chest, pulls
local dip, cut, last = 0, 0, 0

-- The planes sit in an arch over the chest; the outer ones lean out.
local function spot(i)
	local a = math.rad(-68 + 136 * (i - 1) / (CourseChest.STRINGS - 1))
	return KNOT + Vector2.new(math.sin(a) * 138, -math.cos(a) * (i % 2 == 0 and 166 or 132)), a
end
local function line(frame, from, to)
	local way = to - from
	frame.Position, frame.Size, frame.Rotation = UDim2.fromOffset((from.X + to.X) / 2, (from.Y + to.Y) / 2), UDim2.fromOffset(way.Magnitude, 3), math.deg(math.atan2(way.Y, way.X))
end
local function build()
	gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.IgnoreGuiInset = "CourseChest", false, 19, true
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	sheet = Instance.new("Frame")
	sheet.Name, sheet.BackgroundTransparency, sheet.AnchorPoint, sheet.Size, sheet.Parent = "Sheet", 1, Vector2.new(1, 0), UDim2.fromOffset(W, H), gui
	fit = Instance.new("UIScale")
	fit.Parent = sheet
	pulls = {}
	for i = 1, CourseChest.STRINGS do
		local string = Instance.new("Frame")
		string.Name, string.BorderSizePixel, string.BackgroundColor3, string.AnchorPoint, string.Parent = "String" .. i, 0, STRING, Vector2.new(0.5, 0.5), sheet
		local edge = Instance.new("UIStroke") -- (seen on a light wall too)
		edge.Color, edge.Transparency, edge.Parent = PaperUI.INK, 0.45, string
		local plane = PaperUI.image(sheet, "Plane" .. i, Assets.mainmenu.plane, 0, 0, PLANE.X, PLANE.Y)
		plane.AnchorPoint, plane.ZIndex = Vector2.new(0.5, 0.5), 2
		pulls[i] = { string = string, plane = plane }
	end
	local kind = require(Root.Shared.LooksRules).chest(require(Root.Generated.Economy).crash_course.chest)
	chest = require(script.Parent.ChestArtwork).picture(PaperUI.image(sheet, "Chest", "", 0, 0, CHEST, CHEST), kind)
	chest.AnchorPoint, chest.ZIndex = Vector2.new(0.5, 0), 3
end

function CourseChest.step(done, dt)
	if not done then
		if gui then gui:Destroy(); gui, cut = nil, 0 end
		return
	end
	if not gui then build(); cut = done == CourseChest.STRINGS and 0 or done; for i = 1, cut do pulls[i].string.Visible, pulls[i].plane.Visible = false, false end end
	local now = os.clock()
	if cut < done and now - last > APART then
		cut += 1
		last, dip = now, 1
		pulls[cut].at = now
		Audio.play("testFlightWhoosh")
	end
	local phone = PaperUI.isPhone()
	fit.Scale = gui.AbsoluteSize.Y / 1080
	sheet.Position = phone and UDim2.new(1, -60, 0.2, 0) or UDim2.new(1, -26, 0, 14) -- (a phone: under the lesson's note, over the buttons)
	dip = math.max(0, dip - dt * 1.4)
	local sway = math.sin(now * 1.3) * 5
	local fall = Vector2.new(sway, math.sin(now * 2.1) * 4 + math.sin((1 - dip) * math.pi * 3) * dip * 20)
	chest.Position, chest.Rotation = UDim2.fromOffset(KNOT.X + fall.X, KNOT.Y - 8 + fall.Y), sway * 0.7
	for i, it in pulls do
		local at, a = spot(i)
		at += Vector2.new(math.sin(now * 1.7 + i) * 4, math.cos(now * 2.3 + i * 1.7) * 4)
		if it.at then
			local u = (now - it.at) / GONE
			it.plane.Visible = u < 1
			it.string.Visible = u < 0.5
			at += Vector2.new(70 + 260 * u, -320 * u) * u
			it.plane.ImageTransparency = math.max(0, u * 2 - 1)
			-- what is left of its string trails behind it
			line(it.string, at, at + Vector2.new(-30, 62 * (1 - u)))
			it.string.BackgroundTransparency = u * 2
		else line(it.string, KNOT + fall, at) end
		it.plane.Position, it.plane.Rotation = UDim2.fromOffset(at.X, at.Y), math.deg(a) * 0.35 - 6
	end
end

return CourseChest
