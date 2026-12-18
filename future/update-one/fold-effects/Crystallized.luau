-- Crystallized. Use the victim's own silhouette and the facets from Shard Dust.
local Gem={needsPlane=true}
local C,R,V=CFrame.new,CFrame.Angles,Vector3.new
local rgb=Color3.fromRGB
local ice,blue,violet,pink=rgb(102,252,255),rgb(48,126,255),rgb(129,65,252),rgb(255,73,204)
local white=rgb(237,252,255)
local crack,smash,finish=.96,1.42,2.76
local rng=Random.new()
local function range(a,b) return rng:NextNumber(a,b) end
local function ramp(t) return math.clamp(t,0,1) end
local function ease(t) t=ramp(t) return t*t*(3-2*t) end
local function ink(k)
    return ice:Lerp(blue,ramp(k*2.65)):Lerp(violet,ramp((k-.35)*2.9)):Lerp(pink,ramp((k-.65)*3))
end
local skins=game:GetService("HttpService"):JSONDecode([==[JET_SURFACE]==])
local shapes,widths,heights
function Gem.prepare()
    shapes=require(script.Parent.PlaneTrails).meshShapes
    widths,heights=aircraftProfiles()
end
function Gem.release() shapes,widths,heights=nil,nil,nil end
function Gem.keep(p)
    local n=p.Name
    if p.Transparency>=.97 then return false end
    if n:match("^Skin%-") then
        return not (n:match("^Skin%-gun") or n:match("^Skin%-orb") or n:match("^Skin%-Paw"))
    end
    return n:match("^body%-") or n:match("^nose%-") or n:match("^wings%-") or n:match("^tail%-")
end

local function take(v,key,template)
    local p=props.take(key,template,v.group)
    p.Transparency=1
    table.insert(v.parts,p)
    return p
end
local function measure(v,parts,cf,id)
    v.surface=skins[id]
    local lo,hi=V(1e4,1e4,1e4),V(-1e4,-1e4,-1e4)
    for _,p in parts do
        local h=cf:ToObjectSpace(p.CFrame)
        local d=p.Size*.5
        local extent=h.XVector:Abs()*d.X+h.YVector:Abs()*d.Y+h.ZVector:Abs()*d.Z
        if not v.surface or p.Name=="Skin-body" then
            lo=lo:Min(h.Position-extent)
            hi=hi:Max(h.Position+extent)
        end
        p.Parent=v.group
        for _,child in p:GetChildren() do
            if child:IsA("Decal") then child.LocalTransparencyModifier=0 end
        end
        table.insert(v.hull,{p=p,frame=h})
        if p.Name:match("^wings%-wings%-paper") then v.deck=h.Y+extent.Y end
        if p.Name:match("^body%-body%-paper") then v.spine=h.Y+extent.Y end
    end
    if hi.X<lo.X then lo,hi=V(-7,-1,-8),V(7,2,8) end
    local size=hi-lo
    local mid=(hi+lo)*.5
    v.at=cf:PointToWorldSpace(mid)
    v.len,v.half,v.depth=math.max(2,size.Z),math.max(1,size.X*.5),math.max(.5,size.Y)
    v.unit=math.clamp(math.max(size.X,size.Z)/16,.66,1.55)
    if v.deck then
        v.spine=(v.spine or v.deck)-mid.Y
        v.deck-=mid.Y
    end
    v.widths=widths[id] or widths.paper
    v.heights=heights[id] or heights.paper
    for _,b in v.hull do
        b.frame=C(-mid)*b.frame
    end
end

-- The same seventeen nose-to-tail sections used to fit the Mint package.
local function surface(v,u,x)
    local k=ramp(u)*16
    local i=math.min(16,math.floor(k)+1)
    local t=k-i+1
    local width=v.half*(v.widths[i]*(1-t)+v.widths[i+1]*t)
    local function height(row)
        return row[1]+(row[2]-row[1])*ease((math.abs(x)-.12)/.5)
    end
    local roof=height(v.heights[i])*(1-t)+height(v.heights[i+1])*t
    local floor=math.min(roof-4,50-math.min(27,48*v.unit/v.depth))
    if v.deck and not v.surface then
        -- The wings of paper kits are thin panels below the raised center fold.
        local top=v.deck+(v.spine-v.deck)*(1-ease((math.abs(x)*width/v.half-.015)/.18))
        return V(width*x,top,(u-.5)*v.len),top-.20*v.unit
    end
    if v.surface then
        -- Each sample is the lower and upper skin at this fraction of span.
        -- The packaging profile has clearance above and beyond the jagged wing.
        local row=v.surface[math.clamp(math.round(u*32),1,#v.surface)]
        local col=math.min(10,math.round(math.abs(x)*10)+1)
        while col>1 and not row[col] do
            col-=1
            x=math.sign(x)*(col-1)*.1
        end
        floor,roof=row[col][1],row[col][2]
    end
    return V(width*x,(roof*.01-.5)*v.depth,(u-.5)*v.len),(floor*.01-.5)*v.depth
end

-- Each group has one fault in the hull. Crystals share the buried foot
-- of the fault, but fan out in their own directions and grow at different rates.
local function shard(v,root,axis,length,width,at,k,main)
    local mesh=shapes.crystal_chip
    local p=take(v,mesh and "GemShard" or "GemFallback",mesh and mesh.part)
    if not mesh then
        local wedge=p:FindFirstChildOfClass("SpecialMesh") or Instance.new("SpecialMesh",p)
        wedge.MeshType=Enum.MeshType.Wedge
    end
    local tint=ink(k)
    local dir=(root/v.len*1.9+rng:NextUnitVector()*.93+axis*.63).Unit
    local sz=V(width,width*range(.59,.97),length)
    local rot=CFrame.lookAt(Vector3.zero,axis)*R(0,0,range(-math.pi,math.pi))
    local color=if mesh then white:Lerp(tint,range(.40,.76)) else tint
    p.Material=Enum.Material.SmoothPlastic
    p.Reflectance=.068
    p.Color=color
    local duration=if main then range(.25,.36) else range(.12,.25)
    local offset=axis*(length*range(.31,.385))
    local q={p=p,root=root,offset=offset,localPos=root+offset,rot=rot,sz=sz,at=math.min(.32+.84*at,1.15-duration),
        duration=duration,ink=color,main=main,spin=rng:NextUnitVector()*range(3.6,10),
        vel=dir*range(28,69)+V(0,range(5,17),0),life=range(.76,1.31)}
    table.insert(v.gems,q)
end

local function grow(v)
    local s=v.unit
    local sites={}
    local prominent=rng:NextNumber()<.5 and -1 or 1
    local function site(u,x,length,lean,side,delay,under,parent)
        local pos,floor=surface(v,u,x)
        local sign=under and -1 or 1
        local inset=math.min((pos.Y-floor)*.34,.29*s)
        local footY=if under then floor+inset else pos.Y-inset
        local base=V(pos.X,footY,pos.Z)
        local angle=side+range(-.41,.41)
        local axis=V(math.cos(angle)*math.sin(lean),sign*math.cos(lean),math.sin(angle)*math.sin(lean))
        local across=math.abs(pos.X)/v.half
        local hue=ramp(across*1.05+range(-.09,.09))
        local group={base=base,axis=axis,len=length*s,t=delay,hue=hue,sign=sign,u=u,x=x,parent=parent}
        table.insert(sites,group)
        return group
    end

    -- Stagger the branches on opposite wings. Their tips lean well out
    -- beyond the surface while the fuselage and both wing edges remain visible.
    local shoulder=range(.47,.62)
    site(shoulder,range(-.10,.10),range(5.3,6.65),range(.24,.52),range(-2.8,-.4),.005)
    site(range(.20,.34),range(-.24,.30),range(2.55,4.1),range(.90,1.31),-1.57,range(.21,.36))
    site(range(.77,.89),range(-.085,.085),range(2.7,4.35),range(.51,1.19),1.57,range(.19,.32))
    for _,hand in {-1,1} do
        local outward=hand==1 and 0 or math.pi
        local big=hand==prominent
        local branch=site(range(.54,.73),hand*range(.31,.52),big and range(4.3,5.7) or range(2.7,3.72),
            big and range(.53,.89) or range(.89,1.27),outward+hand*range(-.9,.60),range(.11,.24))
        local outer=site(range(.69,.746),hand*range(.56,.74),big and range(1.9,3.0) or range(3.6,4.84),
            range(.32,1.21),outward+hand*range(-.41,1.10),range(.32,.49),false,branch)
        -- Side shoots break the outline rather than lying flat on the deck.
        site(range(.62,.74),hand*range(.70,.80),range(2.02,3.97),range(1.18,1.51),outward-hand*.6,range(.41,.59),false,outer)
        if not v.cheap then
            site(range(.62,.747),hand*range(.32,.72),range(2.1,3.9),range(.36,1.12),outward,range(.33,.54),true)
        end
    end
    if not v.cheap then
        site(range(.37,.47),range(-.16,.18),range(1.6,2.8),range(.23,1.1),range(0,6),.20,true)
        site(range(.70,.83),range(-.12,.12),range(2.3,3.48),range(.35,.85),range(0,6),.31,true)
        site(range(.38,.47),-prominent*range(.35,.61),range(2.1,3.69),range(.7,1.36),range(0,6),range(.32,.45))
    end

    for _,g in sites do
        local depth=g.len*range(.235,.36)
        shard(v,g.base,g.axis,g.len,depth,g.t,g.hue,true)
        -- Short broad facets bridge some of the gaps, without a solid cap.
        if g.sign>0 and (not v.cheap or not g.parent) then
            local to=(g.parent or sites[1]).base-g.base
            if to.Magnitude<.5 then to=sites[3].base-g.base end
            local ray=(to.Unit+V(range(-.25,.25),range(.18,.47),range(-.25,.25))).Unit
            local length=math.clamp(to.Magnitude*range(.65,1.25),1.5*s,3.6*s)
            shard(v,g.base,ray,length,range(.78,1.46)*s,g.t+range(.04,.12),g.hue*.86,false)
        end
        local basis=CFrame.lookAt(Vector3.zero,g.axis)
        local count=if v.cheap then 2 elseif g.sign<0 then 2 else rng:NextInteger(3,6)
        local phase=range(0,math.pi*2)
        for j=1,count do
            local angle=phase+j*2.4+range(-.48,.48)
            local around=basis.RightVector*math.cos(angle)+basis.UpVector*math.sin(angle)
            local tilt=range(.38,1.28)
            local ray=(g.axis+around*tilt).Unit
            ray=V(ray.X,g.sign*math.max(.09,math.abs(ray.Y)),ray.Z).Unit
            local start=g.base+V(around.X,0,around.Z)*depth*range(.07,.29)
            local len=g.len*range(.27,.81)
            shard(v,start,ray,len,len*range(.22,.61),g.t+range(.045,.183),ramp(g.hue+range(-.17,.22)),false)
        end
    end
    return sites
end

-- A dark hairline opens first. A thinner light rises inside the split
-- before the first shards force their way through at the same roots.
local splitInk=rgb(22,10,42)
local function split(v,a,b,start,width,branch)
    local d=b-a
    if d.Magnitude<=.035 then return end
    local dark=take(v,"GemFault")
    dark.Material=Enum.Material.SmoothPlastic
    dark.Color=splitInk
    local core=take(v,"GemLight")
    core.Material=Enum.Material.Neon
    local normal=math.abs(d.Unit.Y)>.99 and Vector3.xAxis or Vector3.yAxis
    table.insert(v.lines,{p=dark,core=core,basis=CFrame.lookAt(a,b,normal),len=d.Magnitude,
        start=start,w=width*v.unit,branch=branch,
        color=ice:Lerp(violet,ramp(math.abs(b.X)/v.half)*.82)})
end
local function veins(v,sites)
    for i=2,#sites do
        local target=sites[i]
        if target.sign<0 then continue end
        local origin=target.parent or sites[1]
        local count=if v.cheap then 2 else 5
        local start=.015+origin.t*.78
        local step=math.max(.023,(target.t*.78-start+.10)/count)
        local a=surface(v,origin.u,origin.x)
        local du,dx=target.u-origin.u,target.x-origin.x
        local branchAt=rng:NextInteger(2,4)
        local gain=target.parent and .75 or 1
        for j=1,count do
            -- Unevenly spaced bends perpendicular to this particular split.
            local t=if j==count then 1 else (j+range(-.29,.29))/count
            local offset=if j==count then 0 else range(-.147,.147)
            local u=origin.u+du*t+offset*dx*.52
            local x=origin.x+dx*t-offset*du*2.4
            local b=surface(v,u,x)
            local at=start+(j-1)*step
            local width=gain*(range(.14,.23)+.15*math.abs(2*t-1))
            split(v,a,b,at,width)
            if not v.cheap and not target.parent and j==branchAt then
                local sign=offset<0 and -1 or 1
                local bendU=math.clamp(u+dx*sign*.094+du*.085,.18,.77)
                local bendX=math.clamp(x-du*sign*.40+dx*.10,-.78,.78)
                local elbow=surface(v,bendU,bendX)
                local tip=surface(v,bendU+du*.11,bendX+dx*.095)
                split(v,b,elbow,at+.05,.115,true)
                split(v,elbow,tip,at+.09,.052,true)
            end
            a=b
        end
    end
end

local function freeze(v,t)
    local lift=ease(t/.62)
    local frame=v.startFrame:Lerp(v.locked,lift)
    local flash=ease((t-1.27)/.15)
    for _,b in v.hull do
        b.p.CFrame=frame*b.frame
    end
    for _,q in v.gems do
        local k=ease((t-q.at)/q.duration)
        if k<=0 then continue end
        local p=q.p
        -- Grow from the buried foot along this crystal's own axis.
        local width=.12+.88*k^.72
        p.Size=q.sz*V(width,width,math.max(.015,k))
        p.CFrame=frame*C(q.root+q.offset*k)*q.rot
        p.Color=q.ink:Lerp(white,flash*.84)
        p.Material=if (k<.67 or flash>.55) then Enum.Material.Neon else Enum.Material.SmoothPlastic
        p.Transparency=1-k*(q.main and .97 or .89)
    end
    for _,q in v.lines do
        local age=t-q.start
        if age<=0 then continue end
        local length=q.len*ease(age/.068)
        local open=ease((age-.07)/.17)
        local heat=ease((age-.12)/.12)
        local surge=ease((t-crack)/.26)
        local w=q.w*(.20+.80*open+.22*surge+.24*flash)
        local center=frame*q.basis*C(0,.022*v.unit,-length*.5)
        q.p.CFrame=center
        q.p.Size=V(w,.047*v.unit,length+w*.71)
        q.p.Transparency=0
        if heat>0 then
            q.core.CFrame=center*C(0,.031*v.unit,0)
            q.core.Size=V(w*(.32+.24*surge+.22*flash),.025*v.unit,length+w*.34)
            q.core.Transparency=1-heat*(q.branch and .52 or 1)
            q.core.Color=q.color:Lerp(white,.46*surge+.54*flash)
        end
    end
end

local function release(v)
    v.broken=true
    for _,b in v.hull do b.p:Destroy() end
    table.clear(v.hull)
    for _,q in v.lines do q.p.Transparency=1 q.core.Transparency=1 end
    for _,q in v.gems do
        q.pos=v.locked:PointToWorldSpace(q.localPos)
        q.velocity=v.locked:VectorToWorldSpace(q.vel)
        q.p.Material=Enum.Material.SmoothPlastic
    end
    if props.preview then return end
    local e=Instance.new("ParticleEmitter")
    e.Enabled=false
    e.Texture="rbxasset://textures/particles/sparkles_main.dds"
    e.Color=ColorSequence.new(white,violet)
    e.Size=NumberSequence.new(1.7,.045)
    e.Lifetime=NumberRange.new(.28,.91)
    e.Speed=NumberRange.new(23,87)
    e.Drag=3.6
    e.SpreadAngle=Vector2.new(180,180)
    e.LightInfluence,e.LightEmission=0,.75
    e.Parent=v.lamp
    e:Emit(v.cheap and 18 or 78)
end
local function fly(v,t)
    local dt=t-v.elapsed
    v.elapsed=t
    local eye=not props.preview and workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position
    local split=ease(t/.14)
    local drag=math.exp(-1.93*dt)
    local terminal=V(0,-23,0)
    for _,q in v.gems do
        if q.done then continue end
        if t>=q.life then q.p.Transparency=1 q.done=true continue end
        local delta=terminal*dt+(q.velocity-terminal)*((1-drag)/1.93)
        q.velocity=terminal+(q.velocity-terminal)*drag
        local wall=not v.cheap and not props.preview and delta.Magnitude>.002 and workspace:Raycast(q.pos,delta,solid)
        if wall then
            q.pos=wall.Position+wall.Normal*.10
            q.velocity=(q.velocity-1.50*wall.Normal*q.velocity:Dot(wall.Normal))*.68
        else q.pos+=delta end
        local p=q.p
        local fade=ease((t-q.life+.29)/.29)
        local r=q.spin*(t+.13*split)
        p.Size=q.sz*V(1-.19*split,1-.13*split,1-.29*split)*(1-.72*fade)
        p.CFrame=C(q.pos)*v.locked.Rotation*q.rot*R(r.X,r.Y,r.Z)
        p.Color=white:Lerp(q.ink,ramp(t*6))
        local glint=math.abs(p.CFrame.UpVector:Dot(v.lightDir))^36
        p.Material=if glint>.60 or t<.045 then Enum.Material.Neon else Enum.Material.SmoothPlastic
        local near=eye and 1-ease(((eye-q.pos).Magnitude-2)/3) or 0
        p.Transparency=math.max(near,fade)
    end
end

local cues={{.04,"shardbreak",1.04,1.50},{.33,"shard",.51,.74},{.56,"shard",.65,.99},{.79,"shard",.63,1.36},
    {crack,"shardbreak",2.3,1.32},{1.18,"shardbreak",3.1,1.07},
    {smash,"comboSlam",.85,1.06},{smash,"shardbreak",6,.73},{smash+.032,"shard",1.07,.86},
    {smash+.13,"shardbreak",4.1,1.21},{smash+.24,"shard",.50,1.32}}

function Gem.finish(model,v)
    if v.grade then v.grade:Destroy() end
    for _,p in v.parts do props.put(p) end
    v.group:Destroy()
end
function Gem.advance(model,v,now)
    local t=now-v.start
    if not model.Parent or t>=finish then Gem.finish(model,v) return true end
    local a=t-smash
    local power=if a<0 then 0 else math.exp(-a*10)
    local light=ease((t-.24)/.70)*(1-ease(a/.4))
    local reduced=Root:GetAttribute("ReducedShake")
    v.kick=if reduced then 0 else 1.28*power*math.cos(45*a)-.24*math.exp(-math.abs(t-crack)*35)
    if v.grade then
        v.grade.TintColor=Color3.new(1-.12*power,1-.045*power,1)
        v.grade.Contrast=.06*light
        v.grade.Brightness=(.34*power-.018*light)*(reduced and .22 or 1)
        v.grade.Enabled=a<.6
    end
    v.light.Brightness=.32*light+power*7.5
    v.light.Color=ice:Lerp(violet,ramp(a*3))
    if a<0 then freeze(v,t) else
        if not v.broken then release(v) end
        fly(v,a)
    end
    local down=math.clamp(a,0,1.08)
    v.focus=v.at-V(0,7*down*down,0)
    remains[model]=v.focus
    while cues[v.cue] and t>=cues[v.cue][1] do
        local cue=cues[v.cue]
        if not props.preview and (not v.cheap or v.mine) and t-cue[1]<.145 then
            local snd=require(script.Parent.Audio).play(cue[2],v.at,155,nil,cue[4])
            if snd then snd.Volume*=cue[3] end
        end
        v.cue+=1
    end
end

function Gem.start(model,cf,parts,parent,cheap)
    local group=Instance.new("Folder",parent)
    group.Name="Crystallized"
    local v={group=group,cheap=cheap,parts={},hull={},gems={},lines={},cue=1,elapsed=0,
        mine=model.Name==myId and not props.preview}
    measure(v,parts,cf,model:GetAttribute("Skin") or "paper")
    local f=cf.LookVector*V(1,0,1)
    v.startFrame=C(v.at)*cf.Rotation
    v.locked=CFrame.lookAt(v.at,v.at+(f.Magnitude>.01 and f.Unit or -Vector3.zAxis))*R(.23,-.40,-.14)
    v.lightDir=v.locked:VectorToWorldSpace(V(-.42,.81,.42).Unit)
    v.focus=v.at
    veins(v,grow(v))
    local lamp=Instance.new("Part")
    lamp.Name="CrystalHeart"
    lamp.Transparency=1
    lamp.Anchored,lamp.CanTouch,lamp.CanCollide,lamp.CanQuery,lamp.CastShadow=true,false,false,false,false
    lamp.Position=v.at+V(0,4,0)
    lamp.Size=Vector3.one*.1
    lamp.Parent=group
    v.lamp=lamp
    v.light=Instance.new("PointLight",lamp)
    v.light.Range=14
    if v.mine then
        v.grade=Instance.new("ColorCorrectionEffect")
        v.grade.Name="CrystalFlash"
        v.grade.Parent=workspace.CurrentCamera
    end
    v.start=os.clock()
    model:SetAttribute("FoldVisualStart",v.start)
    Gem.advance(model,v,v.start)
    return v
end
return Gem
