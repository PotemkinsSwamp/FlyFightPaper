-- Animate shared, pre-baked winter assets against the server's release times.
local Run=game:GetService("RunService")
local root=script.Parent.Parent
local Ice=require(script.Parent.Icefall)
local Frost=require(script.Parent.Frost)
local white=Color3.new(1,1,1)
local cold=Color3.fromRGB(99,218,255)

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
		local part=template:Clone()
		part.Name=node.Name
		part.Transparency=1
		part.Parent=visuals
		local top=node:GetAttribute("top")
		local heatSite
		for i,p in Frost.sites do
			if ((top-p)/Frost.radii).Magnitude<1 then heatSite=i break end
		end
		live[node]={part=part,top=top,height=node:GetAttribute("height"),heat=heatSite,
			width=node:GetAttribute("width"),yaw=node:GetAttribute("yaw"),duration=node:GetAttribute("duration")}
	end
	local routes,connection
	connection=Run.RenderStepped:Connect(function()
		if not folder.Parent then connection:Disconnect() return end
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
			local part=r.part
			local release=node:GetAttribute("release")
			local broken=node:GetAttribute("broken")
			if broken and broken~=r.seen then
				r.seen=broken
				if epoch and t-broken<.5 then scatter(node:GetAttribute("impact") or r.top,r.yaw,10,24) end
			end
			local age=if broken and not release then t-broken else math.huge
			local growing=math.clamp((age-Ice.rest)/Ice.growth,0,1)
			if not epoch or growing<=0 or (r.heat and Frost.phase(r.heat,t-epoch)) then
				part.Transparency=1
				r.static=false
				continue
			end
			local moving=release~=nil
			if r.static and not moving and growing==1 then continue end
			part.Transparency=0
			part.Size=Vector3.new(r.width*(.5+.5*growing),r.height*growing+.35,r.width*.42)
			local delta=moving and t-release or 0
			local center=r.top-Vector3.yAxis*(part.Size.Y*.5-1.1)
			local tilt=0
			if moving and delta<0 then
				local pulse=.5+.5*math.sin(delta*27)
				part.Color=cold:Lerp(white,pulse)
				part.Material=if pulse>.65 then Enum.Material.Neon else Enum.Material.Ice
				tilt=math.sin(delta*34)*.15
				if not r.flakeAt or t>r.flakeAt then
					scatter(r.top-Vector3.yAxis*2,r.yaw,2,10)
					r.flakeAt=t+.23
				end
			else
				part.Color=white
				part.Material=Enum.Material.Ice
				if moving then center=Ice.center(r,math.min(delta,r.duration)) end
			end
			part.CFrame=CFrame.new(center)*CFrame.Angles(0,r.yaw,tilt)
			r.static=not moving and growing==1
		end
	end)
end
