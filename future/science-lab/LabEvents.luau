-- Both sides use the place clock. The server moves only the two colliders.
local Run = game:GetService("RunService")
local client = Run:IsClient()
local Events = {}
local Sound=require(script.Parent.LabSound)
local function cradle(arena)
    local rail = arena:WaitForChild("Planet cradle")
    local ends = {}
    for side,label in {[-1]="West ",[1]="East "} do
        local eye = rail:WaitForChild(label.."Eyelet")
        local hinge = rail:WaitForChild("Rail")
        local pivot = CFrame.new(eye.Position.X,hinge.Position.Y,eye.Position.Z)
        local parts,offsets = {},{}
        for _,part in rail:GetChildren() do
            if string.sub(part.Name,1,#label)==label and (client or part.CanCollide) then
                table.insert(parts,part)
                -- The server may already be swinging the sphere when a player joins.
                local rest = part.CanCollide and CFrame.new(eye.Position.X,eye.Position.Y-29.35,eye.Position.Z) or part.CFrame
                table.insert(offsets,pivot:ToObjectSpace(rest))
            end
        end
        ends[side]={hinge=pivot,parts=parts,offsets=offsets,frames={}}
    end
    local beat
    local function sweep(t)
        if rail.Parent~=workspace:FindFirstChild("Arena") then return end
        local tick=math.floor(t/1.48)
        if client and beat~=tick and arena:GetAttribute("LabStart") then
            Sound.play("labClick",ends[1].hinge.Position-Vector3.yAxis*190,440,1)
        end
        beat=tick
        -- At zero the returning ball stops and the opposite ball leaves at
        -- the same speed. The three middle spheres stay in contact.
        local phase = math.sin(t*math.pi/1.48)
        for side,e in ends do
            local angle = side*.74*math.max(0,phase*side)
            if angle~=e.previous then
                e.previous=angle
                local frame=e.hinge*CFrame.Angles(0,0,angle)
                for i,offset in e.offsets do e.frames[i]=frame*offset end
                workspace:BulkMoveTo(e.parts,e.frames,Enum.BulkMoveMode.FireCFrameChanged)
            end
        end
    end
    local signal=client and Run.PreRender or Run.PreSimulation
    signal:Connect(function() sweep(workspace:GetServerTimeNow()) end)
end

local Pet=require(script.Parent.LabGerbil)
local Lines=require(script.Parent.Lines)
Lines.ways.labMeteor={"{v} got caught in the eruption"}
Lines.ways.labGush={"{v} got soaked by the fountain"}
local WARN,COUNT,INTERVAL=4,1080,1/18
local PACE=1.55
local DURATION=WARN+COUNT*INTERVAL
local HALF_G=57*PACE^2
-- The highest throw clears the fog in under nine seconds. Leave room
-- for the last impact, look-ahead and client cleanup before slot reuse.
local FALL_RATE=0.34
local MAX_AIR,PREP,AFTER=9.5,.6,.85
local KEEP=math.ceil((MAX_AIR+AFTER)/INTERVAL)
local SLOTS=KEEP+math.ceil(PREP/INTERVAL)+4
local TAIL=DURATION+MAX_AIR+AFTER
local arena,vent,rock,params,probe
local mistLevel
local sweep=RaycastParams.new()
sweep.FilterType=Enum.RaycastFilterType.Include
local overlap=OverlapParams.new()
overlap.FilterType=Enum.RaycastFilterType.Include
overlap.MaxParts=1
local stoneList={}
local epoch
-- Ease along the parabola rather than changing gravity abruptly at its
-- crest. Motion starts at full speed and reaches the fall rate at the top.
function Events.arcTime(s,t)
    local climb=s.climb
    if t>=climb then
        return climb*(1+FALL_RATE)*.5+(t-climb)*FALL_RATE,FALL_RATE
    end
    local ease=(1-FALL_RATE)*t/climb
    return t*(1-ease*.5),1-ease
end

-- Inverse clock for scenery contact. Sweep in distance along the original
-- curve so a longer flight does not multiply the server's cast budget.
local function flightTime(s,q)
    local crest=s.climb*(1+FALL_RATE)*.5
    if q>=crest then return s.climb+(q-crest)/FALL_RATE end
    return 2*q/(1+math.sqrt(1-2*(1-FALL_RATE)*q/s.climb))
end
local function path(s,q)
    return vent+s.speed*q-Vector3.yAxis*(HALF_G*q*q)
end
local function point(s,t)
    return path(s,Events.arcTime(s,t))
end

local function pattern(start)
    local rand=Random.new(math.floor(start*100)%2147483647)
    local phase=rand:NextNumber(0,math.pi*2)
    local list={}
    for i=1,COUNT do
        -- Change direction between throws so successive shots spread over the lab.
        local a=phase+i*2.4+rand:NextNumber(-.42,.42)
        -- Loft the shallow throws over the benches. Trade some horizontal
        -- speed for height so the extra time stays over the flight lanes.
        local low=i%3~=0
        local speed=low and rand:NextNumber(108,260) or rand:NextNumber(89,235)
        local rise=low and rand:NextNumber(160,218) or rand:NextNumber(226,285)
        list[i]={birth=start+WARN+(i-1)*INTERVAL,
            climb=rise*PACE/(HALF_G*(1+FALL_RATE)),
            speed=Vector3.new(math.cos(a)*speed,rise,math.sin(a)*speed)*PACE,
            scale=rand:NextNumber(.8,1.38),spin=rand:NextNumber(-4,4)}
    end
    return list
end

-- A short series of casts, once per stone on the server. Replicate the first
-- contact time so the plume, impact burst and damage all end at the same place.
local function stopAt(s,top)
    local radius=12*s.scale
    local floor=top+radius
    local life=(s.speed.Y+math.sqrt(s.speed.Y^2+4*HALF_G*(vent.Y-floor)))/(2*HALF_G)
    local prev=vent
    local n=math.ceil(life*PACE/.1)
    for i=1,n do
        local pos=path(s,life*i/n)
        local diff=pos-prev
        local hit=workspace:Spherecast(prev,radius,diff,params)
        if hit then return flightTime(s,life*(i-1+hit.Distance/diff.Magnitude)/n) end
        prev=pos
    end
    return flightTime(s,life)
end

-- Keep the visible top and the damage region on the same clock.
local LEAD=6
local jets={
    {tower="Beaker tower",lip="Beaded lip",surface="Meniscus",offset=12,period=31,height=165,radius=32,
        tint=Color3.fromRGB(156,224,22),foam=Color3.fromRGB(245,255,152)},
    {tower="Flask tower",lip="Flare",surface="Surface",offset=24,period=37,height=208,radius=23,
        tint=Color3.fromRGB(7,174,218),foam=Color3.fromRGB(159,255,253)}
}
local function spout(j,round,now)
    local age=now-round-j.offset
    local turn=math.floor(age/j.period)
    local t=age-turn*j.period
    if t>=j.period-LEAD then t-=j.period turn+=1 end
    local pressure=math.clamp(math.min(t/.31,(2.65-t)/.48),0,1)
    return round+j.offset+turn*j.period,t,pressure*j.height*(.94+.06*math.sin(14*t))
end

local function catches(p,origin,height,radius)
    local a=(p.lastCFrame or p.body.CFrame).Position-origin
    local d=p.body.Position-origin-a
    local low,high=0,1
    if math.abs(d.Y)<.0001 then
        if a.Y<0 or a.Y>height then return false end
    else
        local u,v=-a.Y/d.Y,(height-a.Y)/d.Y
        low,high=math.max(0,math.min(u,v)),math.min(1,math.max(u,v))
        if low>high then return false end
    end
    local t=math.clamp(-(a.X*d.X+a.Z*d.Z)/math.max(1e-6,d.X*d.X+d.Z*d.Z),low,high)
    return (a.X+d.X*t)^2+(a.Z+d.Z*t)^2<=radius^2
end

local function splash(flight,p,now,round)
    for _,j in jets do
        local stamp,_,height=spout(j,round,now)
        if height>0 and (not p.labSplashes or p.labSplashes[j]~=stamp)
            and catches(p,j.origin,height,j.radius) then
            p.labSplashes=p.labSplashes or {}
            p.labSplashes[j]=stamp
            local m=p.model
            local full=m:GetAttribute("OriginalHealth") or p.stats.health
            flight:damage(p,full/3,"collision",true,{kind="labGush",part=j.tower})
            if m:GetAttribute("State")=="DESTROYED" then return true end
            p.liftDrain=0
            m:SetAttribute("Lift",m:GetAttribute("LiftMax") or p.stats.lift)
            m:SetAttribute("Knock",Vector3.yAxis*math.min(132,p.stats.speed*.77))
            m:SetAttribute("KnockUntil",now+.62)
            m:SetAttribute("Message","Lab splash! Lift refilled")
            p.splashNoteUntil=now+1.65
        end
    end
    return false
end

-- Stop times roll through a small buffer. The slot holds the shot index so
-- a late client cannot display another rock's impact as this one's.
local function slot(i) return "Stop"..(i%SLOTS) end
local function record(i,life)
    rock:SetAttribute(slot(i),Vector2.new(i,life))
end
local function stormAt(now,round)
    if round then
        -- Only the local Maps panel sets this. Do not move the round clock,
        -- which also runs the fountains and the class pet.
        local test=arena:GetAttribute("TestEruptionAt")
        if test and test>=round and now<test+TAIL then return test end
        for _,at in {60,300} do
            local start=round+at-WARN
            if now>=start and now<start+TAIL then return start end
        end
    end
    return nil
end
function Events.window(now)
    local start=stormAt(now,arena:GetAttribute("LabStart"))
    if start and now>=start+WARN then return start+WARN,start+TAIL end
end
local function serverTick(now)
    local start=stormAt(now,arena:GetAttribute("LabStart"))
    if start~=epoch then
        epoch=start
        arena:SetAttribute("EruptionAt",start)
        stoneList=start and pattern(start) or {}
    end
    if not epoch then return end
    local elapsed=now-epoch-WARN
    local last=math.min(COUNT,1+math.floor((elapsed+PREP)/INTERVAL))
    for i=math.max(1,math.floor((elapsed-MAX_AIR)/INTERVAL)),last do
        local s=stoneList[i]
        if not s.life then
            s.life=stopAt(s,mistLevel)
            record(i,s.life)
        end
    end
end

-- Expose only the active arc window. The slot, full-size impact and
-- shattering all consume the same server record.
function Events.airborne(now,dt)
    if not epoch or not rock or not arena:GetAttribute("LabStart") then return end
    local last=math.min(COUNT,1+math.floor((now-epoch-WARN)/INTERVAL))
    return stoneList,math.max(1,last-math.ceil((MAX_AIR+dt)/INTERVAL)),last,vent,-Vector3.yAxis*(2*HALF_G)
end
function Events.shatter(index,s,at)
    if stoneList[index]~=s or s.hit or at<s.birth or at>s.birth+s.life then return false end
    s.hit=true
    s.life=at-s.birth
    record(index,s.life)
    return true
end
function Events.sheltered(pos)
    return mistLevel and (pos.Y<mistLevel or require(script.Parent.LabFog).insideTube(pos))
end

local function near(s,age,dt,p)
    -- Cast against the same wing, hull and tail pieces used for plane contact.
    -- Map each endpoint into the current pose to account for banking.
    local from=math.max(0,age-dt)
    local untilTime=math.min(s.life,age)
    if untilTime<from then return false end
    local root=p.body.CFrame
    local last=p.lastCFrame or root
    local function relative(t)
        local pose=last:Lerp(root,math.clamp(1-(age-t)/dt,0,1))
        return root:PointToWorldSpace(pose:PointToObjectSpace(point(s,t)))
    end
    local a,b=relative(from),relative(untilTime)
    local d=b-a
    local radius=12*s.scale
    local reach=(p.model:GetAttribute("ContactSize") or p.body.Size).Magnitude*.5
    local u=math.clamp((root.Position-a):Dot(d)/math.max(1e-6,d:Dot(d)),0,1)
    if (a+d*u-root.Position).Magnitude>radius+reach then return false end
    local filter={p.model:FindFirstChild("Colliders") or p.body}
    if d.Magnitude>.001 then
        sweep.FilterDescendantsInstances=filter
        if workspace:Spherecast(a,radius,d,sweep) then return true end
    end
    -- Roblox casts omit an overlap at the start of a sweep.
    overlap.FilterDescendantsInstances=filter
    probe.Size=Vector3.one*(2*radius)
    probe.Position=a
    return #workspace:GetPartsInPart(probe,overlap)>0
end

-- Same live paths as the rendered rocks. Only consider rocks already airborne.
function Events.course(pos,velocity,lowLift,healthy)
    local round=arena and arena:GetAttribute("LabStart")
    if not round then return end
    local now=workspace:GetServerTimeNow()
    if epoch then
        local last=math.min(COUNT,1+math.floor((now-epoch-WARN)/INTERVAL))
        for i=math.max(1,last-KEEP),last do
            local s=stoneList[i]
            local age=now-s.birth
            if s.hit or not s.life or age<0 or age>=s.life then continue end
            for k=1,4 do
                local t=k*.15
                if age+t>s.life then break end
                local diff=pos+velocity*t-point(s,age+t)
                if diff.Magnitude<43 then
                    return diff+Vector3.yAxis*(pos.Y<290 and 45 or 0),"dodge"
                end
            end
        end
    end
    if pos.Y<300 then
        local pet=Pet.where(now)
        if pet and (pos+velocity*.42-pet).Magnitude<116 then return Vector3.yAxis,"pet" end
    end
    for _,j in jets do
        if not j.origin then continue end
        local _,t=spout(j,round,now)
        if t< -LEAD or t>2.65 then continue end
        local delta=j.origin-pos
        local ahead=delta-velocity*.58
        if math.abs(ahead.Y)<j.height+25 and Vector3.new(ahead.X,0,ahead.Z).Magnitude<j.radius+48 and t>-.8 and not (lowLift and healthy) then
            return Vector3.new(-ahead.X,22,-ahead.Z),"avoid"
        end
        if lowLift and healthy and t<1 and delta.Magnitude<380 and delta:Dot(velocity)>0 then
            local arrive=t+delta.Magnitude/math.max(velocity.Magnitude,1)
            if arrive>.1 and arrive<2.15 then return delta+Vector3.yAxis*64,"splash" end
        end
    end
end

function Events.step(flight,p,dt,state,top,insideTube)
    if Pet.step(flight,p,dt,state,insideTube,workspace:GetServerTimeNow()) then return true end
    if not rock or flight.safe then return false end
    if state~="FLYING" or p.held or p.drill or p.pin or p.gentle or dt<=0 then return false end
    local now=workspace:GetServerTimeNow()
    local round=arena:GetAttribute("LabStart")
    if not round then return false end
    if p.splashNoteUntil and now>=p.splashNoteUntil then
        p.splashNoteUntil=nil
        if p.model:GetAttribute("Message")=="Lab splash! Lift refilled" then p.model:SetAttribute("Message","") end
    end
    if not insideTube and splash(flight,p,now,round) then return true end
    local start=arena:GetAttribute("EruptionAt")
    if not start then return false end
    local age=now-start
    if age<0 or age>TAIL then return false end
    if age<WARN or epoch~=start or p.body.Position.Y<top or insideTube then return false end
    local last=math.min(COUNT,1+math.floor((age-WARN)/INTERVAL))
    for i=math.max(1,last-math.ceil((MAX_AIR+dt)/INTERVAL)),last do
        local s=stoneList[i]
        local t=now-s.birth
        if s.life and t>=0 and t<=s.life+dt and not s.hit and near(s,t,dt,p) then
            local lost=flight:damage(p,276,"collision",false,{kind="labMeteor"})
            if lost>0 then
                s.hit=true
                record(i,math.min(t,s.life))
                return p.model:GetAttribute("State")=="DESTROYED"
            end
        end
    end
    return false
end

local rgb=Color3.fromRGB
local function envelope(a,b,c,d)
    return NumberSequence.new({NumberSequenceKeypoint.new(0,a),NumberSequenceKeypoint.new(.18,b),
        NumberSequenceKeypoint.new(.58,c),NumberSequenceKeypoint.new(1,d)})
end
local function emitter(host,name,color,finish,size,alpha,speed,life,spread,gravity,glow)
    local e=Instance.new("ParticleEmitter")
    e.Name=name
    e.Texture="rbxasset://textures/particles/smoke_main.dds"
    e.Rate=0
    e.LightEmission=glow
    e.LightInfluence=0
    e.Color=ColorSequence.new(color,finish)
    e.Size=size
    e.Transparency=alpha
    e.Lifetime=NumberRange.new(life*.72,life)
    e.Speed=NumberRange.new(speed*.66,speed)
    e.Acceleration=Vector3.new(0,gravity,0)
    e.Rotation=NumberRange.new(-180,180)
    e.RotSpeed=NumberRange.new(-62,62)
    e.SpreadAngle=Vector2.new(spread,spread)
    e.Parent=host
    return e
end

-- The original glass beads become moving bubbles. Keep their paths on the
-- liquid's curved surface, tapering inward on the blue flask. A few break
-- free at the top even between bursts, so a quiet tower is never frozen.
local function bubbles(j,now,head,pressure)
    local fill=head.Y-j.level.Y
    local spread=j.bore*.5
    local radius=j.surfaceRadius
    for k,v in j.beads do
        local u=(now*(.28+.045*(k%5))+k*.618034)%1
        local a=k*2.4+.13*math.sin(7*u+k)
        local size=(2.7+.63*(k%4))*(1+.41*pressure)
        local y=-j.poolDepth+u*(j.poolDepth+fill+8+pressure*12)
        local r=radius+math.max(0,-y)*j.taper
        if y>0 then r+=(spread-radius)*math.min(1,y/10) end
        local fade=math.min(1,u*7,(1-u)*6)
        v.Size=Vector3.one*size
        v.Transparency=1-.82*fade
        v.Position=j.level+Vector3.new(r*math.cos(a),y,r*math.sin(a))
    end
end

-- The boil moves with the liquid, so it reads from above as well as from
-- the side. The last second forms a bright cap just before the jet starts.
local function boil(j,t,pressure,head)
    local elapsed=t+LEAD
    local cap=pressure^3
    for k,v in j.froth do
        local u=(elapsed*(.39+.037*(k%5))+elapsed^2*.059+k*.618034)%1
        local a=k*2.4+.25*math.sin(4*u+k)
        local size=(4.1+(k%6)*.91)*(.72+.87*pressure)
        local r=j.bore*(.12+.31*((k*17)%31)/30)
        local lift=u^2*(6+pressure*17+cap*34)
        v.Size=Vector3.one*size
        v.Transparency=1-.94*math.min(1,pressure*3,(1-u)*4,u*7)
        v.Position=head+Vector3.new(r*math.cos(a),lift,r*math.sin(a))
    end
    -- Pilots looking straight down cannot see the level in the neck. Foam
    -- spreads across the mouth in the last second and breaks as the jet rises.
    local crest=math.clamp(math.min(1+t,1-t/.27),0,1)
    if crest>0 or j.capped then
        for k,v in j.crown do
            local a=k*2.4+t*.55
            local r=j.bore*.54*math.sqrt(k/#j.crown)*(.68+.32*crest)
            local wave=math.sin(9*t+k*3.7)
            local diameter=(j.bore*.16+6+2*wave)*math.sqrt(crest)
            v.Transparency=1-.96*math.min(1,crest*3)
            v.Size=Vector3.one*math.max(.1,diameter)
            v.Position=head+Vector3.new(r*math.cos(a),3+wave*1.7,r*math.sin(a))
        end
        j.capped=crest>0
    end
end

local function fountains()
    local bubble=arena["Beaker tower"]:WaitForChild("Glass bubble")
    for _,j in jets do
        local function pin()
            local a=Instance.new("Attachment")
            a.Parent=j.host
            a.WorldPosition=j.origin
            return a
        end
        j.base=pin()
        -- Raise the liquid through the glass and slightly above the lip, then
        -- fall back to the actual liquid surface as the pressure subsides.
        local surface=arena[j.tower]:WaitForChild(j.surface)
        j.surfaceRadius=surface.Size.Y/2-.5
        j.poolDepth=j.surface=="Meniscus" and 49 or 35
        j.taper=j.surface=="Meniscus" and 0 or .392
        j.beads={}
        for _,v in arena[j.tower]:GetChildren() do
            if v.Name=="Glass bubble" or v.Name=="Effervescence" or v.Name=="Bubble" then
                table.insert(j.beads,v)
                v.Color=j.foam
            end
        end
        j.fill=surface:Clone()
        j.fill.Name="Rising solution"
        j.fill.Color=j.tint
        j.fill.Transparency=1
        j.fill.Parent=j.host
        j.level=surface.Position
        j.bore=j.host.Size.Y*.76
        j.crown={}
        for k=1,21 do
            local v=bubble:Clone()
            v.Name="Foam cap"
            v.Color=j.foam:Lerp(Color3.new(1,1,1),.35+.13*(k%4))
            v.Transparency=1
            v.Parent=j.host
            j.crown[k]=v
        end
        j.froth={}
        for k=1,32 do
            local v=bubble:Clone()
            v.Name="Boil"
            v.Color=k%3==0 and j.tint or j.foam
            v.Transparency=1
            v.Parent=j.host
            j.froth[k]=v
        end
        j.foamRing=emitter(j.base,"Fizz",j.foam,Color3.new(1,1,1),envelope(4,10,8,2),
            envelope(.36,.1,.4,1),55,.68,42,-114,.16)
        j.columns={}
        for k=1,9 do
            local a=k*2.4
            local side=Vector3.new(math.cos(a),0,math.sin(a))
            local bottom,tip=pin(),pin()
            bottom.WorldPosition=j.origin+side*(k==1 and 0 or j.radius*.54)
            local b=Instance.new("Beam")
            b.Attachment0=bottom
            b.Attachment1=tip
            b.FaceCamera=true
            b.Segments=12
            b.Width0=j.radius*(k==1 and 1.25 or .49)
            b.Width1=j.radius*(k==1 and .8 or .12)
            b.Color=ColorSequence.new(k%3==0 and j.foam or j.tint,j.foam)
            b.Transparency=envelope(.12,.06,.19,1)
            b.LightEmission=.18
            b.Enabled=false
            b.Parent=bottom
            j.columns[k]={beam=b,side=side,tip=tip}
        end
        j.drops={}
        for k=1,46 do
            local v=bubble:Clone()
            v.Name="Spray"
            v.Color=k%3==0 and j.foam or j.tint
            v.Transparency=1
            v.Size=Vector3.one*(2+(k*5)%7)
            v.Parent=j.host
            j.drops[k]=v
        end
    end
    Run.PreRender:Connect(function()
        local round=arena:GetAttribute("LabStart")
        local now=workspace:GetServerTimeNow()
        for _,j in jets do
            local _,t,h=spout(j,round or now,now)
            local active=round and t>=-LEAD and t<2.65
            local pressure=active and math.clamp(math.min(1+t/LEAD,(2.65-t)/.42),0,1) or 0
            if active then
                if t<0 and now>=(j.nextSound or 0) then
                    j.nextSound=now+.21+.66*(1-pressure)
                    Sound.play("labBloop",j.origin,530,.17)
                elseif t>=0 and t<.22 then Sound.play("labJet",j.origin,680,1) end
            end
            local depth=(j.origin.Y-j.level.Y+3)*pressure
            local head=j.level+Vector3.yAxis*depth
            bubbles(j,now,head,pressure)
            if not active and not j.running then continue end
            j.running=active
            j.fill.Transparency=depth>.1 and .12 or 1
            j.fill.Size=Vector3.new(math.max(.1,depth),j.bore,j.bore)
            j.fill.Position=j.level+Vector3.yAxis*(depth*.5)
            boil(j,t,pressure,head)
            j.base.WorldPosition=head
            j.foamRing.Rate=94*pressure^3
            for k,column in j.columns do
                column.beam.Enabled=h>0
                if h>0 then
                    local spread=k==1 and 0 or j.radius*(.82+.42*math.sin(t*6+k))
                    column.tip.WorldPosition=j.origin+column.side*spread+
                        Vector3.yAxis*h*(k==1 and 1 or .83+.14*math.sin(t*10+k*3))
                end
            end
            for k,drop in j.drops do
                drop.Transparency=h>0 and .09 or 1
                if h<=0 then continue end
                local a=k*2.4
                local u=(now*(.81+(k%5)*.09)+k*.618)%1
                local r=j.radius*(.12+.55*(k%7)/7+u*(h>0 and 1.34 or .22))
                local peak=h>0 and h*(.75+(k%9)*.036) or 5+(k%9)
                drop.Position=j.origin+Vector3.new(r*math.cos(a),4*u*(1-u)*peak,r*math.sin(a))
            end
        end
    end)
end

local function visuals(pool)
    local host=Instance.new("Attachment")
    host.Parent=pool
    host.WorldCFrame=CFrame.new(vent)
    local ash=emitter(host,"Ash",rgb(57,39,47),rgb(86,79,90),envelope(46,112,158,206),
        envelope(1,.09,.22,1),128,3.5,24,-11,.02)
    ash.Acceleration=Vector3.new(9,-7,0)
    local flare=emitter(host,"Fountain",rgb(255,206,43),rgb(255,45,7),envelope(42,47,23,4),
        envelope(.04,.06,.22,1),259,1.23,12,-120,.47)
    local spray=emitter(host,"Spray",rgb(255,220,48),rgb(255,58,6),envelope(6,10,7,1),
        envelope(.04,0,0,1),209,2.26,31,-182,.6)
    spray.Texture="rbxasset://textures/particles/sparkles_main.dds"
    local jets={}
    for i=1,5 do
        local a=math.pi*2*i/5
        local pin=Instance.new("Attachment")
        pin.Parent=pool
        pin.WorldCFrame=CFrame.new(vent+Vector3.new(21*math.sin(a),-14,21*math.cos(a)))*
            CFrame.Angles(0,a,0)*CFrame.Angles(.08+.035*i,0,0)
        local stream=emitter(pin,"Molten drops",rgb(255,176,23),rgb(255,40,2),
            envelope(13,18,10,3),envelope(.02,.04,.14,1),202+9*i,1.57,6,-177,.45)
        stream.Orientation=Enum.ParticleOrientation.VelocityParallel
        stream.Squash=NumberSequence.new(-.48)
        table.insert(jets,stream)
    end
    local light=Instance.new("PointLight")
    light.Range=60
    light.Color=rgb(255,109,18)
    light.Brightness=0
    light.Parent=host
    local tint=Instance.new("ColorCorrectionEffect")
    tint.Name="Eruption sky"
    tint.Parent=game:GetService("Lighting")
    local base=pool.Color
    local stash={}
    local function spawnStone(s)
        local prop=table.remove(stash)
        if not prop then
            prop=rock:Clone()
            prop.Name="Flying clinker"
            prop.PrimaryPart=prop.Core
            local e=emitter(prop.Core,"Fire tail",rgb(255,212,61),rgb(255,49,7),
                envelope(21,24,13,2),envelope(.15,.05,.28,1),6,.34,180,0,.63)
            e.Rate=33
            local smoke=emitter(prop.Core,"Cinders",rgb(62,35,40),rgb(98,76,74),
                envelope(14,19,27,39),envelope(.86,.42,.65,1),9,.62,180,5,0)
            smoke.Rate=13
            local burst=emitter(prop.Core,"Impact",rgb(255,187,55),rgb(255,76,5),envelope(15,18,10,0),
                envelope(0,0,.2,1),110,.53,180,-126,.64)
            burst.Texture="rbxasset://textures/particles/sparkles_main.dds"
        end
        prop:ScaleTo(s.scale)
        prop:PivotTo(CFrame.new(vent))
        for _,p in prop:GetDescendants() do
            if p:IsA("BasePart") then p.Transparency=0
            elseif p:IsA("ParticleEmitter") then p:Clear() p.Enabled=true end
        end
        prop.Parent=workspace
        s.model=prop
    end
    local function release(s)
        if not s.model then return end
        s.model.Parent=nil
        table.insert(stash,s.model)
        s.model=nil
    end
    local start,shots=nil,{}
    local first=1
    local sleeping=true
    Run.PreRender:Connect(function()
        local at=arena:GetAttribute("EruptionAt")
        if start~=at then
            sleeping=false
            for _,s in shots do release(s) end
            start=at
            first=1
            shots=start and pattern(start) or {}
        end
        local now=workspace:GetServerTimeNow()
        local elapsed=start and now-start or -1
        if elapsed>=WARN and elapsed<WARN+.2 then Sound.play("labRumble",nil,1500,2) end
        if sleeping then return end
        if not start or elapsed>TAIL then
            for _,s in shots do release(s) end
            sleeping=true
        end
        local hot=math.clamp(math.min(elapsed/4,(DURATION+1-elapsed)/2),0,1)
        local pulse=.81+.19*math.sin(elapsed*8)
        for i,jet in jets do jet.Rate=hot*hot*(14+50*math.max(0,math.sin(elapsed*5+i*2.4))) end
        ash.Rate=hot*28
        flare.Rate=hot^2*pulse*89
        spray.Rate=hot^2*210
        light.Brightness=hot*pulse*12
        pool.Color=base:Lerp(rgb(255,204,31),hot*pulse)
        tint.TintColor=rgb(255,255,255):Lerp(rgb(255,216,191),hot)
        tint.Contrast=hot*.09
        if elapsed<WARN then return end
        local last=math.min(#shots,1+math.floor((elapsed-WARN)/INTERVAL))
        while first<last-KEEP do
            release(shots[first])
            first+=1
        end
        for i=first,last do
            local s=shots[i]
            local t=now-s.birth
            if sleeping or s.done then continue end
            local value=rock:GetAttribute(slot(i))
            if not value or value.X~=i then continue end
            local life=value.Y
            if t<life then
                if not s.model then spawnStone(s) end
                local q=Events.arcTime(s,t)
                s.model:PivotTo(CFrame.new(path(s,q))*CFrame.Angles(q*s.spin,q*3,q*2))
            elseif s.model and not s.burst then
                s.burst=true
                Sound.play("labRock",point(s,life),340,.48)
                s.model:PivotTo(CFrame.new(point(s,life)))
                for _,p in s.model:GetDescendants() do
                    if p:IsA("BasePart") then p.Transparency=1
                    elseif p:IsA("ParticleEmitter") then p.Enabled=false end
                end
                s.model.Core.Impact:Emit(32)
            elseif t>life+.7 then
                release(s)
                s.done=true
            end
        end
    end)
end
function Events.start()
    arena=workspace:WaitForChild("Arena")
    if not client then
        local airways=arena:WaitForChild("Dry ice"):WaitForChild("Airways")
        mistLevel=game:GetService("HttpService"):JSONDecode(airways.Value).top
    end
    if client then
        local notice=require(script.Parent.LabWarning)
        local setArt=notice.start(arena,stormAt,WARN)
        task.spawn(require(script.Parent.LabPrints),setArt)
    else
        require(script.Parent.LabCloud).bind(arena)
    end
    task.spawn(cradle,arena)
    task.spawn(Pet.start,arena)
    local pool=arena:WaitForChild("Volcano"):WaitForChild("Lava pool")
    vent=pool.Position+Vector3.yAxis*43
    params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances={arena}
    params.RespectCanCollide=true
    for _,j in jets do
        j.host=arena:WaitForChild(j.tower):WaitForChild(j.lip)
        j.origin=j.host.Position+Vector3.yAxis*(j.host.Size.X/2)
    end
    rock=arena:WaitForChild("Eruption kit")
    if client then
        fountains()
        visuals(pool)
    else
        probe=rock.Core:Clone()
        probe.Name="Meteor overlap"
        probe.Transparency=1
        probe.Parent=workspace
        Run.Heartbeat:Connect(function() serverTick(workspace:GetServerTimeNow()) end)
    end
end
return Events
