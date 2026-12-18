-- Client presentation. A copy of the current plane is held at the fold point.
-- The cotton and enamel come from the same approved art as the skin and trail.
local Burst={}
local active,pool={},{}
local buttons
local white=Color3.fromRGB(255,251,232)
local red=Color3.fromRGB(238,35,54)
local fabric={red,Color3.fromRGB(255,182,10),Color3.fromRGB(244,42,149),Color3.fromRGB(34,94,193)}
local axis=CFrame.lookAlong(Vector3.zero,Vector3.new(.39,.72,-1).Unit).Rotation:Inverse()
local finishes={BUTTON_FINISHES}
local localId=tostring(game.Players.LocalPlayer.UserId)
local seconds=1.55
local vec=Vector3.new
local function clamp(t) return math.clamp(t,0,1) end
local function ease(x) return 1-(1-clamp(x))^3 end
local function prepare()
    if buttons~=nil then return end
    buttons=false
    task.spawn(function()
        local ok,mesh=pcall(function()
            return game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri("BUTTON_MESH"),
                {CollisionFidelity=Enum.CollisionFidelity.Box})
        end)
        if not ok then buttons=nil return end
        buttons=mesh
        local previews={}
        for _,id in finishes do
            local sample=mesh:Clone()
            sample.TextureID=id
            table.insert(previews,sample)
        end
        game:GetService("ContentProvider"):PreloadAsync(previews)
        for _,sample in previews do sample:Destroy() end
    end)
end
local function get(kind,template,group)
    local bucket=pool[kind]
    local p=bucket and table.remove(bucket)
    if not p then
        p=template and template:Clone() or Instance.new("Part")
        p.Name=kind
        p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false
    end
    p.Transparency=0
    p.Parent=group
    return p
end
local function put(p)
    if p:FindFirstChild("Fleece") then p.Fleece:Clear() end
    local bucket=pool[p.Name]
    if not bucket then bucket={} pool[p.Name]=bucket end
    if #bucket>=48 then p:Destroy() else p.Parent=nil table.insert(bucket,p) end
end
local function piece(group,kind,color,size)
    local p=get(kind,nil,group)
    p.Color,p.Size,p.Material=color,size,Enum.Material.SmoothPlastic
    return p
end
-- The white and red wraps follow a continuous three-dimensional Bezier loop.
local stripes={}
for i=0,7 do
    local c=if i%2==0 then red else white
    table.insert(stripes,ColorSequenceKeypoint.new(i/8,c))
    table.insert(stripes,ColorSequenceKeypoint.new((i+1)/8-(i==7 and 0 or .002),c))
end
local braid=ColorSequence.new(stripes)
local function cord(group)
    local p=get("Twine",nil,group)
    p.Transparency=1
    if not p:FindFirstChild("A1") then
        local prev
        for i=1,4 do
            local a=Instance.new("Attachment")
            a.Name="A"..i
            a.Parent=p
            if prev then
                local b=Instance.new("Beam")
                b.Name="Thread"..i
                b.Color,b.Segments,b.FaceCamera=braid,24,true
                b.LightInfluence,b.LightEmission=0,0
                b.Attachment0,b.Attachment1=prev,a
                b.Transparency=NumberSequence.new(0)
                b.Parent=p
            end
            prev=a
        end
    end
    return p
end
local function loop(p,cf,len,height,width,age)
    p.CFrame=cf
    local bend=math.sin(age*5)*height*.24
    p.A1.CFrame=CFrame.Angles(0,0,.36)
    p.A2.CFrame=CFrame.new(len*.61,bend,.42)*CFrame.Angles(0,0,1.28)
    p.A3.CFrame=CFrame.new(len*.42,height*.18+bend,-.44)*CFrame.Angles(0,0,-1.05)
    p.A4.CFrame=CFrame.new(len,bend*1.9,-.1)*CFrame.Angles(0,0,.65+age)
    for i=2,4 do
        local b=p["Thread"..i]
        b.Width0,b.Width1=width,width
        b.CurveSize0=if i==2 then len*.31 else height
        b.CurveSize1=if i==3 then height else len*.24
    end
end
local function patch(group,n,s,cheap)
    local blocks={}
    local function stitch(col,x,y,w,h,d,angle)
        local p=piece(group,"Patch",col,vec(w,h,d)*s)
        table.insert(blocks,{p,CFrame.new(x*s,y*s,0)*CFrame.Angles(0,0,angle)})
    end
    local hue=fabric[n]
    stitch(hue,0,0,1,.86,.05,0)
    if not cheap then
        if n==1 or n==2 then
            for _,i in {-.23,.23} do
                stitch(hue:Lerp(white,.52),i,0,.18,.86,.062,0)
                stitch(hue:Lerp(white,.37),0,i,.99,.14,.071,0)
            end
        end
        for _,side in {-1,1} do
            for j=-1,1 do
                stitch(white,side*.478,.25*j,.19,.043,.095,.28*side)
                stitch(white,.3*j,side*.415,.046,.18,.091,-.32*side)
            end
        end
    end
    return blocks
end
local function finish(model,v)
    for _,entry in v.plane do entry[1]:Destroy() end
    for _,piece in v.loose do
        if piece.patch then
            for _,b in piece.patch do put(b[1]) end
        else put(piece.part) end
    end
    v.group:Destroy()
    active[model]=nil
    if model.Parent then model:SetAttribute("FoldVisualDone",true) end
end
local function advance(model,v,now)
    local t=now-v.start
    if not model.Parent or t>=seconds then finish(model,v) return end
    local k=ease(t/.50)
    local fade=clamp((t-.46)/.34)
    for _,entry in v.plane do
        local p,from,sz,twist,alpha=table.unpack(entry)
        if fade>=1 then p:Destroy() else
            p.CFrame=v.cf*CFrame.new(from.Position*(1-k*.63))*twist:Lerp(CFrame.identity,1-k)*from.Rotation
            p.Size=sz*(1-.40*k)
            p.Transparency=alpha+(1-alpha)*fade
        end
    end
    if fade>=1 then table.clear(v.plane) end
    if t>=.18 and not v.pop then
        v.pop=true
        v.stars:Emit(17)
        local a=require(script.Parent.Audio)
        for _,cue in {{"gumPop",.22},{"magicFlutter",.25}} do
            local snd=a.play(cue[1],v.cf.Position,155)
            if snd then snd.Volume*=cue[2] end
        end
    end
    local f=clamp((t-1.00)/.55)
    v.light.Brightness=ease((t-.12)/.2)*(1-f)*2.65
    for _,q in v.loose do
        local age=math.max(0,t-q.delay)
        local grow=ease(age/.145)
        local progress=1-math.exp(-3.5*age)
        local dissolve=clamp((t-1.03-q.delay*.55)/.32)
        if q.thread then
            local len=math.max(.02,progress*q.radius)
            loop(q.part,v.cf*CFrame.new(0,0,3*grow)*q.rot*CFrame.new(f*len*.4,0,0),len*(1-.4*f),len*.30,
                math.max(0,grow*(1-f*f)*.3*v.scale),age)
        else
            local pos=q.offset*progress+vec(0,math.sin(age*5+q.phase)*.43*grow-age*age*q.drop,0)
            local cf=v.cf*CFrame.new(pos)*q.rot*CFrame.Angles(q.spin*age,age*(q.patch and .85 or 1.08),age*q.roll)
            if q.patch then
                for _,b in q.patch do
                    b[1].CFrame=cf*b[2]
                    b[1].Transparency=math.max(1-grow,dissolve)
                end
            else
                local p=q.part
                p.CFrame=cf*q.face
                p.Size=q.size*math.max(.015,grow*(1-.75*dissolve))
                p.Transparency=math.max(1-grow,dissolve,if q.fleece then .22 else 0)
                if q.down and grow>.65 then q.down:Emit(3) q.down=nil end
            end
        end
    end
end
function Burst.start(model,cf,parts,parent,tuft)
    local mine=model.Name==localId
    local camera=workspace.CurrentCamera
    local distance=camera and (camera.CFrame.Position-cf.Position).Magnitude or 0
    local cheap=Root:GetAttribute("Quality")=="Low" or not mine and (distance>90 or next(active)~=nil)
    local scale=1.23*math.clamp((model:GetAttribute("ContactSize") or vec(16,6,16)).X/16,.84,1.24)
    local group=Instance.new("Folder")
    group.Name="StuffingBurst"
    group.Parent=parent
    local right=cf.RightVector
    local normal=Vector3.yAxis:Cross(right)
    if normal.Magnitude<.1 then normal=cf.LookVector end
    local frame=CFrame.lookAlong(cf.Position,normal.Unit)*CFrame.Angles(-.38,0,0)
    local rng=Random.new(235)
    local function rand(a,b) return rng:NextNumber(a,b) end
    local v={group=group,cf=frame,plane={},loose={},scale=scale,start=os.clock()}
    active[model]=v
    for _,part in parts do
        part.CastShadow=false
        table.insert(v.plane,{part,frame:ToObjectSpace(part.CFrame),part.Size,
            CFrame.Angles(rand(-.85,.85),rand(-.65,.65),rand(-1.6,1.6)),part.Transparency})
    end
    local function item(angle,radius,delay)
        local q={delay=delay,phase=rand(0,6),drop=rand(1.3,3.6),spin=rand(-2.6,2.6),roll=rand(-4,4),
            face=CFrame.identity,rot=CFrame.Angles(rand(-.4,.4),rand(-.6,.6),angle),
            offset=vec(math.cos(angle)*radius,math.sin(angle)*radius*.65+1.3,rand(-5,5))*scale}
        table.insert(v.loose,q)
        return q
    end
    local core=piece(group,"Glow",white,vec(.1,.1,.1))
    core.Transparency=1
    core.CFrame=frame*CFrame.new(0,2,6)
    local light=Instance.new("PointLight")
    light.Range=26
    light.Color=Color3.fromRGB(255,246,233)
    light.Brightness=0
    light.Parent=core
    v.light=light
    for i=1,cheap and 13 or 32 do
        local q=item(i*2.4,rand(1.2,12),rand(.105,.30))
        local p=get(tuft and "Fluff" or "Tuft",tuft,group)
        if tuft then p.TextureID="" else p.Shape=Enum.PartType.Ball end
        p.Material=Enum.Material.SmoothPlastic
        p.Color=white
        q.fleece=true
        if not cheap or i<=9 then
            local down=p:FindFirstChild("Fleece")
            if not down then
                down=Instance.new("ParticleEmitter")
                down.Name="Fleece"
                down.Texture="rbxasset://textures/particles/smoke_main.dds"
                down.Color=ColorSequence.new(white)
                down.LightInfluence=0
                down.Rate=0
                down.Speed=NumberRange.new(0,.28)
                down.LockedToPart=true
                down.Lifetime=NumberRange.new(.84,1.1)
                down.Rotation=NumberRange.new(-180,180)
                down.RotSpeed=NumberRange.new(-68,68)
                down.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.4),NumberSequenceKeypoint.new(.35,3.5),NumberSequenceKeypoint.new(1,2)})
                down.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.4),NumberSequenceKeypoint.new(.65,.45),NumberSequenceKeypoint.new(1,1)})
                down.Parent=p
            end
            q.down=down
        end
        q.part=p
        local s=rand(.82,2.8)*scale
        q.size=vec(s,.85*s,s)
    end
    for i=1,cheap and 3 or 6 do
        local a=math.pi*2*i/(cheap and 3 or 6)+.02
        local q=item(a,rand(11.8,14),.17+.011*i)
        q.offset=vec(q.offset.X,q.offset.Y,2.4+rand(0,1.3))
        local p=get(buttons and "Enamel" or "Disc",buttons,group)
        q.part=p
        local d=rand(2.55,3.35)*scale
        if buttons then
            p.Color=Color3.new(1,1,1)
            p.TextureID=finishes[(i-1)%#finishes+1]
            p.Material=Enum.Material.SmoothPlastic
            q.face=axis
            q.size=buttons.MeshSize*(d/math.max(buttons.MeshSize.X,buttons.MeshSize.Y,buttons.MeshSize.Z))
        else
            p.Shape=Enum.PartType.Cylinder p.Color=fabric[(i-1)%4+1]
            q.face=CFrame.Angles(0,math.pi/2,0)
            q.size=vec(.26,d,d)
        end
        q.spin,q.rot=rand(-.55,.55),CFrame.Angles(.18,-.64,a)
    end
    for i=1,cheap and 2 or 4 do
        local q=item(i*math.pi/2+.76,rand(11,14.5),.156+.009*i)
        q.patch=patch(group,i,rand(2.6,3.35)*scale,cheap)
        q.spin=rand(-.62,.62)
        q.rot=CFrame.Angles(.08,-.53,i*math.pi/2+.36)
        q.offset=vec(q.offset.X,q.offset.Y,2)
    end
    for i=1,cheap and 2 or 4 do
        local q=item(i*math.pi/2+.15,1,.20)
        q.rot=CFrame.Angles(.035*i,.08,i*math.pi/2+.22)
        q.thread=true
        q.radius=(if i%2==0 then 16.8 else 11.5)*scale
        q.part=cord(group)
    end
    local sparks=Instance.new("ParticleEmitter")
    sparks.Name="Foil"
    sparks.Rate=0
    sparks.Texture="rbxassetid://120331771075457"
    sparks.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.38),NumberSequenceKeypoint.new(.3,.92),NumberSequenceKeypoint.new(1,0)})
    sparks.Lifetime=NumberRange.new(.76,1.24)
    sparks.Rotation=NumberRange.new(-110,110)
    sparks.RotSpeed=NumberRange.new(-180,180)
    sparks.Speed=NumberRange.new(13,31)
    sparks.Drag=2.2
    sparks.SpreadAngle=Vector2.new(180,180)
    sparks.Acceleration=vec(0,-9,0)
    sparks.Parent=core
    v.stars=sparks
    model:SetAttribute("FoldVisualStart",v.start)
    advance(model,v,v.start)
end
function Burst.step(now)
    for model,v in active do advance(model,v,now) end
end
function Burst.prepare() prepare() end
return Burst
