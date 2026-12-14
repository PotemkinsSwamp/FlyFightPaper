-- Shared catalogue for the local trial. Keep art references independent of page order.
local Collection={cards={},stamps={}}
local function add(list,key,name,file,x,y,w,h)
    local item={key=key,name=name,file=file,x=x,y=y,w=w,h=h}
    table.insert(list,item)
end
local C,T=Collection.cards,Collection.stamps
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
local function find(list,key)
    for i,item in list do if item.key==key then return i end end
end
function Collection.indices(value)
    if type(value)~="string" or #value>48 then return end
    local card,stamp=value:match("^([a-z]+):([a-z]+)$")
    local a,b=find(C,card),if stamp=="none" then 0 else find(T,stamp)
    if a and b then return a,b end
end
function Collection.current(p)
    local value=p.extensions and p.extensions.pilotAlbum
    return if Collection.indices(value) then value else "train:claw"
end
-- All 30 are loaned to the temporary Studio pilot. No entitlement in the shop.
function Collection.apply(p,value)
    if not Collection.indices(value) then return nil,"invalid_album" end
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
