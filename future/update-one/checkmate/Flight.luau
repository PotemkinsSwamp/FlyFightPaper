-- Prebuilt mesh template in Trial. Use the same appearance and cleanup path as other shape skins.
local Checkmate={shape={pieces={}}}
local source=script:WaitForChild("CheckmateParts")
-- Studio preview uses the companion colour atlas from the same mesh revision.
local previewTexture=source.body.MeshId:gsub("body%.mesh$","Board.png")
local live={}
local impact=.518
local tileTime=.46
local tileInterval=.095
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
end
local function copy(p,k)
    local part=p:Clone()
    part.Name="Skin-"..p.Name
    part.TextureID=previewTexture
    part.Size*=k
    part:SetAttribute("SkinPiece",true)
    return part,C(p.Position*k)*p.CFrame.Rotation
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
        if p.Name=="body" then s.body=part end
        local rim=begins(p.Name,"Rim")
        local tile=rim or begins(p.Name,"Check")
        if tile or begins(p.Name,"Jewel") or begins(p.Name,"Stone") or begins(p.Name,"Jet") then
            -- Brighten opposite stones in pairs so a half-turn reads from the chase camera.
            local index=tonumber(p.Name:match("%d+"))
            local delay=if moves then -.45+(index-1)*.067 else 0
            -- Each Check mesh holds just one opposing pair on the two diagonals.
            if tile then delay=(index-1)*tileInterval end
            if begins(p.Name,"Stone") then delay=.085 end
            table.insert(s.bands,{p=part,tile=tile,rim=rim,delay=delay,color=part.Color,material=part.Material,texture=part.TextureID})
        end
    end
    if preview then return end
    live[model]=s
    s.gone=s.body.Destroying:Connect(function() Checkmate.clear(model) end)
    s.credit=model:GetAttributeChangedSignal("CheckmateHit"):Connect(function()
        if live[model]~=s then return end
        local at=model:GetAttribute("CheckmateHit")
        if not at then return end
        if s.at and at-s.at<.54 then s.nextHit=true else s.at=at s.nextHit=nil end
    end)
end
local function ease(u)
    u=math.clamp(u,0,1)
    return u*u*(3-2*u)
end
local jade=Color3.fromRGB(29,226,142)
local emerald=Color3.fromRGB(5,132,79)
local mint=Color3.fromRGB(102,255,174)
function Checkmate.step()
    if not next(live) then return end
    local now=workspace:GetServerTimeNow()
    for model,s in live do
        if not model.Parent or not s.body.Parent then Checkmate.clear(model) continue end
        if not s.at then continue end
        local t=math.max(0,now-s.at)
        local rise=1-(1-math.min(t/.16,1))^3
        local drop=math.clamp((t-.44)/(impact-.44),0,1)
        local lift=.16*rise*(1-drop*drop)
        local angle=math.pi*ease((t-.055)/.355)
        local at=s.pivot*C(0,lift*s.k,0)*CFrame.Angles(0,angle,0)
        if t>=impact then at=s.pivot end -- half-turn symmetry, reset to exact rest
        if t<impact or not s.rest then
            for _,m in s.moving do m.weld.C0=at*m.offset end
            s.rest=t>=impact
        end
        for _,b in s.bands do
            local age=t-impact-b.delay
            if age>=0 and age<(if b.tile then tileTime else .245) then
                if not b.lit then
                    b.lit=true
                    b.p.TextureID=""
                    b.p.Material=Enum.Material.Neon
                end
                if b.tile then
                    -- Hard impact, hold the completed move briefly, then fade to black.
                    local tone=if b.rim then mint else emerald
                    b.p.Color=tone:Lerp(charcoal,ease((age-.205)/(tileTime-.205)))
                else
                    b.p.Color=jade:Lerp(Color3.fromRGB(8,67,43),ease(age/.245))
                end
            elseif b.lit then
                b.lit=false
                b.p.Color=b.color
                b.p.Material=b.material
                b.p.TextureID=b.texture
            end
        end
        if t>=.815 and s.nextHit then
            s.nextHit=nil
            s.at=now
        elseif t>=finish then s.at=nil end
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
