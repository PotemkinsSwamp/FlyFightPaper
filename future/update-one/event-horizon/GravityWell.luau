-- The planet train and the flash follow arc length along the real, banked
-- flight path. No free falling parts or live mesh generation.
local Well={}
local Nova=require(script.Parent)
local lens=script.Parent.HorizonParts
local V,C,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local clamp,sin,cos=math.clamp,math.sin,math.cos
local steps,length=14,41
local pink,ice,indigo=rgb(255,61,232),rgb(67,217,255),rgb(103,39,238)
local bodies={
    {2.95,V(.23,1.24,1.76),ice},{2.22,V(1.5,.72,.36),pink},
    {2.6,V(.84,.68,2.25),indigo},{1.86,V(1.6,.42,1.26),pink},
}
local function ease(f)
    f=clamp(f,0,1)
    return f*f*(3-2*f)
end
local function part(parent,name,c,template)
    local p=if template then template:Clone() else Instance.new("Part")
    p.Name=name
    p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false
    if c then p.Color=c p.Material=Enum.Material.Neon end
    p.Transparency=1
    p.Parent=parent
    return p
end
-- Reuse the hanging Jupiter's painted cloud bands with different atmospheres.
local function planet(host,i)
    local spec=bodies[i]
    local p=part(host,"World",Color3.new(1,1,1))
    p.Size=Vector3.one
    p.Material=Enum.Material.SmoothPlastic
    local mesh=Instance.new("SpecialMesh")
    mesh.MeshType=Enum.MeshType.FileMesh
    mesh.MeshId="rbxassetid://11815180413"
    mesh.TextureId="rbxassetid://11815181166"
    mesh.VertexColor=spec[2]
    mesh.Parent=p
    local shell=part(host,"Atmosphere",spec[3])
    shell.Shape=Enum.PartType.Ball
    return function(frame,size,vis)
        p.CFrame=frame
        mesh.Scale=Vector3.one*(size/2048)
        p.Transparency=1-vis
        shell.CFrame=frame
        shell.Size=V(1.048,.987,1.048)*size
        shell.Transparency=1-.17*vis
    end
end
local function sample(s,now,frame,past,nodes)
    if s.previewSpeed then
        for i=0,steps do nodes[i]=past(s,now-i/steps) end
        return 1
    end
    nodes[0]=frame
    local from,dist,index=frame,0,1
    for i=#s.history-1,1,-1 do
        local to=s.history[i].frame
        local delta=(to.Position-from.Position).Magnitude
        while delta>.0001 and index*length/steps<=dist+delta do
            nodes[index]=from:Lerp(to,(index*length/steps-dist)/delta)
            index+=1
            if index>steps then return 1 end
        end
        from,dist=to,dist+delta
    end
    for i=index,steps do nodes[i]=from end
    return dist/length
end
local function along(nodes,u)
    local f=u*steps
    local i=math.min(steps-1,math.floor(f))
    return nodes[i]:Lerp(nodes[i+1],f-i)
end
local fades={}
for i=0,16 do
    fades[i]=NumberSequence.new({NumberSequenceKeypoint.new(0,1),
        NumberSequenceKeypoint.new(.25,1-i/16),NumberSequenceKeypoint.new(.61,1-i/19),
        NumberSequenceKeypoint.new(1,1)})
end
local function haze(host,preview,i)
    local shade=i%2==1
    local c=if shade then rgb(21,8,71) elseif i%4==0 then rgb(116,25,254) else rgb(53,67,251)
    if preview then
        local p=part(host,"Dust",c)
        if shade then p.Material=Enum.Material.SmoothPlastic end
        p.Shape=Enum.PartType.Ball
        return function(f,d,a)
            p.CFrame=f
            p.Size=V(d*.76,d*.68,d)
            p.Transparency=1-a*(if shade then .74 else .37)
        end
    end
    local a=Instance.new("Attachment",host)
    local e=Instance.new("ParticleEmitter")
    e.Name="Nebula"
    e.Texture="rbxasset://textures/particles/smoke_main.dds"
    e.Enabled,e.LockedToPart=false,true
    e.LightInfluence,e.LightEmission=0,if shade then 0 else .46
    e.Color=ColorSequence.new(c,if shade then rgb(40,12,99) else rgb(189,43,255))
    e.Lifetime=NumberRange.new(.48,.61)
    e.Rotation=NumberRange.new(-180,180)
    e.RotSpeed=NumberRange.new(-95,95)
    e.Speed=NumberRange.new(.25,1)
    e.SpreadAngle=Vector2.new(180,180)
    e.Parent=a
    local stars
    if i%3==0 then
        stars=e:Clone()
        stars.Name="Starfield"
        stars.Texture="rbxasset://textures/particles/sparkles_main.dds"
        stars.Size=NumberSequence.new(1.72,.26)
        stars.LightEmission=1
        stars.Brightness=2.5
        stars.Speed=NumberRange.new(2,6)
        stars.Color=ColorSequence.new(ice,pink)
        stars.Parent=a
    end
    local nextPuff,prev=0,0
    return function(f,d,alpha,now)
        a.WorldPosition=f.Position
        local step=math.floor(d*2+.5)
        if step~=prev then
            e.Size=NumberSequence.new(step*.36,step*.63)
            prev=step
        end
        e.Transparency=fades[math.round(alpha*(if shade then 15 else 10))]
        if now>=nextPuff and alpha>.03 then
            nextPuff=now+.12
            e:Emit(1)
            if stars then stars.Transparency=e.Transparency stars:Emit(1) end
        end
    end
end
local function ribbon(host,c,preview)
    local points,links={},{}
    for i=0,steps do
        if not preview then points[i]=Instance.new("Attachment",host) end
        if i==0 then continue end
        if preview then
            links[i]=part(host,"Flux",c)
        else
            local b=Instance.new("Beam")
            b.Attachment0,b.Attachment1=points[i-1],points[i]
            b.FaceCamera=true
            b.Segments=6
            b.LightInfluence,b.LightEmission,b.Brightness=0,.93,2.65
            b.Color=ColorSequence.new(c)
            b.Parent=host
            links[i]=b
        end
    end
    local last,width,prior
    return function(i,pos,w)
        if not preview then points[i].WorldPosition=pos end
        if i>0 then
            local link=links[i]
            if preview then
                local length=(last-pos).Magnitude
                link.Transparency=if length<.01 or w<.01 then 1 else .18
                if link.Transparency<1 then
                    link.Size=V(w,w,length+.015)
                    link.CFrame=CFrame.lookAt((last+pos)*.5,pos)
                end
            else
                link.Width0,link.Width1=width,w
                local delta=pos-last
                local tangent=pos-(prior or last)
                if tangent.Magnitude>.001 then points[i-1].WorldAxis=tangent.Unit end
                if i==steps and delta.Magnitude>.001 then points[i].WorldAxis=delta.Unit end
                local bend=delta.Magnitude/3
                link.CurveSize0,link.CurveSize1=bend,bend
            end
        end
        prior,last,width=last,pos,w
    end
end
-- Freeze each body's original position on the crossing. Retrace its
-- orbit faster and faster, then feed the same pool back from the nozzle.
local release=1.57
local function position(t,offset,period,age)
    if age<0 then return ((t-offset)/period)%1,0 end
    if age<release then
        local at=((t-age-offset)/period)%1
        local p=clamp((age-.045-.14*(1-at))/(.82+.51*at),0,1)
        return at*(1-p*p*(1.78-.78*p)),p
    end
    return math.max(0,age-release-offset)%period/period,0
end
function Well.start(s,plane)
    local host=s.anchor
    local preview=s.previewSpeed~=nil
    local k=if preview then clamp(s.previewSpeed/37,.48,.87) else 1
    local fog,nodes,train,rings={},{},{},{}
    local left,right=ribbon(host,pink,preview),ribbon(host,ice,preview)
    for i=1,24 do fog[i]=haze(host,preview,i) end
    for i=1,4 do train[i]=planet(host,i) end
    for i=5,31 do
        local rock=i<=12
        local p=part(host,if rock then "Meteorite" else "Starlight",if rock then rgb(58,38,103) elseif i%2==0 then ice else rgb(255,196,255))
        if rock then p.Material=Enum.Material.Slate else p.Shape=Enum.PartType.Ball end
        train[i]=p
    end
    for i=1,3 do rings[i]=part(host,"Rebound",nil,lens.Disk) end
    local flash=part(host,"Ignition",rgb(255,220,255))
    flash.Shape=Enum.PartType.Ball
    local crossed,origin,previous,nextStep=nil,s.start,s.start,0
    function s.drawGravity(now,frame,past)
        if s.pixelsPerStud<2 and now<nextStep then return end
        nextStep=now+.04
        local event=not preview and plane and plane:GetAttribute("Skin")=="skin_nova" and Nova.awakening(plane)
        if crossed and not event then
            crossed=nil
            origin=previous
        end
        if event and event>=s.start and event~=crossed then
            previous=origin
            crossed=event
            origin=event+release
        end
        local age=if crossed and now-origin<5 then now-crossed else -1
        local t=if age>=0 then now-previous else now-origin
        local time=now-s.start
        local eye=not preview and workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position
        local span=sample(s,now,frame,past,nodes)
        host.CFrame=frame
        -- When looking straight down the plume, let it spill below the hull
        -- and slim its vertical orbit. Leave the full volume in side views.
        local chase=0
        if eye and (eye-frame.Position).Magnitude>.1 then
            chase=ease(((eye-frame.Position).Unit:Dot(frame.ZVector)-.78)/.17)
        end
        local function clear(pos)
            if not eye then return 1 end
            local distance=(pos-eye).Magnitude
            return ease((distance-4-5*chase)/(6+3*chase))
        end
        local pull=ease((age-.1)/1.24)*(1-ease((age-release)/.24))
        local front=(age-release)/1.67
        local function crest(u)
            return math.max(0,1-math.abs(front-u)*5.6)^2
        end
        local function width(u)
            return (.13+.87*ease(u*6))*(1-.84*pull+1.04*crest(u))*k
        end
        for i=0,steps do
            local u=i/steps
            local phi=8.6*u-time*1.34-4*pull
            local r=width(u)*ease(u*4)
            local drop=chase*ease(u*3.3)*4.55
            local f=nodes[i]*C(1.68*r*cos(phi),1.32*r*sin(phi)*(1-.52*chase)-drop,0)
            nodes[i]=f
            local a=13*u-time*1.51-5*pull
            local offset=V(cos(a),sin(a)*(1-.47*chase),0)*width(u)*1.88
            local w=(.15+.32*crest(u))*(1-ease((u-span+.24)/.24))*k
            left(i,f*offset,w*clear(f*offset))
            right(i,f*(-offset),w*clear(f*(-offset)))
        end
        for i,draw in fog do
            local u=(i-.5)/#fog
            local w=width(u)
            local a=i*2.4+time*1.4
            local f=along(nodes,u)*C(w*cos(a),.94*w*sin(a)*(1-.5*chase),0)
            local opacity=(1-ease((u-span+.22)/.22))*clear(f.Position)*(.84-.43*chase)
            draw(f,(if i%2==1 then 7.65 else 5.95)*w*(1-.4*chase),opacity,now)
        end
        for i,p in train do
            local period=if i<=4 then 4.8 elseif i<=12 then 3.63 else 2.6
            local offset=if i<=4 then (i-1)*1.2 else (i*.618034%1)*period
            local u,inward=position(t,offset,period,age)
            local r=width(u)*(if i<=4 then 2.68 else 1.64+(i%5)*.47)*ease(u*7)
            local a=i*2.39+u*6.5+time*.62+inward*2.65
            local f=along(nodes,u)*C(r*cos(a),r*sin(a)*(1-.6*chase)-chase*ease(u*6)*.74,0)
            local visible=(1-ease((u-span+.19)/.19))*clear(f.Position)
            local size=k*(1-.21*chase)*ease(u*8.5)*(.99+.27*crest(u))
            if i<=4 then
                p(f*R(.25*sin(a),time*1.26,i*.72),math.max(.01,bodies[i][1]*size),visible*ease(size*3))
            else
                p.Transparency=1-visible*ease(size*4)
                local rock=i<=12
                p.Size=if rock then V(.78,.69,.92)*((.48+.19*(i%5))*size) else V(.15,.15,.26+inward*.86)*size
                p.CFrame=if rock then f*R(i+time*1.5,a,time*2.4) else f
            end
        end
        for i,p in rings do
            local u=front-(i-1)*.079
            if u<0 or u>=span then p.Transparency=1 continue end
            local f=along(nodes,u)
            local r=k*(1-.51*chase)*(3.45+.78*sin(u*3.14))*(1-(i-1)*.17)
            p.Size=lens.Disk.Size*V(r,k,r)
            p.CFrame=f*R(1.35,.18*sin(u*6),0)*R(0,8*time+i,0)
            p.Transparency=1-clear(f.Position)*(1-ease((u-span+.26)/.26))*(1-(i-1)*.24)
        end
        local pulse=math.max(0,1-math.abs(age-release)/.31)
        flash.Size=Vector3.one*(.1+4.18*pulse^2)*k
        flash.CFrame=frame*C(0,0,1.32*k)
        flash.Transparency=1-pulse
    end
end
function Well.icon(card,fold)
    local view=Instance.new("ViewportFrame")
    view.Name="Print"
    view.Position=UDim2.fromOffset(25,18)
    view.Size=UDim2.fromOffset(236,119)
    view.BackgroundColor3=rgb(24,10,64)
    view.ZIndex=2
    view.Ambient=rgb(175,171,195)
    local cam=Instance.new("Camera",view)
    cam.FieldOfView=30
    cam.CFrame=C(0,0,11)
    view.CurrentCamera=cam
    local disk=part(view,"Halo",nil,lens.Disk)
    disk.Size*=if fold then 2.6 else 3.35
    disk.CFrame=R(.46,0,.34)
    disk.Transparency=.02
    if fold then
        local core=part(view,"Core",nil,lens.Core)
        core.Size*=1.96
        core.CFrame=C()
        core.Transparency=0
    else
        planet(view,1)(C(-1.82,-.53,1.6)*R(0,0,-.43),3,1)
        planet(view,2)(C(1.73,.58,1.5)*R(.2,0,.21),1.87,1)
    end
    view.Parent=card
end
return Well
