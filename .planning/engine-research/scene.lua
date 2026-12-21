-- Play client: Roblox's own count of triangles and draw calls by pass, and every world sign (BillboardGui/SurfaceGui) by name.
local out = {}
local ok, r = pcall(function() return game:GetService("SceneAnalysisService"):GetTriangleCompositionAsync() end)
local function dump(t, d) for k, v in t do if type(v) == "table" then if d < 4 then table.insert(out, string.rep(" ", d) .. tostring(k)); dump(v, d + 1) end else table.insert(out, string.rep(" ", d) .. tostring(k) .. "=" .. tostring(v)) end end end
if ok and type(r) == "table" then dump(r, 0) else table.insert(out, "no scene analysis: " .. tostring(r)) end
local by = {}
local function add(root, where)
	for _, g in root:GetDescendants() do
		if g:IsA("BillboardGui") or g:IsA("SurfaceGui") then
			local n = 0 for _, d in g:GetDescendants() do if d:IsA("GuiObject") and d.Visible then n += 1 end end
			local host = g.Adornee or g.Parent
			local key = ("%s %s %s in %s (%s) on=%s"):format(where, g.ClassName, g.Name, tostring(g.Parent and g.Parent.Name):gsub("%d+", "#"), tostring(g.Parent and g.Parent.Parent and g.Parent.Parent.Name):gsub("%d+", "#"), tostring(g.Enabled))
			local b = by[key] or { 0, 0, 0 }; by[key] = b; b[1] += 1; b[2] += n; b[3] = g.MaxDistance or 0
		end
	end
end
add(workspace, "world"); add(game.Players.LocalPlayer.PlayerGui, "gui")
local list = {} for k, b in by do table.insert(list, { b[2], ("%d x %s: %d boxes, maxdist %s"):format(b[1], k, b[2], tostring(b[3])) }) end
table.sort(list, function(a, b) return a[1] > b[1] end)
for i = 1, math.min(30, #list) do table.insert(out, list[i][2]) end
local h, em, tr, be = 0, 0, 0, 0
for _, d in workspace:GetDescendants() do if d:IsA("Highlight") and d.Enabled then h += 1 elseif d:IsA("ParticleEmitter") then em += 1 elseif d:IsA("Trail") then tr += 1 elseif d:IsA("Beam") then be += 1 end end
table.insert(out, ("highlights on %d, emitters %d, trails %d, beams %d, top folders:"):format(h, em, tr, be))
for _, k in workspace:GetChildren() do local n = #k:GetDescendants(); if n > 20 then table.insert(out, k.Name .. " " .. n) end end
return table.concat(out, "\n")
