-- Blossom Break. Hinges move the copied airframe into a folded bud, then
-- the paper flies out in layers. Reuses the trail meshes in both views.
local Bloom={}
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local rgb=Color3.fromRGB
local pi=math.pi
local impact=.69
local duration=2.62
local rng=Random.new()
local function range(a,b) return rng:NextNumber(a,b) end
local function ramp(t) return math.clamp(t,0,1) end
local function ease(t) t=ramp(t) return t*t*(3-2*t) end
local palette={rgb(255,140,182),rgb(255,212,227),rgb(240,82,141),rgb(255,175,202),rgb(255,236,243)}
local cream=rgb(255,245,207)
local blush=rgb(255,173,207)
local shapes
local uri="rbxasset://textures/crane_folds/"
local cache={}
local closed=false
local function load(name)
    local asset=game:GetService("AssetService")
    local ok,p=pcall(asset.CreateMeshPartAsync,asset,Content.fromUri(uri..name..".mesh"),
        {CollisionFidelity=Enum.CollisionFidelity.Box})
    if not ok then warn("Crane fold asset unavailable",name) return end
    if closed then p:Destroy() return end
    local sz=p.Size
    p.TextureID=uri.."Indigo.png"
    p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false
    cache[name]={part=p,unit=sz/math.max(sz.X,sz.Y,sz.Z)}
end
function Bloom.prepare()
    shapes=require(script.Parent.PlaneTrails).meshShapes
    for _,name in {"Bloom","Bud","Half"} do task.spawn(load,name) end
end
function Bloom.release()
    closed=true
    for _,entry in cache do entry.part:Destroy() end
    table.clear(cache)
    shapes=nil
end
function Bloom.keep(p)
    return p.Transparency<.98 and not (p.Name:match("^Mount") or p.Name:match("^SkinMount")
        or p.Name:match("^Skin%-gun") or p.Name:match("^Skin%-Paw"))
end

local function paper(v,key,mesh,color)
    local p=props.take(key,mesh and mesh.part,v.group)
    p.Material=Enum.Material.SmoothPlastic
    p.Color=color
    p.Reflectance=0
    p.Transparency=1
    table.insert(v.parts,p)
    return p
end
local function petal(v,color)
    if shapes.petal then return paper(v,"SakuraLeaf",shapes.petal,color) end
    -- Cold trail cache. Keep a usable flower until the mesh arrives.
    local p=paper(v,"SakuraBlank",nil,color)
    p.Shape=Enum.PartType.Ball
    return p
end
local function flower(i)
    return {ink=(i%3==0 or i==1 or i==5) and "Indigo" or "Rose",
        phase=range(-pi,pi),spin=range(1,3.4)*(i%2==1 and 1 or -1)}
end

local function pose(v,f,frame,width,open,fade)
    local stage=if open<.08 then "Bud" elseif open<.60 then "Half" else "Bloom"
    if not cache[stage] then stage="Bloom" end
    local entry=cache[stage]
    if not entry then return end
    if f.stage~=stage then
        if f.part then f.part.Transparency=1 end
        f.stage=stage
        f.part=paper(v,"Crane"..stage,entry,Color3.new(1,1,1))
        f.part.TextureID=uri..f.ink..".png"
    end
    local p=f.part
    local cupped=math.max(0,1-open)
    local factor=if stage=="Bud" then .66 elseif stage=="Half" then .83 else 1
    p.Size=entry.unit*math.max(.04,width*factor)*V(1,1+.33*cupped,1)
    p.CFrame=frame
    p.Transparency=fade
end
-- The first pair flies towards the spectator's left and right. The rest
-- spread in depth and tumble down at different rates as they lose speed.
local function seed(v)
    local count=v.cheap and 10 or 24
    for i=1,count do
        local large=i<=(v.cheap and 2 or 6)
        local f=flower(i)
        local a=i*2.39996+range(-.18,.18)
        local radius=range(9,21)
        local x,y,z=math.cos(a)*radius,math.sin(a)*radius*.62+range(2,7),range(-13,12)
        if i==1 then x,y,z=0,1.8,1
        elseif i==2 then x,y,z=-13,3,18
        elseif i==3 then x,y,z=14,-2,15
        elseif i==4 then x,y,z=6.4,10,8
        elseif i==5 then x,y,z=-6,8,4
        elseif i==6 then x,y,z=-5,-6,5 end
        f.dir=v.basis:VectorToWorldSpace(V(x,y,z))
        f.delay=if i==1 then 0 elseif large then range(.018,.063) else range(.03,.16)
        f.size=if i==1 then 7.6 elseif large then range(4.7,5.75) else range(2.45,3.9)
        f.life=if i==1 then 1.71 else range(1.31,1.72)
        f.tilt=large and .49 or 1.15
        f.fall=range(4,8)
        f.roll=range(-1,1)
        v.flowers[i]=f
    end
    for i=1,(v.cheap and 12 or 35) do
        local tint=if i%8==0 then rgb(94,113,207) else palette[i%5+1]
        local p=petal(v,tint)
        local a=i*2.4
        local dir=v.basis:VectorToWorldSpace(V(math.cos(a),math.sin(a)*.78,range(-.73,.91)))
        table.insert(v.loose,{p=p,dir=dir*range(8,24),size=range(.78,1.87),phase=a,spin=range(4,10),
            life=range(1.02,1.77),delay=range(.02,.14)})
    end
    for i=1,(v.cheap and 7 or 15) do
        local p=paper(v,"SakuraRay",nil,i%2==0 and cream or blush)
        p.Material=Enum.Material.Neon
        local angle=i*2.4
        table.insert(v.rays,{p=p,dir=v.basis:VectorToWorldSpace(V(math.cos(angle),math.sin(angle),range(-.4,.4))).Unit,
            size=range(8,18)})
    end
end

local function petals(v,t)
    for i,f in v.flowers do
        local age=t-f.delay
        if i==1 and t<0 then
            local wrap=ease((t+.36)/.22)
            if wrap>0 then
                local scale=4.75+.26*math.cos(t*26)
                pose(v,f,C(v.at)*v.basis*R(.20+t*.65,t*5,0),scale,.01,1-wrap)
            end
        elseif age>=0 then
            local fly=1-math.exp(-5.8*age)
            local sway=V(math.sin(age*4+f.phase)*2.6,math.cos(age*3.2+f.phase)*1.6,math.sin(age*2)*1.2)
            local pos=v.at+f.dir*fly+sway*age-V(0,f.fall*age*age,0)
            -- Tilt the face towards the rear initially. Each bloom then rolls freely.
            local open=1-math.exp(-10*age)*math.cos(age*14)
            local spin=if i==1 then .8*age else f.phase+age*f.spin
            local tilt=if i==1 then .20+.85*fly+age*.32 else 1.16+f.tilt*math.sin(age*3+f.phase)
            local frame=C(pos)*v.basis*R(tilt,0,f.roll*age)*R(0,spin,0)
            local fade=ease((age-f.life+.37)/.37)
            local width=f.size*(i==1 and (.66+.34*open) or (.10+.90*open))*(1-.63*fade)
            pose(v,f,frame,width,open,fade)
        end
    end
    for _,q in v.loose do
        local a=t-q.delay
        if a<0 or q.gone then continue end
        if a>=q.life then q.p.Transparency=1 q.gone=true continue end
        local k=a/q.life
        local wave=a*q.spin+q.phase
        local pos=v.at+q.dir*(1-math.exp(-6.8*a))+V(math.sin(wave)*2*a,4*a-8*a*a,math.cos(wave)*a)
        q.p.CFrame=C(pos)*R(wave,2*wave,q.phase+a)
        q.p.Size=V(1,.124,.55)*q.size*(.22+.78*ramp(a*11))
        q.p.Transparency=ease((k-.64)/.36)
    end
    for _,q in v.rays do
        local a=if t<0 then ramp(1+t/.23) else ramp(t/.48)
        local length=if t<0 then 2.7*math.sin(a*pi) else 7*math.sin(pi*a^.44)
        local dist=q.size*(t<0 and (1-a)*.52 or 1-(1-a)^4)
        local pos=v.at+q.dir*dist
        q.p.CFrame=CFrame.lookAt(pos,pos+q.dir)
        q.p.Size=V(.10,.125,math.max(.01,length))
        q.p.Transparency=if t<0 then 1-.74*math.sin(a*pi) else ease(a)
    end
end

local function crease(v,t)
    if #v.hull==0 then return end
    local pleat=ease((t-.055)/.19)
    local tuck=ease((t-.22)/.18)
    local pinch=ease((t-.355)/.17)
    local fade=ease((t-.405)/.137)
    local roll=R(.14*tuck,1.12*pinch,-.09*math.sin(t*12)*pleat)
    local scale=1-.88*pinch
    local frame=C(v.at)*v.rot*roll
    for _,b in v.hull do
        local hinge=if b.side~=0 then R(0,0,b.side*pleat*2.05)
            else R(b.endSign*tuck*1.9,0,0)
        local part=b.part
        local folded=b.pivot*hinge*b.rest
        part.CFrame=frame*C(folded.Position*scale)*folded.Rotation
        part.Size=b.size*scale
        part.Transparency=b.alpha+(1-b.alpha)*fade
        part.Color=b.tint:Lerp(blush,pinch*.85)
    end
    if fade>=1 then
        for _,b in v.hull do b.part:Destroy() end
        table.clear(v.hull)
    end
end
local function pulse(v)
    if props.preview then return end
    local e=Instance.new("ParticleEmitter")
    e.Texture="rbxasset://textures/particles/sparkles_main.dds"
    e.Enabled=false
    e.LightEmission,e.LightInfluence=.86,0
    e.Color=ColorSequence.new(cream,blush)
    e.Lifetime=NumberRange.new(.48,1.17)
    e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.35,.1),NumberSequenceKeypoint.new(1,1)})
    e.Size=NumberSequence.new(2.2,.14)
    e.Speed=NumberRange.new(18,67)
    e.Drag=3.4
    e.SpreadAngle=Vector2.new(180,180)
    e.Rotation=NumberRange.new(-180,180)
    e.RotSpeed=NumberRange.new(-120,120)
    e.Parent=v.lamp
    e:Emit(v.cheap and 14 or 56)
end
local cues={{.055,"foldFlap",.94,1.15},{.217,"foldFlap",.77,1.47},{.345,"foldScrunch",.65,1.58},
    {impact,"comboSlam",.93,1.05},{impact,"petal",.94,.8},{impact+.058,"chestPaper",.82,1.18},
    {impact+.135,"purchase",.66,1.55}}
function Bloom.finish(model,v)
    if v.grade then v.grade:Destroy() end
    for _,p in v.parts do props.put(p) end
    v.group:Destroy()
end
function Bloom.advance(model,v,now)
    local t=now-v.start
    if t>=duration or not model.Parent then Bloom.finish(model,v) return true end
    local age=t-impact
    local hit=age>=0 and math.exp(-age*10) or 0
    local pinch=ramp(1+age/.34)*(1-ease(age/.34))
    local reduced=Root:GetAttribute("ReducedShake")
    v.kick=if reduced then 0 else 1.33*hit*math.cos(age*44)-.21*math.exp(-math.abs(t-.394)*34)
    if v.grade then
        v.grade.TintColor=Color3.new(1,1-.19*pinch,1-.075*pinch)
        v.grade.Saturation=.27*pinch
        v.grade.Contrast=pinch*.115
        v.grade.Brightness=(.30*hit-.066*pinch)*(reduced and .23 or 1)
        v.grade.Enabled=age<.68
    end
    v.light.Brightness=pinch*2.8+hit*6
    v.light.Range=12+hit*16
    if age>=0 and not v.burst then v.burst=true pulse(v) end
    crease(v,t)
    petals(v,age)
    local a=math.clamp(age,0,1.46)
    v.focus=v.at+V(0,2.3*(1-math.exp(-4.5*a))-4.3*a*a,0)
    remains[model]=v.focus
    while cues[v.cue] and t>=cues[v.cue][1] do
        local cue=cues[v.cue]
        if not props.preview and (not v.cheap or v.mine) and t-cue[1]<.14 then
            local snd=require(script.Parent.Audio).play(cue[2],v.at,155,nil,cue[4])
            if snd then snd.Volume*=cue[3] end
        end
        v.cue+=1
    end
end
function Bloom.start(model,cf,parts,parent,cheap)
    local group=Instance.new("Folder",parent)
    group.Name="BlossomBreak"
    local mine=model.Name==myId and not props.preview
    local flat=cf.LookVector*V(1,0,1)
    local basis=CFrame.lookAt(Vector3.zero,flat.Magnitude>.01 and flat.Unit or -Vector3.zAxis)
    local v={parts={},group=group,hull={},flowers={},loose={},rays={},at=cf.Position,rot=cf.Rotation,basis=basis,
        start=os.clock(),mine=mine,cue=1,cheap=cheap}
    for _,p in parts do
        p.Parent=group
        local h=cf:ToObjectSpace(p.CFrame)
        local pos=h.Position
        local side=if math.abs(pos.X)>.62 and (p.Name:lower():find("wing") or math.abs(pos.X)>math.abs(pos.Z)*.48) then math.sign(pos.X) else 0
        local tip=if math.abs(pos.Z)>1.4 then -math.sign(pos.Z) else 0
        local pivot=if side~=0 then C(.37*side,.66,0) else C(0,0,-tip*.95)
        table.insert(v.hull,{part=p,pivot=pivot,rest=pivot:ToObjectSpace(h),size=p.Size,side=side,
            alpha=p.Transparency,tint=p.Color,endSign=tip})
    end
    local lamp=Instance.new("Part",group)
    lamp.Name="BlossomFlash"
    lamp.Size=V(.2,.2,.2)
    lamp.Anchored,lamp.CanCollide,lamp.CanTouch,lamp.CanQuery,lamp.CastShadow=true,false,false,false,false
    lamp.Position=v.at+V(0,1.6,0)
    lamp.Transparency=1
    v.lamp=lamp
    v.light=Instance.new("PointLight",lamp)
    v.light.Color=blush
    if mine then
        v.grade=Instance.new("ColorCorrectionEffect")
        v.grade.Name="BlossomLight"
        v.grade.Parent=workspace.CurrentCamera
    end
    seed(v)
    model:SetAttribute("FoldVisualStart",v.start)
    Bloom.advance(model,v,v.start)
    return v
end
return Bloom
