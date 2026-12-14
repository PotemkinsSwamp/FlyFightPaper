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
    local ratio=1024/((style.file=="Toybox" or style.file=="Paper") and 1254 or 1448)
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
