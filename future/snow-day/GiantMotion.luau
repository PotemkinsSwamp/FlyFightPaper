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
	local collar=pivot(scarf)
	local arms={}
	for side,part in rig.arms do
		arms[side]={ruler=pivot(part.stick),mitten=pivot(part.glove),snow=spray(part.glove)}
	end
	local brows={}
	for _,piece in model["02 Expression"]:GetChildren() do
		if piece.Name=="Paper brow" then
			local sign=if rig.base:PointToObjectSpace(piece.Position).X<19 then -1 else 1
			table.insert(brows,{piece,piece.CFrame,sign})
		end
	end
	local ball=Instance.new("Part")
	ball.Name="Packed snowball"
	ball.Anchored=true
	ball.Shape=Enum.PartType.Ball
	ball.Material=Enum.Material.Snow
	ball.Color=Color3.fromRGB(243,249,255)
	ball.CanCollide,ball.CanTouch,ball.CanQuery=false,false,false
	ball.Transparency=1
	ball.Parent=model
	local sprayPart=Instance.new("Part")
	sprayPart.Name="Powder impact"
	sprayPart.Transparency=1
	sprayPart.CanCollide,sprayPart.CanTouch,sprayPart.CanQuery=false,false,false
	sprayPart.Anchored=true
	sprayPart.Parent=model
	local puff=arms[1].snow:Clone()
	puff.Size=NumberSequence.new(2.7,.32)
	puff.Parent=sprayPart
	local function burst(pos)
		sprayPart.Position=pos
		puff:Emit(52)
	end
	local plan,flight,last=nil,nil,0
	local function read()
		local data=model:GetAttribute("SwatPlan")
		plan=if data then Http:JSONDecode(data) else nil
	end
	local function readBall()
		local data=model:GetAttribute("PondBall")
		if data then
			flight=Http:JSONDecode(data)
			flight.origin=Vector3.new(table.unpack(flight.origin))
			flight.velocity=Vector3.new(table.unpack(flight.velocity))
		elseif flight then
			burst(Pose.path(flight,workspace:GetServerTimeNow()))
			flight=nil
		end
	end
	model:GetAttributeChangedSignal("PondHit"):Connect(function()
		local pos=model:GetAttribute("PondHit")
		if pos then burst(pos) end
	end)
	model:GetAttributeChangedSignal("SwatPlan"):Connect(read)
	model:GetAttributeChangedSignal("PondBall"):Connect(readBall)
	read()
	readBall()
	local motion
	motion=Run.RenderStepped:Connect(function()
		if not model.Parent then motion:Disconnect() return end
		if not model:IsDescendantOf(workspace) then return end
		local now=workspace:GetServerTimeNow()
		local epoch=root:GetAttribute("SnowRound")
		local active=if plan and plan.epoch==epoch and now<plan.at+plan.duration then plan else nil
		local camera=workspace.CurrentCamera
		if not camera then return end
		local distance=(camera.CFrame.Position-rig.head).Magnitude
		if now-last<(if active or flight then 0 elseif distance>720 then .10 else .032) then return end
		local dt=now-last
		last=now
		local turn=Pose.turn(rig,active,now)
		local head=Pose.head(rig,active,now)
		shift(turn)
		collar(turn)
		for _,move in face do move(head) end
		local mood=model:GetAttribute("PondMood")
		if epoch and mood then
			local age=now-epoch-mood.X
			local f=math.clamp((1.48-age)*5,0,1)*math.clamp(age*12,0,1)
			if f>0 then
				for _,b in brows do
					b[1].CFrame=head*b[2]*CFrame.new(0,-1.45*f,0)*CFrame.Angles(0,0,b[3]*.29*f)
				end
			end
		end
		wave(Pose.scarf(rig,turn,now,Blizzard.current()))
		for side,arm in arms do
			local delta=Pose.arm(rig,side,active,now)
			arm.ruler(delta)
			arm.mitten(delta)
		end
		local pos,radius
		if flight and flight.epoch==epoch and now<=flight.at+flight.life then
			pos,radius=Pose.path(flight,now),Pose.ballRadius
		elseif active and active.kind=="throw" and now<active.at+Pose.release then
			pos,radius=Pose.held(rig,active,now)
			local age=now-active.at
			if age>.21 and age<.46 then
				arms[active.side].snow:Emit(math.ceil(math.min(dt,.1)*44))
			end
		end
		if pos and radius>.05 then
			ball.Size=Vector3.one*radius*2
			ball.CFrame=CFrame.new(pos)
			ball.Transparency=0
		else ball.Transparency=1 end
	end)
end
