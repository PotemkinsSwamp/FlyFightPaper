-- Dragonfire. The copied plane ignites first. At impact its burning pieces
-- break outward through the gold. All motion is cosmetic and client-local.
local Dragon={}
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local rgb=Color3.fromRGB
local hot,gold,red,ash=rgb(255,244,156),rgb(255,162,12),rgb(255,59,4),rgb(47,32,36)
local impact=.46
local duration=2.18
local rand=Random.new()
local function between(lo,hi) return rand:NextNumber(lo,hi) end
local function ramp(x) return math.clamp(x,0,1) end
local function ease(x) x=ramp(x) return x*x*(3-2*x) end
local function side(i) return i%2==0 and 1 or -1 end
local flame="rbxasset://textures/particles/explosion01_core_main.dds"
local smoke="rbxasset://textures/particles/smoke_main.dds"
local shapes
function Dragon.prepare()
    shapes=require(script.Parent.PlaneTrails).meshShapes
end
function Dragon.release() shapes=nil end
function Dragon.keep(p)
    return p.Transparency<.98 and not p:GetAttribute("Mount") and not p.Name:find("Paw")
end

local function take(v,name,template)
    local p=props.take(name,template,v.group)
    table.insert(v.parts,p)
    p.Transparency=1
    return p
end

local function scatter(v)
    local count=v.cheap and 11 or 29
    local mesh=shapes.coin
    local frame=v.basis
    for i=1,count do
        local p=take(v,mesh and "DragonGold" or "DragonDisc",mesh and mesh.part)
        if not mesh then p.Shape=Enum.PartType.Cylinder end
        p.Material=Enum.Material.Metal
        p.Reflectance=.13
        local angle=2.39996*i+between(-.22,.22)
        local close=i<=3 and not v.cheap
        local r=close and 12 or between(9,23)
        -- The leading coins sweep past the two sides of the view.
        local speed=if close then V(side(i)*between(8,13),between(3,11),between(23,30))
            else V(math.cos(angle)*r,math.sin(angle)*r*.78+between(6,15),between(-14,13))
        local size=if close then 2.04 else between(1.02,1.89)
        local turn=frame*R(0,0,angle)
        local vel=frame:VectorToWorldSpace(speed)
        local pos=v.at+vel.Unit*1.3
        table.insert(v.coins,{part=p,vel=vel,pos=pos,sz=size*(mesh and mesh.unit or V(.145,1,1)),
            phase=between(-.5,.5),spin=side(i)*between(5.6,11.4),base=turn,
            axis=mesh and CFrame.identity or R(0,0,math.pi/2),start=between(0,.115),life=between(1.25,1.86),
            tone=rgb(255,rand:NextInteger(162,206),24),radius=size*.42,last=0})
    end
    for i=1,(v.cheap and 10 or 31) do
        local p=take(v,"DragonCinder")
        p.Material=Enum.Material.Neon
        local a=i*2.39996
        local dir=frame:VectorToWorldSpace(V(math.cos(a),math.sin(a),between(-.82,.82))).Unit
        table.insert(v.cinders,{p=p,dir=dir,speed=between(12,26),delay=between(0,.18),length=between(1.3,4.9),life=between(.62,1.62)})
    end
end

-- Turn the actual embossed Dragon Embers coins through the light. Sweep
-- their path so they glance off the desk instead of sinking through it.
local function shower(v,t,eye)
    for _,q in v.coins do
        local age=t-q.start
        if age<=0 then continue end
        local p=q.part
        if age>=q.life then p.Transparency=1 continue end
        local dt=age-q.last
        q.last=age
        local gravity=V(0,-32,0)
        local step=(q.vel+gravity*dt*.5)*dt
        q.vel+=gravity*dt
        local wall=not props.preview and not v.cheap and step.Magnitude>.001
            and workspace:Spherecast(q.pos,q.radius,step,solid)
        if wall then
            q.pos+=step.Unit*math.max(0,wall.Distance-.02)+wall.Normal*.03
            q.vel=(q.vel-wall.Normal*1.58*q.vel:Dot(wall.Normal))*.73
        else q.pos+=step end
        local rot=q.base*R(math.pi*.5+q.phase+age*q.spin,age*2,0)
        local h=(eye-q.pos).Unit+V(-.49,.76,.41)
        local glint=if h.Magnitude>.01 then math.abs(rot.UpVector:Dot(h.Unit))^16 else 0
        local f=ease((age-q.life+.34)/.34)
        p.Color=q.tone:Lerp(hot,math.max(glint,1-ramp(age*6)))
        p.Material=if glint>.62 then Enum.Material.Neon else Enum.Material.Metal
        p.Size=q.sz*(.45+.55*ramp(age*10))*(1-.64*f)
        p.Transparency=f
        p.CFrame=C(q.pos)*rot*q.axis
    end
    for _,q in v.cinders do
        local age=t-q.delay
        if age<=0 then continue end
        local k=ramp(age/q.life)
        local dist=q.speed*(1-math.exp(-3.6*age))*.76
        local pos=v.at+q.dir*dist+V(0,age*3-age*age*7,0)
        local width=.155-.11*k
        q.p.Size=V(width,width,.1+q.length*math.exp(-7*age))
        q.p.Color=hot:Lerp(gold,ramp(age*6)):Lerp(red,k)
        q.p.Transparency=ease((k-.45)/.55)
        q.p.CFrame=CFrame.lookAt(pos,pos+q.dir)
    end
end

-- Localized, depth-sorted lobes also render inside a ViewportFrame,
-- where engine particle emitters are unavailable.
local function wick(v,offset,dir,birth,life,size,soot)
    local p=take(v,soot and "DragonAsh" or "DragonFire")
    local d=p:FindFirstChildOfClass("Decal")
    if not d then
        d=Instance.new("Decal")
        d.Texture=soot and smoke or flame
        d.Face=Enum.NormalId.Front
        d.Parent=p
    end
    d.Transparency=1
    table.insert(v.wicks,{p=p,d=d,offset=offset,dir=dir,born=birth,life=life,size=size,soot=soot,
        seed=between(-1,1)})
end
local function kindle(v)
    if props.preview then
        -- The binder cannot show the additive particles. Keep a hot center
        -- behind the coins, with a smaller second wave in the foreground.
        for i=1,10 do
            local d=V(math.cos(i*2.4)*2.4,math.sin(i*2.4)*2.4,between(-1,1))
            wick(v,d*.24,d,impact+between(.06,.26),.93,13,false)
        end
    end
    -- Fire follows the length of the fuselage and licks along both wings.
    for i=0,(v.cheap and 3 or 9) do
        local x=i==0 and 0 or side(i)*math.ceil(i/2)*v.width/12
        local off=v.rot:VectorToWorldSpace(V(x,1.2,math.abs(x)*.30+((i%3==0) and 4.5 or .7)))
        wick(v,off,off*.28+V(0,2,0),.02+math.abs(x)*.024,.68,6.9,false)
    end
    for i=1,(v.cheap and 8 or 20) do
        local a=i*2.4
        local ray=v.basis:VectorToWorldSpace(V(math.cos(a),math.sin(a)*.74,between(-1,1)))
        local dir=ray*between(4,10)
        local birth=impact+between(0,.15)
        wick(v,ray,dir,birth,between(.77,1.28),between(7,12),false)
        if i%2==1 then
            wick(v,ray,dir*.89,birth+.17,between(1.10,1.40),between(8,15),true)
        end
    end
end
local function burn(v,t,eye)
    for _,q in v.wicks do
        local u=(t-q.born)/q.life
        if u<0 then continue end
        if u>=1 then q.d.Transparency=1 continue end
        local f=ease(u*1.43)
        local at=v.at+q.offset+q.dir*(1-(1-u)^4)+V(0,(q.soot and 10 or 5)*u*u,0)
        local grow=if q.soot then .28+.72*f else (.1+.9*ramp(u*5))*(1-u*.55)
        local w=q.size*grow
        q.p.Size=V(w,w*(q.soot and .93 or 1.23),.02)
        q.p.CFrame=CFrame.lookAt(at,eye)*R(0,0,q.seed*(.59+u))
        local fireColor=Color3.new(2.8,1.72,.52):Lerp(Color3.new(2,.75,.08),ease(u*1.75)):Lerp(red,ease((u-.52)*2.08))
        if props.preview then fireColor=Color3.new(fireColor.R*1.68,fireColor.G*1.68,fireColor.B*1.68) end
        q.d.Color3=if q.soot then rgb(153,57,17):Lerp(ash,ramp(u*3)) else fireColor
        q.d.Transparency=1-(q.soot and .50 or .91)*ramp(u*10)*(1-ease((u-.43)/.57))
    end
end

local function plume(v,texture,colors,num,life,speed,size,light)
    local e=Instance.new("ParticleEmitter")
    e.Enabled=false
    e.Texture=texture
    e.LightEmission,e.LightInfluence=light,0
    e.Brightness=light>0 and 1.55 or 1
    e.Color=colors
    e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,size*.38),NumberSequenceKeypoint.new(.22,size),
        NumberSequenceKeypoint.new(1,size*.12)})
    e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.06),NumberSequenceKeypoint.new(.35,.21),
        NumberSequenceKeypoint.new(1,1)})
    e.Acceleration=V(0,15,0)
    e.Lifetime=NumberRange.new(life*.56,life)
    e.Drag=2.1
    e.Speed=NumberRange.new(speed*.45,speed)
    e.SpreadAngle=Vector2.new(180,180)
    e.Rotation=NumberRange.new(-60,60)
    e.RotSpeed=NumberRange.new(-100,100)
    e.Parent=v.lamp
    e:Emit(num)
end
local function erupt(v)
    if props.preview then return end
    plume(v,smoke,ColorSequence.new(rgb(136,52,23),ash),v.cheap and 3 or 11,1.48,15,10,0)
    plume(v,flame,ColorSequence.new(gold,red),v.cheap and 14 or 33,1.13,27,11,.83)
    plume(v,flame,ColorSequence.new(hot,gold),v.cheap and 6 or 14,.75,15,13,.83)
    plume(v,smoke,ColorSequence.new(hot,gold),v.cheap and 3 or 8,.32,26,8,.84)
end

local function screen(v,age)
    local reduced=Root:GetAttribute("ReducedShake")==true
    local hit=age>=0 and math.exp(-age*11) or 0
    v.kick=if reduced then 0 else hit*math.cos(age*43)*1.30
    if not v.grade then return end
    local build=ramp(1+age/.38)*(1-ramp(age/.32))
    local heat=build*(reduced and .28 or .66)
    v.grade.TintColor=Color3.new(1,1-.18*heat,1-.42*heat)
    v.grade.Contrast=heat*.19
    v.grade.Saturation=.24*heat
    v.grade.Brightness=hit*(reduced and .06 or .26)-.055*heat
    v.grade.Enabled=build+hit>.001
end
local sounds={{0,"fire",.88,.79},{impact,"comboSlam",.68,.83},{impact,"kill",1.8,.61},
    {impact+.12,"coinBurst",1.16,1.13},{impact+.39,"chestMetal",.65,1.35}}
function Dragon.finish(model,v)
    if v.grade then v.grade:Destroy() end
    for _,p in v.parts do props.put(p) end
    v.group:Destroy()
end
function Dragon.advance(model,v,now)
    local t=now-v.start
    if t>=duration or not model.Parent then Dragon.finish(model,v) return true end
    local age=t-impact
    local camera=workspace.CurrentCamera
    local eye=if props.preview or not camera then v.at+V(0,10,40) else camera.CFrame.Position
    if age>=0 and not v.burst then
        v.burst=true
        erupt(v)
    end
    local crush=ease((t-.23)/.23)
    local heat=ease(t/.39)
    local vanish=ease(age/.39)
    for _,b in v.plane do
        local p=b.part
        local a=math.max(0,age)
        local pos=b.offset*(1-.34*crush)+b.vel*(1-math.exp(-5*a))*.26+V(0,crush-a*a*14,0)
        p.CFrame=C(v.at+pos)*R(b.spin*a,0,b.spin*a*.52)*b.rot
        p.Size=b.size*(1-.15*crush)*(1-.97*vanish)
        p.Color=b.color:Lerp(gold,.88*heat):Lerp(red,vanish)
        p.Transparency=b.alpha+(1-b.alpha)*vanish
    end
    if vanish>=1 and #v.plane>0 then
        for _,b in v.plane do b.part:Destroy() end
        table.clear(v.plane)
    end
    local flash=if age<0 then heat*.44 else math.exp(-age*6)
    v.light.Brightness=flash*9
    v.light.Range=15+flash*16
    v.light.Color=red:Lerp(hot,flash)
    burn(v,t,eye)
    if v.burst then shower(v,age,eye) end
    screen(v,age)
    local follow=math.clamp(age,0,1.42)
    v.focus=v.at+V(0,crush+math.min(1,follow*2)*2.1-7*follow*follow,0)
    remains[model]=v.focus
    while sounds[v.cue] and t>=sounds[v.cue][1] do
        local cue=sounds[v.cue]
        if not props.preview and (not v.cheap or v.mine) and t-cue[1]<.15 then
            local snd=require(script.Parent.Audio).play(cue[2],v.at,155,nil,cue[4])
            if snd then snd.Volume*=cue[3] end
        end
        v.cue+=1
    end
end

function Dragon.start(model,cf,parts,parent,cheap)
    local group=Instance.new("Folder",parent)
    group.Name="Dragonfire"
    local mine=model.Name==myId and not props.preview
    local flat=cf.LookVector*V(1,0,1)
    local frame=CFrame.lookAt(Vector3.zero,flat.Magnitude>.01 and flat.Unit or -Vector3.zAxis)
    local v={group=group,parts={},plane={},coins={},wicks={},cinders={},rot=cf.Rotation,basis=frame,
        start=os.clock(),mine=mine,cheap=cheap,at=cf.Position,cue=1,width=12}
    for _,p in parts do
        p.Parent=group
        local offset=p.Position-cf.Position
        v.width=math.clamp(math.max(v.width,p.Size.X,2*math.abs(offset:Dot(cf.RightVector))),12,22)
        local dir=offset+rand:NextUnitVector()*2
        table.insert(v.plane,{part=p,offset=offset,rot=p.CFrame.Rotation,size=p.Size,alpha=p.Transparency,
            color=p.Color,spin=between(-14,14),vel=dir.Unit*between(17,33)})
    end
    -- Keep the emitter carrier out of the pool. It owns the short-lived FX.
    local lamp=Instance.new("Part")
    lamp.Name="DragonFlash"
    lamp.Size=V(.2,.2,.2)
    lamp.Anchored,lamp.CanTouch,lamp.CanQuery,lamp.CanCollide,lamp.CastShadow=true,false,false,false,false
    lamp.Transparency=1
    lamp.Position=cf.Position+V(0,2,0)
    lamp.Parent=group
    v.lamp=lamp
    v.light=Instance.new("PointLight",lamp)
    if mine then
        v.grade=Instance.new("ColorCorrectionEffect")
        v.grade.Name="DragonHeat"
        v.grade.Parent=workspace.CurrentCamera
    end
    kindle(v)
    scatter(v)
    model:SetAttribute("FoldVisualStart",v.start)
    Dragon.advance(model,v,v.start)
    return v
end
return Dragon
