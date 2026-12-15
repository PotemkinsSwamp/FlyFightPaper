-- A small, local 3D set. Never move a real pilot or the playable rooms.
local Players=game:GetService("Players")
local me=Players.LocalPlayer
local root=game.ReplicatedStorage.FlyFightPaper
local V,CF=Vector3,CFrame
local function ease(u)
	u=math.clamp(u,0,1)
	return u*u*(3-2*u)
end
local function copyPlane(pilot)
	local plane=Instance.new("Model")
	local body=pilot:FindFirstChild("Root")
	local appearance=pilot:FindFirstChild("Appearance")
	if not body or not appearance then plane:Destroy() return end
	for _,p in appearance:GetDescendants() do
		if not p:IsA("BasePart") or p.Transparency>=1 or p.Name:match("^Mount") then continue end
		local part=p:Clone()
		for _,child in part:GetChildren() do
			if not (child:IsA("DataModelMesh") or child:IsA("SurfaceAppearance") or child:IsA("Decal")) then child:Destroy() end
		end
		part.Anchored=true
		part.LocalTransparencyModifier=0
		part.CFrame=body.CFrame:ToObjectSpace(p.CFrame)
		part.Parent=plane
	end
	if not plane:FindFirstChildWhichIsA("BasePart") then plane:Destroy() return end
	plane.WorldPivot=CF.identity
	local size=plane:GetExtentsSize()
	plane:ScaleTo(4.85/math.max(size.X,size.Z,.1))
	return plane
end
-- Straight out of one window, bank through a quarter circle and line up
-- with the perpendicular wing. Follow the same path backwards on return.
local bend=75*math.pi*.5
local length=32+bend+93
local function track(d)
	local x,z
	if d<32 then x,z=0,-d
	elseif d<32+bend then
		local a=(d-32)/75
		x,z=75*math.cos(a)-75,-32-75*math.sin(a)
	else x,z=-75-(d-32-bend),-107 end
	local a=math.clamp(d/length,0,1)
	return V.new(x,15-6*math.sin(math.pi*a)^2,z)
end

-- Reuse the actual classroom landmarks behind the glass, with only the
-- details that read across the lawn. No second gameplay model.
local function landmark(scene,lab)
	local name=if lab then "Volcano" else "CityToys"
	local parked=game.ReplicatedStorage.MapShelf[if lab then "Lab" else "Town"].Arena
	local source=parked:FindFirstChild(name) or workspace.Arena:FindFirstChild(name)
	if not source then return end
	local set=Instance.new("Model")
	set.Name="Across the room"
	local skip={["Faded type"]=true,Fluting=true,Fray=true,["Lava bead"]=true,["Torn end"]=true,["Crater lining"]=true}
	for _,v in source:GetChildren() do
		if not v:IsA("BasePart") or v.Transparency>=1 then continue end
		if lab and skip[v.Name] or not lab and not v.Name:match("^bell%-tower/") then continue end
		local copy=v:Clone()
		copy.Anchored=true
		copy.Parent=set
	end
	if not set:FindFirstChildWhichIsA("BasePart") then set:Destroy() return end
	local frame,size=set:GetBoundingBox()
	set.WorldPivot=CF.new(frame.X,frame.Y-size.Y*.5,frame.Z)
	set:ScaleTo((if lab then 20 else 26)/size.Y)
	set:PivotTo(if lab then CF.new(-205,5,-107)*CF.Angles(0,math.pi/2,0) else CF.new(0,.1,37))
	set.Parent=scene
end

return function(parent,reverse)
	local scene=Instance.new("ViewportFrame")
	scene.Name="Window flight"
	scene.Size=UDim2.fromScale(1,1)
	scene.BorderSizePixel=0
	scene.Ambient=Color3.fromRGB(192,196,213)
	scene.LightColor=Color3.fromRGB(255,244,217)
	scene.LightDirection=V.new(.45,-.84,.34)
	scene.BackgroundColor3=Color3.fromRGB(98,199,255)
	local cam=Instance.new("Camera")
	cam.Parent=scene
	scene.CurrentCamera=cam
	local yard=root.Trial.Courtyard:Clone()
	yard.Parent=scene
	landmark(scene,not reverse)
	local out=yard[if reverse then "Lab sash" else "City sash"]
	local into=yard[if reverse then "City sash" else "Lab sash"]
	local fromCF,toCF=out:GetPivot(),into:GetPivot()
	local planes={}
	local candidates=workspace.Planes:GetChildren()
	local mine=workspace.Planes:FindFirstChild(tostring(me.UserId))
	if mine then table.insert(candidates,1,mine) end
	for index,pilot in candidates do
		if index>1 and pilot==mine then continue end
		local copy=copyPlane(pilot)
		if copy then copy.Parent=scene table.insert(planes,copy) end
		if #planes==3 then break end
	end
	scene.Parent=parent
	local function frame(d)
		local k=if reverse then length-d else d
		local dir=if reverse then -1 else 1
		return CF.lookAt(track(k),track(k+dir*4))
	end
	local function update(t)
		local a=math.clamp(t/2.98,0,1)
		local speed=ease(a/.66)*ease((1-a)/.56)
		local d=-14+284*(a-.065*math.sin(a*math.pi*2))
		out:PivotTo(fromCF+V.yAxis*18*ease(t/.36))
		into:PivotTo(toCF+V.yAxis*18*ease((a-.68)/.19))
		local tilt=math.sin(math.pi*math.clamp((d-16)/(bend+32),0,1))*(if reverse then 1 else -1)
		local eye=frame(d-11)*V.new(0,2.65,0)
		cam.CFrame=CF.lookAt(eye,frame(d+8).Position+V.yAxis*1.25)*CF.Angles(0,0,tilt*.16)
		cam.FieldOfView=57+speed*17
		for i,p in planes do
			local side=if i==1 then 0 elseif i==2 then -1 else 1
			local lead=if i==1 then 0 else 5.3
			local cf=frame(d+lead)*CF.new(side*(6.1+speed*1.8),.4*math.sin(t*5+i)+lead*.17,0)
			p:PivotTo(cf*CF.Angles(.03,0,-tilt*.49+.09*math.cos(t*6+i)))
		end
	end
	return scene,update
end
