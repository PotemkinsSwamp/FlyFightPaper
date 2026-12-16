-- Client-only cotton from the same three tufts sewn into the wing model.
-- Called by CombatEffects and PlaneDeaths. No collision, health or score changes.
local Stuffing={}
local asset="rbxasset://textures/firstfold_vault_paper/CursedPlush/SET/"
local rng=Random.new()
local active={}
local spare={}
local template,connection
local budgets=setmetatable({},{__mode="k"})
local container=Instance.new("Folder")
container.Name="PlushStuffing"
container.Parent=workspace
local function low()
    return Root:GetAttribute("Quality")=="Low"
end
local function close(position)
    local camera=workspace.CurrentCamera
    return camera and (camera.CFrame.Position-position).Magnitude<(if low() then 180 else 420)
end
function Stuffing.isPlush(model)
    return model and model:GetAttribute("Skin")=="toybox_cursed_plush"
end
local function update(dt)
    for i=#active,1,-1 do
        local q=active[i]
        q.age+=dt
        local a=q.age/q.life
        local tuft=q.part
        if a>=1 then
            tuft.Parent=nil
            table.insert(spare,tuft)
            active[i]=active[#active]
            active[#active]=nil
        else
            local t=q.age
            local flutter=math.sin(q.seed+t*7)-math.sin(q.seed)
            local drift=q.velocity*((1-math.exp(-2.6*t))/2.6)
            local pos=q.start+drift+q.side*flutter*.26+Vector3.yAxis*(flutter*.19-4*t*t)
            tuft.CFrame=CFrame.new(pos)*CFrame.Angles(q.seed+t*3.7,q.spin*t,q.seed-t*2.4)
            tuft.Transparency=math.clamp((a-.59)/.41,0,1)^2
        end
    end
    if #active==0 and connection then
        connection:Disconnect()
        connection=nil
    end
end
local function toss(pos,velocity,side,size,lifetime)
    local limit=if low() then 38 else 96
    if #active>=limit then return end
    local part=table.remove(spare)
    if not part then
        if template then
            part=template:Clone()
        else
            -- A soft, pale fleck while Studio is loading the tuft.
            part=Instance.new("Part")
            part.Shape=Enum.PartType.Ball
            part.Material=Enum.Material.Fabric
            part.Color=Color3.fromRGB(255,245,224)
        end
        part.Name="Cotton"
        part.Anchored=true
        part.CanCollide=false
        part.CanQuery=false
        part.CanTouch=false
        part.CastShadow=false
    elseif template and not part:IsA("MeshPart") then
        part:Destroy()
        return toss(pos,velocity,side,size,lifetime)
    end
    part.Size=Vector3.new(size,size*.81,size*rng:NextNumber(.71,1.06))
    part.Transparency=0
    part.CFrame=CFrame.new(pos)
    part.Parent=container
    table.insert(active,{part=part,start=pos,age=0,life=lifetime,side=side,velocity=velocity,
        seed=rng:NextNumber(0,6.28),spin=rng:NextNumber(-6,6)})
    if not connection then connection=RunService.Heartbeat:Connect(update) end
end

-- A hit scatters a handful at the contact point. At a fold the whole filling escapes.
function Stuffing.burst(model,at,damage,fold)
    if not Stuffing.isPlush(model) then return false end
    if not at or not close(at) then return true end
    local count=if fold then 32 else math.clamp(math.ceil(damage*.4),3,12)
    if low() then count=math.ceil(count*.5) end
    local body=model:FindFirstChild("Root")
    local forward=if body then body.CFrame.LookVector else Vector3.zero
    for i=1,count do
        local dir=rng:NextUnitVector()
        local speed=if fold then rng:NextNumber(10,33) else rng:NextNumber(6,19)
        toss(at+dir*.4,dir*speed+Vector3.yAxis*4+forward*(if fold then 9 else 14),
            dir:Cross(Vector3.yAxis),rng:NextNumber(.34,if fold then 1.32 else .92),
            rng:NextNumber(.65,if fold then 2.15 else 1.17))
    end
    return true
end

-- Continuous shedding is independent of the equipped trail. Use fractional
-- emission credit so even the first small tear sheds at a steady pace.
function Stuffing.shed(model,root,ratio,flying,dt)
    if not Stuffing.isPlush(model) then budgets[model]=nil return false end
    if not flying or ratio>=1 or ratio<=0 or not close(root.Position) then
        budgets[model]=nil
        return true
    end
    local rate=if ratio<=.25 then 19 elseif ratio<=.5 then 11 elseif ratio<=.75 then 6 else 2
    local credit=(budgets[model] or 0)+math.min(dt,.12)*rate*(if low() then .55 else 1)
    budgets[model]=credit%1
    if credit<1 then return true end
    local look=model:FindFirstChild("Appearance")
    local body=look and look:FindFirstChild("Skin-body")
    if not body then return true end
    local cf=body.CFrame
    local u=body.Size.Z/465
    local right=cf.RightVector
    for i=1,math.floor(credit) do
        local side=if rng:NextInteger(1,2)==1 then -1 else 1
        local seam=rng:NextNumber()<.46
        local point=if seam then Vector3.new(side*5,9,rng:NextNumber(54,151))
            elseif side<0 then Vector3.new(-175,-13,134) else Vector3.new(151,-12,71)
        local drift=right*side*rng:NextNumber(4,15)+cf.UpVector*rng:NextNumber(1,11)
        local carry=cf.LookVector*math.clamp(root.AssemblyLinearVelocity:Dot(cf.LookVector)*.68,0,95)
        toss(cf:PointToWorldSpace(point*u),drift+carry,right,
             rng:NextNumber(.42,.79)*(1+.53*(1-ratio)),rng:NextNumber(.75,1.38))
    end
    return true
end

task.spawn(function()
    local ok,made=pcall(function()
        return game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri(asset.."tuft.mesh"))
    end)
    if ok and made then
        made.TextureID=asset.."Plush.png"
        made.Material=Enum.Material.Fabric
        made.Color=Color3.new(1,1,1)
        template=made
    else
        warn("Plush tuft fallback",made)
    end
end)
return Stuffing
