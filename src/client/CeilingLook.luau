-- The classroom ceiling seen from below: lay-in panels with pinholes in thin white strips, so a pilot climbing sees how
-- near it is (a playtester, 2026-12-19: "it's really hard to tell how far you are from the ceiling"). Drawn by Astra;
-- Alan picked the real size: 2 x 4 feet, and one foot is 43 studs by the classroom's desks. RoomLook calls it.
local CeilingLook = {}

-- The pictures and how many studs one copy of each covers (assets/materials/ceiling-*.png, uploaded 2026-12-19).
local FIBRE, FIBRE_STUDS = "rbxassetid://104069032980739", 113 -- the pinholes; not a share of the panels' size, so no repeat shows
local STRIPS, STRIPS_STUDS = "rbxassetid://74614636321764", 172 -- see-through: two panels of 172 x 86, their strips and shadows

-- One copy of a picture after another across a piece's underside, on the room's own grid: the 18 ceiling pieces all
-- count from the room's middle, so the pattern runs on from one piece to the next with no jump.
local function lay(piece, name, picture, studs, order)
	local texture = Instance.new("Texture")
	texture.Name, texture.Face, texture.Texture, texture.ZIndex = name, Enum.NormalId.Bottom, picture, order
	texture.StudsPerTileU, texture.StudsPerTileV = studs, studs
	texture.OffsetStudsU = (piece.Position.X - piece.Size.X / 2) % studs
	texture.OffsetStudsV = -(piece.Position.Z + piece.Size.Z / 2) % studs
	texture.Parent = piece
	return texture
end

-- pieces: the ceiling's parts (flat slabs, undersides at height 620). Returns the function that sets the light on them:
-- true in a match, false at the desk and in the menus.
function CeilingLook.build(pieces)
	local laid = {}
	for _, piece in pieces do
		table.insert(laid, lay(piece, "CeilingFibre", FIBRE, FIBRE_STUDS, 1))
		table.insert(laid, lay(piece, "CeilingStrips", STRIPS, STRIPS_STUDS, 2))
	end
	return function(inMatch)
		-- The underside gets no sun: a colour above 1 lifts it, like light bounced up off the floor.
		local tint = if inMatch then Color3.new(1.17, 1.14, 1.105) else Color3.new(1.43, 1.35, 1.32)
		for _, texture in laid do texture.Color3 = tint end
	end
end

return CeilingLook
