-- The planet train and the flash follow arc length along the real, banked
-- flight path. No free falling parts or live mesh generation.
local Well={}
local Nova=require(script.Parent)
local lens=script.Parent.HorizonParts
local V,C,R,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local clamp,sin,cos=math.clamp,math.sin,math.cos
local steps,length=14,41
local ice=rgb(91,209,255)
-- Reuse the classroom ringed mobile and gas giant at their native
-- proportions. The ring span is measured tip to tip, not across the globe.
local bodies={
    {name="Luna",diameter=2.19},
    {name="Saturn",diameter=5.55,unit=2048,mesh="130471156649351",paint="100211545101325",tint=V(1.16,1,.87)},
    {name="Ember",diameter=1.26},
    {name="Giant",diameter=3.35,unit=2048,mesh="11815180413",paint="11815181166",tint=V(.29,1.24,1.82)},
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
local function globe(p,spec)
    p.Size=Vector3.one
    local mesh=Instance.new("SpecialMesh")
    mesh.MeshType=Enum.MeshType.FileMesh
    mesh.MeshId="rbxassetid://"..spec.mesh
    mesh.TextureId="rbxassetid://"..spec.paint
    mesh.VertexColor=spec.tint
    mesh.Parent=p
    return mesh
end
-- Cool stone, with shallow dark basins on both hemispheres. The lit edge of
-- each basin and its floor share the same local axis as the moon turns.
local function moon(host,world)
    world.Shape=Enum.PartType.Ball
    world.Material=Enum.Material.Limestone
    world.Color=rgb(215,209,240)
    local basins={}
    for i,spec in {{.29,.03,.33},{-.43,.85,.19},{.37,1.72,.26},{-.36,2.24,.34},
        {.57,3.14,.17},{-.12,3.85,.29},{.78,4.43,.21},{-.51,5.43,.27},{.05,5.28,.16}} do
        local pit=part(host,"Crater")
        pit.Shape=Enum.PartType.Ball
        pit.Material=Enum.Material.Slate
        pit.Color=if i%2==0 then rgb(146,141,174) else rgb(136,129,162)
        local d=spec[3]
        local face=R(0,spec[2],0)*R(spec[1],0,0)
        basins[i]={p=pit,face=face,size=V(d,d,.108),depth=.5*math.sqrt(1-d*d)}
    end
    return function(frame,size,vis,time)
        local home=frame*R(-.18,0,.32)*R(0,(time or 0)*.88,0)
        world.CFrame=home
        world.Size=Vector3.one*size
        world.Transparency=1-vis
        for _,g in basins do
            g.p.CFrame=home*g.face*C(0,0,g.depth*size)
            g.p.Size=g.size*size
            g.p.Transparency=1-vis
        end
    end
end
local function planet(host,i)
    local spec=bodies[i]
    local world=part(host,"World")
    world:SetAttribute("Body",spec.name)
    world.Material=Enum.Material.SmoothPlastic
    world.Color=Color3.new(1,1,1)
    if spec.name=="Luna" then return moon(host,world) end
    if spec.name=="Ember" then
        world.Shape=Enum.PartType.Ball
        world.Color=rgb(225,81,43)
        world.Material=Enum.Material.Slate
        local moon=part(host,"Moon")
        moon.Color=rgb(242,218,189)
        moon.Material=Enum.Material.Rock
        moon.Shape=Enum.PartType.Ball
        return function(frame,size,vis,time)
            world.CFrame=frame*R(0,time*.8,.22)
            world.Size=Vector3.one*size
            world.Transparency=1-vis
            moon.CFrame=frame*R(.52,time*3.8,-.36)*C(size,0,0)
            moon.Size=Vector3.one*(.34*size)
            moon.Transparency=1-vis
        end
    end
    local mesh=globe(world,spec)
    local air
    if spec.name=="Giant" then
        air=part(host,"Atmosphere",ice)
        air.Shape=Enum.PartType.Ball
    end
    return function(frame,size,vis,time)
        time=time or 0
        if spec.name=="Saturn" then
            -- Let the poles precess slowly so the ring never spins like a coin.
            world.CFrame=frame*R(.19+.1*sin(time*1.8),.3*sin(time),-.44)
        else
            world.CFrame=frame*R(-.31,0,-.31)*R(0,time*.94,0)
            air.CFrame=world.CFrame
            air.Size=V(1.045,.98,1.045)*size
            air.Transparency=1-.13*vis
        end
        mesh.Scale=Vector3.one*(size/spec.unit)
        world.Transparency=1-vis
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
-- Continuous overlapping lengths of gas. Both the flight camera and the
-- binder see the same profile. No emission ticks, lifetime gaps or linework.
local mist="rbxassetid://127060728070099"
local function layer(host,edge)
    local panel=part(host,if edge then "Aurora" else "Nebula")
    panel.Material=Enum.Material.SmoothPlastic
    local ink=Instance.new("Decal")
    ink.Face=Enum.NormalId.Front
    ink.Texture=mist
    ink.Transparency=1
    ink.Parent=panel
    return function(at,axis,camera,width,length,tint,opacity)
        if opacity<.005 then ink.Transparency=1 return end
        -- Project the local flow into the view so the soft edges join around
        -- a curve as well as along the pilot's line of sight.
        local delta=camera.Position-at
        if delta.Magnitude<.5 then ink.Transparency=1 return end
        local normal=delta.Unit
        local right=normal:Cross(axis)
        local foreshorten=right.Magnitude
        right=if foreshorten>.01 then right.Unit else normal:Cross(camera.UpVector).Unit
        panel.CFrame=CFrame.fromMatrix(at,right,right:Cross(normal),-normal)
        panel.Size=V(width,width+(length-width)*foreshorten,.02)
        ink.Color3=tint
        ink.Transparency=1-opacity
    end
end
local blue,violet,magenta=rgb(37,27,151),rgb(109,37,235),rgb(201,60,255)
local deep,midnight=rgb(17,5,53),rgb(38,11,105)
local function plume(host)
    local core,rim={},{}
    local count=22
    for i=1,count do
        core[i]=layer(host,false)
        if i%2==0 then rim[i]=layer(host,true) end
    end
    return function(nodes,camera,time,k,span,pull,front,clear)
        for i=1,count do
            -- Denser at the nozzle. Adjacent lengths always overlap, even
            -- while the black hole draws the whole column inward.
            local q=(i-.5)/count
            local u=q*(.51+.49*q)
            local f=along(nodes,u)
            local tangent=along(nodes,math.min(1,u+.046)).Position-along(nodes,math.max(0,u-.046)).Position
            tangent=if tangent.Magnitude>.001 then tangent.Unit else f.ZVector
            local fade=(1-ease((u-span+.31)/.31))*clear(f.Position)
            local wave=math.max(0,1-math.abs(front-u)*5.6)^2
            local current=u*14.1-time*2.4+pull*4.6
            local eddy=sin(current)*.5+.5
            local density=(1-.85*pull+.83*wave)
            local radius=(.22+.78*ease(u*5.4))*(1-.24*u*u)*density*k
            local width=(11.35+1.06*sin(current))*radius
            local reach=(8.3+u*11.2)*k
            local base=deep:Lerp(midnight,eddy):Lerp(violet,.18*wave)
            core[i](f.Position,tangent,camera,width,math.max(width,reach),base,fade*.93)
            if not rim[i] then continue end
            -- Broad irregular violet folds in the gas, with a travelling
            -- highlight. This layer never traces a continuous outline.
            local turn=2.4*i+time*.94+.8*sin(current)
            local offset=V(cos(turn)*1.68,sin(turn)*1.26,0)*radius
            local tint=blue:Lerp(violet,eddy):Lerp(magenta,.31+.32*wave)
            rim[i](f*offset,tangent,camera,width*.75,reach*1.47,tint,fade*(.53+.19*eddy))
        end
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
    local nodes,train,rings={},{},{}
    local gas=plume(host)
    for i=1,4 do train[i]=planet(host,i) end
    for i=5,39 do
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
        local camera=if preview then s.previewEye else workspace.CurrentCamera and workspace.CurrentCamera.CFrame
        if not camera then return end
        local span=sample(s,now,frame,past,nodes)
        host.CFrame=frame
        local function clear(pos)
            if preview then return 1 end
            -- Near-plane fade only. A side view and a chase view use
            -- identical density, orbit, size and turbulence.
            return ease(((camera.Position-pos).Magnitude-7)/7)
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
            -- A common downward curve leaves the nozzle tangent to the
            -- fuselage before clearing the crosshair on a straight flight.
            local drop=k*(3.85*ease(u*3.35)+.95*u)
            nodes[i]*=C(1.37*r*cos(phi),.81*r*sin(phi)-drop,0)
        end
        gas(nodes,camera,time,k,span,pull,front,clear)
        for i,p in train do
            local period=if i<=4 then 4.8 elseif i<=12 then 3.63 else 2.6
            local offset=if i<=4 then (i-1)*1.2 else (i*.618034%1)*period
            local u,inward=position(t,offset,period,age)
            local r=width(u)*(if i<=4 then 2.36 else 1.43+(i%5)*.38)*ease(u*7)
            local a=i*2.39+u*6.5+time*.62+inward*2.65
            local f=along(nodes,u)*C(r*cos(a),r*sin(a)*.78,0)
            local visible=(1-ease((u-span+.19)/.19))*clear(f.Position)
            local size=k*ease(u*8.5)*(.99+.27*crest(u))
            if i<=4 then
                p(f,math.max(.01,bodies[i].diameter*size),visible*ease(size*3),time)
            else
                p.Transparency=1-visible*ease(size*4)
                local rock=i<=12
                p.Size=if rock then V(.78,.69,.92)*((.48+.19*(i%5))*size) else V(.19,.19,.25+inward*.86)*size
                p.CFrame=if rock then f*R(i+time*1.5,a,time*2.4) else f
            end
        end
        for i,p in rings do
            local u=front-(i-1)*.079
            if u<0 or u>=span then p.Transparency=1 continue end
            local f=along(nodes,u)
            local r=k*(3.45+.78*sin(u*3.14))*(1-(i-1)*.17)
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
        planet(view,2)(C(1.73,.58,1.5),3.85,1)
    end
    view.Parent=card
end
return Well
