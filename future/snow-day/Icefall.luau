-- Standalone Snow Day. Round time and attachment points come from the server.
local root = script.Parent.Parent
local Frost = require(script.Parent.Frost)
local Ice = {}
local down = Vector3.yAxis
local gravity = 248
Ice.warning = 1.45
Ice.rest = 12
Ice.growth = 7
local rng = Random.new()

function Ice.center(route, age)
	return route.top - down * (route.height*.5 + gravity*.5*math.max(age,0)^2)
end

-- Clip the motion of the plane relative to the moving cluster. A sample at
-- just one end of a long frame can miss a crossing in either direction.
function Ice.crossing(from, to, half)
	local start, finish = 0, 1
	for _,axis in {"X","Y","Z"} do
		local x, delta, r = from[axis], to[axis]-from[axis], half[axis]
		if math.abs(delta)<1e-6 then
			if math.abs(x)>r then return nil end
		else
			local a,b = (-r-x)/delta, (r-x)/delta
			start,finish = math.max(start,math.min(a,b)), math.min(finish,math.max(a,b))
			if finish<start then return nil end
		end
	end
	return start
end

local function sample(mid,axis,span,depth,offset,s,sign,filter)
	local cross=axis:Cross(down)
	for _,f in {1,.8,.58,.37,.18,0} do
		local a=mid+sign*(axis*math.max(0,depth*.5-4)*f+cross*offset)
		local roof=workspace:Raycast(a,down*(s.box[2]*.5+40),filter)
		local base=workspace:Raycast(a,-down*650,filter)
		if not roof or not base or roof.Normal.Y>-.48 or roof.Position.Y-a.Y<14 then continue end
		local top=roof.Position
		local gap=top.Y-base.Position.Y
		if gap<32 or top.Y>=628 then continue end
		-- Desk launches end at |Z|=520. Keep the entire outgoing lane clear.
		if math.abs(top.Z)>505 and top.Y>80 then continue end
		local h=math.clamp(math.min(.24*gap, .59*(top.Y-a.Y)),8,26)
		local width=math.min(span*.29,h*.89,21)
		local yaw=axis.X==1 and math.pi/2 or 0
		return {top=top,height=h,width=width,yaw=yaw,duration=math.sqrt(2*(gap-h)/gravity)}
	end
end

local function place(room)
	local filter=RaycastParams.new()
	filter.FilterType=Enum.RaycastFilterType.Include
	filter.FilterDescendantsInstances={room}
	filter.RespectCanCollide=true
	local folder=Instance.new("Folder")
	folder.Name="IceRoutes"
	local routes={}
	local function register(r,i,suffix)
		r.lane=i
		r.node=Instance.new("Folder")
		r.node.Name=tostring(i)..suffix
		for _,key in {"top","height","width","yaw","duration"} do r.node:SetAttribute(key,r[key]) end
		r.node.Parent=folder
		table.insert(routes,r)
	end
	local spots=require(root.Generated.Gameplay).world.speed_pickups.spots
	for i,s in spots do
		local mid=Vector3.new(table.unpack(s.at))
		local axis=(i<=5 or i==8 or i==10 or i==15) and Vector3.xAxis or Vector3.zAxis
		local dims=Vector3.new(table.unpack(s.box))
		local span=math.abs(dims:Dot(axis:Cross(down)))
		local depth=math.abs(dims:Dot(axis))
		local offset=math.min(span*.21,24)
		if i==14 then offset=3.5 end
		if i==16 then depth,offset=12,4 end
		for _,sign in {-1,1} do
			local r=sample(mid,axis,span,depth,offset,s,sign,filter)
			if not r then continue end
			register(r,i,sign==1 and "B" or "A")
		end
	end
	-- These openings do not have a pickup. Measure straight down from the
	-- bell roof's actual underside and the central row of ceiling fixtures.
	local function outside(i,top,yaw)
		local floor=workspace:Raycast(top-2*down,-down*650,filter)
		if not floor or math.abs(top.Z)>505 then return end
		local gap=top.Y-floor.Position.Y
		if gap<50 then return end
		register({top=top,yaw=yaw,height=25,width=19,duration=math.sqrt(2*(gap-25)/gravity)},i,"C")
	end
	for i,axis in {Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis} do
		local lip=workspace:Raycast(axis*78+down*395,down*50,filter)
		if lip and lip.Instance.Name:find("bell%-tower") then
			outside(20+i,lip.Position,axis.X==0 and 0 or math.pi/2)
		end
	end
	for _,light in room.CityToys:GetChildren() do
		if light.Name=="ceiling-light" and math.abs(light.Position.Z)<505 then
			local x=light.Position.X
			outside(26+math.sign(x),light.CFrame*Vector3.new(x<0 and 40 or -40,-light.Size.Y/2,10),0)
		end
	end
	folder.Parent=root
	return routes
end

local function thaw(r, now, epoch)
	return Frost.contact(r.top,r.top,now-epoch,0)>0
end

local function arm(state,r,now,delay)
	if r.release or now<(r.ready or 0) or now<(state.blocked[r.lane] or 0) then return false end
	if thaw(r,now,state.epoch) then return false end
	state.blocked[r.lane]=now+Ice.rest
	r.release=now+delay
	r.node:SetAttribute("delay",delay)
	r.node:SetAttribute("release",r.release)
	return true
end

-- Existing server-confirmed scenery impacts can loosen a frozen lip.
-- No client request, aim information or pilot selection is needed.
function Ice.disturb(flight,point)
	local state=flight.snowRoutes
	if not state or not state.epoch or flight.safe or not point then return end
	local now=workspace:GetServerTimeNow()
	local nearest, distance=nil,math.huge
	for _,r in state.routes do
		local d=(r.top-point).Magnitude
		if d<distance and d<math.min(12,r.width*.5+3) then nearest,distance=r,d end
	end
	if nearest then return arm(state,nearest,now,.48) end
end

local function shatter(r,now,position)
	r.node:SetAttribute("impact",position)
	r.node:SetAttribute("broken",now)
	r.node:SetAttribute("release",nil)
	r.ready=now+Ice.rest+Ice.growth
	r.release=nil
end

function Ice.fall(flight,r,now,dt,epoch)
	local age=now-r.release
	if age<0 then
		if thaw(r,now,epoch) then shatter(r,now,Ice.center(r,0)) end
		return
	end
	local b=math.min(r.duration,age)
	local a=math.clamp(age-dt,0,b)
	local first,last=Ice.center(r,a),Ice.center(r,b)
	if Frost.contact(first,last,now-epoch,dt)>0 then shatter(r,now,last) return end
	local victim,earliest=nil,math.huge
	local cf=CFrame.Angles(0,r.yaw,0)
	local half=Vector3.new(r.width*.46+3,r.height*.46+2, r.width*.20+3)
	for _,p in pairs(flight.pilots) do
		if p.held or p.pin or p.drill or p.lessonPlayer or p.model:GetAttribute("State")~="FLYING"
			or flight:protected(p,now) then continue end
		local pos=p.body.Position
		local past=p.lastPosition or pos
		if (pos-past).Magnitude>math.max(50,dt*420) then continue end
		local u=past:Lerp(pos,math.clamp(1+(a-age)/dt,0,1))
		local v=past:Lerp(pos,math.clamp(1+(b-age)/dt,0,1))
		local k=Ice.crossing(cf:VectorToObjectSpace(u-first),cf:VectorToObjectSpace(v-last),half)
		if k and k<earliest then earliest,victim=k,p end
	end
	if victim then
		shatter(r,now,first:Lerp(last,earliest))
		flight:damage(victim,victim.stats.health*.25,"collision",false,{kind="crash",part="Falling ice"})
	elseif age>=r.duration then
		shatter(r,now,last)
	end
end

function Ice.step(flight,dt,now,epoch)
	local state=flight.snowRoutes
	if not state then
		if not epoch then return end
		state={routes=place(flight.room)}
		flight.snowRoutes=state
	end
	if state.epoch~=epoch then
		state.epoch,state.blocked,state.nextAt=epoch,{},now+7
		for _,r in state.routes do
			r.release,r.ready=nil,nil
			r.node:SetAttribute("release",nil)
			r.node:SetAttribute("broken",nil)
		end
	end
	if not epoch or flight.safe then return end
	if now>=state.nextAt and #state.routes>0 then
		local i=rng:NextInteger(1,#state.routes)
		for j=0,#state.routes-1 do
			if arm(state,state.routes[(i+j-1)%#state.routes+1],now,Ice.warning) then break end
		end
		state.nextAt=now+rng:NextNumber(6,10)
	end
	for _,r in state.routes do
		if r.release then Ice.fall(flight,r,now,dt,epoch) end
	end
end

return Ice
