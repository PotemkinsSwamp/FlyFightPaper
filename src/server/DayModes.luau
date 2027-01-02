-- The day's modes in the match (docs/systems/day-modes.md): the rules are the pure modules in shared/ (PaperGrabRules ...), this flies them.
-- One for the whole server: RoundRuntime begins, steps and ends it; FlightService, CombatService and BotService ask it (`day`).
local Players=game:GetService("Players")
local Http=game:GetService("HttpService")
local Root=game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local World=require(Root.Generated.Gameplay).world
local Match=require(Root.Shared.MatchRules)
local Lines=require(Root.Shared.Lines)
local BlimpFlight=require(script.Parent.BlimpFlight)
local Day={};Day.__index=Day
Day.RULES={GRAB=require(Root.Shared.PaperGrabRules),INK=require(Root.Shared.InkSpillRules),HOMEWORK=require(Root.Shared.HomeworkRules),
 GOLD=require(Root.Shared.GoldRushRules),LAST=require(Root.Shared.LastPlaneRules),BLIMP=require(Root.Shared.BlimpRules)}
local COLOUR={["team:1"]="red",["team:2"]="blue"}
local TEAM={red="team:1",blue="team:2"}
local MIDDLE=Vector3.new(0,165,0)
-- Where Last Plane Flying's light may end: round one of the two fans, so whoever is left has lift (Alan 2027-01-01).
local SPOTS={};for _,fan in World.fans do if fan.kind=="upward" then table.insert(SPOTS,{x=fan.center[1],z=fan.center[3]}) end end
local MARKS={"Inky","Strung","Homework","Gold","Outlined"} -- on the plane's model, for the screens

function Day.new(rounds)
 local self=setmetatable({rounds=rounds,flight=rounds.flight,combat=rounds.combat,held=0,known={}},Day)
 self.view=Instance.new("RemoteEvent");self.view.Name="DayView";self.view.Parent=Root
 rounds.flight.day=self;rounds.combat.day=self;rounds.bots.day=self
 require(script.Parent.WaitingBox).start(self)
 return self
end
-- The mode's clock: server time, less what the match has waited for lessons.
function Day:now() return workspace:GetServerTimeNow()-self.held end

function Day:begin(mode)
 self:stop()
 local Rules=Day.RULES[mode];if not Rules then return end
 local now,ids,teams=self:now(),{},{}
 for id,p in pairs(self.flight.byId) do if p.identity and not p.practice and not p.area then table.insert(ids,id);teams[id]=COLOUR[p.team];self.known[id]=true end end
 table.sort(ids)
 local late=mode=="BLIMP" and self.late and 300 or 0;self.late=nil -- (the Dev menu's "Blimp: the last 40 seconds")
 local options={now=now-late,random=Random.new(),ids=ids,teams=teams,room={x=World.width_studs,z=World.depth_studs},spots=SPOTS}
 if mode=="HOMEWORK" then options.middle,options.desks=self:open(MIDDLE),self:handIns() end
 if mode=="BLIMP" then options.skill=BlimpFlight.skill(self.flight,ids) end
 self.mode,self.rules,self.steppedAt=mode,Rules.new(options),nil
 if mode=="BLIMP" then self.blimp,self.left=BlimpFlight.new(self),{} end
 self.flight.oneLife=mode=="LAST"
end
function Day:stop()
 self.mode,self.rules,self.text,self.chase,self.over,self.steppedAt=nil,nil,nil,nil,nil,nil
 self.blimp,self.left,self.toldAt,self.toldKey=nil,nil,nil,nil
 self.known={};self.flight.oneLife,self.flight.noHeal=nil,nil;self:shut(nil)
 for _,p in pairs(self.flight.pilots) do self:clear(p) end
 self.view:FireAllClients(nil)
end
function Day:shut(on)
 if self.flight.desksShut==on then return end
 self.flight.desksShut=on;Root:SetAttribute("DesksShut",on) -- (the screens take the landing rings away: DeskPieces)
end
function Day:clear(p)
 -- Gold Rush's plane goes back: your own comes out again (without this the next match was flown in golden planes with no weapons).
 local own=p.dayLoadout and (p.player and self.flight.selectedLoadout and self.flight.selectedLoadout(p.player) or p.ownLoadout);p.ownLoadout=nil
 p.out,p.dayLoadout,p.dayStep,p.dayFactor,p.noBoost,p.dayLast,p.deskSince,p.dayTune,p.goldBoost,p.dashUntil,p.dashReady=nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil
 for _,name in MARKS do p.model:SetAttribute(name,nil) end
 if own then if p.model:GetAttribute("State")=="DESTROYED" then p.loadout=own else self.flight:refold(p,own) end end
end
-- The two free desks, one a team.
function Day:handIns()
 local desks=table.clone(self.flight.neutralDesks)
 table.sort(desks,function(a,b) return a.Position.X+a.Position.Z<b.Position.X+b.Position.Z end)
 return {red=desks[1].Position+Vector3.new(0,40,0),blue=desks[#desks].Position+Vector3.new(0,40,0)}
end
-- The nearest open air straight up from there.
local WAYS={Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis}
function Day:open(position)
 local params=OverlapParams.new();params.FilterDescendantsInstances={self.flight.room};params.FilterType=Enum.RaycastFilterType.Include
 local ray=RaycastParams.new();ray.FilterDescendantsInstances={self.flight.room};ray.FilterType=Enum.RaycastFilterType.Include
 local x,z=math.clamp(position.X,-World.width_studs/2+40,World.width_studs/2-40),math.clamp(position.Z,-World.depth_studs/2+40,World.depth_studs/2-40)
 for y=math.clamp(position.Y,40,World.height_studs-40),World.height_studs-40,20 do
  local at=Vector3.new(x,y,z)
  local shut=false
  for _,part in workspace:GetPartBoundsInRadius(at,14,params) do shut=shut or part.CanCollide end
  if not shut then -- (walls close by on all four sides: inside a hollow building)
   shut=true
   for _,way in WAYS do shut=shut and workspace:Raycast(at,way*90,ray)~=nil end
  end
  if not shut then return at end
 end
 return Vector3.new(x,World.height_studs-60,z)
end

-- A plane in the match, each life anew (RoundRuntime:bind).
function Day:enter(p)
 if not self.rules or self.over or p.practice or p.area then return end
 if not self.known[p.id] then
  self.known[p.id]=true;self.rules:enter(p.id,COLOUR[p.team],self:now());self.text=nil
  p.out=self.mode=="LAST" or nil -- (in with the next round)
 end
end
-- `how`: Lines.death's reason, on the victim.
function Day:down(victim,killer)
 if not self.rules or self.over or not self.known[victim.id] then return end
 local how=victim.how or {}
 local ram=how.kind=="ram"
 if self.mode=="GOLD" and ram and not killer and victim.rammedBy and self.rules:golden(victim.rammedBy.id) then
  killer=victim.rammedBy.nose and victim.rammedBy.id or nil -- (both golden planes go down: the nose that hit counts)
 end
 self.rules:down(victim.id,killer,self:now(),victim.body.Position,ram)
 if self.mode=="LAST" then victim.out=true end
end
function Day:hit(attacker,victim) if self.mode=="HOMEWORK" and not self.over then self.rules:hit(attacker.id,victim.id,self:now()) end end
-- May these two hurt each other? nil: as in every match.
function Day:enemies(a,b)
 if self.mode=="INK" then return self.rules:canHurt(a.id,b.id) end
 return nil
end
function Day:oneHit() return self.mode=="LAST" and self.rules:overtime(self:now()) end

function Day:step()
 local rules,engine=self.rules,self.rounds.engine
 if not rules or self.over then return end
 local server=workspace:GetServerTimeNow()
 if self.steppedAt and server-self.steppedAt>1 then self.held+=server-self.steppedAt-.1 end -- (a lesson held the match)
 local dt=self.steppedAt and math.min(server-self.steppedAt,.5) or 0
 self.steppedAt=server
 local now,planes=self:now(),{}
 for id in pairs(table.clone(self.known)) do
  local p=self.flight.byId[id]
  if not p then
   if self.left then self.left[id]=math.max(self.left[id] or 0,rules:paper(id)) end -- (BLIMP pays at the end: what they had stays theirs)
   self.known[id]=nil;rules:leave(id,now);continue
  end
  local at,flying=p.body.Position,p.model:GetAttribute("State")=="FLYING"
  local last=p.dayLast and p.dayLast.life==p.life and p.dayLast.flying and p.dayLast.at or at
  planes[id]={position=at,last=last,flying=flying,health=p.model:GetAttribute("Health")/p.stats.health}
  p.dayLast={at=at,life=p.life,flying=flying}
 end
 if self.mode=="HOMEWORK" then -- (not through the ducts with it: it stays under the ceiling)
  local id=rules:carrier();local plane=id and planes[id]
  if plane and plane.position.Y>World.height_studs then rules:down(id,nil,now,Vector3.new(plane.position.X,World.height_studs-60,plane.position.Z)) end
 end
 rules:tick(now,planes)
 for _,event in rules:take() do local act=self["on_"..event.kind];if act then act(self,event,now) end end
 if self["step"..self.mode] then self["step"..self.mode](self,planes,now,dt) end
 engine:dayPoints(rules:points(),rules.why);if rules.why then table.clear(rules.why) end
 if self.mode=="GRAB" then engine:dayTeams(rules.score.red,rules.score.blue) elseif self.mode=="HOMEWORK" then engine:dayTeams(rules.handed.red,rules.handed.blue) end
 local result=rules:result()
 if not result and engine.round and engine.now>=engine.round.endsAt-.5 then result={reason="time",winner=not Match.teams(self.mode) and rules:standing()[1] or nil} end
 if result then self.over=true;engine:dayOver({reason=result.reason,winner=result.winner,team=TEAM[result.team],paper=self.blimp and self:paper()},rules:standing()) end
 self:tell(now)
end
local function mark(p,name,value) if p and p.model:GetAttribute(name)~=value then p.model:SetAttribute(name,value) end end

-- Paper Grab
function Day:on_ball(event) local at=self:open(event.position);if at~=event.position then self.rules:place(event.ball,at) end end
function Day:stepGRAB(planes)
 self.chase={}
 local at={};for _,ball in self.rules.balls do at[ball.id]=ball.position end
 for ball,who in self.rules:chasers(planes) do
  for _,id in who do -- (the nearest of its balls)
   local old=self.chase[id]
   if not old or (at[ball]-planes[id].position).Magnitude<(old-planes[id].position).Magnitude then self.chase[id]=at[ball] end
  end
 end
 for id in self.known do mark(self.flight.byId[id],"Strung",self.rules.strung[id]>0 and self.rules.strung[id] or nil) end
end
-- Ink Spill
function Day:on_round() self.flight:setSafe(false) end
function Day:on_roundEnd() self.flight:setSafe(true) end
function Day:stepINK()
 local outlined=self.rules:snapshot(self:now()).outlined
 for id in self.known do
  local p,inky=self.flight.byId[id],self.rules:side(id)=="ink"
  if p and p.dayStep~=(inky and "ink" or nil) then
   if inky then
    local own=p.loadout
    self:fold(p,"ink",Day.RULES.INK.inkLoadout(own),{loadout=own,speed=self.rules.NUMBERS.ink_speed,health=self.rules.NUMBERS.ink_health})
   else self:fold(p,nil,nil) end
  end
  mark(p,"Inky",inky or nil)
  mark(p,"Outlined",table.find(outlined,id)~=nil or nil)
  self:outOfHangar(p)
 end
end
-- Another plane for this pilot while the mode says so (nil: their own again), folded there and then, in the air or at the desk; whole again.
-- On the way off or onto a desk: next step.
function Day:fold(p,step,loadout,tune)
 local state=p.model:GetAttribute("State")
 if state~="FLYING" and state~="DESTROYED" and not (state=="DESK" and not p.serviceBusy) then return end
 if loadout and not p.dayLoadout then p.ownLoadout=p.loadout end
 local own=not loadout and (p.player and self.flight.selectedLoadout and self.flight.selectedLoadout(p.player) or p.ownLoadout) or nil
 p.dayStep,p.dayLoadout,p.dayTune=step,loadout,tune
 if not loadout then p.ownLoadout=nil end
 if state=="DESTROYED" then p.loadout=loadout or own or p.loadout else self.flight:refold(p,loadout or own or p.loadout) end -- (down: it comes back in it)
end
-- Nobody sits a round out in the hangar: repaired, then out again (Alan 2027-01-01).
function Day:outOfHangar(p)
 if not p or not p.player then return end
 if p.model:GetAttribute("State")~="DESK" or self.rules.phase~="ROUND" then p.deskSince=nil;return end
 local now=self:now();p.deskSince=p.deskSince or now
 if not p.serviceBusy and now-p.deskSince>=self.rules.NUMBERS.desk_seconds then p.deskSince=nil;self.flight:launch(p) end
end
-- Homework Turn-In
function Day:on_dropped(event) if self.mode=="HOMEWORK" then self.rules:place(self:open(event.position)) end end
function Day:stepHOMEWORK()
 local carrier=self.rules:carrier()
 for id in self.known do
  local p,has=self.flight.byId[id],id==carrier
  if p then p.dayFactor,p.noBoost=has and self.rules:speed(p.stats.speed)/p.stats.speed or nil,has or nil;mark(p,"Homework",has or nil) end
 end
end
-- Gold Rush: whoever is on another step than their plane folds into the right one, in the air or at the desk, whole again.
function Day:stepGOLD()
 local points=self.rules:points()
 for id in self.known do
  local p=self.flight.byId[id];local gold=self.rules:golden(id);local step=gold and "gold" or points[id]
  if p and p.dayStep~=step then self:fold(p,step,self.rules:plane(id)) end
  if p then
   p.goldBoost=gold or nil
   if gold and p.model:GetAttribute("BoostMax")~=0 then p.model:SetAttribute("BoostMax",0);p.model:SetAttribute("Boost",0) end -- (no gauge: it never runs out)
  end
  mark(p,"Gold",gold or nil)
 end
end
-- Is this bot out to ram? After the bell they start one by one (12 to 36 s), so the people in the room get the first try.
local BELL_WAIT,BELL_EACH=12,2
function Day:rams(p)
 local rules=self.rules
 return self.mode=="GOLD" and rules~=nil and rules:golden(p.id) and (not rules.bell or self:now()>=rules.bellAt+BELL_WAIT+p.seat*BELL_EACH)
end
-- Last Plane Flying
function Day:on_fight()
 self.flight:setSafe(false)
 for id in self.known do
  local p=self.flight.byId[id]
  if p and not self.rules:waiting(id) then
   p.out=nil
   if p.model:GetAttribute("State")=="DESK" then p.serviceBusy=false;self.flight:launch(p) end
  end
 end
end
-- The last plane stands still in the air while every screen circles it (client LastShot).
function Day:on_shown(event)
 self.flight:setSafe(true)
 local p=event.id and self.flight.byId[event.id];if p then self.flight:freeze(p,true) end
end
Day["on_break"]=function(self)
 local rules=self.rules
 task.spawn(function()
  for id in pairs(table.clone(self.known)) do
   if self.rules~=rules or rules.phase~="BREAK" then return end
   local p=self.flight.byId[id];if p then self.flight:home(p);task.wait(.15) end
  end
 end)
end
function Day:stepLAST(planes,now,dt)
 local outlined=self.rules:outlined(now)
 self:shut(self.rules:shut(now) or nil)
 local hurt={}
 for id,plane in planes do local p=self.flight.byId[id];hurt[id]=p and p.model:GetAttribute("Health")<p.model:GetAttribute("MaxHealth")-.5 end
 for id in self.rules:mend(now,planes,hurt,function(x,z) return self:open(Vector3.new(x,140,z)) end) do
  local p=self.flight.byId[id];self.flight:patch(p,self.rules.NUMBERS.patch_heal)
  p.model:SetAttribute("Message",Lines.pick("patched"))
 end
 self.flight.noHeal=self.rules:overtime(now) or nil
 for id in pairs(table.clone(self.known)) do
  local p=self.flight.byId[id]
  if p then
   mark(p,"Outlined",outlined or nil)
   if self.flight.desksShut and p.model:GetAttribute("State")=="DESK" and not p.out then p.serviceBusy=false;self.flight:launch(p) end -- (out of the hangar with everybody)
   local loss=self.rules:dark(id,planes,now)
   if loss>0 then self.flight:damage(p,loss*dt*p.stats.health,"collision",true,{kind="dark"}) end
  end
 end
end
-- The cardboard blimp (BlimpFlight: its guns, its wind, what hits it)
function Day:stepBLIMP(planes,now,dt) self.blimp:step(planes,now,dt) end
-- Everybody's Paper for it. (Back after leaving: the better of the two.)
function Day:paper()
 local paper=table.clone(self.left)
 for id in self.known do paper[id]=math.max(paper[id] or 0,self.rules:paper(id)) end
 return paper
end

-- How much nearer this plane counts when a bot picks whom to go after, in studs: a long string of balls is worth a fight.
function Day:prize(other) return self.mode=="GRAB" and self.rules and (self.rules.strung[other.id] or 0)*150 or 0 end
-- What the mode has a bot do: { spot = where to }, { target = after whom }, { from = run from whom }, or nil: fight on. With `aim` it shoots at that place.
function Day:bot(p,position)
 local rules=self.rules
 if not rules or self.over or not self.known[p.id] then return nil end
 if self.blimp then return self.blimp:bot(p,position)
 elseif self.mode=="GRAB" then return self.chase and self.chase[p.id] and {spot=self.chase[p.id]}
 elseif self.mode=="HOMEWORK" then
  local role,goal=rules:role(p.id,self:planes())
  if role=="carry" or role=="grab" then return {spot=goal} end
  local other=goal and self.flight.byId[goal]
  if not other then return nil end
  if role=="hunt" then return {target=other} end
  return (other.body.Position-position).Magnitude>120 and {spot=other.body.Position} or nil -- (guards stay near, and fight whoever comes)
 elseif self.mode=="INK" and rules:side(p.id)=="clean" then
  local near,by=220,nil
  for _,id in rules:prey(p.id) do
   local other=self.flight.byId[id]
   if other and other.model:GetAttribute("State")=="FLYING" then local d=(other.body.Position-position).Magnitude;if d<near then near,by=d,other end end
  end
  return by and {from=by}
 elseif self.mode=="LAST" then
  -- One life: hurt and somebody near, it gets away first.
  if p.model:GetAttribute("Health")<p.stats.health*.65 then
   local near,by=400,nil
   for id in rules.flying do
    local other=id~=p.id and self.flight.byId[id];local d=other and (other.body.Position-position).Magnitude
    if d and d<near then near,by=d,other end
   end
   local patch=rules:patch(position)
   if patch and (not by or (patch-position).Magnitude<500) then return {spot=patch} end
   if by then return {from=by} end
  end
 end
 return nil
end
-- Where a bot must be whatever else it is at: Last Plane's light, before it gets dark there. nil: nowhere.
function Day:must(p,position)
 if self.mode~="LAST" or self.over or self.rules.phase~="FIGHT" or not self.rules.flying[p.id] then return nil end
 local t=self:now()-self.rules.startedAt
 local room=self.rules.room
 local light=Day.RULES.LAST.comingAt(t,self.rules.spot,room) or Day.RULES.LAST.lightAt(t,self.rules.spot,room)
 if light.radius==0 then return nil end
 local away=Vector2.new(position.X-light.x,position.Z-light.z).Magnitude
 return away>light.radius-math.min(120,light.radius*.35) and self:open(Vector3.new(light.x,200,light.z)) or nil
end
function Day:planes()
 local planes={}
 for id in self.known do local p=self.flight.byId[id];if p then planes[id]={position=p.body.Position,flying=p.model:GetAttribute("State")=="FLYING"} end end
 return planes
end

-- What the screens need (DayView), when it changed: the rules' own snapshot, its seconds left as server times.
local TIMES={left="endsAt",step="stepAt",bell_seconds="bellAt",back="backAt"}
function Day:tell(now)
 local view=self.rules:snapshot(now)
 local function times(list)
  for old,new in TIMES do
   if type(list[old])=="number" and not (self.mode=="LAST" and old=="left") then list[new]=math.round((now+self.held+list[old])*5)/5;list[old]=nil end
  end
 end
 times(view);for _,ball in view.balls or {} do times(ball) end
 if self.mode=="LAST" then view.light={x=self.rules.spot.x,z=self.rules.spot.z};view.startedAt=self.rules.startedAt+self.held;view.points=self.rules:points() end
 if self.mode=="GOLD" then view.points=self.rules:points() end
 if self.mode=="HOMEWORK" then view.at=view.state~="CARRIED" and view.at or nil;local desks=self.rules.desks;view.desks={red={desks.red.X,desks.red.Y,desks.red.Z},blue={desks.blue.X,desks.blue.Y,desks.blue.Z}} end
 if self.mode=="BLIMP" then
  -- Its numbers move with every hit: rounded, and told twice a second, but at once when a part comes off or a phase begins.
  local gone=0
  for part,share in view.health do view.health[part]=math.ceil(share*50)/50;if share<=0 then gone+=1 end end
  view.lost=math.round(view.lost*100)/100
  view.startedAt+=self.held;view.points=self.rules:points()
  local key=view.phase..gone..tostring(self.over)
  if self.text and key==self.toldKey and now-self.toldAt<.5 then return end
  self.toldKey,self.toldAt=key,now
 end
 view.mode,view.over=self.mode,self.over or nil
 local text=Http:JSONEncode(view)
 if text==self.text then return end
 self.text=text
 for _,player in Players:GetPlayers() do if not player:GetAttribute("Duel") then self.view:FireClient(player,view) end end -- (a duel sees none of it; told again when it ends: DuelService)
end
return Day
