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

local Pro={firstSound=1.19}
local function ease(t)
    t=math.clamp(t,0,1)
    return t*t*(3-2*t)
end

-- Normalized five-stud space, relative to the sliding stage, not the camera.
-- The spool pays out under gravity. Let it sleep at full extension, then
-- wind the line back onto the axle after the player's upward wrist snap.
local drop,bind,catch=1.16,6.99,7.33
local function length(t)
    local u=math.max(0,t-drop)
    local stretched=math.min(1.87,2.4*u+6.8*u*u)
    local hit=math.max(0,u-.377)
    local bounce=.134*math.sin(17*hit)*math.exp(-6*hit)
    -- The first wrist flick reels in most of the cord. The hand tops out
    -- at 2.91 s, then yields as the spool crests two frames later.
    local pull=ease((t-2.67)/.30)
    local fall=math.clamp((t-2.97)/.52,0,1)
    local tug=pull*(1-fall*fall)
    local reel=ease((t-bind)/(catch-bind))
    return .59+(stretched-bounce-1.46*tug)*(1-reel)
end

local down=-Vector3.yAxis
local function cast(st,t,anchor,out,ahead)
    local grip=(out*.74+ahead*.54+down*.4).Unit
    if t<=drop or t>=catch then
        st.last=t
        st.anchor=anchor
        st.position=nil
        return if t<=drop then grip else (out*.78+ahead*.62).Unit
    end
    local dt=t-(st.last or t)
    local steps=math.max(1,math.ceil(dt*180))
    local h=dt/steps
    local old=st.anchor or anchor
    local position=st.position or old+(down*.94+out*.32+ahead*.12).Unit*length(t-dt)
    local velocity=st.velocity or (down*2.4+out*2.65+ahead*1.3)
    -- Carry velocity through the throw. Only the radial component is
    -- constrained by the cord. The wrist leads, then brakes before the toy.
    if h>0 then
        for i=1,steps do
            local time=t-dt+i*h
            local centre=old:Lerp(anchor,i/steps)
            local forward=st.out and st.out:Lerp(out,i/steps).Unit or out
            local force=down*34
            local pump=math.exp(-((time-2.82)/.11)^2)
            local sweep=math.exp(-((time-4.28)/.19)^2)
            force+=forward*(pump*10+sweep*21)
            local drag=if time<2.55 then 2.24 elseif time<6.1 then .77 else 1.91
            velocity=(velocity+force*h)*math.exp(-drag*h)
            local predicted=position+velocity*h-centre
            local dir=predicted.Unit
            -- Don't let a returning swing go behind the elbow. Turn the
            -- tension outward before the safety check against the avatar.
            local minimum=if time<3.5 then -.19 else -.10
            if dir:Dot(forward)<minimum then
                dir=(dir+forward*(minimum-dir:Dot(forward))).Unit
            end
            local nextPos=centre+dir*length(time)
            velocity=(nextPos-position)/h
            if velocity.Magnitude>24 then velocity=velocity.Unit*24 end
            position=nextPos
        end
    end
    st.last,st.anchor,st.out,st.position,st.velocity=t,anchor,out,position,velocity
    local dir=(position-anchor).Unit
    if t<drop+.15 then return grip:Lerp(dir,ease((t-drop)/.15)).Unit end
    return dir:Lerp((out*.78+ahead*.62).Unit,ease((t-7.04)/.29)).Unit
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
    local away=cast(st,t,(hand.Position-origin)/scale,out,body.LookVector)
    local margin=Vector3.one*(.032*scale)
    local start,finish
    -- The normal arc clears the hips. Short arms and bulky heads can
    -- require a wider cast, still pivoting from the same hand.
    for _,extra in {0,.18,.42,.8,1.5,3,8} do
        local dir=(away+out*extra).Unit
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
local count=22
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
    if t<3.6 then return end
    if t>7.5 then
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
    local width=.105*st.scale*ease((t-3.6)/.55)*ease((7.22-t)/.55)
    for i=0,count do
        local atTime=t-i*.68/count
        while cursor<#h and h[cursor+1][1]>atTime do cursor+=1 end
        local now,prev=h[cursor],h[cursor+1]
        local pos=if prev then now[2]:Lerp(prev[2],(now[1]-atTime)/(now[1]-prev[1])) else now[2]
        st.points[i+1].WorldPosition=origin+pos
        st.inner[i+1].WorldPosition=origin+pos+Vector3.yAxis*(st.scale*.125)
        if i>0 then
            local edge,shine=st.beams[i][1],st.beams[i][2]
            edge.Width0=width*(1-(i-1)/count)
            edge.Width1=width*(1-i/count)
            shine.Width0=edge.Width0*.5
            shine.Width1=edge.Width1*.5
        end
    end
end

local cues={{1.19,"testFlightWhoosh",1.4},{2.84,"labClick",1.2},{4.25,"pilotWhoosh",1.14},
    {5.67,"testFlightWhoosh",1.32},{7.32,"kickLand",1.5},{7.79,"purchase",1.24}}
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
    local spin=math.pi*2*(15*rolling+2.5*(rolling-rolling*rolling)+2*ease((t-bind)/(catch-bind)))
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
