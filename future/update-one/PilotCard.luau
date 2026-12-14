-- One layered card used at all four sizes. Never render a player's raw asset ID.
local root=game.ReplicatedStorage.FlyFightPaper
local UI=require(script.Parent.PaperUI)
local Art=require(root.Shared.UIAssets)
local Medal=require(script.Parent.PrestigeFrame)
local Collection=require(root.Trial.PilotCollection)
local Awards=require(root.Trial.Achievements)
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
    local ratio=1024/(style.file=="Toybox" and 1254 or 1448)
    pic.ImageRectOffset=Vector2.new(style.x,style.y)*ratio
    pic.ImageRectSize=Vector2.new(style.w,style.h)*ratio
    return pic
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
    -- Guest pilots on the solo map use the same three starter designs.
    if not choice then
        local slot=1+((#tostring(id)+(string.byte(tostring(display),1) or 0))%3)
        choice=Collection.cards[slot].key..":"..Collection.stamps[slot].key
    end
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
    local long=length>12
    local sub=p.title or ""
    if compact and (long or UI.isPhone()) then sub="" end
    local left=if long then (compact and .18 or .245) else .309
    local diameter=h*.815
    local right=if stamp then math.min(.82,.966-diameter/w) else .94
    local tw,th=w*(right-left),h*(compact and .74 or .61)
    local tag=Card.image(f,"Paper",Art.shop.itemSquare,w*left,h*.48-th/2,tw,th)
    local has=sub~=""
    local lower=long and has
    local d=th*(lower and .34 or has and .5 or long and .57 or .7)
    local badge=Card.image(tag,"Badge","",tw*.045,(lower and .77 or has and .34 or .5)*th-d/2,d,d)
    badge.ScaleType=Enum.ScaleType.Fit
    Medal.paint(badge,p.level,p.prestige)
    local offset=tw*.055+(lower and 0 or d)
    local rowH=has and .57*th or .84*th
    local display=p.name
    if compact and length>16 then
        local split=utf8.offset(display,math.floor(length/2)+1)
        if split then display=display:sub(1,split-1).."\n"..display:sub(split) end
    end
    local label=Card.ink(tag,"Pilot",display,offset,th*.5-rowH/2-(has and th*.15 or 0),
        tw*.95-offset,rowH,rowH)
    label.TextTruncate=Enum.TextTruncate.None
    if has then
        local l=tw*.05+(lower and d or 0)
        Card.ink(tag,"Title",sub,l,th*.59,tw*.95-l,th*.35,th*.35,Color3.fromRGB(19,44,88))
    end
    if stamp then
        shadow(f,"Stamp",stamp,w*.974-diameter,(h-diameter)*.48,diameter,diameter,5)
    end
    return f
end
function Card.plate(parent,p,position,points,asset,w)
    local tag=Card.image(parent,"Place",asset,w*.24,0,w*.52,46)
    Card.ink(tag,"Score",position.."   /   "..math.floor(points or 0).." pts",18,2,w*.52-36,42,38)
    Card.draw(parent,p,0,46,w,99,true)
end
return Card
