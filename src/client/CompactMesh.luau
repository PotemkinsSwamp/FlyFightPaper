-- A client has room for only about seven growable editable meshes (docs/workshop/lessons.md, "about seven growable").
-- A mesh that is finished being built (points may still move, none are added) is swapped here for a fixed-size copy,
-- which costs a small fraction. Call it BEFORE CreateMeshPartAsync: a part stays tied to the mesh it was made from.
-- Vertex, UV, colour and face ids carry over to the copy; if that ever stops being true the growable mesh is kept.
local assets = game:GetService("AssetService")

local function ids(mesh: EditableMesh, face: number): { number }
	local all = mesh:GetFaceVertices(face)
	for _, getter in { mesh.GetFaceUVs, mesh.GetFaceColors } do      -- a mesh may have no UVs or no colours
		local ok, list = pcall(getter, mesh, face)
		for i = 1, 3 do table.insert(all, ok and list[i] or 0) end
	end
	return all
end

return function(mesh: EditableMesh): EditableMesh
	local ok, copy = pcall(assets.CreateEditableMeshAsync, assets, Content.fromObject(mesh), { FixedSize = true })
	if not ok or not copy then return mesh end
	local faces = mesh:GetFaces()
	local same = #faces == #copy:GetFaces() and pcall(function()
		for _, face in { faces[1], faces[#faces] } do
			local a, b = ids(mesh, face), ids(copy, face)
			for i = 1, 9 do assert(a[i] == b[i]) end
		end
	end)
	if not same then copy:Destroy(); return mesh end
	mesh:Destroy()
	return copy
end
