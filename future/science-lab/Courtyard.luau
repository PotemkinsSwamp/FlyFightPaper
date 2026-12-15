-- Full-scale continuous flight in the native world. Only the temporary formation moves.
local Players=game:GetService("Players")
local me=Players.LocalPlayer
local shelf=game.ReplicatedStorage.MapShelf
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
		part.CanCollide,part.CanTouch,part.CanQuery=false,false,false
		part.LocalTransparencyModifier=0
		part.CFrame=body.CFrame:ToObjectSpace(p.CFrame)
		part.Parent=plane
	end
	if not plane:FindFirstChildWhichIsA("BasePart") then plane:Destroy() return end
	plane.WorldPivot=CF.identity
	return plane
end
-- The real window in City is on the west wall. The lab faces the far
-- end of the court. Match the north-facing panes to the same opening
-- from either end. This transform is its own inverse.
local bridge=CF.new(-4400,0,-4300)*CF.Angles(0,math.pi,0)
local route={
	V.new(-450,379,-96),V.new(-921,404,-135),V.new(-1398,416,-163),
	V.new(-1940,350,-245),V.new(-2580,249,-177),V.new(-3200,205,-111),
	V.new(-3700,310,-190),V.new(-4020,462,-545),V.new(-4125,468,-1040),
	V.new(-4195,475,-1610),V.new(-4115,491,-2140),V.new(-4081,480,-2700),
	V.new(-4146,474,-3000),V.new(-4186,464,-3370),V.new(-4250,508,-3650),
}
local function path(d)
	local i=math.clamp(math.floor(d),1,#route-1)
	local t=d-i
	local a,b,c,e=route[math.max(1,i-1)],route[i],route[i+1],route[math.min(#route,i+2)]
	return .5*((2*b)+(c-a)*t+(2*a-5*b+4*c-e)*t*t+(-a+3*b-3*c+e)*t*t*t)
end

local function scenery(parent)
	local city=if workspace.Arena:FindFirstChild("Schoolyard") then workspace.Arena else shelf.Town.Arena
	local lab=if workspace.Arena:FindFirstChild("Volcano") then workspace.Arena else shelf.Lab.Arena
	local yard=Instance.new("Model")
	local grove=Instance.new("Model")
	local hidden={}
	local panes={}
	local function hide(p)
		hidden[p]=p.LocalTransparencyModifier
		p.LocalTransparencyModifier=1
	end
	local function copy(p,group)
		local part=p:Clone()
		for _,v in part:GetChildren() do
			if not (v:IsA("Decal") or v:IsA("SurfaceAppearance") or v:IsA("DataModelMesh")) then v:Destroy() end
		end
		part.Anchored=true
		part.CanCollide,part.CanQuery,part.CanTouch=false,false,false
		part.LocalTransparencyModifier=0
		part.CFrame=bridge*p.CFrame
		part.Parent=group
		return part
	end
	-- On each side, only fill the missing exterior. The interiors and
	-- the window jambs are the actual map under the gameplay camera.
	for _,v in city.Schoolyard:GetDescendants() do
		if not v:IsA("BasePart") then continue end
		if v.Position.Z<=-2970 and v.Name~="Grass" then
			if v.Position.X< -3020 then hide(v) end
			continue
		end
		if v.Position.Z<4300 and v.Position.X> -9500 then copy(v,yard) end
	end
	for _,v in city.CityToys:GetChildren() do
		if v:IsA("BasePart") and v.Position.X< -1470 then copy(v,yard) end
	end
	for _,v in lab["North courtyard"]:GetChildren() do
		if v:IsA("BasePart") and v.Name~="Distant lawn" then copy(v,grove) end
	end
	for _,p in city:GetChildren() do
		if p:IsA("BasePart") and p.Name:match("^Window") then
			local replica=copy(p,yard)
			if p.Name=="WindowGlass" then replica.Transparency=.24 end
		end
		if p.Name=="WindowGlass" and p.Position.Z==-250 then
			hide(p)
			-- Raise only the visible sash. Never move collision geometry.
			local copy=p:Clone()
			copy.CanCollide,copy.CanTouch,copy.CanQuery=false,false,false
			copy.Size=V.new(2,138,350)
			copy.LocalTransparencyModifier=0
			copy.Parent=parent
			table.insert(panes,{copy,CF.new(-1398,431,-250)})
		elseif p.Name=="WindowFrame" and p.Position.Z==-250 and p.Position.Y==360 then
			hide(p)
			local copy=p:Clone()
			copy.CanCollide,copy.CanTouch,copy.CanQuery=false,false,false
			copy.LocalTransparencyModifier=0
			copy.Parent=parent
			table.insert(panes,{copy,p.CFrame})
		end
	end
	for _,p in lab["Lab shell"]:GetChildren() do
		if p:IsA("BasePart") and p.Position.Z< -1270 and math.abs(p.Position.X)<1480 then
			local replica=copy(p,grove)
			if p.Name=="Pane" then replica.Transparency=.26 end
		end
		if p.Name=="Pane" and p.Position.X==-250 then hide(p) end
	end
	return function(isLab,lift)
		local snow=workspace:FindFirstChild("SnowDay")
		if snow and not isLab then
			for _,key in {"Frost1","Rime1","Veil1"} do
				local v=snow:FindFirstChild(key)
				if v and hidden[v]==nil then hide(v) end
			end
		end
		yard.Parent=if isLab then parent else nil
		grove.Parent=if isLab then nil else parent
		for _,v in panes do
			v[1].Parent=if isLab then nil else parent
			v[1].CFrame=v[2]+V.yAxis*(lift*134)
		end
	end,function()
		for p,alpha in hidden do if p.Parent then p.LocalTransparencyModifier=alpha end end
		for _,v in panes do v[1]:Destroy() end
		yard:Destroy()
		grove:Destroy()
	end
end

return function(reverse)
	local layer=Instance.new("Folder")
	layer.Name="ClassroomFlyover"
	layer.Parent=workspace.CurrentCamera
	local planes={}
	local mine=workspace.Planes:FindFirstChild(tostring(me.UserId))
	local candidates=workspace.Planes:GetChildren()
	if mine then table.insert(candidates,1,mine) end
	for index,pilot in candidates do
		if index>1 and pilot==mine then continue end
		local model=copyPlane(pilot)
		if model then model.Parent=layer table.insert(planes,model) end
		if #planes==3 then break end
	end
	local setScene,restore=scenery(layer)
	local blur=Instance.new("BlurEffect")
	blur.Name="Passing wind"
	blur.Size=0
	blur.Parent=workspace.CurrentCamera
	local cam=workspace.CurrentCamera
	local oldFov=cam.FieldOfView
	local lighting=game:GetService("Lighting")
	local roomSky=lighting:FindFirstChildWhichIsA("Sky")
	local outside=Instance.new("Sky")
	outside.CelestialBodiesShown=false
	if roomSky then roomSky.Parent=nil end
	outside.Parent=lighting
	local side=if reverse then -1 else 1
	local function frame(d)
		return CF.lookAt(path(d),path(d+.08*side))
	end
	local function update(age,arrived,arrival)
		local isLab=workspace:GetAttribute("ActiveMap")=="Lab"
		local transform=if isLab then bridge else CF.identity
		local outbound=math.min(age/2.91,1)
		local inbound=math.clamp(arrival/2.05,0,1)
		local d=8+side*7*(if arrived then inbound else outbound-1)
		local velocity=if arrived then 1-ease((arrival-1.45)/.6) else ease(age/.45)
		local turn=math.exp(-((d-7.3)^2)/2)
		local lean=side*(turn*.63-.135*math.sin(d*1.15))
		local lift=ease((2.05-math.abs(d-3))/.95)
		setScene(isLab,lift)
		local bank=CF.Angles(0,0,lean)
		local leader=transform*frame(d)
		local eye=leader*bank*V.new(0,8.5,35+velocity*6)
		local aim=leader*V.new(0,4,-13)
		local cf=CF.lookAt(eye,aim)*CF.Angles(0,0,-lean*.41)
		cam.CFrame=cf
		cam.Focus=CF.new(aim)
		cam.FieldOfView=58+velocity*10+5*turn
		local cut=if arrived then 1-ease(arrival/.21) else ease((age-2.65)/.28)
		blur.Size=math.max(9*cut,13*(1-ease(age/.2)),17*ease((arrival-1.9)/.25))
		local split=ease((arrival-1.25)/.6)
		for i,m in planes do
			local flank=if i==1 then 0 elseif i==2 then -1 else 1
			local offset=if flank==0 then 0 else .052
			local cfPlane=transform*frame(d+offset*side)
			local bob=1.05*math.sin(i*1.9+age*4.8)
			m:PivotTo(cfPlane*CF.new(flank*(32+split*95),bob+math.abs(flank)*(3+split*28),0)
				*CF.Angles(.045,flank*split*-.55,-lean+math.sin(i+age*5)*.052+flank*split*.7))
		end
	end
	return update,function()
		restore()
		layer:Destroy()
		blur:Destroy()
		cam.FieldOfView=oldFov
		outside:Destroy()
		if roomSky then roomSky.Parent=lighting end
	end
end
