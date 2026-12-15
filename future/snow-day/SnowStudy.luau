-- Client-only stand-alone preview. Geometry comes from the offline asset.
local Run = game:GetService("RunService")
if not Run:IsStudio() or game.PlaceId~=0 then return end
local rotating=game.ReplicatedStorage:FindFirstChild("MapShelf")~=nil
local function active()
    return not rotating or workspace:GetAttribute("ActiveRoom")=="Snow"
end
if not rotating then workspace:WaitForChild("Arena"):WaitForChild("CityToys") end
local assets = game:GetService("AssetService")
local encoding = game:GetService("EncodingService")
local folder = Instance.new("Folder")
folder.Name = "SnowDay"
folder.Parent = if active() then workspace else script
local built, meshes = {}, {}
local movers={}
local railLinks={}
local tint=Instance.new("ColorCorrectionEffect")
tint.Name="SnowDayLight"
tint.TintColor=Color3.fromRGB(190,218,255)
tint.Brightness=.047
tint.Saturation=-.10
tint.Enabled=false
local motion
local trial=game.ReplicatedStorage.FlyFightPaper:WaitForChild("Trial")
local Powder=require(trial:WaitForChild("Powder"))
local surfaces=Powder.new(folder)

local function decode(source)
    local parts = {}
    for i=1,#source:GetChildren() do
        parts[i]=source:WaitForChild(source.Name..i).Value
    end
    local b=encoding:Base64Decode(buffer.fromstring(table.concat(parts)))
    local function vec(i)
        return Vector3.new(buffer.readf32(b,i),buffer.readf32(b,i+4),buffer.readf32(b,i+8))
    end
    local nv,nf=buffer.readu16(b,12),buffer.readu16(b,14)
    local start=16+18*nv+6*nf
    assert(buffer.len(b)>=start and (buffer.len(b)-start)%52==0,"Invalid winter surface")
    local v,n,c,palette={},{},{},{}
    local mesh=assert(assets:CreateEditableMesh(),"No editable space for "..source.Name)
    local ok,result=pcall(function()
        local at=16
        for j=0,nv-1 do
            v[j]=mesh:AddVertex(vec(at))
            n[j]=mesh:AddNormal(Vector3.new(buffer.readi8(b,at+12),buffer.readi8(b,at+13),buffer.readi8(b,at+14)).Unit)
            local r,g,blue=buffer.readu8(b,at+15),buffer.readu8(b,at+16),buffer.readu8(b,at+17)
            local key=r*65536+g*256+blue
            if not palette[key] then palette[key]=mesh:AddColor(Color3.fromRGB(r,g,blue),1) end
            c[j]=palette[key]
            at+=18
        end
        for j=1,nf do
            local a,d,e=buffer.readu16(b,at),buffer.readu16(b,at+2),buffer.readu16(b,at+4)
            local face=mesh:AddTriangle(v[a],v[d],v[e])
            mesh:SetFaceNormals(face,{n[a],n[d],n[e]})
            mesh:SetFaceColors(face,{c[a],c[d],c[e]})
            at+=6
        end
        return assert(assets:CreateEditableMeshAsync(Content.fromObject(mesh),{FixedSize=true}),"Fixed copy failed for "..source.Name)
    end)
    mesh:Destroy()
    if not ok then error(result) end
    table.insert(meshes,result)
    local part=assets:CreateMeshPartAsync(Content.fromObject(result),{CollisionFidelity=Enum.CollisionFidelity.Box})
    local ice=source.Name:match("^Ice") or source.Name:match("^Eave") or source.Name=="Basin" or source.Name=="Glaze"
    part.Name=source.Name
    part.Color=Color3.new(1,1,1)
    part.Material=if ice then Enum.Material.Ice else Enum.Material.Snow
    part.Reflectance=if ice then .025 else 0
    part.Anchored=true
    part.CanCollide=false
    part.CanTouch=false
    part.CanQuery=false
    part.CastShadow=false
    part.CFrame=CFrame.new(vec(0))
    if source.Name:match("^Veil") then
        part.Material=Enum.Material.SmoothPlastic
        part.Transparency=.35
        part.DoubleSided=true
    end
    if source.Name:match("^Frost") or source.Name:match("^Rime") then
        part.Material=Enum.Material.Neon
        part.Transparency=if source.Name:match("^Rime") then .49 else .30
        part.DoubleSided=true
    end
    if source.Name=="IceCluster" then
        part.Transparency=1
    end
    local index=source.Name:match("^Train(%d)_")
    local layer=source.Name:match("^Flakes(%d)_")
    if start<buffer.len(b) then
        local original=part.Size
        for i=start,buffer.len(b)-1,52 do
            local instance=if i==start then part else part:Clone()
            local scale=buffer.readf32(b,i+48)
            local cf=table.create(12)
            for j=1,12 do cf[j]=buffer.readf32(b,i+(j-1)*4) end
            instance.Size=original*scale
            instance.CFrame=CFrame.new(table.unpack(cf))*CFrame.new(vec(0)*scale)
            surfaces.add(instance,result,scale)
            if instance~=part then table.insert(built,instance) end
        end
    elseif index then
        local offset=part.CFrame
        local car
        -- TrainMotion can run later in the same frame. Follow its actual
        -- write and reconnect if streaming replaces a car.
        part.LocalTransparencyModifier=1
        local function position()
            if car then part.CFrame=car.CFrame*offset end
        end
        table.insert(movers,function()
            if car and car:IsDescendantOf(workspace) and railLinks[index] then return end
            if railLinks[index] then
                railLinks[index]:Disconnect()
                railLinks[index]=nil
            end
            local arena=workspace:FindFirstChild("Arena")
            local toys=arena and arena:FindFirstChild("CityToys")
            local train=toys and toys:FindFirstChild("MonorailTrain")
            car=train and train:FindFirstChild("car-"..index)
            part.LocalTransparencyModifier=if car then 0 else 1
            if car then
                position()
                railLinks[index]=car:GetPropertyChangedSignal("CFrame"):Connect(position)
            end
        end)
    elseif layer then
        local offset=part.CFrame
        local slow=layer=="0"
        part.Material=Enum.Material.Neon
        part.Transparency=if slow then .34 else .14
        for j=0,7 do
            local flurry=if j==0 then part else part:Clone()
            if j>0 then
                flurry.Name=source.Name.."Next"
                table.insert(built,flurry)
            end
            local drift=Vector3.new(if j%2==0 then -687 else 687,0,if j%4<2 then -540 else 540)
            local seed=(j%4)*127 + (j//4)*612
            table.insert(movers,function(t)
                local phase=t*(if slow then 12 else 20)
                local drop=(phase+seed)%1224
                flurry.CFrame=offset+drift+Vector3.new(12*math.sin(phase*.017),922-drop,9*math.cos(phase*.021))
            end)
        end
    end
    if start==buffer.len(b) and not layer then surfaces.add(part,result,1) end
    part:SetAttribute("Triangles",nf)
    return part
end

local function show()
    local focus=script:GetAttribute("Only")
    tint.Enabled=not focus and active()
    folder.Parent=if active() then workspace else script
    for _,part in built do
        part.Parent=if not focus or focus==part.Name then folder else nil
    end
end

local function clear()
    if motion then motion:Disconnect() end
    for _,link in railLinks do link:Disconnect() end
    tint:Destroy()
    for _,part in built do part:Destroy() end
    for _,mesh in meshes do mesh:Destroy() end
    table.clear(built)
    table.clear(meshes)
    folder:Destroy()
end

local ok,err=pcall(function()
    for _,source in script:GetChildren() do
        if source==folder then continue end
        local success,piece=pcall(decode,source)
        if not success then error(source.Name..": "..tostring(piece)) end
        table.insert(built,piece)
        Run.Heartbeat:Wait()
    end
end)
if not ok then
    clear()
    error(err)
end
tint.Parent=game:GetService("Lighting")
motion=Run.RenderStepped:Connect(function()
    if not active() then return end
    local t=workspace:GetServerTimeNow()
    for _,move in movers do move(t) end
end)
script.Destroying:Connect(clear)
script:GetAttributeChangedSignal("Only"):Connect(show)
if rotating then
    workspace:GetAttributeChangedSignal("ActiveRoom"):Connect(function()
        show()
        if not active() then
            for i,l in railLinks do l:Disconnect() railLinks[i]=nil end
            for _,v in folder:GetDescendants() do if v:IsA("ParticleEmitter") then v:Clear() end end
        end
    end)
end
show()
Powder.start(surfaces,folder)
require(trial.IceDisplay)(folder:WaitForChild("IceCluster"),folder)
require(trial.BlowingSnow)(folder)
task.spawn(function()
    if rotating then
        while not active() do workspace:GetAttributeChangedSignal("ActiveRoom"):Wait() end
    end
    require(trial.GiantMotion)()
end)
task.spawn(require(trial.Blizzard).notice)
folder:SetAttribute("Ready",true)
