-- Local effects only. Both the coils and the server use the same round clock.
local Run = game:GetService("RunService")
local root = script.Parent.Parent
local Frost = require(script.Parent.Frost)
local ember = Color3.fromRGB(255, 109, 23)
local amber = Color3.fromRGB(255, 198, 66)
local cold = Color3.fromRGB(89, 53, 45)

local function streamer(base, x, h, width, theta)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position = Vector3.new(x, 27, 0)
	b.Position = Vector3.new(x * 2.2, h, 0)
	a.Parent, b.Parent = base, base
	local wave = Instance.new("Beam")
	wave.Attachment0, wave.Attachment1 = a, b
	wave.Segments, wave.FaceCamera = 16, true
	wave.Width0, wave.Width1 = width, width * .46
	wave.Color = ColorSequence.new(ember,amber)
	wave.LightEmission = .52
	wave.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(.28,.46),
		NumberSequenceKeypoint.new(.62,.3), NumberSequenceKeypoint.new(1,1),
	})
	wave.Enabled, wave.Parent = false, base
	return function(on, t, strength)
		wave.Enabled = on
		if not on then return end
		local turn = theta + .26 * math.sin(t)
		local angle = CFrame.Angles(0, turn, 0)
		local sway = 17 * math.sin(t*3 + theta)
		a.CFrame = angle * CFrame.new(x, 27, 0)
		b.CFrame = angle * CFrame.new(x * 2.4, h * (.89 + .11 * math.sin(t*2 + theta)), 0)
		wave.CurveSize0, wave.CurveSize1 = sway + 12, sway + 20
		wave.Width0 = width * strength
		wave.Width1 = wave.Width0 * .46
	end
end

local function site(folder, i, pos)
	local m = script.Parent.RoomHeater:Clone()
	m.Name = "Heater"..i
	local floor = Vector3.new(pos.X,0,pos.Z)
	m:PivotTo(CFrame.lookAt(floor, Vector3.zero) * m:GetPivot())
	m.Parent = folder
	local bars, curls = {}, {}
	for _,part in m:GetChildren() do
		if part.Name == "Filament" then table.insert(bars, part) end
	end
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Parent = ember, 60, 0, m.Grip
	for j = 1,6 do
		curls[j] = streamer(m.Case, j%2 == 1 and -10 or 10, 119+j%3*24, 6, j*math.pi/3)
	end
	local motes = Instance.new("ParticleEmitter")
	motes.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	motes.Color = ColorSequence.new(amber,ember)
	motes.LightEmission = .78
	motes.Speed, motes.Lifetime = NumberRange.new(58,80), NumberRange.new(1.15,1.9)
	motes.Rate, motes.SpreadAngle = 23, Vector2.new(26,26)
	motes.Size = NumberSequence.new(5,1.4)
	motes.Transparency = NumberSequence.new(.05,1)
	motes.Enabled, motes.Parent = false,m.Grip

	local last
	return function(elapsed)
		local on, fade = Frost.phase(i,elapsed)
		if not on and last == false then return end
		local power = on and (.18 + .82 * fade) or 0
		if fade > 0 and fade < 1 then power *= .72 + .28*math.cos(elapsed*8) end
		if on ~= last then
			motes.Enabled = on
			if not on then motes:Clear() end
			for _,bar in bars do bar.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic end
			last = on
		end
		light.Brightness = power * 8
		for _,bar in bars do bar.Color = cold:Lerp(amber,power) end
		for _,f in curls do f(on, elapsed, power) end
	end
end

return function()
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "SnowHeaters", workspace
	local heaters = {}
	for i,pos in Frost.sites do heaters[i] = site(folder, i, pos) end
	local last = 0
	Run.Heartbeat:Connect(function()
		local now = workspace:GetServerTimeNow()
		if now-last < 1/30 then return end
		last = now
		local epoch = root:GetAttribute("SnowRound")
		for _,update in heaters do update(epoch and now-epoch or nil) end
	end)
end
