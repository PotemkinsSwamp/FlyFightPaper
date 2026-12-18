-- The hangar boards seen from the desk camera in Studio's EDIT mode, with no Play (docs/workshop/lessons.md, "World
-- pieces can be previewed in Edit"). Needs Rojo connected (today's HangarWalls in Studio) and Assets.HangarBoards in
-- the place (prep-boards.lua). Store this as a ModuleScript `ServerStorage.ClaudePreview`, then from the Studio tools:
--   require(game.ServerStorage.ClaudePreview:Clone())({})            -- build and aim the camera; then screen_capture
--   require(game.ServerStorage.ClaudePreview:Clone())({ clean = true }) -- put everything back
-- Options: name, full, health, lift, liftMax, daily (a missions list), yaw (degrees), planeY, others = true (all 12
-- hangars, with stand-in planes), fov and back (the desk camera's lens and distance: 72 and 24 in the game), desk.
-- NOTE: the copy in Studio (ServerStorage.ClaudePreview) is newer than the code below: it furnishes through
-- workspace.Planes stand-ins and HW.hangarOf; rebuild it from the session notes if Studio loses it.
-- Edit keeps OLD copies of modules it has already run (LaunchThrow, PaperUI...): only HangarWalls is run fresh here. If
-- another module changed, lend the old table the new function first (as done for Throw.hangarAt on 2026-12-18).
-- Remove ServerStorage.ClaudePreview before any place save.
return function(o)
	o = o or {}
	local C = game.StarterPlayer.StarterPlayerScripts.FlyFightPaper
	for _, n in { "HangarWalls", "ClaudePlane" } do local x = workspace:FindFirstChild(n); if x then x:Destroy() end end
	local CoreGui = game:GetService("CoreGui")
	local host = CoreGui:FindFirstChild("ClaudeBoards"); if host then host:Destroy() end
	local Throw = require(C.LaunchThrow)
	local hangar
	for _, t in workspace.Arena.CityToys:GetChildren() do if t.Name == "desk-hangar" and t.Size.X > 100 then hangar = t break end end
	local cam = workspace.CurrentCamera
	if o.clean then cam.FieldOfView = 70; return "clean" end
	host = Instance.new("Folder"); host.Name = "ClaudeBoards"; host.Parent = CoreGui
	local clone = C.HangarWalls:Clone(); clone.Name = "HangarWallsPreview"; clone.Parent = C
	local ok, HW = pcall(require, clone); clone:Destroy()
	if not ok then return "require failed: " .. tostring(HW) end
	local plane = Instance.new("Model"); plane.Name = "ClaudePlane"
	local root = Instance.new("Part"); root.Name, root.Anchored, root.Size, root.Transparency = "Root", true, Vector3.new(8, 0.4, 8), 1
	root.CanCollide, root.CanQuery = false, false
	-- (the parked plane: 2.8 above the hangar box's floor, measured in Play 2026-12-18; 35 studs from its back wall)
	root.CFrame = hangar.CFrame * CFrame.new(0, -hangar.Size.Y / 2 + (o.planeY or 2.8), hangar.Size.Z / 2 - 35); root.Parent = plane
	for k, v in { State = "DESK", Health = o.health or 120, MaxHealth = o.maxHealth or 120, OriginalHealth = o.full or 120, Lift = o.lift or 90, LiftMax = o.liftMax or 90 } do plane:SetAttribute(k, v) end
	plane.Parent = workspace
	local SCALE = { Health = { 60, 340 }, Lift = { 45, 120 } }
	local walls = HW.new(host, { goals = function() end, name = function() return o.name or "Loadout 1" end,
		boxes = function(stat, value) if value <= 0 then return 0 end; local l, h = SCALE[stat][1], SCALE[stat][2]; return math.clamp(math.ceil(5 * (value - l) / (h - l)), 1, 5) end })
	walls.missions({ daily = o.daily or {
		{ kind = "total", action = "assists", count = 7, progress = 0 },
		{ kind = "feat", action = "paper", threshold = 350, count = 1, progress = 0, match = 0 },
		{ kind = "total", action = "minutes", count = 20, progress = 0 } } })
	local ok2, err = pcall(function() walls.update(plane, true); task.wait(0.5); walls.update(plane, true) end)
	local body = root.CFrame
	local focus, aim = body.Position + Vector3.yAxis * 2, body.LookVector
	local yaw = CFrame.Angles(0, math.rad(o.yaw or 0), 0)
	cam.CameraType = Enum.CameraType.Scriptable
	local at = focus - aim * 24 + Vector3.yAxis * 6
	cam.CFrame = CFrame.new(at) * yaw * (CFrame.lookAt(at, focus + aim * 60) - at)
	cam.FieldOfView = 72
	return ("ok %s %s boards %s view %s"):format(tostring(ok2), tostring(err), tostring(workspace:FindFirstChild("HangarWalls")), tostring(cam.ViewportSize))
end
