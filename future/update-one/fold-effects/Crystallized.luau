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
    local lo,hi=V(1e4,1e4,1e4),V(-1e4,-1e4,-1e4)
    for _,p in parts do
        local h=cf:ToObjectSpace(p.CFrame)
        local d=p.Size*.5
        local extent=h.XVector:Abs()*d.X+h.YVector:Abs()*d.Y+h.ZVector:Abs()*d.Z
        lo=lo:Min(h.Position-extent)
        hi=hi:Max(h.Position+extent)
        p.Parent=v.group
        table.insert(v.hull,{p=p,frame=h,alpha=p.Transparency,tint=p.Color})
    end
    if #parts==0 then lo,hi=V(-7,-1,-8),V(7,2,8) end
    local size=hi-lo
    local mid=(hi+lo)*.5
    v.at=cf:PointToWorldSpace(mid)
    v.len,v.half,v.depth=math.max(2,size.Z),math.max(1,size.X*.5),math.max(.5,size.Y)
    v.unit=math.clamp(math.max(size.X,size.Z)/16,.66,1.55)
    v.widths=widths[id] or widths.paper
    v.heights=heights[id] or heights.paper
    for _,b in v.hull do
        b.frame=C(-mid)*b.frame
        local pos=b.frame.Position
        b.radius=ramp(math.max(math.abs(pos.X)/v.half,math.abs(pos.Z)/v.len*1.45))
        b.ink=ink(.12+.71*b.radius)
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
    return V(width*x,(roof*.01-.5)*v.depth,(u-.5)*v.len),width
end

local function shard(v,pos,axis,sz,at,k,sliver)
    local mesh=shapes.crystal_chip
    local p=take(v,mesh and "GemShard" or "GemFallback",mesh and mesh.part)
    if not mesh then
        local wedge=p:FindFirstChildOfClass("SpecialMesh") or Instance.new("SpecialMesh",p)
        wedge.MeshType=Enum.MeshType.Wedge
    end
    local tint=ink(k)
    local dir=(pos/v.len*2.1+rng:NextUnitVector()*.93+axis.Unit*.57).Unit
    local twist=rng:NextUnitVector()*range(3.6,10)
    local rot=CFrame.lookAt(Vector3.zero,axis)*R(0,0,sliver and range(-2.6,2.6) or range(-.34,.34))
    local color=if mesh then white:Lerp(tint,.68) else tint
    p.Material=Enum.Material.SmoothPlastic
    p.Reflectance=.045
    p.Color=color
    local q={p=p,localPos=pos,rot=rot,sz=sz,at=at,ink=color,tint=tint,sliver=sliver,
        spin=twist,vel=dir*range(28,69)+V(0,range(5,17),0),life=range(.76,1.31)}
    table.insert(v.gems,q)
end
local function coat(v)
    local s=v.unit
    local step=v.cheap and 2 or 1
    for row=1,15,step do
        local u=row/16
        local _,width=surface(v,u,0)
        local count=math.min(v.cheap and 2 or 4,math.floor(width/(1.61*s)))
        local spread=width/(count+.53)
        for j=-count,count do
            local x=j/(count+.48)
            local point=surface(v,u+range(-.018,.018),x)
            local along=(u-.45)*2
            local a=math.abs(point.X)/v.half
            local dist=ramp(math.sqrt(a*a+along*along*.46))
            local len=(v.len/16)*range(1.75,3.25)*(v.cheap and 1.36 or 1)
            local axis=V(x*.81+range(-.42,.42),range(-.11,.29),if u<.42 then -1 else 1)
            if (row+j)%3==1 then axis=-axis end
            local w=math.clamp(spread*range(1.17,1.56),.48*s,2.91*s)
            local hue=math.clamp(a*1.11+range(-.054,.054),.01,1)
            shard(v,point-V(0,range(.015,.18)*s,0),axis,V(w,range(.52,1.19)*s,len),
                .035+dist*.535,hue,false)
        end
    end
    -- A low crest over the spine, with angled splinters at the shoulders.
    for i=1,(v.cheap and 6 or 16) do
        local u=range(.31,.89)
        local x=range(.045,.87)*(i%2==0 and -1 or 1)
        local pos=surface(v,u,x)
        local axis=V(x*1.2,range(.55,1),range(.45,1.18)).Unit
        local len=s*range(1.55,3.42)
        shard(v,pos+axis*len*.28,axis,V(.32*len,.27*len,len),
            .08+.47*math.abs(x),math.abs(x),true)
    end
end

-- Branch the light across the frozen upper faces, out from one fissure.
local function veins(v)
    local function trace(nodes,start,step,thin)
        local prev
        for i,n in nodes do
            local point=surface(v,n[1],n[2])+V(0,.48*v.unit,0)
            if prev then
                local p=take(v,"GemFault")
                p.Material=Enum.Material.Neon
                p.Color=ice
                table.insert(v.lines,{p=p,a=prev,b=point,start=start+(i-2)*step,thin=thin})
            end
            prev=point
        end
    end
    trace({{.91,.04},{.81,-.09},{.73,.09},{.64,-.035},{.54,.085},{.45,-.07},{.22,.04},{.07,0}},crack,.042)
    for _,sign in {-1,1} do
        local delay=sign<0 and .097 or .132
        trace({{.73,.09},{.65,.22*sign},{.73,.38*sign},{.70,.56*sign},{.78,.69*sign},{.82,.97*sign}},crack+delay,.034)
        if not v.cheap then
            trace({{.73,.38*sign},{.79,.44*sign},{.81,.34*sign},{.90,.57*sign}},crack+delay+.096,.033)
            trace({{.54,.085},{.55,.52*sign},{.45,.72*sign}},crack+.20,.036,true)
            trace({{.70,.56*sign},{.64,.72*sign},{.66,.91*sign}},crack+.27,.031,true)
            trace({{.81,-.09},{.84,.26*sign},{.87,.23*sign},{.9,.25*sign}},crack+.13,.036,true)
        end
    end
end

local function freeze(v,t)
    local lift=ease(t/.62)
    local frame=v.startFrame:Lerp(v.locked,lift)
    local flash=ease((t-1.27)/.15)
    for _,b in v.hull do
        local p=b.p
        local t0=.07+b.radius*.45
        local k=ease((t-t0)/.24)
        p.CFrame=frame*b.frame
        if k>.28 and not b.coated then
            b.coated=true
            for _,a in p:GetChildren() do
                if a:IsA("SurfaceAppearance") or a:IsA("Decal") or a:IsA("Texture") then a:Destroy() end
                if a:IsA("SpecialMesh") then a.TextureId="" end
            end
            if p:IsA("MeshPart") then p.TextureID="" end
            p.Material=Enum.Material.Glass
            p.Reflectance=.12
        end
        p.Color=b.tint:Lerp(b.ink,k):Lerp(white,flash*.5)
        p.Transparency=b.alpha+(1-b.alpha)*k*.24
    end
    for _,q in v.gems do
        local k=ease((t-q.at)/.26)
        if k<=0 then continue end
        local p=q.p
        local rise=if q.sliver then q.sz.Z*.29 else .29*v.unit
        p.Size=q.sz*math.max(.03,k)
        p.CFrame=frame*C(q.localPos-V(0,rise*(1-k),0))*q.rot
        p.Color=q.ink:Lerp(white,flash*.84)
        p.Material=if (k<.83 or flash>.47 or (q.sliver and q.tint.R<.5)) then Enum.Material.Neon else Enum.Material.SmoothPlastic
        p.Transparency=1-k*(q.sliver and .91 or 1)
    end
    for _,q in v.lines do
        local k=ease((t-q.start)/.06)
        if k<=0 then continue end
        local p=q.p
        local b=q.a:Lerp(q.b,k)
        p.CFrame=frame*CFrame.lookAt((q.a+b)*.5,q.b)
        local w=(.045+flash*.053)*v.unit*(q.thin and .57 or 1)
        p.Size=V(w,w,math.max(.015,(q.a-b).Magnitude+w*.5))
        p.Transparency=1-k
        p.Color=ice:Lerp(white,flash)
    end
end

local function release(v)
    v.broken=true
    for _,b in v.hull do b.p:Destroy() end
    table.clear(v.hull)
    for _,q in v.lines do q.p.Transparency=1 end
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
        p.Size=q.sz*V(1-.46*split,1-.10*split,1-.12*split)*(1-.72*fade)
        p.CFrame=C(q.pos)*v.locked.Rotation*q.rot*R(r.X,r.Y,r.Z)
        p.Color=white:Lerp(q.ink,ramp(t*6))
        local glint=math.abs(p.CFrame.UpVector:Dot(v.lightDir))^36
        p.Material=if glint>.60 or t<.045 then Enum.Material.Neon else Enum.Material.SmoothPlastic
        local near=eye and 1-ease(((eye-q.pos).Magnitude-2)/3) or 0
        p.Transparency=math.max(near,fade)
    end
end

local cues={{.04,"shard",.51,.74},{.28,"shard",.65,.99},{.57,"shard",.63,1.36},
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
    local light=ease(t/.70)*(1-ease(a/.4))
    local reduced=Root:GetAttribute("ReducedShake")
    v.kick=if reduced then 0 else 1.28*power*math.cos(45*a)-.24*math.exp(-math.abs(t-crack)*35)
    if v.grade then
        v.grade.TintColor=Color3.new(1-.19*light,1-.075*light,1)
        v.grade.Contrast=.13*light
        v.grade.Brightness=(.34*power-.06*light)*(reduced and .22 or 1)
        v.grade.Enabled=a<.6
    end
    v.light.Brightness=.98*light+power*7.5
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
    coat(v)
    veins(v)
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
