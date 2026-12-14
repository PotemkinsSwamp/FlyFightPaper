-- Director (Studio only, a marketing tool; players never see it): record a real match, replay it exactly with the
-- game's own planes, skins, trails, shots, shreds and crumples, and film it with a scripted camera.
-- Plan: docs/plan/MARKETING-CREATIVE-PLAN.md. Rules: docs/systems/director.md.
-- Replay is one-way: the live planes are put away (and their shots ignored) until Play stops.
-- ponytail: a take lives only for this Play session; saving takes across sessions comes when a scene needs it.
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local Http = game:GetService("HttpService")
local Root = RS:WaitForChild("FlyFightPaper")
local Aircraft = require(Root.Shared.Aircraft)
local Catalog -- made in start (Studio only)

local Director = {}
local RATE = 1 / 30 -- samples a second while recording; the replay blends between them every frame
local SKIP = { Message = true } -- attributes not copied to the replay planes (a pilot's speech line)

local planes, camera -- set in start (Studio only)
local take -- { start, length, planes = {name = {times, frames, sets, size}}, events = {{t, list}} }
local recording, playing -- connections while recording; the replay's state while playing
local ghosts = {} -- name -> replay model
local away = {} -- live planes put away during a replay
local effects -- CombatEffects (its replay door), set by start

local function now() return workspace:GetServerTimeNow() end

------------------------------------------------------------------ recording
local function track(model, t)
	local root = model:FindFirstChild("Root")
	local p = take.planes[model.Name]
	if not p then
		p = { times = {}, frames = {}, sets = {}, size = root and root.Size or Vector3.one }
		take.planes[model.Name] = p
	end
	-- Every attribute as it is now (a new plane, or the same name back after a fold), then each change as it happens.
	local all = model:GetAttributes()
	all.Rebuild = true -- (not an attribute: tells the replay to build this plane fresh here)
	table.insert(p.sets, { t = t, all = all })
	return model.AttributeChanged:Connect(function(key)
		if take and recording then table.insert(p.sets, { t = now() - take.start, key = key, value = model:GetAttribute(key) }) end
	end)
end

function Director.record()
	if recording then return Director.stop() end
	assert(planes, "no planes folder yet")
	take = { start = now(), length = 0, planes = {}, events = {} }
	recording = {}
	for _, model in planes:GetChildren() do table.insert(recording, track(model, 0)) end
	table.insert(recording, planes.ChildAdded:Connect(function(model)
		if take and recording then table.insert(recording, track(model, now() - take.start)) end
	end))
	local function heard(list)
		if take and recording then table.insert(take.events, { t = now() - take.start, list = list }) end
	end
	table.insert(recording, Root:WaitForChild("CombatEvents").OnClientEvent:Connect(heard))
	table.insert(recording, Root:WaitForChild("CombatCosmetics").OnClientEvent:Connect(heard))
	local last = -1
	table.insert(recording, RunService.Heartbeat:Connect(function()
		local t = now() - take.start
		if t - last < RATE then return end
		last = t
		for _, model in planes:GetChildren() do
			local root, p = model:FindFirstChild("Root"), take.planes[model.Name]
			if root and p then table.insert(p.times, t); table.insert(p.frames, root.CFrame) end
		end
		take.length = t
	end))
	return "recording"
end

function Director.stop()
	if recording then for _, c in recording do c:Disconnect() end end
	recording = nil
	if playing then Director.cut() end
	return take and string.format("take: %.1f s, %d planes, %d event batches", take.length, Director.count(), #take.events) or "no take"
end

function Director.recording() return recording ~= nil end

function Director.count()
	local n = 0
	for _ in (take and take.planes or {}) do n += 1 end
	return n
end

-- Where a plane is at time t, blended between the two samples around it; nil outside its recording.
local function at(p, t, hint)
	local times = p.times
	if #times == 0 or t < times[1] or t > times[#times] then return nil, 1 end
	local i = math.clamp(hint or 1, 1, #times)
	if times[i] > t then i = 1 end
	while i < #times and times[i + 1] <= t do i += 1 end
	if i == #times then return p.frames[i], i end
	local k = (t - times[i]) / math.max(times[i + 1] - times[i], 1e-3)
	return p.frames[i]:Lerp(p.frames[i + 1], k), i
end
Director.at = at

------------------------------------------------------------------ replay planes
local function build(name, attrs, p)
	if ghosts[name] then ghosts[name]:Destroy() end
	local model = Instance.new("Model")
	model.Name = name
	local root = Instance.new("Part")
	root.Name, root.Size, root.Transparency = "Root", p.size, 1
	root.Anchored, root.CanCollide, root.CanQuery, root.CanTouch = true, false, false, false
	root.Parent = model
	model.PrimaryPart = root
	for key, value in attrs do if not SKIP[key] and key ~= "Rebuild" then model:SetAttribute(key, value) end end
	for key, value in (playing.dress[name] or {}) do model:SetAttribute(key, value) end -- a scene's own skin or trail
	local ok, loadout = pcall(Http.JSONDecode, Http, attrs.LoadoutData or "")
	if ok and type(loadout) == "table" then pcall(Aircraft.build, model, loadout, Catalog, false) end
	ghosts[name] = model -- (first: putAway must know it as ours when it lands in the folder)
	model.Parent = planes -- the game's own looks, trails and deaths take it from here
	return model
end

local function putAway(model)
	if ghosts[model.Name] == model or away[model] then return end
	away[model] = true
	task.defer(function() if model.Parent == planes then model.Parent = nil end end)
end

------------------------------------------------------------------ the camera
local WIDE = Vector3.new(0, 590, 1080) -- high over the room (DevTools view 2)
local function rootOf(name)
	local g = name and ghosts[name]
	return g and g:FindFirstChild("Root")
end

-- One shot of the list: where the camera is and what it looks at this frame (t: the take's clock; r: seconds into
-- the replay, the clock the shot list is written on). A still camera keeps its spot for the whole shot.
local function frame(shot, t, r)
	local root = rootOf(shot.on)
	if not root then return nil end
	local cf, pos = root.CFrame, root.Position
	local kind = shot.cam
	if kind == "chase" then
		return CFrame.lookAt(cf:PointToWorldSpace(Vector3.new(0, 9, 38)), pos + cf.LookVector * 70)
	elseif kind == "back" then -- in front, looking back past the plane at whoever is behind it
		return CFrame.lookAt(cf:PointToWorldSpace(Vector3.new(0, 7, -34)), pos - cf.LookVector * 60)
	elseif kind == "shoulder" then -- behind and beside, looking at its target (or ahead)
		local target = rootOf(shot.to)
		local aim = target and target.Position or pos + cf.LookVector * 120
		return CFrame.lookAt(cf:PointToWorldSpace(Vector3.new(9, 6, 24)), aim)
	elseif kind == "side" then
		return CFrame.lookAt(cf:PointToWorldSpace(Vector3.new(30, 5, -6)), pos)
	elseif kind == "pass" or kind == "hold" or kind == "wide" or kind == "orbit" then
		if not shot.spot then
			if kind == "pass" then -- where the plane will be `lead` seconds from now, a little to the side: it rips past
				local p = take.planes[shot.on]
				local ahead = p and at(p, t + (shot.lead or 1.2)) or cf
				shot.spot = ahead:PointToWorldSpace(Vector3.new(shot.side or 16, 4, 0))
			elseif kind == "wide" then
				shot.spot = shot.from or WIDE
			else -- hold / orbit: a still spot near where it is now
				shot.spot = cf:PointToWorldSpace(Vector3.new(shot.side or 22, 8, -10))
				shot.centre = pos
			end
		end
		if kind == "orbit" then
			local a = (r - (shot.at or 0)) * (shot.turn or 0.35)
			local r = shot.radius or 45
			return CFrame.lookAt(shot.centre + Vector3.new(math.cos(a) * r, 10, math.sin(a) * r), shot.centre)
		end
		return CFrame.lookAt(shot.spot, pos)
	end
	return nil
end

------------------------------------------------------------------ replay
-- No screen writing: every screen the game shows (it may turn its own back on, so this runs every frame).
local function hideScreens(hide)
	local gui = Players.LocalPlayer:FindFirstChild("PlayerGui")
	if hide then
		playing.screens = playing.screens or {}
		for _, s in (gui and gui:GetChildren() or {}) do
			if s:IsA("ScreenGui") and s.Enabled then s.Enabled = false; table.insert(playing.screens, s) end
		end
	else
		for _, s in playing.screens or {} do s.Enabled = true end
	end
	pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.All, not hide)
end

-- options: from, to (seconds of the take), shots (the camera list), hero (plain chase when there is no list),
-- dress ({name = {Skin=, Trail=}}). Returns how long it will run.
function Director.replay(options)
	assert(take and take.length > 0, "record a take first")
	if recording then Director.stop() end
	if playing then Director.cut() end
	options = options or {}
	playing = { from = options.from or 0, to = math.min(options.to or take.length, take.length), dress = options.dress or {},
		shots = options.shots or { { at = 0, cam = "chase", on = options.hero or Director.heroes()[1] } },
		start = now(), sets = {}, hints = {}, event = 1, shot = 0 }
	for _, s in playing.shots do s.spot, s.centre = nil, nil end
	Root:SetAttribute("DevReplaying", true) -- CombatEffects stops drawing the live match
	for _, model in planes:GetChildren() do putAway(model) end
	playing.added = planes.ChildAdded:Connect(putAway)
	hideScreens(true)
	-- Each plane as it was at the replay's first second: its attributes so far, then built if it was there.
	for name, p in take.planes do
		local attrs, index = {}, 1
		while p.sets[index] and p.sets[index].t <= playing.from do
			local set = p.sets[index]
			if set.all then attrs = table.clone(set.all) else attrs[set.key] = set.value end
			index += 1
		end
		playing.sets[name] = { attrs = attrs, index = index }
		if at(p, playing.from) then build(name, attrs, p) end
	end
	while take.events[playing.event] and take.events[playing.event].t < playing.from do playing.event += 1 end
	camera.CameraType = Enum.CameraType.Scriptable
	return playing.to - playing.from
end

local function step()
	if not playing then return end
	local t = playing.from + (now() - playing.start)
	if t > playing.to then return Director.cut() end
	for name, p in take.planes do
		local state = playing.sets[name]
		-- Attribute changes up to now; a fresh plane (or one back from a fold) is built again.
		while p.sets[state.index] and p.sets[state.index].t <= t do
			local set = p.sets[state.index]
			state.index += 1
			local ghost = ghosts[name]
			if set.all then
				state.attrs = table.clone(set.all)
				build(name, state.attrs, p)
			else
				local was = state.attrs.State
				state.attrs[set.key] = set.value
				if ghost and not SKIP[set.key] and not (playing.dress[name] and playing.dress[name][set.key]) then ghost:SetAttribute(set.key, set.value) end
				if set.key == "State" and was == "DESTROYED" and set.value ~= "DESTROYED" then build(name, state.attrs, p) end
				if set.key == "LoadoutData" then build(name, state.attrs, p) end
			end
		end
		local cf, hint = at(p, t, playing.hints[name])
		playing.hints[name] = hint
		local ghost = ghosts[name]
		if cf and not ghost then ghost = build(name, state.attrs, p) end
		if ghost and cf then ghost.Root.CFrame = cf end
		if ghost and not cf then ghost:Destroy(); ghosts[name] = nil end
	end
	-- The shots, hits and folds heard while recording, moved onto this replay's clock.
	local shift = playing.start - playing.from - take.start
	while take.events[playing.event] and take.events[playing.event].t <= t do
		local list = {}
		for _, e in take.events[playing.event].list do
			e = table.clone(e)
			if e.time then e.time += shift end
			if e.expires then e.expires += shift end
			table.insert(list, e)
		end
		playing.event += 1
		if effects and effects.replay then effects.replay(list) end
	end
	playing.placed = t
	hideScreens(true)
	-- The camera: the last shot whose time has come; a new shot is a hard cut.
	local shots, i, r = playing.shots, 0, t - playing.from
	for n, s in shots do if (s.at or 0) <= r then i = n end end
	local shot = shots[i]
	local want = shot and frame(shot, t, r)
	if want then
		if i ~= playing.shot or not shot.smooth then camera.CFrame = want
		else camera.CFrame = camera.CFrame:Lerp(want, 0.25) end
		camera.FieldOfView = shot.fov or 70
	end
	playing.shot = i
end

-- Stop the replay (the live planes stay away until Play stops).
function Director.cut()
	if not playing then return end
	hideScreens(false)
	if playing.added then playing.added:Disconnect() end
	for name, g in ghosts do g:Destroy(); ghosts[name] = nil end
	camera.FieldOfView = 70
	playing = nil
end

-- The planes in the take, most folds first (the likely heroes), from the death messages heard.
function Director.heroes()
	local folds = {}
	for name in (take and take.planes or {}) do folds[name] = 0 end
	for _, batch in (take and take.events or {}) do
		for _, e in batch.list do
			if e.kind == "death" and e.killerId and folds[e.killerId] then folds[e.killerId] += 1 end
		end
	end
	local names = {}
	for name in folds do table.insert(names, name) end
	table.sort(names, function(a, b) return folds[a] > folds[b] or (folds[a] == folds[b] and a < b) end)
	return names, folds
end

-- What happened in the take, for picking a scene: every fold and crash with its second.
function Director.log()
	local lines = {}
	for _, batch in (take and take.events or {}) do
		for _, e in batch.list do
			if e.kind == "death" then
				table.insert(lines, string.format("%.1f s  %s down (%s) by %s", batch.t, tostring(e.victimId), tostring(e.cause or e.weapon or "?"), tostring(e.killerId)))
			end
		end
	end
	return table.concat(lines, "\n")
end

-- Proof the replay is exact: how far each replayed plane is from its recording right now (studs).
function Director.check()
	if not playing then return "not playing" end
	local t, worst, n = playing.placed or playing.from, 0, 0 -- (the second the planes were last placed)
	for name, g in ghosts do
		local cf = at(take.planes[name], t)
		if cf then worst = math.max(worst, (g.Root.Position - cf.Position).Magnitude); n += 1 end
	end
	return string.format("t=%.2f, %d planes, worst gap %.3f studs", t, n, worst)
end

function Director.start(combatEffects)
	if not RunService:IsStudio() then return end
	effects = combatEffects
	Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
	camera = workspace.CurrentCamera
	task.spawn(function() planes = workspace:WaitForChild("Planes") end) -- never holds up the game's start
	RunService:BindToRenderStep("Director", Enum.RenderPriority.Last.Value, step)
	-- A door for Studio's command bar and tools (they run in their own world and can't share this module's table).
	local door = Instance.new("BindableFunction")
	door.Name = "DirectorControl"
	door.OnInvoke = function(action, ...)
		local f = Director[action]
		return f and f(...)
	end
	door.Parent = Players.LocalPlayer:WaitForChild("PlayerScripts")
end

return Director
