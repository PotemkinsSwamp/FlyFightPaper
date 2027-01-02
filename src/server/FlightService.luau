-- Native assemblies; human physics on their client, scripted pilots on the server.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local SS=game:GetService("ServerStorage")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local Physics=game:GetService("PhysicsService")
local Root=RS:WaitForChild("FlyFightPaper")
local Rules=require(Root.Shared.FlightRules)
local CombatRules=require(Root.Shared.CombatRules)
local Telemetry=require(script.Parent.Telemetry)
local RAM_NEAR_STUDS=60 -- centre to centre; even two of the biggest planes can't touch from further away
-- A pass between checks counts when the centres came this close in the last RAM_PASS_SECONDS (Rules.closestPass).
local RAM_PASS_STUDS,RAM_PASS_SECONDS=2.5,.1
local Upgrades=require(Root.Shared.PartUpgrades)
local Landing=require(Root.Shared.ServiceRules)
local Catalog=require(Root.Shared.Catalog)
local Lines=require(Root.Shared.Lines)
local Ranks=require(Root.Shared.Ranks)
-- For messages set every tick (scraping, waiting): keep the line already showing instead of picking a new one each tick.
local function say(p,set) if not Lines.is(set,p.model:GetAttribute("Message") or "") then p.model:SetAttribute("Message",Lines.pick(set)) end end
local Gameplay=require(Root.Generated.Gameplay)
local Desk=Gameplay.service
local AirHeal=Desk.air_heal
local Loadouts=require(Root.Shared.WeaponLoadouts)
local Aircraft=require(Root.Shared.Aircraft)
local Looks=require(Root.Shared.LooksRules)
local EconomyRules=require(Root.Shared.EconomyRules)
local FlightPayConfig=require(Root.Generated.Economy).flight_pay
local Roster=require(Root.Shared.BotRosterRules)
local HitShapes=require(script.Parent.HitShapes)
local SkinFit=require(Root.Shared.SkinFit)
local DuctRules=require(Root.Shared.DuctRules)
local MonorailRules=require(Root.Shared.MonorailRules)
local GoldRushRules=require(Root.Shared.GoldRushRules)
local Course=require(Root.Shared.TrainingCourse)
local SmallTown=require(script.Parent.SmallTown)
-- What a plane hit, for the match record: the whole toy or fitting ("tube-tower"), not the piece of it ("Body-Walls").
local GROUPS={DeskKids=true,["Fan Circle piece"]=true,CityToys=true,ClassroomDecor=true,Schoolyard=true,Ducts=true}
local function thing(part,room)
 local at=part
 while at.Parent and at.Parent~=room and at.Parent~=workspace and not GROUPS[at.Parent.Name] and at.Parent.Parent~=workspace:FindFirstChild("SmallTowns") do at=at.Parent end
 return at.Name:sub(1,40)
end
local Service={};Service.__index=Service

function Service.new()
 local self=setmetatable({},Service)
 self.room=workspace:FindFirstChild("Arena") or workspace:WaitForChild("GreyboxRoom")
 -- The room collides by what is drawn: every visible solid mesh in it has an exact collision shape, worked out once
 -- in Studio and saved in the place (tools/save_place.py keeps it through rebuilds), so the server builds none at start.
 local NativeAssets=require(Root.Shared.NativeAssets)
 NativeAssets.mark(self.room);NativeAssets.mark(Root:WaitForChild("Assets"))
 -- Menus first (docs/plan/LOAD-PLAN.md step 1): with streaming on, the room and the rug reach a player only once
 -- their menu pictures are in (sendTown), so the town's ~1,600 files don't queue in front of the menus. Once sent they
 -- never stream out (the phone's crash checks need every wall). 30 s fallback in case the client never asks.
 self.town={self.room,workspace:FindFirstChild("CityRug")}
 for _,model in self.town do model.ModelStreamingMode=Enum.ModelStreamingMode.PersistentPerPlayer end
 local rug=self.town[2];if rug then NativeAssets.mark(rug) end
 -- Each piece in about its real colour, so a phone shows colour, not grey, until its pictures arrive (Alan 2026-11-29);
 -- the pictures cover it once in (every colour map is opaque). Measured from the maps: config/town-colours.json.
 local colours=require(Root.Generated.TownColours).colours
 for _,model in self.town do for _,item in model:GetDescendants() do
  local hex=item:IsA("MeshPart") and colours[item.Name]
  if hex then item.Color=Color3.fromHex(hex) end
 end end
 -- Every town shape's id, so a client asks for the shapes the moment its menu is in, ahead of the town and its
 -- pictures (client/Loading; Alan's phone v1232: the shapes took 3.4 s of the 9.8, sharing the line with the pictures).
 local shapeIds,seenShape={},{}
 for _,model in self.town do for _,item in model:GetDescendants() do
  if item:IsA("MeshPart") and item.MeshId~="" and not seenShape[item.MeshId] then seenShape[item.MeshId]=true;table.insert(shapeIds,item.MeshId) end
 end end
 Root:SetAttribute("TownShapeIds",table.concat(shapeIds," "))
 Players.PlayerAdded:Connect(function(player) task.delay(30,function() self:sendTown(player) end) end)
 self.towns=Instance.new("Folder");self.towns.Name="SmallTowns";self.towns.Parent=workspace;self.areas={} -- the small maps (openArea)
 -- The avatars at the desks stand beside the room, not in it: Roblox keeps the whole room loaded as one model, and anything added, moved or
 -- taken out inside a model that size (26,000 pieces) froze the server about 120 ms, five times a kid (2026-12-30).
 self.kids=Instance.new("Folder");self.kids.Name="DeskKids";self.kids.Parent=workspace
 self.planes=Instance.new("Folder");self.planes.Name="Planes";self.planes.Parent=workspace
 self.template=SS:WaitForChild("Assets"):WaitForChild("PaperPlane")
 self.catalog=Catalog.new(require(Root.Generated.Catalog),Gameplay)
 self.pilots={};self.byId={};self.records={};self.seats={};self.padReservations={};self.landingQueues={};self.kept={};self.lifeSerial=0
 pcall(function() Physics:RegisterCollisionGroup("Planes") end)
 Physics:CollisionGroupSetCollidable("Planes","Planes",false)
 self.cast=RaycastParams.new();self.cast.FilterType=Enum.RaycastFilterType.Include;self.cast.FilterDescendantsInstances={self.room,self.towns,self.kids};self.cast.RespectCanCollide=true
 self.overlap=OverlapParams.new();self.overlap.FilterType=Enum.RaycastFilterType.Include;self.overlap.FilterDescendantsInstances={self.room,self.towns,self.kids};self.overlap.RespectCanCollide=true
 self.single=RaycastParams.new();self.single.FilterType=Enum.RaycastFilterType.Include
 self.other=OverlapParams.new();self.other.FilterType=Enum.RaycastFilterType.Include
 self.regions=OverlapParams.new();self.regions.FilterType=Enum.RaycastFilterType.Include;self.regions.FilterDescendantsInstances={self.planes}
 self.boundsCF,self.boundsSize=self.room:GetBoundingBox()
 if self.room.Name=="Arena" then self.boundsSize=Vector3.new(Gameplay.world.width_studs,Gameplay.world.height_studs,Gameplay.world.depth_studs);self.boundsCF=CFrame.new(0,Gameplay.world.height_studs/2,0) end
 -- The ducts above the ceiling are part of the room: planes may fly up to their roof (bots still use boundsSize).
 local ducts=Gameplay.world.ducts;self.headroom=self.room.Name=="Arena" and ducts.floor_y+ducts.height-Gameplay.world.height_studs or 0
 self.ductFans={};for _,spot in ipairs(ducts.fans.spots) do table.insert(self.ductFans,DuctRules.fanFrame(spot)) end
 -- Fan volumes come from config; the room's fan models are only their visuals.
 self.fans={};self.updrafts={}
 for _,fan in ipairs(Gameplay.world.fans) do
  local center,half,dir=fan.center,fan.halfsize,fan.direction
  local entry={Name=fan.id,upward=fan.kind=="upward",Position=Vector3.new(center[1],center[2],center[3]),Size=Vector3.new(half[1],half[2],half[3])*2,Direction=Vector3.new(dir[1],dir[2],dir[3]).Unit}
  table.insert(self.fans,entry);if entry.upward then table.insert(self.updrafts,entry) end
 end
 -- Speed power-ups at the fly-throughs: the server owns pick-up and respawn; clients spin the markers.
 local Pickups=Gameplay.world.speed_pickups
 self.pickups={};local pickupFolder=Instance.new("Model");pickupFolder.Name="SpeedPickups";pickupFolder.ModelStreamingMode=Enum.ModelStreamingMode.Persistent
 for i,spot in ipairs(Pickups.spots) do
  local marker=Instance.new("Part");marker.Name="SpeedPickup"..i;marker.Anchored=true;marker.CanCollide=false;marker.CanQuery=false;marker.CanTouch=false
  marker.Size=Vector3.new(table.unpack(spot.box));marker.Transparency=1;marker.Position=Vector3.new(table.unpack(spot.at));marker:SetAttribute("ReadyAt",0);marker.Parent=pickupFolder
  table.insert(self.pickups,marker)
 end
 pickupFolder.Parent=workspace
 self.desks={self.room.DeskSouth3}
 for _,side in ipairs({"South","North"}) do for i=1,6 do local desk=self.room["Desk"..side..i];if desk~=self.desks[1] then table.insert(self.desks,desk) end end end
 self.roomDesks=#self.desks -- (the small maps' own come after them)
 self.neutralDesks={}
 for _,part in ipairs(self.room:GetChildren()) do if part:IsA("BasePart") and part.Name:match("^NeutralDesk%d+$") then table.insert(self.neutralDesks,part) end end
 self.remote=Instance.new("RemoteEvent");self.remote.Name="FlightAction";self.remote.Parent=Root
 self.remote.OnServerEvent:Connect(function(player,action,value,cost)
  -- Phones, Settings "Faster gun on FIRE" (Alan 2026-12-14; CombatController sends it, in a match or not): the faster
  -- gun goes on group 1 (CombatService:fastFirst); a flying plane's triggers are rebuilt at once.
  if action=="fastFirst" then
   if type(value)=="boolean" and player:GetAttribute("FastFirst")~=value then
    player:SetAttribute("FastFirst",value)
    local p=self.pilots[player];if p and self.onRefold then self.onRefold(p) end
   end
   return
  end
  local p=self.pilots[player];if not p then return end
  if action=="boost" or action=="brake" then
   if type(value)=="boolean" then p[action.."Held"]=value end
   return
  end
  if action=="crashed" then self:crashed(p,value,cost);return end
  if action=="rammed" then self:rammed(p,value);return end
  -- The fold cam held while its player looks at a buy (FoldCam, Alan 2026-12-13: the mouse on its buttons, the buy note,
  -- Roblox's box, an unlock paper or a menu open), sent every half second: the desk waits a whole fold cam
  -- (fold_cam_seconds) past the last one, "the timer resets", with no cap (Alan 2026-12-13: a minute's cap brought the
  -- desk behind his Hangar; holding only keeps the holder out of the fight). A refold tap still brings it at once.
  -- (Before the throttle: it must not eat a refold tap.)
  if action=="foldHold" then
   if p.againFrom and not p.asked and p.model:GetAttribute("State")=="DESTROYED" then
    p.respawnAt=math.max(p.respawnAt,workspace:GetServerTimeNow()+Gameplay.combat.fold_cam_seconds)
   end
   return
  end
  -- Into the air, always at once (Alan 2026-12-23: "there isn't a lag or a wait"), so before the throttle: another word sent
  -- a moment earlier (the fold cam's end) ate the press and the buttons stayed away for 2 s. The plane's state is the guard.
  if action=="launch" then
   if p.model:GetAttribute("State")~="DESK" then return end
   if self.onBreak and self.onBreak(p) then return end -- (between matches Launch says "ready": RoundRuntime)
   if p.finishService then p.finishService() end -- (a repair or refold under way is done)
   if not p.serviceBusy then self:launch(p);if self.onLaunch then self.onLaunch(player) end end
   return
  end
  -- Down (QuickLaunch; Alan 2026-12-22): "again" puts the same plane back in the air at once (Service:again), "hangar"
  -- brings the desk at once; neither sooner than quick_launch_after_seconds.
  if (action=="again" or action=="hangar") and p.out then p.respawnAt=math.min(p.respawnAt,workspace:GetServerTimeNow());return end
  if action=="again" or action=="hangar" then if not (action=="hangar" and self:home(p)) then self:sooner(p,action=="again") end;return end
  local now=workspace:GetServerTimeNow();if now-p.lastAction<0.35 then return end;p.lastAction=now
  if action=="fresh" and p.model:GetAttribute("State")=="DESK" and not p.serviceBusy then self:destroy(p,{kind="fresh"},"fresh")
  -- The fold cam (Service:watch) has nothing more to show: back to the desk after the usual wait, not the longer one.
  elseif action=="refold" and p.refoldAt and p.model:GetAttribute("State")=="DESTROYED" then
   p.respawnAt=math.min(p.respawnAt,math.max(workspace:GetServerTimeNow(),p.refoldAt))
  elseif action=="loadout" and player:GetAttribute("Dev")==true and p.model:GetAttribute("State")=="DESK" and not p.serviceBusy then
   -- Dev test flights (Studio, or the owner's account live): a desk picker name or a whole hangar build, with every part unlocked.
   -- It lasts until the player picks a hangar preset and is never saved to the profile.
   local loadout=type(value)=="string" and Loadouts.make(self.catalog,value) or type(value)=="table" and self.catalog:validateLoadout(value,nil,50) and value
   if loadout then p.testLoadout=loadout;p.loadoutName=type(value)=="string" and value or "test build";self:replace(p) end
  elseif action=="mixedBots" and player:GetAttribute("Dev")==true then
   -- Dev menu "High-level bots" (Alan 2026-12-04): every bot a Regular, Veteran or Ace in turn, every build, personality and quirk.
   self.mixedBots=(self.mixedBots or 0)+1
   for _,bot in pairs(self.pilots) do if bot.kind=="bot" then self:remove(bot,"vacancy") end end
  elseif action=="aceBots" and player:GetAttribute("Dev")==true and Run:IsStudio() then
   -- Dev test (bots in the town): every bot a veteran or an ace, as in the measuring matches (DevBotTier ace_mix).
   self.mixedBots=nil;workspace:SetAttribute("DevBotTier","ace_mix")
   for _,bot in pairs(self.pilots) do if bot.kind=="bot" then self:remove(bot,"vacancy") end end
   self.refillBots=true
  end
 end)
 Players.PlayerRemoving:Connect(function(player)
  local p=self.pilots[player]
  pcall(Telemetry.left,player,p and p.model:GetAttribute("State")) -- (what they were doing, before the plane goes)
  if p then self:remove(p,"departure") end
  self:giveBack(player)
 end)
 Run.Heartbeat:Connect(function(dt) local start=os.clock();self:step(dt);self.lastWorkMs=(os.clock()-start)*1000 end)
 Service.active=self
 return self
end
function Service:seat()
 for index=1,self.roomDesks or #self.desks do if not self.seats[index] and not self.padReservations["desk:"..index] then self.seats[index]=true;return index end end
 return nil
end
function Service:rosterActors()
 local actors={};local now=workspace:GetServerTimeNow()
 for _,p in pairs(self.pilots) do
  if p.area then continue end
  local state=p.model:GetAttribute("State")
  table.insert(actors,{key=p.id,userKey=p.player and p.id,controllerType=p.kind,displayName=p.name,profileName=p.kind=="bot" and p.tier or nil,
   teamId=p.team,state=state=="DESK" and "SPAWN_READY" or state,trustedSafeParkedService=state=="DESK" and self:protected(p,now),recentDamageCredit=now-(p.lastHitAt or -math.huge)<=10})
 end
 return actors
end
function Service:deskHome(seat)
 local desk=self.desks[seat]
 return CFrame.new(desk.Position+Vector3.new(0,desk.Size.Y/2+2.8,0))*CFrame.Angles(0,desk.Name:find("North") and math.pi or 0,0)
end
-- A bot gives up its desk for the player `id` (nil: nobody can).
function Service:seatFor(id)
 local seat
 local plan=Roster.humanPriority({eligibility=self.eligibility or "rookie",serverClass=self.eligibility or "rookie",mode=self.mode or "FFA",seed=Gameplay.world.seed,config=Gameplay,
  actors=self:rosterActors(),pendingHumanQueue={{userKey=id,arrivalOrder=0}},botIdentitySerial=1})
 local other=plan and plan.releaseProposal and self.byId[plan.releaseProposal.actorKey]
 -- Studio test modes skip the roster rules: any bot gives up its desk.
 -- (nor does a desk kept for somebody at the menu, which those rules count as free)
 if not other and (self.mixedBots or next(self.kept or {})) then for _,bot in pairs(self.pilots) do if bot.kind=="bot" and not bot.foeOf then other=bot;break end end end -- (never a lesson's own plane)
 if other then self:remove(other,"vacancy");seat=self:seat() end
 return seat
end
function Service:add(player,options)
 options=options or {}
 local key=player or options.id;local id=player and tostring(player.UserId) or options.id
 local seat=options.seat or self:seat() or player and self:seatFor(id)
 if not seat then return nil end
 self.seats[seat]=true
 local desk=self.desks[seat]
 local home=self:deskHome(seat)
 local p={key=key,id=id,player=player,kind=player and "human" or "bot",name=player and player.DisplayName or options.name,
  seat=seat,home=home,area=options.area,loadout=options.loadout or self.catalog:starterLoadout(),loadoutName=options.loadoutName or "pellet",tier=options.tier or "regular",skill=options.skill,practice=options.practice,life=0,foeOf=options.foeOf,duel=options.duel}
 -- Bots wear skins by difficulty (Alan 2026-11-13), picked once and kept all match; drawn on players' screens only.
 if player then p.skin,p.trail,p.lookKey=options.skin~="" and options.skin or nil,options.trail~="" and options.trail or nil,options.lookKey
  local dev=Run:IsStudio() and typeof(player)=="Instance" and player:GetAttribute("DevSkin") -- the Studio "Dev: skin" button (HangarService "devSkin"; test players are tables)
  if type(dev)=="string" then p.skin=dev~="" and dev or nil end
 elseif not options.plain then p.skin,p.trail=Looks.botLooks(p.tier,function(n) return math.random(n) end) end
 if not player then local seed=tonumber(id:match("%d+$")) or #id;p.level,p.prestige=Ranks.botLevel(p.tier,seed);p.rank=Ranks.botRank(p.tier,seed) end -- the same bot keeps its rank (shared/Ranks)
 self.records[id]=self.records[id] or self:newRecord(p)
 self.pilots[key]=p;self.byId[id]=p;self:build(p)
 if options.worn then -- (back from the menu: as hurt as it was, whichever plane was picked there)
  local was=options.worn;local now=Landing.carry(was[1],was[2],was[3],p.stats.health)
  if now then p.model:SetAttribute("MaxHealth",now.lifeMaxHealth);p.model:SetAttribute("Health",now.health) end
 end
 -- The desk shows its pilot's tally marks to everyone (client DeskTally): a player's own, as they change; a match bot's
 -- made up as it sits down and earned at each match's end like a player's (RoundRuntime; Alan 2026-12-02: so bots look
 -- like real players; desk only, nothing paid).
 if typeof(player)=="Instance" then
  local function mirror() desk:SetAttribute("TallyMarks",player:GetAttribute("TallyMarks") or 0) end
  p.tallyWatch=player:GetAttributeChangedSignal("TallyMarks"):Connect(mirror);mirror()
 elseif options.tally then p.tallyMarks=EconomyRules.botTallyStart(math.random(),math.random());desk:SetAttribute("TallyMarks",p.tallyMarks) end
 return p
end
function Service:newRecord(p)
 local level,prestige,rank=Ranks.pilot(p)
 return {level=level,prestige=prestige,rank=rank,name=p.name,kind=p.kind,tier=p.kind=="bot" and p.tier or nil,shots=0,hits=0,kills=0,assists=0,deaths=0,weaponDeaths=0,collisionDeaths=0,damage=0,points=0}
end
-- Rounds never stop (Alan 2026-10-17, docs/decisions/2026-10-17-rounds-never-stop.md). A new round starts where
-- everyone is: a clean record, full health (wear gone), Lift and boost.
function Service:newRound(p)
 self.records[p.id]=self:newRecord(p)
 if p.area then return end -- (a lesson in its own small map: no round of theirs)
 p.protectionRemaining=Desk.protected_seconds_per_life;p.healed=nil
 for key,value in pairs({Health=p.stats.health,MaxHealth=p.stats.health,OriginalHealth=p.stats.health,Lift=p.stats.lift,Boost=p.model:GetAttribute("BoostMax") or 0,Kills=0}) do p.model:SetAttribute(key,value) end
end
-- Between rounds nothing hurts and walls only bounce you off. Pilots' screens read WallsSafe so they don't play a crash
-- the server won't make (not in a duel or a lesson: theirs goes on); a scrape that lasted the whole break starts fresh when it ends (2026-10-23: a plane left
-- against a wall in the break folded the instant the next round began).
-- Is this plane in that break? Not in a small map: a lesson there goes on.
function Service:calm(p) return self.safe and not p.area end
function Service:setSafe(on)
 self.safe=on;Root:SetAttribute("WallsSafe",on or nil)
 if not on then for _,p in pairs(self.pilots) do p.scrapeSince=nil end end
end
-- The winners' moment: every flying plane holds still in the air, until the break takes them all to their desks (allHome).
-- One plane that fails to freeze or fly on must not keep the rest frozen (Alan 2026-12-14, his phone: "frozen all
-- break", then crushed as the next round began; not reproduced in Studio): the error is logged with whose plane it was.
function Service:hold(on)
 self.holding=on or nil
 for _,p in pairs(self.pilots) do
  if p.area then continue end
  local ok,err=pcall(function()
   if not on then p.model:SetAttribute("Lift",p.stats.lift) end
   self:freeze(p,on)
  end)
  if not ok then warn("Winners' hold "..(on and "on" or "off").." failed for "..tostring(p.id)..": "..tostring(err)) end
 end
end
-- One flying plane held still in the air (the winners' moment; a lesson's "read, then act" pause), then flown on.
function Service:freeze(p,on)
 if on and not p.held and p.model:GetAttribute("State")=="FLYING" then
  p.held=true;p.body:SetNetworkOwner(nil);p.body.Anchored=true;p.drive.Enabled=false;p.orientation.Enabled=false
  p.model:SetAttribute("Boosting",false);p.model:SetAttribute("Held",true) -- the pilot's screen keeps the aim on the nose meanwhile
 elseif not on and p.held then p.held=nil;p.model:SetAttribute("Held",nil);self:fly(p) end
end
-- A person's plane flies with their own upgrades (upgradesOf: Bootstrap); a bot's parts are always Crumpled.
function Service:derive(p)
 local upgrades=p.player and self.upgradesOf and self.upgradesOf(p.player) or nil
 p.conditions=Upgrades.plane(p.loadout,upgrades)
 p.stats=assert(self.catalog:deriveStats(p.loadout,upgrades))
 if p.dayTune then -- (Ink Spill: an inky plane flies a share of what it does clean, its lighter guns counted for nothing)
  local own=assert(self.catalog:deriveStats(p.dayTune.loadout,upgrades))
  p.stats.speed,p.stats.health=own.speed*p.dayTune.speed,own.health*p.dayTune.health
 end
end
function Service:build(p)
 -- A returning account gets a new identity even when its previous pilot was removed.
 self.lifeSerial=(self.lifeSerial or 0)+1;p.life=self.lifeSerial;self:derive(p)
 local model=self.template:Clone();model.Name=p.id;model.ModelStreamingMode=Enum.ModelStreamingMode.Persistent -- every plane, everywhere
 -- Root is only the flight body; it never collides. The exact-shape Colliders below decide what the plane touches.
 local body=model:WaitForChild("Root");model.PrimaryPart=body;body.Anchored=true;body.CanCollide=false;body.CanQuery=true;body.CollisionGroup="Planes"
 body.CustomPhysicalProperties=PhysicalProperties.new(0.3,0.15,0.1)
 for key,value in pairs({OwnerId=p.player and p.player.UserId or 0,Life=p.life,State=p.quick and "FLYING" or "DESK",LiftMax=p.stats.lift,Lift=p.stats.lift,Speed=p.stats.speed,
  TurnRate=p.stats.turn,PitchRate=p.stats.pitch,YawRate=p.stats.yaw,Health=p.stats.health,MaxHealth=p.stats.health,OriginalHealth=p.stats.health,DisplayName=p.name,ControllerType=p.kind,
  Message=Lines.pick("atDesk"),Desk=self.desks and self.desks[p.seat] and self.desks[p.seat].Name or nil,Loadout=p.loadoutName,LoadoutData=game:GetService("HttpService"):JSONEncode(p.loadout),Conditions=p.conditions,Protected=true,Kills=self.records[p.id].kills}) do model:SetAttribute(key,value) end
 model:SetAttribute("Skin",p.skin);model:SetAttribute("Trail",p.trail)
 model:SetAttribute("LookKey",p.lookKey) -- which of your planes this is (the Pit stop sheet's "Flying" tag: two can have the same parts)
 -- A practice flight stays one through crashes: every new plane carries the mark and its desk ring.
 if p.practice then model:SetAttribute("Practice",true);model:SetAttribute("PracticeRing",Landing.approach(p.home,Desk)) end
 -- Flight School (p.gentle): the pilot's client must not crumple it either, only bounce it off.
 if p.gentle then model:SetAttribute("Gentle",true) end
 -- Aiming lesson slow motion: the pilot's own screen flies the plane at this share of its speed.
 if p.slow then model:SetAttribute("SlowMo",p.slow) end
 local color=Color3.fromHSV((p.seat*.133)%1,0.65,0.9)
 if Aircraft.build(model,p.loadout,self.catalog,false) then
  for _,part in ipairs(model:GetChildren()) do if part:IsA("BasePart") and part~=body then part:Destroy() end end
  self:colliders(p,model)
 end
 local attachment=Instance.new("Attachment");attachment.Name="FlightAttachment";attachment.Parent=body
 local drive=Instance.new("LinearVelocity");drive.Name="ForwardVelocity";drive.Attachment0=attachment;drive.RelativeTo=Enum.ActuatorRelativeTo.World
 drive.VelocityConstraintMode=Enum.VelocityConstraintMode.Vector;drive.ForceLimitsEnabled=true;drive.Enabled=false;drive.Parent=body
 local orientation=Instance.new("AlignOrientation");orientation.Name="NoseOrientation";orientation.Attachment0=attachment;orientation.Mode=Enum.OrientationAlignmentMode.OneAttachment
 orientation.Responsiveness=Gameplay.flight.orientation_response;orientation.MaxTorque=1e6;orientation.MaxAngularVelocity=math.rad(p.stats.turn)*Gameplay.flight.orientation_angular_headroom;orientation.Enabled=false;orientation.Parent=body
 local label=Instance.new("BillboardGui");label.Name="PilotName";label.Size=UDim2.fromOffset(180,26);label.StudsOffset=Vector3.new(0,5,0);label.MaxDistance=800;label.AlwaysOnTop=false;label.Parent=body
 local text=Instance.new("TextLabel");text.AutomaticSize=Enum.AutomaticSize.X;text.Size=UDim2.fromScale(0,1);text.AnchorPoint=Vector2.new(.5,.5);text.Position=UDim2.new(.5,11,.5,0)
 text.BackgroundTransparency=1;text.Text=p.name;text.TextColor3=color;text.TextStrokeTransparency=.3;text.Font=Enum.Font.GothamMedium;text.TextSize=14;text.Parent=label
 -- The rank badge sits just before the name (a child of the name, so hiding the name hides it too; RoundRuntime refreshes it each life).
 local _,prestige,rank=Ranks.pilot(p);local badge=Ranks.badge(rank,prestige);badge.AnchorPoint=Vector2.new(1,.5);badge.Size=UDim2.fromOffset(20,20);badge.Position=UDim2.new(0,-2,.5,0);badge.Parent=text
 p.hangar=Landing.hangar(p.home,Desk)
 if p.quick then -- (Service:again: it appears at the end of its takeoff)
  local legs=Landing.takeoff(p.hangar*CFrame.new(0,0,-Desk.hangar_back_studs),Desk,p.stats.speed);p.takeoffExit=legs[#legs].cframe
 end
 model:PivotTo(p.quick and p.takeoffExit or p.hangar);model.Parent=self.planes
 p.model,p.body,p.drive,p.orientation=model,body,drive,orientation
 p.lastAction,p.lastImpact,p.lastContact=0,0,0;p.fanInside={};p.lastPosition=body.Position;p.checkCFrame=body.CFrame;p.spitStuck=nil
 p.checkAt=workspace:GetServerTimeNow();p.regionClock=0;p.protectionRemaining=Desk.protected_seconds_per_life;p.outOfHangar=0;p.spawnProtectionUntil=0;p.outSince=nil;p.lastCFrame=body.CFrame
 p.launchAt=nil;p.respawnAt=nil;p.hasLaunched=false;p.serviceBusy=false;p.serviceHome=p.hangar
 local utility=p.loadout.utility and self.catalog:get(p.loadout.utility)
 p.boostHeld,p.brakeHeld=false,false -- (a brake held while going down stayed on for the next plane: "BRAKE" shown, Lift draining, no braking; Alan 2026-12-23)
 model:SetAttribute("BoostMax",utility and utility.boost_seconds or 0);model:SetAttribute("Boost",utility and utility.boost_seconds or 0);model:SetAttribute("BoostSpeedFactor",1)
 p.asked,p.againFrom,p.seenPos=nil,nil,nil
 if not p.quick then p.padKey="desk:"..p.seat;self.padReservations[p.padKey]=p.id end
 if self.onSpawn then self.onSpawn(p) end
end
-- Invisible exact copies of every part (body, nose, wings, tail, mounts, booster), welded on: what the plane crashes
-- and rams with. Under a shape skin the wings turn up and the guns sit where the skin draws them (HitShapes.place);
-- rebuilt when the parts or the skin change.
function Service:colliders(p,model)
 model=model or p.model
 local body=model.Root
 local old=model:FindFirstChild("Colliders");if old then old:Destroy() end
 local colliders=Instance.new("Folder");colliders.Name="Colliders"
 local pieces,_,pendingHull=HitShapes.place(model.Appearance,body.CFrame,p.skin)
 for _,piece in ipairs(pieces) do
  piece.CFrame=body.CFrame*piece.CFrame;piece.Transparency=1;piece.Massless=true
  piece.Anchored=false;piece.CanQuery=true;piece.CastShadow=false;piece.Parent=colliders
  local weld=Instance.new("WeldConstraint");weld.Part0=body;weld.Part1=piece;weld.Parent=piece
 end
 colliders.Parent=model
 if pendingHull then
  -- A cold first spawn can get the hull's box. Replace it as soon as the private mesh loads.
  -- Taking the skin off, rebuilding the loadout or leaving destroys this exact collider folder.
  task.defer(function()
   while p.model==model and colliders.Parent==model do
    if HitShapes.precise(pendingHull) then self:colliders(p,model);return end
    task.wait(0.2)
   end
  end)
 end
 -- A turned wing reaches higher than the flat one: the contact gate must still cover it.
 local frame=body.CFrame
 model:SetAttribute("ContactSize",Aircraft.reach(frame,model.Appearance:GetChildren()):Max(Aircraft.reach(frame,colliders:GetChildren()))*2)
 -- Parts welded on can hand a flying plane back to the server (see refold): give it back to its pilot.
 if p.player and not body.Anchored then body:SetNetworkOwner(p.player) end
end
-- A new skin or trail, worn now (HangarService "wearLook"): a shape skin also moves the plane's crash and hit shapes.
function Service:wear(p,skin,trail)
 local shaped=SkinFit.has(p.skin) or SkinFit.has(skin)
 p.skin,p.trail=skin,trail
 if not p.model then return end
 p.model:SetAttribute("Skin",skin);p.model:SetAttribute("Trail",trail)
 if shaped and p.model:FindFirstChild("Colliders") then self:colliders(p) end
end
-- A skin and trail belong to the plane (Alan 2026-12-19), so a new plane brings its own: selectedLooks (RoundRuntime)
-- gives the picked plane's key in the save and what it wears. Not over a Studio test build or the "Dev: skin" button.
function Service:looksFor(p)
 if not (p.player and self.selectedLooks) or p.testLoadout then return false end
 local key,skin,trail=self.selectedLooks(p.player,p.loadoutName=="range")
 if not key then return false end
 if Run:IsStudio() and typeof(p.player)=="Instance" and type(p.player:GetAttribute("DevSkin"))=="string" then skin=p.skin end
 p.lookKey=key
 if p.model then p.model:SetAttribute("LookKey",key) end
 return true,skin,trail
end
function Service:replace(p)
 if p.dayLoadout then p.loadout=p.dayLoadout -- (Gold Rush: the mode's own plane)
 elseif p.testLoadout then p.loadout=p.testLoadout
 -- A practice plane respawns as the same training plane, not the player's own build (it may have no booster).
 elseif p.player and self.selectedLoadout and not p.practice then
  p.loadout=self.selectedLoadout(p.player) or p.loadout
  local found,skin,trail=self:looksFor(p)
  if found then p.skin,p.trail=skin,trail end
 elseif p.kind=="bot" and self.botRedeal then self.botRedeal(p) end -- a fresh skill from the room (BotService:redeal)
 -- The new plane goes in before the old one goes, so the pilot's screen never has a moment with no plane
 -- (Alan 2026-11-06: a swap at the desk could catch the HUD in that gap and pop the whole desk menu in again).
 local old=p.model
 self:build(p)
 if old then old:Destroy() end
end
-- Quick launch (Alan 2026-12-22, docs/plan/HITS-AND-UPRIGHT-PLAN.md 3): the same plane again, already flying at the end of
-- its runway: no desk, no throw, no takeoff.
function Service:sooner(p,again)
 if not p.againFrom or p.model:GetAttribute("State")~="DESTROYED" then return false end
 p.asked,p.quick=true,again;p.respawnAt=math.max(workspace:GetServerTimeNow(),p.againFrom)
 return true
end
-- Between two matches, when nothing can hurt anyone: to your own desk from wherever the plane is (your report card was closed, or the
-- winners' moment is over). Never a way out of a fight.
function Service:home(p)
 local key="desk:"..p.seat
 if not self.safe or p.practice or p.area or p.pin or p.model:GetAttribute("State")=="DESK" and p.padKey==key then return false end
 if (self.padReservations[key] or p.id)~=p.id then return false end
 if p.finishService then p.finishService() end
 if p.padKey then self.padReservations[p.padKey]=nil;p.padKey=nil end
 p.held=nil;self:clearLandingQueue(p);self:clearSpit(p);self:replace(p)
 return true
end
-- Everybody, bots too. Pads on other desks are let go first, so nobody finds their own taken. One plane that fails must not keep the
-- rest in the air.
function Service:allHome()
 self.holding=nil
 for _,p in pairs(self.pilots) do if p.padKey and p.padKey~="desk:"..p.seat then self.padReservations[p.padKey]=nil;p.padKey=nil end end
 for _,p in pairs(self.pilots) do
  local ok,err=pcall(self.home,self,p)
  if not ok then warn("Going home for the break failed for "..tostring(p.id)..": "..tostring(err)) end
 end
end
function Service:again(p)
 self:replace(p);p.quick=nil;self:fly(p)
 p.quickLaunches=(p.quickLaunches or 0)+1 -- (the match record)
end
-- The picked plane goes on the desk now if this one hasn't flown yet (ServiceRules.freeSwap). Hangar safety carries over: a swap never tops it up.
function Service:swapAtDesk(p)
 if not p.player or not Landing.freeSwap(p.model:GetAttribute("State"),p.hasLaunched,p.serviceBusy,p.practice) then return false end
 local left=p.protectionRemaining
 self:replace(p)
 p.protectionRemaining=left
 return true
end
function Service:remove(p,cause)
 if p.model:GetAttribute("State")~="DESTROYED" then self:destroy(p,{kind="left"},cause) end
 p.model:Destroy();self.pilots[p.key]=nil;self.byId[p.id]=nil;self.seats[p.seat]=nil
 if p.tallyWatch then p.tallyWatch:Disconnect() end
 self.desks[p.seat]:SetAttribute("TallyMarks",nil)
 if self.onRemoved then self.onRemoved(p,cause) end
 if p.area then self:leaveArea(p.area) end
 -- A lesson's targets and Pal go with their player.
 for _,other in pairs(self.pilots) do if other.foeOf==p.id then self:remove(other,cause) end end
end
-- To the menu and back (Alan 2026-12-23: "you should still be at your desk in the same hangar"): the plane goes, the desk stays
-- theirs until they are back, start a lesson, leave the game or the next round starts without them.
-- ponytail: one pilot fewer in the air meanwhile (12 desks, 12 pilots); a time limit if people park there for long.
function Service:away(p)
 local state=p.model:GetAttribute("State")
 local worn=state~="DESTROYED" and {p.stats.health,p.model:GetAttribute("MaxHealth"),p.model:GetAttribute("Health")} or nil
 p.parked=state=="DESK" or nil -- (safe at the desk: nobody takes the plane down by it, CombatService:death)
 self:remove(p,"withdrawal")
 self.seats[p.seat]=true
 self.kept[p.player]={seat=p.seat,worn=not p.caught and worn or nil}
 self:shown(p.player)
end
-- The main menu is your own desk (docs/decisions/2027-01-02-launch-desk.md): whoever is there has one kept for them, and Play throws
-- the plane from it. The screen finds it by the player's MenuDesk; their kid already sits at it (AvatarService, by onKept).
function Service:reserve(player)
 if self.kept[player] or self.pilots[player] then return end
 local seat=self:seat() or self:seatFor(tostring(player.UserId))
 if not seat then return end
 self.kept[player]={seat=seat}
 self:shown(player)
end
function Service:shown(player)
 local kept=self.kept[player];local key="desk:"..kept.seat
 self.padReservations[key]=self.padReservations[key] or tostring(player.UserId) -- (nobody lands in the hangar on their screen)
 if typeof(player)=="Instance" then player:SetAttribute("MenuDesk",self.desks[kept.seat].Name) end
 if self.onKept then self.onKept(player,kept.seat) end
end
-- The desk kept for them (nil if none, or another plane has landed on it), free again for `add`.
-- `joining`: they sit down at it now, so their kid stays.
function Service:giveBack(player,joining)
 local kept=self.kept[player];if not kept then return nil end
 self.kept[player]=nil;self.seats[kept.seat]=nil
 local key="desk:"..kept.seat
 if self.padReservations[key]==tostring(player.UserId) then self.padReservations[key]=nil end
 if typeof(player)=="Instance" then player:SetAttribute("MenuDesk",nil) end
 local free=not self.padReservations[key] and kept or nil
 if self.onGivenBack and not (joining and free) then self.onGivenBack(player) end
 return free
end
-- Automatic takeoff (D11): a scripted roll down the runway, off the desk and through the ring, like the scripted
-- landing; the pilot (or bot) gets the plane once it is through. Weapons and steering wait for FLYING.
function Service:launch(p)
 if not self.active or p.serviceBusy or p.out then return end -- (out: until the next round, server/DayModes)
 self:clearLandingQueue(p)
 local hangar=p.serviceHome or p.hangar
 p.body.CFrame=hangar
 p.model:SetAttribute("State","TAKEOFF");p.model:SetAttribute("Message",Lines.pick("takeoff"))
 -- Physics carries the plane along the path: an anchored plane moved by the server reaches each player at half the
 -- frame rate and judders; a moving unanchored one is smoothed on every screen. A player's own device flies its takeoff
 -- from the first frame (FlightController, from TakeoffFrom; Alan 2026-12-15: flown by the server it lurched on a phone,
 -- and a phone still loading got the plane handed over while its copy was back on the runway: the desk dive).
 local legs=Landing.takeoff(hangar*CFrame.new(0,0,-Desk.hangar_back_studs),Desk,p.stats.speed)
 p.takeoff={legs=legs,t=0,from=hangar,seconds=legs[1].seconds+legs[2].seconds}
 p.takeoffExit=legs[#legs].cframe -- (where a plane stuck in its launch bubble is put back: Service:impact)
 p.model:SetAttribute("TakeoffFrom",hangar)
 p.body.Anchored=false;p.body:SetNetworkOwner(p.player)
 p.drive.MaxForce=p.body.AssemblyMass*workspace.Gravity*Gameplay.flight.drive_force_g;p.drive.VectorVelocity=Vector3.zero
 p.orientation.CFrame=hangar.Rotation;p.drive.Enabled=true;p.orientation.Enabled=true
end
-- One frame of the takeoff. A bot's: steer toward where the path is next frame. A player's is flown on their device:
-- it is over once their plane is at the path's end (it flies straight on until told), never sooner than the path takes;
-- one that comes no nearer to it for takeoff_late_seconds (a frozen phone, a tampered one) is put there.
function Service:takeoffStep(p,dt)
 local k=p.takeoff;k.t+=dt
 if p.player then
  local at=p.takeoffExit:PointToObjectSpace(p.body.Position) -- (the end looks along -Z: positive Z is still on the way)
  local there=at.Z<=2 and at.Z>-200 and math.abs(at.X)<15 and math.abs(at.Y)<15
  if at.Z<(k.left or math.huge)-1 then k.left,k.nearedAt=at.Z,k.t end
  local late=k.t>=k.seconds and k.t-k.nearedAt>=Desk.takeoff_late_seconds
  if not late and not (there and k.t>=k.seconds*.8) then return end
  if not there then p.body.CFrame=p.takeoffExit end
  p.takeoff=nil;self:fly(p);return
 end
 if k.t>=k.seconds then p.takeoff=nil;self:fly(p);return end
 local goal=Landing.takeoffAt(k.from,k.legs,k.t+dt,p.stats.speed)
 p.drive.VectorVelocity=(goal.Position-p.body.Position)/dt;p.orientation.CFrame=goal.Rotation
end
function Service:fly(p)
 p.body.Anchored=false;p.body:SetNetworkOwner(p.player)
 if p.padKey then self.padReservations[p.padKey]=nil;p.padKey=nil end
 p.drive.VectorVelocity=p.body.CFrame.LookVector*p.stats.speed;p.orientation.CFrame=p.body.CFrame.Rotation
 -- Finite force: walls push back and the plane slides instead of being driven through them.
 p.drive.MaxForce=p.body.AssemblyMass*workspace.Gravity*Gameplay.flight.drive_force_g
 p.drive.Enabled=true;p.orientation.Enabled=true;p.body.AssemblyLinearVelocity=p.drive.VectorVelocity
 p.launchAt=workspace:GetServerTimeNow();p.checkAt=p.launchAt;p.checkCFrame=p.body.CFrame;p.emptySince=nil;p.lastPosition=p.body.Position;p.lastCFrame=p.body.CFrame;p.fanInside={}
 if not p.hasLaunched then p.spawnProtectionUntil=p.launchAt+Gameplay.combat.spawn_protection_seconds;p.hasLaunched=true end
 p.handedAt=p.body.Position -- (for the launch rescue's server note: how far the plane went from where the pilot got it)
 p.model:SetAttribute("State","FLYING");p.model:SetAttribute("Message","")
end
-- The golden ram's gold boost, on the fire button (Alan 2027-01-02): very fast, very short, never runs out, then a wait.
function Service:dash(p,now)
 if not p.goldBoost or p.model:GetAttribute("State")~="FLYING" or now<(p.dashReady or 0) then return end
 local N=GoldRushRules.NUMBERS
 p.dashUntil,p.dashReady=now+N.dash_seconds,now+N.dash_every
 p.model:SetAttribute("DashReady",p.dashReady)
end
function Service:protected(p,now)
 local state=p.model:GetAttribute("State")
 return state=="TAKEOFF" or (state=="DESK" or state=="LANDING") and self:atDesk(p) and p.protectionRemaining>0 or now<(p.spawnProtectionUntil or 0)
end
-- pit: the desk's pit stop (ServiceRules.carry): health and wear keep their share; earlier damage still counts toward a
-- fold until a repair, as on any plane. Without it (the Range) the new plane comes whole.
-- A patch flown through (Last Plane Flying): this share of full health back; what was shot off before still counts toward a fold.
function Service:patch(p,share)
 p.model:SetAttribute("Health",math.min(p.model:GetAttribute("MaxHealth"),p.model:GetAttribute("Health")+p.stats.health*share))
end
function Service:refold(p,loadout,pit)
 local old={p.stats.health,p.model:GetAttribute("MaxHealth"),p.model:GetAttribute("Health")}
 p.loadout=p.dayLoadout or loadout;loadout=p.loadout;self:derive(p)
 local kept=pit and Landing.carry(old[1],old[2],old[3],p.stats.health)
 p.healed=kept and p.healed and p.healed*p.stats.health/old[1] or nil
 if not pit and p.stats.health<old[3] then p.damageCount=(p.damageCount or 0)+1 end
 if Aircraft.build(p.model,loadout,self.catalog,false) then self:colliders(p) end -- the old crash shapes were the old build's
 -- New parts welded on can hand the plane back to the server, which then flies it straight off (Alan 2026-10-19,
 -- swapping loadouts in the Range): give it back to its pilot.
 if p.player and not p.body.Anchored then p.body:SetNetworkOwner(p.player) end
 p.model:SetAttribute("LoadoutData",game:GetService("HttpService"):JSONEncode(loadout));p.model:SetAttribute("Conditions",p.conditions)
 for key,value in pairs({Speed=p.stats.speed,TurnRate=p.stats.turn,PitchRate=p.stats.pitch,YawRate=p.stats.yaw,OriginalHealth=p.stats.health,
  MaxHealth=kept and kept.lifeMaxHealth or p.stats.health,Health=kept and kept.health or p.stats.health,LiftMax=p.stats.lift,Lift=p.stats.lift}) do p.model:SetAttribute(key,value) end
 p.orientation.MaxAngularVelocity=math.rad(p.stats.turn)*Gameplay.flight.orientation_angular_headroom
 local utility=loadout.utility and self.catalog:get(loadout.utility)
 p.model:SetAttribute("BoostMax",utility and utility.boost_seconds or 0);p.model:SetAttribute("Boost",utility and utility.boost_seconds or 0)
 local found,skin,trail=self:looksFor(p) -- the plane picked at the pit stop or in the Range wears its own skin and trail
 if found and (skin~=p.skin or trail~=p.trail) then self:wear(p,skin,trail) end
 if self.onRefold then self.onRefold(p) end
end
function Service:atDesk(p)
 local position=(p.serviceHome or p.home):PointToObjectSpace(p.body.Position)
 return math.abs(position.X)<=48 and math.abs(position.Z)<=48 and math.abs(position.Y)<=16
end
-- `walls`: the room hurts even a protected plane; protection only stops enemy fire and rams.
-- `how`: how this hit could bring the plane down, for the death line (Lines.death).
function Service:damage(p,amount,cause,walls,how)
 if self:calm(p) then return 0 end -- between rounds nothing hurts
 if p.model:GetAttribute("State")=="DESTROYED" or not walls and self:protected(p,workspace:GetServerTimeNow()) then return 0 end
 local actual=math.min(p.model:GetAttribute("Health"),math.max(0,amount))
 if actual>0 then p.damageCount=(p.damageCount or 0)+1;p.hurtAt=workspace:GetServerTimeNow() end
 local left=p.model:GetAttribute("Health")-actual;p.model:SetAttribute("Health",left)
 if actual>0 and left>0 and (p.healed or 0)>0 then
  local most;most,p.healed=Landing.airWear(p.stats.health,p.model:GetAttribute("MaxHealth"),left,p.healed,AirHeal.lowers_by,AirHeal.floor)
  p.model:SetAttribute("MaxHealth",most)
 end
 if p.model:GetAttribute("Health")<=0 then self:destroy(p,how or {kind=cause=="weapon" and "weapon" or "crash"},cause) end
 return actual
end
-- In the air health comes back by itself after a while without a hit, in steps of a quarter second (docs/decisions/2026-12-29-health-comes-back-slowly.md):
-- quickly in a beginner room, slowly elsewhere, each time a little less far (damage, above). Bots don't in a beginner room. Never in a lesson.
function Service:airHeal(p,dt,now)
 local easy=Rules.forgivingRoom();local pace=easy and AirHeal.beginner or AirHeal.other
 if self.noHeal or p.practice or p.foeOf or p.area or easy and p.kind=="bot" or now-(p.hurtAt or -math.huge)<pace.wait_seconds then p.healTime=0;return end
 local health,most=p.model:GetAttribute("Health"),p.model:GetAttribute("MaxHealth")
 if health>=most then return end
 p.healTime=(p.healTime or 0)+dt;if p.healTime<.25 then return end
 local gain=math.min(most-health,p.stats.health*p.healTime/pace.full_seconds);p.healTime=0
 p.healed=(p.healed or 0)+gain;p.healedAll=(p.healedAll or 0)+gain/p.stats.health
 p.model:SetAttribute("Health",math.min(most,health+gain))
end
-- `how` (Lines.death) picks the top note; CombatService rewrites it once it knows who gets the fold.
function Service:destroy(p,how,cause)
 if p.model:GetAttribute("State")=="DESTROYED" then return end
 self:clearLandingQueue(p)
 -- DeathCause picks the client's death animation (PlaneDeaths): "weapon" tears the plane up, anything else crumples it.
 p.model:SetAttribute("DeathCause",cause or "collision");p.model:SetAttribute("State","DESTROYED");p.model:SetAttribute("Health",0);p.healed=nil;p.how=how;p.model:SetAttribute("Message",Lines.death(how,"you"))
 p.drive.Enabled=false;p.orientation.Enabled=false
 if not p.body.Anchored then p.body:SetNetworkOwner(nil) end
 p.body.Anchored=true;p.body.CanCollide=false;p.body.CanQuery=false;p.respawnAt=workspace:GetServerTimeNow()+Gameplay.combat.respawn_seconds
 p.refoldAt=nil
 -- A player's own plane in a match may be sent straight back up (Service:again); LaunchFrom shows them the buttons.
 -- (One life a round: one button, to the glass box: QuickLaunch.)
 local show=how and how.kind=="won" -- (the blimp has won, BlimpFlight finale: nobody's crash, and down until the break)
 if show then p.respawnAt=math.huge end
 local own=p.player and not show and not p.duel and not p.practice and not p.drill and not p.gentle and not (how and (how.kind=="fresh" or how.kind=="left"))
 p.asked,p.quick=nil,nil;p.againFrom=own and workspace:GetServerTimeNow()+Gameplay.combat.quick_launch_after_seconds or nil
 p.model:SetAttribute("LaunchFrom",p.againFrom)
 if p.padKey then self.padReservations[p.padKey]=nil;p.padKey=nil end
 if show then p.model:SetAttribute("LaunchFrom",nil);return end
 local record=self.records[p.id];record.deaths+=1
 if cause=="weapon" then record.weaponDeaths+=1 elseif cause=="collision" then record.collisionDeaths+=1 end
 -- Lessons count what the player has folded: practice target planes and the Pals.
 if p.lessonPlayer and cause=="weapon" then local key=p.drill and "DrillDown" or "PalFolds";p.lessonPlayer:SetAttribute(key,(p.lessonPlayer:GetAttribute(key) or 0)+1) end
 if self.onDeath then self.onDeath(p,cause or "collision") end
end
-- The fold cam (Alan 2026-12-03): a player folded by a pilot who is still flying may watch that plane for up to
-- combat.fold_cam_seconds; "again", "hangar" and "refold" end it sooner, "foldHold" later.
function Service:watch(p)
 p.refoldAt=p.respawnAt;p.respawnAt=workspace:GetServerTimeNow()+Gameplay.combat.fold_cam_seconds
end
function Service:clearLandingQueue(p)
 if self.landingQueues then
  for _,queue in pairs(self.landingQueues) do for i=#queue,1,-1 do if queue[i]==p.id then table.remove(queue,i) end end end
 end
 p.waitingPad=nil;p.waitingHome=nil;p.queuedAt=nil
 p.model:SetAttribute("HoldingPosition",nil);p.model:SetAttribute("DeskAvailable",nil);p.model:SetAttribute("DeskQueuePosition",nil)
end
function Service:padAvailable(key,id)
 local queue=self.landingQueues[key]
 while queue and queue[1] do
  local first=self.byId[queue[1]]
  if first and first.model.Parent and first.model:GetAttribute("State")=="FLYING" and first.waitingPad==key then break end
  table.remove(queue,1)
 end
 return (not self.padReservations[key] or self.padReservations[key]==id) and (not queue or not queue[1] or queue[1]==id)
end
function Service:queueLanding(p,home,key)
 if p.waitingPad~=key then self:clearLandingQueue(p) end
 local queue=self.landingQueues[key] or {};self.landingQueues[key]=queue
 local index=table.find(queue,p.id)
 if not index then table.insert(queue,p.id);index=#queue end
 p.waitingPad=key;p.waitingHome=home;p.queuedAt=p.queuedAt or workspace:GetServerTimeNow()
 p.model:SetAttribute("HoldingPosition",Landing.approach(home,Desk).Position+home.LookVector*120+home.RightVector*(index-1)*55+Vector3.new(0,70,0))
 p.model:SetAttribute("DeskQueuePosition",index)
 p.model:SetAttribute("DeskAvailable",false);say(p,"deskBusy")
end
-- A Spitball hit sticks one more (`by` owns it), up to spitball_max, and starts the wait before they fall off again.
-- `Spitballs` on the model is what every screen draws (client Spitballs).
function Service:spitballs(p,now)
 return p.spitStuck and CombatRules.spitballsLeft(p.spitStuck,now-p.spitAt) or 0
end
function Service:spit(p,now,by)
 p.spitBy=CombatRules.stickSpitball(p.spitBy or {},self:spitballs(p,now),by)
 p.spitStuck,p.spitAt=#p.spitBy,now
 p.model:SetAttribute("Spitballs",p.spitStuck)
end
function Service:clearSpit(p)
 p.spitStuck,p.spitBy=nil,nil;p.model:SetAttribute("Spitballs",nil)
end
function Service:spitCredit(p,now)
 return p.spitBy and CombatRules.spitballCredit(p.spitBy,self:spitballs(p,now)) or nil
end
function Service:land(p,home,padKey)
 if p.duel or self.desksShut and not p.practice and not p.area then return false end -- (nobody mends in the middle of a round; Last Plane's desks close: DayModes)
 self:clearSpit(p) -- the desk clears them
 padKey=padKey or "desk:"..p.seat
 home=home or p.home
 if not self:padAvailable(padKey,p.id) then self:queueLanding(p,home,padKey);return false end
 self:clearLandingQueue(p)
 self.padReservations[padKey]=p.id;p.padKey=padKey
 local hangar=Landing.hangar(home,Desk)
 p.serviceHome=hangar
 p.model:SetAttribute("State","LANDING");p.model:SetAttribute("Message",Lines.pick("landing"))
 p.body:SetNetworkOwner(nil);p.drive.Enabled=false;p.orientation.Enabled=false;p.body.Anchored=true
 -- Inbound = facing the wall. Touch down where the runway tape starts (just inside the desk's room-side edge).
 local inbound=CFrame.Angles(0,math.pi,0)
 local touchdown=home*CFrame.new(0,0,-Desk.touchdown_out_studs)*inbound
 local stages={{touchdown,Desk.touchdown_seconds,Enum.EasingStyle.Sine},{hangar*inbound,Desk.taxi_seconds,Enum.EasingStyle.Quad}}
 local function stage(i)
  if not p.model.Parent or self.pilots[p.key]~=p or p.model:GetAttribute("State")~="LANDING" then return end
  if not stages[i] then
   p.body.CFrame=hangar   -- turned to face out while the hangar menu covers the view
   p.model:SetAttribute("State","DESK");p.model:SetAttribute("Message",Lines.pick("landed"))
   if self.onLand then self.onLand(p) end
   return
  end
  local goal,seconds,style=table.unpack(stages[i])
  local tween=Tween:Create(p.body,TweenInfo.new(seconds,style,Enum.EasingDirection.Out),{CFrame=goal})
  tween.Completed:Once(function() stage(i+1) end);tween:Play()
 end
 stage(1);return true
end
-- The plane's exact shape touching the room: head-on hits destroy it, shallow scrapes cost health while they last.
function Service:impact(p,normal,part,now,dt,pushed)
 local incoming=p.previousVelocity or p.body.AssemblyLinearVelocity
 -- The pilot's own client already stops the plane at the surface, so judge by where the nose points too.
 -- `pushed`: how fast the surface itself moves into the plane (the monorail train).
 local into=math.max(0,-incoming:Dot(normal),-p.body.CFrame.LookVector:Dot(normal)*p.stats.speed,pushed or 0)
 -- Contact counts as continuous while touches are less than a quarter second apart.
 if not p.scrapeSince or now-(p.lastScrape or 0)>.25 then p.scrapeSince,p.scrapeFrom=now,p.body.Position end
 p.lastScrape=now
 -- Crash or scrape by angle (Alan 2026-10-18): `into` against the plane's own speed.
 local speed=math.max(incoming.Magnitude,p.stats.speed)
 local floored=part.Name=="Floor" and p.model:GetAttribute("Lift")<=0
 local amount=Rules.collisionDamage(into,speed,floored,p.stats.health,dt,now-p.scrapeSince)
 if Run:IsStudio() then self.records[p.id].lastImpact={part=part:GetFullName(),speed=into,at=now,position=tostring(p.body.Position)} end
 -- The launch bubble (Alan 2026-12-14: a plane dived into its desk just after launch, stuck there and folded as the
 -- bubble ended): the room costs nothing, and stuck against it a moment, the plane is put back where its takeoff ends.
 if p.takeoffExit and now<(p.spawnProtectionUntil or 0) then
  if now-p.scrapeSince>=Gameplay.combat.launch_rescue_stuck_seconds then self:rescue(p,part,now);return end
  p.model:SetAttribute("CollisionNormal",normal);p.model:SetAttribute("DeflectUntil",now+.35)
  return
 end
 -- Where walls don't fold you, a plane that hasn't got away from one after a second is stuck in it (players 2026-12-24).
 if (self:calm(p) or p.gentle or self:forgiven(p)) and (p.crash or not p.slow) and now-p.scrapeSince>=Gameplay.combat.stuck_seconds
  and (p.body.Position-(p.scrapeFrom or p.body.Position)).Magnitude<Gameplay.combat.stuck_studs and self:bringBack(p,"stuck",now) then return end
 -- Between rounds, and in Flight School, walls only bounce you off.
 if self:calm(p) or p.gentle then p.model:SetAttribute("CollisionNormal",normal);p.model:SetAttribute("DeflectUntil",now+.35);return end
 local how={kind="crash",part=part.Name,thing=thing(part,self.room),outOfLift=p.model:GetAttribute("Lift")<=0}
 -- (the train's front running into you ends you everywhere: into is endless)
 if amount>=p.stats.health and not floored and into<math.huge and self:forgiven(p) then
  p.model:SetAttribute("CollisionNormal",normal);p.model:SetAttribute("DeflectUntil",now+.35)
  self:bounce(p,Rules.wallCost(into,speed),how,now);return
 end
 if amount>=p.stats.health then
  self:destroy(p,how,"collision")
  return
 end
 self:damage(p,amount,"collision",true,how)
 p.model:SetAttribute("CollisionNormal",normal);p.model:SetAttribute("DeflectUntil",now+.35)
 say(p,"scraping")
end
-- Beginner rooms (Alan 2026-12-22): a player's head-on hit costs health and turns the plane away (FlightController
-- turns it); it ends the plane only when the health is gone. One touch is felt by the pilot's client and by this
-- server, so it counts once every again_seconds; still against the wall after that, it costs again.
function Service:forgiven(p) return p.player~=nil and Rules.forgivingRoom() end
function Service:bounce(p,cost,how,now)
 local wall=Gameplay.combat.beginner_wall
 if now-(p.bouncedAt or -math.huge)<wall.again_seconds then return end
 p.bouncedAt=now
 if type(cost)~="number" or cost~=cost then cost=wall.most_health end -- (the client's word, held to the rule's range)
 say(p,"bounced")
 self:damage(p,math.clamp(cost,wall.least_health,wall.most_health)*p.stats.health,"collision",true,how)
end
-- A plane stuck against the room in its launch bubble goes back to where its takeoff ends, still flying, nothing lost.
-- The note says where it was, to find out why it dived (Alan's phone, straight into a match: the plane went down into
-- the desk; guess: a phone still loading lags, and its plane carries on from where it last saw it when handed over).
function Service:rescue(p,part,now)
 local home=p.serviceHome or p.home
 local ping=p.player and math.floor(p.player:GetNetworkPing()*1000) or -1
 local spot=home:PointToObjectSpace(p.body.Position)
 warn(("Launch rescue: %s stuck on %s %.1f s after the handover, at %.0f, %.0f, %.0f from its desk, %d studs from the handover, ping %d ms")
  :format(p.player and p.player.Name or tostring(p.id),part.Name,now-(p.launchAt or now),spot.X,spot.Y,spot.Z,
  math.floor((p.body.Position-(p.handedAt or p.body.Position)).Magnitude),ping))
 self:place(p,p.takeoffExit,now)
end
function Service:place(p,at,now)
 p.body.CFrame=at;p.body.AssemblyLinearVelocity=at.LookVector*p.stats.speed
 p.checkCFrame,p.lastPosition,p.lastCFrame,p.seenPos,p.seenAt,p.scrapeSince=at,at.Position,at,at.Position,now,nil
 p.model:SetAttribute("PlacedAt",now) -- (its pilot's screen: this jump is ours, no wall was flown through)
 say(p,"wobble")
end
-- Behind the room's floor or walls (its middle a stud past their face)? The pilot's own screen stops that (Rules.wallBetween); this is the
-- net under it. Not the ceiling: planes fly in the ducts above it.
function Service:outOfRoom(position,area)
 local place=area or self
 local at,half=place.boundsCF:PointToObjectSpace(position),place.boundsSize/2
 return math.abs(at.X)>half.X+1 or math.abs(at.Z)>half.Z+1 or at.Y<-half.Y-1
end
-- A plane outside the room or stuck in something goes back to where it last flew free, half a second or more ago, and turns away from
-- there. Costs nothing. Twice a second at most: a lagging player's plane needs a moment to hear of it. False when it never flew free.
function Service:bringBack(p,why,now)
 local free=p.freeWas or p.free
 if not free or now-(p.broughtAt or -math.huge)<.5 then return false end
 p.broughtAt=now
 local away=free.Position-p.body.Position
 self:putBack(p,why,now);self:place(p,free,now)
 if away.Magnitude>1 then p.model:SetAttribute("CollisionNormal",away.Unit);p.model:SetAttribute("DeflectUntil",now+.35) end
 return true
end
-- The telemetry's PutBack (a playtester 2026-12-19: "it froze, then said the plane wobbled"): why the server didn't believe
-- where a player's plane was, whether it was scraping, the ping, and for how many milliseconds it had stood still before.
function Service:putBack(p,why,now)
 if not p.player then return end
 local ping=typeof(p.player)=="Instance" and math.floor(p.player:GetNetworkPing()*1000) or 0
 Telemetry.event(p.player,"PutBack",math.floor((p.quiet or 0)*1000),"Why - "..why,now-(p.lastScrape or -math.huge)<1 and "While - scraping" or "While - flying","Ping - "..Telemetry.band(ping))
 p.quiet=0
end
-- The pilot's client flies the plane and felt a head-on crash (FlightController): it has already crumpled the plane on
-- screen, so the server agrees whenever the plane is really beside that solid part of the room (Alan 2026-11-07: a thin
-- rail folded a plane that then came back, because the server's own 10-a-second check missed the touch). A client can
-- only ever crash itself this way.
-- `cost`: in a beginner's room, the share of health its client worked out for the hit (Rules.wallCost).
function Service:crashed(p,part,cost)
 if p.model:GetAttribute("State")~="FLYING" or self:calm(p) or p.gentle then return false end
 if p.takeoffExit and workspace:GetServerTimeNow()<(p.spawnProtectionUntil or 0) then return false end -- (the launch bubble: Service:impact)
 if typeof(part)~="Instance" or not part:IsA("BasePart") or not (part:IsDescendantOf(self.room) or part:IsDescendantOf(self.towns) or part:IsDescendantOf(self.kids)) or not part.CanCollide then return false end
 if not table.find(workspace:GetPartBoundsInRadius(p.body.Position,40,self.overlap),part) then self:putBack(p,"crash not seen",workspace:GetServerTimeNow());return false end
 local empty=p.model:GetAttribute("Lift")<=0
 local how={kind="crash",part=part.Name,thing=thing(part,self.room),outOfLift=empty}
 if self:forgiven(p) and not (empty and part.Name=="Floor") then self:bounce(p,cost,how,workspace:GetServerTimeNow());return true end
 self:destroy(p,how,"collision")
 return true
end
-- A duct fan blade: a big bite out of the plane and a shove the way the blade was moving.
function Service:fanHit(p,push,now)
 if self:calm(p) or p.gentle then return end
 self:damage(p,p.stats.health*Gameplay.world.ducts.fans.damage_share,"fan",true,{kind="fan"})
 if p.model:GetAttribute("State")~="FLYING" then return end
 p.model:SetAttribute("Knock",push*60);p.model:SetAttribute("KnockUntil",now+.3)
 say(p,"fanClip")
end
function Service:contact(p)
 local travel=(p.previousVelocity and p.previousVelocity.Magnitude>1) and p.previousVelocity.Unit or p.body.CFrame.LookVector
 return Rules.contact(p.model,travel,self.overlap,self.single)
end
function Service:touching(a,b)
 local colliders=b.model:FindFirstChild("Colliders");local mine=a.model:FindFirstChild("Colliders")
 if not colliders or not mine then return false end
 self.other.FilterDescendantsInstances={colliders}
 for _,piece in ipairs(mine:GetChildren()) do if #workspace:GetPartsInPart(piece,self.other)>0 then return true end end
 return false
end
-- Two planes' exact shapes meet. A brush costs both a little; a real ram folds the plane with less health and the
-- other loses that much plus combat.ram_extra_health, always surviving it (equal health: both go; Alan 2026-11-06).
function Service:ram(a,b,now)
 a.lastContact,b.lastContact=now,now
 -- Relative speed, not speed along the line between them: a pass caught just after the planes crossed points that
 -- line backwards.
 local closing=((a.previousVelocity or Vector3.zero)-(b.previousVelocity or Vector3.zero)).Magnitude
 if closing<Gameplay.combat.ram_closing_speed then
  for _,p in ipairs({a,b}) do self:damage(p,p.stats.health*Gameplay.combat.plane_contact_health_fraction,"contact",nil,{kind="ram",other=(p==a and b or a).name}) end
  return
 end
 if self.day and self.day.mode=="GOLD" then -- (whose nose hit: DayModes:down)
  local mine,theirs=GoldRushRules.noses(a.body.CFrame.LookVector,b.body.CFrame.LookVector,b.body.Position-a.body.Position,
   (b.previousVelocity or Vector3.zero)-(a.previousVelocity or Vector3.zero))
  a.rammedBy,b.rammedBy={id=b.id,nose=theirs},{id=a.id,nose=mine}
 end
 local ha,hb=a.model:GetAttribute("Health"),b.model:GetAttribute("Health")
 local extra=Gameplay.combat.ram_extra_health
 -- Apply the survivor's loss first so the death callback sees its actual remaining health.
 if hb>ha or hb==ha and self:protected(b,now) then a,b,ha,hb=b,a,hb,ha end
 local loss=self:damage(a,CombatRules.ramLoss(ha,hb,extra),"collision",nil,{kind="ram",other=b.name})
 -- The plane still flying earns the fold, unless it was protected: it risked nothing.
 local survivor=loss~=nil and loss>0 and loss<ha
 self:damage(b,CombatRules.ramLoss(hb,ha,extra),"collision",nil,{kind="ram",other=a.name,rammer=survivor and a.id or nil})
end
-- Can these two ram at all? A lesson's targets and Pals never ram their player (Alan: a Pal can't fold you); nor do
-- practice flights or teammates.
function Service:rivals(p,q)
 return q~=p and not (p.foeOf or q.foeOf or p.practice or q.practice) and not (p.team and p.team==q.team)
  and (p.area or not self.day or self.day:enemies(p,q)~=false)
  and p.model:GetAttribute("State")=="FLYING" and q.model:GetAttribute("State")=="FLYING"
end
-- A player and a bot: the player's own screen says when they touch (client PlaneRams), behind the Root's ScreenRams
-- ("on"; "silent" only answers, for measuring; none: the server judges them below, as it does everybody else). Agreed
-- when it could be true, by the record and the longest delay that shots use. A client can only ever claim its own plane.
function Service:rammed(p,model)
 local mode=Root:GetAttribute("ScreenRams")
 local q=mode and typeof(model)=="Instance" and self.byId[model.Name]
 if not q or q.model~=model or q.player or self:calm(p) or not self:rivals(p,q) then return false end
 local now=workspace:GetServerTimeNow()
 p.rams=p.rams or {}
 if now-(p.rams[q.id] or -math.huge)<.5 then return false end -- (the client says it once every 0.6 s of touching)
 local near=CombatRules.nearestClaim(self.trackOf(q),now,p.body.Position,p.body.AssemblyLinearVelocity,Gameplay.combat.max_rewind_seconds)
 if near>Rules.planeReach(p.model)+Rules.planeReach(q.model)+Gameplay.combat.ram_claim_slack_studs then return false,near end
 p.rams[q.id]=now
 if mode=="on" then self:ram(p,q,now) end
 return true,near
end
function Service:inServiceZone(p,origin)
 local homes={}
 for _,desk in pairs(self.desks) do table.insert(homes,desk.CFrame*CFrame.new(0,desk.Size.Y/2+2.8,0)) end
 for _,desk in ipairs(self.neutralDesks) do for _,x in ipairs({-48,48}) do table.insert(homes,desk.CFrame*CFrame.new(x,desk.Size.Y/2+2.8,0)) end end
 for _,home in ipairs(homes) do
  for _,spot in ipairs({home,Landing.hangar(home,Desk)}) do
   local position=spot:PointToObjectSpace(origin or p.body.Position)
   if math.abs(position.X)<=48 and math.abs(position.Z)<=48 and math.abs(position.Y)<=16 then return true end
  end
 end
 return false
end
function Service:regionsFor(p,now)
 local updraft=0
 for _,fan in ipairs(p.area and p.area.fans or self.fans) do
  local name=fan.Name;local upward=fan.upward
  local inside=false
  for _,part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(fan.Position),fan.Size,self.regions)) do if part==p.body then inside=true;break end end
  if inside and upward then
   if not p.fanInside[name] then p.model:SetAttribute("Message",Lines.pick("updraft")) end
   -- ponytail: called every ~0.1 s (regionClock), so 0.1 s of gust per call.
   p.model:SetAttribute("Lift",Rules.fanLift(p.model:GetAttribute("Lift"),p.stats.lift,.1))
   updraft=Gameplay.flight.fan_updraft_studs_s
  end
  p.fanInside[name]=inside
  if inside and p.spitStuck then self:clearSpit(p) end -- any fan blows spitballs off
 end
 -- Spitballs are weight: they pull the plane down, a negative updraft (Alan 2026-11-07).
 p.model:SetAttribute("Updraft",updraft-CombatRules.spitballSink(self:spitballs(p,now)))
 -- Moving air in the ducts (fans, the blower): faster with it, slower against it, and Lift either way, as in the
 -- room's fans (Alan 2026-12-21).
 local wind,blowing=DuctRules.wind(p.body.Position,p.body.CFrame.LookVector)
 if blowing then
  local had=p.model:GetAttribute("Lift");local lift=Rules.fanLift(had,p.stats.lift,.1);p.model:SetAttribute("Lift",lift)
  local before=p.fanGain or 0;p.fanGain=before+lift-had
  local enough=p.stats.lift*FlightPayConfig.lift_refill_share
  if before<enough and p.fanGain>=enough and self.onRefill then self.onRefill(p) end -- (once a pass)
 else p.fanGain=nil end
 if (wind>1.05)~=((p.wind or 1)>1.05) and wind>1.05 then p.model:SetAttribute("Message",Lines.pick("tailwind")) end
 if (wind<.95)~=((p.wind or 1)<.95) and wind<.95 then p.model:SetAttribute("Message",Lines.pick("headwind")) end
 if math.abs(wind-1)<.05 and math.abs((p.wind or 1)-1)>=.05 then p.model:SetAttribute("Message","") end
 p.wind=wind;if wind>1 then p.windAt=now end
 -- Checked 10 times a second along the path flown since the last check, so a fast plane can't skip one.
 local Pickups=Gameplay.world.speed_pickups
 local from,to=p.pickupFrom or p.body.Position,p.body.Position;p.pickupFrom=to
 if p.model:GetAttribute("State")=="FLYING" then
  for _,marker in ipairs(self.pickups) do
   if now>=marker:GetAttribute("ReadyAt") and Rules.segmentHitsBox(marker.Position,marker.Size,from,to) then
    marker:SetAttribute("ReadyAt",now+Pickups.respawn_seconds);p.pickupBonus,p.pickupUntil=Rules.stackPickup(p.pickupBonus or 0,p.pickupUntil or 0,now,Pickups)
    p.model:SetAttribute("PickupUntil",p.pickupUntil);p.model:SetAttribute("Message",Lines.pick("speedPickup"))
    p.model:SetAttribute("Boost",math.min(p.model:GetAttribute("BoostMax") or 0,(p.model:GetAttribute("Boost") or 0)+Pickups.boost_seconds))
    if self.onPickup then self.onPickup(p) end -- counted for missions
   end
  end
 end
 if p.waitingPad then
  if (p.body.Position-p.waitingHome.Position).Magnitude>450 or now-p.queuedAt>25 then self:clearLandingQueue(p)
  elseif self:padAvailable(p.waitingPad,p.id) then
   p.model:SetAttribute("HoldingPosition",Landing.approach(p.waitingHome,Desk).Position)
   p.model:SetAttribute("DeskAvailable",true);say(p,"padFree")
  end
 end
 if now-p.launchAt<3 or p.noLand then return end -- (noLand: a lesson before its flight home)
 local homes={{home=p.home,key="desk:"..p.seat}}
 for index,desk in ipairs((p.area or self.day and self.day.mode=="HOMEWORK") and {} or self.neutralDesks) do -- (there they are the teams' forts)
  for slot=1,2 do table.insert(homes,{home=desk.CFrame*CFrame.new(slot==1 and -48 or 48,desk.Size.Y/2+2.8,0),key="neutral:"..index..":"..slot}) end
 end
 if p.team then
  for _,other in pairs(self.pilots) do if other~=p and other.team==p.team then table.insert(homes,{home=other.home,key="desk:"..other.seat}) end end
 end
 for _,slot in ipairs(homes) do
  local enters=slot.home==p.home and Landing.entersRing or Landing.linedUp
  if enters(slot.home,p.body.Position,p.body.CFrame.LookVector,Desk) and self:land(p,slot.home,slot.key) then return end
 end
end
function Service:step(dt)
 -- Studio sometimes gives a frame of 0 s: the takeoff's speed (distance / dt) became infinite and every plane taking
 -- off was deleted, leaving a pilot that broke this loop every frame (2026-11-18).
 if dt<=0 then return end
 local now=workspace:GetServerTimeNow()
 if not self.active then return end
 local screens=Root:GetAttribute("ScreenRams")=="on" -- (a player and a bot: Service:rammed)
 local train=Gameplay.world.monorail.enabled and MonorailRules.cars(now)   -- the toy monorail: solid, it kills
 for _,p in pairs(self.pilots) do
  local state=p.model:GetAttribute("State")
  local place=p.area or self
  local train=train;if p.area then train=p.area.cars and p.area.cars(now) end
  p.model:SetAttribute("Protected",self:protected(p,now))
  -- The desk shows whole seconds (and colours at 30, 10 and 0): a fifth of a second is fine enough to send.
  local left,told=p.protectionRemaining,p.model:GetAttribute("ProtectionRemaining")
  if not told or math.ceil(told*5)~=math.ceil(left*5) or left==Desk.protected_seconds_per_life then p.model:SetAttribute("ProtectionRemaining",left) end
  p.protectionRemaining,p.outOfHangar=Landing.hangarSafety(p.protectionRemaining,p.outOfHangar or 0,(state=="DESK" or state=="LANDING") and self:atDesk(p),dt,Desk.protected_seconds_per_life,Desk.protection_refill_out_seconds)
  -- Hurt at the desk: mended by itself (Alan 2026-12-30: "it should just be automatic"). Landing hurt starts it (DeskService).
  if state=="DESK" and p.player and not self.noHeal and not p.serviceBusy and self.onService and p.model:GetAttribute("Health")<p.stats.health-.5 then self.onService(p,"repair") end
  if state=="DESTROYED" and p.drill then
   if now>=p.respawnAt then self:remove(p,"vacancy") end -- a folded practice target is gone for good
  elseif state=="DESTROYED" and (p.duel or p.out) then -- out until the next round (DuelService:home, DayModes)
  elseif state=="DESTROYED" and now>=p.respawnAt and p.quick and not self.holding then self:again(p) -- (the winners' moment: to the desk)
  elseif state=="DESTROYED" and now>=p.respawnAt then
   p.quick=nil
   if not self.padReservations["desk:"..p.seat] then self:replace(p) else say(p,"padWait") end
  elseif state=="TAKEOFF" then self:takeoffStep(p,dt)
  elseif state=="FLYING" and p.held then -- holding still for the winners' moment
  elseif state=="FLYING" and p.drill then
   -- A practice target plane: held on its spot or sweeping left and right in front of its pilot (TrainingCourse).
   local d=p.drill
   local pose,velocity=Course.pose(d.spec,d.center,now-d.t0,d.face,d.side) -- on the server clock, as the lead ring reads it
   p.drive.VectorVelocity=velocity+(pose.Position-p.body.Position)*3;p.orientation.CFrame=pose.Rotation
  elseif state=="FLYING" then
   local utility=p.loadout.utility and self.catalog:get(p.loadout.utility)
   local dash=p.goldBoost and now<(p.dashUntil or 0) and GoldRushRules.NUMBERS.dash_speed
   local boosting=dash or utility and p.boostHeld and not p.noBoost and (p.model:GetAttribute("Boost") or 0)>0
   local blown=p.wind or 1
   local spit=self:spitballs(p,now)
   if p.spitStuck and spit~=p.model:GetAttribute("Spitballs") then if spit>0 then p.model:SetAttribute("Spitballs",spit) else self:clearSpit(p) end end
   p.model:SetAttribute("BoostSpeedFactor",(dash or boosting and utility.speed_factor or 1)*(1+(now<(p.pickupUntil or 0) and p.pickupBonus or 0))*blown*CombatRules.spitballSpeed(spit)*(p.dayFactor or 1))
   -- Boost drives the plane along its nose even with no Lift (Alan 2026-10-14), so it counts as powered flight.
   p.model:SetAttribute("Boosting",boosting and true or false);if boosting then p.boostedAt=now end
   -- The brake (Space; FlightController flies the plane slower) costs Lift, so it can't be held all match.
   local braking=p.brakeHeld==true and not boosting
   if p.model:GetAttribute("Braking")~=braking then p.model:SetAttribute("Braking",braking) end
   self:airHeal(p,dt,now)
   -- Drain in 0.2 s steps so these attributes replicate at 5 Hz, not every frame.
   p.liftDrain=(p.liftDrain or 0)+dt*(braking and Gameplay.flight.brake_lift_drain_factor or 1)*CombatRules.spitballLiftBurn(spit);p.boostDrain=(p.boostDrain or 0)+(boosting and not dash and dt or 0)
   if p.liftDrain>=.2 then
    -- Slow motion (the tutorial's aiming) keeps Lift full: you only turn and aim there (Alan 2026-10-19).
    p.model:SetAttribute("Lift",(p.slow and not p.crash or p.keepLift) and p.stats.lift or math.max(p.gentle and 1 or 0,Rules.lift(p.model:GetAttribute("Lift"),p.stats.lift,p.liftDrain)));p.liftDrain=0
    if p.boostDrain>0 then p.model:SetAttribute("Boost",math.max(p.gentle and .01 or 0,p.model:GetAttribute("Boost")-p.boostDrain));p.boostDrain=0 end
   end
   -- (between rounds too: a plane could sit under the map all break, and was folded two seconds into the round)
   if not p.pin and self:outOfRoom(p.body.Position,p.area) and self:bringBack(p,"outside",now) then continue end
   local localPos=place.boundsCF:PointToObjectSpace(p.body.Position)
   local outside=math.abs(localPos.X)>place.boundsSize.X/2+12 or (localPos.Y>place.boundsSize.Y/2+(place.headroom or 0)+12 or localPos.Y<-place.boundsSize.Y/2-12) or math.abs(localPos.Z)>place.boundsSize.Z/2+12
   if outside and not p.pin then p.outSince=p.outSince or now;say(p,"turnBack") elseif p.outSince then p.outSince=nil;p.model:SetAttribute("Message","") end
   -- Flight School planes too (Alan 2026-10-28: one slid out to the playground and was stuck there): back to the desk.
   if p.outSince and now-p.outSince>Gameplay.combat.bounds_grace_seconds and not self:calm(p) then self:destroy(p,{kind="bounds"},"bounds");continue end
   -- Blink check every step (2026-10-17): a teleport and back inside the 0.25 s window. It compares against the last
   -- position the server saw change, over the time since, so bursty replication can't trip it.
   -- ponytail: one generous speed cap (2.5x cruise + 40) catches blinks only; the 0.25 s check still judges speed.
   if p.player then
    local pos=p.body.Position
    if pos~=p.seenPos then
     p.quiet=math.clamp(now-(p.seenAt or now),p.quiet or 0,10)
     if p.seenPos and (pos-p.seenPos).Magnitude>(p.stats.speed*2.5+40)*(now-p.seenAt)+16 then p.blink=true end
     p.seenPos,p.seenAt=pos,now
    end
   end
   if p.player and (now-p.checkAt>=.25 or p.blink) then
    p.blink=nil
    local elapsed=now-p.checkAt;local cf=p.body.CFrame
    -- The booster's extra speed only counts while it is (or just was) firing (2026-10-17 audit: it was always on).
    local cruise=p.stats.speed*(now-(p.boostedAt or -math.huge)<1 and (p.goldBoost and GoldRushRules.NUMBERS.dash_speed or utility and utility.speed_factor) or 1)*(1+(now<(p.pickupUntil or 0)+1 and p.pickupBonus or 0))*(now<(p.windAt or -math.huge)+1 and 1+Gameplay.world.ducts.blower.wind or 1)
    -- A short grace after boosting covers the client hearing late that the boost ran out.
    local empty=p.model:GetAttribute("Lift")<=0 and now-(p.boostedAt or -math.huge)>.6
    if empty and not p.emptySince then p.emptySince,p.emptyY,p.emptyUp=now,p.checkCFrame.Y,0 end
    if not empty then p.emptySince=nil end
    if empty then p.emptyUp+=(p.model:GetAttribute("Updraft") or 0)*elapsed end
    local wrong=not Rules.movementAllowed(p.checkCFrame.Position,cf.Position,p.body.AssemblyLinearVelocity,elapsed,cruise*(empty and Gameplay.flight.glide_max_speed_factor or Gameplay.flight.lift_dive_max_speed_factor)) and "speed"
     or now-(p.bouncedAt or -math.huge)>Gameplay.combat.beginner_wall.again_seconds and not Rules.turnAllowed(p.checkCFrame.LookVector,cf.LookVector,elapsed,p.stats.turn) and "turn" -- (a wall just turned it)
     or empty and not Rules.climbAllowed(cf.Y,p.emptyY,cruise,now-p.emptySince,p.emptyUp) and "climb"
    p.checkAt=now
    if not wrong then p.checkCFrame=cf;p.corrections,p.quiet=0,0
    else
     -- A client that keeps ignoring the correction is cheating (or hopelessly lagged): after 1.5 s of it the plane
     -- is lost, like leaving the room. One lag spike only snaps it back.
     p.corrections=(p.corrections or 0)+1
     if p.corrections==1 then self:putBack(p,wrong,now) end
     if p.corrections>=6 then self:destroy(p,{kind="unfolded"},"bounds");continue end
     -- Lag or a bad client: put the plane back where it last flew legally instead of killing it.
     p.body.CFrame=p.checkCFrame;p.body.AssemblyLinearVelocity=p.checkCFrame.LookVector*p.stats.speed
     p.lastPosition,p.lastCFrame,p.seenPos,p.seenAt=p.checkCFrame.Position,p.checkCFrame,p.checkCFrame.Position,now
     -- Count the empty-Lift climb limit again from the corrected spot, or the old spot fails too and every check snaps.
     if empty then p.emptySince,p.emptyY,p.emptyUp=now,p.checkCFrame.Y,0 end
     say(p,"wobble")
     continue
    end
   end
   p.regionClock+=dt
   if p.regionClock>=.1 then p.regionClock%=.1;self:regionsFor(p,now) end
   if p.model:GetAttribute("State")~="FLYING" then continue end
   -- ponytail: overlap each frame, no sweep. A plane is ~15 studs long and moves under 10 per update, so it
   -- cannot skip through the room's solid parts; a frozen screen's jump is caught there (Rules.wallBetween) and by bringBack.
   local part,normal=self:contact(p)
   if part then self:impact(p,normal,part,now,dt)
   elseif now-(p.freeAt or -math.huge)>=.5 and not self:outOfRoom(p.body.Position,p.area) then p.freeWas,p.free,p.freeAt=p.free,p.body.CFrame,now end
   if p.lastPosition and p.body.Position.Y>Gameplay.world.ducts.floor_y then
    for i,frame in ipairs(self.ductFans) do
     local push=DuctRules.fanClip(frame:PointToObjectSpace(p.lastPosition),frame:PointToObjectSpace(p.body.Position),DuctRules.fanAngle(now,i))
     if push then self:fanHit(p,frame:VectorToWorldSpace(push),now) end
    end
   end
   if train and p.model:GetAttribute("State")=="FLYING" then
    -- The train is solid like a building (Alan 2026-10-16): a skim scrapes, a hard hit or the train running into you crashes.
    -- Every corner of the plane's parts (wingtips, nose, tail fin) counts, checked only when the train is near.
    local points,near={p.body.Position},false
    for _,car in ipairs(train) do near=near or (car.cframe.Position-p.body.Position).Magnitude<car.size.Magnitude/2+40 end
    local colliders=near and p.model:FindFirstChild("Colliders")
    for _,piece in ipairs(colliders and colliders:GetChildren() or {}) do
     for i=0,7 do table.insert(points,piece.CFrame*(piece.Size*Vector3.new(i%2-.5,(i//2)%2-.5,i//4-.5))) end
    end
    local moving=near and {}
    for i in ipairs(moving and train or {}) do moving[i]=MonorailRules.velocity(i,now,p.area and p.area.cars) end
    local car,normal=MonorailRules.hit(train,points,p.previousVelocity or p.body.AssemblyLinearVelocity,moving)
    if car then
     self.trainCars=self.trainCars or self.room:FindFirstChild("MonorailTrain",true)
     -- The front of the moving train running into a plane (a T-bone, or catching a slow plane from behind) kills at
     -- once (Alan 2026-10-18); everywhere else the train is a building wall.
     local pushed=math.max(0,MonorailRules.velocity(car,now,p.area and p.area.cars):Dot(normal))
     if pushed>Gameplay.world.monorail.nose_kill_speed then pushed=math.huge end
     self:impact(p,normal,self.trainCars and self.trainCars:FindFirstChild("car-"..car) or p.body,now,dt,pushed)
    end
   end
   if self.day and self.day.blimp and p.model:GetAttribute("State")=="FLYING" then -- (the cardboard blimp is a building too: BlimpFlight)
    local normal=self.day.blimp:touch(p)
    if normal then self:impact(p,normal,self.day.blimp.part,now,dt) end
   end
   if p.model:GetAttribute("State")~="FLYING" then continue end
   if now-p.lastContact>.6 then
    -- Near enough by distance, then the exact shapes decide. (Root is a thin 8 x 1.2 x 10 slab: waiting for two Roots
    -- to overlap meant planes flew through each other, Alan 2026-11-06.)
    -- ponytail: every pair, every step; 12 planes is 66 distance checks. Overlap only, no sweep (see above).
    for _,q in pairs(self.pilots) do
     if self:rivals(p,q) and not (screens and (p.player==nil)~=(q.player==nil)) and now-q.lastContact>.6
      and (q.body.Position-p.body.Position).Magnitude<RAM_NEAR_STUDS and (self:touching(p,q)
       or Rules.closestPass(q.body.Position-p.body.Position,q.body.AssemblyLinearVelocity-p.body.AssemblyLinearVelocity,RAM_PASS_SECONDS)<RAM_PASS_STUDS) then
      self:ram(p,q,now);break
     end
    end
   end
   p.lastPosition,p.lastCFrame=p.body.Position,p.body.CFrame;p.previousVelocity=p.body.AssemblyLinearVelocity
  end
 end
end
-- A small map of its own for a few people (SmallTown): put up far outside the classroom, sent to them alone, gone once the last has left.
-- Returns its area (its `seats` are its desks' numbers here), for Service:add's `area` and `seat`. Yields for about half a second.
local AREA_AT,AREA_APART=Vector3.new(9000,0,0),3000 -- studs
function Service:openArea(name,players)
 local slot=1;while self.areas[slot] do slot+=1 end
 self.areaSerial=(self.areaSerial or 0)+1;self.areas[slot]={} -- (the place is taken while it is being made)
 local area=SmallTown.build(name,AREA_AT+Vector3.new((slot-1)*AREA_APART,0,0),self.areaSerial,self.room,self.town[2],function(model)
  model.Parent=self.towns
  for _,player in players do if player.Parent then model:AddPersistentPlayer(player) end end
 end)
 self.areas[slot]=area;area.slot=slot;area.seats={};area.model:SetAttribute("Slot",slot)
 for _,desk in area.desks do local n=self.roomDesks+1;while self.desks[n] do n+=1 end;self.desks[n]=desk;table.insert(area.seats,n) end
 return area
end
function Service:leaveArea(area)
 for _,p in pairs(self.pilots) do if p.area==area then return end end
 if area.kept or self.areas[area.slot]~=area then return end -- (kept: a Crash Course between two of its parts, RoundRuntime:courseMap)
 for _,n in area.seats do self.desks[n]=nil end
 task.spawn(function()
  area.model:Destroy()
  for _,bit in area.bits do task.wait();bit:Destroy() end
  self.areas[area.slot]=nil
 end)
end
-- The town goes to this player now (their menu pictures are in, or 30 s passed); asked once per player.
function Service:sendTown(player)
 if not player.Parent or player:GetAttribute("TownSent") then return end
 player:SetAttribute("TownSent",true)
 for _,model in self.town do model:AddPersistentPlayer(player) end
end
return Service
