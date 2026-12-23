-- A part from an editable mesh that will never change again: Roblox keeps the finished shape as ordinary art and the editable one is let go,
-- so it takes nothing from the client's small room for editable meshes. (The joined trails' 300 shapes filled that room in a full fight, and
-- the next trail or moving skin got none: Play, 2026-12-23.) Shapes whose points still move need CompactMesh instead.
-- Takes about two frames, so shapes built one after the other never make a long one.
local assets = game:GetService("AssetService")
local Compact = require(script.Parent.CompactMesh)
local BOX = { CollisionFidelity = Enum.CollisionFidelity.Box }

return function(mesh: EditableMesh): MeshPart
	local ok, result, art = pcall(assets.CreateDataModelContentAsync, assets, Content.fromObject(mesh))
	if ok and result == Enum.CreateContentResult.Success then
		local made, part = pcall(assets.CreateMeshPartAsync, assets, art, BOX)
		if made then mesh:Destroy(); return part end
	end
	task.wait()
	return assets:CreateMeshPartAsync(Content.fromObject(Compact(mesh)), BOX)
end
