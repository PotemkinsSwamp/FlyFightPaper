-- City and Snow Day share the same room. Keep the camera in it.
local root=game.ReplicatedStorage.FlyFightPaper
local lighting=game:GetService("Lighting")
local V,CF,rgb=Vector3,CFrame,Color3.fromRGB
local function ramp(n,a,b)
	local x=math.clamp((n-a)/(b-a),0,1)
	return x*x*(3-2*x)
end

local function zone(folder,name,position,dimensions,dir)
	local p=Instance.new("Part")
	p.Name,p.Size,p.Transparency=name,dimensions,1
	p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false
	p.CFrame=CF.lookAt(position,position+dir,if math.abs(dir.Unit.Y)>.97 then V.zAxis else V.yAxis)
	p.Parent=folder
	return p
end

local function spray(p,mist,scale,speed,life,opacity)
	local e=Instance.new("ParticleEmitter")
	e.Enabled=false
	e.Texture="rbxasset://textures/particles/"..(if mist then "smoke_main.dds" else "SquareParticle.png")
	e.EmissionDirection=Enum.NormalId.Front
	e.SpreadAngle=if mist then Vector2.new(23,20) else Vector2.new(14,12)
	e.Lifetime=NumberRange.new(life*.71,life)
	e.Speed=NumberRange.new(speed*.77,speed*1.12)
	e.Color=ColorSequence.new(rgb(195,228,249),rgb(255,255,255))
	e.Size=NumberSequence.new({
		NumberSequenceKeypoint.new(0,scale*.26),NumberSequenceKeypoint.new(.56,scale),
		NumberSequenceKeypoint.new(1,if mist then scale*1.45 else scale*.25)})
	e.Transparency=NumberSequence.new({
		NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.12,1-opacity),
		NumberSequenceKeypoint.new(.49,1-opacity*.86),NumberSequenceKeypoint.new(1,1)})
	e.LightInfluence,e.LightEmission=.08,if mist then .04 else .38
	if mist then
		e.Rotation=NumberRange.new(0,360)
		e.RotSpeed=NumberRange.new(-55,55)
	else
		e.Orientation=Enum.ParticleOrientation.VelocityParallel
		e.Squash=NumberSequence.new(-.68)
	end
	e.Parent=p
	local carry=0
	return function(rate,dt)
		carry+=rate*math.min(dt,.1)
		local n=math.floor(carry)
		if n>0 then e:Emit(n) carry-=n end
	end
end

local function whiteout(folder)
	local ducts=require(root.Trial.TownSettings).world.ducts
	local jets={}
	for _,id in ducts.vents do
		local x,z=table.unpack(ducts.rooms[id])
		local origin=V.new(x,ducts.floor_y-17,z)
		local funnel=zone(folder,"Cold air "..id,origin,V.new(128,128,6),V.new(-x*.00038,-1,-z*.00066))
		local fog=spray(funnel,true,237,424,1.61,.72)
		local ice=spray(funnel,false,3.6,538,1.43,.95)
		local light=Instance.new("PointLight")
		light.Color=rgb(153,221,255)
		light.Range=60
		light.Parent=funnel
		local offset=if id=="D" then 0 elseif id=="M" then .09 else .22
		table.insert(jets,function(t,dt)
			local n=ramp(t,.38+offset,1.09+offset)*(1-ramp(t,2.17,2.62))
			light.Brightness=4*n
			fog(98*n,dt)
			ice(285*n,dt)
		end)
	end
	local wind=zone(folder,"Snow curtain",V.zero,V.new(410,168,64),V.xAxis)
	local gust=spray(wind,true,118,159,.96,.49)
	local flakes=spray(wind,false,1.74,225,.83,1)
	local close=zone(folder,"Lens flurries",V.zero,V.new(172,74,34),V.xAxis)
	local streak=spray(close,false,.45,126,.62,.92)
	return function(cam,t,arrived,a,dt,fx,blur)
		for _,jet in jets do jet(t,dt) end
		local whip=ramp(t,1.05,2.44)
		local unveil=if arrived then ramp(a,.04,1.55) else 0
		local pull=ramp(t,0,1.15)
		local eye=V.new(-152,272,184):Lerp(V.new(-310,362,312),pull):Lerp(V.new(-430,280,370),whip)
		local target=V.new(-470,466,740):Lerp(V.new(-457,607,740),pull)
		-- Only turn away from the vent once the viewer is inside the cloud.
		local engulf=ramp(t,1.62,2.32)
		local roll=CF.lookAt(eye,target)*CF.Angles(0,0,.038*whip)
		local city=CF.lookAt(V.new(-737+174*unveil,389-78*unveil,388-45*unveil),V.new(-45,136,0))
		cam.CFrame=roll:Lerp(city,ramp(t,2.3,2.88))
		cam.FieldOfView=64-17*pull+21*whip-9*unveil
		local dir=cam.CFrame:VectorToWorldSpace(V.new(.85,-.32,.74))
		local pos=cam.CFrame*V.new(-57,24,-122)
		wind.CFrame=CF.lookAt(pos,pos+dir)
		pos=cam.CFrame*V.new(-27,12,-44)
		close.CFrame=CF.lookAt(pos,pos+dir)
		local n=ramp(t,.97,1.96)*(1-unveil)
		gust(112*n,dt)
		flakes(830*n,dt)
		streak(545*n,dt)
		local white=engulf*(1-ramp(a,.11,1.02))
		fx.TintColor=Color3.new(1,1,1):Lerp(rgb(194,227,255),n)
		fx.Brightness=.035*n+.5*white
		fx.Contrast=-.99*white
		blur.Size=10*white
	end
end

-- Melt existing skins in place. Lower the sculpted banks through the rug
-- and break the roof caps down to a damp sheen before the sun dries them.
local function thaw(folder)
	local layers,steam={},{}
	local snow=workspace:FindFirstChild("SnowDay")
	local rng=Random.new(622)
	if snow then
		for _,p in snow:GetChildren() do
			if not p:IsA("MeshPart") or p.Name=="IceCluster" then continue end
			local floor=p.Name:match("^Floor") or p.Name=="Banks" or p.Name=="Drift1"
			local wet=p.Name=="IceWater1" or p.Name=="Glaze" or p.Name=="Basin"
			local sky=p.Name:match("^Flakes") or p.Name:match("^Train")
			local start=if sky then 0 elseif wet then 1.37 elseif floor then 1.05
				else .34+.73*math.clamp((p.Position.X+980)/1960,0,1)+rng:NextNumber(0,.42)
			local depth=if sky or wet then 0 elseif floor then 4.4 elseif p.Name:match("^Powder") then 2.6 else 4.2
			table.insert(layers,{p=p,start=start,duration=if sky then .65 else rng:NextNumber(1.09,1.43),
				depth=depth,cf=p.CFrame,alpha=p.LocalTransparencyModifier,color=p.Color,shine=p.Reflectance})
		end
	end
	local rays=RaycastParams.new()
	rays.FilterType=Enum.RaycastFilterType.Include
	rays.FilterDescendantsInstances={workspace.Arena.CityToys,workspace.CityRug}
	for _,xz in {{0,0},{-76,76},{-76,-76},{-215,225},{-440,200},{-140,309},{-306,-125},
		{187,147},{284,40},{67,269},{-350,110},{-111,-257},{-248,72},{-91,180},{-315,301}} do
		local hit=workspace:Raycast(V.new(xz[1],455,xz[2]),-V.yAxis*460,rays)
		if hit then
			local p=zone(folder,"Melt mist",hit.Position+V.yAxis*3,V.new(46,46,3),V.new(.12,1,.23))
			local vapor=spray(p,true,59,41,1.35,.24)
			local drip=zone(folder,"Runoff",hit.Position+V.yAxis*4,V.new(76,70,3),-V.yAxis)
			local drops=spray(drip,false,1.08,54,.62,.93)
			local delay=rng:NextNumber(0,.48)
			table.insert(steam,function(t,dt)
				local n=ramp(t,.44+delay,1.17+delay)*(1-ramp(t,2.03,2.89))
				vapor(n*14,dt)
				if hit.Position.Y>35 then drops(76*n,dt) end
			end)
		end
	end
	local function restore()
		for _,v in layers do
			local p=v.p
			if p.Parent then
				p.LocalTransparencyModifier,p.Color,p.Reflectance=v.alpha,v.color,v.shine
				if v.depth>0 then p.CFrame=v.cf end
			end
		end
	end
	local function play(cam,t,arrived,a,dt,fx,blur)
		local sun=ramp(t,.27,1.95)*(1-ramp(t,2.15,3.75))
		local sweep=ramp(t,0,4.18)
		local eye=V.new(-550,352,477):Lerp(V.new(-625,252,340),sweep)
		cam.CFrame=CF.lookAt(eye,V.new(-55,193-100*sweep,88*sweep))
		cam.FieldOfView=57+7*sweep
		for _,v in layers do
			if v.done or t<v.start then continue end
			local p=v.p
			local k=ramp(t,v.start,v.start+v.duration)
			p.LocalTransparencyModifier=v.alpha+(1-v.alpha)*ramp(k,.22,1)
			if v.depth>0 then p.CFrame=v.cf-V.yAxis*(v.depth*k^1.6) end
			p.Color=v.color:Lerp(rgb(153,203,221),k*.8)
			p.Reflectance=v.shine+.37*math.sin(k*math.pi)
			v.done=k>=1
		end
		for _,f in steam do f(t,dt) end
		fx.TintColor=Color3.new(1,1,1):Lerp(rgb(255,238,198),sun*.69)
		fx.Brightness=.057*sun
		fx.Contrast=.035*sun
		blur.Size=0
	end
	return play,restore
end

return function(freezing)
	local cam=workspace.CurrentCamera
	local baseline=cam.FieldOfView
	local folder=Instance.new("Folder")
	folder.Name="Weather change"
	folder.Parent=cam
	local fx=Instance.new("ColorCorrectionEffect")
	fx.Name="Winter light"
	fx.Parent=cam
	local blur=Instance.new("BlurEffect")
	blur.Size=0
	blur.Parent=cam
	local render,reset
	if freezing then render=whiteout(folder) else render,reset=thaw(folder) end
	return function(t,arrived,a,dt)
		render(cam,t,arrived,a,dt,fx,blur)
	end,function()
		if reset then reset() end
		folder:Destroy()
		fx:Destroy()
		blur:Destroy()
		cam.FieldOfView=baseline
	end
end
