-- Trial only. Existing services retain references to arrays such as fans,
-- paper targets and control zones. Keep those references alive on every swap.
local root=script.Parent.Parent
local live=require(root.Generated.Gameplay)
local lab=require(root.Trial.LabSettings)
local town=require(root.Trial.TownSettings)
local Maps={}
local function sync(dest,src)
    for key in dest do
        if src[key]==nil then dest[key]=nil end
    end
    for key,value in src do
        if type(value)=="table" then
            if type(dest[key])~="table" then dest[key]={} end
            sync(dest[key],value)
        else
            dest[key]=value
        end
    end
end
function Maps.apply(name)
    assert(name=="Lab" or name=="Town")
    local source=if name=="Town" then town else lab
    sync(live.world,source.world)
    sync(live.rounds.control_zones,source.rounds.control_zones)
    sync(live.rounds.vote_rings,source.rounds.vote_rings)
end
function Maps.client(callback)
    local function refresh()
        Maps.apply(workspace:GetAttribute("ActiveMap") or "Lab")
        if callback then callback() end
    end
    workspace:GetAttributeChangedSignal("ActiveMap"):Connect(refresh)
    refresh()
end
return Maps
