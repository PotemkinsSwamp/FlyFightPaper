local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Players=game:GetService("Players")
local Root=RS.FlyFightPaper
local FlightRules=require(Root.Shared.FlightRules)
local CombatRules=require(Root.Shared.CombatRules)
local Builds=require(Root.Shared.BotBuilds)
local Roster=require(Root.Shared.BotRosterRules)
local Config=require(Root.Generated.Gameplay)
local Routes=require(Root.Shared.AirRoutes)
local Landing=require(Root.Shared.ServiceRules)
local testing=Landing.testing(Run:IsStudio(),game.GameId) -- the Dev menu's match tools work here
local DuctRules=require(Root.Shared.DuctRules)
local Course=require(Root.Shared.TrainingCourse)
local Tactics=require(Root.Shared.BotTactics)
local Rating=require(Root.Shared.PilotRating)
local Ranks=require(Root.Shared.Ranks)
local View=require(Root.Shared.ChaseView)
local InView=require(Root.Shared.InView)
local Beginner=require(Root.Shared.BeginnerRules)
local Duels=require(Root.Shared.DuelRules)
local Service={};Service.__index=Service
-- Combat Training's Pals (p.pal, set by RoundRuntime:lesson): they only fight while their player has been flying
-- for 2 seconds (Alan: smooth after a crash), so a player back from a crash isn't jumped on takeoff.
-- Pals are easy prey (Alan 2026-10-19: a Pal that turned back or chased you only made you both fly in circles;
-- 2026-10-21: still circled, "it needs to be pretty dumb when it's running"; 2026-10-29: on a phone a circling Pal is
-- very hard to hit, "they need to just fly in a square"): a Pal flies straight on its heading and turns 90 degrees
-- only when a wall or building is ahead, the same way each time if it can (so it flies a square between the
-- buildings), else the other way, else back. Never away from you.
-- Film bots (Root attribute DevFilm, Studio and FFP Test; Alan 2026-12-27: "bots that will help me make this gameplay footage"): one in three
-- is a pilot, the rest are runners. A runner never fights: once a pilot is behind it, it runs low through the town. The pilot flies the
-- very line the runner flew, so it never swerves, warns it with a burst, and shoots to kill when the chase has lasted long enough.
-- Both fly flat out and boost (Alan the same day, on the first replay: "way too slow"). A plane from DevBotBuilds is a pilot when its name starts with "pilot".
local FILM={studs=520,gap=80,runner=.95,warn=.7,least=8,most=10}
local function filming() return testing and Root:GetAttribute("DevFilm")==true end
local PAL_LOOK_STUDS=250 -- how far ahead a Pal checks for a wall before it turns
-- The Crash Course's planes in Fan Circle (`p.pal.mode`), flown on their own way (SmallMaps' `course`), not by the brain below:
-- "away": round the river side toward your hangar, `gap` studs ahead of you, hardly faster than you fly without boosting, but never let you onto it · "tail": right behind
-- you · "past": it flies past you, then on its way round.
function Service:palFly(p,b,dt)
 local pal,you=p.pal,self.flight.byId[p.foeOf];if not you then return end
 local at,yours=p.body.Position,you.body.Position
 local look,pace=you.body.CFrame.LookVector,you.stats.speed*(you.slow or 1)*pal.speed
 local ahead=(at-yours):Dot(look)
 local goal,speed
 if pal.mode=="tail" then
  goal=yours-look*pal.gap;speed=pace*math.clamp(1+(-pal.gap-ahead)/200,.5,1.6)
 elseif pal.mode=="past" then
  goal=yours+look*320+you.body.CFrame.RightVector*30;speed=pace*2.4
  if ahead>pal.gap or workspace:GetServerTimeNow()-pal.at>4 then
   local best=math.huge
   for i,point in pal.way do local far=(point-at).Magnitude;if (point-at):Dot(look)>0 and far>90 and far<best then best,pal.i=far,i end end
   pal.mode="away"
  end
 else
  if (pal.way[pal.i]-at).Magnitude<80 then pal.i+=1;if pal.i>#pal.way then pal.i=pal.again end end
  goal=pal.way[pal.i]
  local far=(at-yours).Magnitude
  speed=pace*(far<110 and 1.45 or far<pal.gap and 1.05 or math.clamp(1.05-(far-pal.gap)/400,.55,1.05))
 end
 local way=goal-at;way=way.Magnitude>1 and way.Unit or b.heading
 b.heading,b.bank,p.orientation.CFrame=FlightRules.autopilot(b.heading,b.bank or 0,way,p.stats.yaw,p.stats.pitch,dt)
 p.drive.VectorVelocity=p.drive.VectorVelocity:Lerp(b.heading*speed,1-math.exp(-Config.flight.velocity_response*dt))
 if pal.shoots then self:palAmbush(p,you,workspace:GetServerTimeNow()) end
end
local function wander(self,b,position,now)
 local heading=b.palHeading or b.heading*Vector3.new(1,0,1)
 heading=heading.Magnitude>.1 and heading.Unit or Vector3.zAxis
 local climb=Vector3.yAxis*math.clamp((Course.POINTS[2].Y-position.Y)*.3,-40,40) -- drift back toward the course's height
 if not self.routes:clear(position,position+heading*PAL_LOOK_STUDS+climb,25) then
  b.palSide=b.palSide or (b.random:NextNumber()<.5 and -1 or 1)
  for _,turn in {90*b.palSide,-90*b.palSide,180} do
   local turned=CFrame.Angles(0,math.rad(turn),0):VectorToWorldSpace(heading)
   if self.routes:clear(position,position+turned*PAL_LOOK_STUDS+climb,25) then
    heading=turned;if math.abs(turn)==90 then b.palSide=turn>0 and 1 or -1 end;break
   end
  end
 end
 b.palHeading=heading
 return position+heading*PAL_LOOK_STUDS+climb
end
-- Pals appear in the air, never out of a hangar (Alan 2026-10-19: "it's like the enemy's coming out of nowhere"):
-- 400-700 studs ahead of their player (within 40 degrees of the nose; Alan: not off to the side), in clear air inside
-- the room, hidden behind a building if one of those spots is, facing away so the player chases it. Only if nothing
-- ahead is clear: further round, then the course point furthest from you. The eraser Pal starts 800-1100 studs off,
-- any way round. The pellet Pal (step 8) instead starts behind you,
-- off to one side where you don't see it, 400-500 studs back in clear sight, flying away from you: you turn round and
-- see it running (Alan 2026-10-19/21; its "shots" are palAmbush's).
function Service:placePal(p)
 local victim=self.flight.byId[p.foeOf]
 if not victim or p.model:GetAttribute("State")~="DESK" then return end
 local from=victim.body.Position
 local b=self.brains[p.id]
 if p.pal.way then -- the Crash Course's: behind you, or on the first point of its way that isn't too near
  local look,pal=victim.body.CFrame.LookVector,p.pal
  local at,to=from-look*pal.gap,from
  if pal.mode~="tail" then
   while pal.i<#pal.way and (pal.way[pal.i]-from).Magnitude<300 do pal.i+=1 end
   at=pal.way[pal.i];pal.i=pal.i<#pal.way and pal.i+1 or pal.again;to=pal.way[pal.i]
  end
  p.body.CFrame=CFrame.lookAt(at,to);p.hasLaunched=true;self.flight:fly(p)
  local health=pal.eraserLast and 30 or 12;for _,key in {"OriginalHealth","MaxHealth","Health"} do p.model:SetAttribute(key,health) end -- (a good hit or two; a short burst of the new gun)
  if b then b.heading,b.bank,b.mode=p.body.CFrame.LookVector,0,"patrol" end
  return
 end
 local heading=victim.body.CFrame.LookVector*Vector3.new(1,0,1);heading=heading.Magnitude>.1 and heading.Unit or Vector3.zAxis
 local ball=Instance.new("Part");ball.Shape=Enum.PartType.Ball;ball.Anchored,ball.CanCollide,ball.CanTouch,ball.Transparency=true,false,false,1
 ball.Size=Vector3.one*80;ball.Parent=workspace
 local half=self.flight.boundsSize/2-Vector3.one*60
 local open,hidden
 local attack=p.pal.mode=="pellet"
 -- The eraser Pal starts far off, any way round (Alan 2026-10-29: flying in a corner, it appeared right in front of
 -- you and ruined the step): its erasers come at you from 300 studs anyway (palEraser).
 local far=p.pal.mode=="eraser"
 for _,turn in attack and {150,-150,130,-130,170,-170,110,-110} or far and {0,30,-30,60,-60,90,-90,120,-120,150,-150,180} or {0,20,-20,40,-40,70,-70,110,-110,180} do
  for _,range in attack and {450,500,400} or far and {1100,1000,900,800} or {600,500,700,400} do
   local at=from+CFrame.Angles(0,math.rad(turn),0):VectorToWorldSpace(heading)*range+Vector3.yAxis*20
   local inside=self.flight.boundsCF:PointToObjectSpace(at)
   ball.Position=at
   if math.abs(inside.X)<half.X and math.abs(inside.Y)<half.Y and math.abs(inside.Z)<half.Z and #workspace:GetPartsInPart(ball,self.flight.overlap)==0 then
    open=open or at
    local blocked=workspace:Raycast(from,at-from,self.flight.cast)
    -- `hidden` = the spot wanted: behind a building ahead, or (attacking) behind you with a clear shot
    if far or attack and not blocked or not attack and math.abs(turn)<=40 and blocked then hidden=at;break end
   end
  end
  if hidden or not attack and open and (turn==-40 or math.abs(turn)>40) then break end
 end
 ball:Destroy()
 -- Nothing clear: the course point furthest from you.
 local at=hidden or open
 if not at then
  at=Course.POINTS[1]
  for _,point in Course.POINTS do if (point-from).Magnitude>(at-from).Magnitude then at=point end end
 end
 local away=(at-from)*Vector3.new(1,0,1);away=away.Magnitude>1 and away.Unit or heading
 p.body.CFrame=CFrame.lookAt(at,at+away);p.hasLaunched=true;self.flight:fly(p)
 -- Half a normal plane's Health in lessons (Alan 2026-10-19: full Health made them frustrating).
 for _,key in {"OriginalHealth","MaxHealth","Health"} do p.model:SetAttribute(key,p.stats.health/2) end
 if b then b.mode,b.palHeading,b.palSide="launch",nil,nil end
end
-- The eraser Pal's erasers appear on their own 300 studs ahead of you, toward the Pal, already chasing you, one at a
-- time with 1.5 s between (Alan 2026-10-19: not waiting for the Pal to lock; ahead so you see it coming and dodge).
function Service:palEraser(p,victim,now)
 local info=self.combat.info[p.id]
 if info.activeErasers>0 then p.pal.nextEraserAt=now+1.5;return end
 if now<(p.pal.nextEraserAt or 0) then return end
 local mount;for _,m in ipairs(info.mounts) do if m.weapon.homing then mount=m end end
 if not mount then return end
 local from=victim.body.Position
 local toward=p.body.Position-from
 local heading=(toward:Dot(victim.body.CFrame.LookVector)>0 and toward or victim.body.CFrame.LookVector)*Vector3.new(1,0,1)
 heading=heading.Magnitude>.1 and heading.Unit or Vector3.zAxis
 for _,range in {300,200} do
  for _,turn in {0,20,-20,40,-40} do
   local at=from+CFrame.Angles(0,math.rad(turn),0):VectorToWorldSpace(heading)*range
   if not workspace:Raycast(from,at-from,self.flight.cast) then self.combat:launch(p,mount,now,victim,at);return end
  end
 end
end
function Service:palReady(p,now)
 local victim=self.flight.byId[p.foeOf]
 -- Not while the lesson's note holds you still either (Alan: an eraser came at a frozen plane), nor in the first
 -- second of a step, before its freeze has reached the server: unfreezing restarts the 2 seconds (fly sets launchAt).
 return victim and victim.model:GetAttribute("State")=="FLYING" and not victim.held and now-(victim.launchAt or 0)>2
  and now-(p.pal.at or 0)>1 and victim or nil
end
-- Step 8's ambush (Alan 2026-10-21/22): from the moment the note lets you go, pellets appear 70 studs from you on
-- the Pal's side, out of sight, and always hit, as if the Pal had fired them, until your Health is half; then it only
-- runs. Only while the Pal is out of your view (over 60 degrees off your nose), where you'd see they don't come from it.
function Service:palAmbush(p,victim,now)
 if victim.model:GetAttribute("Health")<=victim.stats.health*.5 then p.pal.shoots=nil;if p.pal.mode=="pellet" then p.pal.mode="circle" end;return end
 if victim.model:GetAttribute("State")~="FLYING" or victim.held or now-(victim.launchAt or 0)<.3 or now-(p.pal.at or 0)<1 then return end
 local frame=victim.body.CFrame
 local toward=(p.body.Position-frame.Position).Unit
 if now<(p.pal.nextShotAt or 0) or frame.LookVector:Dot(toward)>math.cos(math.rad(60)) then return end
 local mount;for _,m in ipairs(self.combat.info[p.id].mounts) do if not m.weapon.homing then mount=m end end
 if not mount then return end
 p.pal.nextShotAt=now+.12
 -- Closer in when a wall stands in the way (measured: 11 of 46 shots hit one from 70 studs).
 local offset=toward*70+frame.RightVector*math.random(-4,4)+frame.UpVector*2
 local wall=workspace:Raycast(frame.Position,offset,self.flight.cast)
 if wall then offset=offset.Unit*math.max(8,wall.Distance-4) end
 self.combat:launch(p,mount,now,victim,frame.Position+offset)
end
local MIXED_SKILLS={"regular","experienced","ace"} -- the dev menu's "High-level bots": Regular, Veteran, Ace
local SEE_STUDS=900 -- a bot notices no plane further off than this
local function aimError(direction,b,now)
 local drift=math.sin(now*.8+b.seed)*b.error*(b.wander or 1)
 return (CFrame.lookAt(Vector3.zero,direction)*CFrame.fromOrientation(drift*math.sin(now*.29+b.seed)*.4,drift,0)).LookVector
end
-- Maneuvers are flown, not aimed at: each segment holds a turn for `t` seconds. `roll` says which way the lift
-- pulls around the nose (0 right, 90 up, -90 down, 180 left), `pull` how hard (1 = full turn rate), `spin` rolls
-- the pull around the nose while turning (a barrel roll). Mirrored for left-hand versions.
local MOVES={
 break_turn={{t=2.2,roll=10,pull=1.1}},
 snake={{t=.9,roll=0,pull=1},{t=.9,roll=180,pull=1},{t=.9,roll=0,pull=1}},
 barrel_roll={{t=2.4,roll=0,pull=.75,spin=160}},
 split_s={{t=.8,roll=-75,pull=1.1},{t=1.4,roll=-10,pull=1.1},{t=.8,roll=90,pull=.8}},
 wingover={{t=1,roll=75,pull=1},{t=1.4,roll=15,pull=1.1}},
 flat_reverse={{t=2.4,roll=5,pull=1.1}},
 extend={{t=.7,roll=-12,pull=.55},{t=.8,roll=170,pull=.6},{t=.6,roll=15,pull=.55}}, -- (never ruler-straight: Alan 2027-01-01, "they start running away in a straight line")
 orbit={{t=5,roll=8,pull=.4}},
}
-- A habit is a share, 0 to 1: does it fly that way just now? Asked again every few seconds.
function Service:does(b,habit,now)
 b.habits=b.habits or {}
 local roll=b.habits[habit]
 if not roll or now>=roll.untilAt then roll={yes=b.random:NextNumber()<b.profile[habit],untilAt=now+b.random:NextNumber(4,9)};b.habits[habit]=roll end
 return roll.yes
end
-- A wall comes up: now and then a bot sees it late, like people do, and pulls up in the last moment or not at all (Alan 2027-01-01: real new
-- players crash all the time, bots never did). Asked once a wall; more often with a fight on its mind. Not where walls only bounce people
-- (beginner rooms), and seldom in a duel, where a crash hands somebody the round.
function Service:overlooks(p,b,near,speed,now)
 if p.pal or p.drill or b.film or b.duct or FlightRules.forgivingRoom() then return false end
 if now>=(b.wallUntil or 0) then
  local busy=b.mode=="chase" or b.mode=="evade" or b.mode=="extend" or b.mode=="ram"
  local chance=b.profile.late_at_walls*(busy and 1 or Config.bots.late_calm_share)*(p.duel and Config.bots.late_duel_share or 1)
  b.wallLate=b.random:NextNumber()<chance and b.random:NextNumber(Config.bots.late_seconds[1],Config.bots.late_seconds[2]) or nil
 end
 b.wallUntil=now+1
 return b.wallLate~=nil and near>speed*b.wallLate
end
function Service:pickMove(b,weights,position)
 local names={};for name in pairs(weights) do table.insert(names,name) end;table.sort(names)
 local top=self.flight.boundsSize.Y
 local total,pool=0,{}
 for _,name in ipairs(names) do
  local w=weights[name]
  -- Dive moves need room under the plane, climbing ones room above.
  if name=="split_s" and position.Y<230 or name=="wingover" and position.Y>top-180 then w=0 end
  if name=="split_s" and b.quirks.split_s then w*=4 end
  if w>0 then total+=w;table.insert(pool,{name,total}) end
 end
 local roll=b.random:NextNumber()*total
 for _,entry in ipairs(pool) do if roll<entry[2] then return entry[1] end end
 return "break_turn"
end
function Service:startMove(b,now,mode,names,side)
 local segments,length={},0
 for _,name in ipairs(names) do for _,segment in ipairs(MOVES[name]) do table.insert(segments,segment);length+=segment.t end end
 -- Variety: no two moves are flown quite alike.
 b.move={mode=mode,start=now,side=side,segments=segments,scale=b.random:NextNumber(.8,1.25),tilt=b.random:NextNumber(-20,20)}
 return now+length*b.move.scale
end
function Service:moveDirection(p,b,now,turn)
 local move=b.move
 local t=(now-move.start)/move.scale
 for _,s in ipairs(move.segments) do
  if t<s.t then
   local roll=math.rad(s.roll+move.tilt+(s.spin or 0)*t)
   if move.side<0 then roll=math.pi-roll end
   local look=b.heading
   local right=look:Cross(Vector3.yAxis);right=right.Magnitude>.01 and right.Unit or p.body.CFrame.RightVector
   local up=right:Cross(look)
   -- The autopilot turns at settle*angle for small angles, so this offset asks for exactly `pull` of full rate.
   local angle=math.min(math.rad(60),s.pull*b.profile.pull*math.rad(turn)/Config.flight.autopilot_settle_per_s*1.15)
   return look*math.cos(angle)+(right*math.cos(roll)+up*math.sin(roll))*math.sin(angle)
  end
  t-=s.t
 end
 b.move=nil
 return nil
end
function Service:weaponFor(p)
 local mounts=self.combat.info[p.id].mounts
 for _,mount in ipairs(mounts) do if mount.group==1 then return mount.weapon end end
 return mounts[1] and mounts[1].weapon or self.flight.catalog:get("pellet")
end
function Service.new(flight,combat)
 local self=setmetatable({flight=flight,combat=combat,routes=Routes.new(flight),brains={},serial=0,mixed={}},Service)
 flight.botRedeal=function(p) self:redeal(p) end
 task.spawn(function() self.routes:buildTown() end) -- the town's low ways and holes, a few ms a frame
 Players.PlayerAdded:Connect(function() self:fill() end);Players.PlayerRemoving:Connect(function() task.defer(function() self:fill() end) end)
 self:fill()
 Run.PreSimulation:Connect(function(dt)local start=os.clock();self:step(dt);self.lastWorkMs=(os.clock()-start)*1000 end)
 Service.active=self;return self
end
-- The room's average bot level (PilotRating, Alan 2026-12-08): every player in the server with a rating (RoundRuntime
-- puts it on the Player and keeps it current); bots don't count. Worked out fresh each time, so it follows players
-- joining, leaving and finishing matches. beginners: someone here is not out of beginner rooms yet.
function Service:room()
 local total,count,beginners=0,0,false
 for _,player in ipairs(Players:GetPlayers()) do
  local rating=player:GetAttribute("PilotRating")
  if type(rating)=="number" then total+=Rating.level(rating);count+=1 end
  if player:GetAttribute("PilotBeginner")==true then beginners=true end
 end
 return count>0 and total/count or 1,beginners
end
-- Studio: the room's level and its bots' skills, shown on the Dev menu's "Your bot level" row.
function Service:showMix()
 if not testing then return end
 local n={rookie=0,regular=0,experienced=0,ace=0}
 for _,p in pairs(self.flight.pilots) do if p.kind=="bot" and not p.foeOf and n[p.tier] then n[p.tier]+=1 end end
 Root:SetAttribute("DevBotMix",string.format("room %.1f: %d R, %d Reg, %d Vet, %d Ace",self:room(),n.rookie,n.regular,n.experienced,n.ace))
end
-- A bot's plane: one of its skill's builds. With Dev > Bots > "Cardboard bots" (Studio and FFP Test, Alan 2026-12-22: big
-- targets, to test ramming) every bot of any skill flies the Cardboard Tank, with no skin or trail over it (`plain`).
local function cardboard() return testing and Root:GetAttribute("DevCardboard")==true end
function Service.deal(tier,k)
 if cardboard() then
  for i,build in ipairs(Builds.TIERS.experienced) do if build.loadout.body=="body_heavy" then return Builds.pick("experienced",i) end end
 end
 return Builds.pick(tier,k)
end
-- A bot coming back after a fold takes a fresh skill from the room as it is now, with that skill's builds.
function Service:redeal(p)
 if p.foeOf or p.drill or p.pal or p.duel or self.mixed[p.id] or (Run:IsStudio() and workspace:GetAttribute("DevBotTier")) then return end
 local room,beginners=self:room()
 p.skill=Rating.botLevel(room,math.random(),beginners)
 local tier=Rating.tier(p.skill)
 if tier~=p.tier then
  p.tier=tier;p.loadout,p.loadoutName=Service.deal(tier,math.random(1,1000))
  local seed=tonumber(p.id:match("%d+$")) or #p.id
  p.level,p.prestige=Ranks.botLevel(tier,seed);p.rank=Ranks.botRank(tier,seed) -- its badge matches its new skill
 end
 task.defer(function() self:showMix() end)
end
function Service:fill()
 if self.flight.active==false or self.flight.tutorialRoom then return end
 local count,seats=0,12;for _,p in pairs(self.flight.pilots) do if not p.area then count+=1 end end
 -- Studio only, the dev menu's "Bots in the match" (Alan 2026-12-16): this many bots beside the players, not a full room.
 local devBots=testing and Root:GetAttribute("DevBots")
 if devBots then
  seats=devBots;for _,p in pairs(self.flight.pilots) do if p.kind~="bot" and not p.area then seats+=1 end end
  seats=math.min(12,seats)
 end
 -- The dev menu's "High-level bots" skips the roster rules: Regular, Veteran and Ace in turn, with every build.
 if self.flight.mixedBots then
  while count<seats do
   local k=self.mixedCount;self.mixedCount+=1
   local tier=MIXED_SKILLS[k%3+1];local loadout,build=Service.deal(tier,k//3+1)
   self.mixed["bot-mix:"..k]=k
   if not self.flight:add(nil,{id="bot-mix:"..k,name="Mix "..(k+1),tier=tier,loadout=loadout,loadoutName=build,tally=true,plain=cardboard()}) then break end
   count+=1
  end
  return
 end
 while count>seats do
  local victim;for _,p in pairs(self.flight.pilots) do if p.kind=="bot" and not p.foeOf then victim=p;break end end
  if not victim then break end
  self.flight:remove(victim,"vacancy");self.brains[victim.id]=nil;count-=1
 end
 local actors=self.flight:rosterActors()
 local eligibility=self.eligibility or "rookie"
 local room,beginners=self:room()
 local plan=assert(Roster.plan({eligibility=eligibility,serverClass=eligibility,seed=Config.world.seed,mode=self.mode or "FFA",config=Config,actors=actors,pendingHumanQueue={},botIdentitySerial=self.serial+1,roomLevel=room,beginners=beginners}))
 for _,row in ipairs(plan.botAdds) do
  if count>=seats then break end
  -- Studio only: workspace DevBotTier sets every bot's skill, for measuring matches (e.g. all veterans as stand-ins
  -- for real players, Alan 2026-11-08).
  -- "ace_mix" gives one Ace per three veterans (Alan 2026-11-08). Each tier works through its own builds in turn,
  -- from a random one each match, so Aces fly different builds (Alan: three Aces on one build is a bad test).
  self.serial=row.identitySerial
  local dev=Run:IsStudio() and workspace:GetAttribute("DevBotTier")
  local tier=dev or row.profileName
  if tier=="ace_mix" then tier=self.serial%4==1 and "ace" or "experienced" end
  local pick=self.serial
  if dev then
   self.devPicks=self.devPicks or {}
   self.devPicks[tier]=(self.devPicks[tier] or Random.new():NextInteger(0,#Builds.TIERS[tier]-1))+1
   pick=self.devPicks[tier]
  end
  local loadout,build=Service.deal(tier,pick)
  -- Studio only: DevBotBuilds (JSON, {name=,loadout=} each) hands the bots these planes in turn, so a weapon test can
  -- differ in the guns alone (tools/weapon_test.py).
  local test=dev and workspace:GetAttribute("DevBotBuilds")
  if test then test=game:GetService("HttpService"):JSONDecode(test);test=test[self.serial%#test+1];loadout,build=test.loadout,test.name end
  local p=self.flight:add(nil,{id=row.actorKey,name=row.displayName,tier=tier,skill=not dev and row.level or nil,loadout=loadout,loadoutName=build,tally=true,plain=cardboard()})
  if not p then break end
  count+=1
 end
 self:showMix()
end
-- The air a bot flies in: the classroom's, or a duel's small map with its own ways, walls and fans.
function Service:air(p)
 if p.area and p.area.air then return p.area.air end
 local flight=self.flight
 self.classroom=self.classroom or {routes=self.routes,updrafts=flight.updrafts,boundsCF=flight.boundsCF,boundsSize=flight.boundsSize}
 return self.classroom
end
-- ponytail: a grid of points through the whole map, no holes and no low street ways; those when bots must fly there like in the town.
local GRID,REACH={140,{70,140,215,300,390}},215
function Service:areaAir(area)
 local points,half={},area.boundsSize/2
 for x=-half.X+130,half.X-130,GRID[1] do for z=-half.Z+130,half.Z-130,GRID[1] do for _,y in GRID[2] do
  table.insert(points,area.boundsCF:PointToWorldSpace(Vector3.new(x,y-half.Y,z)))
 end end end
 local clock=os.clock()
 local routes=Routes.new({room=self.flight.towns,cast=self.flight.cast,points=points,reach=REACH,breathe=function() if os.clock()-clock>.003 then task.wait();clock=os.clock() end end})
 local up={};for _,fan in area.fans do if fan.upward then table.insert(up,fan) end end
 return {routes=routes,updrafts=up,boundsCF=area.boundsCF,boundsSize=area.boundsSize,small=true}
end
-- A duel's bot changes its level as the duel goes on (DuelRules.adapt).
function Service:setSkill(p,level)
 p.skill=level
 local b=self.brains[p.id];if not b then return end
 local profile,tier=Duels.skill(Config.bots.profiles,level,true)
 b.profile,b.tier=profile,tier
 local function middle(pair) return (pair[1]+pair[2])/2 end
 b.reaction,b.error,b.lag=middle(profile.reaction_seconds),math.rad(middle(profile.aim_error_deg)),middle(profile.hand_delay_seconds)
 p.steady=profile.trick_reliability*.5
end
function Service:reset(p)
 local random=Random.new(1709+p.seat*37+self.serial*101)
 local k=self.mixed[p.id]
 local tier=p.tier
 local profile=p.skill and Duels.skill(Config.bots.profiles,p.skill,p.duel~=nil) or Config.bots.profiles[tier]
 self.brains[p.id]={mode="launch",nextDecision=0,launchAt=workspace:GetServerTimeNow()+1+p.seat*.22,
  reaction=random:NextNumber(profile.reaction_seconds[1],profile.reaction_seconds[2]),error=math.rad(random:NextNumber(profile.aim_error_deg[1],profile.aim_error_deg[2])),
  seed=p.seat*2.37,random=random,route={},routeAt=0,avoidAt=0,lastCheck=workspace:GetServerTimeNow(),lastPosition=p.body.Position,
  goal=Vector3.new(p.home.Position.X*.5,210,p.home.Position.Z*.4),heading=p.body.CFrame.LookVector,bank=0,profile=profile}
 local b=self.brains[p.id]
 b.lag=random:NextNumber(profile.hand_delay_seconds[1],profile.hand_delay_seconds[2]);b.tier=tier
 -- The share of a gun's recoil it holds down (CombatService:launch): half its skill at tricks, so even an ace's third
 -- staple strays (Alan 2026-12-22: Staples too strong in bots' hands; they hit 35%, people 27%).
 p.steady=profile.trick_reliability*.5
 -- Varied ways (plan step 4): each bot its own small extra cost on every route leg (up to 30%, fixed for the bot) and a
 -- liking for low ways or high ones (lowBias: low legs cost up to 35% less, or more), so they don't all fly one path.
 b.lowBias,b.legSeed=random:NextNumber(-.35,.35),random:NextNumber(0,1000)
 b.legCost=function(from,to,cost)
  local a,c=self.routes.nodes[from],self.routes.nodes[to]
  local own=math.clamp(math.noise(from*.37+.11,to*.53+.07,b.legSeed)+.5,0,1)*.3
  return cost*(1+own)*((a.Y<100 and c.Y<100) and 1-b.lowBias or 1)
 end
 b.trick=Tactics.trick(p.loadout.weapon_mounts)
 local chosen=workspace:GetAttribute("DevBotBuilds") and string.find(p.loadoutName or "","^pilot")~=nil
 b.film=filming() and not p.foeOf and not p.pal and ((chosen or not workspace:GetAttribute("DevBotBuilds") and p.seat%3==0) and "pilot" or "runner") or nil
 if b.film then b.trick="none" end
 -- Personality is independent of skill. Quirks make bots feel like people: veterans get more and bolder ones,
 -- some rookies get one too.
 local names={"aggressive","cautious","opportunist","objective"}
 b.personality=names[random:NextInteger(1,#names)];b.style=Config.bots.personalities[b.personality]
 b.quirks={}
 local pool=table.clone(Config.bots.quirks)
 for _,chance in ipairs({Config.bots.quirk_chance[tier],Config.bots.second_quirk_chance[tier]}) do
  if random:NextNumber()<chance then b.quirks[table.remove(pool,random:NextInteger(1,#pool))]=true end
 end
 if k then
  b.personality=names[k%4+1];b.style=Config.bots.personalities[b.personality]
  local quirk=Config.bots.quirks[(k//3)%4+1];b.quirks=quirk and {[quirk]=true} or {}
 end
 if Run:IsStudio() then
  local list={};for quirk in pairs(b.quirks) do table.insert(list,quirk) end;table.sort(list)
  p.model:SetAttribute("BotStyle",tier.." "..b.personality.." "..b.trick..(#list>0 and ", "..table.concat(list,"+") or ""))
 end
end
-- Bots see what a player's camera would show from their plane (Alan 2026-12-22: "the same exact view as the players"; the
-- camera is ChaseView's): never through walls, behind them only what is close enough to be in the picture. EVERY use a
-- bot makes of another plane's place asks here first, or comes from what a player is told too: a hit or a near miss
-- (b.shotFrom, the red mark), or being locked on to (the red arrow). (A lesson's Pals are staged and are not held to it.)
function Service:sees(p,other)
 local at=other.body.Position
 if (at-p.body.Position).Magnitude>SEE_STUDS then return false end
 local b=self.brains[p.id]
 if not b.eye then -- (once a step: `step` clears it)
  local velocity=p.body.AssemblyLinearVelocity
  b.eye=View.behind(p.body.Position,b.look or p.body.CFrame.LookVector,velocity,self.flight.cast)
  b.lens=View.lens(velocity.Magnitude,p.stats.speed)
 end
 InView.look(b.eye,b.lens,View.screen)
 return InView.sees(at,0) and self.combat:visible(b.eye.Position,at)
end
-- Airspace Control (Alan 2026-10-14): every bot splits its time between the zone and hunting. Each stint it rolls
-- whether it plays the zone; skill sets how often (veterans nearly always, rookies now and then). Veterans also move
-- to the next zone during the warning. Returns the zone to play, or nil to hunt.
function Service:objectiveZone(b,now)
 if self.mode~="CONTROL" or not self.match then return nil end
 local zone,_,nextIndex,moveAt=self.match:_zone()
 if not zone then return nil end
 if now>=(b.stintUntil or 0) then
  local stint=Config.bots.objective_stint_seconds
  b.stintUntil=now+b.random:NextNumber(stint[1],stint[2])
  b.onObjective=b.random:NextNumber()<b.profile.objective_drive+b.style.objective_bonus
 end
 if not b.onObjective then return nil end
 -- Match deadlines use the round's own clock (it waits during a lesson), unlike the bot's other server-time decisions.
 if self:does(b,"objective_preposition",now) and moveAt-self.match:_clock()<=Config.rounds.control_warning_seconds then zone=Config.rounds.control_zones[nextIndex] end
 return zone
end
-- The ducts are for players (Alan 2026-11-08): a bot never takes them on its own, it only follows a plane it was
-- chasing up the vent it just went into (duct_follow_chance, one roll per target), along one of that vent's runs
-- (DuctRules.botRuns: up the vent, along the rooms, out another vent). Only with over half its Lift and enough to fly
-- the whole run (a dry plane sinks to the duct floor), never while holding a zone. Inside it never dodges. It knows the
-- plane went up there only from its last look: where that course meets the ceiling, and a vent being there.
function Service:followDuct(p,b,now)
 local target,position=b.target,p.body.Position
 if b.duct or b.followFor==target or not b.lastKnown or now-(b.lastSeen or 0)>3 then return false end
 local rise,climb=Config.world.height_studs-b.lastKnown.Y,b.lastVelocity.Y
 local t=rise<=0 and 0 or climb>1 and rise/climb or math.huge
 if t>now-b.lastSeen then return false end
 b.followFor=target
 if b.random:NextNumber()>=(b.profile.duct_follow_chance or 0) or position.Y>Config.world.height_studs
  or p.model:GetAttribute("Lift")<p.stats.lift*.5 or self.mode=="CONTROL" and b.onObjective then return false end
 -- The vent it went up (points[3] is the vent, in the duct about 80 studs over the ceiling).
 local vent,best=nil,170
 for _,run in ipairs(DuctRules.botRuns()) do
  local d=(run.points[3]-b.lastKnown-b.lastVelocity*t).Magnitude
  if d<best then vent,best=run.vent,d end
 end
 local runs,lift,speed={},p.model:GetAttribute("Lift"),p.stats.speed
 for _,run in ipairs(DuctRules.botRuns()) do
  local length,at=0,position
  for _,point in ipairs(run.points) do length+=(point-at).Magnitude;at=point end
  if run.vent==vent and lift>=length/speed*1.3+5 then table.insert(runs,run) end
 end
 if #runs==0 then return false end
 b.duct={points=runs[b.random:NextInteger(1,#runs)].points,i=1,untilAt=now+75};b.target=nil;b.move=nil
 return true
end
-- While playing the zone a bot only fights planes near it (leash = how far out, in zone radii).
-- What a bot knows of another plane's health, 0 to 1: what it looks like (Tactics.looks), never the number.
local function looks(other) return Tactics.looks(other.model:GetAttribute("Health")/other.stats.health) end
-- How much it thinks that is in health, before a ram: by how big the plane looks (slim, standard, heavy) and how damaged, and it can be wrong, the
-- more the worse the pilot (`misjudge`; one guess a plane until it looks different). It never knows the plane's own number (Alan 2027-01-01).
local ARCHETYPE={};for _,part in require(Root.Generated.Catalog).structures do ARCHETYPE[part.id]=part.archetype end
function Service:guess(b,other)
 local look=looks(other)
 b.guesses=b.guesses or {}
 local g=b.guesses[other.id]
 if not g or g.look~=look then g={look=look,off=b.random:NextNumber(-1,1)*b.profile.misjudge};b.guesses[other.id]=g end
 return Tactics.guess(ARCHETYPE[other.loadout and other.loadout.body],look,g.off)
end
-- A rammer goes for it now and then, not every time a plane looks weaker: one roll a target, again after 12 seconds.
function Service:wantsRam(p,b,now)
 local r=b.ramRoll
 if not r or r.who~=b.target or now-r.at>12 then r={who=b.target,at=now,yes=b.random:NextNumber()<.25+b.style.nerve*.5};b.ramRoll=r end
 return r.yes and p.model:GetAttribute("Health")>=self:guess(b,b.target)*Config.bots.ram_health_ratio[b.tier]
end
local function nearZone(position,zone,leash)
 local c=zone.center
 return math.abs(position.Y-c[2])<=zone.half_height+150 and (position.X-c[1])^2+(position.Z-c[3])^2<=(zone.radius*leash)^2
end
-- Spread out: each bot already chasing a plane makes it a worse pick, so bots don't all swarm one pilot. Damaged planes
-- are better picks (a fold to take), more so for better bots (steal_bonus) and opportunists.
-- What the day's mode wants of a bot (DayModes:bot): true if that decides where it flies now.
function Service:dayGoal(p,b,now,position)
 local wish=self.day and not p.area and not b.film and self.day:bot(p,position)
 b.dayAim=wish and wish.aim or nil -- (a spot to shoot at: the blimp's parts)
 if not wish then return false end
 if wish.from then
  if not (b.run and now<b.run.untilAt) then b.run={by=wish.from,threat=wish.from.body.Position,untilAt=now+4} end
  return false
 elseif wish.target and self:sees(p,wish.target) then
  if b.target~=wish.target then b.target=wish.target;b.pursueUntil=now+8 end
  b.lastSeen=now;b.lastKnown=wish.target.body.Position;b.lastVelocity=wish.target.body.AssemblyLinearVelocity
  return false
 end
 b.target=nil;b.mode="objective";b.goal=wish.spot or wish.target.body.Position
 return true
end
function Service:chooseTarget(p,b,now,zone)
 local chasers={}
 for id,other in pairs(self.brains) do if id~=p.id and other.target then chasers[other.target]=(chasers[other.target] or 0)+1 end end
 local best,target=math.huge,nil
 for _,other in pairs(self.flight.pilots) do
  if self.combat:enemy(p,other) and self.combat:targetable(other,now) and other.model:GetAttribute("State")=="FLYING" and self:sees(p,other)
   and (b.film~="pilot" or self.brains[other.id] and self.brains[other.id].film=="runner" and not chasers[other])
   and not (zone and not nearZone(other.body.Position,zone,b.profile.objective_leash)) then
   local delta=other.body.Position-p.body.Position
   local score=delta.Magnitude+(chasers[other] or 0)*300*b.style.crowd_penalty_factor+(1-p.body.CFrame.LookVector:Dot(delta.Unit))*150
    -(b.style.wounded_bonus+b.profile.steal_bonus)*(1-looks(other))-(self.day and self.day:prize(other) or 0)
   if score<best then best,target=score,other end
  end
 end
 if b.film=="runner" then target=nil end
 b.target=target;b.pursueUntil=now+(b.film and 40 or 0)+b.random:NextNumber(b.profile.pursuit_seconds[1],b.profile.pursuit_seconds[2])*b.style.pursuit_factor
end
-- The build's trick (Alan 2026-11-08; Tactics): each approach on a target rolls how well it's flown (brakeAt 0 = fumbled).
-- A Popper dart closes (boosting while far), brakes, blasts for DART_BLAST seconds, then boosts out past the target
-- and comes back round. Braking itself and the spitball-first trigger are in steer.
function Service:trickStep(p,b,now,delta)
 local gap=delta.Magnitude
 if b.extendUntil and now<b.extendUntil then return end
 if b.brakeFor~=b.target or gap>Tactics.REAPPROACH_STUDS then
  b.brakeFor,b.blastAt,b.spitSince=b.target,nil,nil
  b.brakeAt=Tactics.approach(b.profile,function(lo,hi) return b.random:NextNumber(lo,hi) end)
 end
 if b.brakeAt<=0 or b.trick~="dart" then return end
 if not b.blastAt and gap<math.max(b.brakeAt,40)+15 then b.blastAt=now end
 if b.blastAt and now-b.blastAt>Tactics.DART_BLAST then
  b.brakeFor=nil
  local side=p.body.CFrame.LookVector:Cross(Vector3.yAxis):Dot(delta)>=0 and 1 or -1 -- toward the target: out past it
  b.extendUntil=self:startMove(b,now,"extend",{"extend",self:pickMove(b,b.profile.reverse_moves,p.body.Position)},side)
  b.dartOutUntil=b.extendUntil
 end
end
function Service:hesitate(b) return b.random:NextNumber(b.profile.hesitate_seconds[1],b.profile.hesitate_seconds[2]) end
-- It has come round: the one it fights back against is in its sights again, so the move is over and the guns come first.
function Service:turned(p,b,now,position,forward)
 if not b.avenge or not b.target or not self:sees(p,b.target) then return false end
 local to=b.target.body.Position-position
 if to.Magnitude<40 or forward:Dot(to.Unit)<.75 then return false end
 b.evadeUntil,b.move,b.stampUntil=now,nil,nil
 return true
end
-- One move of a defence. The one shooting close behind it (`toward`): with chance `overshoot` it stamps on the brake as it turns, so the
-- other flies past in front of its guns. Each next move goes the other way as often as the pilot is good (the scissors).
function Service:defend(p,b,now,toward,moves,side)
 if b.lastSide and now-(b.defendedAt or 0)<4 and b.random:NextNumber()<b.profile.overshoot then side=-b.lastSide end
 b.lastSide,b.defendedAt=side,now
 b.evadeUntil=self:startMove(b,now,"evade",{self:pickMove(b,moves,p.body.Position)},side)
 b.stampUntil=toward and toward.Magnitude<220 and b.random:NextNumber()<b.profile.overshoot and now+b.random:NextNumber(.7,1.3) or nil
end
-- In a beginner room a bot turns by who is chasing it (BeginnerRules): the nearest player with it in front of them. That is
-- the game going easier, not something the bot knows (sees, above): it never changes where the bot goes.
function Service:chasedBy(p)
 local near,by=Config.bots.beginner.chased_studs,nil
 for _,other in pairs(self.flight.pilots) do
  if other.takedowns and other.model:GetAttribute("State")=="FLYING" and self.combat:enemy(p,other) then
   local to=p.body.Position-other.body.Position
   if to.Magnitude<near and other.body.CFrame.LookVector:Dot(to.Unit)>math.cos(math.rad(Config.bots.beginner.chased_deg)) then near,by=to.Magnitude,other end
  end
 end
 return by and Beginner.row(by)
end
-- A film bot's turn (FILM above), before the brain picks its mode: no stunts, no dodging, no fighting back.
function Service:filmStep(p,b,now)
 b.nextEvade,b.lastEvadedHit=math.huge,math.huge
 b.evadeUntil,b.avenge,b.quirks=nil,nil,{}
 if b.film~="runner" then return end
 b.target=nil
 for id,other in pairs(self.brains) do
  local by=self.flight.byId[id]
  if other.film=="pilot" and other.target==p and by and (by.body.Position-p.body.Position).Magnitude<FILM.studs then
   b.run=b.run or {by=by,threat=by.body.Position};b.run.by=by;b.run.untilAt=now+6
  end
 end
end
-- Where a pilot steers in a chase: along the line its runner flew (noted ten times a second), a little ahead of itself. In the kill
-- (the chase has lasted `killAt` seconds, or the runner is hurt) with clear air between them it aims its guns instead. shoots: may it fire now.
function Service:filmChase(p,b,now,lead)
 local target,position=b.target,p.body.Position
 if b.filmed~=target then b.filmed,b.line,b.lineAt,b.near=target,{},0,nil;b.killAt=b.random:NextNumber(FILM.least,FILM.most) end
 local spot=target.body.Position
 if now-b.lineAt>.1 then b.lineAt=now;table.insert(b.line,spot) end
 local gap=(spot-position).Magnitude
 if gap<FILM.studs*.6 then b.near=b.near or now end
 local chased=b.near and now-b.near or 0
 local kill=chased>b.killAt and gap<260 and self.routes:clear(position,spot,6)
 b.shoots=kill or b.near~=nil and chased<FILM.warn
 -- The line behind it is done with: from the nearest point on, the first one a good turn ahead.
 local near,best=1,math.huge
 for i,at in b.line do local d=(at-position).Magnitude;if d<best then near,best=i,d end end
 for _=2,near do table.remove(b.line,1) end
 local goal=spot
 for _,at in b.line do if (at-position).Magnitude>75 then goal=at;break end end
 if best>140 then goal=nil end -- (not on its line yet: the brain's own way there)
 return kill and lead or goal,math.clamp(FILM.runner+(gap-FILM.gap)/260,FILM.runner*.8,1)
end
-- Priority state machine, run at the bot's reaction rate. Steering (every frame) adds the avoid override.
function Service:decide(p,b,now)
 local position=p.body.Position
 local forward=p.body.CFrame.LookVector
 b.chased=self:chasedBy(p)
 if b.film then self:filmStep(p,b,now) end
 local lift=p.model:GetAttribute("Lift")
 local nearestFan,fanDistance=nil,math.huge
 local air=self:air(p)
 for _,fan in ipairs(air.updrafts) do local d=(fan.Position-position).Magnitude;if d<fanDistance then nearestFan,fanDistance=fan,d end end
 local reserveNeeded=nearestFan and math.max(p.stats.lift*b.profile.seek_lift_at_fraction,math.min(p.stats.lift*.7,fanDistance/p.stats.speed*1.4+15)) or 0
 if now-b.lastCheck>2 then
  -- Truly stuck is slow too: a sharp plane can circle back to the same spot in 2 s at full speed.
  if (position-b.lastPosition).Magnitude<25 and p.body.AssemblyLinearVelocity.Magnitude<40 then b.recoverUntil=now+2;b.recoverGoal=position-forward*140+Vector3.new(0,65,0) end
  b.lastPosition=position;b.lastCheck=now
 end
 -- Shot at (a hit, or a shot passing close), it defends itself until the shots have stopped for shaken_seconds: move after move, with only
 -- hesitate_seconds between them (Alan 2027-01-01: one dodge and then straight on made every skill easy). Bots never read where an enemy is pointing (Alan's note 17): only shots tell them.
 -- The break is a flown maneuver (hard turn, snake, barrel roll, split-S, wingover).
 -- Bots get the same eraser warnings a player sees (Alan, 2026-10-13), but use them like pilots of their skill:
 -- each lock-on and each eraser gets one roll (eraser_notice, eraser_break), so even veterans miss some, and a
 -- break comes a little late (eraser_break_late_seconds). Whether a break escapes is down to the plane's own speed
 -- and turn: small agile planes shake erasers, heavy ones mostly don't.
 local model=p.model
 local incoming=now<(model:GetAttribute("EraserIncomingUntil") or 0) and (model:GetAttribute("EraserDistance") or math.huge)<Config.combat.eraser_break_studs
 local locking=now<(model:GetAttribute("IncomingLockUntil") or 0) or now<(model:GetAttribute("LockingUntil") or 0)
 if locking and not b.wasLocking then b.lockNoticed=b.random:NextNumber()<b.profile.eraser_notice end
 if incoming and not b.wasIncoming then
  local late=b.profile.eraser_break_late_seconds
  b.breakAt=b.random:NextNumber()<b.profile.eraser_break and now+b.random:NextNumber(late[1],late[2]) or math.huge
 end
 b.wasLocking,b.wasIncoming=locking,incoming
 locking=locking and b.lockNoticed
 if incoming and now>=b.breakAt and not (b.move and b.move.eraserBreak and now<(b.evadeUntil or 0)) then
  b.evadeUntil=self:startMove(b,now,"evade",{"break_turn"},b.random:NextNumber()<.5 and -1 or 1)
  b.move.eraserBreak=true
  b.nextEvade=b.evadeUntil+self:hesitate(b)
 elseif locking and not incoming and now>=(b.nextEvade or 0) then
  local side=b.random:NextNumber()<.5 and -1 or 1
  for _,other in pairs(self.flight.pilots) do
   if other.model:GetAttribute("LockTarget")==p.id and other.body then side=forward:Cross(Vector3.yAxis):Dot(other.body.Position-position)>=0 and 1 or -1 end
  end
  b.evadeUntil=self:startMove(b,now,"evade",{self:pickMove(b,b.profile.evade_moves,position)},side)
  b.nextEvade=b.evadeUntil+b.profile.evade_cooldown_seconds*b.style.evade_cooldown_factor
 end
 local shotAt=math.max(p.lastHitAt or 0,p.shotAtAt or 0)
 local attacker=(p.shotAtAt or 0)>(p.lastHitAt or 0) and p.shotAtBy or p.lastHitBy
 if b.run and now>=b.run.untilAt then b.run=nil end
 -- A shot says where the plane that fired it is at that moment (a player's red marker): a place to turn to or run from.
 if shotAt>(b.heardShot or 0) then
  b.heardShot=shotAt
  local from=attacker and attacker.body and {position=attacker.body.Position,velocity=attacker.body.AssemblyLinearVelocity}
  b.shotFrom=from
  if from and b.avenge and b.avenge.who==attacker then b.lastSeen,b.lastKnown,b.lastVelocity=now,from.position,from.velocity end
  if from and b.run and b.run.by==attacker then b.run.threat=from.position end
 end
 if now>=(b.nextEvade or 0) and now-shotAt<b.profile.shaken_seconds and (shotAt>(b.lastEvadedHit or 0) or not (attacker and Beginner.row(attacker))) then
  b.lastEvadedHit=shotAt
  -- Inside the ducts and on a street run it never dodges (a dodge among the buildings is a crash).
  if not b.duct and not b.run then
   -- Good pilots turn into the attacker (the shots show where from), forcing an overshoot; rookies pick at random.
   local side=b.random:NextNumber()<.5 and -1 or 1
   local from=b.shotFrom
   if from and b.random:NextNumber()<b.profile.read_attacker then
    side=forward:Cross(Vector3.yAxis):Dot(from.position-position)>=0 and 1 or -1
   end
   -- Run, fight or dodge (Tactics.onShot), rolled once per attacker (again after 20 s). A street run (plan step 5, Alan
   -- 2026-11-25; since 2026-12-12 only when hurt): town_dive_chance to drop to the low routes and run away from it for
   -- 10-15 s, through a hole if one comes up ahead. Fighting back (Alan 2026-12-12: "if you attack them, they just run
   -- away ... an above-average player will ... turn around ... and start attacking the plane that was attacking me"):
   -- fight_back to make the attacker its target for one hunt (b.avenge), reversing toward it if it is behind.
   local answer,spot="dodge",nil
   if from then
    local fresh=not (b.diveRoll and b.diveRoll.by==attacker and now-b.diveRoll.at<20)
    if fresh then b.diveRoll={by=attacker,at=now,fights=b.random:NextNumber()<b.profile.fight_back*(Beginner.row(attacker) and .3 or 1)} end
    answer=Tactics.onShot(model:GetAttribute("Health")/p.stats.health,Config.bots.run_below_health,fresh and b.random:NextNumber()<b.profile.town_dive_chance,b.diveRoll.fights)
    if answer=="run" then
     spot=air.routes:runSpot(position,forward,from.position)
     if not spot then answer=b.diveRoll.fights and "fight" or "dodge" end
    end
   end
   local easy=attacker and Beginner.row(attacker);b.easy=easy~=nil -- (a beginner's shots: it mostly just flies on)
   if easy and answer~="fight" and b.random:NextNumber()>=easy.dodge then b.evadeUntil=now
   elseif spot then b.run={spot=spot,by=attacker,threat=from.position,untilAt=now+b.random:NextNumber(10,15)};b.evadeUntil=now
   elseif answer=="fight" then
    b.target=attacker;b.pursueUntil=now+b.random:NextNumber(b.profile.pursuit_seconds[1],b.profile.pursuit_seconds[2])*b.style.pursuit_factor
    b.avenge={who=attacker,untilAt=b.pursueUntil}
    b.lastSeen,b.lastKnown,b.lastVelocity=now,from.position,from.velocity
    local toward=from.position-position
    if forward:Dot(toward.Unit)<0 then self:defend(p,b,now,toward,b.profile.reverse_moves,forward:Cross(Vector3.yAxis):Dot(toward)>=0 and 1 or -1) -- it is behind: come round toward it
    else b.evadeUntil=now end
   else self:defend(p,b,now,from and from.position-position,b.profile.evade_moves,side) end
   b.nextEvade=b.evadeUntil+(easy and b.profile.evade_cooldown_seconds*b.style.evade_cooldown_factor or self:hesitate(b))
  end
 end
 local kills=self.flight.records[p.id] and self.flight.records[p.id].kills or 0
 if kills>(b.kills or kills) and b.quirks.waggle then b.celebrateUntil=now+2;b.celebrateForward=forward end
 b.kills=kills
 if b.target and not (self.combat:targetable(b.target,now) and b.target.model:GetAttribute("State")=="FLYING") then b.target=nil end
 -- Fighting back lasts one hunt of that plane; it comes before holding the zone (a player shot at in the zone turns too).
 if b.avenge and (b.target~=b.avenge.who or now>=b.avenge.untilAt) then b.avenge=nil end
 local zone=self:objectiveZone(b,now)
 local seen=b.target and self:sees(p,b.target)
 if seen then b.lastSeen=now;b.lastKnown=b.target.body.Position;b.lastVelocity=b.target.body.AssemblyLinearVelocity end
 if zone and b.target and not b.avenge and not nearZone(b.lastKnown,zone,b.profile.objective_leash) then b.target,seen=nil,false end
 -- Give up a run that is taking too long or got stuck, but only before the vent: once inside, the only way is through.
 if b.duct and position.Y<Config.world.height_studs and (now>b.duct.untilAt or b.recoverUntil and now<b.recoverUntil) then b.duct=nil end
 if b.duct then
  -- In the ducts there is no room to dodge or turn for a fan: finish the run.
  b.mode=b.duct.hole and "hole" or "duct";b.target=nil;b.goal=b.duct.points[b.duct.i]
 elseif b.move and b.move.eraserBreak and now<(b.evadeUntil or 0) then
  -- Dodging an eraser comes before everything, even heading for a fan or a repair.
  b.mode="evade";b.goal=position+forward*200
 elseif p.waitingPad and not (lift<reserveNeeded) then
  b.mode="waiting";b.target=nil;b.goal=p.model:GetAttribute("HoldingPosition") or b.goal
  if not p.model:GetAttribute("DeskAvailable") and (b.goal-position).Magnitude<75 then b.goal+=p.home.RightVector*(p.seat%2==0 and 140 or -140) end
 elseif b.recoverUntil and now<b.recoverUntil then
  b.mode="unstuck";b.goal=b.recoverGoal
 elseif self.day and not p.area and not b.film and self.day:must(p,position) then
  b.mode="objective";b.target=nil;b.goal=self.day:must(p,position)
 elseif lift<reserveNeeded or b.mode=="fan" and lift<p.stats.lift*.45 or (model:GetAttribute("Spitballs") or 0)>=2 then
  -- (Two or more spitballs stuck: they soak through, so off to a fan to dry, like a player.)
  if p.waitingPad then self.flight:clearLandingQueue(p) end
  b.mode="fan";b.target=nil
  if nearestFan then
   b.goal=nearestFan.Position
   if p.fanInside[nearestFan.Name] then b.goal=nearestFan.Position+Vector3.new(nearestFan.Size.X/2+80,0,0) end
  end
 elseif not p.duel and not p.noBoost and not self.flight.desksShut and p.model:GetAttribute("Health")<p.stats.health*b.style.repair_at_fraction then -- (noBoost: it carries the homework, and its own desk would make it drop it)
  -- Land like a pilot: line up out in the room first, then fly straight down the runway through the ring.
  local ring=Landing.approach(p.home,Config.service);local rel=ring:PointToObjectSpace(position)
  local lined=rel.Z< -80 and math.abs(rel.X)<30 and math.abs(rel.Y)<40
  b.mode="repair";b.goal=lined and (ring*CFrame.new(0,-5,60)).Position or (ring*CFrame.new(0,10,-260)).Position;b.target=nil
 elseif b.run and now<b.run.untilAt then
  -- On a street run: low point after low point away from the attacker (where it last saw it or was shot from), through the
  -- first hole that comes up ahead (one a run), then back to the fight when the time is up.
  local run=b.run
  if run.by.body and run.by.model:GetAttribute("State")=="FLYING" and self:sees(p,run.by) then run.threat=run.by.body.Position end
  local hole=not run.holed and air.routes:holeAhead(position,forward,400)
  if hole and air.routes:clear(position,hole[1],18) then
   run.holed,run.spot=true,nil
   b.duct={points=hole,i=1,untilAt=now+8,hole=true};b.mode="hole";b.target=nil;b.goal=hole[1];b.move=nil
  else
   if not run.spot or (position-run.spot).Magnitude<100 then run.spot=air.routes:runSpot(position,forward,run.threat) end
   if not run.spot then b.run=nil end
   b.mode="run";b.target=nil;b.goal=run.spot or position+forward*200
  end
 elseif b.evadeUntil and now<b.evadeUntil and not self:turned(p,b,now,position,forward) then
  b.mode="evade";b.goal=position+forward*200
 elseif b.celebrateUntil and now<b.celebrateUntil then
  b.mode="celebrate";b.goal=position+forward*200
 elseif b.extendUntil and now<b.extendUntil then
  b.mode="extend";b.goal=position+forward*200+Vector3.new(0,25,0)
 elseif self:dayGoal(p,b,now,position,seen) then -- (the day's mode sends it somewhere)
 else
  if self.day and self.day.mode and b.target and not seen then seen=self:sees(p,b.target) end -- (one the mode just gave it)
  -- Keep chasing a hurt target a little longer; otherwise re-pick when the pursuit time runs out.
  if seen and now>(b.pursueUntil or 0) and looks(b.target)<1 then b.pursueUntil=now+4 end
  if (not seen or now>(b.pursueUntil or 0)) and not b.avenge then -- (fighting back: it turns to where the shots came from)
   local previous=b.target;self:chooseTarget(p,b,now,zone)
   if not b.target and previous and not zone and now-(b.lastSeen or 0)<5 then b.target=previous end
   seen=b.target and self:sees(p,b.target)
   if seen then b.lastSeen=now;b.lastKnown=b.target.body.Position;b.lastVelocity=b.target.body.AssemblyLinearVelocity end
  end
  -- Kill-stealing (Alan 2026-11-08): now and then (steal_notice a second) a bot notices a damaged plane in view and
  -- goes for its fold; how well it judges leaving its own target is skill (switch_judgment, Tactics.shouldSteal),
  -- rolled once per target so a good pilot doesn't still hop every few seconds. Only planes within STEAL_STUDS.
  if b.judgedFor~=b.target then b.judgedFor,b.judgedWell=b.target,b.random:NextNumber()<b.profile.switch_judgment end
  if not b.film and b.random:NextNumber()<b.profile.steal_notice*b.reaction then
   local best,health=nil,math.huge
   for _,other in pairs(self.flight.pilots) do
    if other~=b.target and self.combat:enemy(p,other) and self.combat:targetable(other,now) and other.model:GetAttribute("State")=="FLYING"
     and not (zone and not nearZone(other.body.Position,zone,b.profile.objective_leash)) then
     local share=looks(other)
     if share<health and (other.body.Position-position).Magnitude<Tactics.STEAL_STUDS and self:sees(p,other) then best,health=other,share end
    end
   end
   local current=seen and looks(b.target) or nil
   if best and Tactics.shouldSteal(current,health,b.judgedWell) then
    b.target,seen=best,true
    b.lastSeen=now;b.lastKnown=best.body.Position;b.lastVelocity=best.body.AssemblyLinearVelocity
    b.pursueUntil=now+b.random:NextNumber(b.profile.pursuit_seconds[1],b.profile.pursuit_seconds[2])*b.style.pursuit_factor
   end
  end
  if seen then
   b.mode="chase";b.goal=b.target.body.Position
   -- Rammers fly straight into a weaker plane on purpose: the plane with less health loses a ram.
   if b.film then b.move=nil elseif b.quirks.rammer and (b.target.body.Position-position).Magnitude<160 and self:wantsRam(p,b,now) then b.mode="ram"
   elseif self.day and self.day:rams(p) and (b.target.body.Position-position).Magnitude<300 then b.mode="ram" end -- (Gold Rush: a golden plane has no weapons, and its ram wins)
   if p.goldBoost and b.mode=="ram" and forward:Dot((b.target.body.Position-position).Unit)>.9 then self.flight:dash(p,now) end
   -- Overshot: the target slipped behind us at close range. Reverse back toward it at once (flat turn, wingover or split-S).
   local delta=b.target.body.Position-position
   if not b.film and delta.Magnitude<150 and forward:Dot(delta.Unit)<-.2 then
    local side=forward:Cross(Vector3.yAxis):Dot(delta)>=0 and 1 or -1
    b.extendUntil=self:startMove(b,now,"extend",{self:pickMove(b,b.profile.reverse_moves,position)},side)
   end
   self:trickStep(p,b,now,delta)
   -- The target takes a hole (plan step 3): one roll per hole and target (again after 10 s), hole_follow_chance to
   -- follow it through (a hole run, flown like a duct run); otherwise it goes round or over (routes skip that hole).
   local hole=air.routes:holeAt(b.target.body.Position,45)
   if hole and not b.film and not (b.holeRoll and b.holeRoll.hole==hole and b.holeRoll.who==b.target and now-b.holeRoll.at<10) then
    b.holeRoll={hole=hole,who=b.target,at=now,follow=b.random:NextNumber()<b.profile.hole_follow_chance}
    if b.holeRoll.follow then
     local near=(hole[1]-position).Magnitude<(hole[3]-position).Magnitude
     b.duct={points=near and {hole[1],hole[2],hole[3]} or {hole[3],hole[2],hole[1]},i=1,untilAt=now+8,hole=true}
     b.mode="hole";b.target=nil;b.goal=b.duct.points[1];b.move=nil
    end
   end
  elseif b.target and self:followDuct(p,b,now) then
   b.mode="duct";b.goal=b.duct.points[1]
  elseif (not zone or b.avenge) and b.target and b.lastKnown and now-(b.lastSeen or 0)<5 then
   b.mode="search";b.goal=b.lastKnown+b.lastVelocity*math.min(2,now-b.lastSeen)
   if (position-b.goal).Magnitude<90 then b.target=nil end
  elseif zone then
   -- Hold the zone: circle inside it, each bot at its own height so they don't stack up.
   local c,r=zone.center,zone.radius*b.profile.objective_orbit
   b.target=nil;b.mode="objective"
   -- Each bot at its own height through the zone's whole height (plan step 3), above the town's lamps and trees.
   local low=Config.world.town_routes.floor_studs+20
   local y=math.clamp(c[2]+math.sin(b.seed*3.1)*zone.half_height*.85,math.min(low,c[2]),c[2]+zone.half_height-20)
   b.goal=Vector3.new(c[1]+math.cos(now*.2+b.seed)*r,y,c[3]+math.sin(now*.2+b.seed)*r)
  else
   b.target=nil;b.mode="patrol"
   -- Lost a target low among the buildings (plan step 6): search at that height, at a low point near where it was last
   -- seen (once per loss).
   local lostLow=b.lastKnown and b.lastKnown.Y<100 and now-(b.lastSeen or 0)<12 and b.lostFor~=b.lastSeen
   if not b.patrol or (position-b.patrol).Magnitude<90 or lostLow then
    -- Sometimes circle for a look around before heading to the next spot.
    if b.patrol and not lostLow and b.random:NextNumber()<.35 then self:startMove(b,now,"patrol",{"orbit"},b.random:NextNumber()<.5 and -1 or 1) end
    if lostLow then b.lostFor=b.lastSeen end
    -- Low over the town patrol_low_chance of the time, a little more or less by the bot's liking (plan steps 4 and 6).
    b.patrol=lostLow and air.routes:pickNear(b.random,b.lastKnown,350)
     or air.routes:pick(b.random,b.random:NextNumber()<Config.bots.patrol_low_chance+b.lowBias*.5)
   end
   b.goal=b.patrol
  end
 end
 -- A Pal ignores the rest of the brain: it only runs, so it is easy to find and shoot.
 if p.pal then
  b.move=nil -- no stunts: the brain above sometimes starts an orbit or a break turn (Alan: "too many maneuvers")
  -- Every Pal just runs (wander). Step 8's "shots" come from palAmbush (steer); an eraser Pal's erasers come from
  -- ahead on their own (palEraser). Its hits can't fold you.
  b.target=nil;b.mode="patrol";b.goal=wander(self,b,position,now)
 end
 -- Stuck among the buildings (plan step 2): a wall scrape, or no nearer a still goal for 2 seconds, sends the bot up to
 -- open air, then it plans a new way. Goals that move (a chased plane, a zone circle) don't count as no progress.
 if b.mode~="duct" and b.mode~="hole" and not p.pal then
  local deflect=model:GetAttribute("DeflectUntil") or 0
  local away=(b.goal-position).Magnitude
  if not b.progress or (b.goal-b.progress.goal).Magnitude>60 or away<b.progress.best-15 then b.progress={goal=b.goal,best=away,at=now} end
  local scraped=deflect>(b.deflectSeen or 0)+.6
  if scraped then b.deflectSeen=deflect end
  -- (Circling within 150 studs of the goal is arriving, not stuck.)
  if b.mode~="unstuck" and (scraped or now-b.progress.at>2 and away>150 and (b.mode=="patrol" or b.mode=="search" or b.mode=="fan" or b.mode=="run")) then
   b.recoverUntil=now+1.5;b.recoverGoal=Vector3.new(position.X,math.min(position.Y+160,air.boundsSize.Y-90),position.Z)+forward*60
   b.mode="unstuck";b.goal=b.recoverGoal;b.progress=nil;b.routeAt=-math.huge
  end
 end
 -- Studio spectator camera (F10) shows each bot's intent.
 if Run:IsStudio() then p.model:SetAttribute("BotIntent",b.mode..(b.target and " -> "..b.target.name or "")) end
 if b.mode=="duct" or b.mode=="hole" then b.route={}
 elseif now-b.routeAt>1 then
  b.routeAt=now
  local skip=(b.mode=="chase" or b.mode=="search") and b.holeRoll and not b.holeRoll.follow and now-b.holeRoll.at<10 and b.holeRoll.hole or nil
  b.direct=air.routes:clear(position,b.goal,18) and not (skip and air.routes:passes(position,b.goal,skip,40))
  local cost=b.legCost
  if skip then local open=air.routes:without(skip);cost=function(from,to,c) c=open(from,to,c);return c and b.legCost(from,to,c) end end
  if b.direct then b.route={b.goal} else b.route=air.routes:path(position,b.goal,p.body.CFrame.LookVector,cost) end
 end
end
-- A player's plane it sees is on a course to hit this bot in `t` seconds: does it swerve? By both planes' health
-- and its own character (Tactics.breakOff), and only once it has had time to react, as a person needs. One approach
-- lasts until the course has been clear for 1.5 s; the next is rolled anew.
function Service:dodges(p,b,other,t,now)
 b.coming=b.coming or {}
 local c=b.coming[other.id]
 if not c or now-c.last>1.5 then c={since=now,roll=b.random:NextNumber()};b.coming[other.id]=c end
 c.last=now
 return now-c.since>=b.reaction and t<=Tactics.breakOff(Config.bots,b.profile,b.style.nerve,p.model:GetAttribute("Health"),self:guess(b,other),c.roll)
end
function Service:steer(p,b,dt,now)
 local position=p.body.Position
 local air=self:air(p)
 -- Following a waypoint is control work, not a reaction-time decision. Fast planes can pass
 -- through a small waypoint between brain ticks and otherwise circle it until Lift runs out.
 -- Bots fly a little slower and turn a little wider than players of the same build, so a chasing player can catch up.
 local nimble=b.profile.turn_factor*(b.chased and not b.avoid and not b.duct and b.chased.turn or 1)
 local turn=p.stats.turn*nimble
 local meets=b.target and Beginner.row(b.target);b.wander=meets and meets.aim_error
 local arrival=math.clamp(p.stats.speed/math.rad(turn)*1.25,45,100)
 while #b.route>1 and (position-b.route[1]).Magnitude<arrival and air.routes:clear(position,b.route[2],18) do table.remove(b.route,1) end
 local goal=b.route[1] or b.goal
 local duct=(b.mode=="duct" or b.mode=="hole") and b.duct
 if duct then
  -- Next point once close, or once past it along the way in (a room's middle: turn for the next duct).
  local target,before=duct.points[duct.i],duct.points[duct.i-1]
  if (position-target).Magnitude<(duct.hole and 40 or duct.i<=2 and 120 or 70) or before and (position-target):Dot(target-before)>0 then duct.i+=1 end
  if duct.i>#duct.points then b.duct=nil end
  goal=duct.points[math.min(duct.i,#duct.points)]
 end
 local lead=self:lead(p,b,now)
 -- Where its target is and is going by what it last saw, carried forward, like a pilot does; not where it really is.
 local spot,drift
 if lead then drift=b.view.velocity;spot=b.view.position+drift*(now-b.view.at) end
 if b.mode=="objective" and b.dayAim and b.direct and lead then goal=lead end
 if b.mode=="chase" and b.direct and lead then
  local delta=spot-position
  goal=(lead-position).Magnitude<450 and lead or spot
  -- Some slack between entering and leaving so the nose doesn't flick between the two aim points.
  b.lagging=delta.Magnitude<350 and b.heading:Dot(delta.Unit)<(b.lagging and .94 or .82)
  if b.lagging then
   -- Target well off the nose. Good pilots aim at its tail (lag pursuit) and turn with it, which is what
   -- makes two planes circle; rookies point straight at it and overshoot.
   goal=self:does(b,"lag_pursuit",now) and spot-drift*.4 or spot
   -- High yo-yo: closing too fast to make the turn, climb out of the circle and drop back onto the tail.
   if self:does(b,"yo_yo",now) and (p.body.AssemblyLinearVelocity-drift):Dot(delta.Unit)>40 then goal+=Vector3.yAxis*delta.Magnitude*.6 end
  end
 end
 if b.mode=="ram" and lead then goal=spot+drift*.3 end
 local pace=b.film=="runner" and FILM.runner or 1
 b.shoots=nil
 if b.film=="pilot" and b.mode=="chase" and b.target and b.target.body then
  local line;line,pace=self:filmChase(p,b,now,lead);b.onLine=line~=nil;goal=line or goal
 else b.onLine=nil end
 if b.mode=="celebrate" and b.celebrateForward then
  goal=position+(CFrame.lookAt(Vector3.zero,b.celebrateForward)*CFrame.fromOrientation(.25,math.sin((b.celebrateUntil-now)*math.pi*3)*.7,0)).LookVector*100
 end
 if b.move and b.move.mode~=b.mode then b.move=nil end
 -- Pushed up near the floor: over the town only just above its lamps and trees, so bots can fly down its streets.
 -- (flyHigh: a duel bot against somebody who crashes a lot stays up in the open, DuelService.)
 local town=Config.world.town_routes
 local floor=p.flyHigh or air.small and town.floor_studs or math.abs(position.X)<town.half_size[1] and math.abs(position.Z)<town.half_size[2] and town.floor_studs or 75
 local flown=b.move and self:moveDirection(p,b,now,turn)
 if flown then goal=position+flown*300
 elseif (b.mode=="patrol" or b.mode=="search") and not p.pal then
  -- People don't fly ruler lines: drift side to side and up and down while cruising (never down under the floor).
  goal+=(p.body.CFrame.RightVector*math.sin(now*.6+b.seed)*.45+Vector3.yAxis*math.sin(now*.37+b.seed*1.7)*.15)*(goal-position).Magnitude
  goal=Vector3.new(goal.X,math.max(goal.Y,floor+20),goal.Z)
 end
 -- Under fire nobody flies a ruler line, wherever they are going (the moves above are turns already).
 if not flown and not duct and not p.pal and not b.film and b.direct and now-(b.heardShot or -9)<b.profile.shaken_seconds and b.mode~="chase" and b.mode~="ram" and b.mode~="repair" and b.mode~="unstuck" then
  local swing=b.profile.weave*(b.easy and .5 or 1)*(goal-position).Magnitude
  goal+=(p.body.CFrame.RightVector*math.sin(now*3.4+b.seed)+Vector3.yAxis*math.sin(now*2.3+b.seed*1.7)*.5)*swing
 end
 local delta=goal-position
 local direction=delta.Magnitude>.1 and delta.Unit or p.body.CFrame.LookVector
 local localPos=air.boundsCF:PointToObjectSpace(position)
 local half=air.boundsSize*.5
 if not duct and (math.abs(localPos.X)>half.X-155 or math.abs(localPos.Z)>half.Z-155) then
  local inside=Vector3.new(-localPos.X,0,-localPos.Z)
  if inside.Magnitude>.1 then direction=(direction+inside.Unit*2).Unit end
 end
 if position.Y<floor and not (duct and duct.hole) then direction=(direction+Vector3.yAxis*1.8).Unit end
 -- The lower, the shallower a dive (step 3's crashes: bots diving at the low routes pulled up too late): from straight
 -- down 200 studs over the floor to about 12 degrees at it, so a bot coming down flattens out above the lamps.
 if direction.Y<0 and not (duct and duct.hole) then
  local most=math.clamp((position.Y-floor)/200,.2,1)
  local flat=Vector3.new(direction.X,0,direction.Z)
  if flat.Magnitude<.01 then flat=p.body.CFrame.LookVector*Vector3.new(1,0,1) end
  if -direction.Y>most and flat.Magnitude>.01 then direction=flat.Unit*math.sqrt(1-most*most)-Vector3.yAxis*most end
 end
 if position.Y>half.Y*2-80 and not duct then direction=(direction-Vector3.yAxis*1.8).Unit end
 -- Planes are hard to see coming head-on at 200+ studs/s closing, so look 1.5 s ahead: if another plane's
 -- closest approach would touch, swerve away from that point now, harder the sooner it comes. Only from one it sees.
 local velocity=p.body.AssemblyLinearVelocity
 for _,other in pairs(self.flight.pilots) do
  if other~=p and other.model:GetAttribute("State")=="FLYING" and not (b.mode=="ram" and other==b.target) then
   local offset=other.body.Position-position
   local closing=other.body.AssemblyLinearVelocity-velocity
   local t=closing:Dot(closing)>1 and math.clamp(-offset:Dot(closing)/closing:Dot(closing),0,1.5) or 0
   local miss=offset+closing*t
   local safe=(p.body.Size.Magnitude+other.body.Size.Magnitude)*.5+20
   -- (With the new ramming on, a player's plane only when a person would have; other bots, and everybody before it, always.)
   if miss.Magnitude<safe and offset.Magnitude<400 and self:sees(p,other) and (not (other.player and Root:GetAttribute("ScreenRams")=="on") or self:dodges(p,b,other,t,now)) then
    local away=miss.Magnitude>1 and -miss.Unit or p.body.CFrame.RightVector*(p.seat%2==0 and 1 or -1)
    direction=(direction+away*(1+3*(1-t/1.5))).Unit
   end
  end
 end
 -- Dev > Bots > "Bots fly straight" (Studio and FFP Test, Alan 2026-12-22: "I can't even test the collisions"): level, slower,
 -- never turning for a plane; only walls and the room's edges still turn them.
 local straight=testing and Root:GetAttribute("DevStraight")==true and not p.foeOf
 if straight and math.abs(localPos.X)<half.X-200 and math.abs(localPos.Z)<half.Z-200 then
  local ahead=p.body.CFrame.LookVector*Vector3.new(1,0,1)
  if ahead.Magnitude>.1 then direction=(ahead.Unit+Vector3.yAxis*math.clamp((330-position.Y)/300,-.3,.3)).Unit end
 end
 direction=FlightRules.limitPitch(direction)
 if now>=b.avoidAt then
  b.avoidAt=now+.1
  local forward=p.body.CFrame.LookVector
  local reach=duct and 70 or math.max(150,p.stats.speed*2.1)
  -- On a route through the town (plan step 2), only as far as the next point: the route's legs are known clear, and the
  -- long look-ahead swerves off a street that is clear along the route.
  if not duct and not b.direct and b.route[1] then reach=math.clamp((b.route[1]-position).Magnitude,60,reach) end
  local speed=math.max(p.stats.speed,p.body.AssemblyLinearVelocity.Magnitude)
  local radius=math.max(12,p.body.Size.Magnitude*.5)+3
  local function clearance(candidate)
   local at=position;local heading=forward;local distance=0
   local step=reach/speed/4
   for _=1,4 do
    heading=CombatRules.turnDirection(heading,candidate,math.rad(turn)*step)
    local travel=heading*speed*step
    local obstruction=workspace:Spherecast(at,radius,travel,self.flight.cast)
    local blimp=self.day and self.day.blimp and self.day.blimp:ahead(at,travel,radius,distance)
    if blimp and (not obstruction or blimp<obstruction.Distance) then return distance+blimp end
    if obstruction then return distance+obstruction.Distance end
    at+=travel;distance+=travel.Magnitude
   end
   return distance
  end
  if b.onLine then reach=70 end -- (the runner flew through here: only what is right at the nose)
  local near=math.min(clearance(direction),clearance(forward))
  local hit=near<reach-.1 and not self:overlooks(p,b,near,speed,now)
  b.avoid=nil
  if hit then
   -- Choose open air beside the obstacle. Turning into its normal can demand an impossible U-turn.
   local frame=CFrame.lookAt(Vector3.zero,forward)
   local best=-math.huge
   for _,yaw in ipairs({-85,-55,-30,0,30,55,85}) do
    for _,pitch in ipairs({-30,0,30}) do
     local candidate=FlightRules.limitPitch((frame*CFrame.fromOrientation(math.rad(pitch),math.rad(yaw),0)).LookVector)
     local room=clearance(candidate)
     local score=room/reach*4+candidate:Dot(direction)*.7+candidate:Dot(forward)*.25
     if score>best then best=score;b.avoid=candidate end
    end
   end
  end
 end
 if b.avoid then direction=b.avoid end
 -- Its camera turns to where it steers, as a player's does with the mouse, and no further ahead of the nose than theirs.
 local aim=FlightRules.turnDirection(b.heading,direction,math.rad(Config.flight.aim_lead_max_deg))
 local look=b.look or b.heading
 b.look=FlightRules.turnDirection(look,aim,math.acos(math.clamp(look:Dot(aim),-1,1))*(1-math.exp(-View.turn*dt)))
 -- Brake (Alan 2026-11-08): close behind a target it is catching, a bot brakes like a player to stay on its tail and
 -- keep firing: slower and a little tighter in turns while held, eased like the player's; FlightService burns its Lift
 -- twice as fast meanwhile. Where it starts braking is this approach's roll (trickStep): about 80 studs, exactly for an
 -- Ace, sloppier lower down, sometimes not at all.
 local gap=b.mode=="chase" and lead and spot-position or nil
 local braking=gap~=nil and not p.pal and not b.film and gap.Magnitude>1 and gap.Magnitude<(b.brakeAt or 0)
  and (p.body.AssemblyLinearVelocity-drift):Dot(gap.Unit)>0
  and (p.model:GetAttribute("Lift") or 0)>p.stats.lift*.25
 -- A wall inside the look-ahead among the buildings (plan step 2): it eases off the same way.
 braking=braking or b.avoid~=nil and position.Y<270 and not p.pal and (p.model:GetAttribute("Lift") or 0)>p.stats.lift*.25 and not b.film
 -- And as people do: a stamp on the brake in a turn, to let the one behind fly past (defend).
 braking=braking or b.mode=="evade" and now<(b.stampUntil or 0) and (p.model:GetAttribute("Lift") or 0)>p.stats.lift*.25 and not p.pal and not b.film
 p.brakeHeld=braking
 if p.model:GetAttribute("Braking")~=braking then p.model:SetAttribute("Braking",braking) end -- shown for measuring
 local ease=Config.flight.speed_ease_per_s*dt
 b.brakeShare=(b.brakeShare or 1)+math.clamp((braking and Config.flight.brake_speed_factor or 1)-(b.brakeShare or 1),-ease,ease)
 local tight,follow=1,Config.flight.velocity_response
 if braking then tight,follow=FlightRules.drift(p.drive.VectorVelocity.Magnitude,p.stats.speed,math.deg(b.heading:Angle(direction))) end -- (the same drift as a player's)
 -- Same autopilot as human pilots: the bot only chooses where to aim.
 local desired
 desired,b.bank,p.orientation.CFrame=FlightRules.autopilot(b.heading,b.bank,direction,p.stats.yaw*nimble*(p.pal and .8 or 1)*tight,p.stats.pitch*nimble*(p.pal and .8 or 1)*tight,dt)
 local bleed=FlightRules.turnSpeedFactor(b.heading,desired,dt,turn)
 b.heading=desired
 -- A Popper dart boosts in while far off and boosts out after its blast (trickStep), at any skill.
 p.boostHeld=(b.mode=="evade" or b.mode=="extend") and (self:does(b,"evade_boost",now) or now<(b.dartOutUntil or 0))
  or b.trick=="dart" and gap~=nil and gap.Magnitude>250 and (b.brakeAt or 0)>0
  or b.film=="runner" and b.mode=="run" or b.film=="pilot" and b.onLine==true and gap~=nil and gap.Magnitude>FILM.gap
 -- A Pal flies at `pal.speed` times its plane's own speed, not a bot's slower share (RoundRuntime:lesson), and
 -- slower while you're far from it (Alan 2026-10-21: chasing one took a minute): you close in, then it matches you,
 -- so you catch it by cutting inside its turns (Alan 2026-10-22: 70%/95% made it too easy, no chase).
 local foe=p.pal and self.flight.byId[p.foeOf]
 local catchUp=foe and (foe.body.Position-position).Magnitude>250 and .85 or 1
 -- Bots fly at their plane's full top speed like a player (Alan 2026-11-07); skill changes turning, not speed.
 local cruise,lift=p.stats.speed*(p.pal and p.pal.speed*catchUp or 1)*(p.model:GetAttribute("BoostSpeedFactor") or 1),p.model:GetAttribute("Lift")
 if p.model:GetAttribute("Boosting") then lift=math.max(lift,1) end -- boost flies along the nose even with no Lift
 local speed=cruise*bleed*b.brakeShare*(straight and .65 or 1)*pace
 b.glide=lift<=0 and FlightRules.glide(b.glide or b.momentum,desired,cruise,dt) or nil
 b.momentum=lift>0 and FlightRules.dive(b.momentum,desired,cruise,dt) or nil
 local velocity=FlightRules.velocity(desired,speed*(b.momentum or cruise)/cruise,lift,p.model:GetAttribute("Updraft") or 0,b.glide,cruise)
 if now<(p.model:GetAttribute("DeflectUntil") or 0) then local normal=p.model:GetAttribute("CollisionNormal") or Vector3.zero;velocity-=normal*math.min(0,velocity:Dot(normal));velocity+=normal*Config.flight.graze_slide_push_studs_s end
 p.drive.VectorVelocity=p.drive.VectorVelocity:Lerp(velocity,1-math.exp(-follow*dt))
 if lead and (lead-position).Magnitude>.1 then self.combat.info[p.id].aim=aimError((lead-position).Unit,b,now) end
 -- Triggers are hand work too: checked every frame against the live lead, not held between decisions. Like a player,
 -- a bot shoots whenever that gun's mark would show on its target (gunAim). Each gun aims at its own lead, like the player's
 -- per-gun marks: a fast and a slow gun need different leads.
 local look=p.body.CFrame.LookVector
 -- Spitball first (a Spitball build flying its trick): only the spitball until SPIT_WANT are stuck, then the other gun;
 -- both after SPIT_SECONDS of trying.
 local spitFirst=b.trick=="spitball" and (b.brakeAt or 0)>0 and b.target and now-(b.spitSince or now)<Tactics.SPIT_SECONDS
 local wantSpit=spitFirst and (b.target.model:GetAttribute("Spitballs") or 0)<Tactics.SPIT_WANT
 local foe=p.pal and p.pal.mode=="pellet" and self.flight.byId[p.foeOf]
 if foe then self:palAmbush(p,foe,now) end
 for group=1,2 do
  local semi,eraser,spit,gun=false,false,false,nil
  for _,mount in ipairs(self.combat.info[p.id].mounts) do if mount.group==group then
   eraser=eraser or mount.weapon.homing
   semi=semi or ((mount.weapon.fire_mode=="semiautomatic" or mount.weapon.fire_mode=="alternate" or mount.weapon.per_click) and not mount.weapon.homing)
   spit=spit or mount.weapon.id=="spitball"
   if not mount.weapon.homing then gun=gun or mount.weapon end
  end end
  local aim,aligned,range=self.combat.info[p.id].aim or look,false,nil
  if lead and gun then
   local marked,on,far=self:gunAim(p,b,now,gun)
   if marked then aim,aligned,range=marked,on,far end
  end
  if semi then self.combat:trigger(p,group,false,aim,range) end
  -- Bots are smart with erasers: they wait for a full lock. Guns and pencils need alignment.
  local fire=eraser and (p.model:GetAttribute("LockProgress") or 0)>=1 or not eraser and aligned and (not spitFirst or spit==wantSpit)
  if b.film and not b.shoots then fire=false end
  if fire and spitFirst and spit then b.spitSince=b.spitSince or now end
  if p.pal then
   -- A Pal's own guns never fire (step 8's shots are palAmbush's); one slow eraser at a time.
   local victim=self:palReady(p,now)
   fire=false
   if eraser and victim and p.pal.mode=="eraser" then self:palEraser(p,victim,now) end
  end
  self.combat:trigger(p,group,fire,aim,range)
 end
end
-- A gun's aim at its own lead, whether the nose is near enough to fire, and how far off it is; nil where a player would see no
-- mark for that gun (CombatRules.lead, Alan 2026-12-22), and then the bot holds its fire too.
-- The guns meet at the lead point, like a player's at their target's range (they met at 150 studs before
-- 2026-11-08, so wing guns missed wide further out and an Ace's better aim was wasted there).
function Service:gunAim(p,b,now,gun)
 local point,gets=self:leadWith(p,b,now,gun)
 local to=point-p.body.Position
 if not gets or to.Magnitude<=.1 then return nil end
 return aimError(to.Unit,b,now),p.body.CFrame.LookVector:Dot(to.Unit)>math.cos(math.rad(12)),to.Magnitude
end
-- Aim tracks the target every frame like a human's hand, but from what the bot saw `lag` seconds ago (a short
-- hand-eye delay, not the slower decision reaction), then solves where the shot and the target meet. The bot only
-- learns something new while it sees the target.
function Service:lead(p,b,now)
 if b.mode=="objective" and b.dayAim then -- (something as good as still)
  b.samples=nil;b.view={at=now,position=b.dayAim,velocity=Vector3.zero};b.turning=Vector3.zero
  return self:leadWith(p,b,now,self:weaponFor(p))
 end
 local target=b.target
 if not target or now-(b.lastSeen or 0)>=1.1 or target.model:GetAttribute("State")~="FLYING" then b.samples=nil;return nil end
 if not b.samples or b.samples.target~=target then b.samples={target=target} end
 local samples=b.samples
 if self:sees(p,target) then
  table.insert(samples,{at=now,position=target.body.Position,velocity=target.body.AssemblyLinearVelocity})
 end
 if #samples==0 then return nil end
 -- Keep a quarter second more than the hand-eye delay, so the bot also sees how the target is turning.
 local lag=b.lag
 while #samples>1 and samples[2].at<=now-lag-.25 do table.remove(samples,1) end
 local seen,old=samples[1],samples[1]
 for _,sample in ipairs(samples) do if sample.at<=now-lag then seen=sample else break end end
 b.view=seen
 b.turning=seen.at-old.at>.05 and (seen.velocity-old.velocity)/(seen.at-old.at) or Vector3.zero
 return self:leadWith(p,b,now,self:weaponFor(p))
end
-- Where a shot from `weapon` meets the target, from what lead() saw this frame (b.view, b.turning), and whether it gets there.
function Service:leadWith(p,b,now,weapon)
 local seen,turning=b.view,b.turning
 -- Skill sets lead accuracy: experts follow the whole turn, rookies lead short and shoot behind.
 local accuracy=b.profile.lead_accuracy
 local origin,age=p.body.Position,now-seen.at
 local predicted,off=seen.position,math.huge
 for _=1,10 do
  local flight=CombatRules.flightTime(weapon,(predicted-origin).Magnitude)
  local fly=math.min(2,flight==math.huge and weapon.lifetime or flight)
  local t=age+fly -- (the target also moved while the bot was reacting; its shot only falls while it flies)
  local was=predicted
  predicted=seen.position+(seen.velocity*t+turning*(.5*t*t)+Vector3.yAxis*(weapon.homing and 0 or (CombatRules.shotFall(weapon,fly))))*accuracy
  off=(predicted-was).Magnitude
  if off<.05 then break end
 end
 return predicted,off<2 and CombatRules.marked(weapon,(predicted-origin).Magnitude)
end
function Service:step(dt)
 if dt<=0 then return end -- a 0 s frame (Studio) makes speeds infinite: see FlightService:step
 if self.flight.mixedBots and self.mixedOn~=self.flight.mixedBots then self.mixedOn=self.flight.mixedBots;self.mixedCount=0;self:fill() end
 if self.flight.refillBots then self.flight.refillBots=nil;self:fill() end -- the "ace bots" Dev button
 local now=workspace:GetServerTimeNow()
 for id,b in pairs(self.brains) do
  local p=self.flight.byId[id]
  if not p then self.brains[id]=nil;continue end
  if self.enabled==false and not p.area then continue end
  local state=p.model:GetAttribute("State")
  if state=="DESK" and p.pal then self:placePal(p)
  elseif state=="DESK" and p.duel then -- (every plane of a duel starts at the same moment: DuelService)
  elseif state=="DESK" and now>=b.launchAt then
   if not p.serviceBusy then
    if p.model:GetAttribute("Health")<p.stats.health and self.flight.onService then self.flight.onService(p,"repair")
    else
     self.flight:launch(p);b.mode="launch"
    end
   end
  elseif state=="FLYING" and p.pal and p.pal.way then self:palFly(p,b,dt)
  elseif state=="FLYING" then
   -- Through the takeoff ring: start flying from wherever the scripted takeoff left the plane.
   b.eye=nil -- (where its camera is: worked out again when it next looks)
   if b.mode=="launch" then b.heading=p.body.CFrame.LookVector;b.look=nil;b.bank=0;b.route={};b.routeAt=-math.huge;b.avoid=nil;b.target=nil;b.duct=nil;b.run=nil;b.mode="patrol";b.nextDecision=0 end
   if now>=b.nextDecision then b.nextDecision=now+b.reaction;self:decide(p,b,now) end
   self:steer(p,b,dt,now)
  end
 end
end
return Service
