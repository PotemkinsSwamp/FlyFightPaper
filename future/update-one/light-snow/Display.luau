-- The extra meshes are loaded only by a Snow Day client on Low graphics.
-- The server never reads or collides with these copies.
local root=trial.Parent
local layout=game.HttpService:JSONDecode([==[SNOW_ASSETS]==])
local winter={assets={},cells={},nextCheck=0}
local visuals=Instance.new("Folder")
visuals.Name="Snow scenery"
visuals.Parent=folder
function winter.low()
    return active() and root:GetAttribute("Quality")=="Low" and not root:GetAttribute("RoomTrip")
end
local function fetch(key,data)
    local part=game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri("rbxassetid://"..data.id),
        {CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Precise})
    part.Name=key
    part.Anchored=true
    part.CanQuery,part.CanTouch,part.CanCollide,part.CastShadow=false,false,false,false
    part.Color=Color3.new(1,1,1)
    part.Material=Enum.Material.SmoothPlastic
    part.CFrame=CFrame.new(table.unpack(data.at))
    game:GetService("ContentProvider"):PreloadAsync({part})
    return part
end
local function loadCopies()
    local pending={}
    for key in layout do table.insert(pending,key) end
    for _=1,3 do
        task.spawn(function()
            while #pending>0 and folder.Parent do
                local key=table.remove(pending)
                local ok,part=pcall(fetch,key,layout[key])
                if ok then
                    if not folder.Parent then part:Destroy();return end
                    winter.assets[key]=part
                else
                    warn("Keeping original winter detail for "..key)
                end
            end
        end)
    end
end
local function setCell(cell,away)
    if cell.away==away then return end
    if away then
        local mesh=winter.assets[cell.name]
        if not mesh or #cell.originals~=layout[cell.name].count then return end
        mesh.Material=Enum.Material.Snow
        mesh.Parent=visuals
    end
    -- Keep the source CFrames and powder contact grid intact. WeatherTrip owns
    -- LocalTransparencyModifier for the melt and always gets the originals.
    for _,part in cell.originals do part.Transparency=if away then 1 else 0 end
    if not away then winter.assets[cell.name].Parent=nil end
    cell.away=away
end
local function snowCells()
    for i=1,6 do winter.cells[i]={name="Powder"..i,originals={},away=false} end
    for _,part in built do
        local name=part.Name
        if not (name:match("^Powder_tree") or name:match("^Powder_car") or name=="Powder_bus") then continue end
        local pos=part.Position
        local index=(if pos.X< -325 then 1 elseif pos.X>325 then 3 else 2)+(if pos.Z<0 then 0 else 3)
        local cell=winter.cells[index]
        cell.lo=if cell.lo then cell.lo:Min(pos) else pos
        cell.hi=if cell.hi then cell.hi:Max(pos) else pos
        table.insert(cell.originals,part)
    end
end
local function refreshSnow(force)
    if not winter.cells[1] then return end
    local cam=workspace.CurrentCamera
    local low=winter.low() and cam~=nil
    if low and not winter.started then winter.started=true;loadCopies() end
    if not force and os.clock()<winter.nextCheck then return end
    winter.nextCheck=os.clock()+.14
    for _,cell in winter.cells do
        local away=false
        if low and cell.lo then
            local p=cam.CFrame.Position
            away=(p-p:Max(cell.lo):Min(cell.hi)).Magnitude>(if cell.away then 225 else 285)
        end
        setCell(cell,away)
    end
end
local function flakes(original,key)
    local proxy
    local cheap=false
    local function restore()
        if not cheap then return end
        original.CFrame=proxy.CFrame
        original.Transparency=proxy.Transparency
        proxy.Parent=nil
        cheap=false
    end
    table.insert(winter.restore,restore)
    return function(cf)
        local src=winter.assets[key]
        if src and winter.low() then
            if not cheap then
                proxy=proxy or src:Clone()
                proxy.Material,proxy.Transparency=original.Material,original.Transparency
                original.Transparency=1
                proxy.Parent=visuals
                cheap=true
            end
            proxy.CFrame=cf
        else
            restore()
            original.CFrame=cf
        end
    end
end
winter.restore={}
local function resetSnow()
    if not winter.low() then
        for _,reset in winter.restore do reset() end
    end
    refreshSnow(true)
end
