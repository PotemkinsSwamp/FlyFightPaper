-- Run in Studio in Edit (command bar or Claude): builds the exact hit shape of every plane piece, weapon and hit-shape skin once and
-- puts them in ServerStorage.PlaneHitShapes, so servers build none at start (src/server/HitShapes.luau). About 15 s; then publish.
-- Run again after adding or replacing a plane piece, weapon or shape skin: only new ones are built (one left out is built by each server, slower).
local AssetService, Root = game:GetService("AssetService"), game.ReplicatedStorage.FlyFightPaper
local folder = game.ServerStorage:FindFirstChild("PlaneHitShapes") or Instance.new("Folder")
folder.Name, folder.Parent = "PlaneHitShapes", game.ServerStorage
local ids, seen = {}, {}
local function add(mesh)
	local id = mesh:match("%d+$")
	if id and not seen[id] then seen[id] = true; if not folder:FindFirstChild(id) then table.insert(ids, id) end end
end
for _, spec in require(Root.Shared.SkinFit).shapes do
	if spec.even then for name, piece in spec.pieces do if not spec.hitPiece or name == spec.hitPiece then add(tostring(piece.mesh)) end end end
end
for _, name in { "AircraftParts", "EquipmentParts", "AircraftPieces" } do
	local from = Root.Assets:FindFirstChild(name)
	for _, part in from and from:GetDescendants() or {} do if part:IsA("MeshPart") and part.MeshId ~= "" then add(part.MeshId) end end
end
local left, failed = 4, 0
for _ = 1, 4 do
	task.spawn(function()
		while true do
			local id = table.remove(ids)
			if not id then break end
			local ok, part = pcall(AssetService.CreateMeshPartAsync, AssetService, Content.fromUri("rbxassetid://" .. id), { CollisionFidelity = Enum.CollisionFidelity.PreciseConvexDecomposition })
			if ok then part.Name, part.Parent = id, folder else failed += 1 end
		end
		left -= 1
	end)
end
while left > 0 do task.wait() end
local gone = 0
for _, part in folder:GetChildren() do if not seen[part.Name] then part:Destroy(); gone += 1 end end -- a replaced piece's old shape
return #folder:GetChildren() .. " hit shapes saved, " .. failed .. " failed, " .. gone .. " old ones removed"
