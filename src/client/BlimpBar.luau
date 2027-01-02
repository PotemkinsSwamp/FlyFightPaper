-- What you are shooting at on the cardboard blimp, and how much of it is left: a word and a bar just above the aim point (under it is your own plane), for a moment after
-- each of your hits (Alan 2027-01-02: "I can't really tell that I'm doing any damage to it"). CombatEffects calls it; nothing is made before.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)

local Bar = {}
local STAYS = 1.6 -- seconds after your last hit
local NAMES = { plate = "PLATE", gun = "GUN", prop = "PROPELLER", balloon = "INSIDE!" }
local FULL, LOW, INSIDE = Color3.fromRGB(255, 196, 60), Color3.fromRGB(240, 84, 50), Color3.fromRGB(190, 80, 225)

local gui, holder, name, fill, turn = nil, nil, nil, nil, 0

local function make()
	gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder, gui.Parent = "BlimpBar", false, true, 4, Players.LocalPlayer.PlayerGui
	holder = Instance.new("Frame")
	holder.BackgroundTransparency, holder.AnchorPoint, holder.Size, holder.Position, holder.Parent = 1, Vector2.new(0.5, 0), UDim2.fromOffset(240, 64), UDim2.fromScale(0.5, 0.36), gui
	Instance.new("UIScale", holder).Scale = ScreenFit.scale(ScreenFit.NOTE)
	name = PaperUI.blackOutline(PaperUI.words(holder, "Name", "", 0, 0, 240, 36, 30))
	name.TextXAlignment, name.TextColor3 = Enum.TextXAlignment.Center, Color3.new(1, 1, 1)
	local back = Instance.new("Frame")
	back.Position, back.Size, back.BorderSizePixel, back.BackgroundColor3, back.Parent = UDim2.fromOffset(40, 40), UDim2.fromOffset(160, 14), 0, Color3.fromRGB(70, 46, 30), holder
	local line = Instance.new("UIStroke", back)
	line.Thickness, line.Color = 3, PaperUI.INK
	fill = Instance.new("Frame")
	fill.BorderSizePixel, fill.Size, fill.Parent = 0, UDim2.fromScale(1, 1), back
end

-- event: your hit ({ part, left = percent }).
function Bar.show(event)
	local kind = event.part and string.match(event.part, "%a+")
	if not NAMES[kind] then return end
	if not gui then make() end
	gui.Enabled = true
	name.Text = event.left <= 0 and kind ~= "balloon" and "TORN OFF!" or NAMES[kind]
	fill.BackgroundColor3 = kind == "balloon" and INSIDE or event.left <= 33 and LOW or FULL
	TweenService:Create(fill, TweenInfo.new(0.12), { Size = UDim2.fromScale(event.left / 100, 1) }):Play()
	turn += 1
	local mine = turn
	task.delay(STAYS, function() if turn == mine then gui.Enabled = false end end)
end

return Bar
