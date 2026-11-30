--!nocheck
-- The town's materials beyond cardboard (Alan 2026-11-30, after a three-building trial): every flat-coloured piece of a
-- rebuilt building in town gets the material it is made of, by its name, then the soft wall shading. Run after
-- tools/art/town_kit.luau (Edit), like a building script; safe to run again (it only touches plain SmoothPlastic or
-- Plastic pieces that have no material yet). Works in small steps with pauses: Team Create shut down three times after
-- bursts of thousands of changes (docs/workshop/lessons.md). Returns the counts per material.
local ONLY = nil -- a building name to do just that one, or nil for all
local STEP, PAUSE = 250, 3

-- name rules, first match wins; `name` is the piece after "<building>/<module>-", `mod` the module
local function kind(b, mod, name)
	if name:find("Pane") or name:find("Glass") or name:find("Glint") or name:find("Shine") or name:find("Clock")
		or name:find("Lollipop") or name:find("Tape") or mod == "TapeRoll" or name == "Line" or name == "Tick" then
		return nil -- glass, clocks, tape and the kept lollipop stay as they are; ruled lines stay plain
	end
	if name:find("Page") or name == "SheetLine" or name == "Pad" or name == "Paper" or (b == "porthole-book-tower" and name == "Lining") then
		return "pages"
	end
	if name:find("Cover") or name:find("Spine") or name == "Ridge" or name:find("Ribbon") or name == "Crease" or name == "Book"
		or name == "Board" or name == "Hem" or name == "Cloth" or (b == "pencil-case-hall" and (mod == "Case" or mod == "Zipper")) then
		return "cloth"
	end
	if mod == "Crayons" then return "wax" end
	if name:find("Brick") or name:find("Stud") or name == "Bead" or name == "Cup" or mod == "Handles" or mod == "Bottle"
		or mod == "Cap" or mod:find("Jar$") or name == "Eraser" or mod == "Stapler" or (b == "monorail-station-south" and mod == "Legs")
		or (b == "block-arch" and (mod == "Arch" or mod == "Piers")) or (b == "pencil-case-bridge" and mod == "Case") then
		return "plastic"
	end
	return "carton"
end
local VARIANT = { pages = "FFP Pages", cloth = "FFP Cloth", carton = "FFP Carton", wax = "FFP Wax" }

local counts, steps = {}, 0
for _, p in ipairs(workspace.Arena.CityToys:GetChildren()) do
	local b = p:GetAttribute("Rebuilt")
	if b and (ONLY == nil or b == ONLY) and p:IsA("BasePart") and p.MaterialVariant == ""
		and (p.Material == Enum.Material.SmoothPlastic or p.Material == Enum.Material.Plastic) then
		local mod, name = p.Name:match("^[^/]+/([^-]+)%-(.-)%d*$")
		local k = mod and kind(b, mod, name)
		if k == "plastic" then
			p.Material = Enum.Material.Plastic
		elseif k then
			p.Material = Enum.Material.SmoothPlastic; p.MaterialVariant = VARIANT[k]
		end
		if k then
			counts[k] = (counts[k] or 0) + 1; steps += 1
			if steps % STEP == 0 then task.wait(PAUSE) end
		end
	end
end
-- the soft wall shading (K.shade) on the newly dressed pieces, building by building
for _, p in ipairs(workspace.Arena.CityToys:GetChildren()) do
	local b = p:GetAttribute("Rebuilt")
	if b and (ONLY == nil or b == ONLY) and p:IsA("BasePart") then
		local n = K.shadePart(p)
		if n > 0 then counts.shade = (counts.shade or 0) + n; steps += n; if steps % STEP < n then task.wait(PAUSE) end end
	end
end
return counts
