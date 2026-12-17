-- FlightTest only. All three pieces use SkinShapes' visual-only attachment.
local Paws={}
local spec=game:GetService("HttpService"):JSONDecode([==[PAW_DATA]==])
local Aircraft=require(Root.Shared.Aircraft)
local slots={}
local function vec(a) return Vector3.new(a[1],a[2],a[3]) end
local function smooth(t)
    t=math.clamp(t,0,1)
    return t*t*(3-2*t)
end
local function joint(s,lift,sway,roll)
    return s.at*CFrame.new(0,-(.704+.009*lift)*s.k,(-.064-.105*lift)*s.k)
        *CFrame.Angles(-(math.pi+.065)*(1-lift)+sway,0,roll)
end
local function glowSource(heart,k,texture)
    local source=Instance.new("Attachment")
    source.Name="PalmLight"
    source.Position=Vector3.new(0,.009,-.112)*k
    source.Parent=heart
    local function glow(name,radius,start,peak,finish)
        local p=Instance.new("ParticleEmitter")
        p.Name=name
        p.Texture=texture:gsub("Fleece%.png$",name..".png")
        p.Size=NumberSequence.new(radius*k)
        p.Transparency=NumberSequence.new({
            NumberSequenceKeypoint.new(0,1-start),
            NumberSequenceKeypoint.new(.15,1-peak),
            NumberSequenceKeypoint.new(.56,1-finish),
            NumberSequenceKeypoint.new(1,1)
        })
        p.LightEmission=1
        p.LightInfluence=0
        p.Speed=NumberRange.new(0)
        p.LockedToPart=true
        p.Lifetime=NumberRange.new(.21)
        p.Rate=0
        p.Enabled=false
        p.Parent=source
        return p
    end
    local center=glow("Core",.256,1,1,.73)
    local haze=glow("Aura",.74,.69,.86,.72)
    haze.Color=ColorSequence.new(Color3.fromRGB(151,68,255))
    haze.RotSpeed=NumberRange.new(48)
    haze.Rotation=NumberRange.new(-8,8)
    return source,center,haze
end
local function update(s,now,awake,bank)
    local elapsed=now-s.last
    local lift=smooth((now-s.start)/.108)*(1-smooth((elapsed-.22)/.26))
    local pulse=math.max(0,1-math.max(0,elapsed-.108)/.122)*lift
    local phase=now*3+s.seed
    local twitch=awake*(.105*math.sin(phase*5)+.055*math.sin(phase*8))
    local swing=(.079*math.sin(phase)+twitch)*(1-lift)
    local roll=(.085*math.sin(phase*.83)+bank*.18)*(1-lift)
    local palm=joint(s,lift,swing,roll)
    -- Curl inward during the return and fan the digits just before the
    -- palm faces forward. Only one hand is present even during the flip.
    local pose=1+math.floor(smooth((lift-.08)/.8)*(#spec.poses-1)+.5)
    if s.pose~=pose then
        local name=spec.poses[pose]
        local part=s.hand.Part1
        part:ApplyMesh(s.templates[name])
        part.Size=vec(spec.mesh[name].size)*s.k
        part.TextureID=s.texture
        part.CanCollide=false
        part.CanTouch=false
        part.CanQuery=false
        part.Massless=true
        s.center=CFrame.new(vec(spec.mesh[name].center)*s.k)
        s.pose=pose
    end
    s.hand.C0=palm*s.center
    s.heart.C0=palm*s.pad
    local strength=math.max(pulse,awake*(.26+.16*math.sin(phase*4)))
    s.light.Brightness=strength*1.65
    -- Flash from the exposed palm. Single, bounded pulses even during
    -- sustained fire. The light fades naturally as the fingers fold back.
    if lift>.82 and s.last>s.flash and now-s.flash>=.105 then
        s.flash=now
        s.core:Clear()
        s.halo:Clear()
        s.core:Emit(2)
        s.halo:Emit(1)
    end
    local heart=s.heart.Part1
    local lit=strength>.035
    if s.lit~=lit then
        s.lit=lit
        heart.Material=if lit then Enum.Material.Neon else Enum.Material.Fabric
        heart.TextureID=if lit then "" else s.texture
        if not lit then heart.Color=Color3.new(1,1,1) end
    end
    if lit then
        heart.Color=Color3.fromRGB(126,36,163):Lerp(Color3.fromRGB(157,83,255),strength)
    end
end
function Paws.clear(model)
    slots[model]=nil
end
function Paws.fired(model,slot)
    local row=slots[model]
    local s=row and row[slot]
    if not s or not s.hand.Parent then return end
    local now=workspace:GetServerTimeNow()
    if now-s.last>.22 then
        local previous=1-smooth((now-s.last-.22)/.26)
        -- Resume a returning paw at the same angle.
        s.start=now-.108*(.5-math.sin(math.asin(1-2*previous)/3))
    end
    s.last=now
end
function Paws.step(model,now,awake,bank)
    for _,s in slots[model] or {} do
        if s.hand.Parent and s.heart.Parent and s.heart.Part1 and s.light.Parent then
            update(s,now,awake,bank)
        end
    end
end
function Paws.wear(model,appearance,fitted,attach,meshOf,preview)
    local occupied={}
    for part in fitted.guns do
        local slot=tonumber(part.Name:match("^Mount(%d+)"))
        local look=part:GetAttribute("Look")
        if slot and spec.anchors[slot] and look then occupied[slot]=look end
    end
    if not next(occupied) then return false end
    if MythicalMotion.preparePaw then MythicalMotion.preparePaw() end
    local templates={}
    for name in spec.mesh do
        templates[name]=meshOf("Plush_paw/"..name)
        if not templates[name] then return false end
    end
    if not (model.Parent and appearance.Parent) then return false end
    local body=fitted.placed.body
    local scale=body[2].Z/spec.length
    local row={}
    local path="rbxasset://textures/firstfold_vault_paper/CursedPlush/SET/paw/Fleece.png"
    for slot,look in occupied do
        local point=vec(spec.anchors[slot])-vec(spec.middle)
        local k=scale*(spec.scale[look] or spec.defaultScale)
        local s={at=body[1]*CFrame.new(point*scale),k=k,seed=slot*1.73,last=-10,start=-10,texture=path,templates=templates,pose=1}
        local function draw(name,cf,moving)
            local part=templates[name]:Clone()
            part.Name="Skin-Paw"..slot.."-"..name
            part.Size=vec(spec.mesh[name].size)*k
            part.TextureID=path
            part.Material=Enum.Material.Fabric
            part.Color=Color3.new(1,1,1)
            part:SetAttribute("SkinPiece",true)
            local weld=attach(part,cf,moving)
            return weld,part
        end
        s.center=CFrame.new(vec(spec.mesh.Paw.center)*k)
        s.pad=CFrame.new(vec(spec.mesh.Pulse.center)*k)
        draw("Cuff",s.at*CFrame.new(vec(spec.mesh.Cuff.center)*k),false)
        local rest=joint(s,0,0,0)
        s.hand=draw("Paw",rest*s.center,true)
        local heart
        s.heart,heart=draw("Pulse",rest*s.pad,true)
        if not preview and s.hand and s.heart then
            local source,core,halo=glowSource(heart,k,path)
            s.core,s.halo,s.flash=core,halo,-10
            s.light=Instance.new("PointLight")
            s.light.Color=Color3.fromRGB(183,78,255)
            s.light.Brightness=0
            s.light.Range=.75*k
            s.light.Parent=source
            row[slot]=s
            local source=Aircraft.muzzleOffset(slot,model:GetAttribute("MountScale") or 1,look,Aircraft.fitOf(model))
            model:SetAttribute("SkinGunMove"..slot,(joint(s,1,0,0)*s.pad).Position-source)
        end
    end
    if next(row) then slots[model]=row end
    return occupied
end
return Paws
