-- Gold Rush: what you fly after the next takedown (Alan 2027-01-02: "it needs to show the actual plane model, like what the plane is going to
-- look like with its weapons. Also with a name"). A torn card with the plane itself, its guns and its name: over the Lift and Health bars on a
-- computer, at the left edge on a phone. FlightHUD makes both places; the HUD's own rules show and hide them.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local GoldRush = require(Root.Shared.GoldRushRules)
local PaperUI = require(script.Parent.PaperUI)
local PlanePhoto = require(script.Parent.PlanePhoto)
local DayState = require(script.Parent.DayState)
local Touch = require(script.Parent.TouchControls)
local dress = require(script.Parent.TornPaper).dress
local NextPlane = { SIZE = Vector2.new(520, 164) }
local GOLD = Color3.fromRGB(255, 180, 40)

local function label(card, name, text, y, h, size)
	local words = PaperUI.loud(PaperUI.words(card, name, text, 36, y, 190, h, size))
	words.ZIndex = 3
	PaperUI.fitWords(words, 190)
	return words
end

-- pc, phone: the frames it sits in.
function NextPlane.start(pc, phone)
	local card, shown
	local function draw()
		local view = DayState.view
		local step = view and view.mode == "GOLD" and not view.over and view.points and view.points[DayState.me]
		local after = step and step + 1
		local loadout = after and GoldRush.PLANES[after]
		local place = Touch.active() and phone or pc
		if not loadout then
			if card then card:Destroy() end
			card, shown = nil, nil
			return
		end
		if shown == after and card then card.Parent = place; return end
		if card then card:Destroy() end
		shown = after
		card = Instance.new("Frame")
		card.Name, card.BackgroundTransparency, card.Size, card.Parent = "Card", 1, UDim2.fromOffset(NextPlane.SIZE.X, NextPlane.SIZE.Y), place
		dress(card, "row", 1)
		label(card, "Next", "Next plane", 22, 44, 34)
		label(card, "Name", GoldRush.NAMES[after], 68, 70, 54)
		local photo = PlanePhoto.viewport(card, "Plane", 222, 2, 196, 160)
		photo.ZIndex = 3
		local plane = DayState.plane(DayState.me)
		PlanePhoto.show(photo, loadout, 0.76, 0, plane and plane:GetAttribute("Skin"))
		if after == #GoldRush.PLANES then -- (golden in the air too: DayLooks)
			local function gild(item)
				if item:IsA("SurfaceAppearance") or item:IsA("Decal") then item.Parent = nil
				elseif item:IsA("BasePart") then
					item.Color = GOLD
					if item:IsA("MeshPart") then item.TextureID = "" end
				end
			end
			photo.DescendantAdded:Connect(function(item) task.defer(gild, item) end)
			for _, item in photo:GetDescendants() do gild(item) end
		end
		local drawn, y = {}, 16
		for _, gun in loadout.weapon_mounts do
			if gun and not drawn[gun] and Assets.weapons[gun] and y < 90 then
				drawn[gun] = true
				PaperUI.image(card, gun, Assets.weapons[gun], 420, y, 64, 64).ZIndex = 3
				y += 68
			end
		end
	end
	DayState.changed.Event:Connect(draw)
	require(script.Parent.ScreenFit).watch(draw)
	draw()
end

return NextPlane
