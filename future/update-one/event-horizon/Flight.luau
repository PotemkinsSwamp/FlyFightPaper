-- Visuals only. The server owns the streak. No skin geometry participates in hits.
-- Envelope is sizing data for SkinFit's existing weapon and booster fitter.
local Nova={shape={
    pieces={Envelope={min={-7.484138,-.62,0},max={7.484138,1.9,16.83}}},
    hitPiece="Envelope",
    even={half_span=7.484138,wing_y=-.105,body_x=1.12,
        wing={root_x=.8,tip_x=7.484138,front_z=3.25,back_z=13.48,tip_z=14.14,under_y=0},
        keel={{-.004,0},{-.27,3.25},{-.497,7.65},{-.561,9.85},{-.62,11.7},{-.60,13.8},{-.561,15.25},{-.565,16.35}}}
}}
local source=script:WaitForChild("HorizonParts")
local live={}
local C=CFrame.new
-- The airframe stays a single welded mesh, including its six pearl ridges.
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
local function grow(s,a)
    local y=.55+.36*a
    local r=1+.5*a
    local arc=1+.45/.94*a
    s.Core.Size=source.Core.Size*(s.k*r)
    s.Arc.Size=source.Arc.Size*(s.k*arc)
    s.weld.Core.C0=s.origin*C(0,y*s.k,10.43*s.k)
    s.weld.Arc.C0=s.origin*C(0,(y+.47*arc)*s.k,source.Arc.Position.Z*s.k)
    local outer=1+(4.8/3.62-1)*a
    s.Disk.Size=source.Disk.Size*Vector3.new(outer,1,outer)*s.k
    s.Iris.Size=source.Iris.Size*Vector3.new(r,1,r)*s.k
    s.a=a
    for _,h in s.halo do h.point.Position=Vector3.new(h.side*(1.49+.5*a)*s.k,0,0) end
end
local function illuminate(s,index)
    local beam=s.ridges[index]
    if beam then return beam end
    local a=s.body["Ridge"..index.."Start"]
    local b=s.body["Ridge"..index.."End"]
    local bend=(b.Position-a.Position).Magnitude*.36
    local tint=if index%2==1 then Color3.fromRGB(255,87,226) else Color3.fromRGB(76,207,255)
    beam=Instance.new("Beam")
    beam.Name="PolishedEdge"
    beam.Attachment0=a
    beam.Attachment1=b
    beam.Color=ColorSequence.new(tint,tint:Lerp(Color3.new(1,1,1),.56))
    beam.CurveSize0=bend
    beam.CurveSize1=bend*.86
    beam.Width0=.17*s.k
    beam.Width1=.052*s.k
    beam.FaceCamera=false
    beam.Segments=12
    beam.LightEmission=.48
    beam.LightInfluence=0
    beam.Brightness=2.1
    beam.Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.16,.08),
        NumberSequenceKeypoint.new(.72,.04),NumberSequenceKeypoint.new(1,1)})
    beam.Parent=s.body
    s.ridges[index]=beam
    return beam
end
local function charge(s,level,now)
    if s.level==level then return end
    s.from=s.a
    s.target=if level==8 then 1 else level*.088
    s.start=now
    s.level=level
    for i=1,6 do
        if i<=level then illuminate(s,i).Enabled=true
        elseif s.ridges[i] then s.ridges[i].Enabled=false end
    end
end
local function render(s,now)
    local f=math.clamp((now-s.start)/(if s.level==8 then .63 else .32),0,1)
    if s.a~=s.target then
        grow(s,if f==1 then s.target else s.from+(s.target-s.from)*f*f*(3-2*f))
    end
    if s.a==s.target then s.start=nil end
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
        if name=="body" then
            part.Material=Enum.Material.Metal
            part.Reflectance=.046
            for _,node in part:GetChildren() do
                if node:IsA("Attachment") then node.Position*=fit.k end
            end
        elseif name~="Core" then
            part.Material=Enum.Material.Neon
            part.CastShadow=false
        end
        local cf=fit.origin*C(p.Position*fit.k)
        if name=="Disk" or name=="Iris" then cf*=tilt end
        s[name]=part
        s.weld[name]=attach(part,cf,name~="body")
    end
    live[model]=s
    table.insert(s.connections,model.Destroying:Connect(function() Nova.clear(model) end))
    if preview then return end
    s.ridges={}
    local light=Instance.new("PointLight")
    light.Name="Vortex"
    light.Color=Color3.fromRGB(164,84,255)
    light.Shadows=false
    light.Range=4.9*s.k
    light.Brightness=0
    light.Parent=s.Core
    s.light=light
    -- The halo stays at the lens, clear of the pearl surfaces.
    s.halo={}
    for _,side in {-1,1} do
        local a=Instance.new("Attachment")
        a.Name="LensEdge"
        a.Position=Vector3.new(side*1.49*s.k,0,0)
        a.Parent=s.Disk
        local glow=Instance.new("ParticleEmitter")
        glow.Texture="rbxassetid://127060728070099"
        glow.Name="Bloom"
        glow.Color=ColorSequence.new(if side<0 then Color3.fromRGB(255,64,214) else Color3.fromRGB(35,190,255))
        glow.LockedToPart=true
        glow.LightInfluence=0
        glow.LightEmission=1
        glow.Rate=5
        glow.Speed=NumberRange.new(0)
        glow.Lifetime=NumberRange.new(.55)
        glow.Size=NumberSequence.new(1.7*fit.k,2.3*fit.k)
        glow.Transparency=NumberSequence.new({
            NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.44,.5),NumberSequenceKeypoint.new(1,1)})
        glow.Parent=a
        table.insert(s.halo,{point=a,side=side,glow=glow})
    end
    local function sync()
        s.demo=nil
        charge(s,math.clamp(model:GetAttribute("NovaStreak") or 0,0,8),os.clock())
    end
    sync()
    table.insert(s.connections,model:GetAttributeChangedSignal("NovaStreak"):Connect(sync))
    local pilot=game.Players.LocalPlayer
    if game.PlaceId==0 and game:GetService("RunService"):IsStudio() and pilot and model.Name==tostring(pilot.UserId) then
        table.insert(s.connections,model:GetAttributeChangedSignal("NovaReplayAt"):Connect(function()
            if pilot:GetAttribute("Dev") then s.demo=os.clock() end
        end))
    end
end
-- Spin in the plane of the disk. The lens above the sphere stays upright.
local function rotate(s,now)
    local dt=now-s.last
    if not s.preview and workspace.CurrentCamera and dt<.066 and (workspace.CurrentCamera.CFrame.Position-s.body.Position).Magnitude>145 then return end
    s.last=now
    s.angle=(s.angle+dt*(1.38+1.12*s.a))%(math.pi*2)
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
        local pulse=.5-.5*math.cos(now*3.55)
        s.light.Brightness=.23+.74*pulse+.58*s.a+(if s.level>=7 then .86 else 0)
        for _,h in s.halo do h.glow.Brightness=.7+.9*pulse+.8*s.a end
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
    view.Ambient=Color3.fromRGB(130,130,130)
    view.LightColor=Color3.fromRGB(255,255,255)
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
