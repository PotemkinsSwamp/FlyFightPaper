-- Captured Pieces. All geometry belongs to one trail anchor and retires with it.
local Captured={}
local Checkmate=require(script.Parent)
local cf,rot,v,rgb=CFrame.new,CFrame.Angles,Vector3.new,Color3.fromRGB
local sin,cos,clamp=math.sin,math.cos,math.clamp
local ivory,gold=rgb(255,226,155),rgb(255,186,44)
local board={rgb(33,26,30),rgb(255,243,199),rgb(4,124,73)}
local pieces={"Knight","Pawn","Rook"}
local function part(host,name,color,material,template)
    local p=if template then template:Clone() else Instance.new("Part")
    p.Name=name
    p.Anchored,p.Massless,p.CastShadow=true,true,false
    p.CanCollide,p.CanTouch,p.CanQuery=false,false,false
    p.Color,p.Material=color,material
    p.Transparency=1
    p.Parent=host
    return p
end
local function man(host,i,burst)
    local name=pieces[1+(i-1)%3]
    local p=part(host,(burst and "Capture" or "")..name,ivory,Enum.Material.SmoothPlastic,script[name])
    p.Reflectance=.075
    local size=p.Size*(if name=="Knight" then 2.48 elseif name=="Pawn" then 1.83 else 2.22)/p.Size.Y
    return {p=p,size=size*v(1.2,1,1.2)}
end
local function tile(host,i)
    local p=part(host,"Gilt",gold,Enum.Material.SmoothPlastic)
    local face=part(host,"Square",board[(i-1)%3+1],Enum.Material.SmoothPlastic)
    local w=.78+.52*(i*.618%1)
    return {p=p,face=face,size=v(w,w,.059)}
end
local function show(item,pose,k,alpha)
    local p=item.p
    if k<.045 or alpha>=1 then
        if p.Transparency~=1 then
            p.Transparency=1
            if item.face then item.face.Transparency=1 end
        end
        return
    end
    if not item.k or math.abs(item.k-k)>.024 then
        p.Size=item.size*k
        if item.face then item.face.Size=p.Size*v(.84,.84,1)+v(0,0,.016) end
        item.k=k
    end
    p.CFrame=pose
    p.Transparency=alpha
    if item.face then
        item.face.CFrame=pose
        item.face.Transparency=alpha
    end
end

-- A tiny posed version of the actual pieces on the Looks binder.
function Captured.icon(parent)
    local view=Instance.new("ViewportFrame")
    view.Name="Print"
    view.BackgroundTransparency=1
    view.Size,view.Position=UDim2.fromScale(.86,.59),UDim2.fromScale(.07,.06)
    view.ZIndex=2
    view.Ambient,view.LightColor=rgb(175,156,135),rgb(255,249,223)
    view.LightDirection=v(-.7,-1,-.6)
    local cam=Instance.new("Camera")
    cam.FieldOfView=24
    cam.CFrame=cf(0,0,8)
    cam.Parent=view
    view.CurrentCamera=cam
    for i=1,3 do
        local x=i-2
        show(man(view,i),cf(x*1.64,if i==2 then -.36 else .22,0)*rot(.16,-.67,x*-.37),1.14,0)
    end
    for i=1,7 do
        show(tile(view,i),cf((i-4)*.93,.81*cos(i*1.61),-1)*rot(.3,.38,i*.8),1.12,0)
    end
    view.Parent=parent
end

local bands={
    -- Narrow highlights only. The volume comes from the eddies below.
    {1.05,.12,0,rgb(3,224,122),.46},
    {.38,.18,.5,rgb(196,255,223),.82},
    {.16,.76,2.8,rgb(85,255,173),.62},
    {.075,1.27,.95,rgb(255,204,48),.86},
    {.055,1.56,4.12,rgb(255,232,95),.8},
}
local steps=11
local function current(host,preview,b)
    local strand={points={},segments={},positions={}}
    for i=0,steps do
        if not preview then
            local a=Instance.new("Attachment")
            a.Parent=host
            strand.points[i]=a
        end
        if i==0 then continue end
        if preview then
            local line=part(host,"Jade",b[4],Enum.Material.Neon)
            line.Shape=Enum.PartType.Ball
            strand.segments[i]=line
        else
            local beam=Instance.new("Beam")
            beam.Name="Jade"
            beam.FaceCamera=false
            beam.Segments=4
            beam.LightInfluence=0
            beam.LightEmission=if b[1]>.5 then .38 else .65
            beam.Attachment0,beam.Attachment1=strand.points[i-1],strand.points[i]
            beam.Color=ColorSequence.new(b[4])
            local function fade(u) return 1-b[5]*(1-u^2) end
            beam.Transparency=NumberSequence.new(fade((i-1)/steps),fade(i/steps))
            beam.Enabled=false
            beam.Parent=host
            strand.segments[i]=beam
        end
    end
    return strand
end

-- Resample the existing flight history by distance. Braking changes the available
-- length, never the spacing of the chess pieces near the chase camera.
local length=40
local function sample(s,now,frame,past,nodes)
    if s.previewSpeed then
        for i=0,steps do nodes[i]=past(s,now-i/steps) end
        return length
    end
    nodes[0]=frame
    local from,dist,index=frame,0,1
    for i=#s.history-1,1,-1 do
        local to=s.history[i].frame
        local delta=(to.Position-from.Position).Magnitude
        while delta>.0001 and index*length/steps<=dist+delta do
            nodes[index]=from:Lerp(to,(index*length/steps-dist)/delta)
            index+=1
            if index>steps then return length end
        end
        from,dist=to,dist+delta
    end
    for i=index,steps do nodes[i]=from end
    return dist
end
local function along(nodes,u)
    local f=u*steps
    local i=math.min(steps-1,math.floor(f))
    return nodes[i]:Lerp(nodes[i+1],f-i)
end
local function stream(line,b,nodes,now,flare,preview,k,eye)
    local last,width
    for i=0,steps do
        local u=i/steps
        local phase=u*9.1+b[3]-now*1.72+.48*sin(12*u-now*2.04+b[3])
        local radius=b[2]*(.08+1.67*(1-math.exp(-u*9)))*(1-.56*u)
        local at=nodes[i]*v(cos(phase)*radius*k,sin(phase)*radius*k*.65,0)
        local span=(.24+1.01*(1-math.exp(-u*12)))*(1-u^.95)*k*(1+.56*flare)
        local wide=b[1]*span*(.95+.21*sin(15*u-now*3.5+b[3]))
        line.positions[i]=at
        if i>0 then
            local seg=line.segments[i]
            local d=(at-last).Magnitude
            if preview then
                seg.Transparency=1-b[5]*(1-u*u)
                if d>.01 then
                    seg.Size=v(width,width*.74,d*1.65)
                    seg.CFrame=CFrame.lookAt((last+at)*.5,at)
                end
            else
                seg.Enabled=d>.012
                seg.Width0,seg.Width1=width,wide
                seg.CurveSize0,seg.CurveSize1=d/3,d/3
                seg.Brightness=1+flare*2.25
            end
        end
        last,width=at,wide
    end
    if not preview then
        -- Share the tangent at each join, even through a hard bank.
        local points=line.positions
        for i,a in line.points do
            local delta=points[math.min(i+1,steps)]-points[math.max(i-1,0)]
            local right=if delta.Magnitude>.001 then delta.Unit else -nodes[i].LookVector
            local normal=right:Cross(eye-points[i])
            local back=if normal.Magnitude>.001 then normal.Unit:Cross(right) else nodes[i].UpVector
            a.WorldCFrame=CFrame.fromMatrix(points[i],right,back:Cross(right),back)
        end
    end
end

-- A soft, dark underside and two moving, lit edges. Curl the emitters in the
-- plane's banked frame. Locked particles keep their place as the whole wake turns.
-- Facing along the wake stacks the same mist several layers deep. Share a
-- short fade table across pilots and never allocate sequences per frame.
local density={}
for i=0,16 do
    local opacity=i/16
    density[i]=NumberSequence.new({
        NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.22,1-opacity),
        NumberSequenceKeypoint.new(.49,1-.86*opacity),NumberSequenceKeypoint.new(1,1)})
end
local function vapor(host,preview)
    local cloud={}
    for i=1,20 do
        local u=(i-.6)/20
        local dark=i%2==0
        local size=(if dark then 6.5 else 5.25)*(.41+.8*(1-math.exp(-u*14)))*(1-.46*u)
        local tint=if dark then rgb(1,70,49) elseif i%4==1 then rgb(15,224,130) else rgb(2,160,82)
        local w={u=u,dark=dark,size=size,phase=i*2.4}
        if preview then
            -- ViewportFrames omit particles. A stack of translucent, banked
            -- ellipsoids follows the same two eddies on the binder page.
            w.p=part(host,"EmeraldMist",tint,if dark then Enum.Material.SmoothPlastic else Enum.Material.Neon)
            w.p.Shape=Enum.PartType.Ball
        else
            local a=Instance.new("Attachment")
            a.Name="Eddy"
            a.Parent=host
            local e=Instance.new("ParticleEmitter")
            e.Name="EmeraldMist"
            e.Texture="rbxasset://textures/particles/smoke_main.dds"
            e.Enabled=false
            e.Rate=0
            e.LockedToPart=true
            e.LightInfluence=0
            e.LightEmission=if dark then 0 else .32
            e.Color=ColorSequence.new(tint,if dark then rgb(0,119,69) else rgb(84,255,183))
            e.Lifetime=NumberRange.new(.67,.91)
            e.SpreadAngle=Vector2.new(180,180)
            e.Speed=NumberRange.new(.25,1.35)
            e.Rotation=NumberRange.new(-180,180)
            e.RotSpeed=NumberRange.new(-80,80)
            e.Size=NumberSequence.new(size*.63,size*1.18)
            w.opacity=(if dark then .8 else .63)*(1-u*u)
            e.Transparency=density[0]
            e.Parent=a
            w.a,w.e,w.next=a,e,0
        end
        cloud[i]=w
    end
    return cloud
end
local sweepTime,holdTime,fadeTime=1.62,.84,.54
local function arrival(u)
    -- Inverse of the leading edge's accelerating travel along the wake.
    return sweepTime*(math.sqrt(.52^2+1.92*u)-.52)/.96
end
local boardEnd=arrival((2+7*1.98)/length)+holdTime+fadeTime
local function billow(cloud,nodes,t,k,span,flare,far,eye,age)
    for i,w in cloud do
        local u=w.u
        if u>span then
            if w.p then w.p.Transparency=1 elseif w.visible then w.e:Clear() end
            w.visible=false
            continue
        end
        local a=10*u-t*2.15+(if w.dark then math.pi else 0)
        local curl=sin(w.phase+1.8*t)
        local spread=(1-math.exp(-12*u))*(1-.32*u)*k
        local radius=spread*(1.46+.63*curl+.78*flare)
        local f=along(nodes,u)*cf(radius*cos(a),radius*.8*sin(a)+(if w.dark then -.43 else .43)*spread,0)
        if w.p then
            w.p.CFrame=f*rot(curl*.22,.24*sin(a),a)
            w.p.Size=v(.82,.66,1.06)*(w.size*k*(.78+.11*curl))
            w.p.Transparency=1-(if w.dark then .32 else .24)*(1-u*u)
        else
            local coverage=w.opacity
            if eye then
                local delta=eye-f.Position
                local d=delta.Magnitude
                local alignment=math.abs(delta:Dot(f.LookVector))/math.max(.001,d)
                coverage*=clamp((d-5.5)/10,0,1)*(1-.65*alignment^4)
            end
            if age<boardEnd and u<.54 then
                coverage*=.32+.68*clamp((age-arrival(u)-holdTime)/fadeTime,0,1)
            end
            local level=math.round(coverage*16)
            if level~=w.level then
                w.e.Transparency=density[level]
                w.level=level
            end
            w.a.WorldPosition=f.Position
            if level>0 and t>=w.next then
                w.e:Emit(if flare>.6 or not w.visible then 2 else 1)
                w.next=t+(if far then .39 else .175)+.028*curl
            end
        end
        w.visible=true
    end
end

-- A four-file section of the board races back from the jet. The leading
-- gold rank sweeps on down the entire wake as the older squares dissolve.
local function strike(host,boardRows,nodes,age,span,eye)
    if age>=boardEnd then
        if boardRows.active then
            for index=1,32 do boardRows[index].p.Transparency=1 end
            boardRows.edge.Transparency=1
            boardRows.active=false
        end
        return
    end
    if not boardRows.edge then
        for j=0,7 do
            for i=0,3 do
                local pale=(i+j)%2==0
                local p=part(host,"SpectralSquare",if pale then rgb(157,255,213) else rgb(0,79,57),Enum.Material.Neon)
                p.Size=v(1.86,.052,1.86)
                table.insert(boardRows,{p=p,pale=pale})
            end
        end
        boardRows.edge=part(host,"GoldenWave",rgb(255,200,53),Enum.Material.Neon)
    end
    boardRows.active=true
    local progress=clamp(age/sweepTime,0,1)
    local wave=progress*(.52+.48*progress)
    local edge=boardRows.edge
    local f=along(nodes,math.min(span,wave))
    edge.CFrame=f*cf(0,1.16,0)
    edge.Size=v(1+7.9*clamp(progress*12,0,1),.16,.35)
    edge.Transparency=clamp((wave-.45)/.54,0,1)
    for j=0,7 do
        local u=(2+j*1.98)/length
        local since=age-arrival(u)
        local rise=clamp((since+.14)/.14,0,1)
        local fade=clamp((since-holdTime)/fadeTime,0,1)
        -- Lift one rank at a time at the gold crest, then settle onto the same board.
        local crest=clamp(1-math.abs(since)/.21,0,1)
        local rebound=math.sin(math.pi*clamp((since-.21)/.26,0,1))
        local row=along(nodes,u)*cf(0,.52+.64*crest*crest-.13*rebound,0)
        if eye then fade=math.max(fade,clamp((5-(row.Position-eye).Magnitude)/3,0,1)) end
        for i=0,3 do
            local cell=boardRows[1+j*4+i]
            local opacity=rise*(1-fade)
            if opacity<=0 or u>span then cell.p.Transparency=1 continue end
            local drift=fade*fade
            cell.p.CFrame=row*cf((i-1.5)*(1.98+drift),drift*sin(j+i*3),0)*rot(.45*drift,0,(i-1.5)*drift)
            cell.p.Color=gold:Lerp(if cell.pale then rgb(143,255,207) else rgb(0,53,41),clamp(since/.18,0,1))
            cell.p.Transparency=1-opacity*(if cell.pale then .83 else .73)
        end
    end
end

function Captured.start(s,plane)
    local host=s.anchor
    local preview=s.previewSpeed~=nil
    local k=if preview then clamp(s.previewSpeed/37,.48,.87) else 1
    local lanes,men,tiles,sparks,burst,nodes={},{},{},{},{},{}
    local cloud,boardRows=vapor(host,preview),{}
    for i,b in bands do lanes[i]=current(host,preview,b) end
    for i=1,6 do men[i]=man(host,i) end
    for i=1,19 do tiles[i]=tile(host,i) end
    for i=1,13 do
        local p=part(host,"Glint",rgb(255,224,114),Enum.Material.Neon)
        p.Shape=Enum.PartType.Ball
        sparks[i]={p=p,size=v(.185,.185,1.1)}
    end
    -- Soft additive glints ride the actual path, without a particle system per tile.
    local dust
    if not preview then
        dust=Instance.new("ParticleEmitter")
        dust.Name="GoldDust"
        dust.Texture="rbxasset://textures/particles/sparkles_main.dds"
        dust.LightInfluence,dust.LightEmission=0,.8
        dust.Color=ColorSequence.new(rgb(255,246,131),gold)
        dust.Speed=NumberRange.new(3,10)
        dust.SpreadAngle=Vector2.new(180,180)
        dust.Lifetime=NumberRange.new(.2,.38)
        dust.Size=NumberSequence.new(.94,.08)
        dust.Enabled=false
        dust.Rate=0
        dust.Rotation=NumberRange.new(0,180)
        dust.Parent=lanes[2].points[1]
    end
    local slam,clock,nextStep,nextDust=nil,nil,0,0
    function s.drawCaptured(now,frame,past)
        if s.pixelsPerStud<2 and now<nextStep then return end
        nextStep=now+1/25
        -- A loadout can change skins without rebuilding the trail. Only the
        -- currently equipped queen can sustain the board, surge and extra pieces.
        local paired=not preview and plane and plane:GetAttribute("Skin")=="skin_crown"
        local hit=if paired then Checkmate.lastSlam(plane) else nil
        if hit and hit~=slam then
            slam=hit
            clock=now-math.max(0,workspace:GetServerTimeNow()-hit)
        end
        local age=if clock and hit then now-clock else math.huge
        local flare=clamp(1-age/.82,0,1)^2
        local span=sample(s,now,frame,past,nodes)/length
        local t=now-s.start
        -- Curl the whole current in 3D. Keep it tangent to the nozzle at the root.
        for i=1,steps do
            local u=math.min(i/steps,span)
            local swing=2.46*u*(2-u)*k
            local phi=u*7.85-t*1.13
            local pulse=if age<sweepTime+.24 then clamp(1-math.abs(age-arrival(u))/.24,0,1) else 0
            nodes[i]*=cf(swing*cos(phi),swing*.75*sin(phi)+pulse*.55,0)
        end
        local eye=not preview and workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position
        billow(cloud,nodes,t,k,span,flare,s.pixelsPerStud<2,eye,age)
        strike(host,boardRows,nodes,age,span,eye)
        for i,line in lanes do stream(line,bands[i],nodes,t,flare,preview,k,eye or frame.Position+frame.UpVector*20) end
        if dust and now>=nextDust and span>.1 and s.pixelsPerStud>=2 then
            dust:Emit(if flare>.35 then 6 else 2)
            nextDust=now+.052
        end
        local function scatter(group,rate,radius,kind)
            for i,item in group do
                local cycle=t*rate+(i-1)/#group
                local u=cycle%1
                if u>span then show(item,nil,0,1) continue end
                local f=along(nodes,u)
                local angle=i*2.4+math.floor(cycle)*1.71+u*(3.9+.8*sin(i*2.2))
                local r=radius*(.84+.16*sin(4.57*i+u*7))*clamp(u*11,0,1)*k
                local pose=f*cf(cos(angle)*r,sin(angle)*r*.62,0)
                local scale=clamp(u*15,0,1)*(1-.52*u*u)*k
                local alpha=clamp((u-.69)/.31,0,1)
                if eye then alpha=math.max(alpha,clamp((5-(eye-pose.Position).Magnitude)/3,0,1)) end
                if kind=="man" then
                    pose*=rot(.08+.37*sin(angle+u*6),angle*.47+u*(3+1.28*cos(i*1.3)),.58*cos(angle)+u*u*2.08)
                elseif kind=="tile" then
                    pose*=rot(.85*sin(angle+u*4),.87*cos(angle+u*6),i*1.33+u*6)
                else
                    scale*=.51+sin(i*3.77+t*7)^4
                    pose*=rot(.22*sin(angle),.48*cos(angle),0)
                end
                show(item,pose,scale,alpha)
            end
        end
        scatter(men,.535*.55,4.02,"man")
        scatter(tiles,.79*.55,3.65,"tile")
        scatter(sparks,.78,3.55,"spark")
        if age<1.72 then
            local u=clamp((age-.14)/1.58,0,1)
            local dist=math.min(span,.67*(1-(1-u)^1.33))
            local at=along(nodes,dist)
            for i=1,3 do
                if not burst[i] then burst[i]=man(host,i,true) end
                local a=i*2.0944-.53+u*1.52
                local rad=5.7*(1-math.exp(-u*9))
                local pose=at*cf(cos(a)*rad,sin(a)*rad*.62,0)*rot(.57*sin(u*7),i+u*4,.52*sin(a)+u*u*6)
                local fade=clamp((u-.48)/.52,0,1)
                if eye then fade=math.max(fade,clamp((6-(eye-pose.Position).Magnitude)/3,0,1)) end
                show(burst[i],pose,1.12*clamp(u*12,0,1),fade)
            end
        elseif clock then
            for _,item in burst do show(item,nil,0,1) end
            if age>=boardEnd then clock=nil end
        end
    end
end
return Captured
