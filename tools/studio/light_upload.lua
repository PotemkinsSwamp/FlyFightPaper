-- Uploads what tools/studio/light_town.lua built (_G.LIGHT_MADE, _G.LIGHT_IMAGES) to the owner's Roblox account: the pictures, then the
-- meshes. Needs Alan's go each time. Run again until it says "all up": it keeps what is done in _G.LIGHT_IDS and never uploads one twice.
-- _G.LIGHT_KINDS = { Town = true, ... } uploads only the pieces with those names (the rest keep their ids in the config; no pictures).
-- _G.LIGHT_ONLY = n stops after n uploads. Its answer is config/light-town.json's text.
local AS, Http = game:GetService("AssetService"), game:GetService("HttpService")
local ids, started, did = _G.LIGHT_IDS or {}, os.clock(), 0
_G.LIGHT_IDS = ids
local function up(key, object, kind)
	if ids[key] then return true end
	if os.clock() - started > 40 or did >= (_G.LIGHT_ONLY or 99) then return false end
	local ok, result, id = pcall(function()
		return AS:CreateAssetAsync(object, kind, { Name = "Light room " .. key, Description = "Fly Fight Paper: the plain copy of the room for slow devices" })
	end)
	did += 1
	if not ok or result ~= Enum.CreateAssetResult.Success then error(("LightTown %s: %s %s"):format(key, tostring(result), tostring(id)), 0) end
	ids[key] = id
	return true
end
local done, pieces, desks, only = true, {}, {}, _G.LIGHT_KINDS
for name, image in only and {} or _G.LIGHT_IMAGES do done = up("picture " .. name, image, Enum.AssetType.Image) and done end
for i, m in _G.LIGHT_MADE do
	if only and not only[m.name] then continue end
	done = up("mesh " .. i, m.mesh, Enum.AssetType.Mesh) and done
	if m.desks then -- one shape, standing at every desk of its kind
		local spots = {}
		for _, spot in m.desks do local _, turn = spot:ToOrientation(); table.insert(spots, { spot.X, spot.Y, spot.Z, math.round(math.deg(turn)) }) end
		table.insert(desks, { mesh = ids["mesh " .. i], size = { m.size.X, m.size.Y, m.size.Z }, spots = spots })
		continue
	end
	local at, _, yaw = m.cf.Position, m.cf:ToOrientation()
	table.insert(pieces, { name = m.name, mesh = ids["mesh " .. i], picture = m.picture and ids["picture " .. m.picture], at = { at.X, at.Y, at.Z }, turn = math.round(math.deg(yaw)), size = { m.size.X, m.size.Y, m.size.Z } })
end
return (done and "all up" or "run again") .. (" (%d now, %.0f s)\n"):format(did, os.clock() - started) .. Http:JSONEncode({ pieces = pieces, desks = desks })
