-- Soft pencil edges on the rebuilt town (Alan 2026-11-30, the look pass): a thin line round every big block of a
-- rebuilt building, in a darker shade of the piece's own colour; light pieces (yellow, cream, kraft) get a lighter,
-- more see-through line. Drawn on this client only, so nothing extra downloads; off on Low graphics.
local Root = game.ReplicatedStorage.FlyFightPaper

local TownLines = {}

-- the line for one piece, parented to `parent` (the piece itself in game; a local folder for Studio previews)
function TownLines.draw(p, parent)
	if not parent and p:FindFirstChild("TownLine") then return end
	if not (p.ClassName == "Part" and p.Shape == Enum.PartType.Block and p:GetAttribute("Rebuilt") and p.Transparency < 0.5) then return end
	if p.Name:find("Pane") or p.Name:find("Glass") or p.Name:find("Glint") then return end
	local d = { p.Size.X, p.Size.Y, p.Size.Z }
	table.sort(d)
	if d[1] < 1 or d[2] < 4 then return end -- big masses only: lines on trims and frames read as stitching
	local c = p.Color
	local h, s, v = c:ToHSV()
	local thick = math.clamp(d[1] * 0.08, 0.05, 0.12)
	local box = Instance.new("SelectionBox")
	box.Name = "TownLine"
	box.Adornee = p
	box.SurfaceTransparency = 1
	if 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B > 0.45 then
		box.Color3, box.Transparency, box.LineThickness = Color3.fromHSV(h, math.min(1, s * 1.05), v * 0.75), 0.7, thick * 0.75
	else
		box.Color3, box.Transparency, box.LineThickness = Color3.fromHSV(h, math.min(1, s * 1.05 + 0.1), v * 0.5), 0.55, thick
	end
	box.Visible = Root:GetAttribute("Quality") ~= "Low"
	box.Parent = parent or p
	return box
end

function TownLines.start()
	local toys = workspace:WaitForChild("Arena"):WaitForChild("CityToys")
	toys.ChildAdded:Connect(function(p) TownLines.draw(p) end) -- pieces streaming in
	for i, p in ipairs(toys:GetChildren()) do
		TownLines.draw(p)
		if i % 500 == 0 then task.wait() end -- spread ~9,000 lines over a few frames
	end
	Root:GetAttributeChangedSignal("Quality"):Connect(function()
		local on = Root:GetAttribute("Quality") ~= "Low"
		for _, p in ipairs(toys:GetChildren()) do
			local box = p:FindFirstChild("TownLine")
			if box then box.Visible = on end
		end
	end)
end

return TownLines
