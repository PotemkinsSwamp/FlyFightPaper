-- The classroom ceiling seen from below: its tiles (a playtester, 2026-12-19: "it's really hard to tell how far you are
-- from the ceiling"). Drawn by Astra; RoomLook calls it and says when a match is on.
local CeilingLook = {}

local ROOT = "rbxasset://textures/ffpceiling/"
-- The fibre stays the same size whatever the panel span. Each transparent
-- sheet above it has two long panels running along X and 3.4-stud white tees.
local FIBRE = ROOT .. "fibre2.png"
local LOOKS = {
	TRUE = { picture = ROOT .. "standard9.png", studs = 172 }, -- 86 x 172
	BIG = { picture = ROOT .. "large9.png", studs = 240 }, -- 120 x 240
}

-- One copy of a picture after another across a piece's underside, on the room's own grid: the 18 ceiling pieces all
-- count from the room's middle, so the pattern runs on from one piece to the next with no jump.
local function lay(piece, picture, studs)
	local texture = Instance.new("Texture")
	texture.Name, texture.Face, texture.Texture = "CeilingTiles", Enum.NormalId.Bottom, picture
	texture.StudsPerTileU, texture.StudsPerTileV = studs, studs
	texture.OffsetStudsU = (piece.Position.X - piece.Size.X / 2) % studs
	texture.OffsetStudsV = -(piece.Position.Z + piece.Size.Z / 2) % studs
	texture.Parent = piece
	return texture
end

-- pieces: the ceiling's parts (flat slabs, undersides at height 620). Returns the function that sets the light on them:
-- true in a match, false at the desk and in the menus.
function CeilingLook.build(pieces, pick)
	local look = LOOKS[pick] or LOOKS.TRUE
	local laid = {}
	for _, piece in pieces do
		local board = lay(piece, FIBRE, 113)
		local bars = lay(piece, look.picture, look.studs)
		bars.Name, bars.ZIndex = "CeilingGrid", board.ZIndex + 1
		table.insert(laid, board)
		table.insert(laid, bars)
	end
	return function(inMatch)
		-- Lift the shaded underside to suggest light bouncing up from the floor.
		local tint = if inMatch then Color3.new(1.17, 1.14, 1.105) else Color3.new(1.43, 1.35, 1.32)
		for _, texture in laid do
			texture.Color3 = tint
		end
	end
end

return CeilingLook
