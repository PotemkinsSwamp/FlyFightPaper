-- Cosmetic only. Probe real snow triangles, never the rectangular mesh bounds.
-- A crash can remove a plane immediately. Its powder stays in world space.
local Run=game:GetService("RunService")
local root=script.Parent.Parent
local Powder={}
local up=Vector3.yAxis
local cell=100
local function key(x,z) return math.floor(x/cell)*1000+math.floor(z/cell) end
local function emitter(parent,name,texture,sizes,speed,life,transparency)
	local p=Instance.new("ParticleEmitter")
	p.Name=name
	p.Texture="rbxasset://textures/particles/"..texture
	p.Color=ColorSequence.new(Color3.fromRGB(128,182,223),Color3.fromRGB(245,253,255))
	p.LightInfluence,p.LightEmission=0,0
	p.EmissionDirection=Enum.NormalId.Top
	p.SpreadAngle=Vector2.new(62,62)
	p.Lifetime=NumberRange.new(life*.68,life)
	p.Speed=NumberRange.new(speed*.43,speed)
	p.Rate=0
	p.Rotation=NumberRange.new(-180,180)
	p.RotSpeed=NumberRange.new(-120,120)
	p.LockedToPart=false
	p.Size=sizes
	p.Transparency=NumberSequence.new({
		NumberSequenceKeypoint.new(0,transparency),
		NumberSequenceKeypoint.new(.36,transparency+.06),
		NumberSequenceKeypoint.new(1,1),
	})
	p.Parent=parent
	return p
end

local function spray(folder)
	local source=Instance.new("Part")
	source.Name="LoosePowder"
	source.Size=Vector3.new(1.5,.22,1.5)
	source.Anchored,source.CastShadow,source.Transparency=true,false,1
	source.CanCollide,source.CanQuery,source.CanTouch=false,false,false
	source.Parent=folder
	local mist=emitter(source,"Plume","smoke_main.dds",NumberSequence.new(4,23),26,.92,.08)
	mist.Color=ColorSequence.new(Color3.fromRGB(146,193,231),Color3.fromRGB(252,253,255))
	local crest=emitter(source,"Crest","smoke_main.dds",NumberSequence.new(3,15),33,.77,.1)
	crest.Color=ColorSequence.new(Color3.new(1,1,1))
	crest.Speed,crest.LightEmission=NumberRange.new(18,33),.39
	local wake=emitter(source,"Wake","smoke_main.dds",NumberSequence.new(4,14),19,.74,.18)
	local flecks=emitter(source,"Flakes","SquareParticle.png",NumberSequence.new(.81,.1),39,.71,0)
	flecks.Color=ColorSequence.new(Color3.fromRGB(249,255,255),Color3.fromRGB(104,167,230))
	flecks.Acceleration=-up*68
	mist.Drag,wake.Drag=2,1
	return function(point,hit)
		local low=root:GetAttribute("Quality")=="Low"
		source.Position=point+up*.38
		if hit then
			mist:Emit(low and 16 or 30)
			crest:Emit(low and 10 or 21)
			flecks:Emit(low and 24 or 51)
		else
			wake:Emit(low and 3 or 6)
			crest:Emit(low and 1 or 3)
			flecks:Emit(low and 2 or 5)
		end
	end
end

-- Static snow is indexed once. Train caps follow their cars separately.
function Powder.new(folder)
	local grid,train={},{}
	local function add(part,mesh,scale)
		local n=part.Name
		if part.Material~=Enum.Material.Snow or n:match("^Outside") or n:match("^Veil")
			or n:match("^Polar") then return end
		local cf=part.CFrame
		local size=part.Size*.5
		local extent=cf.RightVector:Abs()*size.X+cf.UpVector:Abs()*size.Y+cf.LookVector:Abs()*size.Z
		local item={part=part,mesh=mesh,scale=scale,extent=extent}
		if n:match("^Train") then table.insert(train,item) return end
		local a,b=cf.Position-extent,cf.Position+extent
		for x=math.floor(a.X/cell),math.floor(b.X/cell) do
			for z=math.floor(a.Z/cell),math.floor(b.Z/cell) do
				local k=x*1000+z
				grid[k]=grid[k] or {}
				table.insert(grid[k],item)
			end
		end
	end

	local function onSurface(list,a,b)
		if not list then return nil end
		local mid=(a+b)*.5
		local half=(a-b):Abs()*.5
		for _,item in list do
			local part=item.part
			local delta=(part.Position-mid):Abs()-item.extent-half
			if delta.X>0 or delta.Y>0 or delta.Z>0 or part.Parent~=folder or part.LocalTransparencyModifier==1 then continue end
			local cf=part.CFrame
			local origin=cf:PointToObjectSpace(a)/item.scale
			local direction=cf:VectorToObjectSpace(b-a)/item.scale
			local face,point=item.mesh:RaycastLocal(origin,direction)
			if face then return cf:PointToWorldSpace(point*item.scale) end
		end
	end
	local function probe(a,b)
		local i,j=key(a.X,a.Z),key(b.X,b.Z)
		return onSurface(grid[i],a,b) or (i~=j and onSurface(grid[j],a,b)) or onSurface(train,a,b)
	end
	return {add=add,probe=probe}
end

-- Sample the nose, belly and both wings along their last flight segment.
-- Keep the last sample for the first crumple frame, even after motion stops.
function Powder.trace(index,before,after,size,crash)
	local span,depth=size.X*.43,size.Z*.42
	local reach=math.clamp(size.Y*.34,1.6,3.1)
	local function check(x,z)
		local here=after*Vector3.new(x,0,z)
		local prev=before*Vector3.new(x,0,z)
		local delta=here-prev
		local high=math.max(2.6,reach)
		local low=reach+(crash and 3 or .6)
		local at=index.probe(here+up*high,here-up*low)
		if at then return at end
		if delta.Magnitude>1.2 then
			return index.probe(prev+up*.4,here-up*reach)
		end
	end
	return check(0,-depth) or check(0,0) or check(-span,depth*.33) or check(span,depth*.33)
end

function Powder.start(index,folder)
	local emit=spray(folder)
	local planes=workspace:WaitForChild("Planes")
	local recent={}
	local clock=0
	local function update(plane,body,t)
		local state=plane:GetAttribute("State")
		local s=recent[plane]
		local crash=state=="DESTROYED"
		if state~="FLYING" and not (crash and s) then recent[plane]=nil return end
		local cf=body.CFrame
		if not s then
			recent[plane]={cf=cf,t=t,last=-1,burst=-1}
			return
		end
		local delta=cf.Position-s.cf.Position
		local dt=math.max(.001,t-s.t)
		local before=s.cf
		s.cf,s.t=cf,t
		if crash then recent[plane]=nil end
		if delta.Magnitude>math.max(50,dt*420) then return end
		if not crash and delta.Magnitude<.16 then return end
		local point=Powder.trace(index,before,cf,plane:GetAttribute("ContactSize") or body.Size,crash)
		if not point then return end
		local impact=crash or -delta.Y/dt>19 or t-s.last>.24
		if impact and (t-s.burst>.28 or (crash and t-s.burst>.12)) then
			emit(point,true)
			s.burst=t
		elseif not s.mark or (s.mark-point).Magnitude>=2.2 then
			emit(point,false)
		end
		s.last,s.mark=t,point
	end
	local connection
	connection=Run.Heartbeat:Connect(function(dt)
		if not folder.Parent then connection:Disconnect() return end
		if folder.Parent~=workspace then table.clear(recent) return end
		clock+=dt
		if clock<1/45 then return end
		clock=0
		local t=os.clock()
		local camera=workspace.CurrentCamera
		if not camera then return end
		for plane in recent do if plane.Parent~=planes then recent[plane]=nil end end
		for _,plane in planes:GetChildren() do
			local body=plane:FindFirstChild("Root")
			if body and (camera.CFrame.Position-body.Position).Magnitude<525 then
				update(plane,body,t)
			else recent[plane]=nil end
		end
	end)
end

return Powder
