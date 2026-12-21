-- Visuals only. The server owns the streak. No skin geometry participates in hits.
-- Envelope is sizing data for SkinFit's existing weapon and booster fitter.
local Nova={shape={
    pieces={Envelope={min={-7.484138,-.62,0},max={7.484138,1.9,16.83}}},
    hitPiece="Envelope",
    even={half_span=7.484138,wing_y=-.105,body_x=1.12,
        wing={root_x=.8,tip_x=7.484138,front_z=3.25,back_z=13.48,tip_z=14.14,under_y=0},
        keel={{-.003,0},{-.27,3.25},{-.48,7},{-.56,9.91},{-.62,11.7},{-.56,13.8},{-.53,15.36},{-.49,16.59}}}
}}
local source=script:WaitForChild("HorizonParts")
local live={}
local C=CFrame.new
local neon=Enum.Material.Neon
local left=Color3.fromRGB(255,72,232)
local right=Color3.fromRGB(86,234,255)
local white=Color3.new(1,1,1)
local violet=Color3.fromRGB(165,89,255)
local tilt=CFrame.Angles(math.rad(5),0,0)

-- Only a mount search needs the surface grid. Both sides use the same half.
function Nova.grid()
    local cols={}
    for i=1,60 do
        local x=(i-.5)*.1
        local u=(x-.8)/(7.484138-.8)
        local column={}
        cols[i]=column
        if x<1.13 then continue end
        for j=1,142 do
            local z=(j-.5)*.1
            if z>=3.25+10.89*u and z<=13.48+.66*math.max(0,(x-1.65)/(7.484138-1.65)) then
                column[j]=-.51*u
            end
        end
    end
    return {step=.1,x0=0,z0=0,cols=cols}
end
function Nova.clear(model)
    local s=live[model]
    if not s then return end
    live[model]=nil
    for _,connection in s.connections do connection:Disconnect() end
end
local function lens(name)
    return name=="Disk" or name=="Iris" or name=="Arc" or name=="Core"
end
local function place(s,name,r,h,z,rotation)
    local p=s[name]
    local size=source[name].Size*s.k
    if name=="Disk" or name=="Iris" then
        p.Size=size*Vector3.new(r,1,r)
    else
        p.Size=size*r
    end
    s.weld[name].C0=s.origin*C(0,h*s.k,z*s.k)*rotation
end
local function grow(s,a)
    -- The floor of the well stays seated at -.17, even during the last pulse.
    local y=.55+.36*a
    local r=1+.5*a
    place(s,"Core",r,y,10.43,CFrame.identity)
    local arc=1+.45/.94*a
    place(s,"Arc",arc,y+.47*arc,10.4425,CFrame.identity)
    place(s,"Disk",1+(4.8/3.62-1)*a,y+.04,10.43,tilt)
    place(s,"Iris",r,y+.04,10.43,tilt)
    s.a=a
end
local function charge(s,level,now)
    if s.level==level then return end
    s.from=s.a
    s.target=if level==8 then 1 else level*.088
    s.start=now
    s.level=level
    if s.flows then
        for _,flow in s.flows do flow.ray.TextureSpeed=flow.speed*(1+.107*level) end
    end
    for i=1,6 do
        local p=s["Plate"..i]
        p.TextureID=if i<=level then "" else source["Plate"..i].TextureID
        p.Material=if i<=level then neon else Enum.Material.Metal
        p.Reflectance=if i<=level then 0 else .07
        p.Color=if i>level then white elseif i%2==1 then left else right
    end
    s.Jet.TextureID=if level>=7 then "" else source.Jet.TextureID
    s.Jet.Color=if level>=7 then right else violet
end
local function render(s,now)
    local t=now-s.start
    local f=math.clamp(t/(if s.level==8 then .63 else .32),0,1)
    if s.a~=s.target then
        grow(s,if f==1 then s.target else s.from+(s.target-s.from)*f*f*(3-2*f))
    end
    local wave=if s.level==8 and t<1.85 then math.sin(math.pi*math.clamp((t-.34)/1.51,0,1))^2 else 0
    local power=if s.level>=7 then 1.35+3.5*wave else .18+.09*s.level
    s.power=power
    for _,node in s.halos do
        node.Position=Vector3.new(node:GetAttribute("Side")*(1.46+.51*s.a)*s.k,0,0)
        node.Glow.Rate=if s.level>=7 then 8 else 4
    end
    s.Disk.Color=if s.level>=7 then white else Color3.fromRGB(205,180,255)
    if s.level==8 then
        s.Arc.Color=white:Lerp(right,wave*.46)
        s.Jet.Color=white:Lerp(left,wave)
    else
        s.Arc.Color=white
    end
    if s.a==s.target and (s.level<8 or t>=1.85) then s.start=nil end
end
-- Follow the painted curves on each wing. The plane's slope is
-- included in both tangents. The light never turns to face the camera.
local function highlights(s)
    local body=s.body
    local template=body:FindFirstChild("FoilGlint")
    if not template then return end
    s.flows={}
    local slope=.51/(7.484138-.8)
    for _,side in {-1,1} do
        local function onWing(x,z)
            return Vector3.new(x*side,.192-(x-.8)*slope,z)
        end
        local function tip(pos,dir)
            local a=Instance.new("Attachment")
            a.Name="FoilGuide"
            local up=Vector3.new(side*slope,1,0).Unit
            a.CFrame=CFrame.fromMatrix((pos-source.body.Position)*s.k,dir.Unit,up:Cross(dir.Unit))
            a.Parent=body
            return a
        end
        local function path(a,b,c,d,width,rate)
            local ray=template:Clone()
            ray.Attachment0=tip(a,b-a)
            ray.Attachment1=tip(d,d-c)
            ray.CurveSize0=(b-a).Magnitude*s.k
            ray.CurveSize1=(d-c).Magnitude*s.k
            ray.Color=ColorSequence.new(if side<0 then left else right,white)
            ray.Transparency=NumberSequence.new({
                NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.1,.08),
                NumberSequenceKeypoint.new(.86,0),NumberSequenceKeypoint.new(1,1)})
            ray.LightEmission=1
            ray.LightInfluence=0
            ray.Brightness=2.6
            ray.Width0=width*s.k
            ray.Width1=width*.85*s.k
            ray.FaceCamera=false
            ray.Segments=22
            ray.TextureMode=Enum.TextureMode.Stretch
            ray.TextureLength=1
            ray.TextureSpeed=rate
            ray.Enabled=true
            ray.Parent=body
            table.insert(s.flows,{ray=ray,speed=rate})
        end
        -- Run from the tapered nose over the high part of each raised fold.
        path(Vector3.new(side*.15,.169,2.65),Vector3.new(side*.235,.306,5.16),
            Vector3.new(side*.246,.312,7.23),Vector3.new(side*.25,.285,9.93),.29,.78)
        path(onWing(1.01,4.73),onWing(1.55,6.95),onWing(2.02,8.58),onWing(1.07,10.68),.71,.53)
        path(onWing(6.94,13.94),onWing(3.84,13.05),onWing(1.80,13.90),onWing(1.03,10.53),.59,.67)
    end
    template:Destroy()
end
function Nova.attach(model,fit,attach,preview)
    Nova.clear(model)
    local s={connections={},weld={},origin=fit.origin,k=fit.k,a=0,angle=0,preview=preview,last=os.clock()}
    for _,p in source:GetChildren() do
        local name=p.Name
        local part=p:Clone()
        part.Name="Skin-"..name
        part.Size*=fit.k
        part:SetAttribute("SkinPiece",true)
        local cf=fit.origin*C(p.Position*fit.k)
        if name=="Disk" or name=="Iris" then cf*=tilt end
        if (lens(name) and name~="Core") or name=="Jet" then part.Material=neon end
        s[name]=part
        local plate=tonumber(name:match("^Plate(%d+)$"))
        if name=="body" or plate then
            part.Material=Enum.Material.Metal
            part.Reflectance=.07
        end
        s.weld[name]=attach(part,cf,lens(name))
        if part.Material==neon then part.CastShadow=false end
    end
    if preview then
        live[model]=s
        table.insert(s.connections,model.Destroying:Connect(function() Nova.clear(model) end))
        return
    end
    highlights(s)
    local lamp=Instance.new("PointLight")
    lamp.Range=5*fit.k
    lamp.Color=violet
    lamp.Shadows=false
    lamp.Parent=s.Core
    s.light=lamp
    s.halos={}
    for _,side in {-1,1} do
        local point=Instance.new("Attachment")
        point:SetAttribute("Side",side)
        point.Parent=s.Disk
        local mist=Instance.new("ParticleEmitter")
        mist.Name="Glow"
        mist.Texture="rbxassetid://127060728070099"
        mist.LockedToPart=true
        mist.LightEmission=1
        mist.LightInfluence=0
        mist.Speed=NumberRange.new(0)
        mist.Lifetime=NumberRange.new(.52)
        mist.Color=ColorSequence.new(if side<0 then left else right)
        mist.Size=NumberSequence.new(1.85*fit.k,2.35*fit.k)
        mist.Transparency=NumberSequence.new({
            NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.42,.57),NumberSequenceKeypoint.new(1,1)})
        mist.Parent=point
        table.insert(s.halos,point)
    end
    live[model]=s
    local function sync()
        s.demo=nil
        charge(s,math.clamp(model:GetAttribute("NovaStreak") or 0,0,8),os.clock())
    end
    sync()
    table.insert(s.connections,model:GetAttributeChangedSignal("NovaStreak"):Connect(sync))
    table.insert(s.connections,model.Destroying:Connect(function() Nova.clear(model) end))
    local pilot=game.Players.LocalPlayer
    if game.PlaceId==0 and game:GetService("RunService"):IsStudio() and pilot and model.Name==tostring(pilot.UserId) then
        table.insert(s.connections,model:GetAttributeChangedSignal("NovaReplayAt"):Connect(function()
            if pilot:GetAttribute("Dev") then s.demo=os.clock() end
        end))
    end
end
-- Spin in the plane of the disk. The lens above the sphere stays upright.
-- A pulse travels with the coloured bands, without rescaling the hull.
local function rotate(s,now)
    local dt=now-s.last
    if not s.preview and workspace.CurrentCamera and dt<.066 and (workspace.CurrentCamera.CFrame.Position-s.body.Position).Magnitude>145 then return end
    s.last=now
    s.angle=(s.angle+dt*(1.38+1.12*s.a))%(math.pi*2)
    local pulse=(1-math.cos(now*3.4))*.5
    local disk=tilt*CFrame.Angles(0,s.angle,0)
    local iris=tilt*CFrame.Angles(0,s.angle+.22*math.sin(2*now),0)
    if s.preview then
        local socket=s.body.CFrame*C(0,-.05*s.k,2.015*s.k)
        s.Disk.CFrame=socket*disk
        s.Iris.CFrame=socket*iris
    else
        local socket=s.origin*C(0,(.59+.36*s.a)*s.k,10.43*s.k)
        s.weld.Disk.C0=socket*disk
        s.weld.Iris.C0=socket*iris
        s.light.Brightness=(s.power or .18)+(.9+1.45*s.a)*pulse
        for _,point in s.halos do point.Glow.Brightness=.34+1.8*pulse end
    end
end
function Nova.step()
    if not next(live) then return end
    local now=os.clock()
    for model,s in live do
        if not model.Parent or not s.body.Parent then Nova.clear(model) continue end
        if s.demo then
            local age=now-s.demo
            if age<10 then
                charge(s,math.min(8,math.floor(age/.82)),now)
            else
                s.demo=nil
                charge(s,math.clamp(model:GetAttribute("NovaStreak") or 0,0,8),now)
            end
        end
        if s.start then render(s,now) end
        rotate(s,now)
    end
end
-- Tight crop of the actual lens and crescent plates during the art review.
function Nova.icon(card)
    local view=Instance.new("ViewportFrame")
    view.Name="Print"
    view.Position=UDim2.fromOffset(25,18)
    view.Size=UDim2.fromOffset(236,119)
    view.BackgroundTransparency=1
    view.ZIndex=2
    view.Ambient=Color3.fromRGB(220,221,255)
    local cam=Instance.new("Camera")
    cam.FieldOfView=25
    cam.CFrame=CFrame.lookAt(Vector3.new(1,10,15.2),Vector3.new(0,0,10.35))
    cam.Parent=view
    view.CurrentCamera=cam
    for _,p in source:GetChildren() do
        local part=p:Clone()
        if p.Name=="Iris" or p.Name=="Disk" then part.CFrame*=tilt end
        part.Parent=view
    end
    view.Parent=card
end
return Nova
