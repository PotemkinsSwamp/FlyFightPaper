-- The chalkboard 1.5 times bigger for the leaderboard (Alan 2026-12-20,
-- docs/decisions/2026-12-20-chalkboard-leaderboard-and-live-balance.md). Run once in Studio Edit (execute_luau):
-- every Chalkboard* part grows 1.5 times from a point on the wall face, so the board stays flat on the wall and its
-- chalk tray stays above the chair rail (y 168); its top reaches y 525, under the alphabet banner (moved up to 572 by
-- tools/classroom_pictures.lua, the ceiling is at 620). The writing face gets the "ChalkLeaderboard" tag that
-- src/client/ChalkLeaderboard.luau draws on. The board's own parts don't collide, so two invisible solid blocks (the board,
-- its chalk tray) stop planes flying through it (Alan 2026-12-20: "you can clip through the chalkboard. That's not okay").
-- Running it again does nothing.
local SCALE, ANCHOR = 1.5, Vector3.new(0, 248, -1100) -- y 248: the tray's foot goes from y 200 to y 176
local face = workspace.Arena["ChalkboardCube.0053Part1"]
local function solids()
	-- solid blocks the planes' collision rays hit (they look for CanCollide parts in Arena), from the board's frame and tray
	for _, block in { { "ChalkboardCollision", "ChalkboardCube.001Part1" }, { "ChalkboardTrayCollision", "ChalkboardCube.007Part1" } } do
		if not workspace.Arena:FindFirstChild(block[1]) then
			local from = workspace.Arena[block[2]]
			local front = from.Position.Z + from.Size.Z / 2 -- from the wall face (z -1100) to the piece's front
			local solid = Instance.new("Part")
			solid.Name, solid.Anchored, solid.CanCollide, solid.CanQuery, solid.CanTouch = block[1], true, true, true, false
			solid.Transparency, solid.CastShadow = 1, false
			solid.Size = Vector3.new(from.Size.X, from.Size.Y, front + 1100)
			solid.Position = Vector3.new(from.Position.X, from.Position.Y, (front - 1100) / 2)
			solid.Parent = workspace.Arena
		end
	end
end
if face:GetAttribute("Scaled") then solids() return "already bigger" end
for _, p in workspace.Arena:GetChildren() do
	if p:IsA("BasePart") and p.Name:match("^Chalkboard") then
		p.Size *= SCALE
		p.Position = ANCHOR + (p.Position - ANCHOR) * SCALE
	end
end
face:SetAttribute("Scaled", SCALE)
game:GetService("CollectionService"):AddTag(face, "ChalkLeaderboard")
-- the old "Paper Flight 101" chalk drawing gives the board to the leaderboard
local art = workspace.Arena.ClassroomDecor:FindFirstChild("PictureChalkArt")
if art then art:Destroy() end
-- the pictures round the board move out of its way, clear of the door at x 765 (the same places as
-- tools/classroom_pictures.lua)
local decor = workspace.Arena.ClassroomDecor
local moves = { -- name, old x, new x, new y
	{ "AlphabetBanner", 0, 0, 572 }, { "ClassRules", 460, 615, 396 }, { "DrawingPlane", 610, 860, 445 },
	{ "DrawingHouse", 615, 615, 235 }, { "DrawingDino", -620, -620, 410 }, { "DrawingRainbow", -470, -620, 265 },
}
for _, m in moves do
	for _, p in decor:GetChildren() do
		local named = p.Name == "Picture" .. m[1]
		local frame = p.Name == "PictureFrame" and m[1] == "ClassRules" and math.abs(p.Position.X - m[2]) < 1
		if named or frame then p.Position = Vector3.new(m[3], m[4], p.Position.Z) end
	end
end
solids()
return face.Size
