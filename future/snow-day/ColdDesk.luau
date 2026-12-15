-- Cold gestures share RoomLife's fidget slot and the seated rig's arm solver.
local root=script.Parent.Parent
local Blizzard=require(script.Parent.Blizzard)
local Cold={}
local tau=math.pi*2

function Cold.schedule(k,now,on)
	local epoch=root:GetAttribute("SnowRound")
	if not on or not epoch or k.react or k.force or root:GetAttribute("WinnersMoment")
		or root:GetAttribute("TutorialOpen") then return end
	if k.coldRound~=epoch then
		k.coldRound=epoch
		k.coldAt=now+.6+(k.seed%3.5)
		k.lastCold=nil
		k.gust=false
	end
	local storm=Blizzard.current()>.18
	if storm and not k.gust then k.coldAt=math.min(k.coldAt,now+k.seed%2.8) end
	k.gust=storm
	if k.fidget or now<k.coldAt then return end
	local r=k.r
	local kind=if k.lastCold=="shiver" then "warmHands" elseif k.lastCold=="warmHands" then "shiver"
		elseif r:NextNumber()<.65 then "shiver" else "warmHands"
	k.fidget={kind=kind,t0=now,len=r:NextNumber(3.2,4.7),side=if r:NextNumber()<.5 then "Left" else "Right"}
	k.lastCold=kind
	k.coldAt=now+k.fidget.len+(if storm then r:NextNumber(2.6,5) else r:NextNumber(6,12))
end

function Cold.pose(k,t,amount)
	local hug,rub=amount("shiver",.6,.8),amount("warmHands",.65,.65)
	local weight=hug+rub
	if weight==0 then return 0,0,0 end
	local phase=t*(.87+k.pace*.13)
	local tremor=math.sin(phase*tau*5.3)*(.54+.46*math.cos(phase*tau*1.24))
	local strength=if k.gust then 1.24 else .9
	return weight,hug*tremor*strength,rub
end

function Cold.hands(k,t,torso,place,rub,shake)
	local size=k.parts.UpperTorso.Size
	local hand=k.parts.RightHand.Size
	local tremor=math.sin(t*tau*2.8*k.pace)
	for _,side in {"Left","Right"} do
		local sign=if side=="Left" then -1 else 1
		local x,y,z
		if rub>0 then
			-- Short-armed bundles can have a torso deeper than their full
			-- reach. Bring the grip in before solving so the palms meet.
			local u,l=k.parts[side.."UpperArm"],k.parts[side.."LowerArm"]
			local shoulder=k.joints[u].c0.Position
			local elbow=torso:PointToObjectSpace((k.at(u)*k.joints[l].c0).Position)
			local wrist=torso:PointToObjectSpace(k.at(k.parts[side.."Hand"]).Position)
			local reach=((shoulder-elbow).Magnitude+(wrist-elbow).Magnitude)*.965
			x=hand.X*.34*sign
			y=size.Y*(-.055+sign*.085*tremor)
			local depth=math.sqrt(math.max(0,reach^2-(x-shoulder.X)^2-(y-shoulder.Y)^2))
			z=math.min(size.Z*.5+hand.Z*.6+size.Y*.30,depth-shoulder.Z)
		else
			x=-size.X*.31*sign
			y=size.Y*(-.06+sign*.155+.032*shake)
			z=size.Z*.5+hand.Z*.56+size.Y*(if sign>0 then .24 else .15)
		end
		-- Keep each elbow below its own shoulder, even with crossed wrists.
		place(side,torso*Vector3.new(x,y,-z),torso*Vector3.new(sign*size.X*.68,-size.Y*1.6,-size.Z*.6))
	end
end
return Cold
