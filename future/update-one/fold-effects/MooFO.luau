-- MooFO. The cow from Beam Rings gets its turn at the controls.
local Moo={needsPlane=true}
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local rgb=Color3.fromRGB
local green,mint,white=rgb(48,255,118),rgb(121,255,194),rgb(215,255,230)
local grip,catch,launch,finish=.57,1.79,2.14,2.68
local function ramp(x) return math.clamp(x,0,1) end
local function ease(x) x=ramp(x) return x*x*(3-2*x) end
local function pulse(t) return t>=0 and math.exp(-t*12)*math.cos(42*t) or 0 end
local stock,shapes
function Moo.prepare()
    stock=Root.Assets.TrailCow:GetChildren()
    shapes=require(script.Parent.PlaneTrails).meshShapes
end
function Moo.release() stock,shapes=nil,nil end
function Moo.keep(p)
    return p.Transparency<.98 and not (p.Name:match("^Mount") or p.Name:match("^SkinMount")
        or p.Name:match("^Skin%-gun") or p.Name:match("^Skin%-Paw") or p.Name:match("^SkinBooster"))
end

local function take(v,key,template)
    local p=props.take(key,template,v.group)
    table.insert(v.parts,p)
    p.Transparency=1
    return p
end
local function glow(v,name,color)
    local p=take(v,name)
    p.Material=Enum.Material.Neon
    p.Color=color
    return p
end

-- Leave space over the plane even on a ceiling collision. Move only
-- the presentation, keeping the real collision point for the first frame.
local function position(cf)
    local f=cf.LookVector*V(1,0,1)
    local frame=CFrame.lookAt(cf.Position,cf.Position+(f.Magnitude>.01 and f.Unit or -Vector3.zAxis))
    if props.preview then return frame,1 end
    local center=cf.Position
    for _,dir in {frame.LookVector,frame.RightVector,-frame.RightVector,-frame.LookVector} do
        local hit=workspace:Raycast(center-dir,dir*7,solid)
        if hit then center-=dir*math.max(0,6.4-hit.Distance) end
    end
    local up=Vector3.yAxis
    local function clearance(axis)
        local h=workspace:Raycast(center-axis,axis*23,solid)
        return h and math.max(0,h.Distance-1) or 22
    end
    local above,below=clearance(up),clearance(-up)
    local scale=math.clamp((above+below)/23,.46,1)
    local shift=math.clamp(4*scale-below,-20,20)
    shift=math.max(shift,math.min(0,above-18.8*scale))
    return C(center+up*shift)*frame.Rotation,scale
end

local function pilot(v,parts,cf)
    local ship=Instance.new("Model",v.group)
    ship.Name="Passenger"
    local lo,hi=Vector3.one*1e5,-Vector3.one*1e5
    for _,p in parts do
        local rel=cf:ToObjectSpace(p.CFrame)
        local half=p.Size*.5
        local ext=rel.XVector:Abs()*half.X+rel.YVector:Abs()*half.Y+rel.ZVector:Abs()*half.Z
        lo,hi=lo:Min(rel.Position-ext),hi:Max(rel.Position+ext)
        p.Parent=ship
    end
    v.ship=ship
    v.mount=cf*C((hi+lo)*.5)
    ship.WorldPivot=v.mount
    v.fit=math.min(1,16/math.max(1,hi.X-lo.X,hi.Z-lo.Z))*v.scale
end

local function lightRig(v)
    local hub=glow(v,"Emitter",white)
    hub.Shape=Enum.PartType.Ball
    v.hub=hub
    v.light=Instance.new("PointLight",hub)
    v.light.Color=green
    v.light.Range=15*v.scale
    if not props.preview then
        local a=Instance.new("Attachment",hub)
        local b=Instance.new("Attachment",hub)
        v.origin,v.endPoint=a,b
        for i=1,(v.cheap and 1 or 3) do
            local e=Instance.new("Beam")
            e.Attachment0,e.Attachment1=a,b
            e.FaceCamera,e.LightEmission,e.LightInfluence=true,.85,0
            e.Color=ColorSequence.new(i==1 and mint or green,green)
            e.Segments=6
            e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.55+i*.07),
                NumberSequenceKeypoint.new(.68,.62+i*.083),NumberSequenceKeypoint.new(1,1)})
            e.Parent=hub
            v.beams[i]=e
        end
    end
    for i=1,(v.cheap and 4 or 7) do
        local ring=shapes.beam_ring
        local p=take(v,ring and "TractorRing" or "TractorDisk",ring and ring.part)
        if not ring then p.Shape=Enum.PartType.Cylinder end
        p.Material,p.Color=Enum.Material.Neon,i%2==0 and green or mint
        v.rings[i]={p,ring~=nil}
    end
    for i=1,(v.cheap and 6 or 20) do
        local p=glow(v,"Mote",i%3==0 and white or green)
        p.Shape=Enum.PartType.Ball
        v.motes[i]=p
    end
    -- The book cannot draw Beam objects. Nest faint columns in its rings.
    if props.preview then
        for i=1,5 do
            local p=glow(v,"LightColumn",green)
            p.Shape=Enum.PartType.Cylinder
            v.columns[i]=p
        end
    end
    for i=1,(v.cheap and 3 or 7) do
        v.streaks[i]=glow(v,"Warp",i%2==0 and white or green)
    end
end

local function tractor(v,t,source)
    local s=v.scale
    local reach=ease((t-.36)/.21)
    local on=reach*(1-ease((t-catch+.015)/.125))
    local bottom=v.stage.Position-Vector3.yAxis*1.95*s
    local endAt=source:Lerp(bottom,on)
    local width=(13.4+1.5*pulse(t-grip))*s*on
    v.hub.CFrame=C(source)
    v.hub.Size=V(1.45,.49,1.45)*s*(.65+.35*on+math.abs(pulse(t-catch)))
    v.hub.Transparency=1-ease((t-.26)/.15)*(1-ease((t-catch)/.18))
    v.light.Brightness=on*2.9+math.max(0,pulse(t-grip))*5+math.max(0,pulse(t-catch))*7
    for i,b in v.beams do
        b.Enabled=on>.001
        if b.Enabled then
            v.endPoint.WorldPosition=endAt
            b.Width0=(.83+i*.38)*s
            b.Width1=width*(1.27-.3*i)
        end
    end
    local length=(endAt-source).Magnitude
    local axis=length>.001 and (source-endAt).Unit or Vector3.yAxis
    local right=axis:Cross(v.stage.ZVector).Unit
    local basis=CFrame.fromMatrix(Vector3.zero,right,axis)
    for i,pair in v.rings do
        local p=pair[1]
        local k=((i-1)/#v.rings-(t-grip)*.97)%1
        local d=math.max(.1,(1.22*s+width*k)*on)
        local fade=math.sin(k*math.pi)^.54*on
        p.CFrame=C(source:Lerp(endAt,k))*basis*(pair[2] and CFrame.identity or R(0,0,math.pi/2))
        p.Size=if pair[2] then V(d,.078*s,d) else V(.055*s,d,d)
        p.Transparency=1-fade*(pair[2] and .83 or .19)
    end
    for i,p in v.motes do
        local k=(i*.3819-(t-grip)*(.66+i%4*.118))%1
        local a=i*2.4+t*2.6
        local radius=(.47*s+width*k*.47)*(.48+i%5*.125)
        p.CFrame=C(source:Lerp(endAt,k)+V(math.cos(a),0,math.sin(a))*radius)
        p.Size=V(.108,.28,.108)*s*(.8+.26*(i%4))
        p.Transparency=1-on*math.sin(math.pi*k)^.4
    end
    for i,p in v.columns do
        local k=i/5
        local h=length*(1.06-.11*k)
        local w=math.max(.05,width*k*.8)
        p.Size=V(math.max(.04,h),w,w)
        p.CFrame=C(endAt+axis*h*.5)*basis*R(0,0,math.pi/2)
        p.Transparency=1-.10*on
    end
end

local function animate(v,t)
    local s=v.scale
    local enter=ramp(t/.30)
    local arrive=1-(1-enter)^3
    local scoop=ease((t-grip)/1.23)
    local wind=ease((t-1.83)/.30)
    local dash=ramp((t-launch)/.34)
    local jump=dash*dash
    local dive=pulse(t-grip)
    local gulp=pulse(t-catch)
    local height=13.4+math.sin(t*5.1)*.34-.55*dive+.57*gulp-.9*wind
    local size=(arrive+.118*math.sin(enter*math.pi))*(1-dash)^1.48
    local base=v.stage*C((-4.7*(1-arrive)-wind*1.42)*s,height*s,0)
    local escape=v.stage:VectorToWorldSpace(V(13,4.5,-7))*s
    local head=base+escape*jump
    local cow=head*R(-.11-.13*wind,-.55+.19*scoop+.9*wind,-.13-.10*math.sin(t*4.4)+.37*wind)
    local factor=math.max(.012,9.55*s*size)
    for _,b in v.cow do
        local p,rest=b[1],b[2]
        p.Size=b[3]*factor
        p.CFrame=cow*C(rest.Position*factor)*rest.Rotation
        p.Transparency=1-ramp(enter*4)*(1-ease((dash-.69)/.30))
    end
    local source=cow:PointToWorldSpace(V(-.06,-.2,0)*factor)
    tractor(v,t,source)
    if v.ship then
        if t>=catch then
            v.ship:Destroy()
            v.ship=nil
        else
            local set=ease(t/.37)
            local locked=ramp((t-grip)/.075)*(1-scoop)
            local twist=math.sin(t*47)*locked
            local pickup=ramp((t-grip)/(catch-grip))
            local lift=.15*pickup+.85*pickup^1.7
            local rest=v.mount.Position:Lerp(v.stage.Position,set)
            local to=rest:Lerp(source,lift)+v.stage:VectorToWorldSpace(V(.21*twist,1.22*dive+.17*twist,0))*s
            local scale=(1+(v.fit-1)*set)*(1-pickup^1.42)*(.98+.02*math.cos(36*t*locked))
            v.ship:ScaleTo(math.max(.015,scale))
            local turn=v.mount.Rotation:Lerp(v.stage.Rotation,set)
            v.ship:PivotTo(C(to)*turn*R(-.17*set+.58*pickup,-.42*set-3.55*lift,.13*dive+.17*twist+.66*lift))
        end
    end
    for i,p in v.streaks do
        local theta=2*math.pi*i/#v.streaks
        local trail=math.max(0,jump-.39)
        local u=(jump+trail)*.5
        local loc=base.Position+escape*u+v.stage:VectorToWorldSpace(V(0,math.sin(theta),math.cos(theta)))*s*(.4+1.22*(1-dash))
        p.CFrame=CFrame.lookAt(loc,loc+escape)
        p.Size=V(.095*s,.095*s,.06+escape.Magnitude*(jump-trail))
        p.Transparency=1-math.sin(math.pi*dash)^.6
    end
    v.focus=v.stage:PointToWorldSpace(V(1.45*jump,(6.6+5.85*scoop)*ease(t/.30),0)*s)
end

local cues={{0,"foldToss",.72,.82},{.33,"laser",.9,.70},{grip,"comboSlam",.72,.93},
    {grip+.04,"paperclipzap",.48,.66},{1.21,"laser",.38,1.46},
    {catch,"gumPop",.69,1.18},{catch+.04,"purchase",.42,1.46},
    {launch-.055,"old_eraser",.98,1.32},{launch,"comboSlam",.48,1.38}}
function Moo.finish(model,v)
    if v.grade then v.grade:Destroy() end
    v.light:Destroy()
    if v.origin then
        for _,b in v.beams do b:Destroy() end
        v.origin:Destroy()
        v.endPoint:Destroy()
    end
    for _,p in v.parts do props.put(p) end
    v.group:Destroy()
end
function Moo.advance(model,v,now)
    local t=now-v.start
    if not model.Parent or t>=finish then Moo.finish(model,v) return true end
    animate(v,t)
    remains[model]=v.focus
    local hit=pulse(t-grip)-.46*pulse(t-catch)+.88*pulse(t-launch)
    local reduced=Root:GetAttribute("ReducedShake")
    v.kick=if reduced then 0 else hit
    if v.grade then
        local charge=ease((t-.35)/.20)*(1-ease((t-catch)/.16))
        v.grade.TintColor=Color3.new(1-.13*charge,1,1-.083*charge)
        v.grade.Brightness=(reduced and .042 or .19)*math.max(0,hit)
        v.grade.Contrast=charge*.09
    end
    while cues[v.cue] and t>=cues[v.cue][1] do
        local cue=cues[v.cue]
        if not props.preview and (not v.cheap or v.mine) and t-cue[1]<.14 then
            local snd=require(script.Parent.Audio).play(cue[2],v.at,155,nil,cue[4])
            if snd then snd.Volume*=cue[3] end
        end
        v.cue+=1
    end
end
function Moo.start(model,cf,parts,parent,cheap)
    local group=Instance.new("Folder",parent)
    group.Name="MooFO"
    local stage,s=position(cf)
    local v={group=group,parts={},cow={},rings={},motes={},beams={},columns={},streaks={},cheap=cheap,
        mine=model.Name==myId and not props.preview,stage=stage,scale=s,at=cf.Position,cue=1}
    -- Keep the exact TrailCow parts, local transforms, colors and proportions.
    for i,part in stock do
        local p=take(v,"TrailCow"..i,part)
        table.insert(v.cow,{p,part.CFrame,part.Size})
    end
    pilot(v,parts,cf)
    lightRig(v)
    if v.mine then
        v.grade=Instance.new("ColorCorrectionEffect")
        v.grade.Name="TractorLight"
        v.grade.Parent=workspace.CurrentCamera
    end
    v.start=os.clock()
    model:SetAttribute("FoldVisualStart",v.start)
    Moo.advance(model,v,v.start)
    return v
end
return Moo
