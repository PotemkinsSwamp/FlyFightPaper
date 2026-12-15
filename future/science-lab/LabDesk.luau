-- Eruption gestures share RoomLife's fidget, priority and arm solver.
local Desk={}
local function smooth(x)
	x=math.clamp(x,0,1)
	return x*x*(3-2*x)
end

function Desk.schedule(k,now,on)
	local arena=workspace.Arena
	local start=arena:GetAttribute("EruptionAt")
	local f=k.fidget
	local reacting=f and f.eruption
	if reacting and (f.eruption~=start or not arena:GetAttribute("LabStart") or not on) then
		f.out=f.out or now
		f.len=math.min(f.len,now-f.t0+.3)
	end
	if not on or not start or not arena:GetAttribute("LabStart") or k.react or k.force
		or reacting or workspace:GetAttribute("ActiveMap")~="Lab" then return end
	local elapsed=workspace:GetServerTimeNow()-start
	local delay=.1+k.seed%1.1
	local beat=if elapsed<4 then 0 else 1+math.floor((elapsed-4)/11)
	local from=if beat==0 then 0 else 4+(beat-1)*11
	local age=elapsed-from-delay
	if elapsed>=64 or age<0 or age>2.2 or (k.volcano==start and k.beat==beat) then return end
	if f then
		if f.kind=="pump" or f.kind=="slump" then return end
		f.out=f.out or now
		f.len=math.min(f.len,now-f.t0+.3)
		return
	end
	local host=arena:FindFirstChild("Volcano")
	local pool=host and host:FindFirstChild("Lava pool")
	if not pool then return end
	local look=k.at(k.parts.UpperTorso):PointToObjectSpace(pool.Position)
	local yaw=math.clamp(math.atan2(-look.X,-look.Z),-1.25,1.25)
	local variant=if beat==0 then "watchCrater" else ({"duck","flinch","handsUp"})[1+(math.floor(k.seed)+beat)%3]
	k.volcano,k.beat=start,beat
	k.fidget={kind=variant,t0=now,len=if beat==0 then math.max(.8,4.02-elapsed) else k.r:NextNumber(1.68,2.55),
		side=if yaw>0 then "Left" else "Right",eruption=start,yaw=yaw}
end

function Desk.pose(f,t,amount)
	if not f or not f.eruption then return 0,0,0,0,0,0 end
	local watch=amount("watchCrater",.42,.36)
	local duck=amount("duck",.19,.73)
	local flinch=amount("flinch",.15,.88)
	local up=amount("handsUp",.27,.71)
	local brace=duck+flinch+up
	local look=watch+.65*flinch+.4*up+.28*duck
	local jolt=1-smooth((t-.2)/.42)
	return math.max(watch,brace),f.yaw*look,
		.08*flinch+.22*(up+flinch)*jolt-.44*duck-.05*watch,
		.17*watch+.26*up+.16*flinch-.49*duck,brace,.13*brace+.045*watch
end

function Desk.hands(k,f,place,head,torso,size,t)
	for _,side in {"Right","Left"} do
		local s=if side=="Left" then -1 else 1
		local target
		if f.kind=="handsUp" then
			target=torso*Vector3.new(s*size*.97,size*(1.28+.06*s*math.sin(8*t)),-size*.44)
		elseif f.kind=="duck" then
			target=head*Vector3.new(s*k.parts.Head.Size.X*.56,k.parts.Head.Size.Y*.32,-size*.19)
		else
			target=torso*Vector3.new(s*size*.48,size*.43,-size*.94)
		end
		place(side,target,torso*Vector3.new(s*size*1.7,-size*.62,-size*.18))
	end
end
return Desk
