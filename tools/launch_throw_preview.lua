-- The launch throw in Studio's Edit, without Play (docs/workshop/launch-throw.md): runs the game's own throw
-- (src/client/LaunchThrow.luau, src/shared/LaunchThrowMoves.luau, loaded fresh each run) on DeskNorth3 with a
-- stand-in for everything the running game supplies: a kid built here, Roblox's sit read from its clip, and the real
-- plane's takeoff worked out from the rules.
-- For checking poses and the camera by stills; nothing is saved, clean() removes every piece.
-- _G.EMOTE.frame(clock) draws one frame (as tools/emote_preview.py asks), peek(t, from, to) a still from the side,
-- check() the numbers. The body: _G.LAUNCH_BODY = { outfit = id } or { user = id }, plus plain = true for the plain
-- body wearing their head, hair, hats and clothes; none: a plain blocky test kid. Also in it: desk = "DeskSouth2",
-- speed = the plane's speed (110), pieces = false (no door pieces: what the game shows when they won't load) or
-- "cut" (cut off the hangar's mesh here instead of loading the uploaded pieces), real = true (frame(clock) takes
-- real seconds, as the game plays it, for a video at the game's pace).
local LEAD = 0.3 -- seconds of the desk view before the throw starts
local VIEW = { back = 22.8, up = 6, ahead = 60, fov = 77 } -- the chase camera at the desk (ChaseCamera.VIEW)
local SIT = "rbxassetid://2506281703" -- Roblox's R15 sit, held at 0.2 s (src/server/AvatarService.luau)

local Players = game:GetService("Players")
local AssetService = game:GetService("AssetService")
local Root = game.ReplicatedStorage.FlyFightPaper
if _G.EMOTE and _G.EMOTE.clean then _G.EMOTE.clean() end
local E = {}
_G.EMOTE = E
local camera = workspace.CurrentCamera
local home = { cf = camera.CFrame, fov = camera.FieldOfView }
local function fresh(module)
	local copy = module:Clone()
	copy.Parent = module.Parent
	local ok, result = pcall(require, copy)
	copy:Destroy()
	return assert(ok and result, result)
end
local Throw = fresh(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.LaunchThrow)
Throw.Moves = fresh(Root.Shared.LaunchThrowMoves)
local Moves = Throw.Moves
local Gameplay = require(Root.Generated.Gameplay)
local Rules = require(Root.Shared.ServiceRules)
local body = _G.LAUNCH_BODY or {}

-- The stage: the plane's spot in the desk's hangar, as FlightService places it.
local desk = workspace.Arena[body.desk or "DeskNorth3"]
local deskHome = CFrame.new(desk.Position + Vector3.new(0, desk.Size.Y / 2 + 2.8, 0)) * CFrame.Angles(0, desk.Name:find("North") and math.pi or 0, 0)
local spot = deskHome * CFrame.new(0, 0, Gameplay.service.hangar_back_studs)
local stage = assert(Throw.stage(spot), "no desk, chair or hangar at the spot")
local hangar = stage.hangar

-- The kid, built as AvatarService does.
local look
if body.outfit then look = Players:GetHumanoidDescriptionFromOutfitIdAsync(body.outfit)
elseif body.user then look = Players:GetHumanoidDescriptionFromUserIdAsync(body.user)
else
	look = Instance.new("HumanoidDescription")
	local skin, shirt, legs = Color3.fromRGB(234, 184, 146), Color3.fromRGB(196, 40, 28), Color3.fromRGB(13, 105, 172)
	look.HeadColor, look.LeftArmColor, look.RightArmColor, look.TorsoColor, look.LeftLegColor, look.RightLegColor = skin, skin, skin, shirt, legs, legs
end
look = require(Root.Shared.AvatarLook).trim(look)
if body.plain then look = Throw.plainLook(look) end
local kid = Players:CreateHumanoidModelFromDescription(look, Enum.HumanoidRigType.R15)
Throw.toDeskHeight(kid)
-- Roblox's sit at 0.2 s as each joint's turn (extra bones in the clip passed down to the next real part).
local seated = {}
do
	local jointed, scale = {}, kid:GetScale()
	for _, j in kid:GetDescendants() do
		local part = j:IsA("Motor6D") and j.Part1 or j:IsA("AnimationConstraint") and j.Attachment1 and j.Attachment1.Parent
		if part then jointed[part.Name] = true end
	end
	local keys = game:GetService("KeyframeSequenceProvider"):GetKeyframeSequenceAsync(SIT):GetKeyframes()
	table.sort(keys, function(a, b) return a.Time < b.Time end)
	local function turnsOf(key)
		local out = {}
		local function walk(pose, carried)
			for _, child in pose:GetChildren() do
				if not child:IsA("Pose") then continue end
				if jointed[child.Name] then
					out[child.Name] = carried * CFrame.new(child.CFrame.Position * scale) * child.CFrame.Rotation
					walk(child, CFrame.identity)
				else
					walk(child, carried * child.CFrame.Rotation)
				end
			end
		end
		for _, top in key:GetChildren() do if top:IsA("Pose") then walk(top, CFrame.identity) end end
		return out
	end
	local a, b = keys[1], keys[1]
	for _, key in keys do if key.Time <= 0.2 then a = key end; if key.Time >= 0.2 and b.Time < 0.2 then b = key end end
	local ta, tb = turnsOf(a), turnsOf(b)
	local s = b.Time > a.Time and (0.2 - a.Time) / (b.Time - a.Time) or 0
	for name in jointed do seated[name] = (ta[name] or CFrame.identity):Lerp(tb[name] or ta[name] or CFrame.identity, s) end
end
local double = assert(Throw.double(kid, seated, stage), "the moves can't pose this body")

-- The real plane: the starter plane waiting in the hangar, and its takeoff by the game's rules (it starts on the click).
local catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog))
local real = Instance.new("Model")
local realRoot = Instance.new("Part")
realRoot.Name, realRoot.Anchored, realRoot.Transparency, realRoot.Parent = "Root", true, 1, real
assert(fresh(Root.Shared.Aircraft).build(real, catalog:starterLoadout(), catalog, true))
real.PrimaryPart = realRoot
real:PivotTo(spot)
local copy, planeSize = Throw.planeCopy(real)
local SPEED = body.speed or 110
local legs = Rules.takeoff(spot * CFrame.new(0, 0, -Gameplay.service.hangar_back_studs), Gameplay.service, SPEED)
local TAKEOFF = legs[1].seconds + legs[2].seconds
local function realAt(tau)
	local from = spot
	for i, leg in legs do
		if tau < leg.seconds then
			local s = tau / leg.seconds
			return from:Lerp(leg.cframe, i == 1 and s * s or s)
		end
		tau -= leg.seconds
		from = leg.cframe
	end
	return from * CFrame.new(0, 0, -SPEED * tau)
end

-- The hangar's doors: the uploaded cut as the game loads it, or (pieces = "cut") cut off its mesh here: the shell
-- without its back plate and the plate's two halves; corners left behind keep each piece the hangar's own box.
local made = {}
local function cutCopy(part, keep)
	local mesh = AssetService:CreateEditableMeshAsync(Content.fromUri(part.MeshId))
	for _, f in mesh:GetFaces() do
		local ids = mesh:GetFaceVertices(f)
		if not keep(mesh:GetPosition(ids[1]), mesh:GetPosition(ids[2]), mesh:GetPosition(ids[3])) then mesh:RemoveFace(f) end
	end
	local piece = AssetService:CreateMeshPartAsync(Content.fromObject(mesh))
	piece.Anchored, piece.CanCollide, piece.CanQuery, piece.CanTouch = true, false, false, false
	piece.Size, piece.CFrame = part.Size, part.CFrame
	for _, d in part:GetChildren() do d:Clone().Parent = piece end
	table.insert(made, piece)
	return piece
end
local pieces
if body.pieces == "cut" then
	pieces = {}
	for _, key in { "shell", "left", "right" } do
		pieces[key] = cutCopy(hangar, function(a, b, c)
			local nz, zc, xc = (b - a):Cross(c - a).Unit.Z, (a.Z + b.Z + c.Z) / 3, (a.X + b.X + c.X) / 3
			local back = hangar.MeshSize.Z / 2
			local plate = (math.abs(zc - back) < 0.5 and nz > 0.9) or (math.abs(zc - (back - 22.35)) < 0.5 and nz < -0.9)
			return (not plate and "shell" or xc < 0 and "left" or "right") == key
		end)
	end
elseif body.pieces ~= false then
	pieces = Throw.hangarPieces(hangar) -- the uploaded cut, as the game loads it
	for _, piece in pieces or {} do table.insert(made, piece) end
end

local moves = Throw.moves(double, stage, planeSize, VIEW)
local scene = Throw.scene(stage, double, moves, copy, pieces, nil)
E.reach = moves.reach
local FIRE = math.max(0, Moves.RELEASE_AT + 1 - TAKEOFF) -- when the game sends the launch (LaunchThrow's FLIGHT)
local function realNow(t) -- `t`: the moves' own second
	local now = Moves.seconds(t)
	local cf = realAt(math.max(now - FIRE, 0))
	local focus = cf.Position + Vector3.yAxis * 2
	return { cf = cf, chase = CFrame.lookAt(focus - cf.LookVector * VIEW.back + Vector3.yAxis * VIEW.up, focus + cf.LookVector * VIEW.ahead), fov = VIEW.fov,
		total = math.max(FIRE + TAKEOFF - Moves.RELEASE_AT, 0.5), hurry = math.clamp((now - FIRE - TAKEOFF) / 0.3, 0, 1) }
end
-- `clock`: the moves' own second plus the lead (stills are asked for by the moves' seconds).
function E.frame(clock)
	local t = math.max(clock - LEAD, 0)
	if body.real then t = Moves.clock(t) end
	scene.frame(t, realNow(t))
	task.wait(0.05)
	return "ok"
end
-- A still at the throw's own second `t`, seen from `from` looking at `to` (world), for checking a pose.
function E.peek(t, from, to, fov)
	scene.frame(t, realNow(t))
	for handle, rider in double.riders do handle.Transparency = rider.was end
	stage.chairMesh.LocalTransparencyModifier = 0
	camera.FieldOfView = fov or 50
	camera.CFrame = CFrame.lookAt(from, to)
	task.wait(0.05)
	return "ok"
end
function E.check()
	local n = moves.check()
	return string.format("reach x%.2f; arm %.1f studs; right hand short of its target at most %.2f studs (t=%.2f); hand to plane grip at the grab %.2f; hand off its ear spot at the wind-up %.2f; lens nearest the head %.2f of its clear distance (%.0f studs; t=%.2f); deepest into the chair's back %.1f studs (%s, t=%.2f); head's front past the hangar's opening %.1f studs (head %.0f deep); takeoff %.2f s, launch sent at %.2f s, release at %.2f s",
		n.reach, n.arm, n.short, n.shortAt, n.grabGap, n.earGap, n.nearest, moves.clear, n.nearestAt, n.deepest, n.deepestPart, n.deepestAt, n.headIn, double.rig.sizes.Head.Z, TAKEOFF, FIRE, Moves.RELEASE_AT)
end
function E.clean()
	scene.stop()
	double.model:Destroy()
	real:Destroy()
	for _, piece in made do piece:Destroy() end
	camera.CFrame, camera.FieldOfView = home.cf, home.fov
	_G.EMOTE = nil
	task.wait(0.2) -- set last and after a wait: set first, Studio's camera stayed Scriptable
	camera.CameraType = Enum.CameraType.Fixed
end
return string.format("ready: reach x%.2f, arm %.1f studs, plane %s", moves.reach, moves.arm, tostring(planeSize))
