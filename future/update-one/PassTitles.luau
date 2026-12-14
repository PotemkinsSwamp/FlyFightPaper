-- Order matches the five rows of the editable title sheet.
local T={list=require(script.Parent.PassCatalogue).titles}
local byId,byStage,byName={},{},{}
for i,t in T.list do
    byId[t.id]=t
    byStage[t.stage]=t
    byName[t.name]=i
end
function T.at(stage) return byStage[stage] end
function T.get(id) return byId[id] end
function T.owns(p,id)
    local ext=p.extensions or {}
    local pass=ext.flightPass
    return (ext.collectibles and ext.collectibles[id]==true) or (pass and pass.items[id]==true) or false
end
function T.picture(parent,name,x,y,w,h)
    local i=byName[name]
    if not i then return end
    local pic=Instance.new("ImageLabel")
    pic.Name="MilestoneTitle"
    pic.Image="rbxasset://textures/firstfold_vault_paper/AlbumMilestones.png"
    pic.ImageRectOffset=Vector2.new(0,(i-1)*160)
    pic.ImageRectSize=Vector2.new(1024,160)
    pic.ScaleType=Enum.ScaleType.Fit
    pic.BackgroundTransparency=1
    pic.Size=UDim2.fromOffset(w,h)
    pic.Position=UDim2.fromOffset(x,y)
    pic.ZIndex=4
    pic:SetAttribute("Title",name)
    pic.Parent=parent
    return pic
end
return T
