-- The hangar furniture seen from the desk camera in Studio's EDIT mode, with no Play (docs/workshop/lessons.md, "World
-- pieces can be previewed in Edit"). Needs Rojo connected (today's HangarWalls in Studio), Assets.HangarBoards in the
-- place (prep-boards.lua) and the 12 numbered hangars 95 studs long (Size 110, 50, 95, moved 12.5 toward the room).
-- Store this as a ModuleScript `ServerStorage.ClaudePreview`, then from the Studio tools:
--   require(game.ServerStorage.ClaudePreview:Clone())({})               -- build your hangar, aim the camera; then screen_capture
--   require(game.ServerStorage.ClaudePreview:Clone())({ others = true }) -- all 12 hangars, with stand-in planes
--   require(game.ServerStorage.ClaudePreview:Clone())({ clean = true })  -- put everything back
-- Options: name, full, health, lift, liftMax, daily (a missions list), yaw (degrees, looking around), planeY, desk (a
-- desk's name), others, fov and back (the desk camera's lens and distance: 72 and 24 in the game; Astra proposes 79, 22.4).
-- Edit keeps OLD copies of modules it has already run (LaunchThrow, PaperUI...): only HangarWalls is run fresh here. If
-- another module changed, lend the old table the new function first. Remove ServerStorage.ClaudePreview before any save.
return function(o)
	o = o or {}
	local C = game.StarterPlayer.StarterPlayerScripts.FlyFightPaper
	for _, x in workspace:GetChildren() do
		if x.Name == "HangarWalls" or x.Name == "ClaudePlane" or (x.Name == "Planes" and x:GetAttribute("Claude")) then x:Destroy() end
	end
	local CoreGui = game:GetService("CoreGui")
	local host = CoreGui:FindFirstChild("ClaudeBoards"); if host then host:Destroy() end
	local cam = workspace.CurrentCamera
	if o.clean then cam.FieldOfView = 70; return "clean" end
	host = Instance.new("Folder"); host.Name = "ClaudeBoards"; host.Parent = CoreGui
	local clone = C.HangarWalls:Clone(); clone.Name = "HangarWallsPreview"; clone.Parent = C
	local ok, HW = pcall(require, clone); clone:Destroy()
	if not ok then return "require failed: " .. tostring(HW) end
	local desks = {}
	for _, d in workspace.Arena:GetChildren() do if d:IsA("BasePart") and d.Name:match("^Desk%a+%d+$") and HW.hangarOf(d.Name) then table.insert(desks, d.Name) end end
	table.sort(desks)
	local mineDesk = o.desk or desks[1]
	local function fake(name, parent, desk, shown, health, full)
		local plane = Instance.new("Model"); plane.Name = name
		local root = Instance.new("Part"); root.Name, root.Anchored, root.Size, root.Transparency = "Root", true, Vector3.new(8, 0.4, 8), 1
		root.CanCollide, root.CanQuery = false, false
		local h = HW.hangarOf(desk)
		root.CFrame = h.CFrame * CFrame.new(0, -h.Size.Y / 2 + (o.planeY or 2.8), 60 - h.Size.Z / 2); root.Parent = plane
		for k, v in { State = "DESK", Desk = desk, OwnerId = 0, DisplayName = shown, Health = health, MaxHealth = full, OriginalHealth = full, Lift = o.lift or 90, LiftMax = o.liftMax or 90 } do plane:SetAttribute(k, v) end
		plane.Parent = parent
		return plane, root
	end
	local plane, root = fake("ClaudePlane", workspace, mineDesk, "Me", o.health or 120, o.full or 120)
	pcall(function() -- the starter plane, so the camera is judged against a real one
		local Root = game.ReplicatedStorage.FlyFightPaper
		local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
		require(Root.Shared.Aircraft).build(plane, Catalog:starterLoadout(), Catalog, true)
	end)
	if o.others then
		local folder = Instance.new("Folder"); folder.Name = "Planes"; folder:SetAttribute("Claude", true); folder.Parent = workspace
		for i, desk in desks do if desk ~= mineDesk then fake("Bot" .. i, folder, desk, "Mix " .. i, 60 + 20 * (i % 5), 200) end end
	end
	local SCALE = { Health = { 60, 340 }, Lift = { 45, 120 } }
	local walls = HW.new(host, { goals = function() end, pit = function() end, name = function() return o.name or "Loadout 1" end,
		boxes = function(stat, value) if value <= 0 then return 0 end; local l, h = SCALE[stat][1], SCALE[stat][2]; return math.clamp(math.ceil(5 * (value - l) / (h - l)), 1, 5) end })
	walls.missions({ daily = o.daily or {
		{ kind = "total", action = "assists", count = 7, progress = 0 },
		{ kind = "feat", action = "paper", threshold = 350, count = 1, progress = 0, match = 0 },
		{ kind = "total", action = "minutes", count = 20, progress = 0 } } })
	local ok2, err = pcall(function() for _ = 1, (o.others and 16 or 2) do walls.update(plane, true); task.wait(0.15) end end)
	local body = root.CFrame
	local focus, aim = body.Position + Vector3.yAxis * 2, body.LookVector
	local yaw = CFrame.Angles(0, math.rad(o.yaw or 0), 0)
	cam.CameraType = Enum.CameraType.Scriptable
	local at = focus - aim * (o.back or 24) + Vector3.yAxis * 6
	cam.CFrame = CFrame.new(at) * yaw * (CFrame.lookAt(at, focus + aim * 60) - at)
	cam.FieldOfView = o.fov or 72
	local n = 0
	for _, x in workspace:GetChildren() do if x.Name == "HangarWalls" then n += 1 end end
	return ("ok %s %s rooms %d desks %d mine %s view %s"):format(tostring(ok2), tostring(err), n, #desks, mineDesk, tostring(cam.ViewportSize))
end
