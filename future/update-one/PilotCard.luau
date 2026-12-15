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
-- The ID keeps its existing cutout lettering, headshot, pin and badge.
-- Crop inside each banner's outer border. Leave its illustrated left end
-- and the baseline (rails, waves, road, etc.) intact at their own aspect.
-- Insets are relative to the original catalogue sprite.
local scenes={
    graph={50,24,490,238,"B5E6FF",18}, ruled={38,20,519,248,"ACFBD3",70},
    train={57,47,1115,222,"1AC8FF",111}, blocks={57,47,1115,214,"40D3FF",106},
    plush={55,40,1116,214,"BD8DE7",110},
    dino={35,31,636,131,"FFD63C",124},rocket={36,32,633,121,"2847B0",117},
    duck={34,31,638,121,"27C2FF",113},race={33,30,638,119,"585466",137},
    boat={35,28,636,118,"17D2D2",116},planet={31,26,640,123,"772ACB",121},
    bee={34,30,640,113,"FFCA49",106},bloom={32,25,640,117,"75D9FF",118},
    ufo={36,25,634,110,"33477D",116},lava={35,24,637,116,"5D4565",113},
    arcade={28,24,647,112,"338EFF",109},plane={32,25,638,110,"FF996D",107},
}
function Card.header(parent,choice,title,cutout)
    local a,b=Collection.indices(choice)
    local theme=Collection.cards[a or 1]
    local stamp=Collection.stamps[b]
    local crop=scenes[theme.key]
    local band=Card.frame(parent,"CardScene",0,0,380,216)
    -- Crop the natural top of the neutral paper. Tinting the blue ID
    -- itself makes warm scenes like Dino Dash turn olive.
    local sky=Card.image(band,"Sky",Card.path.."tab-cream.png",-1,0,382,216)
    sky.ImageRectSize=Vector2.new(1024,579)
    sky.ImageColor3=Color3.fromHex(crop[5])
    local picture={file=theme.file,x=theme.x+crop[1],y=theme.y+crop[2],w=crop[3],h=crop[4]}
    local h=370*picture.h/picture.w
    local scene=Card.sprite(band,"Scenery",picture,5,216-h,370,h)
    local fade=Instance.new("UIGradient")
    fade.Rotation=90
    fade.Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(a and a>2 and .16 or .69,0),
        NumberSequenceKeypoint.new(1,0)})
    fade.Parent=scene
    local x=crop[6]+6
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
    return band
end
function Card.attachID(card,player,cutout)
    -- The upper 216 units belong to the scene. Keep the original portrait,
    -- name and rank at full size. Move the level and four score slips together.
    card.Size+=UDim2.fromOffset(0,62)
    card.UIScale.Scale=1.02
    for _,v in card:GetChildren() do
        if not v:IsA("GuiObject") or v.Name=="card" then continue end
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
    local shown,header
    local function refresh()
        local choice=player:GetAttribute("PilotAlbum") or "graph:plane"
        local title=Awards.title(player:GetAttribute("FlightTitle"))
        local key=choice.."/"..title
        if key==shown then return end
        if header then header:Destroy() end
        header=Card.header(card,choice,title,cutout)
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
