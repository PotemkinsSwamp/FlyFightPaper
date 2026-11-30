--!nocheck
-- Puts a rebuilt building into the town in place of today's pieces (Edit, via execute_luau; town rebuild plan,
-- docs/plan/TOWN-REBUILD-PLAN.md). Set the four values below, then run.
--   BUILDING  today's piece prefix in Workspace.Arena.CityToys ("abacus-hall" for "abacus-hall/1-left-house")
--   BUILT     the rebuilt Model (a *_parts.luau script made it under Workspace.PilotCompare)
--   TO_TOWN   CFrame taking BUILT's frame to the town spot
--   BACK      true puts today's pieces back and removes the rebuilt ones
-- The rebuilt parts go in loose, named "<building>/<module>-<part>", like today's pieces, so the bots' hole finder
-- (AirRoutes), the winners' scene and the crash checks see them as the same building. Today's pieces move to
-- ServerStorage.TownOld.<building> (never sent to players), ready to come back.
local BUILDING = "abacus-hall"
local BUILT = workspace.PilotCompare.NewAbacusHall
local TO_TOWN = CFrame.new()
local BACK = false
-- Other piece kinds that are part of this building though not named after it (the bell tower's clock faces and
-- hands): stashed too when they stand inside its footprint.
local ALSO = {}
-- Names code looks up, kept as they are (src/client/TowerClock.luau turns parts named exactly these).
local KEEP = { ["clock-hour"] = true, ["clock-minute"] = true }

local toys = workspace.Arena.CityToys
local old = game:GetService("ServerStorage"):FindFirstChild("TownOld") or Instance.new("Folder")
old.Name = "TownOld"; old.Parent = game:GetService("ServerStorage")
local stash = old:FindFirstChild(BUILDING) or Instance.new("Folder")
stash.Name = BUILDING; stash.Parent = old

local function box(parts)
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in parts do
		local cf, s = p.CFrame, p.Size / 2
		local reach = (cf.RightVector * s.X):Abs() + (cf.UpVector * s.Y):Abs() + (cf.LookVector * s.Z):Abs()
		lo, hi = lo:Min(p.Position - reach), hi:Max(p.Position + reach)
	end
	return lo, hi
end
local function pieces(rebuilt)
	local out = {}
	for _, p in toys:GetChildren() do
		if p:IsA("BasePart") and p.Name:sub(1, #BUILDING + 1) == BUILDING .. "/" and (p:GetAttribute("Rebuilt") ~= nil) == rebuilt then
			table.insert(out, p)
		end
	end
	if not rebuilt and #out > 0 and #ALSO > 0 then
		local lo, hi = box(out)
		for _, p in toys:GetChildren() do
			local inside = p.Position.X > lo.X and p.Position.X < hi.X and p.Position.Z > lo.Z and p.Position.Z < hi.Z
			if p:IsA("BasePart") and table.find(ALSO, p.Name) and inside and not p:GetAttribute("Rebuilt") then table.insert(out, p) end
		end
	end
	return out
end

if BACK then
	for _, p in toys:GetChildren() do
		if p:GetAttribute("Rebuilt") == BUILDING then p:Destroy() end
	end
	for _, p in stash:GetChildren() do p.Parent = toys end
	return BUILDING .. ": today's pieces are back"
end

local today = pieces(false)
assert(#today > 0 or #stash:GetChildren() > 0, "no pieces named " .. BUILDING .. "/ in CityToys")
local oldLo, oldHi = box(#today > 0 and today or stash:GetChildren())
for _, p in toys:GetChildren() do if p:GetAttribute("Rebuilt") == BUILDING then p:Destroy() end end -- a re-run replaces the earlier copy
local added, n = {}, 0
for _, p in BUILT:GetDescendants() do
	if p:IsA("BasePart") then
		n += 1
		local q = p:Clone()
		q.Name = KEEP[p.Name] and p.Name or string.format("%s/%s-%s", BUILDING, p.Parent.Name, p.Name)
		q.CFrame = TO_TOWN * p.CFrame
		q.Anchored = true; q.CanTouch = false
		q:SetAttribute("Rebuilt", BUILDING) -- which building it belongs to (kept names have no prefix)
		q.Parent = toys
		table.insert(added, q)
	end
end
for _, p in today do p.Parent = stash end
local newLo, newHi = box(added)
local fmt = function(v) return string.format("(%.1f, %.1f, %.1f)", v.X, v.Y, v.Z) end
return string.format("%s: %d parts in, %d pieces stashed | today %s..%s | new %s..%s", BUILDING, n, #today,
	fmt(oldLo), fmt(oldHi), fmt(newLo), fmt(newHi))
