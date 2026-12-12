-- The paper plane always shows the current level. Color, wings, stars and
-- the inked number belong to Prestige. The same component fits the ID and board.
local root=game.ReplicatedStorage.FlyFightPaper.Shared
local A=require(root.UIAssets)
local Ranks=require(root.Ranks)
local ts=game:GetService("TweenService")
local function hex(c) return Color3.fromHex(c) end
local ink=hex("362335")
local cream=hex("FFF5CD")
local grades={
    {"B95C31","FFBE74","773823"},{"C76931","FFD48C","82331D"},
    {"8296AC","F3FBFF","405474"},{"637FA4","E6FCFF","364773"},
    {"EE9C0B","FFED74","873C17"},{"FFC31D","FFFB98","A94219"},
    {"6AA7BD","ECFFFF","305072"},{"65CCCC","FFFFFF","254269"},
    {"8566E3","8FFFE5","48256D"},{"F97FAE","FFE770","372262"},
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
local function disc(p,d,y,color,z)
    local obj=piece(p,"Frame","Cutout",.5,y,d,d,z)
    obj.BackgroundColor3=color
    obj.BackgroundTransparency=0
    Instance.new("UICorner",obj).CornerRadius=UDim.new(.5,0)
    return obj
end
local function cut(p,id,x,y,w,h,tint,angle,z)
    local obj=piece(p,"ImageLabel","Paper",x,y,w,h,z)
    obj.Image=id
    obj.ImageColor3=tint
    obj.Rotation=angle
    return obj
end
local F={}
function F.draw(parent,level,n,diameter,numbered)
    local p=piece(parent,"Frame","PrestigeFrame",.5,.5,diameter,diameter,4)
    if n==0 then
        cut(p,A.ranks[Ranks.of(level)],.5,.5,.98,.98,Color3.new(1,1,1),0,5)
        return p
    end
    local c=grades[n]
    local metal,shine,dark=hex(c[1]),hex(c[2]),hex(c[3])
    local wings=n<5 and 0 or n<7 and 2 or n<9 and 3 or 4
    for _,s in {-1,1} do
        for j=1,wings do
            local x=.5+s*(.44+(wings-j)*.032)
            local y=.52+(j-(wings+1)/2)*.118
            local angle=-s*(12+(wings-j)*7)
            local w=.32+.018*(wings-j)
            cut(p,A.mainmenu.cardWhite,x,y+.023,w+.022,.148,ink,angle,1)
            cut(p,A.mainmenu.cardWhite,x,y,w,.117,j%2==0 and metal or shine,angle,2)
            cut(p,A.mainmenu.cardWhite,x,y-.029,w*.83,.026,cream,angle,3)
        end
    end
    disc(p,1.02,.527,ink,4)
    disc(p,1.01,.5,cream,5)
    disc(p,.96,.5,dark,6)
    local foil=disc(p,.9,.5,metal,7)
    local gradient=Instance.new("UIGradient")
    foil.BackgroundColor3=Color3.new(1,1,1)
    gradient.Rotation=42
    gradient.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,metal),
        ColorSequenceKeypoint.new(.35,shine),ColorSequenceKeypoint.new(.55,metal),
        ColorSequenceKeypoint.new(.8,n>=9 and hex("79E6FF") or shine),
        ColorSequenceKeypoint.new(1,n>=9 and hex("CD8CFE") or metal)})
    gradient.Parent=foil
    if n==10 and not game:GetService("GuiService").ReducedMotionEnabled then
        local tw=ts:Create(gradient,TweenInfo.new(4,Enum.EasingStyle.Linear,Enum.EasingDirection.In,-1),{Rotation=402})
        tw:Play()
        p.Destroying:Once(function() tw:Cancel() end)
    end
    disc(p,.75,.5,ink,8)
    disc(p,.689,.5,n>=9 and hex("2B2354") or hex("213552"),9)
    cut(p,A.ranks[Ranks.of(level)],.5,.482,.626,.626,Color3.new(1,1,1),0,10)
    local count=n>=9 and n-6 or n%2==1 and 1 or 2
    for i=1,count do
        local x=.5+(i-(count+1)/2)*.19
        local y=.079+math.abs(x-.5)*.39
        cut(p,A.results.goldStar,x,y,.222,.222,Color3.new(1,1,1),0,11)
    end
    if numbered then
        cut(p,A.shop.itemSquare,.5,.966,.58,.342,ink,0,12)
        cut(p,A.shop.itemSquare,.5,.95,.528,.305,shine,0,13)
        local text=piece(p,"TextLabel","PrestigeNumber",.5,.944,.47,.39,14)
        text.Text=tostring(n)
        text.TextColor3=ink
        text.Font=Enum.Font.GothamBlack
        text.TextScaled=true
    end
    return p
end

function F.apply(badge,level,n)
    for _,item in badge:GetChildren() do
        if item.Name=="PrestigeStar" or item.Name=="PrestigeFrame" then item:Destroy() end
    end
    badge.ImageTransparency=n==0 and 0 or 1
    if n>0 then
        local framed=F.draw(badge,level,n,n<5 and .83 or .675,true)
        framed.Position=UDim2.fromScale(.5,.455)
    end
end
return F
