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
local library = {} -- cast: recorded planes' builds by name, kept for staged takes (Director.keep)
local lastTrack -- the last replay's screen positions (Director.track)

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
	if not hint or times[i] > t then -- (no hint, or going back: halve the range, the finder asks at any second)
		local lo, hi = 1, #times
		while lo < hi do
			local mid = (lo + hi + 1) // 2
			if times[mid] <= t then lo = mid else hi = mid - 1 end
		end
		i = lo
	end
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
local solid = RaycastParams.new() -- what stops a following camera: anything solid but the planes (set in start)
solid.RespectCanCollide = true
local function rootOf(name)
	local g = name and ghosts[name]
	return g and g:FindFirstChild("Root")
end

local function ease(k)
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

-- An actor's spot and heading at take second t, averaged over `lag` seconds around it (smooth, never jittery),
-- and where it really is now. Read from the take, not the models: the same every run.
local function subject(name, t, lag)
	local p = take.planes[name] or (take.tracks and take.tracks[name]) -- (a track: a staged shot the camera can ride)
	if not p or #p.times == 0 then return nil end
	local pos, look, n = Vector3.zero, Vector3.zero, 0
	for i = 0, 4 do
		-- (a window centred on now: the take is known ahead, so smoothing costs no delay. Trailing behind instead
		-- pushed a fast plane to the frame's edge.)
		local cf = at(p, math.clamp(t + (lag or 0) * (i / 4 - 0.5), p.times[1], p.times[#p.times]))
		if cf then pos += cf.Position; look += cf.LookVector; n += 1 end
	end
	if n == 0 then return nil end
	return pos / n, look.Unit, at(p, math.clamp(t, p.times[1], p.times[#p.times]))
end

-- One end of a "move" shot: where the camera stands and what it looks at (docs/systems/director.md, Rules).
local function framing(shot, v, t)
	local pos, look, cfNow = subject(v.on or shot.on, t, shot.lag or 0.25)
	if not pos then return nil end
	local stand
	if v.pos then stand = v.pos -- a still camera, or one end of a crane move
	else
		local off, space = v.off or Vector3.new(0, 9, 38), v.space or shot.space or "heading"
		local flatLook = Vector3.new(look.X, 0, look.Z)
		local over = space == "line" and subject((v.look and v.look.on) or "", t, shot.lag or 0.25)
		if space == "world" then stand = pos + off
		elseif over then -- over the shoulder: behind the plane on the line from what it looks at, so both stay in frame
			local back = pos - over
			back = back.Magnitude > 1 and back.Unit or -look
			local side = back:Cross(Vector3.yAxis)
			side = side.Magnitude > 0.1 and side.Unit or Vector3.xAxis
			stand = pos + back * off.Z + side * off.X + Vector3.yAxis * off.Y
		elseif space == "plane" then stand = (cfNow.Rotation + pos):PointToWorldSpace(off)
		else stand = CFrame.lookAt(pos, pos + (flatLook.Magnitude > 1e-3 and flatLook.Unit or Vector3.zAxis)):PointToWorldSpace(off) end
		local d = stand - pos -- (never inside a building: stop short of the first solid thing on the way out from the plane)
		-- (`through = true` on the shot skips this: a camera high above a plane that flies under the monorail would
		-- otherwise snap down to the beam for a moment)
		local hit = not shot.through and d.Magnitude > 1 and workspace:Raycast(pos, d, solid)
		-- (and rise as it is squeezed in, so the wall it stopped at does not fill the picture)
		if hit then stand = hit.Position - d.Unit * 4 + Vector3.yAxis * (1 - hit.Distance / d.Magnitude) * 16 end
	end
	local l = v.look or {}
	local lp, ll = subject(l.on or v.on or shot.on, t, shot.lag or 0.25)
	-- (look.pos: a fixed point in the room, for a still camera on something that is not a plane)
	local target = l.pos or ((lp or pos) + (ll or look) * (l.ahead or 0) + (l.off or Vector3.zero))
	if l.with then
		local wp = subject(l.with, t, shot.lag or 0.25)
		if wp then target = target:Lerp(wp, l.mix or 0.5) end
	end
	return stand, target, cfNow
end

-- One shot of the list: where the camera is and what it looks at this frame (t: the take's clock; r: seconds into
-- the replay, the clock the shot list is written on). A still camera keeps its spot for the whole shot.
local function frame(shot, t, r)
	if shot.cam == "move" or shot.cam == "path" then -- eased from one framing to another over the shot's length
		local a, b = shot.from, shot.to or shot.from
		local k = (r - (shot.at or 0)) / math.max(shot.len or 1, 0.01)
		k = shot.linear and math.clamp(k, 0, 1) or ease(k)
		if shot.cam == "path" then
			-- One unbroken move through several framings (keys = { { t = seconds into the shot, off, look = { ahead },
			-- fov }, ... }): the camera glides through them on a smooth curve, never stopping at one.
			local keys, local_t = shot.keys, r - (shot.at or 0)
			local i = 1
			while keys[i + 2] and keys[i + 1].t <= local_t do i += 1 end
			local k0, k1, k2, k3 = keys[math.max(i - 1, 1)], keys[i], keys[math.min(i + 1, #keys)], keys[math.min(i + 2, #keys)]
			local u = math.clamp((local_t - k1.t) / math.max(k2.t - k1.t, 0.01), 0, 1)
			local function curve(p0, p1, p2, p3) -- Catmull-Rom
				return ((p1 * 2) + (p2 - p0) * u + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * (u * u) + (p1 * 3 - p0 - p2 * 3 + p3) * (u * u * u)) * 0.5
			end
			local function ahead(key) return key.look and key.look.ahead or 0 end
			a = { off = curve(k0.off, k1.off, k2.off, k3.off), fov = curve(k0.fov or 70, k1.fov or 70, k2.fov or 70, k3.fov or 70),
				look = { on = shot.look and shot.look.on, with = shot.look and shot.look.with, mix = shot.look and shot.look.mix,
					off = shot.look and shot.look.off,
					ahead = curve(ahead(k0), ahead(k1), ahead(k2), ahead(k3)) } }
			b, k = a, 0
		end
		local p1, l1, cfNow = framing(shot, a, t)
		local p2, l2 = framing(shot, b, t)
		if not (p1 and p2) then return nil end
		local stand, target = p1:Lerp(p2, k), l1:Lerp(l2, k)
		if (target - stand).Magnitude < 0.5 then return nil end
		local cf = CFrame.lookAt(stand, target)
		-- A little of the plane's bank, the way a chase camera leans into a turn (turned round when seen from the front).
		local bank = math.asin(math.clamp(cfNow.RightVector.Y, -1, 1))
		local facing = cf.LookVector:Dot(cfNow.LookVector) >= 0 and 1 or -1
		shot.fovNow = (a.fov or shot.fov or 70) + ((b.fov or shot.fov or 70) - (a.fov or shot.fov or 70)) * k
		return cf * CFrame.Angles(0, 0, bank * facing * (shot.roll or 0.25))
	end
	local root = rootOf(shot.on)
	if not root then return nil end
	local cf, pos = root.CFrame, root.Position
	local kind = shot.cam
	local o = shot.offset -- (a shot may move its camera: plane-space studs, right / up / behind)
	-- A following camera never goes inside a building: it stops just short of the first solid thing between it and
	-- the plane.
	local function clear(want)
		local d = want - pos
		local hit = d.Magnitude > 1 and workspace:Raycast(pos, d, solid)
		return hit and hit.Position - d.Unit * 2 or want
	end
	if kind == "chase" then
		return CFrame.lookAt(clear(cf:PointToWorldSpace(o or Vector3.new(0, 9, 38))), pos + cf.LookVector * (shot.ahead or 70))
	elseif kind == "back" then -- in front, looking back past the plane at whoever is behind it
		return CFrame.lookAt(clear(cf:PointToWorldSpace(o or Vector3.new(0, 7, -34))), pos - cf.LookVector * (shot.ahead or 60))
	elseif kind == "shoulder" then -- behind the plane on the line from its target, looking at the target: both in frame
		local target = rootOf(shot.to)
		local aim = target and target.Position or pos + cf.LookVector * 120
		local back = (pos - aim).Unit
		local side = back:Cross(Vector3.yAxis)
		side = side.Magnitude > 0.1 and side.Unit or cf.RightVector
		o = o or Vector3.new(9, 6, 24)
		return CFrame.lookAt(clear(pos + back * o.Z + side * o.X + Vector3.yAxis * o.Y), aim)
	elseif kind == "side" then
		return CFrame.lookAt(clear(cf:PointToWorldSpace(o or Vector3.new(30, 5, -6))), pos)
	elseif kind == "pair" then -- the plane and `to` side by side, from across the line between them (for wide clips)
		local other = rootOf(shot.to)
		local q = other and other.Position or pos + cf.LookVector * 60
		local mid, gap = (pos + q) / 2, math.max((pos - q).Magnitude, 30)
		local across = (q - pos).Unit:Cross(Vector3.yAxis)
		across = across.Magnitude > 0.1 and across.Unit or cf.RightVector
		return CFrame.lookAt(mid + across * (gap * 1.1 + 25) + Vector3.yAxis * ((o and o.Y) or 12), mid)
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

-- The camera for replay second r: the last shot whose time has come. A new shot is a hard cut, unless it has
-- `blend = seconds`: then the camera glides for that long from where the shot before it would be now to the new one
-- (both keep following their planes meanwhile), so the angle changes without a jump.
local function cameraFor(shots, t, r)
	local i = 0
	for n, s in shots do if (s.at or 0) <= r then i = n end end
	local shot = shots[i]
	local cf = shot and frame(shot, t, r)
	if not cf then return nil, nil, i, shot end
	local fov = shot.fovNow or shot.fov or 70
	local before = shot.blend and shots[i - 1]
	local k = before and (r - (shot.at or 0)) / shot.blend
	if k and k < 1 then
		local was = frame(before, t, r)
		local wasFov = before.fovNow or before.fov or 70
		if was then cf, fov = was:Lerp(cf, ease(k)), wasFov + (fov - wasFov) * ease(k) end
	end
	return cf, fov, i, shot
end

------------------------------------------------------------------ replay
-- No screen writing: every screen the game shows is moved out of PlayerGui until the replay stops. (Switching them
-- off was not enough: the game turns some back on between our frame and the picture, and the first recordings
-- caught the score bar in a few frames, 2026-12-14.)
local function hideScreens(hide)
	local gui = Players.LocalPlayer:FindFirstChild("PlayerGui")
	if hide then
		if not playing.box then
			playing.box = Instance.new("Folder")
			playing.box.Name = "DirectorHidden"
			playing.box.Parent = Players.LocalPlayer -- (not drawn there)
		end
		for _, s in (gui and gui:GetChildren() or {}) do
			if s:IsA("LayerCollector") then s.Parent = playing.box end
		end
	elseif playing.box then
		for _, s in playing.box:GetChildren() do s.Parent = gui end
		playing.box:Destroy()
	end
	pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.All, not hide)
	-- No music in a recording, sound effects kept (Alan 2026-12-14). Every frame: the game's own volume code and each
	-- profile update (Options.apply) put the music back, which is how it got into the first clips.
	-- ponytail: stays at 0 after the replay until the game next sets its volume; Studio only.
	local music = hide and game:GetService("SoundService"):FindFirstChild("Music")
	if music then music.Volume = 0 end
end

-- Each shot's length, and any spot it names ahead of time: where an actor will be at replay second `t`, plus an
-- offset (a camera waiting at the arch). Worked out before a replay or a scout.
local function prepare(shots, from, to)
	for i, s in shots do
		s.spot, s.centre = nil, nil
		local nextShot = shots[i + 1]
		s.len = (nextShot and nextShot.at or to - from) - (s.at or 0)
		for _, key in { "from", "to" } do
			local v = s[key]
			if type(v) == "table" and v.spot then
				local sp = take.planes[v.spot.on or s.on] or (take.tracks and take.tracks[v.spot.on or s.on])
				local cf = sp and at(sp, math.clamp(from + (v.spot.t or 0), sp.times[1], sp.times[#sp.times]))
				v.pos = cf and (v.spot.plane and cf:PointToWorldSpace(v.spot.off or Vector3.zero) or cf.Position + (v.spot.off or Vector3.zero))
			end
		end
	end
end

-- Slow motion: how fast the take's clock runs at take second x (1 = real time). options.slow = { { from, to, rate,
-- ease } }: `rate` between from and to, eased in and out over `ease` take seconds either side. The planes, the camera
-- and the messages all run on the take's clock, so they slow together; a shot the stage tracked (`track` on its fire
-- line) is placed by the Director every frame, so it slows too. Other shots in flight, trails, scraps and sounds
-- keep real time: fire nothing else inside a slow stretch.
local function rateAt(slow, x)
	local rate = 1
	for _, s in slow do
		local k = math.clamp(1 - math.max(s.from - x, x - s.to, 0) / math.max(s.ease or 0.03, 1e-3), 0, 1)
		rate = math.min(rate, 1 + (s.rate - 1) * k)
	end
	return rate
end

-- options: from, to (seconds of the take), shots (the camera list), hero (plain chase when there is no list),
-- dress ({name = {Skin=, Trail=}}), slow (above). Returns how long it will run, in real seconds.
function Director.replay(options)
	assert(take and take.length > 0, "record a take first")
	if recording then Director.stop() end
	if playing then Director.cut() end
	options = options or {}
	playing = { from = options.from or 0, to = math.min(options.to or take.length, take.length), dress = options.dress or {},
		shots = options.shots or { { at = 0, cam = "chase", on = options.hero or Director.heroes()[1] } },
		last = now(), sets = {}, hints = {}, event = 1, shot = 0, track = {}, tall = options.tall, slow = options.slow or {} }
	playing.t = playing.from
	lastTrack = playing.track
	prepare(playing.shots, playing.from, playing.to)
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
	local real, x = 0, playing.from
	while x < playing.to do real += 1 / 240; x += rateAt(playing.slow, x) / 240 end
	return real
end

-- The replay's take second now (nil when nothing plays): for a filming script that times things to the take.
function Director.clock() return playing and playing.t - playing.from end

local function step()
	if not playing then return end
	local real = now()
	playing.t += (real - playing.last) * rateAt(playing.slow, playing.t)
	playing.last = real
	local t = playing.t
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
	local shift = real - take.start - t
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
	-- A tracked shot is put where the take says it is, every frame, with the game's own "it is here now" message (a
	-- time ahead of now: the game then draws it exactly there). So the camera riding it and the picture agree, and it
	-- slows with the take.
	for _, tr in (take.tracks or {}) do
		if t >= tr.times[1] and t < tr.times[#tr.times] and effects and effects.replay then
			local cf = at(tr, t)
			effects.replay({ { kind = "update", id = tr.id, position = cf.Position, direction = cf.LookVector, time = real + 1 } })
		end
	end
	playing.placed = t
	hideScreens(true)
	-- The camera: the last shot whose time has come (a hard cut, or a glide when the shot asks for one).
	local r = t - playing.from
	local want, fov, i, shot = cameraFor(playing.shots, t, r)
	if want then
		if i ~= playing.shot or not shot.smooth then camera.CFrame = want
		else camera.CFrame = camera.CFrame:Lerp(want, 0.25) end
		if playing.tall then
			-- A tall clip: the camera lies on its side, so the wide screen holds a tall picture (turned back in
			-- editing); the screen's up-and-down view is the tall picture's side-to-side view.
			camera.CFrame *= CFrame.Angles(0, 0, math.rad(90))
			fov = math.deg(2 * math.atan(math.tan(math.rad(fov) / 2) * 9 / 16))
		end
		camera.FieldOfView = fov
	end
	playing.shot = i
	-- Where the shot's plane sits on screen, for the tall crop made in editing (tools/cut_clip.py).
	local root = shot and rootOf(shot.on)
	if root and r - (playing.tracked or -1) >= 0.05 then
		playing.tracked = r
		local v, on = camera:WorldToViewportPoint(root.Position)
		table.insert(playing.track, string.format("%.2f,%.0f,%d", r, v.X, on and 1 or 0))
	end
end

-- The last replay's plane positions on screen ("seconds,x,on;..."), for tools/cut_clip.py.
function Director.track() return table.concat(lastTrack or {}, ";") end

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

------------------------------------------------------------------ the moment finder (docs/plan/MARKETING-CLIP-SCRIPTS.md)
-- A plane's State over the take: { {t, state}, ... } from its recorded attribute changes.
local function states(p)
	local line = {}
	for _, s in p.sets do
		if s.all then table.insert(line, { s.t, s.all.State })
		elseif s.key == "State" then table.insert(line, { s.t, s.value }) end
	end
	return line
end
local function stateAt(line, t)
	local v
	for _, e in line do if e[1] <= t then v = e[2] else break end end
	return v
end

-- Every death heard: { t, victim, killer, cause }.
local function deaths()
	local out = {}
	for _, batch in take.events do
		for _, e in batch.list do
			if e.kind == "death" then table.insert(out, { batch.t, e.victimId, e.killerId, e.cause }) end
		end
	end
	return out
end

-- Runs of seconds where test(t) holds for at least `least` seconds, sampled every `step`: { {from, to, best} }.
local function runs(step, least, test)
	local out, from, best = {}, nil, 0
	for t = 0, take.length, step do
		local ok, score = test(t)
		if ok then from = from or t; best = math.max(best, score or 0)
		elseif from then
			if t - step - from >= least then table.insert(out, { from, t - step, best }) end
			from, best = nil, 0
		end
	end
	if from and take.length - from >= least then table.insert(out, { from, take.length, best }) end
	return out
end

-- kind: "chases" (a plane within `h` studs, default 80, behind another and pointing at it, 2.5+ s), "reversals" (a
-- chased plane on its chaser's tail within 10 s), "combos" (2+ folds by one plane
-- within 8 s), "crashes" (deaths by collision), "gaps" (flying fast with walls within `h` studs, default 30, on both
-- sides, or over and under: holes, arches, alleys), "low" (under `h` studs, default 45, for 1.5+ s; the room's floor
-- is 0, the town's streets about 0-110, its tallest tower 530), "fights" (4+ planes within
-- 200 studs, 2+ s). Returns one line per moment, best first, with the take's seconds.
function Director.find(kind, h)
	assert(take and take.length > 0, "record a take first")
	local names, line = {}, {}
	for name, p in take.planes do table.insert(names, name); line[name] = states(p) end
	local function flying(name, t)
		local cf = stateAt(line[name], t) == "FLYING" and at(take.planes[name], t)
		return cf or nil
	end
	local out, dead = {}, deaths()
	-- Every chase: { a (chased), b (chaser), from, to } with b within `reach` studs behind a, both pointing the same way.
	local function chaseRuns(reach, least)
		local found = {}
		for _, a in names do
			for _, b in names do
				if a ~= b then
					for _, run in runs(0.1, least, function(t)
						local ca, cb = flying(a, t), flying(b, t)
						if not (ca and cb) then return false end
						local d = ca.Position - cb.Position
						local dist = d.Magnitude
						return dist > 6 and dist < reach and ca.LookVector:Dot(d.Unit) > 0.5 and cb.LookVector:Dot(d.Unit) > 0.75, reach - dist
					end) do
						table.insert(found, { a, b, run[1], run[2] })
					end
				end
			end
			task.wait() -- (keep the game drawing)
		end
		return found
	end
	if kind == "chases" then -- h: how close behind (default 80 studs)
		for _, c in chaseRuns(h or 80, 2.5) do
			local a, b, from, to = c[1], c[2], c[3], c[4]
			local after = {}
			for _, e in dead do
				if e[3] == a and e[1] >= from and e[1] <= to + 15 then table.insert(after, string.format("%s folds %s@%.1f", a, e[2], e[1])) end
				if e[2] == a and e[1] >= from and e[1] <= to + 10 then table.insert(after, string.format("%s down@%.1f (%s) by %s", a, e[1], tostring(e[4]), tostring(e[3]))) end
			end
			table.insert(out, { to - from + #after * 3, string.format("%.1f-%.1f (%.1f s) %s chased by %s | %s", from, to, to - from, a, b, table.concat(after, ", ")) })
		end
	elseif kind == "reversals" then -- a chased plane gets behind its chaser within 10 s (S2 "Get off my tail")
		local all = chaseRuns(h or 100, 1.5)
		for _, c in all do
			for _, r in all do
				if r[1] == c[2] and r[2] == c[1] and r[3] > c[3] and r[3] - c[4] <= 10 then
					local fold = ""
					for _, e in dead do if e[3] == c[1] and e[2] == c[2] and e[1] >= r[3] and e[1] <= r[4] + 6 then fold = string.format(" | folds it @%.1f", e[1]) end end
					table.insert(out, { (fold ~= "" and 20 or 0) + (r[4] - r[3]), string.format("%.1f-%.1f %s chased by %s, then %.1f-%.1f %s on its tail%s", c[3], c[4], c[1], c[2], r[3], r[4], c[1], fold) })
				end
			end
		end
	elseif kind == "combos" then
		for i, e in dead do
			if e[3] and e[4] == "weapon" then
				local n, last = 1, e[1]
				for j = i + 1, #dead do
					local f = dead[j]
					if f[3] == e[3] and f[4] == "weapon" and f[1] - e[1] <= 8 then n += 1; last = f[1] end
				end
				local first = true -- (only the window's first fold starts a combo)
				for j = 1, i - 1 do if dead[j][3] == e[3] and e[1] - dead[j][1] <= 8 and dead[j][4] == "weapon" then first = false end end
				if n >= 2 and first then table.insert(out, { n * 10 - (last - e[1]), string.format("%.1f-%.1f %s: %d folds", e[1], last, e[3], n) }) end
			end
		end
	elseif kind == "crashes" then
		for _, e in dead do
			if e[4] == "collision" then
				local p = take.planes[e[2]]
				local cf = p and at(p, e[1] - 0.1)
				table.insert(out, { 1, string.format("%.1f %s crashed (height %d)%s", e[1], e[2], cf and math.floor(cf.Position.Y) or -1, e[3] and (" chased by " .. e[3]) or "") })
			end
		end
	elseif kind == "gaps" then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { planes }
		for _, a in names do
			local p = take.planes[a]
			for _, run in runs(0.1, 0.4, function(t)
				local cf = flying(a, t)
				if not cf then return false end
				local speed = ((at(p, t + 0.1) or cf).Position - cf.Position).Magnitude * 10
				if speed < 60 then return false end
				local function hit(dir) return workspace:Raycast(cf.Position, dir * (h or 30), params) ~= nil end
				local sides = hit(cf.RightVector) and hit(-cf.RightVector)
				local through = hit(cf.UpVector) and hit(-cf.UpVector)
				return sides or through, through and 2 or 1
			end) do
				table.insert(out, { run[3] * 10 + (run[2] - run[1]), string.format("%.1f-%.1f %s %s", run[1], run[2], a, run[3] == 2 and "through a hole or arch" or "between walls") })
			end
			task.wait() -- (rays: keep the game drawing)
		end
	elseif kind == "low" then
		for _, a in names do
			for _, run in runs(0.1, 1.5, function(t)
				local cf = flying(a, t)
				return cf ~= nil and cf.Position.Y < (h or 45), (h or 45) - (cf and cf.Position.Y or 0)
			end) do
				table.insert(out, { run[2] - run[1], string.format("%.1f-%.1f (%.1f s) %s low", run[1], run[2], run[2] - run[1], a) })
			end
		end
	elseif kind == "fights" then
		for _, run in runs(0.5, 2, function(t)
			local spots = {}
			for _, a in names do local cf = flying(a, t); if cf then table.insert(spots, cf.Position) end end
			local most = 0
			for _, s in spots do
				local n = 0
				for _, q in spots do if (q - s).Magnitude < 200 then n += 1 end end
				most = math.max(most, n)
			end
			return most >= 4, most
		end) do
			table.insert(out, { run[3] * 3 + (run[2] - run[1]), string.format("%.1f-%.1f %d planes within 200 studs", run[1], run[2], run[3]) })
		end
	else
		return "kinds: chases, combos, crashes, gaps, low, fights"
	end
	table.sort(out, function(x, y) return x[1] > y[1] end)
	local lines = {}
	for i = 1, math.min(#out, 30) do lines[i] = out[i][2] end
	return #lines > 0 and table.concat(lines, "\n") or "none"
end

-- Where a plane was at a second of the take (for placing a still camera by hand): "x,y,z state".
function Director.where(name, t)
	local p = take and take.planes[name]
	local cf = p and at(p, t)
	return cf and string.format("%.0f,%.0f,%.0f %s", cf.Position.X, cf.Position.Y, cf.Position.Z, tostring(stateAt(states(p), t))) or "none"
end

------------------------------------------------------------------ keeping takes on the PC
-- A take lives in this Play session; a code change (Play must stop) or a crash would lose it. Saved through the
-- server's Studio-only relay (src/server/DirectorRelay.server.luau) to tools/director_files.py on the PC, in pieces.
local PIECE = 200000
local function pack(v) -- Vector3, CFrame and Color3 as tagged tables, so JSON can carry them
	local kind = typeof(v)
	if kind == "Vector3" then return { _v = { v.X, v.Y, v.Z } }
	elseif kind == "CFrame" then return { _c = { v:GetComponents() } }
	elseif kind == "Color3" then return { _k = { v.R, v.G, v.B } }
	elseif kind == "table" then
		local t = {}
		for k, x in v do t[k] = pack(x) end
		return t
	end
	return v
end
local function unpackValue(v)
	if type(v) ~= "table" then return v end
	if v._v then return Vector3.new(table.unpack(v._v)) end
	if v._c then return CFrame.new(table.unpack(v._c)) end
	if v._k then return Color3.new(table.unpack(v._k)) end
	local t = {}
	for k, x in v do t[k] = unpackValue(x) end
	return t
end
local function relay() return game:GetService("ReplicatedStorage"):WaitForChild("DirectorFiles", 5) end

-- Hands the PC a small text file (a replay's track, a finder's list) as `name`.
function Director.put(name, text)
	local files = relay()
	if not files then return "no relay (Studio server)" end
	local of = math.max(1, math.ceil(#text / PIECE))
	for i = 1, of do
		local ok, err = files:InvokeServer("put", name, i, of, text:sub((i - 1) * PIECE + 1, i * PIECE))
		if not ok then return "failed at piece " .. i .. ": " .. tostring(err) end
	end
	return string.format("put %s: %d bytes", name, #text)
end

function Director.save(name)
	assert(take and take.length > 0, "record a take first")
	local out = { start = take.start, length = take.length, planes = {}, events = pack(take.events) }
	for n, p in take.planes do
		local f, t = table.create(#p.frames), table.create(#p.times)
		for i, cf in p.frames do
			local rx, ry, rz = cf:ToOrientation()
			local q = cf.Position
			f[i] = string.format("%.2f,%.2f,%.2f,%.5f,%.5f,%.5f", q.X, q.Y, q.Z, rx, ry, rz)
		end
		for i, v in p.times do t[i] = string.format("%.3f", v) end
		out.planes[n] = { size = pack(p.size), times = table.concat(t, ","), frames = table.concat(f, ";"), sets = pack(p.sets) }
	end
	local ok, text = pcall(Http.JSONEncode, Http, out)
	if not ok then return "could not write the take: " .. tostring(text) end
	return Director.put(name, text)
end

function Director.load(name)
	local files = relay()
	if not files then return "no relay (Studio server)" end
	local pieces = {}
	for i = 1, 1000 do
		local piece, err = files:InvokeServer("get", name, i, PIECE)
		if not piece then
			if i == 1 then return "failed: " .. tostring(err) end
			break
		end
		table.insert(pieces, piece)
		if #piece < PIECE then break end
	end
	local data = Http:JSONDecode(table.concat(pieces))
	if recording then Director.stop() end
	if playing then Director.cut() end
	-- (start stays the recording's own: the shots' and hits' clock times are moved from it onto each replay's clock)
	take = { start = data.start, length = data.length, planes = {}, events = unpackValue(data.events) }
	for n, p in data.planes do
		local times, frames = {}, {}
		for v in p.times:gmatch("[^,]+") do table.insert(times, tonumber(v)) end
		for s in p.frames:gmatch("[^;]+") do
			local x, y, z, rx, ry, rz = s:match("([^,]+),([^,]+),([^,]+),([^,]+),([^,]+),([^,]+)")
			table.insert(frames, CFrame.new(tonumber(x), tonumber(y), tonumber(z)) * CFrame.fromOrientation(tonumber(rx), tonumber(ry), tonumber(rz)))
		end
		take.planes[n] = { times = times, frames = frames, sets = unpackValue(p.sets), size = unpackValue(p.size) }
	end
	return string.format("loaded %s: %.1f s, %d planes, %d event batches", name, take.length, Director.count(), #take.events)
end

------------------------------------------------------------------ staged takes (choreographed shorts)
-- Keeps every plane of the take in hand as a cast: its build and numbers, to give to a staged actor.
function Director.keep()
	local names = {}
	for name, p in (take and take.planes or {}) do
		local first = p.sets[1] and p.sets[1].all
		if first and first.LoadoutData then
			library[name] = { attrs = first, size = p.size }
			table.insert(names, string.format("%s=%s", name, tostring(first.Loadout)))
		end
	end
	table.sort(names)
	return table.concat(names, ", ")
end

-- Writes a take from a script (src/client/DirectorStage.luau) and makes it the take in hand. An actor's `cast` is a
-- name kept by Director.keep. Returns the stage's report.
function Director.stage(plan)
	if playing then Director.cut() end
	if recording then Director.stop() end
	for _, a in plan.actors do
		local kept = assert(library[a.cast], "no such cast: " .. tostring(a.cast) .. " (load a take and call keep)")
		a.cast, a.size = kept.attrs, kept.size
	end
	local staged, report = require(script.Parent.DirectorStage).build(plan, solid)
	take = staged
	return report
end

-- A plan file from the PC (JSON through the relay; Vector3s as { _v = {x, y, z} }): { stage = {...}, shots = {...},
-- from, to, dress }. Plans are written on the PC so a short can be changed and run again without retyping it.
local function planFile(name)
	local files = relay()
	assert(files, "no relay (Studio server)")
	local pieces = {}
	for i = 1, 100 do
		local piece, err = files:InvokeServer("get", name, i, PIECE)
		assert(piece or i > 1, "no such plan: " .. tostring(err))
		if not piece then break end
		table.insert(pieces, piece)
		if #piece < PIECE then break end
	end
	return unpackValue(Http:JSONDecode(table.concat(pieces)))
end
function Director.stageFile(name) return Director.stage(planFile(name).stage) end
function Director.filmFile(name, tall)
	local plan = planFile(name)
	return Director.replay({ from = plan.from or 0, to = plan.to, shots = plan.shots, dress = plan.dress, tall = tall, slow = plan.slow })
end

-- A dry run of a plan's camera, with no picture: `every` seconds (0.25), for the tall frame, how big each plane is
-- (w = % of the frame's width), where it sits (x, y: -100..100 is inside the frame), whether something hides it,
-- how much of the frame is filled by things nearer than 90 studs (and the nearest and middle distances), and the
-- one object that fills most of it. The
-- whole table goes to the PC as NAME.scout.txt; the lines with a fault come back. Only "move" and "path" shots.
-- (w is the plane's box: a skin shows at about 0.6 of it. A good frame: w 12-35, middle distance over 190.)
function Director.scout(name, every)
	local plan = planFile(name)
	local from, to = plan.from or 0, math.min(plan.to or take.length, take.length)
	prepare(plan.shots, from, to)
	local lines, bad = {}, {}
	for r = 0, to - from, every or 0.25 do
		local t = from + r
		local cf, fov, i, shot = cameraFor(plan.shots, t, r)
		if cf then
			local tanV = math.tan(math.rad(fov) / 2)
			local tanH = tanV * 9 / 16
			local seen, fault = {}, nil
			for pname, p in take.planes do
				local pcf, alive = at(p, t), true
				for _, set in p.sets do if set.t <= t and set.key == "State" then alive = set.value ~= "DESTROYED" end end
				if pcf and alive then
					local l = cf:PointToObjectSpace(pcf.Position)
					local depth = -l.Z
					local x, y = depth > 1 and l.X / (depth * tanH) * 100 or 999, depth > 1 and l.Y / (depth * tanV) * 100 or 999
					local w = depth > 1 and p.size.X / (2 * depth * tanH) * 100 or 0
					local hit = workspace:Raycast(cf.Position, (pcf.Position - cf.Position) * 0.95, solid)
					local inFrame = math.abs(x) <= 100 and math.abs(y) <= 100
					if pname == shot.on and (hit or w < 10 or w > 45 or math.abs(x) > 80 or math.abs(y) > 80) then fault = true end
					table.insert(seen, string.format("%s w%d x%d y%d%s", pname, w, x, y, hit and " HIDDEN:" .. hit.Instance.Name or (inFrame and "" or " out")))
				end
			end
			table.sort(seen)
			local near, n, count, top, topName, dists = 0, 0, {}, 0, "", {}
			for u = -0.8, 0.81, 0.4 do
				for v = -0.85, 0.86, 0.2125 do
					n += 1
					local hit = workspace:Raycast(cf.Position, cf:VectorToWorldSpace(Vector3.new(u * tanH, v * tanV, -1)).Unit * 2000, solid)
					table.insert(dists, hit and hit.Distance or 2000)
					if hit then
						if hit.Distance < 90 then near += 1 end
						local names, inst = {}, hit.Instance
						while inst and inst ~= workspace do table.insert(names, 1, inst.Name); inst = inst.Parent end
						local key = table.concat(names, "/", math.min(2, #names), math.min(3, #names))
						count[key] = (count[key] or 0) + 1
						if count[key] > top then top, topName = count[key], key end
					end
				end
			end
			table.sort(dists)
			if near / n > 0.35 or dists[1] < 12 or dists[#dists // 2] < 190 then fault = true end
			local line = string.format("%5.2f #%d near %d%% min %d mid %d top %s %d%% | %s", r, i, near / n * 100, dists[1], dists[#dists // 2], topName, top / n * 100, table.concat(seen, " | "))
			table.insert(lines, line)
			if fault then table.insert(bad, line) end
		else
			table.insert(lines, string.format("%5.2f #%d no camera", r, i))
		end
	end
	Director.put(name .. ".scout.txt", table.concat(lines, "\n"))
	return string.format("%d of %d rows with a fault\n%s", #bad, #lines, table.concat(bad, "\n"))
end

-- Where every plane of the take is, four times a second ("name,t,x,y,z" lines), for drawing paths on a map.
function Director.paths()
	local lines = {}
	for name, p in (take and take.planes or {}) do
		for t = 0, take.length, 0.25 do
			local cf = at(p, t)
			if cf then table.insert(lines, string.format("%s,%.2f,%.0f,%.0f,%.0f", name, t, cf.Position.X, cf.Position.Y, cf.Position.Z)) end
		end
	end
	return table.concat(lines, "\n")
end

function Director.status()
	return string.format("recording %s, take %.1f s, %d planes, playing %s", tostring(recording ~= nil), take and take.length or 0, Director.count(), tostring(playing ~= nil))
end

function Director.start(combatEffects)
	if not RunService:IsStudio() then return end
	effects = combatEffects
	Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
	camera = workspace.CurrentCamera
	task.spawn(function() -- (never holds up the game's start)
		planes = workspace:WaitForChild("Planes")
		solid.FilterType = Enum.RaycastFilterType.Exclude
		solid.FilterDescendantsInstances = { planes }
	end)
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
