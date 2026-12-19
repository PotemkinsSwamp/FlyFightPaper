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

-- Seconds of the actual body clip. The first pull almost catches, the last
-- binds the string and brings the toy home as the pilot absorbs the catch.
local drop,bind,catch=.53,7.26,7.59
local function length(t)
    local u=math.max(0,t-drop)
    local stretched=math.min(1.90,3.6*u+10*u*u)
    local hit=math.max(0,u-.292)
    local bounce=.10*math.sin(22*hit)*math.exp(-8*hit)
    local tug=window(t,1.25,1.55,1.56,2.02)
    local first=window(t,1.73,2.16,2.97,3.42)
    local double=window(t,5.07,5.61,7.04,7.29)
    local reel=ease((t-bind)/(catch-bind))
    return .59+(stretched-bounce-1.49*tug-.60*first-.73*double)*(1-reel)
end

local down=-Vector3.yAxis

-- A windmill rolls around the extended wrist in a tilted plane. The
-- inward half passes in front of the arm. Carry angular speed through
-- the bottom, slow over the crest, tighten the second turn.
local function mill(t,out,ahead)
    local phase,fade
    if t<3.37 then
        phase=(t-1.97)/1.12
        fade=window(t,1.70,2.14,3.02,3.44)
    else
        local u=(t-5.57)/1.67
        phase=1.72*u+.28*u*u
        fade=window(t,5.14,5.82,7.20,7.51)
    end
    if fade<=0 then return nil end
    -- Feed into the loop tangent at the bottom, with a shallow lead-in.
    phase=math.clamp(phase,-.04,if t<3.37 then 1.07 else 2.06)
    local a=2*math.pi*phase
    a+=.15*math.sin(a)
    local x=math.sin(a)
    local y=-math.cos(a)
    local lateral=(out*.87-ahead*.49).Unit
    local plane=(ahead*.87+out*.49).Unit
    -- A forward cant keeps the string clear of the forearm at the top.
    return (lateral*x+Vector3.yAxis*y+plane*(.42+.15*y)).Unit,fade
end

-- Integrate the free swing in the translating winner frame. The camera
-- slides the whole stage. Never feed that translation into the pendulum.
local function cast(st,t,anchor,out,ahead)
    local grip=(out*.74+ahead*.54+down*.4).Unit
    if t<=drop or t>=catch then
        st.last=t
        st.anchor=anchor
        st.position=nil
        st.velocity=nil
        return if t<=drop then grip else (out*.78+ahead*.62).Unit
    end
    local dt=t-(st.last or t)
    local steps=math.max(1,math.ceil(dt*180))
    local h=dt/steps
    local old=st.anchor or anchor
    local position=st.position or old+grip*length(t-dt)
    local velocity=st.velocity or (down*3.6+out*2.65+ahead*1.3)
    if h>0 then
        for i=1,steps do
            local u=i/steps
            local time=t-dt+i*h
            local centre=old:Lerp(anchor,u)
            local forward=st.out and st.out:Lerp(out,u).Unit or out
            local face=st.ahead and st.ahead:Lerp(ahead,u).Unit or ahead
            local pump=math.exp(-((time-1.39)/.095)^2)
            local sweep=math.exp(-((time-3.43)/.16)^2)
            local force=down*39+forward*(pump*14+sweep*27)
            local drag=if time<1.7 then 1.75 else 1.05
            velocity=(velocity+force*h)*math.exp(-drag*h)
            local dir=(position+velocity*h-centre).Unit
            local minOut=-.11
            if dir:Dot(forward)<minOut then
                dir=(dir+forward*(minOut-dir:Dot(forward))).Unit
            end
            local nextPos=centre+dir*length(time)
            velocity=(nextPos-position)/h
            if velocity.Magnitude>29 then velocity=velocity.Unit*29 end
            position=nextPos
        end
    end
    st.last,st.anchor,st.out,st.ahead=t,anchor,out,ahead
    st.position,st.velocity=position,velocity
    local dir=(position-anchor).Unit
    -- A short bind kills the incoming swing and launches a fresh cast.
    -- Keep its line below the wrist as the hand rolls over.
    local bindPull=window(t,1.16,1.41,1.87,2.14)
    if bindPull>0 then
        local theta=.22+.78*window(t,1.23,1.58,1.58,1.99)
        dir=dir:Lerp(down*math.cos(theta)+(out*.85+ahead*.53)*math.sin(theta),bindPull).Unit
    end
    -- Keep the taut line outside the elbow as the hips overtake the arm.
    local pivot=window(t,3.30,3.67,4.75,5.53)
    if pivot>0 then
        local outside=(out*.78-ahead*.18+down*.64).Unit
        dir=dir:Lerp(outside,.82*pivot).Unit
    end
    local wheel,weight=mill(t,out,ahead)
    if wheel then
        dir=dir:Lerp(wheel,weight).Unit
    end
    if t>7.12 then
        dir=dir:Lerp((down+out*.37+ahead*.29).Unit,ease((t-7.12)/.25)*.62).Unit
    end
    if t<drop+.12 then return grip:Lerp(dir,ease((t-drop)/.12)).Unit end
    return dir:Lerp((out*.78+ahead*.62).Unit,ease((t-bind)/.33)).Unit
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
    local away=cast(st,t,(hand.Position-origin)/scale,out,ahead)
    local margin=Vector3.one*(.032*scale)
    local start,finish
    -- The normal arc clears the hips. Short arms and bulky heads can
    -- require a wider cast, still pivoting from the same hand.
    for _,extra in {0,.055,.125,.23,.39,.6,.9,1.5,3,8} do
        local dir=(away+(ahead*.73+out*.68)*extra).Unit
        local reach=palm(hand,dir)
        start=hand.Position+dir*(reach*.24)
        finish=hand.Position+dir*(length(t)*scale+(.54*reach-.182*scale)*(1-ease((length(t)-.59)/.35)))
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
    return start,finish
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
        toy=makeToy(who.cast,scale),cord=wheel(who.cast,"String",cream,.027*scale,.4,at()),
        limbs={},audio=kit.Audio,nextCue=1,history={},beams={},place=who.place}
    for _,p in who.model:GetChildren() do
        if p:IsA("BasePart") and p~=st.hand and p.Name~="HumanoidRootPart" and p.Transparency<1 then
            table.insert(st.limbs,p)
        end
    end
    st.cord.Material=Enum.Material.Neon
    ribbon(st)
    return st
end

function Pro.step(st,since,shot,steady,winners)
    local t=st.track.TimePosition
    local w=winners[st.place]
    local start,finish=cordPath(st,t,w.spot+w.shift)
    local delta=finish-start
    local dir=delta.Unit
    -- Tilt the spool so its gap contains the string all the way to the axle.
    local eye=(shot.Position-finish).Unit
    local axis=dir:Cross(eye)
    if axis.Magnitude<.001 then axis=dir:Cross(shot.UpVector) end
    axis=axis.Unit
    local normal=axis:Cross(dir)
    st.cord.Size=V(delta.Magnitude,st.cord.Size.Y,st.cord.Size.Z)
    st.cord.CFrame=CFrame.fromMatrix(start+delta*.5,dir,axis,normal)
    local rolling=math.clamp((t-drop)/(catch-drop),0,1)
    local spin=math.pi*2*(17*rolling+3*(rolling-rolling*rolling)+2*ease((t-bind)/(catch-bind)))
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
