-- One layered card used at all four sizes. Never render a player's raw asset ID.
local root=game.ReplicatedStorage.FlyFightPaper
local UI=require(script.Parent.PaperUI)
local Medal=require(script.Parent.PrestigeFrame)
local Collection=require(root.Trial.PilotCollection)
local Awards=require(root.Trial.Achievements)
local Titles=require(root.Trial.PassTitles)
local Card={}
Card.path="rbxasset://textures/firstfold_vault_paper/Album"
function Card.frame(parent,id,x,y,w,h)
    local f=Instance.new("Frame")
    f.Name=id
    f.BackgroundTransparency=1
    f.Position=UDim2.fromOffset(x,y)
    f.Size=UDim2.fromOffset(w,h)
    f.Parent=parent
    return f
end
function Card.image(parent,id,asset,x,y,w,h,angle)
    local pic=UI.image(parent,id,asset,x,y,w,h,angle)
    pic.ScaleType=Enum.ScaleType.Stretch
    return pic
end
function Card.sprite(parent,id,style,x,y,w,h,angle)
    local pic=Card.image(parent,id,Card.path..style.file..".png",x,y,w,h,angle)
    -- Local Studio content is scaled to a 1024-pixel long edge.
    local ratio=if style.file=="Weather" or style.file:sub(1,6)=="Banner" then 1
        else 1024/((style.file=="Toybox" or style.file=="Paper") and 1254 or 1448)
    pic.ImageRectOffset=Vector2.new(style.x,style.y)*ratio
    pic.ImageRectSize=Vector2.new(style.w,style.h)*ratio
    return pic
end
local sheets={
    ticket={file="Paper",x=13,y=401,w=1230,h=347},
    strip={file="Paper",x=22,y=792,w=1206,h=126},
    label={file="Paper",x=13,y=969,w=609,h=251},
    mount={file="Paper",x=636,y=976,w=598,h=238}
}
function Card.paper(p,id,kind,x,y,w,h)
    local mask=sheets[kind]
    local shadow=Card.sprite(p,id.."Shadow",mask,x+1,y+math.clamp(h*.035,1,4),w,h)
    shadow.ImageColor3=Color3.fromRGB(59,36,22)
    shadow.ImageTransparency=.67
    return Card.sprite(p,id,mask,x,y,w,h)
end
function Card.ink(parent,id,value,x,y,w,h,size,color)
    local label=UI.ink(parent,id,value,x,y,w,h,size,Enum.TextXAlignment.Center)
    label.TextColor3=color or UI.INK
    label.UIStroke.Color=label.TextColor3
    -- Setting TextWrapped false afterwards also turns scaling off in Studio.
    label.TextScaled=true
    label.UIStroke.Thickness=math.max(.45,math.min(size,h)*.022)
    local limit=Instance.new("UITextSizeConstraint")
    limit.MaxTextSize=math.max(1,math.floor(size))
    limit.MinTextSize=1
    limit.Parent=label
    return label
end
function Card.pilot(id,display,level,prestige)
    local uid=tonumber(id)
    local player=uid and game.Players:GetPlayerByUserId(uid)
    local choice=player and player:GetAttribute("PilotAlbum")
    if not choice then choice="graph:plane" end
    return {name=display or (player and player.DisplayName) or "Pilot",choice=choice,
        level=level or (player and player:GetAttribute("Level")) or 1,
        prestige=prestige or (player and player:GetAttribute("Prestige")) or 0,
        title=player and Awards.title(player:GetAttribute("FlightTitle")) or ""}
end
-- The tall stock and the public banner are distinct exports of the same design.
function Card.header(parent,choice,title,cutout)
    local a,b=Collection.indices(choice)
    local theme=Collection.cards[a or 1]
    local stamp=Collection.stamps[b]
    local band=Card.frame(parent,"CardScene",0,0,380,509)
    Card.image(band,"Scenery",Card.path.."Profile_"..theme.key..".png",0,0,380,509)
    local x=theme.titleInset+6
    local right=stamp and 295 or 366
    local space=right-x
    if title~="" then
        if not Titles.picture(band,title,x,153,space,48) then
            local tag=cutout(band,"Title",39,.28,.14,0)
            tag.holder.Position=UDim2.fromOffset(x+space/2,177)
            tag.set(title,space-4)
        end
    end
    if stamp then
        local shade=Card.sprite(band,"StampShadow",stamp,298,139,74,74,5)
        shade.ImageColor3=Color3.fromRGB(48,29,13)
        shade.ImageTransparency=.58
        Card.sprite(band,"Stamp",stamp,297,136,74,74,5)
    end
    return band,theme
end

-- Preserve the physical edges and grain. Color only the neutral stock,
-- never the portrait, the badge, stat icons, title art or stamp.
local papers={levelPanel={0,0},stat1={0,389},stat2={382,389},stat3={0,225},stat4={382,225}}
local function paintID(card,theme,letters)
    local function paper(pic,x,y,color)
        pic.Image=Card.path.."Crayons.png"
        pic.ImageRectOffset=Vector2.new(x,y)
        pic.ImageColor3=color
    end
    local function ink(label)
        label.TextColor3=theme.ink
        local stroke=label:FindFirstChildOfClass("UIStroke")
        if stroke then stroke.Color=theme.ink end
    end
    for _,v in card:GetChildren() do
        local rect=papers[v.Name]
        if rect then
            local stock=if v.Name=="levelPanel" then theme.paper:Lerp(theme.accent,.10)
                else theme.paper:Lerp(Color3.new(1,1,1),.20)
            paper(v,rect[1],rect[2],stock)
        elseif v:IsA("TextLabel") then
            ink(v)
        end
    end
    paper(card.XPFill.barFill,0,552,theme.accent)
    for _,letter in letters do ink(letter) end
end

function Card.attachID(card,player,cutout)
    -- The upper 216 units belong to the scene. Keep the original portrait,
    -- name and rank at full size. Move the level and four score slips together.
    card.Size+=UDim2.fromOffset(0,62)
    card.UIScale.Scale=1.02
    card.card:Destroy()
    local letters={}
    for _,cut in {card:FindFirstChild("Name"),card.Rank.RankName} do
        for _,letter in cut:GetChildren() do
            if letter:IsA("TextLabel") and letter.TextColor3==UI.INK then table.insert(letters,letter) end
        end
    end
    for _,v in card:GetChildren() do
        if not v:IsA("GuiObject") then continue end
        if v.Position.Y.Offset>=163 and v.Name~="Rank" then
            v.Position+=UDim2.fromOffset(0,62)
        end
        local front=v.Name=="Number" or v.Name=="Label" or v.Name=="iconFlag"
            or v.Name=="Icon" or v.Name=="iconDowned" or v.Name=="PinTop"
        v.ZIndex=math.max(v.ZIndex,front and 3 or 2)
    end
    local portrait=Card.frame(card,"Portrait",6,0,175,165)
    portrait.ZIndex=2
    Instance.new("UIScale",portrait).Scale=.93
    for _,key in {"clipBack","sky","Face","photoFrame","clipFront"} do
        card[key].Parent=portrait
    end
    local shown,header,theme
    local function refresh()
        local choice=player:GetAttribute("PilotAlbum") or "graph:plane"
        local title=Awards.title(player:GetAttribute("FlightTitle"))
        local key=choice.."/"..title
        if key==shown then return end
        if header then header:Destroy() end
        header,theme=Card.header(card,choice,title,cutout)
        paintID(card,theme,letters)
        shown=key
    end
    local connections={}
    for _,name in {"PilotAlbum","FlightTitle"} do
        table.insert(connections,player:GetAttributeChangedSignal(name):Connect(refresh))
    end
    card.Destroying:Once(function()
        for _,c in connections do c:Disconnect() end
    end)
    refresh()
end
function Card.draw(parent,p,x,y,w,h,compact)
    local ca,st=Collection.indices(p.choice)
    local f=Card.frame(parent,"PilotCard",x,y,w,h)
    local function shadow(layer,key,style,dx,dy,width,height,angle)
        local shade=Card.sprite(layer,key.."Shadow",style,dx+1,dy+h*.022,width,height,angle)
        shade.ImageColor3=Color3.fromRGB(36,18,8)
        shade.ImageTransparency=.59
        return Card.sprite(layer,key,style,dx,dy,width,height,angle)
    end
    shadow(f,"Background",Collection.cards[ca or 1],0,0,w,h)
    local stamp=Collection.stamps[st]
    local length=utf8.len(p.name) or #p.name
    local sub=p.title or ""
    if sub=="" and not compact then sub=require(root.Shared.Ranks).name(p.level) end
    -- The rank shares the name's baseline at every width. Let the writing
    -- paper grow into the illustration before reducing the lettering.
    local extra=math.clamp((length-9)/11,0,1)
    local left=.304-extra*.034
    local theme=Collection.cards[ca or 1]
    if theme and theme.discovery then
        left=if theme.key=="snack" then .35 elseif theme.key=="cold" then .36 else .411
    end
    local diameter=h*(.815-.10*extra)
    local right=stamp and (.967-diameter/w) or .95
    local tw,th=w*(right-left),h*(compact and .79 or .738)
    local tag=Card.paper(f,"Paper","label",w*left,h*.485-th/2,tw,th)
    local has=sub~=""
    local mid=has and .343 or .5
    local d=th*(has and (.465-extra*.033) or .65)
    local pad=tw*.074
    local gap=th*.084
    local badge=Card.image(tag,"Badge","",pad,mid*th-d/2,d,d)
    badge.ScaleType=Enum.ScaleType.Fit
    Medal.paint(badge,p.level,p.prestige)
    local offset=pad+d+gap
    local width=tw-offset-pad
    local rowH=th*(has and .55 or .79)
    local label=Card.ink(tag,"Pilot",p.name,offset,mid*th-rowH/2,width,rowH,rowH)
    label.UIStroke.Thickness=math.max(.35,math.min(rowH,width/(length*.62))*.018)
    label.TextTruncate=Enum.TextTruncate.None
    local function position()
        if label.AbsoluteSize.X<1 then return end
        local spare=math.max(0,1-label.TextBounds.X/label.AbsoluteSize.X)*width
        badge.Position=UDim2.fromOffset(pad+spare*.5+d/2,mid*th)
    end
    label:GetPropertyChangedSignal("TextBounds"):Connect(position)
    label:GetPropertyChangedSignal("AbsoluteSize"):Connect(position)
    position()
    if has then
        local band=th*.342
        local widthLimit=(w*(.967-.815*h/w-.304))*.88
        local widthArt=math.min(widthLimit,band*6.4)
        if not Titles.picture(tag,sub,(tw-widthArt)*.5,th*.718-band*.5,widthArt,band) then
            Card.ink(tag,"Title",sub,pad,th*.574,tw-pad*2,th*.342,th*.342,Color3.fromRGB(19,44,88))
        end
    end
    if stamp then
        shadow(f,"Stamp",stamp,w*.974-diameter,(h-diameter)*.48,diameter,diameter,5)
    end
    return f
end
function Card.plate(parent,p,position,points,asset,w)
    local tag=Card.image(parent,"Place",asset,w*.24,0,w*.52,46)
    Card.ink(tag,"Score",points==nil and position or position.."   /   "..math.floor(points).." pts",18,2,w*.52-36,42,38)
    Card.draw(parent,p,0,46,w,99,true)
end
return Card
