-- One copy of the stationary parts, queried in each moving group's local
-- frame. The public room never gets a second set of invisible obstacles.
local Pose=require(script.Parent.GiantPose)
local Blizzard=require(script.Parent.Blizzard)
local Contact={}
local V=Vector3

function Contact.new(rig)
	local world=Instance.new("WorldModel")
	world.Name="PondContact"
	world.Parent=game.ServerStorage
	local self={world=world,groups={},rig=rig,planes={}}
	local folders={}
	for _,name in {"foot","coat","head","tails","left","right"} do
		local group=Instance.new("Folder")
		group.Name=name
		group.Parent=world
		folders[name]=group
		local params=OverlapParams.new()
		params.FilterType=Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances={group}
		local ray=RaycastParams.new()
		ray.FilterType=Enum.RaycastFilterType.Include
		ray.FilterDescendantsInstances={group}
		self.groups[name]={params=params,ray=ray}
	end
	local bounds={}
	for _,part in rig.model:GetDescendants() do
		if not part:IsA("BasePart") then continue end
		local n=tonumber(part.Parent.Name:sub(1,2))
		local key
		if n==1 then key=if part.Name=="Head" then "head" elseif part.Name=="Middle" then "coat" else "foot"
		elseif n==5 then key=if part.Name=="Knit fold" then "coat" else "tails"
		elseif n==6 or n==8 then key="left"
		elseif n==7 or n==9 then key="right"
		else key="head" end
		local copy=part:Clone()
		copy:ClearAllChildren()
		copy.CanQuery=true
		copy.Parent=folders[key]
		if part:FindFirstChild("Packed oval") then copy:SetAttribute("Oval",true) end
		local pos=part.Position
		local extent=part.Size.Magnitude*.5*V.one
		local b=bounds[key] or {pos,pos}
		b[1],b[2]=b[1]:Min(pos-extent),b[2]:Max(pos+extent)
		bounds[key]=b
	end
	for name,g in self.groups do
		local b=bounds[name]
		g.origin=(b[1]+b[2])*.5
		g.radius=(b[2]-b[1]).Magnitude*.5
	end
	local ball=Instance.new("Part")
	ball.Shape=Enum.PartType.Ball
	ball.Size=V.one*Pose.ballRadius*2
	ball.Anchored=true
	ball.Parent=world
	self.ball=ball
	local test=OverlapParams.new()
	test.FilterType=Enum.RaycastFilterType.Include
	test.FilterDescendantsInstances={ball}
	self.sphere=test
	return self
end

-- The artwork uses a sphere mesh on a block for oval snowballs. Reject
-- the block corners by minimizing distance in the oval's coordinate frame.
local function ovalHit(part,ghost)
	local cf=part.CFrame:ToObjectSpace(ghost.CFrame)
	local radii=part.Size*.5
	local q=cf.Position/radii
	local half=ghost.Size*.5
	local x,y,z=cf.XVector/radii,cf.YVector/radii,cf.ZVector/radii
	local a,b,c=0,0,0
	for _=1,6 do
		local u=math.clamp(a-q:Dot(x)/x:Dot(x),-half.X,half.X)
		q+=x*(u-a)
		a=u
		u=math.clamp(b-q:Dot(y)/y:Dot(y),-half.Y,half.Y)
		q+=y*(u-b)
		b=u
		u=math.clamp(c-q:Dot(z)/z:Dot(z),-half.Z,half.Z)
		q+=z*(u-c)
		c=u
		if q:Dot(q)<=1 then return true end
	end
	return false
end

local function frames(self,plan,t,epoch)
	local rig=self.rig
	local turn=Pose.turn(rig,plan,t)
	return {foot=CFrame.identity,coat=turn,head=Pose.head(rig,plan,t),
		tails=Pose.scarf(rig,turn,t,Blizzard.sample(t-epoch)),
		left=Pose.arm(rig,-1,plan,t),right=Pose.arm(rig,1,plan,t)}
end

local function hull(self,folder)
	if self.planes[folder] then return self.planes[folder] end
	local parts={reach=0,pairs={}}
	for _,v in folder:GetChildren() do
		if v:IsA("BasePart") then
			local ghost=v:Clone()
			ghost:ClearAllChildren()
			ghost.Anchored=true
			ghost.Parent=self.world
			local root=folder.Parent:FindFirstChild("Root")
			parts.reach=math.max(parts.reach,if root then (root.Position-v.Position).Magnitude+v.Size.Magnitude*.5 else 32)
			table.insert(parts.pairs,{v,ghost})
		end
	end
	self.planes[folder]=parts
	return parts
end

function Contact.clean(self)
	for folder,list in self.planes do
		if not folder.Parent or not folder:IsDescendantOf(workspace) then
			for _,pair in list.pairs do pair[2]:Destroy() end
			self.planes[folder]=nil
		end
	end
end

function Contact.touch(self,p,plan,dt,now,epoch,ball)
	local curr=p.body.CFrame
	local prev=p.lastCFrame or curr
	local d=(prev.Position-curr.Position).Magnitude
	if d>math.max(45,dt*440) then prev,d=curr,0 end
	local near=(curr.Position-self.rig.base.Position).Magnitude<202+d
	if not near and not ball then return end
	local folder=p.model:FindFirstChild("Colliders")
	if not folder then return end
	local pieces=hull(self,folder)
	local size=Vector3.one*(2*pieces.reach+.02)
	local steps=math.clamp(math.ceil(math.max(d/3,dt*(if plan then 186 elseif ball then 120 else 20))),1,64)
	for i=0,steps do
		local t=now-dt*(1-i/steps)
		local pose=prev:Lerp(curr,i/steps)
		local delta=pose*curr:Inverse()
		local function test(relative,params)
			for _,pair in pieces.pairs do
				local ghost=pair[2]
				ghost.CFrame=relative*pair[1].CFrame
				for _,hit in self.world:GetPartsInPart(ghost,params) do
					if not hit:GetAttribute("Oval") or ovalHit(hit,ghost) then return hit.Name end
				end
			end
		end
		local center,radius
		if ball and t>=ball.at and t<=ball.at+ball.life then
			center,radius=Pose.path(ball,t),Pose.ballRadius
		elseif plan and plan.kind=="throw" and t>=plan.at+.20 and t<plan.at+Pose.release then
			center,radius=Pose.held(self.rig,plan,t)
		end
		if center and radius>.05 then
			if (pose.Position-center).Magnitude<radius+pieces.reach then
				self.ball.Size=V.one*2*radius
				self.ball.Position=center
				if test(delta,self.sphere) then return if ball and t>=ball.at then "snowball" else "packed",t end
			end
		end
		if not near then continue end
		local offsets=frames(self,plan,t,epoch)
		for name,g in self.groups do
			local shift=offsets[name]
			if (shift*g.origin-pose.Position).Magnitude>g.radius+pieces.reach then continue end
			local inverse=shift:Inverse()
			if #self.world:GetPartBoundsInBox(inverse*pose,size,g.params)==0 then continue end
			local hit=test(inverse*delta,g.params)
			if hit then return name,t,hit end
		end
	end
end

-- Cosmetic response only. Stop at the first real obstruction on the
-- reported path, including other planes and the classroom itself.
function Contact.brushed(self,plan,t,epoch,pos,delta,radius)
	if (pos-self.rig.base.Position).Magnitude>195+delta.Magnitude or delta.Magnitude<.001 then return false end
	local offsets=frames(self,plan,t,epoch)
	for name,g in self.groups do
		local shift=offsets[name]
		local start=shift:PointToObjectSpace(pos)
		local dir=shift:VectorToObjectSpace(delta)
		local result=self.world:Spherecast(start,math.max(.1,radius),dir,g.ray)
		if result then
			local part=result.Instance
			if not part:GetAttribute("Oval") then return true end
			local axis=part.Size*.5+V.one*radius
			local a=part.CFrame:PointToObjectSpace(start)/axis
			local b=part.CFrame:VectorToObjectSpace(dir)/axis
			if (a+b*math.clamp(-a:Dot(b)/b:Dot(b),0,1)).Magnitude<=1 then return true end
		end
	end
	return false
end
return Contact
