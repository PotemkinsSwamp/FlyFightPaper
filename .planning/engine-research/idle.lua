-- Editor bench (cleans up after itself): what things cost that nobody sees. Idle particle emitters, and paper boards
-- (SurfaceGui with rounded corners and gradients) that are near, far, behind the camera, past MaxDistance or switched off.
local LibMP = require("@rbx/LibMP")
local C, RS, S = LibMP.Control, game:GetService("RunService"), game:GetService("Stats")
local cam = workspace.CurrentCamera
local V = Vector3.new
local home = CFrame.lookAt(V(0, 5000, 0), V(0, 5000, -100)) -- empty sky
local old, oldType = cam.CFrame, cam.CameraType
cam.CameraType = Enum.CameraType.Scriptable
local folder = Instance.new("Folder"); folder.Name = "ClaudeBench"; folder.Archivable = false; folder.Parent = workspace
local want = { "fillGuiVertices", "Process GuiEffect", "Pass3dAdorn", "Emitter estimated boundings", "updateParticles", "Perform", "PrepareBound", "updateRenderQueue" }
C:SetFrameLimit(120); C:EnableProfiler(true); C:EnableCapture(true)
C:ShowUI(true); task.wait(0.2); C:ShowUI(false)
local function measure()
	cam.CFrame = home; for _ = 1, 3 do RS.RenderStepped:Wait(); cam.CFrame = home end
	task.wait(0.35)
	local f0 = os.clock()
	local n, draws = 0, 0
	while os.clock() - f0 < 0.6 do RS.Heartbeat:Wait(); n += 1; draws += S.SceneDrawcallCount end
	local s = LibMP.Session.OpenFromBuffer(C:CaptureToBufferSync())
	local g, lo, hi = s:FetchGlobalDesc(), s:GetFrameIdMin() + 2, s:GetFrameIdMax() - 1
	lo = math.max(lo, hi - 60)
	local ids, name = {}, {}
	for _, w in want do local id = s:FindTimerId(w, true); if id > 0 then table.insert(ids, id); name[id] = w end end
	local it = s:CreateLogIterator()
	it:Configure({ SkipEvents = true, SkipFrameBoundaries = true, StartFrameId = lo, EndFrameId = hi, TimerIds = ids })
	local st, ms = it:GetState(), {}
	while it:Step() do
		if st:IsExit() and not st:ThreadStackIsUnderflowed() and not st:ThreadStackWasOverflowed() then
			local el = it:GetCurrentThreadStackElement(st:ThreadStackDepth())
			if el then local k = name[st:TimerId()]; ms[k] = (ms[k] or 0) + (st:Timestamp() - el:EnterTimestamp()) * g.TickToMsCpu end
		end
	end
	it:Dispose(); s:Dispose()
	local t = { ("cam %s draws %d"):format(tostring((cam.CFrame.Position - home.Position).Magnitude < 1), draws / n) }
	for _, k in want do table.insert(t, ("%s %.2f"):format(k, (ms[k] or 0) / (hi - lo + 1))) end
	return table.concat(t, " | ")
end
local out = {}
local ok, err = pcall(function()
	table.insert(out, "empty: " .. measure())
	local hosts = {}
	for i = 1, 577 do local p = Instance.new("Part"); p.Anchored, p.Transparency, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, 1, false, false, false, false; p.Position = V((i % 30) * 8 - 120, 5000 + (i // 30) * 5 - 45, -300); p.Parent = folder; local e = Instance.new("ParticleEmitter"); e.Enabled = false; e.Parent = p; hosts[i] = e end
	table.insert(out, "577 emitters switched off, in view: " .. measure())
	for _, e in hosts do e.Enabled = true; e.Rate = 0 end
	table.insert(out, "577 emitters on with Rate 0: " .. measure())
	for _, e in hosts do e.Parent.Position += V(0, 0, 900) end
	table.insert(out, "577 emitters Rate 0, behind the camera: " .. measure())
	for _, e in hosts do e.Parent = nil end
	table.insert(out, "577 emitters taken out of the world: " .. measure())
	folder:ClearAllChildren()
	local boards, guis = {}, {}
	for i = 1, 12 do
		local p = Instance.new("Part"); p.Anchored, p.Size, p.Transparency = true, V(20, 14, 0.2), 0
		local g = Instance.new("SurfaceGui"); g.Face, g.SizingMode, g.PixelsPerStud = Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40
		for k = 1, 67 do
			local f = Instance.new(k % 3 == 0 and "TextLabel" or "Frame"); f.Size = UDim2.fromOffset(70, 40); f.Position = UDim2.fromOffset((k % 9) * 80, (k // 9) * 60); f.Rotation = k % 5
			if k % 3 == 0 then f.Text = "word " .. k; f.TextSize = 24 end
			local c = Instance.new("UICorner"); c.Parent = f; local u = Instance.new("UIGradient"); u.Parent = f; f.Parent = g
		end
		g.Parent = p; boards[i], guis[i] = p, g; p.Parent = folder
	end
	local function put(z, turn) for i, p in boards do p.CFrame = CFrame.new((i % 4) * 24 - 36, 5000 + (i // 4) * 16 - 24, z) * CFrame.Angles(0, turn or 0, 0) end end
	put(-60); table.insert(out, "12 boards (804 boxes), 60 studs away: " .. measure())
	put(-1500); table.insert(out, "same, 1,500 studs away: " .. measure())
	put(-60, math.pi); table.insert(out, "same, 60 studs away but facing away: " .. measure())
	put(60); table.insert(out, "same, behind the camera: " .. measure())
	put(-1500); for _, g in guis do g.MaxDistance = 450 end
	table.insert(out, "same, 1,500 studs away, MaxDistance 450: " .. measure())
	for _, g in guis do g.MaxDistance = 0; g.Enabled = false end
	table.insert(out, "same, switched off: " .. measure())
end)
folder:Destroy(); cam.CameraType = oldType; cam.CFrame = old; C:EnableProfiler(false)
return (ok and "" or "ERR " .. tostring(err) .. "\n") .. table.concat(out, "\n")
