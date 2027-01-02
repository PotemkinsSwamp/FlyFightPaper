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
 test("a desk is kept for a player at the menu: nobody else sits there, and the plane comes back as hurt as it was",function()
  local player={UserId=12345,DisplayName="Test pilot"}
  withAddedPilot(player,{},function(f,p)
   f.kept={};p.model:SetAttribute("MaxHealth",80);p.model:SetAttribute("Health",35)
   f:away(p)
   assert(next(f.pilots)==nil and f:seat()==nil,"no plane, and the desk is taken")
   local kept=f:giveBack(player)
   local back=assert(f:add(player,{seat=kept.seat,worn=kept.worn}))
   assert(back.seat==p.seat and back.model:GetAttribute("MaxHealth")==80 and back.model:GetAttribute("Health")==35)
   f:destroy(back,{kind="crash"},"collision");f:away(back)
   assert(f:giveBack(player).worn==nil and f:seat()==1,"a plane that was down comes back whole; the desk is free again")
  end)
 end)
 test("somebody at the main menu has a desk kept: nobody sits or lands there, and it is theirs when they join",function()
  local player={UserId=12345,DisplayName="Test pilot"}
  withAddedPilot({UserId=7,DisplayName="Another"},{},function(f,p)
   f:remove(p);f.padReservations={};f.kept={}
   local told,left
   f.onKept=function(who,seat) told=who==player and seat end;f.onGivenBack=function(who) left=who end
   f:reserve(player);f:reserve(player)
   assert(told==1 and f:seat()==nil and f.padReservations["desk:1"]=="12345")
   local back=assert(f:add(player,{seat=f:giveBack(player,true).seat}))
   assert(back.seat==1 and left==nil and next(f.kept)==nil,"the kid at the desk stays")
   f:remove(back);f.padReservations={};f:reserve(player);f:giveBack(player)
   assert(left==player and next(f.padReservations)==nil and f:seat()==1,"gone somewhere else: the desk is free")
  end)
 end)
 test("a quick launch puts the same plane at the end of its runway, flying, and leaves the desk free",function()
  withAddedPilot({UserId=12345,DisplayName="Test pilot"},{},function(f,p)
   local flown;f.fly=function(_,pilot) flown=pilot end
   local first,exit=p.model,nil
   f:destroy(p,{kind="crash"},"collision")
   assert(p.model:GetAttribute("LaunchFrom")~=nil and p.againFrom<p.respawnAt,"its buttons come before the usual wait ends")
   p.quick=true;f:again(p);exit=p.takeoffExit
   assert(p.model~=first and first.Parent==nil and flown==p and p.model:GetAttribute("State")=="FLYING" and p.quick==nil)
   assert((p.body.Position-exit.Position).Magnitude<.1 and (exit.Position-p.hangar.Position).Magnitude>50)
   assert(next(f.padReservations)==nil,"the desk is free");assert(p.model:GetAttribute("LaunchFrom")==nil)
  end)
 end)
 test("the break brings a plane to its own desk, between rounds only, whole and with nothing counted",function()
  withAddedPilot({UserId=12345,DisplayName="Test pilot"},{},function(f,p)
   p.model:SetAttribute("State","FLYING");local first=p.model
   f.landingQueues={};assert(f:home(p)==false and p.model==first,"not while a round runs: it would be a way out of a fight")
   f.safe=true;p.held=true;local deaths=f.records[p.id].deaths
   assert(f:home(p)==true and p.model~=first and p.model:GetAttribute("State")=="DESK" and f.records[p.id].deaths==deaths)
   assert(p.held==nil and f:home(p)==false,"already there")
   -- Down on somebody else's desk: home, and that desk is free again.
   f.padReservations[p.padKey]=nil;p.padKey="neutral:1:1";f.padReservations[p.padKey]=p.id
   f:allHome();assert(p.padKey=="desk:"..p.seat and f.padReservations["neutral:1:1"]==nil and f.padReservations[p.padKey]==p.id)
  end)
 end)
 test("only a player's own plane in a match gets the quick launch: not practice, a lesson, or a plane thrown away",function()
  for name,change in {practice=function(p) p.practice=true end,gentle=function(p) p.gentle=true end,fresh=function() end} do
   withAddedPilot({UserId=12345,DisplayName="Test pilot"},{},function(f,p)
    change(p);f:destroy(p,{kind=name=="fresh" and "fresh" or "crash"},"collision")
    assert(p.againFrom==nil and p.model:GetAttribute("LaunchFrom")==nil,name)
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
 test("a plane under the floor or outside the walls comes back to where it last flew free, twice a second at most",function()
  local f=setmetatable({boundsCF=CFrame.new(0,310,0),boundsSize=Vector3.new(2800,620,2200)},Flight)
  assert(f:outOfRoom(Vector3.new(0,-3,0)) and f:outOfRoom(Vector3.new(1405,100,0)) and f:outOfRoom(Vector3.new(0,100,-1105)),"outside")
  assert(not f:outOfRoom(Vector3.new(0,1,0)) and not f:outOfRoom(Vector3.new(1395,100,0)) and not f:outOfRoom(Vector3.new(0,650,0)),"inside, and in the ducts")
  local m=Instance.new("Folder");local body=Instance.new("Part");body.Anchored=true;body.CFrame=CFrame.new(0,-30,0);body.Parent=m
  local p={id="a",model=m,body=body,stats={health=120,speed=100}}
  assert(not f:bringBack(p,"outside",10),"never flew free: the old rule ends it")
  p.freeWas,p.free=CFrame.new(0,80,0),CFrame.new(0,20,0)
  assert(f:bringBack(p,"outside",10) and body.Position.Y==80 and m:GetAttribute("CollisionNormal").Y>.99,"back up, turned away from the floor")
  body.CFrame=CFrame.new(0,-30,0);assert(not f:bringBack(p,"outside",10.2) and f:bringBack(p,"outside",10.6),"a lagging plane gets time to hear of it")
  m:Destroy()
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
 test("a player's word that they touched a bot counts once, when it could be true, and only while the switch is on",function()
  local root=game.ReplicatedStorage.FlyFightPaper
  local was=root:GetAttribute("ScreenRams")
  local now=workspace:GetServerTimeNow()
  local rams,track=0,{}
  local f=setmetatable({byId={},trackOf=function() return track end,ram=function() rams+=1 end},Flight)
  local function pilot(id,player)
   local m=Instance.new("Folder");m.Name=id;m:SetAttribute("State","FLYING");m:SetAttribute("ContactSize",Vector3.new(16,6,16))
   local p={id=id,model=m,player=player,body={Position=Vector3.zero,AssemblyLinearVelocity=Vector3.new(100,0,0)}};f.byId[id]=p
   return p
  end
  local me,bot,other=pilot("me",{}),pilot("bot"),pilot("other",{})
  local function at(x,ago) table.clear(track);table.insert(track,{at=workspace:GetServerTimeNow()-ago,cf=CFrame.new(x,0,0)}) end
  local ok,err=pcall(function()
   root:SetAttribute("ScreenRams",nil);at(0,.1);assert(not f:rammed(me,bot.model) and rams==0,"switch off: nothing")
   root:SetAttribute("ScreenRams","silent");assert(f:rammed(me,bot.model) and rams==0,"silent: only the answer")
   root:SetAttribute("ScreenRams","on");me.rams=nil
   at(400,.1);assert(not f:rammed(me,bot.model),"across the room")
   at(0,.6);assert(not f:rammed(me,bot.model),"too long ago")
   at(60,.1);assert(f:rammed(me,bot.model) and rams==1,"where the player's own plane is by now")
   assert(not f:rammed(me,bot.model) and rams==1,"once")
   me.rams=nil;assert(not f:rammed(me,other.model),"not another player (step 3)")
   assert(not f:rammed(me,"bot") and not f:rammed(me,workspace) and not f:rammed(me,nil),"only a plane")
   me.team,bot.team="red","red";assert(not f:rammed(me,bot.model),"never a teammate");me.team,bot.team=nil,nil
   bot.foeOf="me";assert(not f:rammed(me,bot.model),"never a lesson's plane");bot.foeOf=nil
   f.safe=true;assert(not f:rammed(me,bot.model),"between rounds");f.safe=nil
   bot.model:SetAttribute("State","DESTROYED");assert(not f:rammed(me,bot.model) and rams==1,"already folded")
  end)
  root:SetAttribute("ScreenRams",was)
  for _,p in f.byId do p.model:Destroy() end
  assert(ok,err)
 end)
 test("two planes' paper meets when it touches or crossed since the last frame, not with air between",function()
  local Rules=require(game.ReplicatedStorage.FlyFightPaper.Shared.FlightRules)
  local function plane(at,sticker)
   local m=Instance.new("Model");local body=Instance.new("Part");body.Name="Root";body.Anchored=true;body.CFrame=at;body.CanQuery=false;body.Parent=m
   local c=Instance.new("Folder");c.Name="Colliders";c.Parent=m
   local wing=Instance.new("Part");wing.Name=sticker and "wing-team-sticker" or "wings";wing.Anchored=true;wing.Size=Vector3.new(14,.4,4);wing.CFrame=at;wing.Parent=c
   m.Parent=workspace;return m
  end
  local home=CFrame.new(0,6000,0)
  local mine=plane(home)
  local function met(at,otherWas,mineWas,sticker)
   local other=plane(at,sticker);local hit=Rules.planesMet(mine,other,mineWas or home,otherWas or at);other:Destroy();return hit
  end
  local ok,err=pcall(function()
   assert(met(home*CFrame.new(5,.2,0)),"touching now")
   assert(not met(home*CFrame.new(5,.2,0),nil,nil,true),"a hidden sticker is no paper")
   assert(not met(home*CFrame.new(0,3,0)),"3 studs of air")
   assert(met(home*CFrame.new(0,0,12),home*CFrame.new(0,0,-12)),"crossed between two frames")
   assert(met(home*CFrame.new(0,0,12),home*CFrame.new(0,0,12),home*CFrame.new(0,0,30)),"mine crossed it")
   assert(not met(home*CFrame.new(0,3,12),home*CFrame.new(0,3,-12)),"passed over with air between")
   assert(not met(home*CFrame.new(0,0,12),home*CFrame.new(0,0,36)),"still coming")
   -- Real plane parts, each of several shapes: 12 studs over the other with air between, then through it.
   local Root=game.ReplicatedStorage.FlyFightPaper
   local Aircraft,Shapes=require(Root.Shared.Aircraft),require(game.ServerScriptService.FlyFightPaper.HitShapes)
   local catalog=require(Root.Shared.Catalog).new(require(Root.Generated.Catalog))
   local function real(at)
    local m=Instance.new("Model");local body=Instance.new("Part");body.Name="Root";body.Anchored=true;body.CanQuery=false;body.CFrame=at;body.Parent=m
    assert(Aircraft.build(m,catalog:starterLoadout(),catalog,true))
    local pieces
    for _=1,100 do -- (the exact shapes load in the background)
     pieces=Shapes.place(m.Appearance,at,nil)
     local ready=true;for _,piece in pieces do ready=ready and piece:IsA("MeshPart") end
     if ready then break end
     for _,piece in pieces do piece:Destroy() end
     task.wait(.1)
    end
    m.Appearance:Destroy()
    local c=Instance.new("Folder");c.Name="Colliders";c.Parent=m
    for _,piece in pieces do assert(piece:IsA("MeshPart"),"exact shape");piece.Anchored=true;piece.CanQuery=true;piece.CFrame=at*piece.CFrame;piece.Parent=c end
    m.Parent=workspace;return m
   end
   local a,b=real(home*CFrame.new(300,0,0)),real(home*CFrame.new(300,12,0))
   local pa,pb=a.Root.CFrame,b.Root.CFrame
   local ok2,err2=pcall(function()
    assert(not Rules.planesMet(a,b,pa,pb),"12 studs apart")
    assert(not Rules.planesMet(a,b,pa*CFrame.new(0,0,8),pb),"slid along under it, air between")
    assert(Rules.planesMet(a,b,pa*CFrame.new(0,24,0),pb),"came down through it")
   end)
   a:Destroy();b:Destroy();assert(ok2,err2)
  end)
  mine:Destroy();assert(ok,err)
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
