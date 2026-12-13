-- The paper ring and stars identify Prestige. The original badge identifies level.
local shared=game.ReplicatedStorage.FlyFightPaper.Shared
local A=require(shared.UIAssets)
local Ranks=require(shared.Ranks)
local base="rbxasset://textures/firstfold_vault_paper/"
-- Sprite, crop, ring diameter and fallback paper color for an uncached Studio.
local bronze={"materials",20,13,460,332,316,"E88B56"}
local silver={"cool",32,80,728,728,676,"CED5E6"}
local gold={"materials",530,13,460,332,316,"FFC330"}
local platinum={"cool",844,80,900,728,676,"2DD8F8"}
local rainbow={"materials",1033,12,460,332,316,"F786AF"}
local tiers={
    {bronze,1},{bronze,2},{silver,1},{silver,2},
    {gold,1},{gold,2},{gold,3},{platinum,3},{platinum,4},{rainbow,4},
}
-- Star centers, widths and tilt in the ring's coordinate space.
local rows={
    {{.5,.997,.347,0}},
    {{.351,.982,.312,-7},{.649,.982,.312,7}},
    {{.236,.914,.248,-16},{.764,.914,.248,16},{.5,1,.333,0}},
    {{.14,.853,.234,-19},{.86,.853,.234,19},{.356,.994,.306,-6},{.644,.994,.306,6}},
}
local function piece(parent,kind,name,x,y,w,h,z)
    local obj=Instance.new(kind)
    obj.Name=name
    obj.AnchorPoint=Vector2.new(.5,.5)
    obj.Position=UDim2.fromScale(x,y)
    obj.Size=UDim2.fromScale(w,h)
    obj.BorderSizePixel=0
    obj.ZIndex=z
    obj.BackgroundTransparency=1
    obj.Parent=parent
    return obj
end
local F={}
function F.draw(parent,level,n,diameter)
    local p=piece(parent,"Frame","PrestigeFrame",.5,.5,diameter,diameter,4)
    local art=piece(p,"ImageLabel","LevelArt",.5,.5,n==0 and 1 or .84,n==0 and 1 or .84,6)
    art.Image=A.ranks[Ranks.of(level)]
    if n==0 then return p end
    local sheet,count=table.unpack(tiers[n])
    local name,x,y,w,h,d,color=table.unpack(sheet)
    local paper=piece(p,"Frame","Paper",.5,.5,.95,.95,4)
    paper.BackgroundColor3=Color3.fromHex(color)
    paper.BackgroundTransparency=0
    Instance.new("UICorner",paper).CornerRadius=UDim.new(.5,0)
    -- Relative crops survive Studio scaling a large texture to a smaller resolution.
    local sw,sh=1536,1024
    if name=="cool" then sw,sh=1774,887 end
    local crop=piece(p,"Frame","Cut",.5,.5,w/d,h/d,5)
    crop.ClipsDescendants=true
    local ring=piece(crop,"ImageLabel","ConstructionPaper",(sw/2-x)/w,(sh/2-y)/h,sw/w,sh/h,5)
    ring.Image=base..name..".png"
    local stars={}
    for i,star in rows[count] do
        local sx,sy,size,tilt=table.unpack(star)
        local edge=piece(p,"ImageLabel","CutEdge"..i,sx,sy+.006,size*1.29,size*1.21,7)
        edge.Image=A.shop.sparkle
        edge.Rotation=tilt
        local backing=piece(p,"ImageLabel","Ink"..i,sx,sy+.006,size*1.16,size*1.09,8)
        backing.Image=A.results.goldStar
        backing.ImageColor3=Color3.fromHex("301F32")
        backing.Rotation=tilt
        local item=piece(p,"ImageLabel","Star"..i,sx,sy,size,size*142/152,8+i)
        item.Image=A.results.goldStar
        item.Rotation=tilt
        stars[i]={edge,backing,item}
    end
    -- At phone and feed sizes, textured gold loses its points against the cork.
    -- Spread the stars and use the game's flat yellow cutout over a dark silhouette.
    local last
    local function fitStars()
        local small=p.AbsoluteSize.X<65
        if last==small then return end
        last=small
        for i,parts in stars do
            local edge,backing,item=table.unpack(parts)
            local x,y,size=table.unpack(rows[count][i])
            if small then
                x=.5+(x-.5)*1.21
                y+=.025
                size*=1.06
            end
            edge.Visible=not small
            item.Image=small and A.shop.sparkle or A.results.goldStar
            item.Position=UDim2.fromScale(x,y)
            item.Size=UDim2.fromScale(size,size*142/152)
            backing.Position=UDim2.fromScale(x,y+.006)
            local width=size*(small and 1.31 or 1.16)
            backing.Size=UDim2.fromScale(width,width*.94)
        end
    end
    p:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitStars)
    fitStars()
    return p
end

function F.apply(badge,level,n)
    for _,item in badge:GetChildren() do
        if item.Name=="PrestigeStar" or item.Name=="PrestigeFrame" then item:Destroy() end
    end
    badge.ImageTransparency=n==0 and 0 or 1
    if n>0 then
        -- Expand out around the unchanged level icon. Reserve room below for stars.
        local framed=F.draw(badge,level,n,1/.84)
        framed.Position=UDim2.fromScale(.5,.425)
    end
end
return F
