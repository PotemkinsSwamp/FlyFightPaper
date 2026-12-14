-- Shared catalogue for the local trial. Keep art references independent of page order.
local Collection={cards={},stamps={}}
local function add(list,key,name,file,x,y,w,h)
    local item={key=key,name=name,file=file,x=x,y=y,w=w,h=h}
    table.insert(list,item)
end
local C,T=Collection.cards,Collection.stamps
add(C,"graph","Blue Grid","Paper",31,61,596,293)
add(C,"ruled","Mint Lines","Paper",632,61,593,293)
add(C,"train","All Aboard","Toybox",12,10,1228,312)
add(C,"blocks","Block Town","Toybox",12,327,1228,305)
add(C,"plush","Cursed Plush","Toybox",12,636,1228,295)
add(T,"brick","Building Brick","Toybox",59,933,325,321)
add(T,"claw","Golden Claw","Toybox",460,931,332,323)
add(T,"bear","Teddy Bear","Toybox",857,933,332,321)
local cards={{15,205},{212,390},{396,576},{581,745},{750,911},{917,1075}}
local stamps={{18,365},{370,716},{721,1073}}
for i,pair in {
    {"dino","Dino Dash","Tiny Rex"},{"rocket","Blast Off","Rocket"},{"duck","Splash Zone","Rubber Duck"},
    {"race","Last Lap","Finish Flag"},{"boat","High Seas","Anchor"},{"planet","Stargazer","Saturn"},
    {"bee","Honeycomb","Bumblebee"},{"bloom","Spring Sky","Blossom"},{"ufo","Area 51","Saucer"},
    {"lava","Lava Flow","Volcano"},{"arcade","High Score","Joystick"},{"plane","First Flight","Paper Plane"},
} do
    local cr,sr=cards[math.ceil(i/2)],stamps[math.ceil(i/4)]
    add(C,pair[1],pair[2],"CardsAtlas",i%2==1 and 15 or 728,cr[1],706,cr[2]-cr[1])
    add(T,pair[1],pair[3],"StampsAtlas",8+360*((i-1)%4),sr[1],351,sr[2]-sr[1])
end
-- Ownership follows permanent earned keys. Equipping a title or opening a page
-- does not spend it or confer a second entitlement.
local Awards=require(script.Parent.Achievements)
local goals={}
for _,row in Awards.rows do goals[row.id]=row end
local sources={
    card={graph=true,ruled=true,train="pass",blocks="pass",plush="pass",dino="pass",
        rocket="wings",duck="landing",race="regular",boat="bell",planet="podium",bee="box",
        bloom="gift",ufo="collector",lava="folds",arcade="homework",plane="chart"},
    stamp={plane=true,duck=true,race=true,boat=true,bee=true,brick="pass",claw="pass",bear="pass",
        dino="regular",planet="gift",bloom="landing",ufo="homework",lava="podium",arcade="folds",rocket="wings"}
}
local passRows={}
for i,pair in require(script.Parent.PassCatalogue).rows do
    for track,item in pair do
        if item.kind=="look" then passRows[item.id]=(track==1 and "Free" or "Premium").." Stage "..i end
    end
end
local function prepare(list,kind)
    for _,item in list do
        local source=assert(sources[kind][item.key])
        item.id="album_"..kind.."_"..item.key
        if source==true then
            item.source="Starter"
        elseif source=="pass" then
            item.pass=true
            item.source=passRows[item.id] or "Future Flight Pass"
        else
            local goal=assert(goals[source])
            item.goal=source
            item.source=goal.title
            item.task=goal.task
        end
    end
end
prepare(C,"card")
prepare(T,"stamp")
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
    if item.goal then
        return ext.awards~=nil and ext.awards.earned[item.goal]==true
    end
    return ext.flightPass~=nil and ext.flightPass.items[item.id]==true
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
