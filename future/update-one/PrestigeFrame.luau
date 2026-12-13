-- Same paper cutouts as ShapeStudy. Each transparent sheet holds the ten
-- rank emblems in game order with a single Prestige surround.
local shared=game.ReplicatedStorage.FlyFightPaper.Shared
local A=require(shared.UIAssets)
local Ranks=require(shared.Ranks)
local sprite=require(shared.Parent.Trial.RankSheet)
local F={}
local colors={"Bronze","Silver","Gold","Rainbow"}
function F.label(n)
    local count=n==10 and 4 or (n-1)%3+1
    return colors[math.ceil(n/3)]..", "..count..(count==1 and " star" or " stars")
end

function F.paint(image,level,n)
    if n==0 then
        image.ImageRectOffset=Vector2.zero
        image.ImageRectSize=Vector2.zero
        image.Image=A.ranks[Ranks.of(level)]
        return
    end
    sprite(image,Ranks.of(level),n)
end

function F.draw(parent,level,n,diameter)
    local image=Instance.new("ImageLabel")
    image.Name="PrestigeFrame"
    image.AnchorPoint=Vector2.new(.5,.5)
    image.BackgroundTransparency=1
    image.Position=UDim2.fromScale(.5,.556)
    image.Size=UDim2.fromScale(diameter*1.34,diameter*1.34)
    image.ZIndex=4
    F.paint(image,level,n)
    image.Parent=parent
    return image
end

function F.apply(badge,level,n)
    for _,item in badge:GetChildren() do
        if item.Name=="PrestigeStar" or item.Name=="PrestigeFrame" then item:Destroy() end
    end
    badge.ImageTransparency=n==0 and 0 or 1
    if n>0 then
        local art=F.draw(badge,level,n,1.14)
        art.Position=UDim2.fromScale(.5,.5)
    else
        F.paint(badge,level,n)
    end
end
return F
