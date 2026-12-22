-- Shared catalogue for the local trial. Keep art references independent of page order.
local Collection={cards={},stamps={}}
local function add(list,key,name,file,x,y,w,h)
    local item={key=key,name=name,file=file,x=x,y=y,w=w,h=h}
    table.insert(list,item)
end
local C,T=Collection.cards,Collection.stamps
-- One row per card. Follow album/CARD-CHECKLIST.md before adding a row.
-- Illustration inset in ID units, then the ink, paper and crayon palette.
local function card(key,name,titleInset,ink,paper,accent)
    add(C,key,name,"Banner_"..key,0,0,760,190)
    local theme=C[#C]
    theme.titleInset=titleInset
    theme.ink=Color3.fromHex(ink)
    theme.paper=Color3.fromHex(paper)
    theme.accent=Color3.fromHex(accent)
end
card("graph","Blue Grid",18,"18365A","E9F4FF","3285DD")
card("ruled","Mint Lines",70,"103E3C","D7F7E9","20AB92")
card("train","All Aboard",111,"193753","FFEDCC","E7542E")
card("blocks","Block Town",106,"123C43","E8F6CD","2084DA")
card("plush","Cursed Plush",110,"3B1746","F6DFFF","EC549D")
card("dino","Dino Dash",124,"183B2B","FFF1BC","3DA24F")
card("rocket","Blast Off",117,"1F2454","E2EAFF","F35136")
card("duck","Splash Zone",113,"0A3C62","DCF6FF","FFB72C")
card("race","Last Lap",137,"302536","FFF0DB","EC3834")
card("boat","High Seas",116,"12374A","E0F8EE","0EB6BB")
card("planet","Stargazer",121,"341449","EEDBFF","9A54D5")
card("bee","Honeycomb",106,"512C18","FFEAB6","FF9416")
card("bloom","Spring Sky",118,"502439","FFE8F1","E65A8B")
card("ufo","Area 51",116,"122E51","D6F7F0","1DBA84")
card("lava","Lava Flow",113,"502020","FFE2C6","F35F25")
card("arcade","High Score",109,"152B5A","DAF1FF","E73267")
card("plane","First Flight",107,"52243B","FFE9D1","EA4D70")
card("snack","Snack Time",142,"133C40","FFF0C4","F6AE19")
card("cold","Cold Blooded",146,"122958","DBF3FF","28CFEF")
card("storm","Fire & Ice",148,"302057","FFF0D7","FD6029")
add(T,"brick","Building Brick","Toybox",59,933,325,321)
add(T,"claw","Golden Claw","Toybox",460,931,332,323)
add(T,"bear","Teddy Bear","Toybox",857,933,332,321)
local stamps={{18,365},{370,716},{721,1073}}
for i,pair in {
    {"dino","Tiny Rex"},{"rocket","Rocket"},{"duck","Rubber Duck"},
    {"race","Finish Flag"},{"boat","Anchor"},{"planet","Saturn"},
    {"bee","Bumblebee"},{"bloom","Blossom"},{"ufo","Saucer"},
    {"lava","Volcano"},{"arcade","Joystick"},{"plane","Paper Plane"},
} do
    local sr=stamps[math.ceil(i/4)]
    add(T,pair[1],pair[2],"StampsAtlas",8+360*((i-1)%4),sr[1],351,sr[2]-sr[1])
end
for i,pair in {{"flame","Frozen Flame"},{"crispy","Extra Crispy"},{"rock","Space Rock"},{"brain","Brain Freeze"},{"pick","Ice Pick"}} do
    add(T,pair[1],pair[2],"Weather",2+256*((i-1)%3),2+256*math.floor((i-1)/3),252,252)
end
-- Ownership follows permanent earned keys. Equipping a title or opening a page
-- does not spend it or confer a second entitlement.
local Awards=require(script.Parent.Achievements)
local PassTitles=require(script.Parent.PassTitles)
-- A title is a separate selection. The album never turns its preview into
-- ownership, nor treats a card or stamp achievement as a wearable title.
function Collection.titles(owned)
    local list={}
    local function addTitle(id,source)
        table.insert(list,{id=id,name=Awards.title(id),source=source})
    end
    addTitle(Awards.rows[1].id,Awards.rows[1].task)
    for _,item in PassTitles.list do addTitle(item.id,"Free Stage "..item.stage) end
    for i=2,#Awards.rows do
        local row=Awards.rows[i]
        local source=i>Awards.starters and (row.goal.." "..string.lower(row.task)) or row.task
        if row.feat then source..=" + "..row.times.." "..string.lower(row.feat) end
        if row.hint then source=owned[row.id] and row.task or row.hint end
        if row.linked then source="Earn Frostfire and Eruption Survivor" end
        addTitle(row.id,source)
    end
    if owned.pass_ace then addTitle("pass_ace","Toybox Takeover") end
    return list
end
function Collection.ownedTitles(p)
    local owned={}
    local a=p.extensions and p.extensions.awards
    for _,row in Awards.rows do
        if a and a.earned[row.id] then owned[row.id]=true end
    end
    for _,item in PassTitles.list do
        if PassTitles.owns(p,item.id) then owned[item.id]=true end
    end
    if PassTitles.owns(p,"pass_ace") then owned.pass_ace=true end
    return owned
end
local goals={}
for _,row in Awards.album do goals[row.id]=row end
local starter={card={graph=true,ruled=true},stamp={plane=true,duck=true,race=true,boat=true,bee=true}}
local discoveries={}
Collection.displays={}
function Collection.prizeNames(row)
    local words={}
    for _,suffix in row.albumPrizes or {} do
        table.insert(words,Collection.displays[suffix].name)
    end
    return table.concat(words," + ")
end
for _,row in Awards.rows do
    for _,suffix in row.albumPrizes or {} do
        local id="album_"..suffix
        assert(not discoveries[id],id)
        discoveries[id]=row
    end
end
local passRows={}
for i,pair in require(script.Parent.PassCatalogue).rows do
    for track,item in pair do
        if item.kind=="look" then
            passRows[item.id]=(track==1 and "Free" or "Premium").." Stage "..i
            if item.bundle then passRows[item.bundle]=passRows[item.id] end
        end
    end
end
local function prepare(list,kind)
    for _,item in list do
        item.id="album_"..kind.."_"..item.key
        if starter[kind][item.key] then
            item.source="Starter"
        elseif discoveries[item.id] then
            local row=discoveries[item.id]
            Collection.displays[kind.."_"..item.key]=item
            item.discovery=row.id
            item.source=row.title
            item.hint=row.hint or "Earn both weather survival titles"
            discoveries[item.id]=nil
        elseif passRows[item.id] then
            item.pass=true
            item.source=passRows[item.id]
        else
            local goal=assert(goals[item.id],item.id)
            item.goal=item.id
            item.rule=goal
            item.source=goal.title
            item.task=goal.task
        end
    end
end
prepare(C,"card")
prepare(T,"stamp")
assert(not next(discoveries),"Missing weather prize")
-- Keep the starter set together at the front.
local function starterOrder(list)
    local order={}
    for i,item in list do order[item]=i+(item.source=="Starter" and 0 or #list) end
    table.sort(list,function(a,b) return order[a]<order[b] end)
end
starterOrder(T)
function Collection.owns(p,item)
    if item.source=="Starter" then return true end
    local ext=p.extensions or {}
    local goal=item.discovery or item.goal
    if goal then
        return ext.awards~=nil and ext.awards.earned[goal]==true
    end
    return (ext.collectibles~=nil and ext.collectibles[item.id]==true)
        or (ext.flightPass~=nil and ext.flightPass.items[item.id]==true)
end
function Collection.owned(p)
    local owned={}
    for _,list in {C,T} do
        for _,item in list do
            if Collection.owns(p,item) then owned[item.id]=true end
        end
    end
    return owned
end
local function find(list,key)
    for i,item in list do if item.key==key then return i end end
end
function Collection.indices(value)
    if type(value)~="string" or #value>48 then return end
    local card,stamp=value:match("^([a-z]+):([a-z]+)$")
    local a,b=find(C,card),if stamp=="none" then 0 else find(T,stamp)
    if a and b then return a,b end
end
local function permitted(p,a,b)
    return a and Collection.owns(p,C[a]) and (b==0 or Collection.owns(p,T[b]))
end
function Collection.current(p)
    local value=p.extensions and p.extensions.pilotAlbum
    return if permitted(p,Collection.indices(value)) then value else "graph:plane"
end
function Collection.apply(p,value)
    local a,b=Collection.indices(value)
    if not a then return nil,"invalid_album" end
    if not permitted(p,a,b) then return nil,"locked_album" end
    p.extensions=p.extensions or {}
    p.extensions.pilotAlbum=value
    return {type="AlbumChanged"}
end
function Collection.page(total,per,first)
    local pages=math.max(1,math.ceil(total/per))
    local current=math.clamp(math.ceil(first/per),1,pages)
    return current,pages,(current-1)*per+1,math.min(total,current*per)
end
return Collection
