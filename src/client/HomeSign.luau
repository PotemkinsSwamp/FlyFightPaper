-- YOUR HANGAR (Alan 2026-12-24: "a little hover thing over your hangar so people don't get confused and get lost"): a small paper sign with an
-- arrow under it, over the hangar on your own desk, on your screen only. Seen through walls from anywhere in the room while you fly a match;
-- gone up close, over menus and in lessons (they have their own signs), and faint while you aim near it, so it never hides an enemy.
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Art = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local TornPaper = require(script.Parent.TornPaper)
local Sign = {}

local NEAR = 170 -- studs from the hangar: closer, the landing ring says it
local OVER = 12 -- studs over the hangar's roof, where the arrow ends
local W, H, ARROW = 300, 74, 62 -- at 1080p: the paper, and the arrow's length under it
local FAINT, AIM = 0.65, 0.16 -- how see-through within this share of the screen's height of the middle
local HIDES = { "OverlayOpen", "PhotoMode", "Cutscene", "OneLitThing", "TutorialOpen", "TutorialRoom" }

-- The roof of the hangar this plane sits at (nil: none near it).
local function roof(at)
	local toys = workspace.Arena:FindFirstChild("CityToys")
	local best, distance = nil, 200
	for _, part in toys and toys:GetChildren() or {} do
		if part.Name == "desk-hangar" and part:IsA("BasePart") then
			local d = ((part.Position - at) * Vector3.new(1, 0, 1)).Magnitude
			if d < distance then best, distance = part, d end
		end
	end
	return best and best.Position + Vector3.new(0, best.Size.Y / 2, 0) or at + Vector3.new(0, 30, 0)
end

function Sign.start(getPlane)
	-- (Drawn on the screen where the roof is: a BillboardGui on it never showed, 2026-12-24.)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "HomeSign", true, false, -5, false
	gui.ScreenInsets, gui.ZIndexBehavior = Enum.ScreenInsets.None, Enum.ZIndexBehavior.Sibling
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local all = Instance.new("CanvasGroup")
	all.Name, all.BackgroundTransparency, all.AnchorPoint, all.Size, all.Parent = "Sign", 1, Vector2.new(0.5, 1), UDim2.fromOffset(W + 20, H + ARROW + 16), gui
	local fit = Instance.new("UIScale")
	fit.Parent = all
	local sheet = Instance.new("Frame")
	sheet.Name, sheet.BackgroundTransparency, sheet.Position, sheet.Size, sheet.Rotation, sheet.Parent = "Sheet", 1, UDim2.fromOffset(10, 8), UDim2.fromOffset(W, H), -1.5, all
	TornPaper.dress(sheet, "cream", 1)
	local words = PaperUI.loud(PaperUI.words(sheet, "Words", "YOUR HANGAR", 24, 12, W - 48, H - 24, 38))
	words.TextXAlignment, words.TextScaled, words.ZIndex = Enum.TextXAlignment.Center, true, 3
	local arrow = Instance.new("ImageLabel")
	arrow.Name, arrow.Image, arrow.BackgroundTransparency, arrow.ScaleType = "Arrow", Art.tutorial.arrow, 1, Enum.ScaleType.Fit
	arrow.AnchorPoint, arrow.Position, arrow.Size, arrow.Rotation, arrow.Parent = Vector2.new(0.5, 0.5), UDim2.fromOffset(10 + W / 2, 8 + H + ARROW / 2), UDim2.fromOffset(ARROW, ARROW * 0.63), 90, all

	local home, top -- where this plane sat at its desk, and the roof over it
	RunService.RenderStepped:Connect(function()
		local plane = getPlane()
		local body = plane and plane.Parent and plane.PrimaryPart
		if not body then gui.Enabled = false; return end
		if plane:GetAttribute("State") == "DESK" and home ~= body.Position then home = body.Position; top = roof(home) end
		local show = home ~= nil and plane:GetAttribute("State") == "FLYING" and not plane:GetAttribute("Pinned") and (body.Position - top).Magnitude > NEAR
		for _, name in HIDES do show = show and not Root:GetAttribute(name) end
		local view = workspace.CurrentCamera.ViewportSize
		local at = show and workspace.CurrentCamera:WorldToViewportPoint(top + Vector3.new(0, OVER + math.sin(os.clock() * 2) * 4, 0))
		gui.Enabled = show and at.Z > 0
		if not gui.Enabled then return end
		fit.Scale = ScreenFit.scale({ phone = 0.42, tablet = 0.5, pc = 0.55 }, 1)
		local shift = GuiService:GetGuiInset() + gui.AbsolutePosition -- (a phone's notch: this layer starts left of the view)
		all.Position = UDim2.fromOffset(at.X - shift.X, at.Y - shift.Y)
		local middle = at.Y - (H + ARROW) / 2 * fit.Scale
		all.GroupTransparency = (Vector2.new(at.X, middle) - view / 2).Magnitude < AIM * view.Y and FAINT or 0
	end)
end

return Sign
