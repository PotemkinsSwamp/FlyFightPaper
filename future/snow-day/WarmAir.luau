-- Local effects only. Both the coils and the server use the same round clock.
local Run = game:GetService("RunService")
local root = script.Parent.Parent
local Frost = require(script.Parent.Frost)
local ember = Color3.fromRGB(255, 109, 23)
local amber = Color3.fromRGB(255, 171, 40)
local hot = Color3.fromRGB(255, 99, 12)
-- Face the open approach between trees at each pad. The model front is +Z.
local aim = {0, -45, 65, 27}
local cold = Color3.fromRGB(88, 78, 76)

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
	local frame = CFrame.lookAt(floor, Vector3.zero) * CFrame.Angles(0, math.rad(180 + aim[i]), 0)
	m:PivotTo(frame * m:GetPivot())
	m.Parent = folder
	local bars, curls = {}, {}
	for _,part in m:GetChildren() do
		if part.Name == "Filament" then table.insert(bars, part) end
	end
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Parent = ember, 43, 0, m.Reflector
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

	local last, previousPower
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
		if previousPower ~= power then
			previousPower = power
			light.Brightness = power * 1.65
			m.Lens.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
			m.Lens.Color = Color3.fromRGB(145,44,19):Lerp(hot,power)
			m.Reflector.Color = Color3.fromRGB(54,48,51):Lerp(Color3.fromRGB(208,68,13),power)
			for _,bar in bars do bar.Color = cold:Lerp(hot,power) end
		end
		for _,f in curls do f(on, elapsed, power) end
	end
end

return function()
	local folder = Instance.new("Folder")
	folder.Name="SnowHeaters"
	local function show()
		local room=workspace:GetAttribute("ActiveRoom")
		folder.Parent=if not room or room=="Snow" then workspace else script
	end
	workspace:GetAttributeChangedSignal("ActiveRoom"):Connect(show)
	show()
	local heaters = {}
	for i,pos in Frost.sites do heaters[i] = site(folder, i, pos) end
	local last = 0
	Run.Heartbeat:Connect(function()
		local now = workspace:GetServerTimeNow()
		if folder.Parent~=workspace or now-last < 1/30 then return end
		last = now
		local epoch = root:GetAttribute("SnowRound")
		for _,update in heaters do update(epoch and now-epoch or nil) end
	end)
end
