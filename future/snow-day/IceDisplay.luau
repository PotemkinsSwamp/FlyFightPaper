-- Animate shared, pre-baked winter assets against the server's release times.
local Run=game:GetService("RunService")
local root=script.Parent.Parent
local Ice=require(script.Parent.Icefall)
local Frost=require(script.Parent.Frost)
local white=Color3.new(1,1,1)
local warn=Color3.fromRGB(255,164,31)
local urgent=Color3.fromRGB(255,54,16)

return function(template,folder)
	local visuals=Instance.new("Folder")
	visuals.Name="HangingIce"
	visuals.Parent=folder
	local live,flakes={},{}
	local function scatter(pos,yaw,amount,force)
		local t=workspace:GetServerTimeNow()
		for i=1,amount do
			local chip=template:Clone()
			local a=yaw+i*2.4
			local v=Vector3.new(math.cos(a),.15+(i%4)*.24,math.sin(a))*force
			chip.Size=Vector3.new(2.5,2+i%4,1.6)
			chip.CFrame=CFrame.new(pos)*CFrame.Angles(a,0,a)
			chip.Transparency=0
			chip.Parent=visuals
			flakes[chip]={at=t,cf=chip.CFrame,v=v}
		end
	end
	local function add(node)
		if live[node] then return end
		local group=Instance.new("Model")
		group.Name=node.Name
		group.Parent=visuals
		local pieces={}
		for i=1,5 do
			local base=node:GetAttribute("Root"..i)
			if not base then break end
			local size=node:GetAttribute("Shape"..i)
			local part=template:Clone()
			part.Name="Ice"..i
			part.Transparency=1
			part.Parent=group
			table.insert(pieces,{base=base,part=part,diameter=size.X,length=size.Y})
		end
		local top=node:GetAttribute("top")
		local heatSite
		for i,p in Frost.sites do
			if ((top-p)/Frost.radii).Magnitude<1 then heatSite=i break end
		end
		live[node]={group=group,pieces=pieces,top=top,height=node:GetAttribute("height"),heat=heatSite,
			width=node:GetAttribute("width"),yaw=node:GetAttribute("yaw"),duration=node:GetAttribute("duration")}
	end
	local function unmark(r)
		if r.highlight then r.highlight:Destroy() r.highlight=nil end
	end
	local routes,connection
	connection=Run.RenderStepped:Connect(function()
		if not folder.Parent then connection:Disconnect() return end
		if folder.Parent~=workspace then return end
		if not routes then
			routes=root:FindFirstChild("IceRoutes")
			if not routes then return end
			routes.ChildAdded:Connect(add)
			for _,node in routes:GetChildren() do add(node) end
		end
		local t=workspace:GetServerTimeNow()
		local epoch=root:GetAttribute("SnowRound")
		for chip,data in flakes do
			local a=t-data.at
			if a>.42 then
				chip:Destroy()
				flakes[chip]=nil
			else
				chip.Transparency=(a/.42)^2
				chip.CFrame=data.cf*CFrame.Angles(8*a,0,5*a)+data.v*a-Vector3.yAxis*102*a*a
			end
		end
		for node,r in live do
			local release=node:GetAttribute("release")
			local broken=node:GetAttribute("broken")
			if broken and broken~=r.seen then
				r.seen=broken
				if epoch and t-broken<.5 then scatter(node:GetAttribute("impact") or r.top,r.yaw,10,24) end
			end
			if r.static and not release and epoch==r.epoch and broken==r.seenBroken and not r.heat then continue end
			r.epoch,r.seenBroken=epoch,broken
			local scale=if release then (node:GetAttribute("size") or 1) else Ice.growthAt(broken,t)
			if not epoch or scale<=0 or (r.heat and Frost.phase(r.heat,t-epoch)) then
				unmark(r)
				for _,piece in r.pieces do piece.part.Transparency=1 end
				r.static=false
				continue
			end
			local delta=release and t-release or 0
			local tilt,drop=0,Vector3.zero
			if release and delta<0 then
				if not r.highlight then
					local h=Instance.new("Highlight")
					h.DepthMode=Enum.HighlightDepthMode.Occluded
					h.Adornee=r.group
					h.OutlineColor=Color3.fromRGB(255,239,160)
					h.OutlineTransparency=.06
					h.Parent=r.group
					r.highlight=h
				end
				local phase=math.clamp(1+delta/(node:GetAttribute("delay") or Ice.warning),0,1)
				local pulse=.5+.5*math.sin(phase*math.pi*5)
				r.highlight.FillColor=warn:Lerp(urgent,phase)
				r.highlight.FillTransparency=.1+.32*pulse
				tilt=math.sin(delta*26)*(.065+.16*phase)
				if not r.flakeAt or t>r.flakeAt then
					scatter(r.top-Vector3.yAxis*2,r.yaw,3,13)
					r.flakeAt=t+.17
				end
			else
				unmark(r)
				if release then drop=Ice.center(r,math.min(delta,r.duration))-Ice.center(r,0) end
			end
			for j,piece in r.pieces do
				local part=piece.part
				local _,length,width=Ice.shape(piece,scale)
				local inset=math.min(2.4,width*.44)
				local h=math.max(.05,length+inset)
				part.Size=Vector3.new(width,h,width)
				part.CFrame=CFrame.new(piece.base+drop+Vector3.yAxis*inset)
					*CFrame.Angles(0,r.yaw+j*1.7,tilt)*CFrame.new(0,-h*.5,0)
				part.Transparency=0
				part.Material=Enum.Material.Ice
				part.Color=white
			end
			r.static=not release and scale==1
		end
	end)
end
