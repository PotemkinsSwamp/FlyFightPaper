-- The motion sheets were projected over one complete hull in the approved Blender previews.
-- Decal maps are cloned from SkinLooks because their glow images require authoring permissions.
local Motion = {}
local worn = {}
local UP, DOWN = Enum.NormalId.Top, Enum.NormalId.Bottom

local function layer(source, name, body, face, depth, glow)
	local decal = source[name]:Clone()
	decal.Face, decal.ZIndex, decal.EmissiveStrength = face, depth, glow
	decal.Transparency = 1
	decal.Parent = body
	return decal
end

local function emission(body, name, position, direction)
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.CFrame = CFrame.lookAt(position, position + direction)
	attachment.Parent = body
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = name
	emitter.EmissionDirection = Enum.NormalId.Front
	emitter.Enabled = false
	emitter.Rate = 0
	emitter.LockedToPart = true
	emitter.Parent = attachment
	return attachment, emitter
end

-- Port 1 is the central tail outlet. Only the four upper pipes backfire.
local random = Random.new()
local smokeTexture = "rbxasset://textures/particles/smoke_main.dds"
local function pipes(body, ports)
	local result = {}
	for i = 2, #ports do
		local pos = Vector3.new(table.unpack(ports[i])) * body.Size
		local at, fire = emission(body,"Pipe backfire",pos,Vector3.zAxis)
		local length = body.Size.Z
		fire.Texture = smokeTexture
		fire.LightEmission, fire.LightInfluence = 1, 0
		fire.Color = ColorSequence.new(Color3.fromRGB(255,246,183),Color3.fromRGB(255,79,8))
		fire.Lifetime = NumberRange.new(.085,.13)
		fire.Speed = NumberRange.new(length*.38,length*1.1)
		fire.SpreadAngle = Vector2.new(12,12)
		fire.Size = NumberSequence.new(length*.065,length*.12)
		fire.Transparency = NumberSequence.new(.04,1)
		local flash = fire:Clone()
		flash.Name = "Ignition"
		flash.Color = ColorSequence.new(Color3.fromRGB(255,251,205),Color3.fromRGB(255,163,39))
		flash.Size = NumberSequence.new(length*.06,length*.035)
		flash.Speed = NumberRange.new(length*.12,length*.34)
		flash.Lifetime = NumberRange.new(.06,.09)
		flash.Parent = at
		local smoke = fire:Clone()
		smoke.Name, smoke.LightEmission, smoke.LightInfluence = "Pipe smoke",0,.55
		smoke.Color = ColorSequence.new(Color3.fromRGB(161,151,143))
		smoke.Lifetime = NumberRange.new(.13,.24)
		smoke.Speed = NumberRange.new(length*.24,length*.48)
		smoke.Size = NumberSequence.new(length*.045,length*.15)
		smoke.Transparency = NumberSequence.new(.64,1)
		smoke.Parent = at
		local light = Instance.new("PointLight")
		light.Enabled, light.Color, light.Range, light.Brightness = false,Color3.fromRGB(255,142,53),length*.19,2
		light.Parent = at
		table.insert(result,{at=at,fire=fire,flash=flash,smoke=smoke,light=light})
	end
	return result
end

-- The binder cannot render emitters. Its soft pictures exist only during
-- the flash and its short smoke fade. Nothing covers an idle pipe.
local function puff(body, tint)
	local part = Instance.new("Part")
	part.Name, part.Size, part.CFrame = "Pipe puff",Vector3.one*.02,body.CFrame
	part.Anchored, part.Transparency = true,1
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false,false,false,false
	local image = Instance.new("Decal")
	image.Face, image.Texture, image.Color3 = Enum.NormalId.Back,smokeTexture,tint
	image.Parent, part.Parent = part,body
	return image
end

local function show(image,pose,width,alpha)
	image.Parent.CFrame = pose
	image.Parent.Size = Vector3.new(width,width,.02)
	image.Transparency = 1-alpha
end

-- A flash has depth even when seen straight down the pipe. Its white-hot
-- base, amber middle and orange tip expand together and vanish in 130 ms.
-- Only create these during ignition. In flight they move with the hull.
local function tongue(w, color)
	local part = Instance.new("Part")
	part.Name,part.Material,part.Color = "Exhaust flash",Enum.Material.Neon,color
	part.Size,part.Transparency = Vector3.one*.02,1
	part.CanCollide,part.CanTouch,part.CanQuery,part.CastShadow = false,false,false,false
	part.Massless,part.Anchored = true,w.preview
	part.CFrame = w.body.CFrame
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType,mesh.Parent = Enum.MeshType.Sphere,part
	local weld
	if not w.preview then
		weld = Instance.new("Weld")
		weld.Part0,weld.Part1,weld.Parent = w.body,part,part
	end
	part.Parent = w.body
	return {part=part,mesh=mesh,weld=weld}
end

local function stretch(layer, mouth, distance, width, length, opacity)
	local pose = mouth*CFrame.new(0,0,-distance)
	if layer.weld then layer.weld.C0=pose else layer.part.CFrame=layer.part.Parent.CFrame*pose end
	layer.mesh.Scale = Vector3.new(width,width,length)/layer.part.Size.X
	layer.part.Transparency = 1-opacity
end

local function extinguish(jet)
	jet.light.Enabled = false
	if jet.flame then
		for _,layer in jet.flame do layer.part:Destroy() end
		jet.flame = nil
	end
end

local function clearPop(jet)
	extinguish(jet)
	if jet.images then
		for _,image in jet.images do image.Parent:Destroy() end
		jet.images = nil
	end
	jet.fired = nil
end

local function firePipe(w,jet,now)
	clearPop(jet)
	jet.fired = now
	jet.flame = {
		tongue(w,Color3.fromRGB(255,68,5)),
		tongue(w,Color3.fromRGB(255,157,12)),
		tongue(w,Color3.fromRGB(255,245,165)),
	}
	if w.preview then
		jet.images = {
			smoke=puff(w.body,Color3.fromRGB(145,136,128)),
			orange=puff(w.body,Color3.fromRGB(255,101,16)),
			hot=puff(w.body,Color3.fromRGB(255,247,184)),
		}
	else
		jet.light.Enabled = true
		jet.flash:Emit(4)
		jet.fire:Emit(8)
		jet.smoke:Emit(3)
	end
end

local function visible(view)
	local node = view
	while node do
		if node:IsA("GuiObject") and not node.Visible then return false end
		if node:IsA("ScreenGui") then return node.Enabled end
		node = node.Parent
	end
	return false
end

local function backfire(w,model,now)
	local view = w.preview and model:FindFirstAncestorWhichIsA("ViewportFrame")
	local active = if w.preview then view and view.CurrentCamera and visible(view) else model:GetAttribute("State") == "FLYING"
	if not active then
		w.nextPop,w.double = nil,nil
		for _,jet in w.jets do if jet.fired then clearPop(jet) end end
		return
	end
	w.nextPop = w.nextPop or now+random:NextNumber(1.1,2.1)
	if now >= w.nextPop then
		-- Sometimes both banks fire together, as in the reference.
		local i = random:NextInteger(1,#w.jets)
		local jet = w.jets[i]
		firePipe(w,jet,now)
		if random:NextNumber()<.55 then firePipe(w,w.jets[if i%2==1 then i+1 else i-1],now) end
		w.double = not w.double and random:NextNumber()<.28
		w.nextPop = now + (if w.double then random:NextNumber(.15,.21) else random:NextNumber(3.2,6.8))
	end
	for _,jet in w.jets do
		if not jet.fired then continue end
		local age = now-jet.fired
		if age>=.24 then clearPop(jet); continue end
		if age>=.13 then
			if jet.flame then extinguish(jet) end
		else
			local power = math.min(1,.68+age*20)*math.clamp((.13-age)/.075,0,1)
			local length = w.body.Size.Z*.15*power
			local width = w.body.Size.Z*.047*math.sqrt(power)
			local mouth = jet.at.CFrame
			stretch(jet.flame[1],mouth,length*.55,width*.79,length*.96,.52*power)
			stretch(jet.flame[2],mouth,length*.30,width,length*.65,.78*power)
			stretch(jet.flame[3],mouth,length*.14,width*.74,length*.34,power)
			jet.light.Brightness = 3*power
		end
		local images = jet.images
		if not images then continue end
		local length = w.body.Size.Z
		local mouth = jet.at.WorldCFrame
		local function pose(d)
			return CFrame.new(mouth.Position+mouth.LookVector*length*d)*view.CurrentCamera.CFrame.Rotation
		end
		local k = age/.24
		show(images.smoke,pose(.018+.10*k),length*(.065+.12*k),.4*(1-k))
		if age<.13 then
			local f = 1-(age/.13)^2
			show(images.orange,pose(.036),length*.14,f)
			show(images.hot,pose(.016),length*.073,f)
		elseif images.hot then
			images.hot.Parent:Destroy()
			images.orange.Parent:Destroy()
			images.hot,images.orange = nil,nil
		end
	end
end

local function spray(body)
	local result = {}
	for i, side in {-1, 1} do
		local at, jet = emission(body, "Breach spray", Vector3.zero, Vector3.new(side,.31,.7))
		-- Elongate a round drop along its flight direction, like the preview's spray.
		jet.Texture = "rbxasset://textures/whiteCircle.png"
		jet.Orientation = Enum.ParticleOrientation.VelocityParallel
		jet.Color = ColorSequence.new(Color3.fromRGB(229,250,255), Color3.fromRGB(115,191,234))
		jet.LightEmission = .42
		jet.SpreadAngle = Vector2.new(13,18)
		jet.Lifetime = NumberRange.new(.44,.78)
		jet.Speed = NumberRange.new(body.Size.Z * .58, body.Size.Z * .94)
		jet.Acceleration = Vector3.new(0, -body.Size.Z*.75, 0)
		jet.Size = NumberSequence.new(body.Size.Z*.038, body.Size.Z*.012)
		jet.Squash = NumberSequence.new(-.6)
		jet.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0,.16), NumberSequenceKeypoint.new(.63,.3), NumberSequenceKeypoint.new(1,1)})
		result[i] = {at=at, jet=jet, side=side}
	end
	return result
end

function Motion.wear(model, id, body, shape, layers, preview)
	local w = {id=id, body=body, preview=preview, start=os.clock()}
	local box = shape.pieces.body
	-- Authoring X goes from the nose to the tail in units of one reference plane length.
	w.nose = box.min[3]/8.4 + .5
	w.tail = box.max[3]/8.4 + .5
	if id == "stealth" or id == "hot_rod" then
		local name = id == "stealth" and "comet" or "flames"
		local glow = id == "stealth" and 4 or .9
		w.frames = {}
		for i = 1, 3 do
			local d = layer(layers, name, body, UP, i+2, glow)
			d.UVScale = Vector2.one * (248/1024)
			w.frames[i] = d
		end
		if id == "stealth" then
			w.top = layer(layers,"lines",body,UP,1,1)
			w.bottom = layer(layers,"lines",body,DOWN,1,1)
			w.top.UVScale = Vector2.new(.5,1)
			-- The bottom face sees the other side of the box, with its length axis reversed.
			w.bottom.UVScale = Vector2.new(.5,-1)
			w.bottom.UVOffset = Vector2.new(.5,1)
			w.top.Transparency, w.bottom.Transparency = 0, 0
		else
			w.jets = pipes(body,shape.ports)

		end
	elseif id == "shark_jet" then
		w.top = layer(layers,"water",body,UP,1,.75)
		w.top.UVScale = Vector2.new(1,(w.tail-w.nose)/4.2)
		w.spray = spray(body)
		local low = Vector3.new(table.unpack(box.min))
		local high = Vector3.new(table.unpack(box.max))
		w.box = {center=(low+high)/2, scale=body.Size/(high-low)}
	elseif id == "race_car" then
		w.top = layer(layers,"shine",body,UP,1,.53)
		w.top.UVScale = Vector2.new(1,(w.tail-w.nose)/.7)
	else
		return
	end
	worn[model] = w
end

function Motion.clear(model)
	worn[model] = nil
end

local function flipbook(w, t)
	local phase = t/(w.id == "stealth" and 2 or 2.5)*16
	local cell = math.floor(phase)
	local fade = phase-cell
	for i, decal in w.frames do
		local index = (cell+i-2)%16
		if w.cell ~= cell then
			decal.UVOffset = Vector2.new(index%4/4 + 4/1024, math.floor(index/4)/4 + 4/1024)
		end
		decal.Transparency = i == 1 and fade or i == 2 and 0 or 1-fade
	end
	w.cell = cell
end

local function breach(w, t, dt)
	local age = t%4
	local wave = (age-.47)/.6
	w.top.Transparency = 0
	w.top.UVOffset = Vector2.new(0,(wave-w.tail+.4)/4.2)
	-- Move both sources along the hull as the spray separates from the nose and cheeks.
	if age < .37 or age > .82 then return end
	local x = math.clamp((age-.37)/.6,.03,.66)
	w.drops = (w.drops or 0) + math.min(dt,.08)*240
	local count = math.floor(w.drops)
	w.drops -= count
	if count == 0 then return end
	local body, box = w.body, w.box
	for _, jet in w.spray do
		local point = Vector3.new(jet.side*math.min(.02+x*.15,.05), .04+math.min(x,.25)*.24, x-.5)*8.4
		jet.at.Position = (point - box.center) * box.scale
		jet.jet:Emit(count)
	end
end

function Motion.step(now, eye, near)
	for model, w in worn do
		if not model.Parent or not w.body.Parent then
			worn[model] = nil
		elseif w.preview or (w.body.Position - eye).Magnitude <= near then
			local t = now-w.start
			local dt = w.last and math.min(.1,now-w.last) or 0
			w.last = now
			if w.frames then flipbook(w,t) end
			if w.id == "shark_jet" then
				breach(w,t,dt)
			elseif w.id == "race_car" then
				local sweep = math.min(t%2,1)*2.05-.45
				w.top.Transparency = 0
				w.top.UVOffset = Vector2.new(0,.5+(sweep-w.tail)/.7)
			elseif w.id == "stealth" then
				local strength = 1.5+.36*math.sin(t*math.pi/2)
				w.top.EmissiveStrength, w.bottom.EmissiveStrength = strength, strength
			elseif w.jets then
				backfire(w,model,now)
			end
		elseif w.last then
			w.last = nil
			if w.jets then
				for _,jet in w.jets do clearPop(jet) end
				w.nextPop,w.double = nil,nil
			end
		end
	end
end

return Motion
