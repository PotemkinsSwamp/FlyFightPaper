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
    local outer=1+(4.8/3.62-1)*a
    s.Disk.Size=source.Disk.Size*Vector3.new(outer,1,outer)*s.k
    s.Iris.Size=source.Iris.Size*Vector3.new(r,1,r)*s.k
    s.a=a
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
-- Both the eight-fold crossing and the first combo credit play one recall.
-- A score arriving during intake or rebound cannot restart the animation.
local function awaken(s,now)
    if s.awake and now-s.awake<3.5 then return end
    s.awake=now
    s.surgeUntil=now+3.5
end
local function charge(s,level,now)
    if s.streak~=nil and s.streak<8 and level==8 then awaken(s,now) end
    if level==0 and s.streak~=0 then s.awake,s.surgeUntil=nil,nil end
    s.streak=level
    if s.surgeUntil then level=8 end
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

-- Use the same prebuilt, emissive Decals and slide curves as the Rare
-- finishes. The welded hull has a single top/bottom projection box.
local function dress(s)
    local root=script.Parent.Parent
    local motion=require(root.Shared.SkinMotion)
    local looks=root.Assets.SkinLooks
    s.layers={}
    s.motion=motion
    local function add(skin,key,tint,opacity,rate)
        local spec=motion.skins[skin]
        if not spec then return end
        for _,layer in spec.layers do
            if layer.name~=key then continue end
            local top=looks[skin].Layers[key]:Clone()
            top.Name="Horizon_"..key
            top.Face=Enum.NormalId.Top
            top.Color3=tint
            top.Transparency=1-opacity
            local bottom=top:Clone()
            bottom.Face=Enum.NormalId.Bottom
            top.Parent=s.body
            bottom.Parent=s.body
            table.insert(s.layers,{top=top,bottom=bottom,layer=layer,rate=rate,opacity=opacity})
        end
    end
    add("chrome","shine",Color3.fromRGB(139,134,255),.235,1.34)
    add("holographic","glint",Color3.fromRGB(192,226,255),.38,1.21)
end
local function sheen(s)
    for _,pair in s.layers do
        local sx,_,ox,_,sy,oy,_,glow=s.motion.state(pair.layer,s.time*pair.rate)
        local top,bottom=pair.top,pair.bottom
        if not pair.ready then
            pair.ready=true
            top.UVScale=Vector2.new(sx,sy)
            bottom.UVScale=Vector2.new(-sx,sy)
            top.EmissiveStrength=glow*.67
            bottom.EmissiveStrength=glow*.67
        end
        top.UVOffset=Vector2.new(ox,oy)
        bottom.UVOffset=Vector2.new(ox+sx,oy)
    end
end

-- Each head and its short tail live in core space. A flight turn cannot
-- stretch them into a wake. Control points are allocated only on attachment.
local function stream(s,side)
    local nodes={}
    local beams={}
    local hue=if side<0 then Color3.fromRGB(255,46,203) else Color3.fromRGB(34,194,255)
    local white=Color3.new(1,1,1)
    for i=1,4 do
        local a=Instance.new("Attachment")
        a.Name=if i==4 then "FluxHead" else "FluxGuide"
        a.Parent=s.Core
        nodes[i]=a
        if i==1 then continue end
        local b=Instance.new("Beam")
        b.Name="Infall"
        b.Attachment0=nodes[i-1]
        b.Attachment1=a
        b.FaceCamera=true
        b.LightEmission=1
        b.LightInfluence=0
        b.Brightness=2.6
        b.Segments=6
        b.Color=ColorSequence.new(hue:Lerp(white,((i-2)/3)^3),hue:Lerp(white,((i-1)/3)^3))
        b.Transparency=NumberSequence.new(((5-i)/3)^3,((4-i)/3)^3)
        b.Width0=.17*s.k*((i-2)/3)
        b.Width1=.17*s.k*((i-1)/3)
        b.Parent=s.Core
        beams[i-1]=b
    end
    local head=nodes[4]
    local glow=Instance.new("ParticleEmitter")
    glow.Name="RecycledLight"
    glow.Texture="rbxassetid://127060728070099"
    glow.LockedToPart=true
    glow.LightInfluence=0
    glow.LightEmission=1
    glow.Rate=14
    glow.Speed=NumberRange.new(0)
    glow.Lifetime=NumberRange.new(.21)
    glow.Size=NumberSequence.new(1.10*s.k,1.66*s.k)
    glow.Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,.4),NumberSequenceKeypoint.new(.34,.15),NumberSequenceKeypoint.new(1,1)})
    glow.Color=ColorSequence.new(hue)
    glow.Parent=head
    return {nodes=nodes,beams=beams,side=side,glow=glow}
end

local pi=math.pi
local function smooth(t)
    return t*t*(3-2*t)
end
local function orbit(u,side,inner,outer)
    -- A turn inwards, a high pass over the lensed face, then an outward
    -- sweep to the rim. Endpoints coincide even when the clock wraps.
    local r,theta,h
    if u<.42 then
        local f=u/.42
        r=outer+(inner-outer)*smooth(f)
        theta=2*pi*(.72*f+.28*f*f)
        h=.108+.079*math.sin(pi*f)
    elseif u<.70 then
        local f=(u-.42)/.28
        local t=pi*f
        return Vector3.new(side*inner*math.cos(t),.108+inner*math.sin(t),side*.20*math.sin(2*t))
    else
        local f=(u-.70)/.30
        r=inner+(outer-inner)*smooth(f)
        theta=pi*(1+f)
        h=.108+.18*math.sin(pi*f)
    end
    return Vector3.new(side*r*math.cos(theta),h,side*r*math.sin(theta))
end

local function flow(s,arm,frame)
    local u=(s.time/2.38+(if arm.side>0 then .5 else 0))%1
    local inner=.92+.45*s.a
    local outer=2.08+.32*s.a
    local function point(phase)
        return frame:VectorToWorldSpace(orbit(phase%1,arm.side,inner,outer))*s.k
    end
    local step=.041
    local p0=point(u-4*step)
    local p1=point(u-3*step)
    local p2=point(u-2*step)
    for i,node in arm.nodes do
        local tangent=(p2-p0)/6
        node.Position=p1
        node.Axis=tangent.Unit
        if i>1 then arm.beams[i-1].CurveSize1=tangent.Magnitude end
        if i<4 then
            arm.beams[i].CurveSize0=tangent.Magnitude
            p0,p1,p2=p1,p2,point(u+(i-2)*step)
        end
    end
    -- Brightest where the light leaves the inner orbit.
    local flare=math.max(0,1-math.abs(u-.73)*10)
    arm.glow.Brightness=1.05+1.9*flare+.55*s.a
    return flare
end

function Nova.attach(model,fit,attach,preview)
    Nova.clear(model)
    local s={connections={},weld={},origin=fit.origin,k=fit.k,a=0,time=0,preview=preview,last=os.clock()}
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
    dress(s)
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
    s.arms={stream(s,-1),stream(s,1)}
    local function sync()
        if s.demo then
            s.demo,s.surgeUntil,s.awake,s.streak=nil,nil,nil,nil
        end
        charge(s,math.clamp(model:GetAttribute("NovaStreak") or 0,0,8),os.clock())
    end
    sync()
    table.insert(s.connections,model:GetAttributeChangedSignal("NovaStreak"):Connect(sync))
    -- Listen for new combo awards only. Equipping or streaming a model with
    -- a previous award must not replay it. Keep charge separate from score.
    table.insert(s.connections,model:GetAttributeChangedSignal("NovaCombo"):Connect(function()
        if not model:GetAttribute("NovaCombo") then return end
        local now=os.clock()
        s.demo=nil
        awaken(s,now)
        charge(s,math.clamp(model:GetAttribute("NovaStreak") or 0,0,8),now)
    end))
    local pilot=game.Players.LocalPlayer
    if game.PlaceId==0 and game:GetService("RunService"):IsStudio() and pilot and model.Name==tostring(pilot.UserId) then
        table.insert(s.connections,model:GetAttributeChangedSignal("NovaReplayAt"):Connect(function()
            if pilot:GetAttribute("Dev") then
                local now=os.clock()
                -- Press again during the climb to jump to maximum. At
                -- maximum the same button immediately restores real play.
                if not s.demo then
                    s.awake,s.surgeUntil=nil,nil
                    s.demo=now
                elseif now-s.demo<6.56 then s.demo=now-6.56
                else sync() end
            end
        end))
    end
end
local function distant(s,far)
    if s.far==far then return end
    s.far=far
    for _,pair in s.layers do
        pair.top.Transparency=if far then 1 else 1-pair.opacity
        pair.bottom.Transparency=pair.top.Transparency
    end
    for _,arm in s.arms do
        for _,beam in arm.beams do beam.Enabled=not far end
        arm.glow.Enabled=not far
    end
    s.light.Enabled=not far
end

-- The arch turns about the sphere, not the centre of the arch's bounding
-- box. The disk and iris move at different speeds around the same seat.
local function rotate(s,now)
    local dt=now-s.last
    if not s.preview then
        local camera=workspace.CurrentCamera
        local far=camera~=nil and (camera.CFrame.Position-s.body.Position).Magnitude>145
        distant(s,far)
        if far and dt<.066 then return end
    end
    s.last=now
    -- Give another combo at full charge a visible response on the skin too.
    local pulseAge=if s.surgeUntil then now-s.awake else math.huge
    local rush=math.max(0,1-math.abs(pulseAge-1.57)/.73)
    s.time+=dt*(1+.68*s.a+1.1*rush)
    local clock=s.time
    local frame=tilt*CFrame.Angles(0,-clock*.93,0)
    local disk=tilt*CFrame.Angles(0,-clock*1.58,0)
    local iris=tilt*CFrame.Angles(0,-clock*3.22,0)
    local scale=1+.45/.94*s.a
    local arc=frame*C(0,.47*scale*s.k,(source.Arc.Position.Z-10.43)*s.k)
    if s.preview then
        local at=s.body.CFrame*C(0,-.09*s.k,2.015*s.k)
        s.Disk.CFrame=at*C(0,.04*s.k,0)*disk
        s.Iris.CFrame=at*C(0,.04*s.k,0)*iris
        s.Arc.CFrame=at*arc
    else
        local base=s.origin*C(0,(.55+.36*s.a)*s.k,10.43*s.k)
        local socket=base*C(0,.04*s.k,0)
        s.weld.Disk.C0=socket*disk
        s.weld.Iris.C0=socket*iris
        s.weld.Arc.C0=base*arc
        if s.far then return end
        local flare=math.max(flow(s,s.arms[1],frame),flow(s,s.arms[2],frame))
        local pulse=.5-.5*math.cos(clock*3.55)
        s.light.Brightness=.23+1.2*rush+.68*pulse+.82*s.a+1.1*flare+(if s.level>=7 then .86 else 0)
    end
    if not s.nextShine or now>=s.nextShine then
        s.nextShine=now+1/30
        sheen(s)
    end
end
function Nova.awakening(model)
    local state=live[model]
    return state and state.awake
end
function Nova.step()
    if not next(live) then return end
    local now=os.clock()
    for model,s in live do
        if not model.Parent or not s.body.Parent then Nova.clear(model) continue end
        if s.demo then
            local age=now-s.demo
            if age<12 then
                charge(s,math.min(8,math.floor(age/.82)),now)
            else
                s.demo,s.surgeUntil,s.awake,s.streak=nil,nil,nil,nil
                charge(s,math.clamp(model:GetAttribute("NovaStreak") or 0,0,8),now)
            end
        end
        if s.surgeUntil and now>=s.surgeUntil then
            s.surgeUntil=nil
            charge(s,s.streak,now)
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
