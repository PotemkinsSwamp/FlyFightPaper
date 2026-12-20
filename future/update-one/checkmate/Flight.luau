-- Prebuilt mesh template in Trial. Use the same appearance and cleanup path as other shape skins.
local Checkmate={shape={pieces={}}}
local source=script:WaitForChild("CheckmateParts")
local live={}
local ascent,release,impact=.36,1.06,1.18
local tileTime=.76
local tileInterval=.115
local finish=impact+2*tileInterval+tileTime
local charcoal=Color3.fromRGB(38,32,34)
local C=CFrame.new
local function begins(name,prefix)
    return string.sub(name,1,#prefix)==prefix
end
local function queen(name)
    return begins(name,"Queen") or begins(name,"Jewel")
end
function Checkmate.fit(o)
    local k=math.min((o.zT-o.zN)/16.83,o.xo/7.484138)
    local origin=C(0,o.wy+.105*k,(o.zN+o.zT-16.83*k)*.5)
    return {placed={},origin=origin,k=k,wings={},guns={},boosters={},offsets={}}
end
function Checkmate.clear(model)
    local s=live[model]
    if not s then return end
    live[model]=nil
    s.credit:Disconnect()
    s.gone:Disconnect()
    -- A respawn can retire the plane during a pulse, while its finish is detached.
    for _,b in s.bands do
        if b.lit and b.finish then b.finish:Destroy() end
    end
end
local function copy(p,k)
    local part=p:Clone()
    part.Name="Skin-"..p.Name
    part.Size*=k
    part:SetAttribute("SkinPiece",true)
    return part,C(p.Position*k)*p.CFrame.Rotation
end
-- A local replay never writes a scoring attribute. Real hits and the desk
-- preview both enter this clock and use the existing welds.
local function cue(s,at)
    if s.at and at-s.at<finish then
        s.nextHit=true
    else
        s.at,s.nextHit=at,nil
        s.raised,s.struck=false,false
    end
end
function Checkmate.replay()
    local pilot=game.Players.LocalPlayer
    if not (game.PlaceId==0 and game:GetService("RunService"):IsStudio()
        and pilot and pilot:GetAttribute("Dev")) then return end
    local planes=workspace:FindFirstChild("Planes")
    local model=planes and planes:FindFirstChild(tostring(pilot.UserId))
    local s=model and live[model]
    if s and model:GetAttribute("State")=="DESK" then cue(s,workspace:GetServerTimeNow()) end
end
local glow=Color3.fromRGB(19,255,132)
local function light(part,k)
    local l=Instance.new("PointLight")
    l.Name="EmeraldLight"
    l.Color=glow
    l.Range=5.4*k
    l.Brightness=0
    l.Enabled=false
    l.Shadows=false
    l.Parent=part
    return l
end
local function emitter(part,name,k,pos,size,duration)
    local origin=Instance.new("Attachment")
    origin.Name=name
    origin.Position=pos*k
    origin.Parent=part
    local e=Instance.new("ParticleEmitter")
    e.Enabled=false
    e.Rate=0
    e.Name=name
    e.Texture="rbxassetid://127060728070099"
    e.LightInfluence=0
    e.LightEmission=1
    e.LockedToPart=true
    e.Color=ColorSequence.new(glow)
    e.Lifetime=NumberRange.new(duration)
    e.Size=NumberSequence.new(size*k,size*k*1.35)
    e.Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,.71),NumberSequenceKeypoint.new(.22,.26),
        NumberSequenceKeypoint.new(.68,.36),NumberSequenceKeypoint.new(1,1)})
    e.Speed=NumberRange.new(0)
    e.Parent=origin
    return e
end
local function prepare(s)
    local k=s.k
    s.halo=emitter(s.queen,"QueenAura",k,Vector3.new(0,.12,0),4.5,impact+.08)
    s.baseGlow=emitter(s.queen,"QueenLift",k,Vector3.new(0,-.99,0),3.5,impact+.11)
    s.queenLight=light(s.queen,k)
    s.flash=emitter(s.jet,"OutletFlare",k,Vector3.new(0,0,.38),4.1,.64)
    s.jetLight=light(s.jet,k)
    local sparks=emitter(s.jet,"EmeraldWake",k,Vector3.new(0,0,.36),.3,.42)
    sparks.Texture="rbxasset://textures/particles/SquareParticle.png"
    sparks.Color=ColorSequence.new(Color3.fromRGB(153,255,211),glow)
    sparks.EmissionDirection=Enum.NormalId.Back
    sparks.Size=NumberSequence.new(.38*k,.035*k)
    sparks.SpreadAngle=Vector2.new(14,14)
    sparks.Speed=NumberRange.new(12*k,25*k)
    sparks.Rotation=NumberRange.new(0,90)
    sparks.RotSpeed=NumberRange.new(-190,190)
    sparks.LightEmission=.78
    sparks.Transparency=NumberSequence.new(0,1)
    s.sparks=sparks
end
local function shine(l,level)
    l.Enabled=level>.01
    l.Brightness=level
end
local function illuminate(s,t,rise)
    if not s.halo then prepare(s) end
    if not s.raised and t<impact then
        s.raised=true
        s.halo:Emit(2)
        s.baseGlow:Emit(2)
    end
    local after=t-impact
    shine(s.queenLight,if after<0 then 2.35*rise else 5*math.clamp(1-after/.31,0,1)^2)
    if not s.struck and after>=0 then
        s.struck=true
        s.lastSlam=s.at+impact
        if after<.32 then
            s.flash:Emit(2)
            s.sparks:Emit(19)
        end
    end
    shine(s.jetLight,if after<0 then 0 else 4*math.clamp(1-after/.69,0,1)^2)
end
-- Share the actual landing, including a queued second fold, with the equipped wake.
function Checkmate.lastSlam(model)
    local s=live[model]
    return s and s.lastSlam
end
function Checkmate.attach(model,fit,attach,preview)
    local k=fit.k
    local pivot=fit.origin*C(0,.345*k,11.27*k)
    local s={moving={},bands={},k=k,pivot=pivot,rest=true}
    for _,p in source:GetChildren() do
        local part,rel=copy(p,k)
        local home=fit.origin*rel
        local moves=queen(p.Name)
        local weld=attach(part,home,moves)
        if preview then continue end
        if moves then
            table.insert(s.moving,{weld=weld,offset=pivot:ToObjectSpace(home)})
        end
        if p.Name=="body" then s.body=part
        elseif p.Name=="Queen1" then s.queen=part
        elseif p.Name=="Jet" then s.jet=part end
        local rim=begins(p.Name,"Rim")
        local tile=rim or begins(p.Name,"Check")
        if tile or begins(p.Name,"Jewel") or begins(p.Name,"Stone") or begins(p.Name,"Jet") then
            -- Brighten opposite stones in pairs so a half-turn reads from the chase camera.
            local index=tonumber(p.Name:match("%d+"))
            local delay=if moves then .19-impact+(index-1)*.125 else 0
            -- Each Check mesh holds just one opposing pair on the two diagonals.
            if tile then delay=(index-1)*tileInterval end
            if p.Name=="Stone" then delay=-.08 end
            table.insert(s.bands,{p=part,tile=tile,rim=rim,moving=moves,delay=delay,color=part.Color,material=part.Material,finish=part:FindFirstChildOfClass("SurfaceAppearance")})
        end
    end
    if preview then return end
    live[model]=s
    s.gone=s.body.Destroying:Connect(function() Checkmate.clear(model) end)
    s.credit=model:GetAttributeChangedSignal("CheckmateHit"):Connect(function()
        if live[model]~=s then return end
        local at=model:GetAttribute("CheckmateHit")
        if not at then return end
        cue(s,at)
    end)
end
local function ease(u)
    u=math.clamp(u,0,1)
    return u*u*(3-2*u)
end
local emerald=Color3.fromRGB(5,132,79)
local mint=Color3.fromRGB(102,255,174)
function Checkmate.step()
    if not next(live) then return end
    local now=workspace:GetServerTimeNow()
    for model,s in live do
        if not model.Parent or not s.body.Parent then Checkmate.clear(model) continue end
        if not s.at then continue end
        local t=math.max(0,now-s.at)
        -- Let the queen settle in midair, then draw her up for a short, accelerating strike.
        local rise=1-(1-math.min(t/ascent,1))^3
        local hover=math.clamp((t-ascent)/(release-ascent),0,1)
        local drop=math.clamp((t-release)/(impact-release),0,1)
        local lift=(1.22*rise-.12*math.sin(math.pi*hover)^2+.22*ease((hover-.7)/.3))*(1-drop^3)
        illuminate(s,t,rise)
        local angle=math.pi*ease((t-.09)/.84)
        local at=s.pivot*C(0,lift*s.k,0)*CFrame.Angles(0,angle,0)
        if t>=impact then at=s.pivot end -- half-turn symmetry, reset to exact rest
        if t<impact or not s.rest then
            for _,m in s.moving do m.weld.C0=at*m.offset end
            s.rest=t>=impact
        end
        for _,b in s.bands do
            local age=t-impact-b.delay
            local duration=if b.tile or b.p==s.jet then tileTime else (if b.moving then .48 else .63)
            if age>=0 and age<duration then
                if not b.lit then
                    b.lit=true
                    if b.finish then b.finish.Parent=nil end
                    b.p.Material=Enum.Material.Neon
                end
                if b.tile then
                    -- Hard impact, hold the completed move briefly, then fade to black.
                    local tone=if b.rim then mint else emerald
                    b.p.Color=tone:Lerp(charcoal,ease((age-.43)/(tileTime-.43)))
                else
                    b.p.Color=emerald:Lerp(Color3.fromRGB(8,67,43),ease(age/duration))
                end
            elseif b.lit then
                b.lit=false
                b.p.Color=b.color
                b.p.Material=b.material
                if b.finish then b.finish.Parent=b.p end
            end
        end
        if t>=finish then
            s.at=nil
            if s.nextHit then cue(s,now) end
        end
    end
end
-- Only draw the small static picture for a visible Looks entry.
function Checkmate.icon(parent)
    local v=Instance.new("ViewportFrame")
    v.Name="Print"
    v.BackgroundTransparency=1
    v.Size=UDim2.fromScale(.86,.59)
    v.Position=UDim2.fromScale(.07,.06)
    v.ZIndex=2
    v.Ambient=Color3.fromRGB(190,185,173)
    v.LightColor=Color3.fromRGB(255,247,220)
    v.LightDirection=Vector3.new(-.6,-1,.25)
    local cam=Instance.new("Camera")
    cam.FieldOfView=28
    cam.CFrame=CFrame.lookAt(Vector3.new(21,17,-15),Vector3.new(0,0,9.6))
    cam.Parent=v
    v.CurrentCamera=cam
    for _,p in source:GetChildren() do
        local part=copy(p,1)
        part.Parent=v
    end
    v.Parent=parent
end
return Checkmate
