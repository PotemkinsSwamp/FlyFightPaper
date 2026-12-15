-- Snow is emitted through volumes in world space. Turning does not rotate the storm.
local Run=game:GetService("RunService")
local Blizzard=require(script.Parent.Blizzard)
local root=script.Parent.Parent
local function volume(folder,name,dims,width,speed,lifetime,streak)
	local zone=Instance.new("Part")
	zone.Name,zone.Size=name,dims
	zone.Anchored,zone.CanCollide,zone.CanTouch,zone.CanQuery=true,false,false,false
	zone.CastShadow,zone.Transparency=false,1
	local snow=Instance.new("ParticleEmitter")
	snow.Name="Windblown"
	snow.Shape=Enum.ParticleEmitterShape.Box
	snow.ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume
	snow.Texture=if name=="FineSnow" then "rbxasset://textures/particles/SquareParticle.png"
		else "rbxasset://textures/particles/smoke_main.dds"
	snow.Color=ColorSequence.new(Color3.fromRGB(223,241,255),Color3.new(1,1,1))
	snow.Speed=NumberRange.new(speed*.82,speed*1.2)
	snow.Lifetime=NumberRange.new(lifetime*.78,lifetime)
	snow.Size=NumberSequence.new(width)
	snow.Squash=NumberSequence.new(streak)
	snow.Orientation=Enum.ParticleOrientation.VelocityParallel
	snow.SpreadAngle=Vector2.new(11,13)
	snow.LightInfluence,snow.LightEmission=0,.42
	snow.EmissionDirection=Enum.NormalId.Front
	snow.LockedToPart=false
	snow.Transparency=NumberSequence.new({
		NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.15,.15),
		NumberSequenceKeypoint.new(.68,.05),NumberSequenceKeypoint.new(1,1),
	})
	snow.Rate=0
	snow.Parent=zone
	zone.Parent=folder
	return function(pos,wind,power,dt)
		zone.CFrame=CFrame.lookAt(pos-wind*speed*lifetime*.44,pos)
		if power<=0 then
			snow:Clear()
			return
		end
		local density=if root:GetAttribute("Quality")=="Low" then .5 else 1
		local n=math.clamp(dt,0,.1)*power*density*380
		snow:Emit(math.floor(n+math.random()))
	end
end

return function(folder)
	local near=volume(folder,"CloseFlurries",Vector3.new(150,106,148),1.05,83,1.45,-.91)
	local far=volume(folder,"Crosswind",Vector3.new(420,215,372),2.2,110,2.35,-.93)
	local powder=volume(folder,"FineSnow",Vector3.new(240,174,206),.42,57,2.2,-.39)
	local active=false
	local connection
	connection=Run.RenderStepped:Connect(function(dt)
		if not folder.Parent then connection:Disconnect() return end
		local power,_,sign,age=Blizzard.current()
		if power<=0 and not active then return end
		active=power>0
		local camera=workspace.CurrentCamera
		if not camera then return end
		local wind=Vector3.new(sign,-.43+.12*math.sin(age*1.6),.34*math.sin(age*.52)).Unit
		local eye=camera.CFrame
		local forward=eye.LookVector
		near(eye.Position+forward*63,wind,power,dt)
		powder(eye.Position+forward*102,wind,power,dt)
		far(eye.Position+forward*182,wind,power,dt)
	end)
end
