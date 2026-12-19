-- First-place podium, seconds from the spotlight. The box, spring and
-- screen contact share one clock, including on a slow frame.
local Jack={firstSound=.20,leave=7.30,hides=4.43}
local run=game:GetService("RunService")
local root=game.ReplicatedStorage.FlyFightPaper
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local pop,hit=4.15,4.56
local function ease(t,a,b)
    local x=math.clamp((t-a)/(b-a),0,1)
    return x*x*(3-2*x)
end
local function bounce(t,k,d)
    return if t<0 then 0 else math.sin(k*t)*math.exp(-t*d)
end
local notes={1,1,1.122,1.26,1.335,1.26,1.122,1,1.122,1.26,1}
local times={.20,.57,.94,1.28,1.60,1.86,2.09,2.30,2.49,2.66,2.82}
local foley={{3,"labClick",.83},{pop,"gumSnap",1.26},{pop+.035,"old_crayon",1.10},
    {hit,"flickSmack",1.07},{hit+.005,"gumPop",1.6},{hit+.43,"flickFall",1.23}}
local function sounds(st,t)
    local audio=st.kit.Audio
    while times[st.note] and times[st.note]<=t do
        local i=st.note
        if t-times[i]<.12 then
            audio.hush(st.music)
            local chime=audio.play("purchase",nil,nil,st.music,notes[i]*1.35)
            if chime then chime.Volume*=.64 end
            if i%2==1 then audio.play("labClick",nil,nil,st.foley,1+i*.04) end
        end
        st.note+=1
    end
    while foley[st.fx] and foley[st.fx][1]<=t do
        local cue=foley[st.fx]
        if st.fx==1 then audio.hush(st.music) end
        if t-cue[1]<.18 then audio.play(cue[2],nil,nil,st.foley,cue[3]) end
        st.fx+=1
    end
end

-- Both arm targets are on the same moving frames as the real knob and case.
local function aim(t)
    return ease(t,3.76,4.098)-ease(t,5.08,5.65)
end
local function hold(st,chest,t)
    local s=st.size
    local u=math.clamp(t/3,0,1)
    local spin=2*pi*(2.4*u+2.6*u*u)
    local listen=ease(t,3.13,3.60)-ease(t,3.73,4.03)
    local kick=ease(t,pop,pop+.15)-ease(t,4.46,4.99)
    local drop=ease(t,4.96,5.56)
    local pulse=math.sin(spin)*.032
    local frame=st.model.HumanoidRootPart.CFrame.Rotation+chest.Position
    local pitch=aim(t)
    local box=frame*C(s*(.028+.17*listen-.14*kick-.49*drop),
        s*(-.084+pulse+.285*listen+.16*pitch-.17*drop),
        -st.chest.Size.Z*.41-s*(.52+.17*listen+.24*pitch-.09*kick))
        *R(.045+.11*listen-.14*drop,-.29+.22*listen+.32*kick,-pulse-.12*listen+.24*drop)
    if st.eye and pitch>0 then
        -- The lid normal is the launch axis. Raise the hinge away from
        -- the pilot's chin and turn the open side toward the audience.
        local eye=st.model.HumanoidRootPart.Position+st.eye
        local aimed=CFrame.lookAt(box.Position,eye)*R(-pi/2,0,0)
        box=box:Lerp(aimed,pitch)
    end
    local crank=box*C(-.6*s,.017*s,0)*R(spin,0,0)
    return box,crank
end
local function grip(st)
    local chest=st.at(st.chest)
    local box,crank=hold(st,chest,st.track.TimePosition)
    local s=st.size
    for _,a in st.arms do
        local side=a.sign
        local tip=aim(st.track.TimePosition)
        local target=if side<0 then crank*V(-.209*s,-.235*s,.061*s)
            else box*V((.412+.065*tip)*s,(-.362+.257*tip)*s,(-.205-.16*tip)*s)
        local pole=chest*V(side*1.8*s,-1.4*s,-.35*s)
        st.kit.bendArm(st.joints,st.at,a.upper,a.lower,a.hand,target,pole,1)
    end
end

local function group(parent,template,s)
    local pieces={}
    for _,src in template:GetChildren() do
        local p=src:Clone()
        p.Size*=s
        p.Parent=parent
        table.insert(pieces,{p,src.CFrame.Rotation+src.Position*s})
    end
    return pieces
end
local function place(parts,cf)
    for _,item in parts do item[1].CFrame=cf*item[2] end
end

local function piece(parent,n,color,size)
    local p=Instance.new("Part")
    p.Name=n
    p.Anchored=true
    p.CanCollide,p.CanQuery,p.CanTouch,p.CastShadow=false,false,false,false
    p.Size=size
    p.Color=color
    p.Material=Enum.Material.SmoothPlastic
    p.Transparency=1
    p.Parent=parent
    return p
end
local function coil(st,base,tip)
    -- Straight helical spring. Both ends stay pinned as the coil stretches.
    local s=st.size
    local a,b=base.Position,tip.Position
    local p=a
    local tangent=(b-a).Unit
    local radial=base.RightVector:Cross(tangent).Unit
    local x=tangent:Cross(radial)
    for i,wire in st.wires do
        local f=i/#st.wires
        local angle=f*8*pi
        local r=.138*s*math.min(f*12,1,(1-f)*12)
        local q=a:Lerp(b,f)+(math.cos(angle)*x+math.sin(angle)*radial)*r
        local axis=q-p
        local len=axis.Magnitude
        if len>.0001 then
            local width=.052*s
            wire.Size=V(len+.019*s,width,width)
            wire.CFrame=CFrame.lookAt((p+q)*.5,q)*R(0,pi/2,0)
            wire.Transparency=0
        end
        p=q
    end
end

local function burst(st,box,t,shift)
    if t<0 or st.done then return end
    st.origin=st.origin or (box.Position-shift)
    for i,p in st.paper do
        local a=i*2.4
        local q=t-.009*(i%5)
        if q>0 then
            local v=V(math.sin(a)*(1.7+i%4*.42),3.8+(i%6)*.56,math.cos(a)*2)
            p.CFrame=C(st.origin+shift+(v*q+V(0,.38-5.1*q*q,0))*st.size)*R(a+q*9,7*q,i+4*q)
            p.Transparency=ease(q,.69,1.12)
        end
    end
    if t>1.19 then st.done=true end
end

local function puppet(st,box,shot,t,fov,shift)
    local s=st.size
    local spring=t-pop
    local open=ease(spring,0,.10)
    local angle=open*2.25+.42*bounce(spring-.10,24,7)
    place(st.lid,box*C(0,s*.446,s*.42)*R(angle,0,0))
    if spring<.048 then return end
    local rise=ease(spring,.048,.15)
    local travel=ease(spring,.093,hit-pop-.032)
    local retract=ease(t,hit+.065,hit+.405)
    local punch=travel*(1-retract)
    local r=st.head
    local scale=.86*s*math.max(.035,rise)
    local rock=bounce(t-hit-.404,18,5)
    local pitched=aim(t)
    local along=(.23+rise*(1.67-.89*pitched)+.24*rock)*s
    local origin=box.Position+box.UpVector*along
    -- Use the pre-impact eye even after the camera is knocked away. Store
    -- it in the winner's frame because the whole stage moves with the lens.
    local distance=math.max(.55*s+.53,.41*s/math.tan(math.rad(fov*.5)))
    if t<=hit or not st.lens then
        st.lens=shot-shift
    end
    local lens=st.lens+shift
    local endPoint=lens.Position-box.UpVector*distance
    local center=origin:Lerp(endPoint,punch)
    local facing=lens.Rotation*R(.025+.12*rock,pi,-.085+.18*rock)
    local at=facing+center
    r.Transparency=0
    r.Size=V(.987,1.546,1)*scale
    r.CFrame=at
    coil(st,box*C(0,s*.315,0),at*C(0,-.678*scale,.13*scale))
    burst(st,box,spring-.075,shift)
end

function Jack.start(kit,who)
    local anim=Instance.new("Animation")
    anim.AnimationId=kit.ourClip("JackAttack")
    local track=who.animator:LoadAnimation(anim)
    anim:Destroy()
    track.Priority=Enum.AnimationPriority.Action
    track.Looped=false
    track:Play(0,1,0)
    local m=who.model
    local joints,at=kit.rig(m)
    local unit=kit.Avatars.standing_height_studs/(5*who.scale)
    local arms={}
    for side,sign in {Left=-1,Right=1} do
        local upper,lower,hand=m[side.."UpperArm"],m[side.."LowerArm"],m[side.."Hand"]
        local a,b,c=joints[upper],joints[lower],joints[hand]
        if a and b and c then
            local reach=(a.c1.Position-b.c0.Position).Magnitude+(b.c1.Position-c.c0.Position).Magnitude+c.c1.Position.Magnitude
            unit=math.min(unit,reach*.57)
            table.insert(arms,{upper=upper,lower=lower,hand=hand,sign=sign})
        end
    end
    local s=unit*1.48
    local toy=Instance.new("Model")
    toy.Name="Jack Attack"
    local head=script.ClownHead:Clone()
    head.Transparency=1
    head.Parent=toy
    local st={kit=kit,track=track,held=true,model=m,at=at,joints=joints,arms=arms,chest=m.UpperTorso,
        music={},foley={},note=1,fx=1,size=s,head=head,quiet=root:GetAttribute("ReducedShake"),
        case=group(toy,script.Case,s),lid=group(toy,script.Lid,s),crank=group(toy,script.Crank,s),
        wires={},paper={}}
    for i=1,56 do
        local wire=piece(toy,"Coil",Color3.fromRGB(198,210,226),V(.1,.06,.06))
        wire.Shape=Enum.PartType.Cylinder
        wire.Material=Enum.Material.Metal
        wire.Reflectance=.18
        table.insert(st.wires,wire)
    end
    local colors={0xffc51d,0xf32c35,0x1f80ff,0xffe044}
    for i=1,24 do
        table.insert(st.paper,piece(toy,"Confetti",Color3.fromHex(string.format("%06x",colors[1+i%4])),V(.067,.164,.009)*s))
    end
    toy.Parent=who.cast
    st.connection=run.PreSimulation:Connect(function()
        if m.Parent then grip(st) end
    end)
    return st
end

function Jack.step(st,since,shot,steady,winners,fov)
    local w=winners[1]
    -- Convert the miniature back to the room once, before leaning over.
    -- Otherwise the camera would chase the head through the recoil.
    if not st.focus and since>=0 then
        local center=st.chest.Position:Lerp(st.model.Head.Position,.28)
        st.focus=w.spot+(center-w.spot-w.shift)*w.scale
    end
    if since<=hit or not st.eye then
        st.eye=shot.Position-st.model.HumanoidRootPart.Position
    end
    local box,crank=hold(st,st.chest.CFrame,st.track.TimePosition)
    place(st.case,box)
    place(st.crank,crank)
    puppet(st,box,shot,since,fov or 50,w.shift)
    sounds(st,since)
end
function Jack.camera(st,steady,t,h)
    local age=t-hit
    if age<=0 then return steady end
    local fall=ease(age,.056,.449)
    local factor=if st.quiet then .26 else 1
    local wallop=if st.quiet then 0 else bounce(age,25,9)
    local settle=if st.quiet then 0 else bounce(age-.43,24,8)
    local down=fall-.24*settle
    local roll=.30*fall+.13*wallop+.088*settle
    local fallen=steady*C(.075*down*h,-1.04*down*h,(.37*wallop+.14*down)*h)
    if st.focus then
        -- The lab and town use different shot heights. Keep the book stack
        -- below the tilted lens and the clown inside the high side of frame.
        local look=CFrame.lookAt(fallen.Position,st.focus-V(0,.20*h,0))
        fallen=fallen:Lerp(look,fall)
    end
    return fallen*R(.09*wallop-.022*settle,0,roll*factor)
end
function Jack.fov(st,t)
    -- A modest push keeps both side books in play until the hit.
    return 50-5*(ease(t,.68,2.69)-ease(t,4.62,5.16))
end
function Jack.covered(st,t)
    return t>4.37
end
function Jack.stop(st)
    st.connection:Disconnect()
    st.kit.Audio.hush(st.music)
    st.kit.Audio.hush(st.foley)
end
return Jack
