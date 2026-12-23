-- Edit, through tools/studio_cli.py: whole trails, old (left) and new (right), fly loops side by side; no Play. Needs the test copy that knows both
-- (light-fight.lua). workspace's TrailPair names the trail (or `all`: a new one every 14 s, named on a sign); TrailPairStop ends it. 2026-12-23
local C = game.StarterPlayer.StarterPlayerScripts.FlyFightPaper
local G = game.ReplicatedStorage.FlyFightPaper.Generated
for _, name in { "OldFlight", "NewFlight", "PairSigns" } do local d = workspace:FindFirstChild(name) if d then d:Destroy() end end
for _, name in { "OldBench", "NewBench" } do local d = C:FindFirstChild(name) if d then d:Destroy() end end
workspace:SetAttribute("TrailPairStop", nil)
local ORDER = { "coin_spray", "pollen_bloom", "leaf_flutter", "dragon_embers", "volcano", "shard_dust" }
local NAMES = { coin_spray = "Coin Spray", pollen_bloom = "Pollen Bloom", leaf_flutter = "Leaf Flutter", dragon_embers = "Dragon Embers", volcano = "Volcano", shard_dust = "Shard Dust" }
local signs = Instance.new("Folder") signs.Name = "PairSigns" signs.Archivable = false signs.Parent = workspace
local labels = {}
local pair = {}
for i, which in { "Old", "New" } do
	local bench = Instance.new("Folder") bench.Name = which .. "Bench" bench.Archivable = false
	for _, name in { "LegendaryTrailEffects", "MythicalTrailEffects", "RocketSmoke", "CompactMesh", "FinishedShape", "EffectThrift", "EffectSpares", "JoinedPieces", "OldTrails", "PlaneTrails" } do C[name]:Clone().Parent = bench end
	G.Trails:Clone().Parent = bench G.JSONTypes:Clone().Parent = bench
	local m = bench.PlaneTrails
	local function swap(a, b) local at, to = m.Source:find(a, 1, true) assert(at, "moved: " .. a) m.Source = m.Source:sub(1, at - 1) .. b .. m.Source:sub(to + 1) end
	swap('Root:WaitForChild("Generated"):WaitForChild("Trails")', "script.Parent.Trails")
	swap('return Players.LocalPlayer and Players.LocalPlayer:GetAttribute("DevOldTrails") or _G.BenchOld', "return " .. tostring(which == "Old"))
	swap('workspace:FindFirstChild("Planes")', 'workspace:FindFirstChild("' .. which .. 'Flight")')
	swap("RunService.RenderStepped:Connect(step)", "PlaneTrails.step = step PlaneTrails.folder = folder")
	swap('dev and dev:GetAttribute("DevTrail")', "nil")
	bench.Parent = C
	local flight = Instance.new("Folder") flight.Name = which .. "Flight" flight.Archivable = false flight.Parent = workspace
	local plane = Instance.new("Model") plane.Name = which plane:SetAttribute("State", "FLYING") plane:SetAttribute("Speed", 105)
	local root = Instance.new("Part") root.Name = "Root" root.Anchored, root.Transparency, root.Size, root.Parent = true, 1, Vector3.new(14, 2, 15), plane
	local wing = Instance.new("WedgePart") wing.Anchored, wing.CanCollide, wing.Color, wing.Size, wing.Parent = true, false, Color3.new(1, 1, 1), Vector3.new(0.6, 12, 14), plane
	plane.Parent = flight
	local T = require(m) T.start()
	local sign = Instance.new("Part") sign.Anchored, sign.CanCollide, sign.Transparency, sign.Size, sign.Position, sign.Parent = true, false, 1, Vector3.one, Vector3.new(126 - i * 84, 436, 345), signs
	local b = Instance.new("BillboardGui") b.Size, b.AlwaysOnTop, b.Parent = UDim2.fromOffset(460, 60), true, sign
	local t = Instance.new("TextLabel") t.Size, t.BackgroundTransparency, t.Font, t.TextSize, t.TextColor3, t.TextStrokeTransparency, t.Parent = UDim2.fromScale(1, 1), 1, Enum.Font.GothamBlack, 34, Color3.new(1, 1, 1), 0, b
	labels[i] = t
	pair[i] = { T = T, plane = plane, root = root, wing = wing, home = 126 - i * 84, bench = bench, flight = flight, which = which }
end
if not workspace:GetAttribute("TrailPair") then workspace:SetAttribute("TrailPair", "all") end
workspace.CurrentCamera.CFrame = CFrame.lookAt(Vector3.new(0, 418, 238), Vector3.new(0, 402, 345))
task.spawn(function()
	local t0, last = os.clock(), os.clock()
	local held, now = false, 0
	local function freeze(on) held = on for _, d in workspace.Terrain:GetDescendants() do if d:IsA("ParticleEmitter") then d.TimeScale = if on then 0 else 1 end end for _, p in pair do for _, d in p.T.folder:GetDescendants() do if d:IsA("ParticleEmitter") then d.TimeScale = if on then 0 else 1 end end end workspace:SetAttribute("TrailPairHeld", on or nil) end
	while not workspace:GetAttribute("TrailPairStop") and os.clock() - t0 < 1800 do
		local dt = game:GetService("RunService").Heartbeat:Wait()
		local hold = workspace:GetAttribute("TrailPairHold")
		if held and hold then continue end
		if held then freeze(false) end
		now += dt
		local want = workspace:GetAttribute("TrailPair") if want == "all" then want = ORDER[now // 14 % #ORDER + 1] end
		for i, p in pair do
			if p.plane:GetAttribute("Trail") ~= want then p.plane:SetAttribute("Trail", want) labels[i].Text = p.which:upper() .. "  " .. (NAMES[want] or want) end
			local a = now * 105 / 32
			local view = workspace:GetAttribute("TrailPairView") -- "Old near", "New chase": that one alone, the camera riding along
			local mine = view and view:sub(1, 3) == p.which
			local flies = if view and not mine then "DESK" else "FLYING"
			if p.plane:GetAttribute("State") ~= flies then p.plane:SetAttribute("State", flies) end
			p.x = if view then 0 else p.home
			local at = Vector3.new(p.x + math.cos(a) * 32, 402 + 9 * math.sin(a * 2), 345 + math.sin(a) * 32)
			local cf = CFrame.lookAt(at, at + Vector3.new(-math.sin(a), 0.4 * math.cos(a * 2), math.cos(a))) * CFrame.Angles(0, 0, -0.7)
			p.root.CFrame = cf p.wing.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			if mine then
				local eye = if view:sub(5) == "near" then at + Vector3.new(math.cos(a), 0.25, math.sin(a)) * 24 - cf.LookVector * 12 else cf * Vector3.new(0, 9, 38)
				local aim = if view:sub(5) == "near" then at - cf.LookVector * 16 else cf * Vector3.new(0, 0, 6)
				workspace.CurrentCamera.CFrame = CFrame.lookAt(eye, aim)
				workspace:SetAttribute("TrailPairEye", eye) workspace:SetAttribute("TrailPairAim", aim)
			end
			p.wing.Transparency = if view and not mine then 1 else 0
			p.T.step(dt)
		end
		if hold and (now * 105 / 32 - hold) % (2 * math.pi) < 0.2 then freeze(true) end -- TrailPairHold = where on the loop (radians) all stands still, for a photo
	end
	for _, p in pair do p.plane:Destroy() pcall(p.T.step, 0.01) p.T.folder:Destroy() p.flight:Destroy() p.bench:Destroy() end
	signs:Destroy()
	for _, d in workspace.Terrain:GetChildren() do if d:IsA("Attachment") and (d.Name == "Trail" or d.Name == "TrailRight") then d:Destroy() end end
end)
task.wait(2) return "flying"
