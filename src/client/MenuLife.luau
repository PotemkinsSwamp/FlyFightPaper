-- What moves in the main menu's view (Alan 2027-01-02: "Give it some liveliness aswell"), all of it slow: two paper planes chasing each
-- other over the town and a third going its own way, seen through the hangar's mouth, and now and then a breeze that rocks your
-- plane on the runway and blows a few scraps of paper past it. (The mechanic, the stall and the chest move by themselves: HangarWalls.)
-- Only on this screen, only while the menu shows; a slow phone (low mode) gets the breeze alone. Driven by MenuDesk.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Aircraft = require(Root.Shared.Aircraft)
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
local PlaneLooks = require(script.Parent.PlaneLooks)
local Life = {}

-- The flyers: what they are and wear, their round (studs from your plane: right, up, toward the town; how wide, high and deep), seconds for
-- one round, and where on it they start. The first two are on one round: that is the chase.
local FLYERS = {
	{ class = "fighter", skin = "tiger_stripes", at = { 4, 33, 118 }, round = { 58, 9, 40 }, seconds = 13, from = 0 },
	{ class = "striker", skin = "galaxy", at = { 4, 33, 118 }, round = { 58, 9, 40 }, seconds = 13, from = -0.05 },
	{ class = "scout", skin = "checkered_flag", at = { -14, 52, 190 }, round = { -84, 9, 40 }, seconds = 19, from = 0.4 },
}
local BREEZE = { every = 7, lasts = 1.9, rock = 2.2, scraps = 7 } -- seconds, seconds, degrees, pieces of paper
local PAPER = { Color3.fromRGB(250, 244, 230), Color3.fromRGB(246, 196, 60), Color3.fromRGB(110, 180, 235), Color3.fromRGB(235, 120, 105) }

local folder, flyers, scraps, clock = nil, {}, {}, 0

local function path(f, t)
	local a = (t / f.seconds + f.from) * math.pi * 2
	return Vector3.new(f.at[1] + math.sin(a) * f.round[1], f.at[2] + math.sin(a * 2 + 0.6) * f.round[2], -f.at[3] + math.cos(a) * f.round[3])
end

-- One at a time, a moment apart: the menu is already up.
local function make()
	folder = Instance.new("Folder")
	folder.Name = "MenuLife"
	for i = 1, BREEZE.scraps do
		local scrap = Instance.new("Part")
		scrap.Name, scrap.Anchored, scrap.CanCollide, scrap.CanQuery, scrap.CanTouch, scrap.CastShadow = "Scrap", true, false, false, false, false
		scrap.Material, scrap.Color, scrap.Transparency = Enum.Material.SmoothPlastic, PAPER[i % #PAPER + 1], 1
		scrap.Size = Vector3.new(0.9 + i % 3 * 0.25, 0.04, 0.6 + i % 2 * 0.3)
		scrap.Parent, scraps[i] = folder, scrap
	end
	task.spawn(function()
		task.wait(1.5)
		for _, f in FLYERS do
			if Root:GetAttribute("LightMode") then return end
			local plane = Instance.new("Model")
			plane.Name = "MenuFlyer"
			plane:SetAttribute("Still", true)
			local root = Instance.new("Part")
			root.Name, root.Anchored, root.Transparency, root.Size = "Root", true, 1, Vector3.new(2, 1, 2)
			root.CanCollide, root.CanQuery, root.CanTouch, root.CFrame = false, false, false, CFrame.new(0, -520, 0)
			root.Parent, plane.PrimaryPart, plane.Parent = plane, root, workspace
			local loadout = Catalog:classLoadout(f.class, 50)
			local ok, made = pcall(function()
				if not Aircraft.build(plane, loadout, Catalog, true) then return false end
				PlaneLooks.fold(plane, loadout)
				return true
			end)
			if ok and made then
				plane.Parent = folder
				table.insert(flyers, { plane = plane, f = f })
				task.spawn(pcall, PlaneLooks.dressPreview, plane, f.skin) -- (its skin comes while it flies)
			else plane:Destroy() end
			task.wait(0.4)
		end
	end)
end

-- Every frame the view is up, with your plane (nil while it's built) and its own place.
function Life.step(dt, plane, spot)
	if not folder then make() end
	folder.Parent = workspace
	clock += dt
	for _, each in flyers do
		local here, next, after = path(each.f, clock), path(each.f, clock + 0.1), path(each.f, clock + 0.2)
		local ahead, turning = next - here, (after - next) - (next - here)
		-- (banked into its turn, as a plane flies it)
		local level = CFrame.lookAt(here, next)
		local bank = math.clamp(level:VectorToObjectSpace(turning).X / math.max(ahead.Magnitude, 0.01) * 22, -1.1, 1.1)
		each.plane:PivotTo(spot * level * CFrame.Angles(0, 0, -bank))
	end
	local t = clock % BREEZE.every - (BREEZE.every - BREEZE.lasts)
	local gust = t > 0 and math.sin(math.pi * t / BREEZE.lasts) ^ 2 or 0
	if plane then
		plane:PivotTo(spot * CFrame.Angles(math.rad(-0.35 * BREEZE.rock * gust), 0, math.rad(BREEZE.rock * gust * math.sin(t * 7))))
	end
	for i, scrap in scraps do
		local u = t > 0 and t / BREEZE.lasts * 1.25 - i * 0.035 or -1 -- (one behind the other, left to right over the runway)
		local on = u > 0 and u < 1
		scrap.Transparency = on and math.clamp(math.max(0.12 - u, u - 0.88) / 0.12, 0, 1) or 1
		if on then
			local hop = math.abs(math.sin(u * math.pi * (2 + i % 3) + i))
			scrap.CFrame = spot * CFrame.new(-30 + u * 62, -2.4 + hop * (1.5 + i % 4 * 0.8), -12 - i * 3.5 + math.sin(u * 5 + i) * 2) * CFrame.Angles(u * 9 + i, u * 6, u * 11 + i * 2)
		end
	end
end
function Life.stop() if folder then folder.Parent = nil end end

return Life
