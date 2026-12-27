-- The upgrade token's picture: a white paper arrow on a round blue paper (Alan's approved Customize picture, 2026-12-25),
-- made of the shop's paper circle and plain pieces, so it needs no upload and stays sharp at any size, on a screen or a board.
local Assets = require(game.ReplicatedStorage:WaitForChild("FlyFightPaper").Shared.UIAssets)
local TokenBadge = {}

-- Fills a square frame once; the pieces follow its size.
function TokenBadge.fill(frame)
	if frame:FindFirstChild("Disc") then return frame end
	local function piece(class, name, x, y, w, h, turn, colour, z)
		local it = Instance.new(class)
		it.Name, it.AnchorPoint, it.BorderSizePixel, it.ZIndex = name, Vector2.new(0.5, 0.5), 0, z
		it.Position, it.Size, it.Rotation = UDim2.fromScale(x, y), UDim2.fromScale(w, h), turn
		if class == "ImageLabel" then it.BackgroundTransparency, it.Image, it.ImageColor3 = 1, Assets.shop.circlePale, colour
		else it.BackgroundColor3 = colour end
		it.Parent = frame
		return it
	end
	local z = frame:IsA("GuiObject") and frame.ZIndex or 1
	piece("ImageLabel", "Shade", 0.52, 0.54, 1, 1, 0, Color3.fromRGB(20, 60, 96), z).ImageTransparency = 0.55
	piece("ImageLabel", "Disc", 0.5, 0.5, 1, 1, 0, Color3.fromRGB(52, 160, 240), z)
	-- The arrow twice: its shadow, then the paper. The head is a square on its corner with its lower half see-through.
	for i, colour in { Color3.fromRGB(18, 78, 134), Color3.fromRGB(255, 252, 244) } do
		local down = i == 1 and 0.045 or 0
		piece("Frame", "Shaft" .. i, 0.5, 0.63 + down, 0.2, 0.3, 0, colour, z + i)
		local head = piece("Frame", "Head" .. i, 0.5, 0.5 + down, 0.42, 0.42, 45, colour, z + i)
		local cut = Instance.new("UIGradient")
		cut.Rotation = 45
		cut.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.499, 0),
			NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 1) })
		cut.Parent = head
	end
	return frame
end

return TokenBadge
