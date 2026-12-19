-- The axle is local Z. All offsets are in the reference five-stud pilot's space.
local V, at, rot=Vector3.new, CFrame.new, CFrame.Angles
local cream=Color3.fromRGB(229,203,163)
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

local Pro={firstSound=.61}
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
local maxLine=2.28
local gripRadius=.47
-- Each wrist cast has a separate downswing. Getting back to the hand
-- always ends the current throw, even if the next release is much later.
local casts={
    {release=.61,tug=1.31,rate=6.35},
    {release=2.46,tug=5.32,rate=6.25},
    {release=6.40,tug=7.19,rate=6.65},
}

local function swing(st,t,anchor,out,held)
    local last=st.last or t
    local dt=t-last
    local old=st.anchor or anchor
    if not st.last or dt<0 then
        st.cast=1
        st.heldToy=true
        st.spin=0
        st.velocity=Vector3.zero
    end
    local beat=casts[st.cast]
    if dt>0 and beat and t>=beat.release then
        local steps=math.ceil(dt*180)
        local h=dt/steps
        local handSpeed=(anchor-old)/dt
        for i=1,steps do
            local u=i/steps
            local time=last+u*dt
            if time<beat.release then continue end
            local hand=old:Lerp(anchor,u)
            local side=(st.out or out):Lerp(out,u).Unit
            if st.heldToy then
                -- Start from the hand, with the velocity of this throw.
                -- No stored bounce, spin or string payout from the last one.
                local palmDir=(st.palm or held):Lerp(held,u).Unit
                st.position=hand+palmDir*gripRadius
                local speed=math.clamp(handSpeed:Dot(down),0,10)
                st.velocity=down*(2.7+.38*speed)+side*.57+handSpeed*.10
                st.feed,st.paid,st.omega,st.spin=1.4,gripRadius,0,0
                st.heldToy,st.pulling,st.reel=false,false,0
            end
            local pos=st.position
            local delta=pos-hand
            local dir=delta.Unit
            local lift=math.clamp(-handSpeed:Dot(dir),0,8)
            if not st.pulling and time>=beat.tug and (lift>.45 or time>beat.tug+.085) then
                st.pulling=true
                st.reel=0
                st.velocity-=dir*(1.8+.38*lift)
            end
            local v=st.velocity
            local spring=math.exp(-((time-3.47)/.17)^2)
            v=(v+(down*30+side*spring*22)*h)*math.exp(-1.10*h)
            if st.pulling then
                -- Engage the spinning axle. Take up slack before the next
                -- pull reaches the spool. Modulate winding with hand speed.
                local rate=beat.rate+lift*.22+math.min(1,st.omega/18)*.42
                st.reel+=(rate-st.reel)*(1-math.exp(-h*23))
                st.paid=math.max(gripRadius,st.paid-st.reel*h)
                -- Friction at the pads damps sideways travel into the palm.
                local drift=v-handSpeed
                local drag=5+12*ease((1.92-st.paid)/1.36)
                v-=(drift-dir*drift:Dot(dir))*(1-math.exp(-drag*h))
            end
            local nextPos=pos+v*h
            local offset=nextPos-hand
            -- Guide against the outside of the arm as it turns. Remove
            -- inward speed at contact instead of flipping the toy across it.
            local sweep=window(time,3.14,3.71,4.72,5.38)
            local wall=math.max(.04,offset.Magnitude*(sweep*.64-.05))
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
            st.position=nextPos
            st.velocity=if v.Magnitude>24 then v.Unit*24 else v
            st.spin+=st.omega*h
            if st.pulling and st.paid<=gripRadius+.01 then
                st.heldToy=true
                st.cast+=1
                st.velocity=Vector3.zero
                st.bend=Vector3.zero
                st.audio.play("labClick",nil,nil,nil,1.08)
                break
            end
        end
    end
    st.last,st.anchor,st.out,st.palm=t,anchor,out,held
    if st.heldToy then return held,gripRadius,0,1 end
    local delta=st.position-anchor
    local distance=math.max(gripRadius,delta.Magnitude)
    local dir=if delta.Magnitude>.0001 then delta.Unit else held
    -- The winding axle rolls into the palm as the elbow gives. Blend
    -- only the last part of the return, then lock the toy to the hand.
    local contact=1-ease((distance-gripRadius)/(if st.pulling then 1.38 else .55))
    local rim=.28+.41*st.hand.Size.Y/st.scale
    local target=delta:Lerp(held*rim,contact)
    return target.Unit,math.max(rim,target.Magnitude),math.max(0,st.paid-distance)*(1-contact),contact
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
    local grip=hand.CFrame*rot(-.33,0,0)
    local away,radius,slack,contact=swing(st,t,(hand.Position-origin)/scale,out,-grip.UpVector)
    local inHand=grip*at(0,-(.28*scale+.41*hand.Size.Y),0)*rot(0,0,math.pi/2)
    if st.heldToy then return hand.Position,inHand.Position,0,1,inHand end
    local margin=Vector3.one*(.032*scale)
    local start,finish
    -- The normal arc clears the hips. Short arms and bulky heads can
    -- require a wider cast, still pivoting from the same hand.
    for _,extra in {0,.055,.125,.23,.39,.6,.9,1.5,3,8} do
        local dir=(away+(ahead*.73+out*.68)*extra).Unit
        local reach=palm(hand,dir)
        start=hand.Position+dir*(reach*.24)
        finish=hand.Position+dir*(radius*scale)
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
    return start,finish,slack,contact,inHand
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
    local sag=math.min(.205*scale,math.sqrt(.375*extra*length))
    local wind=down-st.velocity*.085-st.body.CFrame.RightVector*.4
    local bend=wind-dir*wind:Dot(dir)
    local dt=math.max(0,t-(st.lineTime or t))
    st.lineTime=t
    bend=bend/math.max(.48,bend.Magnitude)*sag
    local residual=st.bend or Vector3.zero
    bend=residual:Lerp(bend,1-math.exp(-30*dt))
    bend-=dir*bend:Dot(dir)
    if st.heldToy then bend=Vector3.zero end
    -- A bowed string needs its own clearance check. A tight line was
    -- already tested against each limb before computing this bend.
    if bend.Magnitude>.001 then
        local margin=Vector3.one*(.032*scale)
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
    if t<2.9 then return end
    if t>5.4 then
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
    local accent=window(t,3.12,3.65,4.83,5.32)
    local width=.085*accent*st.scale
    local span=.28+.20*accent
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

local cues={{.61,"testFlightWhoosh",1.72},{2.46,"testFlightWhoosh",1.67},
    {3.51,"pilotWhoosh",1.25},{6.40,"testFlightWhoosh",1.74},{8.21,"purchase",1.16}}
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
        toy=makeToy(who.cast,scale),cord=wheel(who.cast,"String",cream,.027*scale,.4,at()),
        limbs={},audio=kit.Audio,nextCue=1,history={},beams={},place=who.place}
    for _,p in who.model:GetChildren() do
        if p:IsA("BasePart") and p~=st.hand and p.Name~="HumanoidRootPart" and p.Transparency<1 then
            table.insert(st.limbs,p)
        end
    end
    st.cord.Material=Enum.Material.Neon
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
    local start,finish,slack,contact,inHand=cordPath(st,t,w.spot+w.shift)
    if st.wasHeld~=st.heldToy then
        st.wasHeld=st.heldToy
        for _,p in st.links do p.Transparency=if st.heldToy then 1 else 0 end
    end
    local dir=drawCord(st,start,finish,slack,t)
    -- Tilt the spool so its gap contains the string all the way to the axle.
    local eye=(shot.Position-finish).Unit
    local axis=dir:Cross(eye)
    if axis.Magnitude<.001 then axis=dir:Cross(shot.UpVector) end
    axis=axis.Unit
    local normal=axis:Cross(dir)
    local spin=st.spin
    local up=Vector3.yAxis
    local right=up:Cross(normal)
    if right.Magnitude<.001 then right=axis end
    right=right.Unit
    local free=CFrame.fromMatrix(finish,right,normal:Cross(right),normal)*rot(0,0,spin)
    local pose=if st.heldToy then inHand else free.Rotation:Lerp(inHand.Rotation,contact)+finish
    st.toy:PivotTo(pose*rot(0,math.pi/2,0))
    streak(st,t,finish,w.spot+w.shift)
    while cues[st.nextCue] and cues[st.nextCue][1]<=t do
        local cue=cues[st.nextCue]
        if t-cue[1]<.19 then st.audio.play(cue[2],nil,nil,nil,cue[3]) end
        st.nextCue+=1
    end
end
return Pro
