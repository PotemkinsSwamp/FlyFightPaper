-- The axle is local Z. All offsets are in the reference five-stud pilot's space.
local V, at, rot=Vector3.new, CFrame.new, CFrame.Angles
local cream=Color3.fromRGB(255,246,220)
local function solid(parent,kind,name,color,size,cf)
    local p=Instance.new(kind)
    p.Name=name
    p.Anchored=true
    p.CanCollide,p.CanQuery,p.CanTouch,p.CastShadow=false,false,false,false
    p.Material=Enum.Material.SmoothPlastic
    p.Color=color
    p.Size=size
    p.CFrame=cf
    p.Parent=parent
    return p
end
local function wheel(parent,name,color,radius,length,cf)
    local p=solid(parent,"Part",name,color,V(length,2*radius,2*radius),cf)
    p.Shape=Enum.PartType.Cylinder
    return p
end
local function star(parent,face)
    -- Drop each valley onto the ray through the point. Two wedges fill
    -- either side exactly, with a warm and a light facet on each point.
    local reach=.23
    local along,across=.104*math.cos(math.pi/5),.104*math.sin(math.pi/5)
    for n=0,4 do
        local ray=face*rot(0,0,n*math.pi*.4)
        for _,s in {-1,1} do
            local gold=if s<0 then Color3.fromRGB(255,232,72) else Color3.fromRGB(255,193,26)
            for _,endAt in {0,reach} do
                local high=if endAt==0 then 1 else -1
                local base=V(s*across/2,(endAt+along)/2,0)
                local rise=Vector3.xAxis*s
                local back=Vector3.yAxis*high
                solid(parent,"WedgePart","Gold star",gold,V(.022,across,math.abs(along-endAt)),
                    ray*CFrame.fromMatrix(base,rise:Cross(back),rise,back))
            end
        end
    end
end

local function makeToy(parent,scale)
    local model=Instance.new("Model")
    model.Name="Star Yo-Yo"
    local function disc(name,z,r,w,c)
        return wheel(model,name,c,r,w,at(0,0,z)*rot(0,math.pi/2,0))
    end
    model.PrimaryPart=disc("Axle",0,.075,.13,Color3.fromRGB(95,12,58))
    for _,s in {-1,1} do
        disc("Inside",s*.111,.387,.112,Color3.fromRGB(156,6,73))
        disc("Shell",s*.154,.426,.144,Color3.fromRGB(239,11,103))
        disc("Lip",s*.19,.435,.057,Color3.fromRGB(255,72,151))
        disc("Inset",s*.226,.398,.044,Color3.fromRGB(190,7,84))
        disc("Face",s*.241,.369,.028,Color3.fromRGB(255,36,128))
        star(model,at(0,0,s*.265)*rot(0,if s==1 then 0 else math.pi,0))
    end
    model:ScaleTo(scale)
    model.Parent=parent
    return model
end

local Pro={firstSound=.53}
local function ease(t)
    t=math.clamp(t,0,1)
    return t*t*(3-2*t)
end
local function window(t,a,b,c,d)
    return ease((t-a)/(b-a))-ease((t-c)/(d-c))
end

-- The hand can pull but never push through slack string. Integrate in
-- five-stud stage coordinates, independent of the winner camera's glide.
local down=-Vector3.yAxis
local maxLine=2.47
local gripRadius=.56
-- Arm the clutch on these wrist beats. Inward velocity and line take-up
-- start with the lift. Each new throw waits for the spool to reach the hand.
local beats={
    -- time, outward throw, vertical throw, forward throw, return speed
    {1.26,8.2,4.4,2.4,7.1},
    {2.15,4.3,-2.5,3.2,6.4},
    {5.40,9.0,5.6,2.7,7.8},
    {6.31,9.5,5.3,2.6,8.5},
    {7.23,0,0,0,7.7},
}
local function fire(st,time,out,ahead,handSpeed)
    local beat=beats[st.beat]
    if st.beat==#beats then
        st.caught=time
    else
        -- The wrist hooks the returning toy past the fingers. Retain some
        -- incoming velocity, so the outgoing pass is not a reversed replay.
        st.velocity=st.velocity*.23+handSpeed*.20+out*beat[2]-down*beat[3]+ahead*beat[4]
        st.omega=st.omega*.65+7
    end
    st.beat+=1
    st.reel=0
    st.pulling=false
    st.feed=2.6
    st.paid=gripRadius+.12
    st.lastThrow=time
end

local function swing(st,t,anchor,out,ahead)
    local grip=(out*.74+ahead*.54+down*.4).Unit
    local held=(out*.78+ahead*.62).Unit
    local last=st.last or t
    local dt=t-last
    local old=st.anchor or anchor
    if t<=.53 or dt<0 or not st.position then
        st.lock=nil
        st.position=anchor+grip*gripRadius
        st.velocity=down*3.6+out*1.75+ahead*.3
        st.feed=1.5
        st.paid,st.omega,st.spin,st.beat=gripRadius,0,0,1
        st.reel,st.pulling,st.caught,st.lastThrow=0,false,nil,.53
    end
    if t>.53 and dt>0 and not st.caught then
        local steps=math.ceil(dt*180)
        local h=dt/steps
        local handSpeed=(anchor-old)/dt
        for i=1,steps do
            local u=i/steps
            local time=last+u*dt
            if time<.53 then continue end
            local hand=old:Lerp(anchor,u)
            local side=(st.out or out):Lerp(out,u).Unit
            local front=side:Cross(Vector3.yAxis)
            local pos=st.position
            local delta=pos-hand
            local dir=delta.Unit
            local beat=beats[st.beat]
            local lift=math.clamp(-handSpeed:Dot(dir),0,8)
            if not st.pulling and time>=beat[1] and (lift>.45 or time>beat[1]+.085) then
                st.pulling=true
                st.reel=0
                st.velocity-=dir*(2.4+.56*lift)
            end
            local v=st.velocity
            local spring=math.exp(-((time-3.47)/.17)^2)
            v=(v+(down*30+side*spring*34)*h)*math.exp(-.61*h)
            if st.pulling then
                -- Engage the spinning axle. Take up slack before the next
                -- pull reaches the spool. Modulate winding with hand speed.
                local rate=beat[5]+lift*.22+math.min(1,st.omega/18)*.42
                st.reel+=(rate-st.reel)*(1-math.exp(-h*23))
                st.paid=math.max(gripRadius,st.paid-st.reel*h)
                -- Friction at the pads damps sideways travel near the
                -- palm. The grip can redirect the incoming throw smoothly.
                local drift=v-handSpeed
                local drag=5+12*ease((1.92-st.paid)/1.36)
                v-=(drift-dir*drift:Dot(dir))*(1-math.exp(-drag*h))
            end
            local nextPos=pos+v*h
            local offset=nextPos-hand
            -- Guide against the outside of the arm as it turns. Remove
            -- inward speed at contact instead of flipping the toy across it.
            local sweep=window(time,3.14,3.71,4.72,5.38)
            local wall=math.max(.05,offset.Magnitude*(sweep*.62-.07))
            if offset:Dot(side)<wall then
                offset+=side*(wall-offset:Dot(side))
                nextPos=hand+offset
                v-=side*math.min(0,(v-handSpeed):Dot(side))
            end
            local distance=offset.Magnitude
            dir=offset.Unit
            if not st.pulling then
                -- A spinning toy can overrun a decelerating hand, paying
                -- out a little more cord. Its weight still acts in free flight.
                local feed=math.max(0,(v-handSpeed):Dot(dir))
                st.feed=math.max(feed,st.feed*math.exp(-16*h))
                st.paid=math.min(maxLine,math.max(distance,st.paid+st.feed*h))
                st.omega=math.max(st.omega*math.exp(-.39*h),math.min(29,feed*3.9))
            end
            -- Unilateral tether. Only remove separating motion beyond the
            -- available string. A rising spool is free to outrun its anchor.
            if distance>st.paid then
                local closing=if st.pulling then -st.reel else 0
                local tension=math.max(0,(v-handSpeed):Dot(dir)-closing)
                v-=dir*tension
                nextPos=hand+dir*st.paid
                st.omega=math.min(32,st.omega+.4*tension)
            end
            -- During a redirect the spool rolls past the fingers. Keep
            -- the next throw on the palm side instead of inside the wrist.
            if (nextPos-hand).Magnitude<1.28 then
                local d=nextPos-hand
                local turn=1-ease((d.Magnitude-gripRadius)/.72)
                local guide=(side*.78+front*.62).Unit
                local near=d+(guide*d.Magnitude-d)*turn*(1-math.exp(-12*h))
                if near.Magnitude>.001 then nextPos=hand+near.Unit*math.max(d.Magnitude,gripRadius) end
            end
            st.position=nextPos
            st.velocity=if v.Magnitude>27 then v.Unit*27 else v
            st.spin+=st.omega*h
            if st.pulling and st.paid<=gripRadius+.01 then
                fire(st,time,side,front,handSpeed)
                if st.caught then break end
            end
        end
    end
    st.last,st.anchor,st.out=t,anchor,out
    local delta=st.position-anchor
    local dir=if delta.Magnitude>.0001 then delta.Unit else held
    local distance=math.max(gripRadius,delta.Magnitude)
    local settle=if st.caught then ease((t-st.caught)/.11) else 0
    if st.caught then
        st.lock=st.lock or dir
        dir=st.lock:Lerp(held,settle).Unit
        distance=gripRadius
    end
    local close=1-ease((distance-gripRadius)/1.22)
    dir=dir:Lerp(held,close*.63).Unit
    return dir,distance,math.max(0,st.paid-distance)
end

-- Ray exit at the throwing glove. The string starts just inside that surface.
local function palm(hand,dir)
    local d=hand.CFrame:VectorToObjectSpace(dir):Abs():Max(V(.0001,.0001,.0001))
    local t=hand.Size/d
    return math.min(t.X,t.Y,t.Z)*.5
end

-- Test in each limb's own space, even when its parts are not queryable.
local function misses(limb,from,delta,margin)
    local cf=limb.CFrame
    local a=cf:PointToObjectSpace(from)
    local d=cf:VectorToObjectSpace(delta)
    local r=limb.Size*.5+margin
    local lo,hi=0,1
    for _,key in {"X","Y","Z"} do
        local v=d[key]
        if math.abs(v)<1e-6 then
            if math.abs(a[key])>r[key] then return true end
        else
            local s=(-r[key]-a[key])/v
            local e=(r[key]-a[key])/v
            lo=math.max(lo,math.min(s,e))
            hi=math.min(hi,math.max(s,e))
            if hi<lo then return true end
        end
    end
    return false
end

local function cordPath(st,t,origin)
    local hand=st.hand
    local body=st.body.CFrame
    local out=(-body.RightVector*V(1,0,1)).Unit
    local scale=st.scale
    local ahead=out:Cross(Vector3.yAxis)
    local away,radius,slack=swing(st,t,(hand.Position-origin)/scale,out,ahead)
    local margin=Vector3.one*(.032*scale)
    local start,finish
    -- The normal arc clears the hips. Short arms and bulky heads can
    -- require a wider cast, still pivoting from the same hand.
    for _,extra in {0,.055,.125,.23,.39,.6,.9,1.5,3,8} do
        local dir=(away+(ahead*.73+out*.68)*extra).Unit
        local reach=palm(hand,dir)
        start=hand.Position+dir*(reach*.24)
        finish=hand.Position+dir*(radius*scale+(.54*reach-.152*scale)*(1-ease((radius-gripRadius)/.35)))
        local clear=true
        for _,limb in st.limbs do
            if not misses(limb,start,finish-start,margin) or
                (limb.CFrame:PointToObjectSpace(finish):Abs()-limb.Size*.5):Max(Vector3.zero).Magnitude<.44*scale then
                clear=false
                break
            end
        end
        if clear then break end
    end
    return start,finish,slack
end

-- Pay out a light flexible strand. Slack sets the arc length, while
-- gravity and the trailing motion of the cord determine the bow's plane.
local links=9
local function drawCord(st,start,finish,slack,t)
    local delta=finish-start
    local length=delta.Magnitude
    local dir=delta.Unit
    local scale=st.scale
    local extra=math.min(.32*scale,slack*scale)
    local sag=math.min(.31*scale,math.sqrt(.375*extra*length))
    local wind=down-st.velocity*.085-st.body.CFrame.RightVector*.4
    local bend=wind-dir*wind:Dot(dir)
    local dt=math.max(0,t-(st.lineTime or t))
    st.lineTime=t
    bend=bend/math.max(.48,bend.Magnitude)*sag
    local residual=st.bend or Vector3.zero
    bend=residual:Lerp(bend,1-math.exp(-30*dt))
    bend-=dir*bend:Dot(dir)
    if st.caught then bend*=1-ease((t-st.caught)/.09) end
    -- A bowed string needs its own clearance check. A tight line was
    -- already tested against each limb before computing this bend.
    if bend.Magnitude>.001 then
        local margin=Vector3.one*(.022*scale)
        for _,limb in st.limbs do
            if not misses(limb,start,delta,margin+Vector3.one*bend.Magnitude) then
                local a=start
                for i=1,links do
                    local u=i/links
                    local b=start+delta*u+bend*(4*u*(1-u))
                    if not misses(limb,a,b-a,margin) then bend=Vector3.zero break end
                    a=b
                end
            end
        end
    end
    st.bend=bend
    local a=start
    for i,p in st.links do
        local u=i/links
        local b=start+delta*u+bend*(4*u*(1-u))
        local portion=b-a
        local n=portion.Unit
        local orth=n:Cross(if math.abs(n.Y)<.9 then Vector3.yAxis else Vector3.xAxis).Unit
        local pad=math.min(.004*scale,bend.Magnitude*.04)
        local l=if i==1 then 0 else pad
        local r=if i==links then 0 else pad
        p.Size=V(portion.Magnitude+l+r,p.Size.Y,p.Size.Z)
        p.CFrame=CFrame.fromMatrix((a+b+n*(r-l))*.5,n,orth)
        a=b
    end
    return st.links[links].CFrame.RightVector
end

-- Sample in the winner's moving frame. A world-space trail streaks across
-- the arena when the camera glides or the podium is scaled for the screen.
local count=26
local function ribbon(st)
    local points,inner={},{}
    for i=0,count do
        local a=Instance.new("Attachment")
        a.Parent=st.cord
        points[i+1]=a
        inner[i+1]=Instance.new("Attachment",st.cord)
        if i>0 then
            local beam=Instance.new("Beam")
            beam.Name="Orbit"
            beam.Attachment0,beam.Attachment1=points[i],a
            beam.Color=ColorSequence.new(Color3.fromRGB(255,80,175))
            beam.LightEmission=.72
            beam.FaceCamera=true
            beam.Segments=1
            beam.Transparency=NumberSequence.new(.03+.97*(i/count)^2)
            beam.Width0,beam.Width1=0,0
            beam.Parent=st.cord
            local shine=beam:Clone()
            shine.Color=ColorSequence.new(Color3.fromRGB(255,196,241))
            shine.Attachment0,shine.Attachment1=inner[i],inner[i+1]
            shine.Parent=st.cord
            st.beams[i]={beam,shine}
        end
    end
    st.points,st.inner=points,inner
end
local function streak(st,t,point,origin)
    if t<.61 then return end
    if t>7.8 then
        if #st.history>0 then
            for _,b in st.beams do b[1].Enabled=false b[2].Enabled=false end
            table.clear(st.history)
        end
        return
    end
    local h=st.history
    if #h==0 or t>h[1][1] then
        table.insert(h,1,{t,point-origin})
        while #h>2 and h[#h-1][1]<t-.7 do table.remove(h) end
    end
    local cursor=1
    local accent=window(t,1.72,2.08,5.06,5.36)+window(t,5.39,5.69,7.27,7.53)
    local width=(.047+.071*accent)*st.scale*window(t,.62,.82,7.45,7.69)
    local span=.18+.20*accent+.17*window(t,3.15,3.73,4.96,5.37)
    for i=0,count do
        local atTime=t-i*span/count
        while cursor<#h and h[cursor+1][1]>atTime do cursor+=1 end
        local now,prev=h[cursor],h[cursor+1]
        local pos=now[2]
        if prev then
            -- Time-based cubic interpolation keeps the streak round even
            -- when Studio drops a frame on the fastest part of the turn.
            local dt=now[1]-prev[1]
            local u=(now[1]-atTime)/dt
            local newer,older=h[cursor-1] or now,h[cursor+2] or prev
            local a=(prev[2]-newer[2])*dt/(newer[1]-prev[1])
            local b=(older[2]-now[2])*dt/(now[1]-older[1])
            pos=pos:Lerp(prev[2],ease(u))+u*(1-u)*((1-u)*a-u*b)
        end
        st.points[i+1].WorldPosition=origin+pos
        st.inner[i+1].WorldPosition=origin+pos+Vector3.yAxis*(width*1.12)
        if i>0 then
            local edge,shine=st.beams[i][1],st.beams[i][2]
            edge.Width0=width*(1-(i-1)/count)
            edge.Width1=width*(1-i/count)
            shine.Width0=edge.Width0*.5
            shine.Width1=edge.Width1*.5
        end
    end
end

local cues={{.53,"testFlightWhoosh",1.63},{1.41,"labClick",1.32},{2.08,"pilotWhoosh",1.65},
    {3.46,"testFlightWhoosh",1.3},{4.94,"kickLand",1.14},{5.63,"pilotWhoosh",1.67},
    {6.61,"testFlightWhoosh",1.65},{7.58,"kickLand",1.54},{8.08,"purchase",1.20},
    {8.58,"kickLand",1.25}}
function Pro.start(kit,who)
    local anim=Instance.new("Animation")
    anim.AnimationId=kit.ourClip("YoYoPro")
    local track=who.animator:LoadAnimation(anim)
    anim:Destroy()
    track.Priority=Enum.AnimationPriority.Action
    track.Looped=false
    track:Play(0,1,0)
    local scale=kit.Avatars.standing_height_studs/(5*who.scale)
    local st={track=track,held=true,scale=scale,body=who.model.UpperTorso,hand=who.model.LeftHand,
        toy=makeToy(who.cast,scale),cord=wheel(who.cast,"String",cream,.019*scale,.4,at()),
        limbs={},audio=kit.Audio,nextCue=1,history={},beams={},place=who.place}
    for _,p in who.model:GetChildren() do
        if p:IsA("BasePart") and p~=st.hand and p.Name~="HumanoidRootPart" and p.Transparency<1 then
            table.insert(st.limbs,p)
        end
    end
    st.links={st.cord}
    for i=2,links do
        local part=st.cord:Clone()
        part.Parent=who.cast
        st.links[i]=part
    end
    ribbon(st)
    return st
end

function Pro.step(st,since,shot,steady,winners)
    local t=st.track.TimePosition
    local w=winners[st.place]
    local start,finish,slack=cordPath(st,t,w.spot+w.shift)
    local dir=drawCord(st,start,finish,slack,t)
    -- Tilt the spool so its gap contains the string all the way to the axle.
    local eye=(shot.Position-finish).Unit
    local axis=dir:Cross(eye)
    if axis.Magnitude<.001 then axis=dir:Cross(shot.UpVector) end
    axis=axis.Unit
    local normal=axis:Cross(dir)
    local spin=st.spin
    if st.caught then
        local step=2*math.pi/5
        spin+=ease((t-st.caught)/.12)*(math.round(spin/step)*step-spin)
    end
    local up=Vector3.yAxis
    local right=up:Cross(normal)
    if right.Magnitude<.001 then right=axis end
    right=right.Unit
    st.toy:PivotTo(CFrame.fromMatrix(finish,right,normal:Cross(right),normal)*rot(0,0,spin)*rot(0,math.pi/2,0))
    streak(st,t,finish,w.spot+w.shift)
    while cues[st.nextCue] and cues[st.nextCue][1]<=t do
        local cue=cues[st.nextCue]
        if t-cue[1]<.19 then st.audio.play(cue[2],nil,nil,nil,cue[3]) end
        st.nextCue+=1
    end
end
return Pro
