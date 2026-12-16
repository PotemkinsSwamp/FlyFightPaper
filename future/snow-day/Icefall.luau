-- Standalone Snow Day. Round time and attachment points come from the server.
local root = script.Parent.Parent
local Frost = require(script.Parent.Frost)
local Ice = {}
local down = Vector3.yAxis
local gravity = 248
Ice.warning = 2.1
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

-- Trace every root separately. The center of a ring is several studs
-- above its shoulders, even across a single small group.
local function fit(r,filter)
	local along=CFrame.Angles(0,r.yaw,0).RightVector
	local span=r.width
	local count=span<9 and 3 or 5
	local spacing=span/count
	local profiles={.58,.76,1,.51,.82}
	local points={}
	local duration=math.huge
	for k=1,count do
		local j=k-(count+1)/2
		local base=r.top+along*(j*spacing)
		if r.outward then
			-- The original survey found the first occupied roof pixel. Verify
			-- the exposed edge in Play before hanging a point over the side.
			local lip=workspace:Raycast(base-r.outward*2+down*6,-down*11,filter)
			if not lip then continue end
			local wall=workspace:Raycast(base+down*(lip.Position.Y-base.Y-1)+r.outward*5,-r.outward*9,filter)
			if not wall then continue end
			base=wall.Position+r.outward*spacing*.35+down*.85
		elseif not r.fixture then
			local lip=workspace:Raycast(base-down*11,down*22,filter)
			if not lip or lip.Normal.Y>-.25 or math.abs(lip.Position.Y-r.top.Y)>9 then continue end
			base=lip.Position
		end
		local h=r.height*profiles[j+3]
		-- A moulding below a roof can hide the tip even if the lip is clear.
		if r.outward and workspace:Raycast(base-down*(h+2),down*4,filter) then continue end
		local under=workspace:Raycast(base-down*2.6,-down*650,filter)
		if not under or base.Y-under.Position.Y-h<7 then continue end
		duration=math.min(duration,math.sqrt(2*(base.Y-under.Position.Y-h)/gravity))
		table.insert(points,{base=base,length=h,diameter=spacing*(j==0 and 1.46 or 1.18)})
	end
	if #points<2 then return false end
	r.pieces=points
	r.duration=duration
	return true
end

function Ice.growthAt(broken,now)
	if not broken then return 1 end
	return math.clamp((now-broken-Ice.rest)/Ice.growth,0,1)
end

function Ice.shape(piece,growth)
	local length=piece.length*growth
	local width=piece.diameter*(.55+.45*growth)
	return piece.base-down*(length*.5),length,width
end

-- Two tapered regions per point. These are queryable scenery, with no
-- physics response that could snag a wing or push a plane through a wall.
local function bounds(r,folder,lookup)
	for _,piece in r.pieces do
		piece.boxes={}
		for i=1,2 do
			local part=Instance.new("Part")
			part.Name="Icicle"
			part.Anchored,part.CanCollide,part.CanTouch=true,false,false
			part.CanQuery,part.CastShadow,part.Transparency=false,false,1
			part.Parent=folder
			piece.boxes[i]=part
			lookup[part]=r
		end
	end
end

local function scale(r,g)
	local q=math.ceil(g*24)
	if r.scale==q then return end
	r.scale=q
	for _,piece in r.pieces do
		local _,h,w=Ice.shape(piece,q/24)
		for i,part in piece.boxes do
			if q>0 then
				local d=w*(i==1 and .87 or .46)
				part.Size=Vector3.new(d,h*.5,d)
				part.CFrame=CFrame.new(piece.base-down*h*(i==1 and .25 or .75))
			end
			part.CanQuery=q>0
		end
	end
end

local function place(room)
	local filter=RaycastParams.new()
	filter.FilterType=Enum.RaycastFilterType.Include
	filter.FilterDescendantsInstances={room}
	filter.RespectCanCollide=true
	local folder=Instance.new("Folder")
	folder.Name="IceRoutes"
	local volumes=Instance.new("Folder")
	volumes.Name="SnowIce"
	local routes,lookup={},{}
	local function register(r,i,suffix)
		if not fit(r,filter) then return end
		for site,center in Frost.sites do
			if ((r.top-center)/Frost.radii).Magnitude<1 then r.heat=site break end
		end
		r.lane=i
		r.node=Instance.new("Folder")
		r.node.Name=tostring(i)..suffix
		for _,key in {"top","height","width","yaw","duration"} do r.node:SetAttribute(key,r[key]) end
		for j,p in r.pieces do
			r.node:SetAttribute("Root"..j,p.base)
			r.node:SetAttribute("Shape"..j,Vector3.new(p.diameter,p.length,0))
		end
		r.node.Parent=folder
		bounds(r,volumes,lookup)
		table.insert(routes,r)
	end
	local spots=require(root.Generated.Gameplay).world.speed_pickups.spots
	for i,s in spots do
		if i==11 then continue end -- use all four outer arch faces instead
		local mid=Vector3.new(table.unpack(s.at))
		local axis=(i<=5 or i==8 or i==10 or i==15) and Vector3.xAxis or Vector3.zAxis
		local dims=Vector3.new(table.unpack(s.box))
		local span=math.abs(dims:Dot(axis:Cross(down)))
		local depth=math.abs(dims:Dot(axis))
		local offset=math.min(span*.21,24)
		if i==14 then offset=3.5 end
		if i==16 then depth,offset=12,4 end
		if i<=7 then depth=8 end -- the hanging hoops are eight studs thick
		for _,sign in {-1,1} do
			local r=sample(mid,axis,span,depth,offset,s,sign,filter)
			if r then register(r,i,sign==1 and "B" or "A") end
		end
	end
	for i,axis in {Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis} do
		local side=axis:Cross(down)
		local yaw=axis.X==0 and 0 or math.pi/2
		for j=-1,1 do
			local at=axis*97+side*(j*36)+down*106
			local lip=workspace:Raycast(at,down*84,filter)
			if lip and lip.Instance.Name:find("bell%-tower") then
				register({top=lip.Position,yaw=yaw,height=j==0 and 19 or 24,width=23},11,"Arch"..i.."_"..j)
			end
			local roof=workspace:Raycast(axis*78+side*(j*55)+down*395,down*50,filter)
			if roof and roof.Instance.Name:find("bell%-tower") then
				register({top=roof.Position,yaw=yaw,height=25,width=21},20+i,"Eave"..j)
			end
		end
	end
	for _,light in room.CityToys:GetChildren() do
		if light.Name=="ceiling-light" and math.abs(light.Position.Z)<505 then
			local x=light.Position.X
			for j=-1,1,2 do
				local p=light.CFrame*Vector3.new(j*43,-light.Size.Y/2,10)
				register({top=p,yaw=0,height=26,width=22,fixture=true},26+math.sign(x),"Lamp"..j)
			end
		end
	end
	for i,line in game:GetService("HttpService"):JSONDecode(script.Parent.RoofLips.Value) do
		local x,y,z,dx,dz=table.unpack(line)
		if math.abs(z)>498 then continue end
		local r={top=Vector3.new(x,y,z),outward=Vector3.new(dx,0,dz),yaw=dx==0 and 0 or math.pi/2,
			height=17,width=14}
		register(r,30+i,"Roof")
	end
	folder.Parent=root
	volumes.Parent=room
	local sweep=RaycastParams.new()
	sweep.FilterType=Enum.RaycastFilterType.Include
	sweep.FilterDescendantsInstances={volumes}
	local overlap=OverlapParams.new()
	overlap.FilterType=Enum.RaycastFilterType.Include
	overlap.FilterDescendantsInstances={volumes}
	return {routes=routes,lookup=lookup,sweep=sweep,overlap=overlap}
end

local function thaw(r, now, epoch)
	return r.heat and Frost.phase(r.heat,now-epoch)
end

local function arm(state,r,now,delay)
	if r.release or not r.scale or r.scale==0 or thaw(r,now,state.epoch) then return false end
	r.trigger=nil
	r.release=now+delay
	r.size=r.scale/24
	state.blocked[r.lane]=now+Ice.rest
	r.node:SetAttribute("size",r.size)
	r.node:SetAttribute("delay",delay)
	r.node:SetAttribute("release",r.release)
	return true
end

-- Match a confirmed scenery impact to the exposed ice itself, including its
-- narrow lower half. Natural scheduling never locks out a second cluster.
function Ice.disturb(flight,point,owner)
	local state=flight.snowRoutes
	if not state or not state.epoch or flight.safe or not point then return false end
	local now=workspace:GetServerTimeNow()
	local nearest,distance=nil,math.huge
	for _,r in state.routes do
		if r.release or r.scale==0 or (point-r.top).Magnitude>45 then continue end
		for _,piece in r.pieces do
			for _,box in piece.boxes do
				local delta=(point-box.Position):Abs()-box.Size*.5
				local d=delta:Max(Vector3.zero).Magnitude
				if d<distance and d<1.4 then nearest,distance=r,d end
			end
		end
	end
	if nearest and arm(state,nearest,now,.85) then
        nearest.trigger=owner
        return true
    end
	return false
end

local function shatter(r,now,position)
	scale(r,0)
	r.node:SetAttribute("impact",position)
	r.node:SetAttribute("broken",now)
	r.node:SetAttribute("release",nil)
	r.trigger=nil
	r.broken=now
	r.release=nil
end

local function vulnerable(flight,p,now)
	return not (p.held or p.pin or p.drill or p.lessonPlayer) and p.model:GetAttribute("State")=="FLYING"
		and not flight:protected(p,now)
end

local function strike(flight,p,r,now,pos)
	local owner=r.release and now>=r.release and r.trigger
	shatter(r,now,pos)
	-- A wing and fuselage can touch adjacent groups in the same frame.
	if p.lastIce and now-p.lastIce<.65 then return end
	p.lastIce=now
    local lost=flight:damage(p,p.stats.health*.25,"collision",false,{kind="crash",part="Falling ice"})
    if owner and owner~=p and flight.byId[owner.id]==owner and not (owner.team and owner.team==p.team)
        and not p.practice and not p.foeOf and lost>0 and p.model:GetAttribute("State")=="DESTROYED"
        and flight.onMilestone then flight.onMilestone(owner,"iceFolds") end
end

local function brush(flight,state,p,now,dt)
	local pos=p.body.Position
	local travel=pos-(p.lastPosition or pos)
	if travel.Magnitude>math.max(50,dt*420) then return end
	local shapes=p.model:FindFirstChild("Colliders")
	if not shapes then return end
	-- Avoid expensive shape tests outside the immediate flight path.
	if #workspace:GetPartBoundsInRadius(pos,32+travel.Magnitude,state.overlap)==0 then return end
	for _,piece in shapes:GetChildren() do
		local hit=workspace:GetPartsInPart(piece,state.overlap)[1]
		if not hit and travel.Magnitude>.01 then
			local cast=workspace:Blockcast(piece.CFrame-travel,piece.Size,travel,state.sweep)
			hit=cast and cast.Instance
		end
		if hit and state.lookup[hit] then
			strike(flight,p,state.lookup[hit],now,hit.Position)
			return
		end
	end
end

function Ice.fall(flight,r,now,dt,epoch)
	local age=now-r.release
	if age<0 then
		if thaw(r,now,epoch) then shatter(r,now,Ice.center(r,0)) end
		return
	end
	scale(r,0)
	local b=math.min(r.duration,age)
	local a=math.clamp(age-dt,0,b)
	local first,last=Ice.center(r,a),Ice.center(r,b)
	if Frost.contact(first,last,now-epoch,dt)>0 then shatter(r,now,last) return end
	local victim,earliest=nil,math.huge
	for _,p in pairs(flight.pilots) do
		if not vulnerable(flight,p,now) then continue end
		local pos=p.body.Position
		local past=p.lastPosition or pos
		if (pos-past).Magnitude>math.max(50,dt*420) then continue end
		local u=past:Lerp(pos,math.clamp(1+(a-age)/dt,0,1))
		local v=past:Lerp(pos,math.clamp(1+(b-age)/dt,0,1))
		for _,piece in r.pieces do
			local center,h,w=Ice.shape(piece,r.size or 1)
			local offset=center-Ice.center(r,0)
			local half=Vector3.new(w*.45+3,h*.47+2,w*.45+3)
			local k=Ice.crossing(u-first-offset,v-last-offset,half)
			if k and k<earliest then earliest,victim=k,p end
		end
	end
	if victim then
		strike(flight,victim,r,now,first:Lerp(last,earliest))
	elseif age>=r.duration then
		shatter(r,now,last)
	end
end

function Ice.step(flight,dt,now,epoch)
	local state=flight.snowRoutes
	if not state then
		if not epoch then return end
		state=place(flight.room)
		flight.snowRoutes=state
	end
	if state.epoch~=epoch then
		state.epoch,state.blocked,state.nextAt=epoch,{},now+7
		for _,r in state.routes do
			r.release,r.broken,r.trigger=nil,nil,nil
			scale(r,0)
			r.node:SetAttribute("release",nil)
			r.node:SetAttribute("broken",nil)
		end
	end
	if not epoch then return end
	for _,r in state.routes do
		if not r.release then
			scale(r,thaw(r,now,epoch) and 0 or Ice.growthAt(r.broken,now))
		end
	end
	if flight.safe then return end
	if now>=state.nextAt and #state.routes>0 then
		local i=rng:NextInteger(1,#state.routes)
		for j=0,#state.routes-1 do
			local r=state.routes[(i+j-1)%#state.routes+1]
			if r.scale==24 and now>=(state.blocked[r.lane] or 0) and arm(state,r,now,Ice.warning) then break end
		end
		state.nextAt=now+rng:NextNumber(6,10)
	end
	for _,r in state.routes do
		if r.release then Ice.fall(flight,r,now,dt,epoch) end
	end
	for _,p in pairs(flight.pilots) do
		if vulnerable(flight,p,now) then brush(flight,state,p,now,dt) end
	end
end

return Ice
