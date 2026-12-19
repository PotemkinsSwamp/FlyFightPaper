-- Local joints only. All offsets use the actual fitted span and centre.
local Plush={}
local stuffing=require(script.Parent.PlaneDeaths).Stuffing
local worn={}
local cloth,loading,failed,images
local base="rbxasset://textures/firstfold_vault_paper/CursedPlush/SET/"
function Plush.finish(part)
    if part.Name=="Skin-lining" then
        part.Material=Enum.Material.Neon
        part.Color=Color3.fromRGB(247,116,255)
        part.Transparency=1
        return
    end
    part.TextureID=base.."Plush.png"
    part.Material=Enum.Material.Fabric
    part.Color=Color3.new(1,1,1)
    part.Reflectance=0
    while loading do task.wait() end
    if failed then return end
    if not cloth then
        loading=true
        images={}
        local ok,surface=pcall(function()
            local maps={}
            for key,name in {ColorMap="Plush",RoughnessMap="Soft",MetalnessMap="Metal",NormalMap="Pile"} do
                local image=assert(AssetService:CreateEditableImageAsync(Content.fromUri(base..name..".png")),name)
                images[key]=image
                maps[key]=Content.fromObject(image)
            end
            -- Cosmetic lighting may be omitted under memory pressure. Keep the fabric.
            local okMask,pulse=pcall(function()
                return AssetService:CreateEditableImageAsync(Content.fromUri(base.."Pulse.png"))
            end)
            if okMask and pulse then
                images.Pulse=pulse
                maps.EmissiveMask=Content.fromObject(pulse)
                local okGlow,lit=pcall(function() return AssetService:CreateSurfaceAppearanceAsync(maps) end)
                if okGlow and lit then
                    lit.EmissiveStrength=0
                    return lit
                end
                maps.EmissiveMask=nil
                pulse:Destroy()
                images.Pulse=nil
            end
            return assert(AssetService:CreateSurfaceAppearanceAsync(maps))
        end)
        if ok then
            cloth=surface
        else
            failed=true
            for _,image in images do image:Destroy() end
            warn("Plush material fallback",surface)
        end
        loading=false
    end
    if cloth then cloth:Clone().Parent=part end
end

local function ease(f)
    f=math.clamp(f,0,1)
    return f*f*(3-2*f)
end
function Plush.clear(model)
    local s=worn[model]
    if s and s.tag and s.tag.Parent then s.tag.StudsOffset=s.tagRest end
    worn[model]=nil
end
local function rig(model,parts,placed,preview)
    local body=placed.body
    local unit=body[2].Z/465
    local origin=body[1].Position-Vector3.new(0,22,232.5)*unit
    local joints={}
    for name,part in parts do
        if name=="body" then continue end
        local weld=part:FindFirstChildOfClass("Weld")
        if not preview and not weld then return end
        joints[name]={rest=placed[name][1],weld=weld,part=part}
    end
    local function at(x,y,z)
        return CFrame.new(origin+Vector3.new(y,z,x)*unit)
    end
    local function light(name,color,range)
        local glow=Instance.new("PointLight")
        glow.Range=range*unit
        glow.Brightness=0
        glow.Color=color
        -- Put the source just above the velvet so the raised laces catch it in daylight.
        local socket=Instance.new("Attachment")
        socket.Name="SeamLight"
        socket.Position=(if name=="heart" then Vector3.new(0,18,16) else Vector3.new(0,10,0))*unit
        socket.Parent=parts[name]
        glow.Parent=socket
        return glow
    end
    local rng=Random.new()
    local heart=parts.heart:FindFirstChildOfClass("SurfaceAppearance")
    local eye=parts.crown:FindFirstChildOfClass("SurfaceAppearance")
    if heart then heart.EmissiveTint=Color3.fromRGB(255,157,203) end
    if eye then eye.EmissiveTint=Color3.fromRGB(143,255,68) end
    return {j=joints,unit=unit,wear=0,at=at,seen=0,rng=rng,root=model:FindFirstChild("Root"),
        heart=heart,eye=eye,size=parts.heart.Size,bank=0,seed=rng:NextNumber(0,6.28),
        retry=0,scan=0,preview=0,
        pulse=light("heart",Color3.fromRGB(255,64,148),106),
        leak=light("lining",Color3.fromRGB(176,60,255),68),
        nextLick=workspace:GetServerTimeNow()+rng:NextNumber(2,4)}
end
function Plush.attach(model,parts,placed)
    Plush.clear(model)
    worn[model]=rig(model,parts,placed,false)
end
local function around(cf,rot)
    return cf*rot*cf:Inverse()
end
local function move(s,name,delta)
    local j=s.j[name]
    if j.weld then j.weld.C0=delta*j.rest else j.part.CFrame=delta*j.rest end
end
-- The same local near-miss cue as Noob Blade. It never writes a hit, damage or score.
local function enemy(model,other)
    if not other or model==other then return false end
    local team=model:GetAttribute("Team") or ""
    return team=="" or team~=other:GetAttribute("Team")
end

local function react(s,now,source)
    local v=s.root.CFrame:VectorToObjectSpace(source-s.root.Position)
    -- Hold a direction through the bite instead of whipping around on every new shot.
    s.yaw=if v.Magnitude<.01 then math.pi else math.atan2(-v.X,-v.Z)
    s.reaction=now
    s.lick=nil
    s.retry=now+4.6
    s.nextLick=now+s.rng:NextNumber(8,13)
end

function Plush.passing(shooter,a,b,radius)
    if not next(worn) then return end
    local now=workspace:GetServerTimeNow()
    local path=b-a
    local len2=path:Dot(path)
    for model,s in worn do
        if now<s.retry or not s.root or model:GetAttribute("State")~="FLYING" or not enemy(model,shooter) then continue end
        local rel=s.root.Position-a
        local t=if len2>.00001 then math.clamp(rel:Dot(path)/len2,0,1) else 0
        if (rel-path*t).Magnitude<radius then
            local src=shooter:FindFirstChild("Root")
            react(s,now,if src then src.Position else a)
        end
    end
end

-- A close pilot actually following this one's line for a moment also draws a look.
-- Scan only the planes, five times a second. A sustained chase gets one reaction.
local function follow(model,s,now)
    if now<s.scan then return end
    s.scan=now+.20
    local origin=s.root.CFrame
    local nearest,range=nil,44
    for _,other in model.Parent:GetChildren() do
        if other:GetAttribute("State")~="FLYING" or not enemy(model,other) then continue end
        local root=other:FindFirstChild("Root")
        if not root or root.CFrame.LookVector:Dot(origin.LookVector)<.78 then continue end
        local d=origin:PointToObjectSpace(root.Position)
        if d.Z>7 and d.Z<range and d.X*d.X+d.Y*d.Y<(.35*d.Z+2)^2 then
            nearest,range=root,d.Z
        end
    end
    if s.chaser~=nearest then
        s.chaser,s.since,s.noticed=nearest,now,false
    elseif nearest and not s.noticed and now-s.since>.65 then
        s.noticed=true
        if now>=s.retry then react(s,now,nearest.Position) end
    end
end

local function pose(s,now,t,power)
    local u=s.unit
    local function shift(x,y,z)
        return CFrame.new(y*u,z*u,x*u)
    end
    local r=if s.reaction then now-s.reaction else 10
    local glance=ease((r-.04)/.46)*ease((3.42-r)/.54)
    local raise=ease(r/.30)*ease((3.52-r)/.34)
    -- Three quick closures. A slow stretch into each bite, then a sharp snap.
    local bite=0
    local impact=0
    for i=0,2 do
        local g=r-.46-.46*i
        bite+=ease(g/.195)*ease((.312-g)/.062)
        impact+=ease((g-.264)/.05)*ease((.425-g)/.105)
    end
    local anger=raise*ease((2.06-r)/.27)
    local tiltToChaser=.165*raise+.035*bite-.061*impact
    local head=shift(0,0,33*raise+6*bite-2.4*impact)
        *around(s.at(208,0,20),CFrame.Angles(0,(s.yaw or 0)*glance,0)*CFrame.Angles(tiltToChaser,0,.095*math.sin(7*r)*anger))
    local f=if raise>0 then math.clamp((r-1.92)/.86,0,1) elseif s.lick then math.clamp((now-s.lick)/.85,0,1) else 0
    local lick=ease(f/.27)*ease((1-f)/.27)
    local wild=power*(1-raise)
    local phase=if power>0 then t%.67 else (now+s.seed)%1.45
    local beat=math.exp(-((phase-.095)/.072)^2)+.76*math.exp(-((phase-.294)/.074)^2)
    local breathe=.45*math.sin(now*2.35+s.seed)
    local crown=head*shift(0,0,breathe+lick+2.8*wild+2.4*bite)
        *around(s.at(188,0,19),CFrame.Angles(.125*lick+.231*wild+.224*bite-.035*anger,0,0))
    move(s,"crown",crown)
    local jaw=head*around(s.at(160.68,0,19.4),CFrame.Angles(-.079*bite,0,0))
    move(s,"jaw",jaw)
    move(s,"grin",head*around(s.at(160.68,0,19.4),CFrame.Angles(.275*lick+.515*wild+.67*bite-.11*anger,0,0)))
    local spin=math.pi*4*ease(t/1.35)+.075*math.sin(now*2)+anger*(.36+.48*impact)
    move(s,"button",crown*around(s.at(154.9,24.5,39.6),CFrame.fromAxisAngle(Vector3.new(.39,.72,-1).Unit,spin)))
    local clock=now+s.seed
    for name,sign in {earL=-1,earR=1} do
        local q=clock+.17*sign
        local flutter=.207*math.sin(q*4.85)+.081*math.sin(q*8.7)+.047*math.sin(q*2.16)
        local twitch=.42*math.exp(-(((q%4.3)-.66)/.19)^2)
        local earWave=flutter+twitch+.215*s.bank*sign
        local lift=wild*(1.42+.27*math.sin(t*9+.63*sign)+.23*beat)
            +raise*(.58+.41*bite-.35*impact)
        local sweep=.16*math.sin(q*3.7)+.11*s.bank+.28*wild*math.sin(t*5.7+sign)
        if sign==-1 then lift-=.48*ease((s.wear-.42)/.58)*(1-wild)*(1-raise) end
        local fold=around(s.at(181,sign*22,54),CFrame.Angles(.10*math.sin(5*q),sweep,sign*(earWave+lift)))
        move(s,name,crown*fold)
    end
    local pull=around(s.at(160,-44,18),CFrame.Angles(.23*math.sin(clock*4.1)+wild*.22+.48*impact,0,.18*s.bank-.2*lick))
    move(s,"pull",jaw*pull)
    local tongue=shift(-44*lick-43*wild,(15-30*ease(f))*lick,2.25*lick+3.2*wild)
    move(s,"tongue",head*tongue*around(s.at(183,0,16),CFrame.Angles(.78*lick+wild*(-.09+.09*math.sin(14*now)),0,0)))
    -- This glow is masked to the sewn heart fabric itself. The black thread stays dark.
    local pulse=power*(.33+.67*beat)
    local lift=.45*beat+2.3*pulse
    move(s,"heart",crown*shift(lift*.5,0,lift*.85))
    s.j.heart.part.Size=s.size*(1+.012*beat+.125*pulse)
    if s.heart then s.heart.EmissiveStrength=.055*beat+power*(1.05+2.35*beat) end
    if s.eye then s.eye.EmissiveStrength=power*1.6+anger*(1.7+2*impact) end
    local spread=math.min(4.15,power*(1.9+.95*beat)+3.75*s.wear)
    move(s,"leftLip",shift(0,-spread,0))
    move(s,"rightLip",shift(0,spread,0))
    move(s,"lining",shift(0,0,5.1*power))
    s.pulse.Brightness=.12*beat+power*(1.2+beat*4)
    s.leak.Brightness=.25*power
    s.j.lining.part.Transparency=1-power*(.28+.14*beat)
end

function Plush.preview(model,parts,placed)
    local s=rig(model,parts,placed,true)
    local cycle
    return function(clock)
        local t=clock%15
        s.lick=.65
        local age=math.max(0,t-2.15)
        local active=t>=2.15 and age<10
        if active~=cycle then
            cycle=active
            model:SetAttribute("PlushPreview",if active then workspace:GetServerTimeNow()-age else nil)
        end
        pose(s,clock,age,if active then ease(age/.33)*ease((10-age)/.65) else 0)
    end
end

function Plush.step()
    if not next(worn) then return end
    local now=workspace:GetServerTimeNow()
    for model,s in worn do
        if not (model.Parent and s.root and s.root.Parent and s.j.heart.weld.Parent) then
            Plush.clear(model)
            continue
        end
        -- The swept-up ears and rotating face cross the ordinary nameplate.
        -- Leave other skins and a replacement character's billboard alone.
        if not s.tag or not s.tag.Parent then
            s.tag=s.root:FindFirstChild("PilotName")
            if s.tag and s.tag:IsA("BillboardGui") then
                s.tagRest=s.tag.StudsOffset
                s.tag.StudsOffset=s.tagRest+Vector3.new(0,math.clamp(72*s.unit,1.7,4),0)
            else
                s.tag=nil
            end
        end
        local signal=math.max(model:GetAttribute("PlushCombo") or 0,model:GetAttribute("PlushPreview") or 0)
        local t=now-signal
        local power=if signal>0 then ease(t/.33)*ease((10-t)/.65) else 0
        if signal>s.seen then s.seen=signal s.lick=nil s.nextLick=now+12 end
        local flying=model:GetAttribute("State")=="FLYING"
        if flying then
            follow(model,s,now)
        else
            s.chaser=nil
            if s.wasFlying then s.reaction=nil s.retry=0 end
        end
        s.wasFlying=flying
        local preview=model:GetAttribute("PlushLookBack") or 0
        if preview>s.preview then
            s.preview=preview
            react(s,now,s.root.CFrame:PointToWorldSpace(Vector3.new(0,0,32)))
        end
        if now>=s.nextLick then
            s.lick=now
            s.nextLick=now+s.rng:NextNumber(6.5,12.5)
        end
        local dt=math.clamp(now-(s.last or now),0,.12)
        s.last=now
        local turn=math.clamp(s.root.CFrame:VectorToObjectSpace(s.root.AssemblyAngularVelocity).Y,-1.5,1.5)
        s.bank+=(turn-s.bank)*(1-math.exp(-dt*7))
        local hp=math.clamp((model:GetAttribute("Health") or 1)/math.max(1,model:GetAttribute("MaxHealth") or 1),0,1)
        local damage=if flying then 1-hp else 0
        s.wear=if not flying or hp>=1 then 0 else (s.wear or 0)+(damage-(s.wear or 0))*(1-math.exp(-dt*9))
        stuffing.shed(model,s.root,hp,flying,dt)
        pose(s,now,t,power)
    end
end
return Plush
