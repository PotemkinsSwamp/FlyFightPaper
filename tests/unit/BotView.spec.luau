-- Bots see exactly what a player's camera shows from their plane (Alan 2026-12-22), with the camera's real numbers.
local Root=game.ReplicatedStorage.FlyFightPaper
local Server=game.ServerScriptService.FlyFightPaper
local Bots=require(Server.BotService)
local Combat=require(Server.CombatService)
local View=require(Root.Shared.ChaseView)
local Config=require(Root.Generated.Gameplay)
local catalog=require(Root.Shared.Catalog).new(require(Root.Generated.Catalog),Config)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}

local HERE=Vector3.new(20000,300,0) -- far from the room: only this test's own walls
local SPEED=120

-- A bot at HERE flying toward -Z in empty air (walls: parts in `walls`), its brain as BotService:reset leaves it.
local function pilot(walls,tier,made)
 local cast=RaycastParams.new();cast.FilterType=Enum.RaycastFilterType.Include;cast.FilterDescendantsInstances={walls}
 local flight={cast=cast,pilots={},byId={},records={},updrafts={},boundsCF=CFrame.new(HERE.X,310,0),boundsSize=Vector3.new(2800,620,2200)}
 local combat=setmetatable({flight=flight,info={},enabled=true,trigger=function() end,enemy=function(_,a,b) return a~=b end,targetable=function() return true end},Combat)
 local routes={clear=function() return true end,runSpot=function(_,at,_,threat) return at+(at-threat).Unit*300 end,holeAhead=function() end,holeAt=function() end,
  passes=function() return false end,path=function(_,_,goal) return {goal} end,pick=function() return HERE+Vector3.new(0,0,-900) end,pickNear=function() return HERE+Vector3.new(0,0,-900) end}
 local self=setmetatable({flight=flight,combat=combat,routes=routes,brains={},mixed={},serial=0},Bots)
 local function plane(id,at,way)
  local model=Instance.new("Folder");table.insert(made,model)
  for name,value in {State="FLYING",Health=100,Lift=100} do model:SetAttribute(name,value) end
  local p={id=id,name=id,seat=1,tier=tier,kind="bot",model=model,home=CFrame.new(),fanInside={},loadout={weapon_mounts={"pellet"}},drive={VectorVelocity=way*SPEED},orientation={},
   stats={speed=SPEED,turn=80,yaw=80,pitch=80,lift=100,health=100},body={Position=at,CFrame=CFrame.lookAlong(at,way),AssemblyLinearVelocity=way*SPEED,Size=Vector3.new(4,2,8)}}
  flight.pilots[id],flight.byId[id],combat.info[id]=p,p,{mounts={{group=1,weapon=catalog:get("pellet")}}}
  return p
 end
 local p=plane("bot",HERE,-Vector3.zAxis)
 self:reset(p)
 local b=self.brains.bot;b.mode,b.nextDecision="patrol",0;b.quirks={}
 return self,p,b,plane
end

Spec.pilot,Spec.HERE=pilot,HERE -- (Beginner.spec)
function Spec.run()
 local result,test=Suite.new()
 local walls=Instance.new("Folder");walls.Name="BotViewWalls";walls.Parent=workspace
 local made={}
 local function wall(at,size) local w=Instance.new("Part");w.Anchored,w.Position,w.Size,w.Parent=true,at,size,walls;return w end

 test("the picture is a player's: 72 degrees tall, 52 to each side, a little round the plane and none behind it",function()
  local self,p,b,plane=pilot(walls,"ace",made)
  local other=plane("other",HERE,-Vector3.zAxis)
  local function sees(right,up,ahead) other.body.Position=HERE+Vector3.new(right,up,-ahead);return self:sees(p,other) end
  local function around(degrees,far) local a=math.rad(degrees);return sees(math.sin(a)*far,0,math.cos(a)*far) end
  assert(View.fov==72 and View.distance==24 and View.height==6 and View.ahead==60 and View.calm==1.35,"the camera's numbers moved: check these places again")
  assert(sees(0,0,850) and not sees(0,0,950),"straight ahead, up to how far they look")
  assert(around(48,850) and around(-48,850) and not around(56,850) and not around(-56,850),"the picture's sides (bots saw to 60)")
  local function high(degrees,far) local a=math.rad(degrees);return sees(0,math.sin(a)*far,math.cos(a)*far) end
  assert(high(30,850) and not high(36,850),"its top")
  assert(high(-38,850) and not high(-43,850),"its bottom, further than its top: it is tipped down")
  assert(sees(35,0,0) and sees(-35,0,0) and not sees(70,0,0),"beside the plane, close by")
  assert(sees(0,0,-12) and not sees(0,0,-60) and not sees(0,0,-400) and not sees(200,0,-200),"behind: only what is in front of the camera")
 end)
 test("it looks where it steers, as a player's camera follows the mouse, and wider when faster than cruise",function()
  local self,p,b,plane=pilot(walls,"ace",made)
  local other=plane("other",HERE+Vector3.new(400,0,0),-Vector3.zAxis)
  assert(not self:sees(p,other),"straight to the right")
  b.look,b.eye=CFrame.Angles(0,-math.rad(60),0).LookVector,nil
  assert(self:sees(p,other),"steering to the right")
  b.look,b.eye=nil,nil;local a=math.rad(56);other.body.Position=HERE+Vector3.new(math.sin(a),0,-math.cos(a))*800
  assert(not self:sees(p,other));p.body.AssemblyLinearVelocity*=1.4;b.eye=nil
  assert(self:sees(p,other) and b.lens==View.fov+View.extraFov,"boosting")
 end)
 test("no wall is seen through, and a wall behind brings the camera in as it does a player's",function()
  local self,p,b,plane=pilot(walls,"ace",made)
  local other=plane("other",HERE+Vector3.new(0,0,-300),-Vector3.zAxis)
  local beside=plane("beside",HERE+Vector3.new(35,0,0),-Vector3.zAxis)
  assert(self:sees(p,other) and self:sees(p,beside))
  local between=wall(HERE+Vector3.new(0,0,-150),Vector3.new(80,80,4));b.eye=nil
  assert(not self:sees(p,other) and self:sees(p,beside),"a wall ahead")
  between:Destroy()
  local back=wall(HERE+Vector3.new(0,0,14),Vector3.new(200,200,4));b.eye=nil
  assert(self:sees(p,other) and not self:sees(p,beside),"its back to a wall")
  back:Destroy()
 end)
 -- The rule itself: fly the whole brain twice, the other plane in two places the bot can't see. Nothing it does may differ.
 local function fly(tier,at,setup)
  local self,p,b,plane=pilot(walls,tier,made)
  local other=plane("other",at,(HERE-at).Unit) -- coming straight at it
  setup(self,p,b,other)
  local did={}
  self.combat.trigger=function(_,_,group,down,aim) table.insert(did,`{group}{down}{aim}`) end
  for i=1,12 do
   b.eye=nil
   if i%6==1 then self:decide(p,b,100+i/60) end
   self:steer(p,b,1/60,100+i/60)
   table.insert(did,`{b.mode} {b.goal} {b.heading} {b.target and b.target.id} {p.drive.VectorVelocity} {p.brakeHeld} {p.boostHeld}`)
  end
  return table.concat(did,"\n")
 end
 local function hunting(mode) return function(self,p,b,other)
  b.target,b.mode,b.pursueUntil,b.nextDecision=other,mode,1000,1000
  b.lastSeen,b.lastKnown,b.lastVelocity=99.9,HERE+Vector3.new(60,0,-200),Vector3.new(0,0,-SPEED)
  b.samples={target=other,{at=99.7,position=b.lastKnown,velocity=b.lastVelocity}};b.view=b.samples[1]
  b.brakeAt,b.brakeFor,b.direct=80,other,true
 end end
 local cases={
  cruising=function() end,
  chasing=hunting("chase"),ramming=hunting("ram"),searching=hunting("search"),
  ["running from it"]=function(self,p,b,other)
   p.model:SetAttribute("Health",60)
   b.run={spot=HERE+Vector3.new(0,0,-300),by=other,threat=HERE+Vector3.new(0,0,200),untilAt=1000}
  end,
 }
 for name,setup in cases do for _,tier in {"rookie","regular","experienced","ace"} do
  test(`a {tier} {name} does nothing about a plane it can't see`,function()
   local one=fly(tier,HERE+Vector3.new(0,0,80),setup)
   assert(one==fly(tier,HERE+Vector3.new(90,-20,140),setup),"behind it")
   assert(one==fly(tier,HERE+Vector3.new(-300,0,60),setup),"off to the side")
   local hides=wall(HERE+Vector3.new(0,0,-60),Vector3.new(400,400,2));local hidden=fly(tier,HERE+Vector3.new(0,0,-90),setup)
   local same=hidden==fly(tier,HERE+Vector3.new(30,20,-250),setup);hides:Destroy()
   assert(same,"behind a wall")
  end)
 end end
 test("and it does act on one it sees",function()
  local setup=cases.cruising
  assert(fly("ace",HERE+Vector3.new(0,0,-150),setup)~=fly("ace",HERE+Vector3.new(0,0,80),setup))
  assert(fly("rookie",HERE+Vector3.new(20,0,-150),setup)~=fly("rookie",HERE+Vector3.new(-20,0,-150),setup))
 end)
 test("shot at from behind: it learns the place the shot came from, not where that plane goes next",function()
  local self,p,b,plane=pilot(walls,"ace",made)
  local other=plane("other",HERE+Vector3.new(100,0,200),-Vector3.zAxis)
  p.lastHitAt,p.lastHitBy,b.nextEvade=100,other,1000
  self:decide(p,b,100.1)
  local told=other.body.Position;other.body.Position=HERE+Vector3.new(-300,0,300)
  self:decide(p,b,100.5)
  assert(b.shotFrom.position==told and not b.target)
  b.nextEvade,b.profile=0,table.clone(b.profile);b.profile.fight_back=1
  self:decide(p,b,100.9)
  assert(b.target==other and b.lastKnown==told,"it turns to where it was shot from")
 end)
 test("shot at from behind for eight seconds, no skill of bot flies straight for long (Alan 2027-01-01)",function()
  for _,tier in {"rookie","regular","experienced","ace"} do
   local self,p,b,plane=pilot(walls,tier,made)
   local other=plane("other",HERE+Vector3.new(0,0,150),-Vector3.zAxis)
   local start=workspace:GetServerTimeNow();local still,longest=0,0
   for i=1,60*8 do
    local now=start+i/60;b.eye=nil
    if i%18==0 then p.lastHitAt,p.lastHitBy=now,other end
    if now>=b.nextDecision then b.nextDecision=now+b.reaction;self:decide(p,b,now) end
    local before=b.heading
    self:steer(p,b,1/60,now)
    local v=p.drive.VectorVelocity;p.body.AssemblyLinearVelocity=v;p.body.Position+=v/60;p.body.CFrame=CFrame.lookAlong(p.body.Position,b.heading)
    other.body.Position=p.body.Position-b.heading*150;other.body.CFrame=CFrame.lookAt(other.body.Position,p.body.Position)
    still=math.deg(before:Angle(b.heading))*60<p.stats.yaw*.15 and still+1/60 or 0;if i>120 then longest=math.max(longest,still) end
   end
   assert(longest<1.3,string.format("%s: straight for %.1f seconds",tier,longest))
  end
 end)
 test("it follows a plane up a vent only when its last look had it going in there",function()
  local self,p,b,plane=pilot(walls,"ace",made)
  local other=plane("other",HERE,Vector3.yAxis)
  local vent=require(Root.Shared.DuctRules).botRuns()[1].points[3];local ceiling=Config.world.height_studs
  p.body.Position=Vector3.new(vent.X,300,vent.Z);p.stats.lift=1000;p.model:SetAttribute("Lift",1000)
  b.profile=table.clone(b.profile);b.profile.duct_follow_chance=1
  local function follows(place,velocity,since)
   b.target,b.followFor,b.duct,b.lastSeen,b.lastKnown,b.lastVelocity=other,nil,nil,100-since,place,velocity
   return self:followDuct(p,b,100)
  end
  local under=Vector3.new(vent.X,ceiling-50,vent.Z)
  other.body.Position=vent
  assert(follows(under,Vector3.yAxis*100,1),"last seen climbing into the vent")
  assert(not follows(under,Vector3.yAxis*100,.2),"not there yet")
  assert(not follows(under,Vector3.xAxis*100,1),"it flew on level")
  assert(not follows(under+Vector3.new(300,0,0),Vector3.yAxis*100,1),"no vent there")
 end)
 test("Dev's Cardboard bots: every skill flies the Cardboard Gunship, and only while it is on",function()
  local was=Root:GetAttribute("DevCardboard")
  for _,tier in {"rookie","regular","experienced","ace"} do for k=1,3 do
   Root:SetAttribute("DevCardboard",true);local on=Bots.deal(tier,k)
   Root:SetAttribute("DevCardboard",nil);local off=Bots.deal(tier,k)
   Root:SetAttribute("DevCardboard",was)
   assert(on.body=="body_heavy" and catalog:validateLoadout(on,nil,50) and off.body==require(Root.Shared.BotBuilds).pick(tier,k).body,tier)
  end end
 end)
 test("film bots: the runner never fights and runs when a pilot is behind it; the pilot flies its line smoothly, warns it, then shoots to kill",function()
  Root:SetAttribute("DevFilm",true)
  local self,runner,rb,plane=pilot(walls,"experienced",made)
  local chaser=plane("chaser",HERE+Vector3.new(0,20,330),-Vector3.zAxis);chaser.seat,chaser.tier=3,"ace"
  self:reset(chaser);local cb=self.brains.chaser;cb.mode="patrol"
  assert(rb.film=="runner" and cb.film=="pilot")
  local turns=0;self.routes.runSpot=function(_,at) turns+=1;return Vector3.new(HERE.X+(turns%2==0 and 260 or -260),HERE.Y,at.Z-300) end
  local fired={};self.combat.trigger=function(_,p,_,down) if down then fired[p.id]=fired[p.id] or {};table.insert(fired[p.id],self.at) end end
  local start=workspace:GetServerTimeNow();local worst,least,most,ran=0,1e9,0,false
  for i=1,60*16 do
   local now=start+i/60;self.at=i/60
   for _,p in {runner,chaser} do
    local b=self.brains[p.id];b.eye=nil
    if now>=b.nextDecision then b.nextDecision=now+b.reaction;self:decide(p,b,now) end
    local before=p.body.CFrame.LookVector
    self:steer(p,b,1/60,now)
    local v=p.drive.VectorVelocity;p.body.AssemblyLinearVelocity=v;p.body.Position+=v/60;p.body.CFrame=CFrame.lookAlong(p.body.Position,v.Unit)
    if p==chaser and i>240 then worst=math.max(worst,math.deg(before:Angle(v.Unit))*60) end
   end
   ran=ran or rb.mode=="run"
   local gap=(runner.body.Position-chaser.body.Position).Magnitude
   if i>420 then least,most=math.min(least,gap),math.max(most,gap) end
  end
  Root:SetAttribute("DevFilm",nil)
  assert(ran and cb.target==runner and not rb.target and not fired.bot,"the runner runs")
  assert(least>40 and most<200,string.format("the gap was %.0f to %.0f",least,most))
  assert(worst<105,string.format("the pilot's sharpest turn: %.0f degrees a second",worst))
  local shots=fired.chaser or {};local first,late=false,false
  for _,t in shots do if t<4 then first=true end;if t>8 then late=true end;assert(t<4 or t>8,"it fired at "..t) end
  assert(first and late,"a warning burst, then the kill: "..#shots)
 end)
 walls:Destroy()
 for _,model in made do model:Destroy() end
 return result
end
return Spec
