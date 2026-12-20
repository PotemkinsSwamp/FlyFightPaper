-- The chalkboard 1.5 times bigger for the leaderboard (Alan 2026-12-20,
-- docs/decisions/2026-12-20-chalkboard-leaderboard-and-live-balance.md). Run once in Studio Edit (execute_luau):
-- every Chalkboard* part grows 1.5 times from a point on the wall face, so the board stays flat on the wall and its
-- chalk tray stays above the chair rail (y 168); its top reaches y 525, under the alphabet banner (moved up to 572 by
-- tools/classroom_pictures.lua, the ceiling is at 620). The writing face gets the "ChalkLeaderboard" tag that
-- src/client/ChalkLeaderboard.luau draws on. Running it again does nothing.
local SCALE, ANCHOR = 1.5, Vector3.new(0, 248, -1100) -- y 248: the tray's foot goes from y 200 to y 176
local face = workspace.Arena["ChalkboardCube.0053Part1"]
if face:GetAttribute("Scaled") then return "already bigger" end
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
return face.Size
