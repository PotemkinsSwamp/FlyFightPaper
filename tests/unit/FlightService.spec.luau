local Flight=require(game.ServerScriptService.FlyFightPaper.FlightService)
local Root=game.ReplicatedStorage.FlyFightPaper
local Looks=require(Root.Shared.LooksRules)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
function Spec.run()
 local result,test=Suite.new()
 local function fixture()
  local f=setmetatable({padReservations={pad="owner",other="owner"},landingQueues={},byId={}},Flight)
  local home=CFrame.new(0,100,0)
  local function pilot(id)
   local m=Instance.new("Folder");m.Parent=game.ServerStorage;m:SetAttribute("State","FLYING")
   local p={id=id,model=m,home=home};f.byId[id]=p;return p
  end
  return f,home,pilot
 end
 local function withAddedPilot(player,options,check)
  local container=Instance.new("Folder");container.Parent=game.ServerStorage
  local template=Instance.new("Model");template.Parent=container
  local body=Instance.new("Part");body.Name="Root";body.Anchored=true;body.Parent=template
  local planes=Instance.new("Folder");planes.Parent=container
  local desk=Instance.new("Part");desk.Name="DeskSouth1";desk.Anchored=true;desk.Parent=container
  -- Keep the real flight builder; absent test parts skip art and mesh requests.
  local catalog={starterLoadout=function()return {body="looks-test-body",nose="looks-test-nose",wings="looks-test-wings",tail="looks-test-tail",weapon_mounts={}} end,
   deriveStats=function()return {health=100,lift=90,speed=100,turn=90,pitch=90,yaw=90} end,get=function()return nil end}
  local f=setmetatable({catalog=catalog,
   template=template,planes=planes,desks={desk},seats={},padReservations={},pilots={},byId={},records={}},Flight)
  local ok,why=pcall(function() check(f,assert(f:add(player,options))) end)
  container:Destroy();assert(ok,why)
 end
 test("a player added with saved looks wears them on the built model and on its replacement",function()
  local player={UserId=12345,DisplayName="Test pilot"}
  withAddedPilot(player,{skin="shark_jet",trail="water_spray"},function(f,p)
   assert(p.kind=="human" and p.skin=="shark_jet" and p.trail=="water_spray")
   assert(p.model:GetAttribute("Skin")=="shark_jet" and p.model:GetAttribute("Trail")=="water_spray")
   local first=p.model;f:replace(p)
   assert(first.Parent==nil and p.model~=first and p.model:GetAttribute("Skin")=="shark_jet" and p.model:GetAttribute("Trail")=="water_spray")
  end)
 end)
 test("players with empty, missing or independent saved looks keep only their selected attributes",function()
  for _,options in ipairs({{skin="",trail=""},{},{skin="shark_jet",trail=""},{skin="",trail="confetti"}}) do
   withAddedPilot({UserId=12345,DisplayName="Test pilot"},options,function(_,p)
    local skin=options.skin~="" and options.skin or nil;local trail=options.trail~="" and options.trail or nil
    assert(p.skin==skin and p.trail==trail and p.model:GetAttribute("Skin")==skin and p.model:GetAttribute("Trail")==trail)
   end)
  end
 end)
 test("bots roll their own difficulty-based skins and trails even when player look options are supplied",function()
  for _,tier in ipairs({"rookie","regular","experienced","ace"}) do
   withAddedPilot(nil,{id="look-test-bot",name="Test bot",tier=tier,skin="dragon",trail="dragon_embers"},function(f,p)
    -- one roll (LooksRules.botLooks): a bot may wear a skin, a trail, both or neither, never the options' looks unless rolled
    local skin,trail=Looks.item(p.skin),Looks.item(p.trail)
    assert(p.kind=="bot" and (p.skin==nil or skin.tier==Looks.config().bot_tiers[tier]) and (p.trail==nil or trail.kind=="trail"))
    assert(not (skin and trail) or (skin.trail and p.trail==skin.trail or not skin.trail and trail.sold))
    assert(p.model:GetAttribute("Skin")==p.skin and p.model:GetAttribute("Trail")==p.trail)
    local firstSkin,firstTrail=p.skin,p.trail;f:replace(p)
    assert(p.skin==firstSkin and p.trail==firstTrail and p.model:GetAttribute("Skin")==firstSkin and p.model:GetAttribute("Trail")==firstTrail)
   end)
  end
 end)
 test("occupied pads queue approaches in arrival order without stacking",function()
  local f,home,pilot=fixture();local a,b=pilot("a"),pilot("b")
  assert(not f:land(a,home,"pad") and not f:land(b,home,"pad"))
  assert(#f.landingQueues.pad==2 and a.model:GetAttribute("DeskQueuePosition")==1 and b.model:GetAttribute("DeskQueuePosition")==2)
  assert((a.model:GetAttribute("HoldingPosition")-b.model:GetAttribute("HoldingPosition")).Magnitude>=50)
  assert(a.model:GetAttribute("State")=="FLYING" and not f:padAvailable("pad","a"))
  f.padReservations.pad=nil
  assert(f:padAvailable("pad","a") and not f:padAvailable("pad","b"))
  f:clearLandingQueue(a);assert(f:padAvailable("pad","b"));a.model:Destroy();b.model:Destroy()
 end)
 test("changing approach releases the old queue and clears obsolete marker",function()
  local f,home,pilot=fixture();local a=pilot("a")
  f:land(a,home,"pad");f:land(a,home,"other")
  assert(#f.landingQueues.pad==0 and #f.landingQueues.other==1 and a.waitingPad=="other")
  f:clearLandingQueue(a)
  assert(a.waitingPad==nil and a.model:GetAttribute("HoldingPosition")==nil and #f.landingQueues.other==0);a.model:Destroy()
 end)
 test("dead or removed waiting pilots cannot block later arrivals",function()
  local f,home,pilot=fixture();local a,b=pilot("a"),pilot("b")
  f:land(a,home,"pad");f:land(b,home,"pad");f.padReservations.pad=nil
  a.model:SetAttribute("State","DESTROYED");assert(f:padAvailable("pad","b"))
  b.model:Destroy();assert(f:padAvailable("pad","new"));a.model:Destroy()
 end)
 test("a replaced plane goes only after the new one is in, so the screen never has no plane",function()
  local old=Instance.new("Folder");old.Parent=workspace
  local stillThere
  local f=setmetatable({build=function(self,p) stillThere=old.Parent~=nil;p.model=Instance.new("Folder") end},Flight)
  local p={model=old};f:replace(p)
  assert(stillThere and old.Parent==nil and p.model~=old)
  p.model:Destroy()
 end)
 test("a crash the pilot's client felt counts when the plane is really beside that solid part",function()
  local room=Instance.new("Folder");room.Parent=workspace
  local rail=Instance.new("Part");rail.Anchored=true;rail.Size=Vector3.new(200,1,1);rail.Position=Vector3.new(0,5000,0);rail.Parent=room
  local open=rail:Clone();open.CanCollide=false;open.Parent=room
  local outside=rail:Clone();outside.Parent=workspace
  local overlap=OverlapParams.new();overlap.FilterType=Enum.RaycastFilterType.Include;overlap.FilterDescendantsInstances={room};overlap.RespectCanCollide=true
  local destroyed
  local f=setmetatable({room=room,overlap=overlap,destroy=function(_,p,how) destroyed=how end},Flight)
  local m=Instance.new("Folder");m:SetAttribute("State","FLYING");m:SetAttribute("Lift",50)
  local body=Instance.new("Part");body.Anchored=true;body.Position=Vector3.new(0,5003,0);body.Parent=m
  local p={model=m,body=body}
  assert(not f:crashed(p,"rail") and not f:crashed(p,open) and not f:crashed(p,outside),"only a real solid part of the room")
  body.Position=Vector3.new(0,5200,0);assert(not f:crashed(p,rail),"too far from it")
  f.safe=true;body.Position=Vector3.new(0,5003,0);assert(not f:crashed(p,rail),"between rounds walls only bounce");f.safe=nil
  assert(f:crashed(p,rail) and destroyed.kind=="crash" and destroyed.part==rail.Name)
  m:SetAttribute("State","DESTROYED");destroyed=nil;assert(not f:crashed(p,rail) and destroyed==nil,"only a flying plane")
  room:Destroy();outside:Destroy();m:Destroy()
 end)
 test("in a beginner's room a head-on hit costs a player health once a second and ends the plane when it is gone; bots crash",function()
  local root=game.ReplicatedStorage.FlyFightPaper
  local was=root:GetAttribute("RoomClass")
  local room=Instance.new("Folder");room.Parent=workspace
  local toys=Instance.new("Folder");toys.Name="CityToys";toys.Parent=room
  local tower=Instance.new("Model");tower.Name="tube-tower";tower.Parent=toys
  local wall=Instance.new("Part");wall.Name="Body-Walls";wall.Anchored=true;wall.Size=Vector3.new(200,1,1);wall.Position=Vector3.new(0,5000,0);wall.Parent=tower
  local overlap=OverlapParams.new();overlap.FilterType=Enum.RaycastFilterType.Include;overlap.FilterDescendantsInstances={room};overlap.RespectCanCollide=true
  local ended
  local f=setmetatable({room=room,overlap=overlap,records={a={}},destroy=function(_,_,how) ended=how end},Flight)
  local m=Instance.new("Folder")
  for name,value in {State="FLYING",Lift=50,Health=120} do m:SetAttribute(name,value) end
  local body=Instance.new("Part");body.Anchored=true;body.CFrame=CFrame.new(0,5003,0)*CFrame.Angles(-math.pi/2,0,0);body.Parent=m
  local p={id="a",model=m,body=body,player={},stats={health=120,speed=100},previousVelocity=Vector3.new(0,-100,0)}
  local ok,err=pcall(function()
   root:SetAttribute("RoomClass","rookie")
   assert(f:crashed(p,wall,.25) and m:GetAttribute("Health")==90 and not ended,"the client's hit")
   f:impact(p,Vector3.yAxis,wall,p.bouncedAt+.5,1/60)
   assert(m:GetAttribute("Health")==90,"the server feels the same touch: once")
   f:impact(p,Vector3.yAxis,wall,p.bouncedAt+1.1,1/60)
   assert(m:GetAttribute("Health")==30 and not ended,"dead-on, a second later: half")
   p.bouncedAt=nil;f:crashed(p,wall,0/0)
   assert(m:GetAttribute("Health")==0 and ended.kind=="crash" and ended.thing=="tube-tower","nothing left: it folds")
   ended=nil;p.bouncedAt=nil;m:SetAttribute("Health",120);f:crashed(p,wall,-5)
   assert(m:GetAttribute("Health")==90,"never less than the rule's least")
   f:impact(p,Vector3.yAxis,wall,p.bouncedAt+.1,1/60,math.huge);assert(ended,"the train's front ends it all the same")
   ended=nil;p.player=nil;f:crashed(p,wall);assert(ended,"a bot crashes")
   ended=nil;p.player={};root:SetAttribute("RoomClass","regular");f:crashed(p,wall,.25);assert(ended,"any other room: the end")
  end)
  root:SetAttribute("RoomClass",was);room:Destroy();m:Destroy()
  assert(ok,err)
 end)
 test("a ram folds the plane with less health and costs the other that much plus a bit; a brush costs both a little",function()
  local function run(ha,hb,speed)
   local taken={}
   local f=setmetatable({damage=function(_,p,amount) taken[p.id]=(taken[p.id] or 0)+amount end},Flight)
   local function pilot(id,health,z,vz)
    local m=Instance.new("Folder");m:SetAttribute("Health",health)
    return {id=id,model=m,stats={health=120},body={Position=Vector3.new(0,0,z)},previousVelocity=Vector3.new(0,0,vz),lastContact=0}
   end
   f:ram(pilot("a",ha,0,-speed),pilot("b",hb,-10,speed),1)
   return taken.a or 0,taken.b or 0
  end
  local a,b=run(50,80,100);assert(a==50 and b==65,"weaker plane must fold, stronger loses 50 plus the extra: "..a..","..b)
  a,b=run(50,55,100);assert(a==50 and b==54,"the stronger plane always survives: "..a..","..b)
  a,b=run(70,70,100);assert(a==70 and b==70,"equal health: both destroyed")
  a,b=run(50,80,5);assert(a==12 and b==12,"slow brush: both lose a little: "..a..","..b)
 end)
 test("a single ram survivor takes fold credit after impact and preserves weapon assists",function()
  local server=game.ServerScriptService.FlyFightPaper
  local Combat,Runtime=require(server.CombatService),require(server.RoundRuntime)
  local match=require(script.Parent["Match.spec"])
  for _,case in {{45,90,100,"b"},{90,45,100,"a"},{60,60,100,false},{10,90,5,false}} do
   local f=match.fixture();local flight=setmetatable({records={},byId={},protected=function()return false end,spitCredit=function()end},Flight)
   local combat=setmetatable({flight=flight,info={},shots={},events={}},Combat)
   local runtime=setmetatable({engine=f.m,flight=flight},Runtime)
   function runtime:combatEvent(kind,p,extra) f:event(kind,nil,p.name,extra) end
   combat.onDeath=function(...)runtime:combatDeath(...)end
   function flight:destroy(p,how,cause)
    p.how=how;p.model:SetAttribute("State","DESTROYED");combat:death(p,cause)
   end
   local function pilot(key,health,speed)
    local id=f:join(key,true);local model=Instance.new("Folder")
    model:SetAttribute("Health",health);model:SetAttribute("MaxHealth",150);model:SetAttribute("State","FLYING")
    local p={id=id.actorId,name=key,identity=id,model=model,stats={health=150},previousVelocity=Vector3.new(0,0,speed),body={Position=Vector3.zero}}
    flight.byId[p.id]=p;flight.records[p.id]={name=key,kills=0,assists=0};combat.info[p.id]={history={}}
    return p
   end
   local a,b=pilot("a",case[1],case[3]),pilot("b",case[2],-case[3])
   local helper=pilot("helper",150,0)
   local victim=case[4]=="a" and b or a
   combat.info[victim.id].history={{attacker=helper.id,identity=helper.identity,damage=60,at=workspace:GetServerTimeNow()}}
   flight:ram(a,b,workspace:GetServerTimeNow())
   local count=0
   for _,r in f.m.round.earnings do
    if r.kind=="rammed" then count+=1;assert(r.participantKey==case[4] and r.points==50) end
   end
   assert(count==(case[4] and 1 or 0))
   if case[4] then
    local survivor=flight.byId[f:identity(case[4]).actorId]
    assert(survivor.model:GetAttribute("Health")==30 and f.m.round.participants[case[4]].streak==1)
    local paid={};for _,r in f.m.round.earnings do paid[r.kind]=r.points end
    assert(paid.fold==100 and paid.clutch==50 and paid.fold_assist==80 and flight.records[helper.id].assists==1)
   else
    assert(f.m.round.participants.helper.kills==1 and f.m.round.participants.a.kills==0 and f.m.round.participants.b.kills==0)
   end
   for _,p in flight.byId do p.model:Destroy() end
  end
 end)
 test("a plane put back leaves a record: why, scraping or not, and how long it had stood still",function()
  local Telemetry=require(game.ServerScriptService.FlyFightPaper.Telemetry)
  table.clear(Telemetry.recent)
  local pilot={player={},quiet=.8,lastScrape=99.5}
  Flight.putBack(nil,pilot,"speed",100);Flight.putBack(nil,pilot,"turn",200);Flight.putBack(nil,{},"speed",100) -- (the last: a bot)
  local a,b=Telemetry.recent[1],Telemetry.recent[2]
  assert(#Telemetry.recent==2 and a[1]=="PutBack" and a[2]==800 and b[2]==0,"records")
  assert(a[3]=="Why - speed | While - scraping | Ping - 0" and b[3]=="Why - turn | While - flying | Ping - 0",a[3].." / "..b[3])
 end)
 return result
end
return Spec
