-- Run on the ThreeMaps Play server at the desk. No gameplay records are used.
local root=game.ReplicatedStorage.FlyFightPaper
assert(game.PlaceId==0 and game:GetService("RunService"):IsServer())
local Burst=require(root.Trial.HazardBurst)
local service=game.ServerScriptService.FlyFightPaper
local Combat=require(service.CombatService)
local Flight=require(service.FlightService)
local source=assert(workspace.Planes:FindFirstChild(tostring(game.Players:GetPlayers()[1].UserId)))
local now=workspace:GetServerTimeNow()
local origin=Vector3.new(0,2400,0)
local sample={position=origin-Vector3.xAxis*30,born=now-.1,radius=.5}
local ds=Vector3.xAxis*60
local ball={at=now-.1,origin=origin-Vector3.zAxis*10,velocity=Vector3.zAxis*200,life=1}
local crossing=assert(Burst.trace(sample,ds,now,1,ball))
assert(not crossing.index and crossing.u>0 and crossing.u<.5)
assert(not Burst.trace(sample,ds,now,crossing.u-.01,ball))
ball.life=.005
assert(not Burst.trace(sample,ds,now,1,ball))
ball.at=now+.1
assert(not Burst.trace(sample,ds,now,1,ball))
local stones={{birth=now-.1,life=.6,climb=1.8,speed=Vector3.zero,scale=1}}
assert(Burst.trace(sample,ds,now,1,nil,stones,1,1,origin,Vector3.zero).index==1)
stones[1].hit=true
assert(not Burst.trace(sample,ds,now,1,nil,stones,1,1,origin,Vector3.zero))
-- A falling rock much older than the former 4.5-second window.
local lab=require(root.Shared.LabEvents)
local stone={birth=now-6,life=8,climb=2,speed=Vector3.new(250,360,0),scale=1}
local q,rate=lab.arcTime(stone,6)
local g=Vector3.new(0,-360/lab.arcTime(stone,2),0)
local pos=origin+stone.speed*q+g*(.5*q*q)
assert(rate<.5 and rate>.25 and math.abs(select(2,lab.arcTime(stone,0))-1)<.001)
assert((stone.speed+g*q).Y<0)
local before,slow=lab.arcTime(stone,1.9999)
assert(math.abs(slow-rate)<.001 and math.abs(before-lab.arcTime(stone,2))<.001)
local sh={position=pos-Vector3.zAxis*32,born=now-.035,radius=.7}
local hit=assert(Burst.trace(sh,Vector3.zAxis*64,now,1,nil,{stone},1,1,origin,g))
local u=lab.arcTime(stone,hit.at-stone.birth)
assert((hit.pos-(origin+stone.speed*u+g*(u*u*.5))).Magnitude<.01)
assert((hit.speed-(stone.speed+g*u)*rate).Magnitude<.01)
local trash=Instance.new("Folder")
trash.Name="Burst fixtures"
trash.Parent=workspace
local f=setmetatable({room=trash,records={},pilots={},byId={},
    catalog=require(root.Shared.Catalog).new(require(root.Generated.Catalog),require(root.Generated.Gameplay))},{__index=Flight})
local c=setmetatable({enabled=true,info={},flight=f,totalHits=0,shots={},events={},cosmeticEvents={}},{__index=Combat})
local function run()
    local plane=source:Clone()
    plane.Name="Impact fixture"
    for _,item in plane:GetDescendants() do
        if item:IsA("BasePart") then item.Anchored=true end
    end
    plane.PrimaryPart=plane.Root
    plane:PivotTo(CFrame.new(origin))
    plane.Parent=trash
    local target={id="T",name="Test",model=plane,body=plane.Root,team="red",drive={},orientation={},stats={health=120}}
    local owner={id="O",name="Owner",team="blue",model=Instance.new("Model")}
    owner.model.Parent=trash
    f.byId={O=owner,T=target}
    f.pilots={target}
    for _,id in {"O","T","M"} do
        f.records[id]={name=id,deaths=0,weaponDeaths=0,collisionDeaths=0,kills=0,hits=0,assists=0,damage=0,level=1}
        c.info[id]={history={}}
    end
    local wall=Instance.new("Part")
    wall.Anchored=true
    wall.Size=Vector3.new(2,50,50)
    wall.Position=origin-Vector3.xAxis*25
    wall.Parent=trash
    local s={pieces={},walls=RaycastParams.new(),ray=RaycastParams.new(),overlap=OverlapParams.new(),remote={FireAllClients=function() end}}
    for _,params in {s.walls,s.ray,s.overlap} do params.FilterType=Enum.RaycastFilterType.Include end
    s.walls.FilterDescendantsInstances={wall}
    c.weather=s
    f.onDeath=function(victim,cause) c:death(victim,cause) end
    local killer,assists
    c.onDeath=function(_,_,id,helpers) killer,assists=id,helpers end
    local snow=workspace:GetAttribute("ActiveRoom")=="Snow"
    local epoch=assert(if snow then root:GetAttribute("SnowRound") else workspace.Arena:GetAttribute("LabStart"))
    -- Drive each real catalogue entry through cumulative damage against
    -- fresh throws. Progress belongs to the object, even across pilots.
    if snow then
        local rig=Instance.new("Model",trash)
        f.giant={rig={model=rig},epoch=epoch}
        s.serial=0
        s.random=Random.new(41)
        local function fresh()
            local item={at=now,life=2,origin=origin,velocity=Vector3.zero}
            f.giant.ball=item
            return {item=item,at=now,pos=origin,contact=origin,speed=Vector3.zero}
        end
        local function strike(hit,id,by,distance)
            local shot={weapon=f.catalog:get(id),owner=by or "O",origin=origin-Vector3.xAxis*(distance or 10)}
            return Burst.split(c,shot,hit)
        end
        local breaks={}
        function f.onMilestone(p,key)
            assert(key=="snowBroken")
            table.insert(breaks,p)
        end
        local counts={pellet=20,staple=9,spitball=14,rubber=25,thumbtack=7,popper=8,
            eraser=2,crayon=1,pencil=1}
        for id,count in counts do
            local total=#breaks
            local h=fresh()
            for i=1,count do
                assert(#breaks==total,"credited partial hit")
                assert(strike(h,id),id)
                assert(#s.pieces==(if i==count then 6 else 0),id.." hit "..i)
            end
            assert(not f.giant.ball and not strike(h,id) and #s.pieces==6,"duplicate "..id)
            assert(#breaks==total+1 and breaks[#breaks]==owner,"wrong break credit")
            table.clear(s.pieces)
        end
        local ranged=fresh()
        local passing={owner="O",position=origin-ds*.5,born=now,radius=.5,weapon=f.catalog:get("pellet")}
        assert(Burst.find(c,passing,ds,now+.01,1),"fixture must cross the snowball")
        passing.weapon=f.catalog:get("paperclip")
        assert(not Burst.find(c,passing,ds,now+.01,1),"paperclip must pass through")
        assert(not strike(ranged,"paperclip","O",500) and not ranged.item.chipDamage)
        local old=fresh()
        assert(strike(old,"thumbtack","O",500) and old.item.chipDamage==2)
        local h=fresh()
        assert(not strike(old,"pencil") and not h.item.chipDamage)
        assert(strike(h,"eraser") and h.item.chipDamage==30)
        assert(strike(h,"thumbtack") and h.item.chipDamage==36)
        assert(strike(h,"spitball","T") and h.item.chipDamage==39 and #s.pieces==0)
        assert(not strike(h,"paperclip","T") and h.item.chipDamage==39 and #s.pieces==0)
        assert(#breaks==9,"extra award")
        assert(strike(h,"pellet","T") and #s.pieces==6)
        assert(#breaks==10 and breaks[10]==target,"wrong final pilot")
        f.onMilestone=nil
        for _,piece in s.pieces do assert(piece.owner==target and piece.weapon=="pellet") end
        table.clear(s.pieces)
        f.giant=nil
    end
    local function hit(n,player)
        for i=1,n do
            table.insert(s.pieces,{owner=player or owner,weapon="crayon",snow=snow,round=epoch,age=0,
                origin=origin-Vector3.xAxis*45,speed=Vector3.new(450,10,0),radius=3,at=now-.2,id=1,i=i})
        end
        Burst.step(c,now)
        table.clear(s.pieces)
        return plane:GetAttribute("Health")
    end
    local function reset(hp)
        c.info.T.history={}
        target.stats.health=hp
        plane:SetAttribute("Health",hp)
        plane:SetAttribute("State","FLYING")
        killer=nil
    end
    reset(120)
    assert(hit(1)==120,"wall")
    wall.Position=origin-Vector3.xAxis*130
    target.team=owner.team
    assert(hit(1)==120,"friendly")
    target.team="red"
    target.spawnProtectionUntil=now+3
    assert(hit(1)==120,"spawn")
    target.spawnProtectionUntil=0
    assert(hit(1)==74,"one contact")
    assert(hit(1)==28,"second contact")
    assert(hit(1)==0 and killer==owner.id,"third contact")
    reset(274)
    assert(hit(5)==44 and hit(1)==0 and killer==owner.id,"six contacts")
    reset(45)
    assert(hit(1,target)==0 and not killer,"self hit")
    reset(120)
    plane:SetAttribute("Health",40)
    c.info.T.history={{attacker="M",at=now-.2,damage=80,weapon="pellet"}}
    assert(hit(1)==0 and killer=="O" and table.find(assists,"M"),"final piece credit")
    reset(120)
    f.safe=true
    assert(hit(1)==120,"intermission")
    return "Passed both paths, cover, spawn, teams, self, damage, assists, round safety and "..(snow and "nine damage thresholds plus paperclip pass-through" or "lab contact")
end
local ok,result=xpcall(run,debug.traceback)
trash:Destroy()
if c.weather and c.weather.probe then c.weather.probe:Destroy() end
assert(ok,result)
return result
