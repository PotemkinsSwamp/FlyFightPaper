-- ThreeMaps only. Times are relative to the first-place spotlight.
local Robot={firstSound=.46}
local V,cf,rot=Vector3.new,CFrame.new,CFrame.Angles
local drives=ROBOT_DRIVES

-- Each stop leaves residual angular velocity in the sprung aerial. Add
-- responses rather than resetting the last one when the next pose starts.
local function deflection(t)
    local pitch,roll=0,0
    for _,cue in drives do
        local age=t-cue[1]
        if age < -cue[2] then break end
        if age<1.4 then
            local swing
            if age<0 then
                swing=-.51*math.sin(math.pi*(age+cue[2])/cue[2])
            else
                swing=1.36*math.sin(age*19)*math.exp(-age*4.8)
            end
            pitch+=cue[3]*swing
            roll+=cue[4]*swing
        end
    end
    return math.rad(math.clamp(pitch,-29,29)),math.rad(math.clamp(roll,-31,31))
end

local function sole(foot)
    local c,s=foot.CFrame,foot.Size
    return c.Y-.5*(math.abs(c.RightVector.Y)*s.X+math.abs(c.UpVector.Y)*s.Y+math.abs(c.LookVector.Y)*s.Z)
end

local sounds={{.46,"labClick",.95},{.83,"labClick",1.2},{1.19,"tvOn",1.17},
    {1.82,"tvOff",1.35},{2.72,"labClick",1.18},{3.32,"labClick",.94},{4.28,"tvOff",1.28},
    {4.86,"labClick",1.2},{5.16,"labClick",1.37},{5.47,"labClick",1.58},
    {6.53,"kickLand",.91},{7.04,"labClick",1.12},{7.40,"tvOn",1.25},
    {8.64,"purchase",1.25},{9.22,"tvOff",1.18}}

-- The classroom cardboard grain is sized for large buildings. Keep a
-- single local variant for the small stage copies without changing the room.
local materials=game:GetService("MaterialService")
local textureName="Toybox helmet cardboard"
local function surface()
    if materials:FindFirstChild(textureName) then return end
    local paper=materials:FindFirstChild("FFP Cardboard")
    if not paper then return end
    local mat=paper:Clone()
    mat.Name=textureName
    mat.StudsPerTile=1.8
    mat.Parent=materials
end
-- Everything below is built from Roblox parts. Sizes use the avatar's
-- actual head in the small winner copy, before the stage slides to camera.
local function part(parent,name,size,color,pose,mat,shape)
    local p=Instance.new("Part")
    p.Name=name
    p.Anchored=true
    p.CanCollide,p.CanQuery,p.CanTouch,p.CastShadow=false,false,false,false
    p.Material=mat or Enum.Material.Cardboard
    if not mat then p.MaterialVariant=textureName end
    p.Color=color
    p.Size=size
    p.CFrame=pose
    p.Shape=shape or Enum.PartType.Block
    p.Parent=parent
    return p
end
local function drum(parent,name,diameter,width,color,pose,material)
    return part(parent,name,V(width,diameter,diameter),color,pose,material,Enum.PartType.Cylinder)
end

local rgb=Color3.fromRGB
local kraft,light,cut,inside=rgb(255,209,153),rgb(255,226,182),rgb(172,106,51),rgb(103,59,28)
local tape,ink=rgb(255,243,220),rgb(47,28,25)
local red,ruby,gloss=rgb(234,37,42),rgb(144,17,31),rgb(255,72,60)
local metal,bright=rgb(125,126,144),rgb(215,214,220)
local plastic,steel=Enum.Material.SmoothPlastic,Enum.Material.Metal

local function carton(parent,head,unit)
    surface()
    local box=Instance.new("Model")
    box.Name="Cardboard helmet"
    local w=math.max(unit*1.50,head.X*1.24)
    local h=math.max(unit*1.35,head.Y*1.19)
    local d=math.max(unit*1.30,head.Z*1.14)
    local gauge=.044*w
    local front=-d*.5
    local z=front+gauge*.5
    local top=h*.5
    local half=w*.5
    local function panel(name,x,y,depth,a,b,c,color,angle,mat)
        return part(box,name,V(a,b,c),color,cf(x,y,depth)*(angle or CFrame.identity),mat)
    end

    -- Open face, recessed brown corrugation, narrow turned edges.
    local sill=.105*h
    local brow=.235*h
    local faceH=h-sill-brow
    local faceY=(sill-brow)*.5
    local jamb=.093*w
    local window=w-2*jamb
    box.PrimaryPart=panel("Back",0,0,d*.5-gauge*.5,w,h,gauge,cut)
    panel("Crown",0,top-gauge*.63,0,w-gauge*2,gauge,d-gauge*2,inside)
    panel("Brow",0,top-brow*.5,z,w,brow,gauge,kraft)
    panel("Chin",0,-top+sill*.5,z,w,sill,gauge,kraft)
    -- Fold the lower cut edge back inside the carton. The underside stays
    -- open for the neck without showing daylight under the jaw on a bow.
    panel("Chin return",0,-top+gauge*.65,front+gauge+.117*d,w-2*gauge,gauge,.234*d,cut)
    for _,s in {-1,1} do
        panel("Lower tab",s*(half-gauge-.088*w),-top+gauge*.67,0,.176*w,gauge,d*.63,cut)
    end
    for _,sign in {-1,1} do
        local x=sign*(half-jamb*.5)
        panel("Front fold",x,faceY,z,jamb,faceH,gauge,kraft)
        panel("Side",sign*(half-gauge*.5),0,0,gauge,h,d-2*gauge,kraft)
        panel("Fold highlight",sign*(half-.011*w),0,front-.004*w,.015*w,h*.98,.009*w,light)
        panel("Inside edge",sign*(window*.5+.009*w),faceY,front-.004*w,.017*w,faceH,.01*w,cut)
        panel("Ink",sign*.166*w,top-brow*.51,front-.008*w,.087*w,brow*.49,.021*w,ink,rot(0,0,sign*.035),plastic)
        -- Small tabs cross the front corners and continue on the sides.
        panel("Corner tape",sign*(half-.045*w),.022*h,front-.017*w,.101*w,.133*h,.018*w,tape,rot(0,0,sign*.045),plastic)
        panel("Side tape",sign*(half+.007*w),.022*h,front+.17*d,.019*w,.134*h,.35*d,tape,nil,plastic)
        panel("Back seam",sign*(half+.003*w),.08*h,d*.34,.013*w,h*.81,.061*d,light)
        -- Two raised flaps are hinged at the sides. Leave a slot for the socket.
        local a=math.rad(if sign==1 then 8 else 12)
        local flap=.34*w
        local hinge=cf(sign*(half-gauge*.35),top+.006*w,0)*rot(0,0,-sign*a)
        local middle=hinge*cf(-sign*flap*.5,0,0)
        part(box,"Loose flap",V(flap,.027*w,d*.956),light,middle)
        part(box,"Flute",V(flap,.012*w,.012*w),cut,middle*cf(0,-.004*w,-.477*d))
        part(box,"Flap tape",V(flap*.58,.01*w,.148*d),tape,middle*cf(sign*.061*w,.016*w,.17*d),plastic)
        local depth=sign*(d*.5-.114*d)
        panel("Short flap",0,top-.006*w,depth,w*.80,.026*w,d*.20,kraft,rot(sign*.055,0,0))
    end
    for _,edge in {top-brow+.006*w,-top+sill-.006*w} do
        panel("Raw edge",0,edge,front-.005*w,window,.018*w,.012*w,cut)
        for j=-6,6 do
            panel("Flute",j*window/13,edge,front-.012*w,.022*w,.014*w,.006*w,light,rot(0,0,.24))
        end
    end
    panel("Tape",0,top-.058*h,front-.021*w,.157*w,.126*h,.018*w,tape,rot(0,0,-.04),plastic)
    panel("Tape return",0,top+.007*w,front+.072*d,.157*w,.012*w,.153*d,tape,nil,plastic)
    panel("Tape",.016*w,-top+sill*.47,front-.018*w,.237*w,sill*.91,.018*w,tape,rot(0,0,-.029),plastic)
    for _,sign in {-1,1} do
        local function ear(name,x,r,wide,color,mat)
            drum(box,name,w*r,w*wide,color,cf(sign*(half+x*w),0,-.037*d),mat)
        end
        ear("Washer",.023,.386,.064,metal,steel)
        ear("Red cap shadow",.076,.405,.084,ruby,plastic)
        ear("Red cap",.120,.386,.090,red,plastic)
        ear("Molded lip",.165,.347,.017,gloss,plastic)
        ear("Recess",.177,.296,.016,red,plastic)
        ear("Screw",.19,.075,.019,ruby,plastic)
    end
    panel("Rear crease",0,0,d*.5+.004*w,.018*w,h,.01*w,inside)
    panel("Back tape",0,top-.07*h,d*.5+.013*w,.157*w,.14*h,.015*w,tape,nil,plastic)
    local socket=cf(0,top,0)
    local upright=rot(0,0,math.pi/2)
    drum(box,"Socket",.26*w,.074*w,cut,socket*cf(0,.022*w,0)*upright,steel)
    drum(box,"Socket rim",.21*w,.044*w,bright,socket*cf(0,.068*w,0)*upright,steel)
    -- Set a stable pivot at the carton centre instead of the back panel.
    box.PrimaryPart.PivotOffset=box.PrimaryPart.CFrame:Inverse()
    box.Parent=parent
    return box,top+.086*w,w
end

local count=7
local function spring(parent,width,unit)
    local coil=Instance.new("Model")
    coil.Name="Spring antenna"
    local stem=math.min(.81*unit,.54*width)
    local rod,collar={},{}
    for i=1,count do
        rod[i]=drum(coil,"Stem",.074*width,stem/count+.014*unit,metal,CFrame.identity,steel)
        collar[i]=drum(coil,"Rib",.094*width,stem/count*.43,bright,CFrame.identity,steel)
    end
    local ball=part(coil,"Red tip",V(1,1,1)*math.min(.45*unit,.3*width),red,
        CFrame.identity,plastic,Enum.PartType.Ball)
    coil.Parent=parent
    return function(socket,x,z)
        local pos=socket.Position
        for i=1,count do
            -- Bend along the length. The bottom of the coil stays seated.
            local k=.26+1.48*(i-.5)/count
            local basis=socket.Rotation*rot(x*k,0,z*k)
            local step=basis.UpVector*(stem/count)
            local axis=basis*rot(0,0,math.pi/2)
            rod[i].CFrame=axis+(pos+step*.5)
            collar[i].CFrame=axis+(pos+step*.81)
            pos+=step
        end
        ball.CFrame=cf(pos)
    end
end

-- A bent arm must fold in the screen plane. Some avatar bundles put
-- wrists and elbows off-centre. Align their local joint axes once rather
-- than stretching the limbs. Only the disposable podium copy is changed.
local function squareArms(m)
    local function axis(joint,i,basis)
        if joint:IsA("AnimationConstraint") then
            local a=if i==0 then joint.Attachment0 else joint.Attachment1
            a.CFrame=cf(a.Position)*basis
        elseif i==0 then
            joint.C0=cf(joint.C0.Position)*basis
        else
            joint.C1=cf(joint.C1.Position)*basis
        end
    end
    local function along(v)
        if v.Magnitude<.001 then return CFrame.identity end
        return CFrame.fromRotationBetweenVectors(-Vector3.yAxis,v.Unit)
    end
    for _,side in {"Left","Right"} do
        local s=m:FindFirstChild(side.."Shoulder",true)
        local e=m:FindFirstChild(side.."Elbow",true)
        local w=m:FindFirstChild(side.."Wrist",true)
        if not (s and e and w) then continue end
        local upper=along(e.C0.Position-s.C1.Position)
        local lower=along(w.C0.Position-e.C1.Position)
        -- Very short forearms on animal avatars otherwise sit within
        -- the ear caps. Open those elbows and use the outer shoulder.
        local reach=math.abs(s.C0.X)+(e.C0.Position-s.C1.Position).Magnitude
        local short=math.clamp((m.Head.Size.X-reach)/(m.Head.Size.X*.27),0,1)
        local extra=short*.06*m.UpperTorso.Size.X
        if extra>0 then
            local offset=V(if side=="Right" then extra else -extra,0,0)
            if s:IsA("AnimationConstraint") then
                s.Attachment0.CFrame+=offset
            else
                s.C0+=offset
            end
        end
        axis(s,1,upper)
        axis(e,0,upper)
        axis(e,1,lower*rot(.28*short,0,0))
        axis(w,0,lower)
        axis(w,1,along(-w.C1.Position)*rot(.18*short,0,0))
    end
end

-- Only the winner copy is dressed. Preserve brows and small face details.
local function fitHead(model,head)
    for _,item in model:GetChildren() do
        if not item:IsA("Accessory") then continue end
        local handle=item:FindFirstChild("Handle")
        local weld=handle and handle:FindFirstChild("AccessoryWeld")
        local kind=item.AccessoryType.Name
        local onHead=weld and (weld.Part0==head or weld.Part1==head)
        if kind=="Hair" or kind=="Hat" or
            (onHead and kind~="Eyebrow" and kind~="Eyelash" and
            (handle.Size.X>head.Size.X*.91 or handle.Size.Y>head.Size.Y*.62 or handle.Size.Z>head.Size.Z*.69)) then
            for _,piece in item:GetDescendants() do
                if piece:IsA("BasePart") or piece:IsA("Decal") then piece.Transparency=1 end
            end
        end
    end
end

function Robot.start(kit,who)
    squareArms(who.model)
    local anim=Instance.new("Animation")
    anim.AnimationId=kit.ourClip("RobotMode")
    local track=who.animator:LoadAnimation(anim)
    anim:Destroy()
    track.Priority=Enum.AnimationPriority.Action
    track.Looped=false
    track:Play(0,1,0)
    local st={track=track,held=true,model=who.model,place=who.place,top=who.top,
        head=who.model.Head,audio=kit.Audio,cue=1}
    fitHead(st.model,st.head)
    local unit=kit.Avatars.standing_height_studs/(who.scale*5)
    local box,height,width=carton(who.cast,st.head.Size,unit)
    st.box,st.mount,st.flex=box,cf(0,height,0),spring(who.cast,width,unit)
    st.offset=cf(0,.105*height,0)
    return st
end

function Robot.step(st,since,shot,steady,winners)
    local t=st.track.TimePosition
    local w=winners[st.place]
    -- Keep both the collapsed and standing poses on the top book.
    local m=st.model
    local delta=st.top.Y+w.shift.Y-math.min(sole(m.LeftFoot),sole(m.RightFoot))
    if math.abs(delta)>.001 then m:PivotTo(m:GetPivot()+V(0,delta,0)) end
    local x,z=deflection(t)
    local pose=st.head.CFrame*st.offset
    st.box:PivotTo(pose)
    st.flex(pose*st.mount,x,z)
    while sounds[st.cue] and sounds[st.cue][1]<=t do
        local e=sounds[st.cue]
        if t-e[1]<.17 then st.audio.play(e[2],nil,nil,nil,e[3]) end
        st.cue+=1
    end
end

return Robot
