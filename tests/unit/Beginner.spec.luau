-- Beginner rooms (BeginnerRules, Alan 2026-12-22): each player is met by their own takedowns, and nothing leaks out.
local Root=game.ReplicatedStorage.FlyFightPaper
local Server=game.ServerScriptService.FlyFightPaper
local Beginner=require(Root.Shared.BeginnerRules)
local Rules=require(Root.Generated.Gameplay).bots.beginner
local Combat=require(Server.CombatService)
local Runtime=require(Server.RoundRuntime)
local BotView=require(script.Parent["BotView.spec"])
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
local function near(a,b,why) assert(math.abs(a-b)<1e-6,`{why}: {a}, not {b}`) end

function Spec.run()
 local result,suite=Suite.new()
 local made={}
 -- Every test says what room it is in; the real one is put back.
 local function test(name,body) suite(name,function()
  local was=Root:GetAttribute("RoomClass");Root:SetAttribute("RoomClass","rookie")
  local ok,why=pcall(body);Root:SetAttribute("RoomClass",was);assert(ok,why)
 end) end
 -- A room of planes with a real CombatService over them: hits() is what the target lost, and what was told of it.
 local function room()
  local told={}
  local flight={byId={},records={},catalog={get=function() return {} end},protected=function() return false end,spitCredit=function() end,calm=function() return false end,watch=function() end}
  function flight:damage(p,amount) p.model:SetAttribute("Health",p.model:GetAttribute("Health")-amount) end
  local combat=setmetatable({flight=flight,info={},shots={},cards={},events={},cosmeticEvents={},totalHits=0},Combat)
  combat.onDamage=function(_,_,amount) table.insert(told,amount) end
  local function plane(id,kind,takedowns)
   local model=Instance.new("Folder");table.insert(made,model)
   model:SetAttribute("State","FLYING");model:SetAttribute("Health",1000)
   local p={id=id,name=id,kind=kind,takedowns=takedowns,model=model,stats={health=1000},body={Position=Vector3.zero}}
   flight.byId[id],flight.records[id],combat.info[id]=p,{name=id,kills=0,assists=0,hits=0,damage=0},{history={}}
   return p
  end
  local function hit(by,on)
   local before=on.model:GetAttribute("Health")
   combat:hit(by,on,2,workspace:GetServerTimeNow(),nil,"pellet")
   return before-on.model:GetAttribute("Health"),told[#told],combat.events[#combat.events].damage
  end
  return combat,plane,hit
 end
 test("two players in one beginner room each get their own row, both ways",function()
  local combat,plane,hit=room()
  local bot,new,some,done=plane("bot","bot"),plane("new","human",0),plane("some","human",14),plane("done","human",15)
  for _,case in {{new,4,.5},{some,2,.75},{done,1,1}} do
   local p,more,less=table.unpack(case)
   local lost,told,shown=hit(p,bot)
   near(lost,2*more,p.id.."'s hit on a bot");near(told,2,"what missions and records hear");near(shown,2,"the burst drawn")
   near(combat.flight.records[p.id].damage,2,"their damage")
   near((hit(bot,p)),2*less,"a bot's hit on "..p.id)
  end
  near((hit(new,done)),2,"a player hits a player as ever")
  near((hit(bot,plane("other","bot"))),2,"a bot hits a bot as ever")
 end)
 test("every other room is as it was, and so is a lesson",function()
  local _,plane,hit=room()
  local bot,new=plane("bot","bot"),plane("new","human",0)
  for _,class in {"regular","public","tutorial"} do
   Root:SetAttribute("RoomClass",class)
   near((hit(new,bot)),2,class);near((hit(bot,new)),2,class)
  end
  Root:SetAttribute("RoomClass",nil);near((hit(new,bot)),2,"no class")
  Root:SetAttribute("RoomClass","rookie");new.practice=true;assert(Beginner.row(new)==nil)
 end)
 test("each takedown counts at once: the 5th changes the row in the same match",function()
  local combat,plane,hit=room()
  local new=plane("new","human",3)
  for n=1,2 do
   local bot=plane("bot"..n,"bot");near((hit(new,bot)),8,"still the first row")
   bot.model:SetAttribute("State","DESTROYED");combat:death(bot,"weapon")
   assert(new.takedowns==3+n and combat.flight.records.new.kills==n)
  end
  near((hit(new,plane("next","bot"))),4,"five down")
 end)
 test("a bot turns by the nearest player chasing it: one row for each of two bots, side by side",function()
  local walls=Instance.new("Folder");walls.Parent=workspace;table.insert(made,walls)
  local self,p,_,plane=BotView.pilot(walls,"rookie",made)
  local here,ahead=BotView.HERE,-Vector3.zAxis
  local new,done=plane("new",here-ahead*200,ahead),plane("done",here+Vector3.new(2000,0,0),ahead)
  new.kind,new.takedowns,done.kind,done.takedowns="human",0,"human",15
  local second=plane("second",here+Vector3.new(2000,0,-200),ahead)
  assert(self:chasedBy(p)==Rules.rows[1] and self:chasedBy(second)==nil,"each bot by its own chaser")
  new.takedowns=5;assert(self:chasedBy(p)==Rules.rows[2])
  done.body.Position,done.body.CFrame=here-ahead*100,CFrame.lookAlong(here-ahead*100,ahead)
  assert(self:chasedBy(p)==nil,"the nearer one has 15")
  done.body.CFrame=CFrame.lookAlong(done.body.Position,-ahead);assert(self:chasedBy(p)==Rules.rows[2],"flying away is not chasing")
  new.body.Position=here-ahead*(Rules.chased_studs+1);assert(self:chasedBy(p)==nil,"too far off")
 end)
 test("chased by a beginner a bot turns less but still turns; anywhere else not a hair is different",function()
  local walls=Instance.new("Folder");walls.Parent=workspace;table.insert(made,walls)
  -- How far its nose comes round in a second toward a spot off to its right, and all it did on the way.
  local function fly(class,takedowns,avoiding)
   Root:SetAttribute("RoomClass",class)
   local self,p,b,plane=BotView.pilot(walls,"rookie",made)
   local chaser=plane("chaser",BotView.HERE+Vector3.zAxis*200,-Vector3.zAxis);chaser.kind,chaser.takedowns="human",takedowns
   b.patrol=BotView.HERE+Vector3.new(900,0,-50);local did={}
   for i=1,60 do
    if i==1 then self:decide(p,b,100) end
    if avoiding then b.avoid,b.avoidAt=Vector3.xAxis,math.huge end
    self:steer(p,b,1/60,100+i/60);table.insert(did,tostring(p.drive.VectorVelocity))
   end
   return math.deg(math.acos(math.clamp(b.heading:Dot(-Vector3.zAxis),-1,1))),table.concat(did," ")
  end
  local before,path=fly("regular",nil)
  for _,taken in {0,5,15} do local _,same=fly("regular",taken);assert(same==path,"a regular room") end
  local _,same=fly("rookie",15);assert(same==path,"15 takedowns: today's rookie")
  local gentle,middle=fly("rookie",0),(fly("rookie",5))
  assert(gentle>10 and gentle<middle*.95 and middle<before*.95,`{gentle} {middle} {before}`)
  near((fly("rookie",0,true)),(fly("regular",nil,true)),"away from a wall as hard as ever")
 end)
 test("shot at by a beginner it mostly flies on, but not always; its aim at them wanders more",function()
  local walls=Instance.new("Folder");walls.Parent=workspace;table.insert(made,walls)
  local function dodges(takedowns)
   local n=0
   for i=1,60 do
    local self,p,b,plane=BotView.pilot(walls,"rookie",made)
    b.random=Random.new(i);b.profile=table.clone(b.profile);b.profile.fight_back,b.profile.town_dive_chance=0,0
    local by=plane("by",BotView.HERE+Vector3.zAxis*200,-Vector3.zAxis);by.kind,by.takedowns="human",takedowns
    p.lastHitAt,p.lastHitBy=100,by;self:decide(p,b,100.1)
    if b.mode=="evade" then n+=1 end
    assert((b.nextEvade or 0)>100.1,"no roll again on the very next hit")
   end
   return n/60
  end
  assert(dodges(15)==1);local few,most=dodges(0),dodges(5)
  assert(few>.05 and few<.45 and most>few and most<.85,`{few} {most}`)
  local self,p,b,plane=BotView.pilot(walls,"rookie",made)
  local new=plane("new",BotView.HERE-Vector3.zAxis*200,-Vector3.zAxis);new.kind,new.takedowns=("human"),0
  b.target=new;self:steer(p,b,1/60,100);assert(b.wander==Rules.rows[1].aim_error)
  new.takedowns=15;self:steer(p,b,1/60,100);assert(b.wander==nil)
 end)
 test("a match made easier leaves the pilot rating alone; it still counts for everything else",function()
  local rows,sent={},{}
  for i=1,2 do rows[i]={controllerType="human",completion=true,userId=i,key=tostring(i),actorId=tostring(i),present=true,kills=6,assists=0,deaths=0,rating=1000,
   rankFolds={{1000},{1000}},rankDeaths={},eased=i==1 or nil,damage=0,contribution=0,activeSeconds=125,targetPoints=0,zoneEvents=0,bestStreak=0,finalPaper=0,finalXP=0} end
  local runtime=setmetatable({engine={round={id="test",mode="FFA",result={participants=rows}}},settledRows={},finalRewards={},earnedTotals={}},Runtime)
  function runtime:reward(userId,_,input) if input.kind=="statistics" then sent[userId]=input end end
  runtime:queueSettlement()
  assert(sent[1].rating==nil and sent[1].deltas.eliminations==6 and sent[1].missions.folds==6)
  assert(sent[2].rating>0)
 end)
 for _,thing in made do thing:Destroy() end
 return result
end
return Spec
