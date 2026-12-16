-- Local joints only. All offsets use the actual fitted span and centre.
local Plush={}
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
    worn[model]=nil
end
function Plush.attach(model,parts,placed)
    local body=placed.body
    local unit=body[2].Z/465
    local origin=body[1].Position-Vector3.new(0,21,232.5)*unit
    local joints={}
    for name,part in parts do
        if name=="body" then continue end
        local weld=part:FindFirstChildOfClass("Weld")
        if not weld then return end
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
        socket.Position=(if name=="heart" then Vector3.new(0,14,15) else Vector3.new(0,10,0))*unit
        socket.Parent=parts[name]
        glow.Parent=socket
        return glow
    end
    local rng=Random.new()
    worn[model]={j=joints,unit=unit,at=at,seen=0,rng=rng,
        pulse=light("heart",Color3.fromRGB(255,50,136),113),
        leak=light("lining",Color3.fromRGB(176,60,255),94),
        nextLick=workspace:GetServerTimeNow()+rng:NextNumber(2,4)}
end
local function around(cf,rot)
    return cf*rot*cf:Inverse()
end
local function move(s,name,delta)
    local j=s.j[name]
    j.weld.C0=delta*j.rest
end
function Plush.step()
    if not next(worn) then return end
    local now=workspace:GetServerTimeNow()
    for model,s in worn do
        if not (model.Parent and s.j.heart.weld.Parent) then
            worn[model]=nil
            continue
        end
        local signal=math.max(model:GetAttribute("PlushCombo") or 0,model:GetAttribute("PlushPreview") or 0)
        local t=now-signal
        local power=if signal>0 then ease(t/.38)*ease((10-t)/.7) else 0
        if signal>s.seen then s.seen=signal s.lick=nil s.nextLick=now+12 end
        if now>=s.nextLick then
            s.lick=now
            s.nextLick=now+s.rng:NextNumber(6.5,12.5)
        end
        local f=if s.lick then math.clamp((now-s.lick)/.85,0,1) else 0
        local lick=ease(f/.32)*ease((1-f)/.29)*(1-power)
        local phase=if power>0 then t%.52 else now%1.36
        local beat=math.exp(-((phase-.10)/.07)^2)+.7*math.exp(-((phase-.29)/.062)^2)
        local u=s.unit
        local function shift(x,y,z)
            return CFrame.new(y*u,z*u,x*u)
        end
        local breathe=.38*math.sin(now*2.35)
        local root=model:FindFirstChild("Root")
        local turn=if root then math.clamp(root.AssemblyAngularVelocity.Y,-2,2) else 0
        local crown=shift(0,0,breathe+1.25*lick+2.3*power)*around(s.at(188,0,19),CFrame.Angles(.104*lick+.215*power,0,0))
        move(s,"crown",crown)
        -- Endpoints of the upper zip arc sit on this axis at both corners.
        move(s,"grin",around(s.at(160.68,0,19.4),CFrame.Angles(.255*lick+.465*power,0,0)))
        move(s,"button",crown*around(s.at(154.9,24.5,39.6),CFrame.fromAxisAngle(Vector3.new(.39,.72,-1).Unit,math.pi*4*ease(t/1.35)+.075*math.sin(now*2))))
        for name,sign in {earL=-1,earR=1} do
            local wave=.068*math.sin(now*4+sign)+.052*turn*sign+.032*math.sin(now*9)
            local fold=around(s.at(181,sign*22,54),CFrame.Angles(0,.045*turn,sign*(wave+power*1.34)))
            move(s,name,crown*fold)
        end
        local pull=around(s.at(160,-44,18),CFrame.Angles(.22*math.sin(now*4.1)+power*.22,0,.15*turn-.2*lick))
        move(s,"pull",pull)
        local sweep=12-25*ease(f)
        local tongue=shift(-37*lick-43*power,sweep*lick,1.65*lick+2.9*power)
        local tilt=.58*lick+power*(-.10+.072*math.sin(14*now))
        move(s,"tongue",tongue*around(s.at(183,0,16),CFrame.Angles(tilt,0,0)))
        local lift=.46*beat+power*(.28+beat*.63)
        move(s,"heart",crown*shift(lift*.58,0,lift*.77))
        move(s,"leftLip",shift(0,-3.3*power,0))
        move(s,"rightLip",shift(0,3.3*power,0))
        move(s,"lining",shift(0,0,6.1*power))
        s.pulse.Brightness=.1*beat+power*(3.75+beat*4.5)
        s.leak.Brightness=power*(3.4+beat*2.5)
        s.j.lining.part.Transparency=1-power*.92
    end
end
return Plush
