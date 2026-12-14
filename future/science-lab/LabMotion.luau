-- The art lives in the LabHamster model. All joint animation is local.
local Motion={}
local V,CF,angles=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,clamp=math.sin,math.cos,math.clamp
local Y=Vector3.yAxis
local function ease(v)
    v=clamp(v,0,1)
    return v*v*(3-2*v)
end
local function aimDown(a,b,side)
    local up=(a-b).Unit
    local right=side-up*side:Dot(up)
    if right.Magnitude<.01 then right=up:Cross(Vector3.zAxis) end
    return CFrame.fromMatrix(a,right.Unit,up)
end
-- Fold each elbow back and each knee forward. The paw is the endpoint.
local function limb(bones,side,hind,start,goal,plane,rot)
    local key=side<0 and "L" or "R"
    local u,l,f="Arm","Forearm","Paw"
    if hind then u,l,f="Thigh","Shin","Foot" end
    local v=goal-start
    local d=clamp(v.Magnitude,.75,14.8)
    local axis=v.Magnitude>.01 and v.Unit or -Y
    local pole=plane:VectorToWorldSpace(V(side*.48,.08,hind and -1 or 1))
    local bend=pole-pole:Dot(axis)*axis
    if bend.Magnitude<.01 then bend=plane.RightVector end
    local half=(d*.5)
    local joint=start+axis*half+bend.Unit*math.sqrt(math.max(.1,7.45^2-half^2))
    local endPos=start+axis*d
    bones[u..key]=aimDown(start,joint,plane.RightVector)
    bones[l..key]=aimDown(joint,endPos,plane.RightVector)
    bones[f..key]=CF(endPos)*rot
end
local function step(cycle,amount)
    local t=cycle%1
    -- A planted foot moves backward relative to the body, then lifts to pass.
    local swing=clamp((t-.38)/.62,0,1)
    local along=t<.38 and (t/.38-.5) or .5-ease(swing)
    return V(0,4.7*sin(math.pi*swing)^2,along*10.6)*amount,
        amount*(.64*sin(2*math.pi*swing)-.14)
end
function Motion.new(template)
    local pet=template:Clone()
    pet.Name="Class gerbil"
    local joints={}
    for _,part in pet:GetChildren() do
        local m=part:FindFirstChild("Joint")
        if m then joints[part.Name]={joint=m,base=m.C0:Inverse(),parent=m.Part0.Name} end
    end
    local eyes={}
    for _,k in {"EyeL","EyeR"} do
        for _,part in pet:GetChildren() do
            local w=part:FindFirstChild("Mount")
            if w and w.Part0.Name==k then table.insert(eyes,{part,part.Size,w,w.C0}) end
        end
    end
    local root=pet.Root
    local b={}
    -- Only the neck follows a passing plane. Do not rotate the whole body on the rim.
    local tracking,vertical,interest,lastScan,lastFrame=0,0,nil,0,0
    local wasClosed=false
    local function pose(cf,now,seg,distance,clock,swat,rail,mood)
        local age=clock-seg.start
        local edge=math.min(age,seg.finish-clock)
        local walk=seg.mode=="Crawl" and ease(edge/.8) or (seg.mode=="Dive" or seg.mode=="Return") and ease(edge/.3) or 0
        local peek=rail and ease((edge-.34)/.46) or 0
        local curl=seg.mode=="Rest" and ease(edge/.85) or 0
        local focus=swat and swat.weight or 0
        local reach=swat and swat.reach or 0
        local grip=swat and swat.grip or 0
        walk*=1-focus
        local cycle=distance/28
        local stride=cycle*math.pi*2
        local air=(.5+.5*sin(stride-.6))*walk
        local sniff=sin(2.32*now)
        local swivel=.66*sin(.85*now)+.18*sin(now*1.77)
        local stem=cf
        local pitchAdjust=-.38*peek
        -- A short, bounded flinch. Automatic fire never restarts it each frame.
        local ageHit=mood and clock-mood.X or 9
        local mad=ease(ageHit/.09)*(1-ease((ageHit-.84)/.54))
        local shake=mad*sin(28*ageHit)*(1-ease((ageHit-.24)/.38))*(1-focus)
        local tantrum=mad*(mood and mood.Y>=2 and 1 or 0)*(1-focus)*math.max(peek,curl)
        local look=swivel*(peek+.61*curl)
        local nod=.072*sin(3.7*now)-.26*curl*ease((sin(now*.99)-.47)/.42)
        local dt=clamp(now-lastFrame,0,.1)
        lastFrame=now
        if peek>0 and (now-lastScan>.1 or now<lastScan) then
            lastScan=now
            interest=nil
            local planes=workspace:FindFirstChild("Planes")
            local best=155
            for _,plane in planes and planes:GetChildren() or {} do
                local part=plane:FindFirstChild("Root")
                if part and plane:GetAttribute("State")=="FLYING" and part.Position.Y>145 then
                    local dist=(part.Position-cf.Position).Magnitude
                    if dist<best then interest,best=part,dist end
                end
            end
        end
        local targetYaw,targetPitch=0,0
        if peek>0 and interest and interest.Parent then
            local diff=interest.Position+interest.AssemblyLinearVelocity*.14-cf.Position
            local forward=V(cf.LookVector.X,0,cf.LookVector.Z).Unit
            targetYaw=clamp(math.atan2(-diff:Dot(cf.RightVector),diff:Dot(forward)),-1,1)-look
            targetPitch=clamp(math.atan2(diff.Y-10,math.max(4,diff.Magnitude)),-.32,.48)
        end
        tracking+=(targetYaw-tracking)*(1-math.exp(-dt*9))
        vertical+=(targetPitch-vertical)*(1-math.exp(-dt*9))
        look+=tracking*peek
        nod+=vertical*peek*(1-focus)
        if swat then
            stem=cf:Lerp(swat.frame,focus)
            look*=1-focus
            pitchAdjust+=(swat.pitch-pitchAdjust)*focus
        end
        look+=.49*shake
        nod+=mad*(-.17+.073*sin(22*ageHit))
        b.Root=stem
        b.Hips=stem*CF(0,air*1.48,6)*angles(-.12*walk*cos(stride),.07*walk*sin(stride),0)
        b.Chest=stem*CF(0,.31*sniff+1.28*walk*(.5+.5*sin(stride+.72)),0)
            *angles(.078*walk*sin(stride)+.05*curl,look*.16,.046*walk*cos(stride))
        b.Head=b.Chest*CF(0,3.9,-8)*angles(pitchAdjust+nod-.07*walk*sin(stride),0,0)
            *angles(0,look,.09*sin(now*1.37)*(peek+curl))
        b.Tail=b.Hips*CF(0,0,10.4)*angles(.17*sin(now*5),.42*sin(now*8.7),0)
        b.Snout=b.Head*CF(0,-1+.12*sin(16*now),-11.45-.14*sin(now*17))
        b.Jaw=b.Head*CF(0,-3.3-.26*(1+sin(7.2*now))-.62*focus+.85*mad,-10+.87*mad)
        for _,s in {-1,1} do
            local key=s<0 and "L" or "R"
            local flick=ease((sin(4.3*now+s)-.65)*3)*.33
            b["Ear"..key]=b.Head*CF(s*8.2,6.1,-1.2)*angles(flick-.38*focus-.69*mad,-s*.24,-s*(.14+.09*sniff+.32*mad))
            b["Brow"..key]=b.Head*CF(s*5.35,4.16-1.69*mad,-9-2.91*mad)*angles(0,0,s*(.09+.4*mad))
            b["Eye"..key]=b.Head*CF(s*5.47,1.2,-10.23)
            local stagger=s<0 and 0 or .16
            local delta,flex=step(cycle+stagger+.45,walk)
            local foot=stem:PointToWorldSpace(V(s*7,-11.1,8)+delta)
            local sole=stem.Rotation*angles(flex,0,0)
            if rail then
                local pin=peek*(1-focus*ease(reach*1.6))
                foot=foot:Lerp(rail:PointToWorldSpace(V(s*8.75,5.27,28.25)),pin)
                sole=sole:Lerp(rail.Rotation*angles(0,.27*s,0),pin)
            end
            local haunch=b.Hips:PointToWorldSpace(V(s*7.55,-.8,2))
            limb(b,s,true,haunch,foot,stem,sole)
            b["HindDigits"..key]=b["Foot"..key]*CF(0,0,-2.3)*angles(-.82*peek*(1-focus)-.33*flex,0,0)
            local stepAt,bend=step(cycle+stagger,walk)
            local seated=peek*(1-focus)
            local shoulder=b.Chest:PointToWorldSpace(V(s*(7.55+seated),-.8-1.65*seated,-5.7+1.3*seated))
            local front=stem:PointToWorldSpace(V(s*7,-11.1,-9)+stepAt)
            local paw=stem.Rotation*angles(bend,0,0)
            if rail then
                front=front:Lerp(rail:PointToWorldSpace(V(s*14.65,5.27,25.82)),peek)
                paw=paw:Lerp(rail.Rotation*angles(0,s*.52,0),peek)
            end
            if curl>0 then
                local groom=ease((sin(now*.99)-.46)/.36)*curl
                front=front:Lerp(b.Head:PointToWorldSpace(V(s*2.35,-6.15+.6*sin(now*13),-10)),groom)
                paw=paw:Lerp(stem.Rotation*angles(.85,0,0),groom)
            end
            if tantrum>0 then
                -- Mock swipes are only a gesture, with no catch or damage.
                local lead=mood.Z==s and 0 or .28
                local phase=clamp((ageHit-.22-lead)/.55,0,1)
                local wave=math.sin(math.pi*phase)^2*tantrum
                front=front:Lerp(b.Chest:PointToWorldSpace(V(s*(18-9*phase),-5+4*cos(math.pi*phase),-19)),wave)
                paw=paw:Lerp(b.Chest.Rotation*angles(.8,-s*.4,s),wave)
            end
            if swat then
                local open=stem:PointToWorldSpace(V(9*s,-7,-13))
                local closed=swat.target+stem.RightVector*(s*(9-grip*5.45))
                front=front:Lerp(open:Lerp(closed,reach),focus)
                paw=paw:Lerp(swat.flat*angles(.61,.27*s,-s*1.16),focus)
            end
            limb(b,s,false,shoulder,front,stem,paw)
            b["Digits"..key]=b["Paw"..key]*CF(0,0,-2)*angles(-.87*peek*(1-focus)-grip*focus-.28*bend,0,0)
        end
        local phase=(now+math.sin(now*.91)*.5)%3.16
        local closed=phase<.14
        if closed or wasClosed or mad>0 then
            local scale=(1-.94*math.sin(math.min(1,phase/.14)*math.pi))*(1-.25*mad)
            for _,v in eyes do
                local a=v[4].Position
                v[1].Size=v[2]*V(1,scale,1)
                v[3].C0=CF(a.X,a.Y*scale,a.Z)
            end
        end
        wasClosed=closed or mad>0
        root.CFrame=stem
        for name,v in joints do
            v.joint.Transform=v.base*b[v.parent]:ToObjectSpace(b[name])
        end
        local visible=workspace:GetAttribute("ActiveMap")~="Town"
        if visible and not pet.Parent then pet.Parent=workspace elseif not visible and pet.Parent then pet.Parent=nil end
    end
    return pose
end
return Motion
