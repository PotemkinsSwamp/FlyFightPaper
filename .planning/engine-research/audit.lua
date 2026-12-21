-- What the drawn world is made of, and how much of it could be drawn together (read only).
local out = {}
local function say(...) table.insert(out, string.format(...)) end
for _, k in { "StreamingEnabled", "StreamingMinRadius", "StreamingTargetRadius", "StreamOutBehavior", "ModelStreamingBehavior", "PhysicsSteppingMethod", "SignalBehavior", "FallenPartsDestroyHeight" } do pcall(function() say("Workspace.%s = %s", k, tostring(workspace[k])) end) end
local L = game.Lighting
for _, k in { "Technology", "LightingStyle", "PrioritizeLightingQuality", "GlobalShadows", "ShadowSoftness", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "Brightness" } do pcall(function() say("Lighting.%s = %s", k, tostring(L[k])) end) end
for _, e in L:GetChildren() do say("Lighting child %s %s %s", e.ClassName, e.Name, e:IsA("PostEffect") and tostring(e.Enabled) or "") end
local function idOf(x) return tostring(x) end
for _, top in workspace:GetChildren() do
	if top:IsA("Terrain") or top:IsA("Camera") then continue end
	local by, c = {}, { parts = 0, mesh = 0, shadow = 0, clear = 0, half = 0, unanch = 0, fidP = 0, bigTri = 0 }
	local keys, meshIds, sas, keyNoColour, mats = {}, {}, {}, {}, {}
	local nk, nm, nsa, nkc, nmat = 0, 0, 0, 0, 0
	local decalTex, nd, ndt = {}, 0, 0
	local list = top:GetDescendants(); table.insert(list, top)
	for i, d in list do
		if i % 5000 == 0 then task.wait() end
		by[d.ClassName] = (by[d.ClassName] or 0) + 1
		if d:IsA("Decal") then
			nd += 1
			local ok, t = pcall(function() return idOf(d.ColorMapContent and d.ColorMapContent.Uri or d.Texture) end)
			t = ok and t or d.Texture
			if not decalTex[t] then decalTex[t] = 0; ndt += 1 end
			decalTex[t] += 1
		end
		if d:IsA("BasePart") then
			if d.Transparency >= 1 then c.clear += 1 continue end
			c.parts += 1
			if d.Transparency > 0.01 then c.half += 1 end
			if d.CastShadow then c.shadow += 1 end
			if not d.Anchored then c.unanch += 1 end
			local mesh, tex = d.ClassName .. (d:IsA("Part") and d.Shape.Name or ""), ""
			if d:IsA("MeshPart") then
				c.mesh += 1
				mesh = d.MeshId; tex = d.TextureID
				if d.RenderFidelity == Enum.RenderFidelity.Precise then c.fidP += 1 end
				if not meshIds[mesh] then meshIds[mesh] = true; nm += 1 end
			end
			local sa = d:FindFirstChildOfClass("SurfaceAppearance")
			local look
			if sa then
				local ok, m = pcall(function() return sa.ColorMap .. "|" .. sa.NormalMap .. "|" .. sa.RoughnessMap .. "|" .. sa.MetalnessMap .. sa.AlphaMode.Name end)
				look = "sa" .. (ok and m or sa.Name)
				if not sas[look] then sas[look] = true; nsa += 1 end
			else
				look = tex ~= "" and tex or (d.Material.Name .. "/" .. d.MaterialVariant)
				if not mats[look] then mats[look] = true; nmat += 1 end
			end
			local key = mesh .. "#" .. look .. "#" .. tostring(d.Transparency > 0.01)
			if not keys[key] then keys[key] = 0; nk += 1 end
			keys[key] += 1
		end
	end
	if c.parts > 0 or nd > 0 then
		say("\n### %s (%s): drawn parts %d (mesh %d, half-clear %d, cast shadow %d, unanchored %d, precise %d), invisible %d", top.Name, top.ClassName, c.parts, c.mesh, c.half, c.shadow, c.unanch, c.fidP, c.clear)
		say("   distinct meshes %d, distinct SurfaceAppearances %d, distinct plain materials %d; distinct mesh+look pairs (best possible batches) %d; decals %d with %d pictures", nm, nsa, nmat, nk, nd, ndt)
		local once, few = 0, 0
		for _, v in keys do if v == 1 then once += 1 end end
		say("   pairs used once %d", once)
		local cls = {}
		for k, v in by do table.insert(cls, { k, v }) end
		table.sort(cls, function(a, b) return a[2] > b[2] end)
		local t = {}
		for i = 1, math.min(14, #cls) do table.insert(t, cls[i][1] .. " " .. cls[i][2]) end
		say("   %s", table.concat(t, ", "))
		for _, kid in top:GetChildren() do
			local n, u, uk = 0, {}, 0
			if #top:GetChildren() > 60 then break end
			for _, d in kid:GetDescendants() do if d:IsA("BasePart") and d.Transparency < 1 then n += 1 end end
			if n > 60 then say("      %s: %d drawn parts, %d children", kid.Name, n, #kid:GetChildren()) end
		end
	end
end
return table.concat(out, "\n")
