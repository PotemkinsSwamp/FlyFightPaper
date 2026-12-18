-- Run in Edit after insert_asset put these free models in ServerStorage.ClaudeScratch: 6798421007 as Cork8, 17236013245 as Peg14, 9329135728 as Clip22.
local scratch = game.ServerStorage.ClaudeScratch
local assets = game.ReplicatedStorage.FlyFightPaper.Assets
local folder = assets:FindFirstChild("HangarBoards") or Instance.new("Folder")
folder.Name = "HangarBoards"
local function take(from, name, pivot)
	local m = scratch[from]
	local cf = m:GetBoundingBox()
	if m:IsA("Model") then m.WorldPivot = pivot(cf) else local w = Instance.new("Model"); m.Parent = w; m = w; m.WorldPivot = pivot(cf) end
	m.Name = name
	for _, d in m:GetDescendants() do
		if d:IsA("Camera") or d:IsA("LuaSourceContainer") then d:Destroy() end
		if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, true end
	end
	m.Parent = folder
end
take("Cork8", "Cork", function(cf) return cf end)
take("Peg14", "Pegboard", function(cf) return cf end)
-- the clipboard lies flat: its paper side (+Y) becomes the front, its clip end (-Z) the top
take("Clip22", "Clipboard", function(cf) return CFrame.fromMatrix(cf.Position, -cf.XVector, -cf.ZVector, -cf.YVector) end)
local paper
for _, d in folder.Clipboard:GetDescendants() do if d:IsA("Decal") then paper = d.Parent; d:Destroy() end end
paper.Name = "Paper"
folder.Parent = assets
scratch:Destroy()
local out = {}
for _, m in folder:GetChildren() do
	local _, size = m:GetBoundingBox()
	local s = m.WorldPivot:VectorToObjectSpace(size) -- (rough: box axes vs pivot)
	table.insert(out, m.Name .. " pivot-look " .. tostring(m.WorldPivot.LookVector) .. " parts " .. #m:GetDescendants())
end
return table.concat(out, "\n")
