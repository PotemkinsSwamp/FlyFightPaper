-- Which loadouts a prize goes on. A skin and a trail belong to the plane, not the account, so a chest prize's Wear asks
-- (Alan 2026-12-19: "it has each of your loadouts, and it allows you to check each of them. So you can check all of
-- them, or you can check 2 of the 5"). Each loadout is its photo with its name under it ("a lot of people aren't
-- going to remember what their loadouts are by the names. They might need to see it as well"): tap any number, then
-- Wear; the one you have picked starts ticked, and a ticked plane's photo tries the skin on.
-- The buy note's layered paper (PartBuyNote.sheet): the cream sheet with its blue title strip; the Pit stop sheet's
-- plane photos (PlanePhoto); Settings' tick box; each name on a torn label, yellow when ticked; buttons on paper strips.
local Players = game:GetService("Players")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Looks = require(Root.Shared.LooksRules)
local PaperUI = require(script.Parent.PaperUI)
local PartBuyNote = require(script.Parent.PartBuyNote)
local PlanePhoto = require(script.Parent.PlanePhoto)
local TornPaper = require(script.Parent.TornPaper)

local WearPicker = {}
local W = 1400 -- the buy note's sheet
local CARD, GAP, TOP = 236, 20, 132 -- a photo's width; between photos; the photos' top, under the title strip
local PHOTO, PLATE = CARD * PlanePhoto.RATIO, 76 -- the photo's height; the name label's
local TILTS = { -2, 1.5, -1, 2, -1.5, 1 }
local TICKBOX, TICK = { 587, 197, 147, 149 }, { 740, 197, 149, 146 } -- (the planner's pieces2, as Settings cuts them)
local GREY = Color3.fromRGB(150, 150, 150)

local function cut(parent, name, rect, x, y, w, h)
	local label = PaperUI.image(parent, name, Assets.planner.pieces2, x, y, w, h)
	label.ImageRectOffset, label.ImageRectSize, label.ScaleType = Vector2.new(rect[1], rect[2]), Vector2.new(rect[3], rect[4]), Enum.ScaleType.Stretch
	label.ZIndex = 4
	return label
end

-- item: the look (LooksRules.item). profile: the player's (its loadouts, and what each wears). wear(planes): the
-- planes ticked, as their keys in the save's looks.worn ("loadout2").
function WearPicker.show(item, profile, wear)
	local builds = profile and profile.presets
	if not builds then return end
	local n = #builds
	-- A first match (Alan 2026-12-23: reading comes later), or one loadout: nothing to ask, it goes on the plane they fly.
	local selected = math.clamp(Players.LocalPlayer:GetAttribute("SelectedPreset") or 1, 1, n)
	local First = require(script.Parent.FirstVisit)
	if n == 1 or Players.LocalPlayer:GetAttribute("NewPilot") or First.firstMatch or First.after then wear({ "loadout" .. selected }); return end
	local left = (W - n * CARD - (n - 1) * GAP) / 2
	local buttonY = TOP + PHOTO + 8 + PLATE + 30
	local note = PartBuyNote.sheet(buttonY + 104 + 64, "Wear " .. item.name .. " on...")
	local ticked = { [selected] = true }
	local confirm
	local function show()
		local any = next(ticked) ~= nil
		confirm.ImageColor3, confirm.Label.Text = any and Color3.new(1, 1, 1) or GREY, any and "Wear" or "Tick a loadout"
	end
	for i, build in builds do
		local x, tilt = left + (i - 1) * (CARD + GAP), TILTS[i] or 0
		local paper = PaperUI.image(note, "Photo" .. i, Assets.deskMenu.photo, x, TOP, CARD, PHOTO, tilt)
		paper.ScaleType = Enum.ScaleType.Stretch
		local blue = PlanePhoto.BLUE
		local view = PlanePhoto.viewport(note, "Plane" .. i, x + CARD * blue[1], TOP + PHOTO * blue[2], CARD * (blue[3] - blue[1]), PHOTO * (blue[4] - blue[2]))
		view.ZIndex = 2
		-- (the tick box in the picture's top left corner, wholly on the photo)
		local bx, by = x + CARD * blue[1] + 6, TOP + PHOTO * blue[2] + 6
		cut(note, "Box" .. i, TICKBOX, bx, by, 54, 54)
		local tick = cut(note, "Tick" .. i, TICK, bx - 3, by - 13, 62, 61)
		local plate = Instance.new("Frame")
		plate.Name, plate.BackgroundTransparency, plate.Rotation = "Name" .. i, 1, -tilt / 2
		plate.Position, plate.Size = UDim2.fromOffset(x, TOP + PHOTO + 8), UDim2.fromOffset(CARD, PLATE)
		plate.Parent = note
		local name = PaperUI.loud(PaperUI.words(plate, "Words", build.name, 16, 8, CARD - 32, PLATE - 16, 36))
		name.TextXAlignment, name.TextScaled, name.TextWrapped, name.ZIndex = Enum.TextXAlignment.Center, true, true, 2
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize, limit.MinTextSize, limit.Parent = 36, 14, name
		local own = Looks.worn(profile.looks, "loadout" .. i)
		local function dress()
			local on = ticked[i] == true
			tick.Visible = on
			TornPaper.dress(plate, on and "tagGold" or "paleBlue", i % 4)
			-- Ticked, the photo tries the prize on (a skin; a trail doesn't show on a still plane).
			local skin = on and item.kind == "skin" and item.id or own
			task.spawn(PlanePhoto.show, view, build.loadout, 0.8, tilt, skin ~= "" and skin or nil)
		end
		-- The whole card is the button: photo, tick box and name.
		local tap = Instance.new("TextButton")
		tap.Name, tap.Text, tap.BackgroundTransparency, tap.AutoButtonColor, tap.ZIndex = "Card" .. i, "", 1, false, 6
		tap.Position, tap.Size = UDim2.fromOffset(x, TOP - 12), UDim2.fromOffset(CARD, PHOTO + 8 + PLATE + 12)
		tap.Parent = note
		tap.Activated:Connect(function()
			ticked[i] = not ticked[i] or nil
			dress(); show()
		end)
		dress()
	end
	confirm = PaperUI.button(note, "Wear", Assets.mainmenu.strip.green, "Wear", 290, buttonY, 480, 104, -1, function()
		local planes = {}
		for i in builds do if ticked[i] then table.insert(planes, "loadout" .. i) end end
		if #planes == 0 then return end
		PartBuyNote.close()
		wear(planes)
	end, 52)
	PaperUI.button(note, "NotNow", Assets.mainmenu.strip.red, "Not now", 810, buttonY, 300, 104, 1, PartBuyNote.close, 52)
	show()
	PartBuyNote.open()
end

return WearPicker
