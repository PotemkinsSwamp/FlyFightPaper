-- Local posing only. The round's server time drives the same motion on every screen.
local Run=game:GetService("RunService")
local Http=game:GetService("HttpService")
local root=script.Parent.Parent
local Pose=require(script.Parent.GiantPose)
local Blizzard=require(script.Parent.Blizzard)

local function pivot(object)
	local rest=object:GetPivot()
	return function(delta) object:PivotTo(delta*rest) end
end

local function spray(hand)
	local p=Instance.new("ParticleEmitter")
	p.Name="MittenSnow"
	p.Enabled=false
	p.Texture="rbxasset://textures/particles/SquareParticle.png"
	p.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(143,206,255))
	p.Transparency=NumberSequence.new(.06,1)
	p.Size=NumberSequence.new(1.3,.22)
	p.Lifetime=NumberRange.new(.22,.45)
	p.Speed=NumberRange.new(19,54)
	p.Acceleration=-Vector3.yAxis*58
	p.SpreadAngle=Vector2.new(160,160)
	p.Rotation=NumberRange.new(0,360)
	p.LockedToPart=false
	p.Parent=hand:WaitForChild("Palm")
	return p
end

return function()
	local model=workspace:WaitForChild("Arena"):WaitForChild("PondGiant")
	local rig=Pose.rig(model)
	local shift=pivot(model["01 Packed snow"].Middle)
	local face={
		pivot(model["01 Packed snow"].Head),pivot(model:WaitForChild("02 Expression")),
		pivot(model:WaitForChild("03 Gym cone")),pivot(model:WaitForChild("04 Bucket")),
	}
	local scarf=model:WaitForChild("05 Scarf")
	local tails=Instance.new("Model")
	tails.Name="Scarf ends"
	for _,v in scarf:GetChildren() do
		if v.Name=="Scarf tail" or v.Name=="Soft hem" then v.Parent=tails end
	end
	tails.Parent=model
	local wave=pivot(tails)
	local knot=rig.base*CFrame.new(0,54,28)
	local collar=pivot(scarf)
	local arms={}
	for side,part in rig.arms do
		arms[side]={ruler=pivot(part.stick),mitten=pivot(part.glove),snow=spray(part.glove)}
	end
	local flash=Instance.new("Highlight")
	flash.Name="MittenWarning"
	flash.DepthMode=Enum.HighlightDepthMode.Occluded
	flash.OutlineColor=Color3.fromRGB(255,239,164)
	flash.Enabled=false
	flash.Parent=model
	local plan,last,burst,contact=nil,0,nil,nil
	local function read()
		local data=model:GetAttribute("SwatPlan")
		plan=if data then Http:JSONDecode(data) else nil
	end
	local changed=model:GetAttributeChangedSignal("SwatPlan"):Connect(read)
	read()
	local motion
	motion=Run.RenderStepped:Connect(function()
		if not model.Parent then changed:Disconnect() motion:Disconnect() return end
		local now=workspace:GetServerTimeNow()
		local epoch=root:GetAttribute("SnowRound")
		local moving=plan and plan.epoch==epoch and now<plan.at+Pose.finish
		local active=if moving then plan else nil
		local camera=workspace.CurrentCamera
		if not camera then return end
		local distance=(camera.CFrame.Position-rig.head).Magnitude
		if now-last<(if distance>720 then .12 elseif active then 0 else .032) then return end
		last=now
		local turn=Pose.turn(rig,active,now)
		local head=Pose.head(rig,active,now)
		shift(turn)
		collar(turn)
		for _,move in face do move(head) end
		local wind=Blizzard.current()
		local twitch=math.sin(now*3.6)*.062+wind*math.sin(now*8.4)*.10
		wave(turn*knot*CFrame.Angles(.03*math.cos(now*2.5),twitch*.64,twitch)*knot:Inverse())
		for side,arm in arms do
			local delta=Pose.arm(rig,side,active,now)
			arm.ruler(delta)
			arm.mitten(delta)
		end
		flash.Enabled=active~=nil and now<active.at+Pose.windup
		if not active then return end
		local age=now-active.at
		local arm=arms[active.side]
		if flash.Enabled then
			flash.Adornee=rig.arms[active.side].glove
			flash.FillColor=Color3.fromRGB(255,161,38)
			flash.FillTransparency=.57+.18*math.cos(age*12)
			flash.OutlineTransparency=.08
		end
		if age>=Pose.windup and age<Pose.windup+.15 and burst~=active.at then
			burst=active.at
			arm.snow:Emit(18)
		end
		if active.hit and contact~=active.hit and now-active.hit<.34 then
			contact=active.hit
			arm.snow:Emit(44)
		end
	end)
end
