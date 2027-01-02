-- Connect the tested match rules to native flight and authoritative combat.
local Players=game:GetService("Players")
local GroupService=game:GetService("GroupService")
local Run=game:GetService("RunService")
local Http=game:GetService("HttpService")
local Analytics=game:GetService("AnalyticsService")
local Telemetry=require(script.Parent.Telemetry)
local MatchRecord=require(script.Parent.MatchRecord)
local Root=game.ReplicatedStorage.FlyFightPaper
local Balance=require(Root.Shared.Balance)
local testing=require(Root.Shared.ServiceRules).testing(Run:IsStudio(),game.GameId) -- the Dev menu's match tools work here
local Match=require(script.Parent.MatchService)
local MatchRules=require(game.ReplicatedStorage.FlyFightPaper.Shared.MatchRules)
local Config=require(Root.Generated.Gameplay)
local Economy=require(Root.Generated.Economy)
local EconomyRules=require(Root.Shared.EconomyRules)
local REACT=Config.rounds.reactions
local CROWD=Config.rounds.crowd
local ServerConfig=require(Root.Generated.Server)
local ServiceRules=require(Root.Shared.ServiceRules)
local RewardQueue=require(script.Parent.RewardQueue)
local Course=require(Root.Shared.TrainingCourse)
local RangeStage=require(script.Parent.RangeStage)
local LoadLog=require(script.Parent.LoadLog)
local Loadouts=require(Root.Shared.WeaponLoadouts)
local Schema=require(Root.Shared.ProfileSchema)
local Missions=require(Root.Shared.Missions)
local Playtime=require(Root.Shared.PlaytimeRules)
local Ranks=require(Root.Shared.Ranks)
local Rating=require(Root.Shared.PilotRating)
local RankPoints=require(Root.Shared.RankPoints)
local PilotForm=require(Root.Shared.PilotForm)
local Beginner=require(Root.Shared.BeginnerRules)
local FlightPay=require(Root.Shared.FlightPay)
local Looks=require(Root.Shared.LooksRules)
local BuilderModel=require(Root.Shared.BuilderModel)
local WALL_GRACE_SECONDS=2 -- ponytail: a fixed grace; move to config/gameplay.json if it needs tuning
local held,heldSince=0,nil -- how long the round has waited for lessons in this room (lessonRoom), and since when
local function roundNow() return (heldSince or os.clock())-held end -- the match's own clock: everything told to the engine uses it, never os.clock()
local Runtime={};Runtime.__index=Runtime
function Runtime.new(flight,combat,bots,profiles,commerce)
 local self=setmetatable({flight=flight,combat=combat,bots=bots,profiles=profiles,joined={},sequence=0,earningCursor=0,clock=0,finished=false,playtimePending=setmetatable({},{__mode="k"}),playtimeTouch=setmetatable({},{__mode="k"}),idleFrom=setmetatable({},{__mode="k"})},Runtime)
 self.matchmaking=require(script.Parent.Matchmaking).new(profiles)
 self.voice=require(script.Parent.VoiceService).new()
 local kept=not Run:IsStudio() and select(2,pcall(function() return game:GetService("MemoryStoreService"):GetHashMap("AimSkill") end))
 self.aim=require(script.Parent.AimTuner).new(typeof(kept)=="Instance" and kept or nil)
 self.engine=Match.new({clock={now=roundNow},config=Config,economy=Economy,sessionId=Http:GenerateGUID(false):gsub("%-",""):sub(1,12),seed=ServerConfig.round.seed,
  allowStudioTestUsers=Run:IsStudio(),combatDrainState=function() return {through=roundNow(),blocked=false} end,
  onScoringMoment=function(userId,kind,detail)
   local player=Players:GetPlayerByUserId(userId)
   if player then pcall(Telemetry.event,player,kind,1,"Mode - "..self.engine.round.mode,detail) end
  end})
 self.bots.match=self.engine
 self.duels=require(script.Parent.DuelService).new(self);self.lobby=require(script.Parent.DuelLobby).new(self)
 self.day=require(script.Parent.DayModes).new(self)
 self.ballot=require(script.Parent.Ballot).new(self,self.hangar)
 self.closed,self.ready={},{}
 flight.onBreak=function(p) if p.duel then self.duels:ready(p);return true end;return self:breakReady(p) end
 if Run:IsStudio() then
  local status=Instance.new("BindableFunction");status.Name="MatchStatus";status.Parent=game.ServerStorage
  status.OnInvoke=function()return self.engine:snapshot(),self.engine.round and self.engine.round.lifeBounds,self.rejections,{records=flight.records,lastRound=self.lastRound,elapsed=self.engine.round and self.engine.now-self.engine.round.startedAt,fired=combat.totalFired,hits=combat.totalHits,liveShots=combat.shotCount,peakShots=combat.peakShots,refusedShots=combat.refusedShots,flightMs=flight.lastWorkMs,combatMs=combat.lastWorkMs,botMs=bots.lastWorkMs} end
 end
 self.view=Instance.new("RemoteEvent");self.view.Name="RoundView";self.view.Parent=Root
 self.profileView=Instance.new("RemoteEvent");self.profileView.Name="ProfileView";self.profileView.Parent=Root
 self.missionsFinished=Instance.new("RemoteEvent");self.missionsFinished.Name="MissionsFinished";self.missionsFinished.Parent=Root
 profiles.onMissionsFinished=function(player,finished) self.missionsFinished:FireClient(player,finished) end
 self.action=Instance.new("RemoteEvent");self.action.Name="RoundAction";self.action.Parent=Root
 self.hangar=require(script.Parent.HangarService).new(flight,profiles,commerce,{unix=require(Root.Shared.DevClock).unix})
 self.hangar.onAnswer=function(player) self:sendProfile(player) end
 -- The picked plane's key in the save's looks.worn and the skin and trail it wears (nil = none). range: a Range build.
 flight.selectedLooks=function(player,range)
  local profile=profiles:view(player)
  if not profile then return nil end
  local class=player:GetAttribute("SelectedClass")
  local key=range and "range"..(player:GetAttribute("RangeSlot") or profile.rangeSlot) or class and "class:"..class or "loadout"..(player:GetAttribute("SelectedPreset") or 1)
  local skin,trail=Looks.flown(profile.looks,key)
  return key,skin~="" and skin or nil,trail~="" and trail or nil
 end
 flight.selectedLoadout=function(player)
  local profile=profiles:view(player)
  if not profile then return nil end
  local class=player:GetAttribute("SelectedClass")
  return class and flight.catalog:classLoadout(class,EconomyRules.levelForXP(profile.xpMilli)) or profile.presets[player:GetAttribute("SelectedPreset") or 1].loadout
 end
 self.action.OnServerEvent:Connect(function(player,action,value)
  if type(action)~="string" then return end
  if action=="sendTown" then self.flight:sendTown(player);return end
  if action=="loadTimes" then LoadLog.save(player,value);pcall(Telemetry.join,player,value);if type(value)=="table" then pcall(MatchRecord.device,player,value.device) end return end
  if action=="skinsAhead" then -- the skins' background load times (client Hangar.warmSkins), once per visit
   if type(value)=="string" and not player:GetAttribute("SkinsLogged") then player:SetAttribute("SkinsLogged",true);LoadLog.note(player,"skins ahead "..value) end
   return
  end
  if action=="here" then self.playtimeTouch[player]=os.clock();return end -- the player pressed, moved or tapped something
  if action=="friendsPlaying" then self.matchmaking:friendsPlaying(player,value);return end -- (once, as the game starts: Bootstrap)
  if action=="mapReady" then
   if player:GetAttribute("ClassroomLoaded") then return end
   player:SetAttribute("ClassroomLoaded",true)
   profiles:mapReady(player)
   self:firstJoin(player)
   return
  end
  -- Click budget: a short burst of quick clicks always lands (a colour then a size, a preset then Save build),
  -- then one per menu_action_seconds. Overlay and the background profile refresh are passive and never spend it.
  if action~="overlay" and action~="profile" then
   local now=os.clock()
   local ok,tokens=ServiceRules.clickBudget(player:GetAttribute("MenuTokens"),player:GetAttribute("LastMenuAction"),now,ServerConfig.round.menu_action_burst,ServerConfig.round.menu_action_seconds)
   if not ok then return end
   player:SetAttribute("MenuTokens",tokens);player:SetAttribute("LastMenuAction",now)
  end
  if action=="join" then self:join(player)
  elseif action=="duelAnswer" then self.duels:answer(player,value)
  elseif action=="duel" then self.lobby:act(player,value)
  elseif action=="vote" or action=="pickMode" then self.ballot:act(player,action,value)
  elseif action=="devDuel" and testing and player:GetAttribute("Dev")==true then -- the Dev menu's "Duel a bot"
   if type(value)=="table" then self.duels:start(value.sides or {{player},{"bot"}},value) else self.duels:start({{player},{"bot"}}) end
  elseif action=="devWin" and testing and player:GetAttribute("Dev")==true then self.duels:devWin(player)
  elseif action=="bounty" then
   local ok,why=self:setPlayerBounty(player,value)
   if not ok then Root.CombatEvents:FireClient(player,{{kind="bountyNo",text=why}}) end
  elseif action=="duelAsk" or action=="duelReply" then
   local key=flight.pilots[player] and flight.pilots[player].id
   if not key then return end
   local ok,why
   if action=="duelAsk" then ok,why=self:askDuel(key,value) else ok,why=self:answerDuel(key,value==true) end
   if not ok then self:tell(key,{kind="duelNo",text=why}) end
  elseif action=="clap" or action=="throw" or action=="throwBack" then
   local pilot=flight.pilots[player]
   if pilot then self:crowdAct(pilot.id,action,value) end
  elseif action=="react" then
   local pilot=flight.pilots[player]
   if pilot then self:react(pilot.id,value) end
  elseif action=="mute" and type(value)=="table" and type(value.id)=="string" then
   if value.id=="all" or flight.byId[value.id] or not value.on then
    self.voice:mute(player,value.id,value.on==true)
    if value.on==true then pcall(Telemetry.event,player,"Voice",1,"Step - "..(value.id=="all" and "muted all" or "muted one")) end
   end
  elseif action=="doubleMatch" then self:doubleMatch(player)
  elseif action=="beginnerChoice" then self.matchmaking:beginnerChoice(player,value) -- (the friend message: client BeginnerMatch)
  elseif action=="devBeginnerOffer" and Run:IsStudio() and player:GetAttribute("Dev")==true then player:SetAttribute("BeginnerOffer",player.UserId)
  elseif action=="devForgiving" and testing and player:GetAttribute("Dev")==true then -- the Dev menu's "Beginner walls"
   Root:SetAttribute("RoomClass",Root:GetAttribute("RoomClass")~="rookie" and "rookie" or "regular")
  elseif action=="devTakedowns" and testing and player:GetAttribute("Dev")==true then
   -- The Dev menu's "Beginner bots" (Alan 2026-12-22: "I'd like a way to test it in FFP"): this room is a beginner room and you
   -- have 0, 5, then 15 takedowns, counting on from there; then the room and your own number as they were. At once, in the air too.
   local now=player:GetAttribute("DevTakedowns")
   if now==nil then self.roomWas=Root:GetAttribute("RoomClass") end
   local to=now==nil and 0 or now==0 and 5 or now==5 and 15 or nil
   player:SetAttribute("DevTakedowns",to);Root:SetAttribute("RoomClass",if to then "rookie" else self.roomWas)
   local p=flight.pilots[player];if p then p.takedowns,self.aim.of[player]=nil,nil;self:countTakedowns(p) end
  elseif action=="devRams" and testing and player:GetAttribute("Dev")==true then -- the Dev menu's "Ramming bots": your screen or today's rule
   Root:SetAttribute("ScreenRams",Root:GetAttribute("ScreenRams")~="on" and "on" or nil)
  elseif action=="devStraight" and testing and player:GetAttribute("Dev")==true then Root:SetAttribute("DevStraight",not Root:GetAttribute("DevStraight") or nil) -- (BotService:steer)
  elseif action=="devRamBot" and testing and player:GetAttribute("Dev")==true then self:devRamBot(player,value)
  elseif action=="devPilotLevel" and testing and player:GetAttribute("Dev")==true then
   -- Studio: play at bot level 1, 2.5, 4 or 5, then the saved one again (pilotRating). The bots are dealt again at once.
   local now=player:GetAttribute("DevPilotLevel")
   player:SetAttribute("DevPilotLevel",now==nil and 1 or now==1 and 2.5 or now==2.5 and 4 or now==4 and 5 or nil)
   local profile=self.profiles:view(player);if profile then self:pilotRating(player,profile) end
   self:dealBotsAgain()
  elseif action=="devCardboard" and testing and player:GetAttribute("Dev")==true then -- (BotService.deal)
   Root:SetAttribute("DevCardboard",not Root:GetAttribute("DevCardboard") or nil);self:dealBotsAgain()
  elseif action=="devSmallMap" and testing and player:GetAttribute("Dev")==true and require(Root.Shared.SmallMaps)[value] then self:smallMap(player,value)
  elseif action=="devMark" and testing and player:GetAttribute("Dev")==true then
   self:devMark(player,value)
  elseif action=="devBots" and testing and player:GetAttribute("Dev")==true then
   -- Studio: bots in the match (BotService:fill): all, 1, 2, 3, 5, none, then all again; at once, and in every match after.
   local next={[-1]=1,[1]=2,[2]=3,[3]=5,[5]=0}
   Root:SetAttribute("DevBots",next[Root:GetAttribute("DevBots") or -1])
   self.bots:fill()
  elseif action=="devTest" and (player:GetAttribute("Dev")==true or profiles.isTester(player)) and (value=="all" or value=="paper" or value=="off" or value=="new" and testing or (value=="code" or value=="triple") and player:GetAttribute("Dev")==true) then
   -- The test account, live too (ProfileRuntime:testAccount): the owner and the listed testers, only at the main menu, so no
   -- match is flown half on each.
   if not self:atMenu(player) or not player:GetAttribute("ClassroomLoaded") then return end
   self:flushPlaytime(player)
   if profiles:testAccount(player,value) then
    if testing and value~="code" and value~="triple" then -- a brand-new player starts in a beginner room, with nothing picked; back on your own account, yours
     if value=="new" then player:SetAttribute("SelectedPreset",nil);player:SetAttribute("SelectedClass",nil) end
     self.matchmaking:testRoom(player)
     if Root:GetAttribute("RoomClass")=="rookie" then self.engine:shorten() end -- (your own 6-minute match went on in the "beginner" room, Alan 2026-12-24)
     self:pilotRating(player,profiles:view(player))
    end
    self:sendProfile(player)
   else player:SetAttribute("MenuMessage","Saving is busy. Try again shortly.") end
  elseif action=="devNumbers" and testing and player:GetAttribute("Dev")==true then
   -- The Dev menu's numbers on trial ("Staple kick"), live: one on top of the other, and kept into the next matches.
   self.trial=self.trial or {}
   for path,n in type(value)=="table" and value or {} do self.trial[path]=n end
   Root:SetAttribute("Balance",Http:JSONEncode(Balance.apply(self.trial)))
  elseif action=="devMode" and player:GetAttribute("Dev")==true and (MatchRules.mode(value) or value=="NEXTSPOT" or value=="BLIMPEND") then
   self.day.late=value=="BLIMPEND";if self.day.late then value="BLIMP" end -- (Blimp Battle, begun 40 s before its end)
   -- Studio test mode: the next round uses this mode, and a running round ends now so the switch is quick.
   -- "NEXTSPOT" (Alan 2026-10-16): Airspace with the zone held still; each click moves it to the next spot, so every
   -- spot can be seen in one round. From another mode, the first click starts an Airspace round on spot 1.
   -- In an Airspace round it only moves the zone (from the spot it is on now); in any other mode it starts one.
   local spotOnly=value=="NEXTSPOT" and self.engine.round~=nil and self.engine.round.mode=="CONTROL"
   local current=nil;if spotOnly then current=select(2,self.engine:_zone()) end
   self.engine.devZone=value=="NEXTSPOT" and (current or self.engine.devZone or 0)%#Config.rounds.control_zones+1 or nil
   -- A mode's button: as if it had been picked in the vote (Alan 2027-01-01). The match you were in counts as played.
   Root:SetAttribute("DevMode",value=="NEXTSPOT" and "CONTROL" or nil)
   if value~="NEXTSPOT" then
    self.ballot:force(value,player.DisplayName)
    local entry=self.engine.phase=="ACTIVE" and self.engine.round.participants[tostring(player.UserId)];if entry then entry.devFull=true end
   end
   if not spotOnly and (self.engine.phase=="ACTIVE") then self.engine:_close(self.engine:_clock(),"dev_mode") end
  elseif action=="endMatch" and player:GetAttribute("Dev")==true then
   -- Dev test button: end the running round now; the next mode is left as it was. Between rounds (Alan 2026-11-21: no
   -- waiting for the next one to start) `step` skips what is left of the break and ends the next round as it starts.
   -- Studio: the presser's match counts as a properly played one (tally marks, missions), so it can be tried at once.
   local pilot=testing and flight.pilots[player]
   local entry=pilot and self.engine.round and self.engine.round.participants[pilot.id]
   if entry then entry.devFull=true end
   -- "watch": three bots beat you, so you are in the winners' scene's crowd; "win": you come 1st.
   if entry and self.engine.phase=="ACTIVE" and (value=="watch" or value=="win") then
    local r,ahead=self.engine.round,0
    for _,row in pairs(r.participants) do
     local other=row~=entry and (not entry.teamId or row.teamId~=entry.teamId)
     if value=="win" and row==entry or value=="watch" and other and ahead<3 then
      row.contribution+=2000;ahead+=1
      if row.teamId then r.teams[row.teamId]+=1000 end
     end
    end
   end
   if self.engine.phase=="ACTIVE" then self.engine:_close(self.engine:_clock(),"dev_end")
   elseif self.engine.round and self.engine.phase~="ENDING" and next(self.joined) then self.devEnd=true end
  elseif action=="devFoldMe" and player:GetAttribute("Dev")==true then
   -- Dev menu "Fold cam" (Alan 2026-12-04): a real fold by the nearest flying enemy bot, through the normal hit, so
   -- the fold cam runs exactly as in a match. From the desk the plane launches first and is folded once it flies.
   local me=flight.pilots[player];if not me or me.devFold then return end
   me.devFold=true
   task.spawn(function()
    if me.model:GetAttribute("State")=="DESK" then flight:launch(me) end
    local deadline=os.clock()+15
    while me.model:GetAttribute("State")~="FLYING" and os.clock()<deadline do task.wait(0.2) end
    me.devFold=nil
    if me.model:GetAttribute("State")~="FLYING" then return end
    local bot,best
    for _,other in pairs(flight.pilots) do
     if other.kind=="bot" and other.model:GetAttribute("State")=="FLYING" and combat:enemy(other,me) then
      local far=(other.body.Position-me.body.Position).Magnitude
      if not best or far<best then bot,best=other,far end
     end
    end
    if not bot then return end
    if value=="rival" and testing then self:devMark(player,"rival",bot) end -- "Rival folds you": the one about to
    local weapon
    if value=="paid" then -- "Fold cam, paid gun": the lowest-level paid gun you don't have names the fold (bots rarely carry one)
     local owns=(self.profiles:view(player) or {}).ownership or {};local best
     for _,w in flight.catalog.weapons do
      if w.paper_price>0 and not owns[w.id] and (not best or w.min_level<best.min_level) then best=w end
     end
     weapon=best and best.id
    end
    self:devHit(bot,me,weapon)
   end)
  elseif action=="devFoldBot" and player:GetAttribute("Dev")==true then
   -- Dev menu "Fold a bot" (2026-12-04): you fold a flying enemy bot through the normal hit, so the first fold
   -- (FirstFold) can be seen without hunting: the nearest one ahead of you (on screen) if one comes within 15 s,
   -- else the nearest. From the desk the plane launches first. A bot with a bounty or MOST WANTED on it goes first.
   local me=flight.pilots[player];if not me or me.devFold then return end
   me.devFold=true
   task.spawn(function()
    if me.model:GetAttribute("State")=="DESK" then flight:launch(me) end
    local deadline,bot=os.clock()+15,nil
    repeat
     task.wait(0.2)
     local best,nearest,closest
     for _,other in pairs(flight.pilots) do
      if me.model:GetAttribute("State")=="FLYING" and other.kind=="bot" and other.model:GetAttribute("State")=="FLYING" and combat:enemy(me,other) then
       local to=other.body.Position-me.body.Position
       if to.Magnitude<350 and me.body.CFrame.LookVector:Dot(to.Unit)>0.8 and (not best or to.Magnitude<best) then bot,best=other,to.Magnitude end
       if not closest or to.Magnitude<closest then nearest,closest=other,to.Magnitude end
       if other.model:GetAttribute("Wanted") or other.model:GetAttribute("Bounty") then bot,best=other,0 end
      end
     end
     if not bot and os.clock()>=deadline then bot=nearest end
    until bot or os.clock()>=deadline+1
    me.devFold=nil
    if not bot then return end
    self:devHit(me,bot)
   end)
  elseif action=="practice" then self:practice(player,value)
  elseif action=="lesson" then self:lesson(player,value)
  elseif action=="courseMap" then if value==true then self:courseMap(player) else self:dropMap(player) end -- (the first desk's question is being read, or was answered with a no)
  elseif action=="range" and type(value)=="string" then self:rangeAction(player,value)
  elseif action=="practiceDone" then
   if flight.pilots[player] and flight.pilots[player].practice then self:withdraw(player) end
   self:lessonRoom(false) -- a real practice room sends the player on to a match room instead
   self:dropMap(player)
   if value~="menu" then self:join(player) end -- "menu": the player left the lesson for the menu, not a match
   bots:fill()
  elseif action=="lessonDone" and value=="crash" then
   -- The Crash Course's end: its chest, once (ProfileService crashChest). Steps may be skipped, so what is checked is the room, the
   -- last part being flown now, and that the course wasn't started a moment ago.
   local p,profile=flight.pilots[player],self.profiles:view(player)
   local map=self.maps and self.maps[player]
   if p and p.lessonIs=="crash3" and map and map.hangar and profile and not profile.lessons.crash then
    if self.matchmaking:isTutorialRoom() then player:SetAttribute("CoursePrize",true) end -- (opened in the match room they go on to: MatchmakingAdapter)
    self:reward(player.UserId,"crash:"..player.UserId,{kind="crashChest"},nil,function() self:sendProfile(player) end)
    pcall(Telemetry.event,player,"LessonFinished",1,"Lesson - crash")
   end
  elseif action=="lessonDone" and value=="build" then
   -- Build your plane (BuildLesson): the Paper for its upgrade, once, to whoever has finished a match. It is given in the match room.
   local profile=self.profiles:view(player)
   if profile and profile.statistics.matches>=1 and not profile.lessons.build then
    self:reward(player.UserId,"lesson:build:"..player.UserId,{kind="lessonGift",lesson="build"},nil,function() self:sendProfile(player) end)
   end
  elseif action=="lessonDone" and Schema.PAID_LESSONS[value] then
   -- A lesson's end card: its tick and its Paper, once (ProfileService lessonGift). Checked like the Crash Course's.
   local p,profile=flight.pilots[player],self.profiles:view(player)
   if p and p.lessonIs==value and os.clock()-p.lessonAt>30 and self:tutorialRoom() and profile and not profile.lessons[value] then
    self:reward(player.UserId,"lesson:"..value..":"..player.UserId,{kind="lessonGift",lesson=value},nil,function() self:sendProfile(player) end)
    pcall(Telemetry.event,player,"LessonFinished",1,"Lesson - "..value)
   end
  elseif action=="lessonDone" and Schema.LESSONS[value] then
   -- A tip that was shown, or a gift's note read: no rewards, so the client's word is enough (the server only checks the name and the room).
   local profile=self.profiles:view(player)
   local p=flight.pilots[player]
   if profile and (self:tutorialRoom() or Schema.TIPS[value] or p and p.lessonIs==value) and not profile.lessons[value] then -- Match Tips: any room
    self.profiles:enqueue(player,{kind="lessonDone",lesson=value},nil,function(ok) if ok then self:sendProfile(player) end end)
    pcall(Telemetry.event,player,"LessonFinished",1,"Lesson - "..value)
   end
  elseif action=="unlocksSeen" and type(value)=="number" then
   local profile=self.profiles:view(player)
   if profile and value%1==0 and value>profile.unlocksSeen then
    self.profiles:enqueue(player,{kind="unlocksSeen",level=value},nil,function(ok) if ok then self:sendProfile(player) end end)
   end
  elseif action=="withdraw" and value==true then self:withdraw(player)
  elseif action=="overlay" and type(value)=="boolean" then
   local p=flight.pilots[player];if p then p.overlay=value;if value then combat:trigger(p,1,false);combat:trigger(p,2,false) end end
  elseif action=="service" and type(value)=="string" then
   local p=flight.pilots[player];if p and flight.onService then flight.onService(p,value) end
  elseif action=="profile" then
   -- Not in the click budget (the client refreshes every 3 s), but at most once a second per player.
   if os.clock()-(player:GetAttribute("LastProfileAt") or -math.huge)>=1 then player:SetAttribute("LastProfileAt",os.clock());self:sendProfile(player,value=="tick") end
  elseif action=="groupJoined" then -- the client's join prompt said yes: check and pay (at most every 10 s)
   if os.clock()-(player:GetAttribute("GroupCheckedAt") or -math.huge)>=10 then
    player:SetAttribute("GroupCheckedAt",os.clock())
    -- Studio's dev test (Dev menu > Free chest): the same check, paid again even though this save has had it
    self:checkGroup(player,3,value==true and Run:IsStudio() and player:GetAttribute("Dev")==true)
   end
  elseif action=="cardClosed" then self:cardClosed(player)
  else self.hangar:handle(player,action,value) end
 end)
 Players.PlayerRemoving:Connect(function(player)
  self:dropMap(player)
  self.joined[player]=nil;self.aim:leave(player)
  if self.engine.round and self.engine.phase=="ACTIVE" then self.engine:disconnect(tostring(player.UserId)) end -- (from the menu too, where there is no plane to remove)
 end)
 -- Who is a Roblox friend of whom here (the friends' Paper bonus, Alan 2026-11-30), asked once per pair as players
 -- arrive: IsFriendsWith waits on the web, too slow for the moment a match settles. ponytail: pairs kept for the server's life.
 self.friendPairs={}
 require(script.Parent.Testers).start(function() for _,player in Players:GetPlayers() do self:markTester(player) end end)
 local function meet(player)
  self:markTester(player)
  self.voice:unpack(player,player:GetJoinData().TeleportData) -- (moved here from another room: their mutes come along)
  for _,other in Players:GetPlayers() do
   if other~=player then task.spawn(function()
    local ok,yes=pcall(player.IsFriendsWith,player,other.UserId)
    if ok and yes then self.friendPairs[player.UserId..":"..other.UserId]=true;self.friendPairs[other.UserId..":"..player.UserId]=true end
   end) end
  end
  task.spawn(function() -- first minutes, step 1 (the save loads in a moment)
   local deadline=os.clock()+30
   while player.Parent and not self.profiles:view(player) and os.clock()<deadline do task.wait(.5) end
   if player.Parent then self:firstMinutes(player,1) end
   -- The room move, decided as soon as the save is in, while the first loading screen is still up (it used to wait for
   -- the client's mapReady, sent after the menu showed: Alan's phone, v1958, saw the menu, then the move's screen).
   if player.Parent and self.matchmaking then self.matchmaking:arrived(player) end
   player:SetAttribute("RoomSettled",true) -- (a move has set Routing first) the first loading screen may go: Loading.run
  end)
 end
 Players.PlayerAdded:Connect(meet);for _,player in Players:GetPlayers() do meet(player) end
 self.hangar.reward=function(...) self:reward(...) end
 self.hangar.firstMinutes=function(...) self:firstMinutes(...) end -- (an earned chest opened: step 8) -- (an opened invite chest thanks the inviter: HangarService)
 flight.onRemoved=function(p,cause)
  self:returnBounties(p.id);self:dropDuels(p.id)
  if self.engine.phase=="ACTIVE" then
   -- Left a match before its end (telemetry): minutes in, and to the menu or out of the game.
   local r=self.engine.round
   if typeof(p.player)=="Instance" and p.identity and not p.practice and r then
    pcall(Telemetry.event,p.player,"MatchLeft",math.floor((self.engine.now-(r.startedAt or self.engine.now))/60),"Mode - "..tostring(r.mode),cause=="departure" and "How - left game" or "How - menu")
    -- Leaving the game for good: their weapons' numbers now (those who go to the menu get theirs when the match ends).
    local s=self.missionStats and self.missionStats[p.id]
    if s and cause=="departure" then pcall(Telemetry.gear,p.player,r.mode,s.byGear,s) end
   end
   if p.identity and not p.practice then self:note("leave",p,cause=="departure" and "game" or p.kind=="human" and "menu" or "room",workspace:GetServerTimeNow()) end
   self:payFlight(p)
   if p.kind=="human" and cause~="departure" then self.engine:withdraw(p.id) else self.engine:disconnect(p.id) end
   if p.identity and not p.practice then self:saveLeaver(p.id) end
  elseif self.engine.round then self.engine:clearRival(p.id)
  end
  self:scoringAttributes()
  if p.player then self:rivalAttributes(p.player,p.id) end
 end
 flight.onLaunch=function(player) self:firstMinutes(player,4) end
 combat.onDamage=function(...) self:combatDamage(...) end
 combat.onShot=function(p,weapon) self:tally(p,"shots",weapon,1);self:aimNote(p,"shot");if p.identity and self.engine.phase=="ACTIVE" then self:note("shot",p,weapon) end end
 flight.onPickup=function(p) local s=self:missionStat(p);if s then s.boosts+=1 end;self:flightEarn(p,"bolt",1) end
 flight.onRefill=function(p) if p.identity then self:note("refill",p);self:flightEarn(p,"lift",1) end end
 profiles.onBountyLeave=function(player) self:returnBounties(tostring(player.UserId)) end
 combat.onDeath=function(...) return self:combatDeath(...) end
 -- To the menu mid-match, then out of the game: their weapons' numbers go now (the match's end won't find them).
 Players.PlayerRemoving:Connect(function(player)
  local r,s=self.engine.round,self.missionStats and self.missionStats[tostring(player.UserId)]
  if self:note("gone",player)==true and r and s then pcall(Telemetry.gear,player,r.mode,s.byGear,s) end
 end)
 -- The server closes mid-match (the last player left): the match record so far is still worth keeping.
 game:BindToClose(function()
  local round=self.engine.round
  if round and self.engine.phase=="ACTIVE" and not Run:IsStudio() then self:note("save",workspace:GetServerTimeNow(),nil,round.earnings) end
 end)
 Run.Heartbeat:Connect(function(dt) self:step(dt) end)
 flight.active=false;bots.enabled=false;combat.enabled=false
 return self
end
-- The match record (MatchRecord: what tools/read_matches.py balances by). A fault in it must never reach the match.
function Runtime:note(what,...)
 local record=self.record
 if not record then return end
 local ok,answer=pcall(record[what],record,...)
 if not ok and not self.noteFault then self.noteFault=true;warn("Match record: "..tostring(answer)) end
 return ok and answer
end
function Runtime:combatDamage(attacker,victim,amount,at,weapon,soak,locked)
 if victim.duel then self.duels:hit(attacker,victim,amount);return end
 if self.day then self.day:hit(attacker,victim) end
 if attacker~=victim and victim.identity then self:flightEarn(attacker,"hit",amount) end
 if attacker.identity and victim.identity and self.engine.phase=="ACTIVE" then self:note("hit",attacker,victim,amount,weapon,soak,locked,workspace:GetServerTimeNow()) end
 self:combatEvent("weaponDamage",victim,{attacker=attacker.identity,amount=amount,
  posthumous=attacker.model:GetAttribute("State")=="DESTROYED",attackerDamageCount=attacker.damageCount or 0,
  victimDamageCount=victim.damageCount or 0,victimFull=victim.model:GetAttribute("Health")==victim.model:GetAttribute("MaxHealth")})
 -- Time to fold: each attacker's first hit on this life of the victim.
 local key=victim.id..":"..tostring(victim.identity and victim.identity.lifeId)
 self.firstHits=self.firstHits or {};self.firstHits[key]=self.firstHits[key] or {}
 self.firstHits[key][attacker.id]=self.firstHits[key][attacker.id] or os.clock()
 self:gearCount(attacker,weapon,"damage",amount)
 if not soak then self:tally(attacker,"hits",weapon,1);self:aimNote(attacker,"hit") end -- (a stuck spitball's soak is damage, not a hit)
end
local NO_DEATH={fresh="fresh",vacancy="vacancy",round_end="round_end"}
function Runtime:combatDeath(victim,cause,killer,assists,history,damage,total,finisher,far,facts)
 if victim.duel then self.duels:down(victim,killer);return end
 local identities={}
 local function identity(id)
  for i=#history,1,-1 do if history[i].attacker==id and history[i].identity then return history[i].identity end end
  local actor=self.flight.byId[id];return actor and actor.identity
 end
 for _,id in ipairs(assists) do
  local value=identity(id)
  if value then
   value=table.clone(value);value.share=total>0 and (damage[id] or 0)/total or 0;value.finisher=id==finisher or nil
   table.insert(identities,value)
  end
 end
 facts=facts or {}
 facts.killer=if facts.rammed then self.flight.byId[killer].identity else killer and identity(killer)
 facts.assists,facts.far,facts.reason=identities,far or nil,cause=="fresh" and "fresh_plane" or cause
 if victim.team then
  facts.flying={}
  for _,pilot in pairs(self.flight.byId) do
   if pilot.identity and pilot.model:GetAttribute("State")=="FLYING" then facts.flying[pilot.id]=pilot.identity.lifeId end
  end
 end
 local bounty=self:combatEvent("lifeEnded",victim,facts)
 if self.day and not NO_DEATH[cause] then self.day:down(victim,facts.rammed and killer or facts.killer and facts.killer.actorId) end
 -- Time to fold (telemetry, Alan 2026-12-08): a human folder's seconds from their first hit on this life to the fold.
 local key=victim.id..":"..tostring(victim.identity and victim.identity.lifeId)
 local first=self.firstHits and self.firstHits[key];if first then self.firstHits[key]=nil end
 local folder=killer and self.flight.byId[killer]
 if first and first[killer] and folder and typeof(folder.player)=="Instance" and self.engine.phase=="ACTIVE" and not victim.practice and not folder.practice then
  local seconds=os.clock()-first[killer]
  pcall(Telemetry.event,folder.player,"TimeToFold",math.floor(seconds*10)/10,"Mode - "..tostring(self.engine.round.mode),"Seconds "..Telemetry.band(seconds))
 end
 if self.voice and folder and typeof(folder.player)=="Instance" and typeof(victim.player)=="Instance" and folder~=victim then
  self.voice:fold(folder.player,victim.player,os.clock())
 end
 if folder and folder~=victim and not (victim.deathHow and victim.deathHow.kind=="left") then self:openReactions(folder,victim) end
 local function lastWeapon(id) for i=#history,1,-1 do if history[i].attacker==id then return history[i].weapon end end end
 if killer then self:gearCount(self.flight.byId[killer],lastWeapon(killer),"folds",1) end
 local how=victim.deathHow and victim.deathHow.kind or cause
 if cause~="fresh" and cause~="vacancy" and cause~="round_end" and how~="left" then
  self:tally(victim,"deaths",how,1)
  local by=killer and self.flight.byId[killer]
  self:aimNote(victim,"down")
  if by~=victim then self:aimNote(by,"fold") end
  for _,id in ipairs(assists) do self:aimNote(self.flight.byId[id],"assist") end
 end
 local folder=killer and self.flight.byId[killer]
 if victim.identity and self.engine.phase=="ACTIVE" then
  local helpers={};for _,id in ipairs(assists) do table.insert(helpers,self.flight.byId[id]) end
  self:note("fold",victim,folder,NO_DEATH[cause] or how,folder and lastWeapon(killer),helpers,far,facts,workspace:GetServerTimeNow())
  if not NO_DEATH[cause] and how~="left" then self:flightDown(victim) end
 end
 if folder and typeof(folder.player)=="Instance" then
  self:countTakedowns(folder)
  if not folder.practice then self:firstMinutes(folder.player,5) end
  -- A player's first fold ever pays a Paper gift once (ProfileService firstFoldGift; the stamp is FirstFold's).
  local profile=not folder.practice and not self:tutorialRoom() and self.profiles:view(folder.player)
  if profile and not profile.lessons.firstFold then self:reward(folder.player.UserId,"firstfold:"..folder.player.UserId,{kind="firstFoldGift"}) end
  -- And a new player's welcome chest (Alan 2026-12-23): their first takedown earns it, and it flies in the next time they
  -- are down (QuickLaunch, MenuController). No takedown: at the end of the match (queueSettlement, the same reward id).
  if profile and not profile.lessons.welcomeChest and profile.statistics.matches==0 then self:reward(folder.player.UserId,"welcome:"..folder.player.UserId,{kind="welcomeChest"}) end
 end
 for _,id in ipairs(assists) do self:gearCount(self.flight.byId[id],lastWeapon(id),"assists",1) end
 return bounty
end
-- Mission counters the match engine doesn't keep: speed boosts and what each piece of gear did
-- (folds, assists and damage by the weapon that did it and the parts flown; seconds flown with each piece).
-- The beta's telemetry counts beside the mission ones (Telemetry.match sends them at the end, never saved): shots and
-- hits per weapon, deaths by how, seconds in each plane state.
function Runtime:tally(p,bucket,key,n)
 local s=key~=nil and self:missionStat(p);if not s then return end
 s[bucket]=s[bucket] or {};s[bucket][key]=(s[bucket][key] or 0)+n
end
function Runtime:missionStat(p)
 if not (p and p.player and p.identity and self.engine.phase=="ACTIVE" and self.missionStats) then return nil end
 local s=self.missionStats[p.id];if not s then s={boosts=0,byGear={}};self.missionStats[p.id]=s end
 return s
end
function Runtime:gearCount(p,weapon,field,amount)
 local s=self:missionStat(p);if not s then return end
 local function add(id)
  if not id then return end
  local g=s.byGear[id];if not g then g={folds=0,assists=0,damage=0,seconds=0};s.byGear[id]=g end
  g[field]+=amount
 end
 local l=p.loadout
 add(l.body);add(l.nose);add(l.wings);add(l.tail);add(l.utility)
 if field=="seconds" then
  local seen={};for _,id in ipairs(l.weapon_mounts) do if id and not seen[id] then seen[id]=true;add(id) end end
 else add(weapon) end
end
-- Paper starts at the base amount. The reward queue adds captured boosts before statistics are sent.
function Runtime:missionSummary(row,r)
 local s=self.missionStats and self.missionStats[row.key] or {boosts=0,byGear={}}
 local points=Economy.points
 local byGear={}
 for id,g in pairs(s.byGear) do byGear[id]={folds=g.folds,assists=g.assists,damage=math.floor(g.damage),seconds=math.floor(g.seconds)} end
 -- The time capsule's "finish in the top half" (shared/Capsule; Alan 2026-12-12): the top half of the end scoreboard,
 -- every mode, win or lose. No scoreboard yet while the match is still on (the live missions view).
 local rows=r.result and r.result.participants
 local spot=rows and table.find(rows,row)
 local half=row.completion==true and spot~=nil and spot<=#rows*Economy.time_capsule.top_fraction
 return {eligible=row.completion==true,completedAt=r.completedAtUnix,mode=r.mode,folds=row.kills,assists=row.assists,
  damage=math.floor(row.damage),paper=row.contribution*Economy.paper_per_point+(row.finalPaper or 0),seconds=math.floor(row.activeSeconds),
  wins=row.victory and row.completion and 1 or 0,top3=row.completion and not r.result.draw and row.place and row.place<=3 and 1 or 0,
  targets=row.targetPoints//points.target,boosts=s.boosts,
  zone_points=math.min(row.zoneEvents*points.zone_per_5_eligible_seconds,Economy.control_personal_points_max_per_match),
  zone_folds=row.zoneFolds or 0,deaths=row.deaths,best_life=row.bestStreak,byGear=byGear,top_half=half and 1 or 0}
end
-- Live missions (Alan 2026-11-18): while a match is played, the profile view shows the saved missions plus this match's
-- running counts (Missions.applyMatch live). Not saved until the match's own statistics at the end, except a goal reached:
-- sendProfile keeps that at once (the returned `finished` and `summary`), so a Claim! on screen always works.
-- At the menu mid-match the counts stay on show: the match still counts for them (MatchService:_depart).
-- ponytail: rides the profile view the client already asks for every 3 s and when the desk list opens; push on change
-- if a screen ever shows missions mid-flight.
function Runtime:liveMissions(player,missions)
 local r=self.engine and self.engine.phase=="ACTIVE" and self.engine.round
 if not r or not missions then return missions end
 for _,row in pairs(r.participants) do
  if row.controllerType=="human" and row.userId==player.UserId and not row.forfeited then
   local ok,summary=pcall(self.missionSummary,self,row,r)
   if not ok then return missions end
   local earned=self.earnedTotals[row.actorId]
   summary.eligible,summary.completedAt=true,os.time()
   summary.paper=math.floor(summary.paper+(earned and (earned.boostPaper or 0)+(earned.flightPaper or 0) or 0)) -- the end adds the final bonus, as the jar does
   local live,finished=Missions.applyMatch(missions,summary,true)
   if not live then return missions end
   return live,finished,summary,row.key
  end
 end
 return missions
end
function Runtime:bind(p)
 -- A practice flight is never in the match: it can't hold the zone, score, earn or qualify (2026-10-17 audit).
 if p.practice or p.foeOf or p.duel then return end -- nor a duel, nor are a lesson's targets and Pals
 -- tick first: a round whose time just ran out must not take a new life (lifeStarted ticks and would refuse it)
 if self.engine:tick()~="ACTIVE" then return end
 local prior=self.profiles:view(p.player)
 local present=self.engine.round.participants[p.id]
 if not present or not present.present then
  local ok,facts=self.engine:join({key=p.id,actorId=p.id,controllerType=p.kind,userId=p.player and p.player.UserId,
   displayName=p.name,priorQualifyingMatches=prior and prior.qualification.count or 0,
   finishPaper=p.player and FlightPay.completion(FlightPay.share(prior and prior.statistics and prior.statistics.matches)) or nil})
  if not ok then warn("Could not join pilot: "..tostring(facts));return end
  p.team=facts.teamId
 end
 -- A match flown on the owner's test account pays that account only, even after a switch back (Runtime:reward).
 local entry=p.player and self.profiles.entries and self.profiles.entries[p.player]
 if entry and entry.real then self.testFlown=self.testFlown or {};self.testFlown[p.player.UserId]=self.engine.round.id end
 p.identity={actorId=p.id,lifeId=tostring(p.life),participationId=p.id,matchId=self.engine.round.id,teamId=p.team}
 assert(self.engine:lifeStarted(p.identity))
 self:note("life",p,{level=p.player and EconomyRules.levelForXP(prior and prior.xpMilli or 0) or nil,matches=p.player and prior and prior.statistics and prior.statistics.matches or nil,
  ask=p.player and prior and prior.statistics and prior.statistics.matches==0 and Beginner.asked(p.player.UserId) or nil, -- (asked at the first desk: lesson or play)
  test=typeof(p.player)=="Instance" and p.player:GetAttribute("TestAccount")==true or nil},workspace:GetServerTimeNow())
 if self.day then self.day:enter(p) end
 p.model:SetAttribute("Wanted",self.engine:wanted(p.id))
 local bounty=self.engine.round.bounties[p.id]
 p.model:SetAttribute("Bounty",bounty and bounty.amount)
 self:duelAttributes(p.id)
 if p.player and self.engine.round.participants[p.id].bountySet then p.player:SetAttribute("BountySet",true) end
 -- Beginner rooms (BeginnerRules): how bots meet this player goes by their takedowns so far. A match any of it was made
 -- easier for says nothing about their skill: it leaves the pilot rating alone (queueSettlement).
 self:countTakedowns(p)
 if Beginner.row(p) then self.engine.round.participants[p.id].eased=true end
 self.engine:setRating(p.id,p.kind=="bot" and Rating.of(p.skill or table.find(Rating.TIERS,p.tier) or 1) or prior and self:pilotRating(p.player,prior))
 p.model:SetAttribute("Team",p.team or "")
 local text=p.body.PilotName:FindFirstChildOfClass("TextLabel")
 local _,prestige,rank=Ranks.pilot(p);local badge=text:FindFirstChild("RankBadge")
 if badge then Ranks.set(badge,rank,prestige) end
 if p.team then
  text.Text=(p.team=="team:1" and "[■] " or "[●] ")..p.name
  text.TextColor3=p.team=="team:1" and Color3.fromRGB(255,120,110) or Color3.fromRGB(110,170,255)
 else text.Text=p.name;text.TextColor3=Color3.fromHSV((p.seat*.133)%1,0.65,0.9) end -- a plane flying on into a free-for-all
end
-- A player's lifetime takedowns, for BeginnerRules: from their save as they start flying, then one more with each
-- (CombatService:death). Where the Dev menu tests it, the number is on the player for its button to show.
-- Their aim help starts here too (AimTuner: EasyAim, read by their own device).
function Runtime:countTakedowns(p)
 local prior=p.player and self.profiles:view(p.player)
 local dev=prior and testing and p.player:GetAttribute("DevTakedowns")
 if prior and not p.takedowns then p.takedowns=dev or prior.statistics.eliminations end
 if typeof(p.player)~="Instance" then return end
 if testing then p.player:SetAttribute("Takedowns",p.takedowns) end
 if prior then self.aim:join(p.player) end
end
-- What the aim help goes by (AimTuner.event), counted only in a real match.
function Runtime:aimNote(p,kind,seconds)
 if p and p.player and p.identity and self.engine.phase=="ACTIVE" and not p.practice then self.aim:note(p.player,kind,seconds) end
end
function Runtime:placeBounty(by,target,amount)
 local r=self.engine.round
 if not target or not target.present or not target.connected then return false,"That pilot has left." end
 if by==target then return false,"Pick another pilot." end
 if by.teamId and by.teamId==target.teamId then return false,"Pick an enemy pilot." end
 if r.bounties[target.key] then return false,"That pilot already has a bounty." end
 local mark={id=Http:GenerateGUID(false),by=by.key,amount=amount}
 if by.controllerType=="human" then
  if by.bountySet then return false,"You already set one this round." end
  local pilot=self.flight.byId[by.key]
  local player=pilot and pilot.player
  if not player or player:GetAttribute("BountyOk")~=true then return false,"Bounties are unavailable for this account." end
  if self.profiles.entries[player] and self.profiles.entries[player].real then return false,"Use your real account to set a bounty." end
  local ok,why=self.profiles:bountyOp(player,{kind="bountySet",bountyId=mark.id,amount=amount})
  if not ok then return false,why=="insufficient_paper" and "Not enough Paper." or "Your save is busy. Try again." end
  mark.player=player
  by.bountySet=true
  player:SetAttribute("BountySet",true)
 end
 r.bounties[target.key]=mark
 local plane=self.flight.byId[target.key]
 if plane then plane.model:SetAttribute("Bounty",amount) end
 self.combat:emit({kind="bounty",by=by.displayName,byId=by.actorId,target=target.displayName,targetId=target.actorId,amount=amount})
 return true
end
function Runtime:setPlayerBounty(player,value)
 local r=self.engine.round
 local pilot=self.flight.pilots[player]
 local by=r and pilot and r.participants[pilot.id]
 if not by or self.engine:tick()~="ACTIVE" or not by.present or not by.connected or by.userId~=player.UserId
  or pilot.practice or pilot.foeOf then return false,"Join a running round first." end
 if type(value)~="table" or not Schema.bountyAmount(value.amount) then return false,"Pick 100 to 1,000 Paper in hundreds." end
 for field in pairs(value) do if field~="target" and field~="amount" then return false,"Pick a pilot and an amount." end end
 if not Schema.id(value.target) then return false,"Pick a pilot in this round." end
 return self:placeBounty(by,r.participants[value.target],value.amount)
end
function Runtime:claimBounty(key,folder)
 local r=self.engine.round
 local mark=r.bounties and r.bounties[key]
 if not mark or mark.by==folder then return end
 local pilot=self.flight.byId[folder]
 local player=pilot and pilot.player
 if not player or not r.participants[folder].present or player:GetAttribute("BountyOk")~=true then return end
 local entry=self.profiles.entries[player]
 if not entry or entry.leaving or entry.closing then return end
 if mark.player then
  if entry.real or not self.profiles:bountyOp(mark.player,{kind="bountyAward",bountyId=mark.id,to=player.UserId}) then return end
 else
  if not self.profiles:bountyOp(player,{kind="bountyClaim",amount=mark.amount}) then return end
 end
 r.bounties[key]=nil
 local target=self.flight.byId[key]
 if target then target.model:SetAttribute("Bounty",nil) end
 if mark.player then self.profiles:deliverBounty(self.profiles.entries[mark.player]) end
 return mark.amount
end
function Runtime:returnBounties(leaving)
 local r=self.engine.round
 if not r or not r.bounties then return end
 for key,mark in pairs(r.bounties) do
  if not leaving or key==leaving or mark.by==leaving then
   local entry=mark.player and self.profiles.entries[mark.player]
   if entry and not entry.closing then
    if not self.profiles:bountyOp(mark.player,{kind="bountyBack",bountyId=mark.id}) then
     -- The live mark expires now. The matching note remains refundable on load.
     self.profiles:enqueue(mark.player,{kind="bountyBack",bountyId=mark.id})
    end
   end
   r.bounties[key]=nil
   local pilot=self.flight.byId[key]
   if pilot then pilot.model:SetAttribute("Bounty",nil) end
  end
 end
end
function Runtime:botBounty()
 local r=self.engine.round
 if self.engine.phase~="ACTIVE" or not r.botBountyAt or self.engine.now<r.botBountyAt then return end
 r.botBountyAt=nil
 local b=Economy.bounty
 if self.engine.now>r.startedAt+b.bot_to_seconds+ServerConfig.round.step_seconds then return end
 local by,target,most=nil,nil,b.bot_folds-1
 for _,bot in pairs(r.participants) do
  if bot.present and bot.controllerType=="bot" then
   for id,count in pairs(bot.foldsByEnemy) do
    local other=r.participants[id]
    if count>most and other and other.present and not r.bounties[id] and (not bot.teamId or bot.teamId~=other.teamId) then
     by,target,most=bot,other,count
    end
   end
  end
 end
 if by then self:placeBounty(by,target,math.random(b.bot_min/b.step,b.bot_max/b.step)*b.step) end
end
-- The Duel button inside a match (Alan 2026-12-30, docs/plan/REAL-OPPONENTS-PLAN.md): one pilot asks another, the match goes on, and
-- after its results both go into their duel (DuelService). self.pairs holds the same { a = who asked, b = who was asked, until_ = last
-- moment to answer, on = agreed } under both pilots' keys: one each at a time. Bots say yes and never ask.
function Runtime:tell(key,event)
 local pilot=self.flight.byId[key]
 if pilot and pilot.player then Root.CombatEvents:FireClient(pilot.player,{event}) end
end
function Runtime:countDuel(key,step,other)
 local pilot=self.flight.byId[key]
 if pilot and pilot.player then pcall(Telemetry.event,pilot.player,"Duel",1,"Step - "..step,"With - "..(other.controllerType=="bot" and "bot" or "player"),"Size - 1") end
end
function Runtime:duelAttributes(key)
 if not self.pairs then return end -- (no round yet)
 local pilot=self.flight.byId[key];local player=pilot and pilot.player
 if not player then return end
 local r=self.engine.phase=="ACTIVE" and self.engine.round
 local row=r and r.participants[key];local c=row and self.pairs[key]
 local other=c and r.participants[c.a==key and c.b or c.a].actorId
 player:SetAttribute("DuelOk",row and row.present and not c and not player:GetAttribute("NewPilot") and true or nil)
 player:SetAttribute("DuelWith",c and c.on and other or nil)
 -- Whom you wait on for an answer, and who said no twice (",id,id,"): their Duel button is grey (PilotCard, Scoreboard).
 player:SetAttribute("DuelAsked",c and not c.on and c.a==key and other or nil)
 local no=""
 for id,each in pairs(r and r.participants or {}) do if self:saidNo(key,id) then no..=each.actorId.."," end end
 player:SetAttribute("DuelNo",no~="" and ","..no or nil)
end
-- A no may be asked once more; two are a no for the round (Alan 2026-12-23). self.asked["asker>asked"] = noes so far; it
-- counts one way only, so whoever said no can still ask them.
function Runtime:saidNo(key,target) return (self.asked[key..">"..target] or 0)>=2 end
function Runtime:dropPair(c)
 self.pairs[c.a],self.pairs[c.b]=nil,nil
 self:duelAttributes(c.a);self:duelAttributes(c.b)
end
local function firstMatch(self,key) local p=self.flight.byId[key];return p and p.player and p.player:GetAttribute("NewPilot") end
function Runtime:askDuel(key,target)
 local r=self.engine.round;local by=r and r.participants[key]
 if not by or self.engine:tick()~="ACTIVE" or not by.present then return false,"Join a running round first." end
 local on=Schema.id(target) and r.participants[target]
 if not on or not on.present or not on.connected then return false,"That pilot has left." end
 if by==on then return false,"Pick another pilot." end
 if firstMatch(self,key) then return false,"Finish your first match first." end
 if self.pairs[key] then return false,"One duel at a time." end
 local them=self.flight.byId[target]
 if self.pairs[target] or firstMatch(self,target) or self.lobby and them and them.player and self.lobby.asks[them.player] then return false,on.displayName.." is busy." end
 if self:saidNo(key,target) then return false,on.displayName.." said no twice. They can still ask you." end
 local c={a=key,b=target,until_=self.engine.now+Config.duel.rest_seconds+3} -- (the screen counts rest_seconds; the way there takes a moment)
 if on.controllerType=="bot" then c.yesAt=self.engine.now+math.random(1,3) end
 self.pairs[key],self.pairs[target]=c,c
 self:duelAttributes(key);self:duelAttributes(target)
 self:tell(target,{kind="duelAsk",name=by.displayName,userId=by.controllerType=="human" and by.userId or nil})
 self:countDuel(key,"asked in match",on)
 return true
end
function Runtime:answerDuel(key,yes)
 local c=self.pairs and self.pairs[key]
 if not c or c.on or c.b~=key or self.engine.phase~="ACTIVE" then return not yes,"That question is gone." end
 local rows=self.engine.round.participants;local a,b=rows[c.a],rows[c.b]
 if not yes then
  local pair=c.a..">"..c.b;self.asked[pair]=(self.asked[pair] or 0)+1
  self:dropPair(c)
  self:tell(c.a,{kind="duelNo",text=b.displayName.." said no."})
  self:countDuel(c.b,"said no",a)
  return true
 end
 c.on=true
 for _,each in {{c.a,b},{c.b,a}} do self:duelAttributes(each[1]);self:tell(each[1],{kind="duelOn",name=each[2].displayName}) end
 self:countDuel(c.b,"said yes",a)
 return true
end
-- leaving: that pilot goes, so theirs is off; nil: the round is over, and only the agreed ones stay (stepBreak starts them).
function Runtime:dropDuels(leaving)
 for key,c in pairs(table.clone(self.pairs or {})) do
  if key~=c.a or leaving and c.a~=leaving and c.b~=leaving or not leaving and c.on then continue end
  self:dropPair(c)
  if leaving then
   local gone=self.engine.round.participants[leaving]
   self:tell(c.a==leaving and c.b or c.a,{kind="duelNo",text=(gone and gone.displayName or "They").." left. No duel."})
  end
 end
end
-- Bots say yes after a moment; no answer counts as no.
function Runtime:stepDuels()
 if self.engine.phase~="ACTIVE" or not self.pairs then return end
 for key,c in pairs(table.clone(self.pairs)) do
  if key==c.b and not c.on then
   if c.yesAt and self.engine.now>=c.yesAt then self:answerDuel(c.b,true)
   elseif self.engine.now>=c.until_ then self:answerDuel(c.b,false) end
  end
 end
end
-- After the match: once both have put the report card away, or when its time is up. The Paper is paid by then (queueSettlement).
function Runtime:startDuels()
 for key,c in pairs(table.clone(self.pairs or {})) do
  if key~=c.a or not c.on then continue end
  local seats,ready={},true
  for i,id in {c.a,c.b} do
   local p=self.flight.byId[id]
   if p and p.player then seats[i]=p.player;ready=ready and self.closed[p.player]==true else seats[i]="bot" end
  end
  if ready or self.engine.phase=="HANGAR" then
   self:dropPair(c)
   local sides={{seats[1]},{seats[2]}}
   task.spawn(function() if self.lobby then self.lobby:fly(sides,true) else self.duels:start(sides) end end)
  end
 end
end
-- Reactions (Alan 2026-12-16, docs/plan/PLAYER-INTERACTION-PLAN.md piece 5): a fold gives each of the two one drawing to
-- send the other, until the round ends. Never an answer to a reaction (Alan 2026-12-23): only a fold gives one, and nothing
-- asks for one back. self.reacts["from>to"] = "folder" or "folded" (what `from` was) while it is unused;
-- self.botReacts["from>to"] = when that bot sends its own.
function Runtime:openReactions(folder,victim)
 local rows=self.engine.phase=="ACTIVE" and self.engine.round.participants
 if not rows or not self.reacts or not rows[folder.id] or not rows[victim.id] or folder.practice or victim.practice then return end
 for _,each in {{folder,victim,"folder"},{victim,folder,"folded"}} do
  self.reacts[each[1].id..">"..each[2].id]=each[3]
  self:botReaction(each[1],each[2],REACT.bot_sends)
 end
end
function Runtime:botReaction(from,to,chance)
 if from.kind~="bot" or not to.player or math.random()>=(Root:GetAttribute("DevReact") and 1 or chance) then return end
 self.botReacts[from.id..">"..to.id]=self.engine.now+REACT.bot_from_seconds+math.random()*(REACT.bot_to_seconds-REACT.bot_from_seconds)
end
function Runtime:stepReactions()
 if self.engine.phase~="ACTIVE" then return end
 for pair,at in pairs(table.clone(self.botReacts or {})) do
  if self.engine.now>=at then
   self.botReacts[pair]=nil
   local from,to=pair:match("^(.-)>(.+)$")
   local picks=REACT["bot_"..(self.reacts[pair] or "folded")]
   self:react(from,{to=to,kind=picks[math.random(#picks)]})
  end
 end
end
function Runtime:react(key,value)
 if self.engine.phase~="ACTIVE" or not self.reacts or type(value)~="table" or not Schema.id(value.to) or not table.find(REACT.kinds,value.kind) then return false end
 local rows=self.engine.round.participants;local by,on=rows[key],rows[value.to]
 local pair=key..">"..value.to
 if not self.reacts[pair] or not by or not by.present or not on or not on.present then return false end
 self.reacts[pair]=nil
 local from,to=self.flight.byId[key],self.flight.byId[value.to]
 if from and from.player then pcall(Telemetry.event,from.player,"Reaction",1,"Sent - "..value.kind,"With - "..(on.controllerType=="bot" and "bot" or "player")) end
 if not to then return true end
 if to.player then
  -- A pilot they muted sends into nothing, and isn't told.
  local muted=self.voice.muted[to.player]
  if not (muted and (muted.all or muted[key])) then self:tell(value.to,{kind="reaction",picture=value.kind,from=key,name=by.displayName}) end
 end
 return true
end
-- The winners' scene (Alan 2026-12-16, docs/plan/PLAYER-INTERACTION-PLAN.md piece 4): the pilots who watch clap and throw paper
-- balls at a winner, and a winner throws one back at whoever hit them last. Every screen draws the same balls from the same
-- seed (src/client/WinnersCrowd.luau). self.crowd = { place = [winner's id] = 1 to 3, who = [place] = id, hitBy = [winner's id]
-- = the last thrower, last = [id..what] = when, plan = what the bots will do, did = [id][what] = how often }.
function Runtime:openCrowd()
 local r=self.engine.round;local rows=r and r.participants
 if not r or not r.result then return end
 local now=self.engine.now
 local crowd={place={},who={},hitBy={},last={},plan={},did={}};self.crowd=crowd
 for place,row in ipairs(MatchRules.winners(r.result)) do crowd.place[row.actorId]=place;crowd.who[place]=row.actorId end
 if Run:IsStudio() and Root:GetAttribute("DevPlainLook") then return end -- filming (AvatarService): the bots throw nothing in front of the winners
 local function at() return now+CROWD.bot_from_seconds+math.random()*(CROWD.bot_to_seconds-CROWD.bot_from_seconds) end
 local always=Root:GetAttribute("DevReact") -- (Studio: "Bots always react")
 local function ball(who,when,place) table.insert(crowd.plan,{at=when,by=who,what="throw",value={place=place,seed=math.random(1,999999)}}) end
 local watching={}
 for id,row in pairs(rows) do
  if row.controllerType=="bot" and row.present and not crowd.place[id] then table.insert(watching,id) end
 end
 for _,id in ipairs(watching) do
  if always or math.random()<CROWD.bot_claps then
   for _=1,math.random(1,3) do
    local from=at()
    for n=0,math.random(1,3) do table.insert(crowd.plan,{at=from+n*.5,by=id,what="clap",value=math.random(1,3)}) end
   end
  end
  if #crowd.who>0 and (always or math.random()<CROWD.bot_throws) then
   for _=1,math.random(1,2) do ball(id,at(),math.random(#crowd.who)) end
  end
 end
 -- A person who won is hit early for sure, so they get to throw back.
 for place,id in ipairs(crowd.who) do
  if watching[1] and rows[id] and rows[id].controllerType~="bot" then ball(watching[math.random(#watching)],now+CROWD.bot_from_seconds+math.random()*2,place) end
 end
end
function Runtime:crowdAct(key,what,value)
 local crowd=self.engine.phase=="RESULTS" and self.crowd
 local row=crowd and self.engine.round.participants[key]
 if not row or not row.present then return false end
 local now,lastKey=self.engine.now,key..what
 local event
 if now-(crowd.last[lastKey] or -math.huge)<(what=="clap" and .2 or CROWD.ball_seconds*.9) then return false end
 if what=="clap" then
  if crowd.place[key] or type(value)~="number" or value~=value then return false end
  event={kind="crowdClap",n=math.clamp(math.floor(value),1,4)}
 elseif type(value)~="table" or type(value.seed)~="number" or value.seed~=value.seed then return false
 elseif what=="throw" then
  local hit=type(value.place)=="number" and crowd.who[value.place]
  if crowd.place[key] or not hit then return false end
  crowd.hitBy[hit]=key
  event={kind="crowdBall",place=value.place}
  if self.engine.round.participants[hit].controllerType=="bot" and (Root:GetAttribute("DevReact") or math.random()<CROWD.bot_throws_back) then
   table.insert(crowd.plan,{at=now+1.2+math.random()*1.5,by=hit,what="throwBack",value={seed=math.random(1,999999)}})
  end
 else
  local place,to=crowd.place[key],crowd.hitBy[key]
  if not place or not to then return false end
  event={kind="crowdBack",place=place,to=to}
 end
 crowd.last[lastKey]=now
 event.from,event.name=key,row.displayName
 if what~="clap" then event.seed=math.clamp(math.floor(value.seed),0,999999) end
 crowd.did[key]=crowd.did[key] or {};crowd.did[key][what]=(crowd.did[key][what] or 0)+(event.n or 1)
 self:tellAll(event)
 return true
end
-- (whoever is having a lesson or a duel beside the match hears nothing of it: its end and its board came up in the middle of a duel, Alan 2027-01-01)
function Runtime:tellRoom(remote,what)
 local here,all={},true
 for _,player in Players:GetPlayers() do
  if player:GetAttribute("OwnLesson") or player:GetAttribute("Duel") then all=false else table.insert(here,player) end
 end
 if all then remote:FireAllClients(what) else for _,player in here do remote:FireClient(player,what) end end
end
function Runtime:tellAll(event) self:tellRoom(Root.CombatEvents,{event}) end
function Runtime:stepCrowd()
 local crowd=self.engine.phase=="RESULTS" and self.crowd
 for i=crowd and #crowd.plan or 0,1,-1 do
  local next=crowd.plan[i]
  if self.engine.now>=next.at then table.remove(crowd.plan,i);self:crowdAct(next.by,next.what,next.value) end
 end
end
function Runtime:closeCrowd()
 for id,did in pairs(self.crowd.did) do
  local pilot=self.flight.byId[id]
  for what,n in pairs(did) do if pilot and pilot.player then pcall(Telemetry.event,pilot.player,"Crowd",n,"Did - "..what) end end
 end
 self.crowd=nil
end
function Runtime:rivalAttributes(player,key)
 self:duelAttributes(key)
 local rival,theirFolds,myFolds=self.engine:rival(key)
 local other=rival and self.engine.round.participants[rival]
 player:SetAttribute("RivalId",other and other.actorId)
 player:SetAttribute("RivalThem",other and theirFolds)
 player:SetAttribute("RivalMe",other and myFolds)
end
-- Studio only, the dev menu's marks (Alan 2026-12-16): the nearest flying enemy bot that isn't marked yet (or `bot`)
-- becomes your rival or wanted, or you become wanted ("me"), in the round's own books.
-- Whoever looks at the main menu has a desk kept (FlightService:reserve). Not a new player (straight to a desk: RoundRuntime join), nor
-- somebody still being moved to another room. ponytail: one bot fewer for each, for as long as they stay there.
function Runtime:menuDesks()
 if self:tutorialRoom() or self.clockMenu and os.clock()<self.clockMenu then return end
 self.clockMenu=os.clock()+.5
 for _,player in ipairs(Players:GetPlayers()) do
  if not self.flight.kept[player] and self:atMenu(player) and player:GetAttribute("RoomSettled")
   and not player:GetAttribute("NewPilot") and not player:GetAttribute("Routing") and not player:GetAttribute("InMatch") then self.flight:reserve(player) end
 end
end
function Runtime:atMenu(player) return not (self.flight.pilots[player] or self.joined[player] or self.matchmaking and self.matchmaking.transfers[player]) end
-- On joining, and whenever the testers' list comes in or changes: the Test button (DevTools) for who is on it, their test
-- account back on if they left on it, and off for somebody taken off the list (at the menu; in a match it ends with their visit).
function Runtime:markTester(player)
 local yes=self.profiles.isTester(player)
 player:SetAttribute("Tester",yes or nil)
 if not self:atMenu(player) then return end
 local changed
 if yes then changed=self.profiles:resumeTest(player)
 elseif player:GetAttribute("TestAccount") and player:GetAttribute("Dev")~=true then changed=self.profiles:testAccount(player,"off") end
 if changed then self:sendProfile(player) end
end
function Runtime:devMark(player,kind,bot)
 local r=self.engine.phase=="ACTIVE" and self.engine.round
 local me=self.flight.pilots[player]
 local mine=r and me and r.participants[me.id];if not mine then return end
 if kind=="reactions" then if testing then Root:SetAttribute("DevReact",not Root:GetAttribute("DevReact") or nil) end;return end -- bots send one after every fold
 if kind=="duelMe" then -- Studio: what being asked looks like (a real match's bots never ask)
  for id,row in pairs(r.participants) do if testing and row.controllerType=="bot" and row.present and self:askDuel(id,me.id) then return end end
  return
 end
 if kind=="bounty" or kind=="bountyMe" then
  if not testing then return end
  local target=kind=="bountyMe" and me or nil
  if not target then
   local distance=math.huge
   for _,other in pairs(self.flight.pilots) do
    if other.kind=="bot" and r.participants[other.id] and not r.bounties[other.id]
     and other.model:GetAttribute("State")=="FLYING" and self.combat:enemy(me,other) then
     local d=(me.body.Position-other.body.Position).Magnitude
     if d<distance then distance,target=d,other end
    end
   end
  end
  if target then
   for _,other in pairs(self.flight.pilots) do
    if other.kind=="bot" and other~=target and r.participants[other.id] and self.combat:enemy(other,target) then
     self:placeBounty(r.participants[other.id],r.participants[target.id],Economy.bounty.bot_max)
     break
    end
   end
  end
  return
 end
 if not bot then
  local best
  for _,other in pairs(self.flight.pilots) do
   if other.kind=="bot" and r.participants[other.id] and other.model:GetAttribute("State")=="FLYING" and self.combat:enemy(other,me)
    and not other.model:GetAttribute("Wanted") and mine.rivalKey~=other.id then
    local far=(other.body.Position-me.body.Position).Magnitude
    if not best or far<best then bot,best=other,far end
   end
  end
 end
 if kind=="rival" and bot then
  local most=Economy.points.rival_from
  for _,folds in pairs(mine.foldsByEnemy) do most=math.max(most,folds+1) end
  if mine.rivalKey~=bot.id then mine.foldsByEnemy[bot.id]=most end
  mine.rivalKey=bot.id
 elseif kind=="wanted" or kind=="me" then
  local row=kind=="me" and mine or bot and r.participants[bot.id]
  if row then row.streak,row.wanted=math.max(row.streak,Economy.points.most_wanted_streak),true end
 end
 self:scoringAttributes()
end
-- A dev button's fold: the normal hit, for all the health that is left, past a fresh launch's safety.
function Runtime:devHit(by,on,weapon)
 for _,mount in by.loadout.weapon_mounts or {} do weapon=weapon or mount or nil end
 on.spawnProtectionUntil=0
 self.combat:hit(by,on,on.model:GetAttribute("Health"),workspace:GetServerTimeNow(),nil,weapon)
end
-- Studio only: the nearest enemy bot is flown at you from ahead ("front"), your right ("side") or behind, so that the two
-- meet on your screen: it aims past where the server has you by as long as your plane and its own are late there.
local RAM_LATE=.33 -- seconds, both together, plus the player's ping (measured 2026-12-22: .38 at 50 ms, .44 at 110)
function Runtime:dealBotsAgain() -- the Dev menu: every bot out, and new ones in their seats
 for _,other in pairs(table.clone(self.flight.pilots)) do
  if other.kind=="bot" and not other.foeOf then self.flight:remove(other,"vacancy");self.bots.brains[other.id]=nil end
 end
 self.bots:fill()
end
function Runtime:devRamBot(player,from)
 local me=self.flight.pilots[player];local bot,best
 if not me or me.devRam or me.model:GetAttribute("State")~="FLYING" then return end
 for _,q in pairs(self.flight.pilots) do
  if q.kind=="bot" and self.flight:rivals(me,q) then
   local far=(q.body.Position-me.body.Position).Magnitude
   if not best or far<best then bot,best=q,far end
  end
 end
 if not bot then return end
 me.devRam=true
 local late=RAM_LATE+me.player:GetNetworkPing()
 local brain=self.bots.brains[bot.id];self.bots.brains[bot.id]=nil -- (this flies it meanwhile)
 local mine=me.body.AssemblyLinearVelocity
 local speed=math.max(bot.stats.speed,from=="behind" and mine.Magnitude+70 or 0)
 local out=(from=="side" and me.body.CFrame.RightVector or from=="behind" and -me.body.CFrame.LookVector or me.body.CFrame.LookVector)
 local seconds=from=="behind" and 2.5 or 2
 local start=me.body.Position+mine*(from=="behind" and 0 or seconds)+out*(from=="behind" and 70*seconds or speed*seconds)
 local wall=workspace:Raycast(me.body.Position,start-me.body.Position,self.flight.cast)
 if wall then start=me.body.Position+(start-me.body.Position)*math.max(0,wall.Distance-30)/(start-me.body.Position).Magnitude end
 bot.body.CFrame=CFrame.lookAt(start,me.body.Position)
 local till=workspace:GetServerTimeNow()+5
 local fly;fly=Run.Heartbeat:Connect(function()
  local offset=me.body.Position+me.body.AssemblyLinearVelocity*late-bot.body.Position
  local on=me.model:GetAttribute("State")=="FLYING" and bot.model:GetAttribute("State")=="FLYING" and self.flight.byId[bot.id]==bot
  local past=offset.Magnitude<150 and offset:Dot(bot.body.CFrame.LookVector)<0
  if not on or past or workspace:GetServerTimeNow()>till then
   fly:Disconnect();me.devRam=nil
   if self.flight.byId[bot.id]==bot then self.bots.brains[bot.id]=brain;if brain then brain.heading=bot.body.CFrame.LookVector end end
   return
  end
  -- Where the two would meet at their speeds, found by a few rounds of guessing.
  local t=offset.Magnitude/speed
  for _=1,4 do t=math.min((offset+me.body.AssemblyLinearVelocity*t).Magnitude/speed,3) end
  local way=(offset+me.body.AssemblyLinearVelocity*t).Unit
  bot.drive.VectorVelocity=way*speed;bot.orientation.CFrame=CFrame.lookAt(Vector3.zero,way)
 end)
end
-- Who hears whom right now (VoiceService).
function Runtime:stepVoice()
 local round=self.engine.phase=="ACTIVE" and self.engine.round
 local teamRound=round and MatchRules.teams(round.mode) or false
 local people={}
 for _,player in ipairs(Players:GetPlayers()) do
  if player:GetAttribute("VoiceOn")==nil and os.clock()>=(player:GetAttribute("VoiceAskAt") or 0) then -- (asked again until it is a yes)
   player:SetAttribute("VoiceAskAt",os.clock()+self.voice.ASK_AGAIN_SECONDS)
   task.spawn(function() if require(script.Parent.VoiceService).check(player) then pcall(Telemetry.event,player,"Voice",1,"Step - can talk") end end)
  end
  local pilot=self.flight.pilots[player]
  -- The kept copy of the save (renewed after every change): view() copies and checks all of it, too much for one
  -- setting ten times a second.
  local entry=self.profiles.entries[player]
  local profile=entry and entry.snapshot
  people[player]={boxed=player.Character~=nil,here=self.joined[player]==true and not (pilot and pilot.practice) and not self.flight.tutorialRoom,team=pilot and pilot.team,enemies=profile~=nil and profile.settings.enemyVoice~=false, -- (on unless switched off in Settings > Sound: Alan 2026-12-22, no pop-up)
   buttons=player:GetAttribute("VoiceOn")==true}
 end
 self.voice:step(people,teamRound,os.clock())
end
function Runtime:scoringAttributes()
 for _,pilot in pairs(self.flight.byId or {}) do
  if pilot.identity then
   local wanted=self.engine:wanted(pilot.id)
   if wanted and not pilot.model:GetAttribute("Wanted") then
    local level,prestige,rank=Ranks.pilot(pilot)
    self.combat:emit({kind="wanted",id=pilot.id,name=pilot.name,level=level,prestige=prestige,rank=rank})
   end
   pilot.model:SetAttribute("Wanted",wanted)
   if pilot.player then self:rivalAttributes(pilot.player,pilot.id) end
  end
 end
end
function Runtime:combatEvent(kind,victim,extra,at) -- (at: the tests' clock)
 if not self.engine.round or not victim.identity or (self.engine.phase~="ACTIVE" and self.engine.phase~="ENDING") then return end
 if extra.reason=="vacancy" or extra.reason=="round_end" then return end
 self.sequence+=1
 local event={eventId="combat:"..self.sequence,serverSequence=self.sequence,at=at or roundNow(),kind=kind,victim=victim.identity}
 for key,value in pairs(extra) do event[key]=value end
 local ok,reason,folder=self.engine:consumeCombat(event)
 local bounty
 if folder and not (victim.deathHow and victim.deathHow.kind=="left") then bounty=self:claimBounty(victim.id,folder) end
 if not ok then
  workspace:SetAttribute("CombatRejection",reason)
  if not self.rejections then self.rejections={} end
  if not self.rejections[reason] then warn("Match rejected combat: "..tostring(reason));self.rejections[reason]=event end
 end
 self:earnings()
 if ok and kind=="lifeEnded" then self:scoringAttributes() end
 return bounty
end
local NOT_FLOWN={inviteJoin=true,inviteReward=true,groupReward=true} -- given for friends and the group, not for a match
-- at: a moment on the match's own clock (roundNow). The boost clock runs on os.clock(), so it is turned into that here.
function Runtime:reward(userId,source,input,at,accepted,beforeSend)
 at=at and at+(os.clock()-roundNow())
 if not self.rewardQueue then self.rewardQueue=RewardQueue.new(self.profiles) end
 local round=self.engine and self.engine.round
 local test=round~=nil and self.testFlown~=nil and self.testFlown[userId]==round.id and not NOT_FLOWN[input.kind]
 self.rewardQueue:add(userId,source,input,at,accepted,beforeSend,test)
end
function Runtime:scorePopup(row)
 local player=Players:GetPlayerByUserId(row.userId)
 -- A day's mode can pay a point or two every tenth of a second (carrying the homework): shown ten at a time, or they pile up over the picture.
 local points=row.shown or row.points
 if row.kind=="day_mode" and points<10 then
  self.smallPoints=self.smallPoints or {}
  points+=self.smallPoints[row.userId] or 0;self.smallPoints[row.userId]=points%10;points-=points%10
  if points==0 then return end
 end
 if player then Root.CombatEvents:FireClient(player,{{kind="score",reason=row.why or row.kind,points=points,combo=row.combo}}) end
 -- A combo chain paid (telemetry): its length, so the beta shows how many players chain and how far.
 if player and row.kind=="combo" then pcall(Telemetry.event,player,"Combo",row.combo,"Mode - "..tostring(self.engine.round and self.engine.round.mode),"Chain x"..tostring(row.combo)) end
end
-- How many of this player's Roblox friends are in the match right now (up to 5); seen = who counted, by user id.
function Runtime:friendsHere(list,userId,seen)
 local n=0
 for _,other in pairs(list) do
  if other.controllerType=="human" and other.present and other.userId~=userId and self.friendPairs and self.friendPairs[userId..":"..tostring(other.userId)] then
   n+=1;if seen then seen[other.userId]=true end
  end
 end
 return math.min(n,Economy.friends.max_friends)
end
-- The friends tag (Alan 2026-11-30, FriendsTag): attribute FriendsHere, 0-5, the friends counting toward this player's
-- Paper: flying in the match with them (exactly the bonus), or before they fly, the friends in this server.
function Runtime:friendsTag()
 local r=self.engine.round
 local flying={}
 if r then for _,p in pairs(r.participants) do if p.controllerType=="human" and p.present then flying[p.userId]=true end end end
 local all=Players:GetPlayers()
 for _,player in ipairs(all) do
  local n=0
  if flying[player.UserId] then n=self:friendsHere(r.participants,player.UserId)
  elseif self.friendPairs then
   for _,other in ipairs(all) do if other~=player and self.friendPairs[player.UserId..":"..other.UserId] then n+=1 end end
   n=math.min(n,Economy.friends.max_friends)
  end
  if player:GetAttribute("FriendsHere")~=n then player:SetAttribute("FriendsHere",n) end
 end
end
-- Small pay for simple flying (shared/FlightPay). What one flight brought, points included, is kept by kind in self.flights
-- as the save takes it, and goes to its pilot when they go down (flightDown; client GoingDown).
local SLIPS={zone="zone",target="target",prop="target",fold_assist="hit"} -- (everything else a point is given for belongs to a takedown)
function Runtime:flown(id,what,paper,xp,folds) -- (folds: planes taken down, each its own boom)
 self.flights=self.flights or {};local flight=self.flights[id] or {};self.flights[id]=flight
 local slip=flight[what] or {paper=0,xp=0};flight[what]=slip;slip.paper+=paper;slip.xp+=xp;slip.n=(slip.n or 0)+(folds or 0)
end
function Runtime:flightEarn(p,what,amount)
 if not (p and p.player and p.identity and self.engine.phase=="ACTIVE" and self.flightPay) then return end
 local pay=self.flightPay[p.id]
 if not pay then
  local profile=self.profiles:view(p.player)
  if not profile then return end
  pay=FlightPay.new(profile.statistics and profile.statistics.matches);pay.owed={};pay.serial=0;pay.sentAt=self.engine.now;self.flightPay[p.id]=pay
 end
 local paper=FlightPay.earn(pay,what,amount)
 if paper<=0 then return end
 pay.owed[what]=(pay.owed[what] or 0)+paper
 if what~="down" then self:tell(p.id,{kind="pay",what=what,paper=paper}) end
end
-- All of it this match so far, at 1x.
function Runtime:flightPaper(id)
 local pay,paper=self.flightPay and self.flightPay[id],0
 if pay then for _,each in pairs(pay.paid) do paper+=each end end
 return paper
end
-- Into the save, all kinds at once: every few seconds, and as a flight ends. now: this moment, whatever the clock says.
function Runtime:payFlight(p,now)
 local pay=self.flightPay and self.flightPay[p.id];local round=self.engine.round
 if not pay or not round or not next(pay.owed) or now==false and self.engine.now-pay.sentAt<Economy.flight_pay.send_seconds then return end
 local owed,paper=pay.owed,0;for _,each in pairs(owed) do paper+=each end
 pay.owed={};pay.serial+=1;pay.sentAt=self.engine.now
 local id,totals=p.id,self.earnedTotals
 self.friendsSeen=self.friendsSeen or {};self.friendsSeen[id]=self.friendsSeen[id] or {} -- (with friends: as for points, `earnings`)
 local friends=self:friendsHere(round.participants,p.player.UserId,self.friendsSeen[id])
 if friends>0 then self.friendPaper[id]=(self.friendPaper[id] or 0)+paper*friends end
 self:reward(p.player.UserId,round.id..":flight:"..id..":"..pay.serial,{kind="finalBonus",finalPaper=paper,finalXP=paper*FlightPay.XP},nil,function(input) -- (nil: with the boost that is on now)
  local total=totals[id] or {paper=0,xp=0,missed=0};totals[id]=total
  total.paper+=paper*input.multipliers.paper;total.xp+=paper*FlightPay.XP*input.multipliers.xp
  if input.multipliers.paper==1 then total.missed+=paper else total.boostPaper=(total.boostPaper or 0)+paper*(input.multipliers.paper-1) end
  total.times=math.max(total.times or 1,input.multipliers.paper)
  total.flightPaper=(total.flightPaper or 0)+paper
  for what,each in pairs(owed) do
   self:flown(id,what,each*input.multipliers.paper,each*FlightPay.XP*input.multipliers.xp);self:note("pay",id,what,each)
  end
 end)
end
-- Down: this flight's slips to its pilot, a moment later so that the last shots are in the save too.
function Runtime:flightDown(p)
 if not p.player then return end
 if (p.flightSeconds or 0)>=Economy.flight_pay.down_after_seconds then self:flightEarn(p,"down",1) end
 p.flightSeconds=0
 self:payFlight(p)
 if self.rewardQueue then self.rewardQueue:step() end
 task.delay(.3,function()
  local flight,profile=self.flights and self.flights[p.id],self.profiles:view(p.player)
  if not flight or not profile or self.engine.phase~="ACTIVE" then return end
  self.flights[p.id]=nil
  self:tell(p.id,{kind="flight",slips=flight,xp=math.floor(profile.xpMilli/1000)})
 end)
end
function Runtime:earnings()
 local r=self.engine.round;if not r then return end
 for _,p in pairs(r.participants) do
  local record=self.flight and self.flight.records and self.flight.records[p.actorId]
  if record then record.points=p.contribution end
  if p.controllerType=="human" and p.qualified and not p.qualificationQueued then
   self:reward(p.userId,r.id..":qualification:"..p.key,{kind="qualification",matchId=r.id,activeSeconds=p.activeSeconds,events=p.qualifyingEvents})
   p.qualificationQueued=true
  end
  -- Most Wanted is paid the moment it is claimed (Alan 2026-12-16), by itself at 1x: no boost, friends or marks on it.
  local claimed=p.controllerType=="human" and p.wantedPaper-(p.wantedPaid or 0) or 0
  if claimed>0 then
   p.wantedPaid=p.wantedPaper
   self:reward(p.userId,r.id..":wanted:"..p.key..":"..p.wantedPaper,{kind="finalBonus",finalPaper=claimed,finalXP=0,multipliers={paper=1,xp=1}},self.engine.now)
  end
 end
 while self.earningCursor<#r.earnings do
  local event=r.earnings[self.earningCursor+1]
  if event.controllerType=="human" then
   -- Flying with friends counts live (Alan 2026-11-30): this Paper's +10% per friend in the match at this moment,
   -- kept at 1x and paid with the final bonus (validMultiplier allows only 1, 2 or 3, so it can't ride the event).
   self.friendPaper=self.friendPaper or {};self.friendsSeen=self.friendsSeen or {}
   local seen=self.friendsSeen[event.actorId] or {};self.friendsSeen[event.actorId]=seen
   local friends=self:friendsHere(r.participants,event.userId,seen)
   if friends>0 then self.friendPaper[event.actorId]=(self.friendPaper[event.actorId] or 0)+event.points*Economy.paper_per_point*friends end
   local totals=self.earnedTotals
   self:reward(event.userId,event.factId,{kind="contribution",points=event.points},event.at,function(input)
    self:flown(event.actorId,SLIPS[event.kind] or "fold",
     event.points*Economy.paper_per_point*input.multipliers.paper,event.points*Economy.xp_per_point*input.multipliers.xp,event.kind=="fold" and 1 or 0)
    local total=totals[event.actorId] or {paper=0,xp=0,missed=0};totals[event.actorId]=total
    total.paper+=event.points*Economy.paper_per_point*input.multipliers.paper
    -- Paper earned without 2x: the report card's "2x Paper would have given you +X" (true even if a boost ran out mid-match).
    if input.multipliers.paper==1 then
     total.missed+=event.points*Economy.paper_per_point
    else
     total.boostPaper=(total.boostPaper or 0)+event.points*Economy.paper_per_point*(input.multipliers.paper-1)
    end
    total.times=math.max(total.times or 1,input.multipliers.paper)
    total.xp+=event.points*Economy.xp_per_point*input.multipliers.xp
   end)
   self:scorePopup(event)
  end
  self.earningCursor+=1
 end
 if self.rewardQueue then self.rewardQueue:step() end
end
function Runtime:begin(mode)
 local previous=self.engine.round
 if previous then
  self.engine:acknowledgeSettlement(previous.id,previous.settlementId)
  assert(self.engine:cleanup(previous.id,{upstreamDrained=true,livesEnded=true,replayBarrier=true}))
 end
 local trial=Run:IsStudio() and workspace:GetAttribute("DevBalance") -- (JSON: numbers on trial, tools/weapon_test.py)
 Root:SetAttribute("Balance",Http:JSONEncode(Balance.apply(trial and Http:JSONDecode(trial) or self.trial or Balance.latest))) -- (live balance: every player's game takes it now too)
 if not testing then Root:SetAttribute("ScreenRams",Balance.screenRams~=false and "on" or nil) end -- (FlightService:rammed; in Studio and FFP Test the Dev menu says)
 assert(self.engine:startRound(mode or "FFA",Root:GetAttribute("RoomClass")=="rookie"))
 self.record=MatchRecord.new(workspace:GetServerTimeNow(),{at=os.time(),version=game.PlaceVersion,server=self.engine.context.sessionId,n=self.engine.serial,mode=mode or "FFA",
  room=self.matchmaking and self.matchmaking.class or nil})
 if self.onBegin then self.onBegin() end
 self.sequence=0;self.earningCursor=0;self.finished=false;self.settled=false;self.earnedTotals={};self.finalRewards={};self.settledRows={};self.missionStats={};self.leaverStats={};self.banking={};self.banked={}
 self.friendPaper={};self.friendsSeen={};self.friendCounts={};self.giftWaiting={};self.tallyCounts={}
 self.flightPay={};self.flights={}
 self.pairs={};self.asked={}
 self.reacts={};self.botReacts={}
 self.startShots=self.combat.totalFired;self.startHits=self.combat.totalHits
 -- Rounds never stop (Alan 2026-10-17): planes already in the room carry on into this round.
 self.flight.records={};self.flight.active=true;self.bots.enabled=true;self.combat.enabled=true
 -- Walls stay soft for the round's first seconds, so a plane caught on one in the break can steer off it first.
 local roundId=self.engine.round.id
 task.delay(WALL_GRACE_SECONDS,function() if self.engine.round and self.engine.round.id==roundId and not self.finished then self.flight:setSafe(false) end end)
 self.flight:hold(false)
 for _,p in pairs(self.flight.pilots) do self.flight:newRound(p);if not p.duel then p.team=nil end end -- teams are dealt again as each joins (a duel keeps its own)
 for _,player in ipairs(Players:GetPlayers()) do player:SetAttribute("BountySet",nil);self:rivalAttributes(player,tostring(player.UserId)) end
 for player in pairs(self.joined) do
  if not self.matchmaking:admit(player) then self.joined[player]=nil;player:SetAttribute("InMatch",false) end
 end
 self.bots.eligibility=self.matchmaking.class or "rookie";self.bots.mode=mode or "FFA"
 self.flight.mode=mode or "FFA";self.flight.eligibility=self.bots.eligibility
 local zone=self.flight.room:FindFirstChild("ControlZone");if zone then zone.Transparency=mode=="CONTROL" and .84 or 1 end
 for player in pairs(self.joined) do
  if player.Parent and self.profiles:view(player) and not self.flight.pilots[player] then
   local key,skin,trail=self.flight.selectedLooks(player)
   local kept=self.flight:giveBack(player,true)
   local p=self.flight:add(player,{loadout=self.flight.selectedLoadout(player),skin=skin,trail=trail,lookKey=key,seat=kept and kept.seat})
   if p then self:bind(p);player:SetAttribute("JoinQueued",false) else self:queueJoin(player) end
  end
 end
 for _,kept in pairs(self.flight.kept) do kept.worn=nil end -- (still at the menu: a new round, a whole plane)
 -- Planes carried over join the new round (and get their team) before bots fill the empty desks around them.
 local function bindNew() for _,p in pairs(self.flight.pilots) do if not p.practice and (not p.identity or p.identity.matchId~=self.engine.round.id) then self:bind(p) end end end
 self.day:stop();bindNew();self.bots:fill();bindNew();self.day:begin(mode or "FFA")
end
-- Practice flight (Stage 6, first 60 seconds): the player flies in the live room but is nobody's enemy, is not in
-- the match and earns nothing (practice is never reward-eligible). Their screen walks them through it.
-- The tutorial's own empty room (MILESTONES "Tutorial"): a private server with no match and no bots. Studio stands in
-- for one with the DevTutorialRoom attribute on ReplicatedStorage.FlyFightPaper.
function Runtime:tutorialRoom()
 return self.matchmaking:isTutorialRoom() or Root:GetAttribute("DevTutorialRoom")==true
end
-- A lesson in the room you are in (Alan 2026-12-29: opening a practice room took 5 to 12 s, "is it broken?"): a beginner alone in their own
-- room, or Studio, which can't move players. The bots leave (practice), the round and its clock wait, and it all comes back when the lesson
-- ends or somebody else comes in (join). A break waits too: back from the lesson the next match begins at once.
function Runtime:lessonRoom(on)
 if (Root:GetAttribute("DevTutorialRoom")==true)==on then return end
 if on then heldSince=os.clock()
 else
  if heldSince then held+=os.clock()-heldSince;heldSince=nil end
  self.flight.tutorialRoom=false
  if self.finished then self.flight:setSafe(true);self.combat.enabled=false;self.bots.enabled=false end
 end
 self.viewText=nil -- (the round's news goes out again, changed or not)
 Root:SetAttribute("DevTutorialRoom",on)
end
-- A new player's first minutes (Alan 2026-11-30; the release analysis's "count the first minutes"): Roblox's onboarding
-- funnel, Creator Dashboard > Analytics > Funnels. Only first-time milestones count: steps 1-5 before any finished
-- match, 6 and 7 as the first and second matches finish, 8 an earned chest opened before the second one ends (the welcome chest:
-- HangarService). Step numbers never change meaning: a new step goes on the end. Never in a tutorial room.
-- ponytail: step 8 counts an invited player's friend chest too; a welcome flag on openChest if that ever matters.
local FIRST_MINUTES={"Joined","Classroom loaded","Pressed Play","Took off","First fold","First match finished","Second match finished","Opened the welcome chest"}
local MATCHES_BEFORE={0,0,0,0,0,0,1,1}
function Runtime.firstMinutesStep(step,matches)
 return matches~=nil and (matches==MATCHES_BEFORE[step] or step==8 and matches==0) and FIRST_MINUTES[step] or nil
end
function Runtime:firstMinutes(player,step,matches)
 local profile=matches==nil and self.profiles:view(player)
 local name=Runtime.firstMinutesStep(step,matches or profile and profile.statistics and profile.statistics.matches)
 -- pcall: analytics must never stop the game
 if name and not self:tutorialRoom() then pcall(Analytics.LogOnboardingFunnelStepEvent,Analytics,player,step,name) end
end
-- Once a player's save has loaded: the first-minutes count, an invited player's chest, and this room's class for
-- Roblox's matchmaking. No tutorial question any more (Alan 2026-12-02: a first visit is guided by arrows on the
-- player's own screen, FirstVisit). In a tutorial room: which lesson they picked on the way in.
function Runtime:firstJoin(player)
 local join=player:GetJoinData()
 local data=join.TeleportData
 -- Came through a friend's invite (Alan 2026-11-30): Roblox names the inviter (our own invites also carry their id as
 -- launch data). ProfileService keeps it only for a new player.
 local by=join.ReferredByPlayerId
 if type(by)~="number" or by<1 then by=tonumber(join.LaunchData) end
 if by and by>=1 and by%1==0 and by~=player.UserId then self:reward(player.UserId,"invite:join:"..player.UserId,{kind="inviteJoin",by=by}) else by=nil end
 self:checkGroup(player)
 if type(data)=="table" and type(data.sentAt)=="number" then -- moved here from another room (MatchmakingAdapter:send): how long it took
  pcall(Telemetry.event,player,"RoomMove",math.clamp(os.time()-data.sentAt,0,600),"Step - arrived","To - "..tostring(Root:GetAttribute("RoomClass")))
 end
 if self:tutorialRoom() then
  if type(data)=="table" and type(data.lesson)=="string" then player:SetAttribute("StartLesson",data.lesson) end
  return
 end
 task.spawn(function()
  local deadline=os.clock()+30
  while player.Parent and not self.profiles:view(player) and os.clock()<deadline do task.wait(.5) end
  local profile=self.profiles:view(player)
  local plane=type(data)=="table" and data.plane
  if profile and type(plane)=="table" then -- the plane they had picked in the room they came from (not in the save); checked, it came through their device
   if not player:GetAttribute("SelectedPreset") and type(plane.preset)=="number" and profile.presets[plane.preset] then player:SetAttribute("SelectedPreset",plane.preset) end
   local catalog=self.flight.catalog
   if not player:GetAttribute("SelectedClass") and type(plane.class)=="string" and catalog:classById(plane.class) and catalog:classLoadout(plane.class,EconomyRules.levelForXP(profile.xpMilli)) then player:SetAttribute("SelectedClass",plane.class) end
  end
  if profile then self:firstMinutes(player,2,profile.statistics.matches);self:pilotRating(player,profile) end
  if profile and profile.firstMatch then pcall(Telemetry.cameBack,player,profile.firstMatch,os.time()//86400) end
  if profile then self:inviteChest(player,by,profile) end
 end)
end
-- The player's pilot rating (PilotRating, Alan 2026-12-08), put on the Player so BotService can keep the room's
-- average bot level as players come and go; PilotBeginner: not out of beginner rooms yet, so no veterans or aces here.
-- Studio: DevPilotLevel (Dev > Match) plays at that bot level instead of the saved one.
function Runtime:pilotRating(player,profile)
 local rating=profile.statistics.rating
 local dev=testing and player:GetAttribute("DevPilotLevel")
 if type(dev)=="number" then rating=Config.bots.rating.start+(dev-1)*Config.bots.rating.points_per_level end
 player:SetAttribute("PilotRating",rating)
 player:SetAttribute("PilotBeginner",type(dev)~="number" and not Beginner.graduated(profile))
 return rating
end
-- An invited player's chest on the main menu (Alan 2026-11-30, pick B; client InviteWelcome): while it waits for their
-- first real match, InviteChest = the friend's name and InviteFace = their id (ProfileRuntime clears them when the chest
-- arrives).
function Runtime:inviteChest(player,by,profile)
 local f,new=profile.friends,profile.statistics.matches==0 -- (new: straight to the desk, so no note first; the chest on the board shows it when tapped)
 local from=f and not f.gifted and (f.invitedBy>0 and f.invitedBy or new and by) -- (this join's inviteJoin may not be saved yet)
 if not from then return end
 player:SetAttribute("InviteFace",from)
 task.spawn(function()
  local ok,name=pcall(Players.GetNameFromUserIdAsync,Players,from)
  if player.Parent then player:SetAttribute("InviteChest",ok and name or "Your friend") end
 end)
end
-- The group's join reward (Alan 2026-11-30): a chest once for a member, checked on join and when the client says the
-- player just joined. Off while config economy friends.group_id is 0 (no group yet). After a join (tries > 1) Roblox
-- may still say "not a member" for a moment, so it asks again a few seconds apart.
function Runtime:checkGroup(player,tries,again)
 local group=Economy.friends.group_id
 if group==0 then return end
 task.spawn(function()
  -- IsInGroupAsync keeps its first answer for the whole server session (Roblox caches it per peer; only the client
  -- that showed the join box forgets it), so a join made since still reads "not a member" (Alan's sister, 2026-12-07:
  -- joined, no chest). Then the player's group list is fetched instead.
  local function member()
   local ok,yes=pcall(player.IsInGroupAsync,player,group)
   if ok and yes then return true end
   local listed,groups=pcall(GroupService.GetGroupsAsync,GroupService,player.UserId)
   if listed and type(groups)=="table" then for _,g in groups do if g.Id==group then return true end end end
   return false,(not ok and "IsInGroupAsync failed" or "")..(not listed and " GetGroupsAsync failed" or "")
  end
  local yes,why
  for try=1,tries or 1 do
   yes,why=member()
   if yes or not player.Parent or try==(tries or 1) then break end
   task.wait(3)
  end
  if not yes then
   if (tries or 1)>1 then warn("Group chest: "..player.UserId.." said they joined but isn't in the group "..why) end
   return
  end
  if not player.Parent then return end
  local deadline=os.clock()+30
  while player.Parent and not self.profiles:view(player) and os.clock()<deadline do task.wait(.5) end
  local profile=self.profiles:view(player)
  if again then self:reward(player.UserId,"group:dev:"..os.clock(),{kind="groupReward",again=true})
  elseif profile and profile.friends and not profile.friends.group then self:reward(player.UserId,"group:"..player.UserId,{kind="groupReward"}) end
 end)
end
-- What a lesson step asks the server for (docs/systems/tutorial.md), all at once or a piece at a time:
-- {freeze=true/false (hold the lesson still while its note is read), slow=true/false (aiming's slow motion) or a share of speed, gentle=true/false (bounce off walls), repair=true (full Health), eraser=true (swap in the training plane with its eraser), drill=name in TrainingCourse.DRILLS or false
-- (practice target planes), pal=mode or false (Combat Training's one enemy: "circle" flies the course and never
-- shoots, "pellet" starts behind you and its shots hit you from behind until you're at half Health (BotService:palAmbush), "eraser" fires slow erasers until one misses)}.
-- Targets and Pals fight only this player (CombatService:enemy) and can never fold them (CombatService:hit).
local PAL_MODES={circle=true,pellet=true,eraser=true,away=true,tail=true} -- (away, tail: the Crash Course's, BotService:palFly)
-- A place of the small map's course (SmallMaps), in the world.
local function way(p,name) return p.area.turn*Vector3.new(table.unpack(p.area.map.course[name])) end
-- A practice target's whole path, so the lead ring can follow the real curve rather than guess from its turn
-- (FlightHUD); heldAt = frozen at that moment (TrainingCourse.pathAt).
local function publishDrill(d) d.model:SetAttribute("DrillPath",game:GetService("HttpService"):JSONEncode(d.drill.path)) end
function Runtime:lesson(player,cmd)
 local p=self.flight.pilots[player]
 if type(cmd)~="table" or not p or not p.practice or not (p.area or self:tutorialRoom()) then return end
 if type(cmd.slow)=="boolean" then p.slow=cmd.slow and Course.SLOW_MO or nil;p.model:SetAttribute("SlowMo",p.slow) end
 -- A share of speed (Flight School's hoops and landing: a little slower, not slow motion).
 if type(cmd.slow)=="number" and cmd.slow>=Course.SLOW_MO and cmd.slow<=1 then p.slow=cmd.slow;p.model:SetAttribute("SlowMo",p.slow) end
 if cmd.repair==true then p.model:SetAttribute("Health",p.stats.health) end
 -- The Crash Course: in the air at once, low Lift before the fan, torn before the way home, its balloons, and a tired runaway.
 if p.crash then
  if cmd.air==true and p.model:GetAttribute("State")=="DESK" then p.body.CFrame=CFrame.lookAt(way(p,"start"),way(p,"facing"));self.flight:fly(p) end
  if cmd.lift==.25 or cmd.lift==1 then p.model:SetAttribute("Lift",(p.model:GetAttribute("LiftMax") or 90)*cmd.lift) end
  if cmd.land==true then p.noLand=nil end
  if cmd.hurt==true then p.model:SetAttribute("Health",math.ceil(p.stats.health*.3)) end
  if cmd.home==true and p.model:GetAttribute("State")=="FLYING" then self.flight:replace(p) end -- (Skip on the way home: on its desk for the guns)
  if cmd.balloons==false then self:clearBalloons(p) end
  local foe=self.flight.byId["tutorialFoe"..player.UserId]
  if foe and foe.pal and foe.pal.way then
   if cmd.tire==true then foe.pal.gap,foe.pal.speed=math.max(60,foe.pal.gap-60),math.max(.7,foe.pal.speed-.1) end
   if cmd.past==true and foe.pal.mode=="tail" then foe.pal.mode,foe.pal.shoots,foe.pal.gap,foe.pal.speed,foe.pal.at="past",nil,190,.9,workspace:GetServerTimeNow() end
  end
 end
 -- Combat School's last part hands over the eraser: the plane refolds in the air with one on right click.
 if cmd.eraser==true and not table.find(p.loadout.weapon_mounts,"eraser") then self.flight:refold(p,Loadouts.make(self.flight.catalog,"training")) end
 if type(cmd.gentle)=="boolean" then p.gentle=cmd.gentle;p.model:SetAttribute("Gentle",cmd.gentle or nil) end
 -- Read, then act (Alan 2026-10-19): the player's plane, targets and Pal hold still while the note is read.
 if type(cmd.freeze)=="boolean" then
  local now=workspace:GetServerTimeNow()
  for _,q in pairs(self.flight.pilots) do if q==p or q.foeOf==p.id then
   self.flight:freeze(q,cmd.freeze)
   -- A target's sweep runs on the clock: stop that clock while held, so it and its lead ring stay put (Alan 2026-10-21).
   local d=q.drill
   if d and cmd.freeze and not d.path.heldAt then d.path.heldAt=now;publishDrill(q)
   elseif d and not cmd.freeze and d.path.heldAt then d.t0+=now-d.path.heldAt;d.path.t0,d.path.heldAt=d.t0,nil;publishDrill(q) end
  end end
 end
 local drift=p.crash and cmd.balloons=="drift"
 if cmd.drill==false or Course.DRILLS[cmd.drill] or drift then
  local list=not drift and Course.DRILLS[cmd.drill] or {}
  if drift then
   self:clearBalloons(p)
   for i=1,math.clamp(type(cmd.left)=="number" and cmd.left==cmd.left and cmd.left or 3,1,3) do local spec=table.clone(Course.BALLOONS[i]);spec.keep=cmd.near==true and 120 or 200;table.insert(list,spec) end -- (`keep`: how near they let you come)
  end
  for _,other in pairs(table.clone(self.flight.pilots)) do if other.drill and other.foeOf==p.id then self.flight:remove(other,"vacancy") end end
  if not drift or #list==3 then player:SetAttribute("DrillDown",0) end
  -- Each target goes in clear air near where the pilot is now: no part of the room within its reach, and a clear
  -- line from the pilot. ponytail: tries a fixed list of spots, falls back to the hand-checked course points.
  -- The same exact shapes the planes collide with (FlightService's room checks), tested with a ball of that reach.
  local overlap,sight,ball=self.flight.overlap,self.flight.cast,Instance.new("Part")
  ball.Shape=Enum.PartType.Ball;ball.Anchored,ball.CanCollide,ball.CanTouch,ball.Transparency=true,false,false,1;ball.Parent=workspace
  local heading=p.body.CFrame.LookVector*Vector3.new(1,0,1);heading=heading.Magnitude>.1 and heading.Unit or Vector3.zAxis
  local taken={}
  local function sideOf(center) local flat=(center-p.body.Position)*Vector3.new(1,0,1);return flat.Magnitude>1 and flat.Unit:Cross(Vector3.yAxis) or Vector3.xAxis end
  local function clear(spec,center)
   for _,other in taken do if (other-center).Magnitude<60 then return false end end
   if workspace:Raycast(p.body.Position,center-p.body.Position,sight) then return false end
   ball.Size=Vector3.one*((spec.depth or 0)+25)*2
   for _,point in Course.sweep(spec,center,sideOf(center)) do
    ball.Position=point;if #workspace:GetPartsInPart(ball,overlap)>0 then return false end
   end
   return true
  end
  local function spotFor(spec,i)
   for _,center in Course.candidates(spec,p.body.Position,heading) do if clear(spec,center) then return center end end
   if p.area then return p.body.Position+heading*spec.range end
   return Course.POINTS[(i-1)%#Course.POINTS+1]
  end
  for i,spec in ipairs(list) do
   local center=spotFor(spec,i);table.insert(taken,center)
   if drift then self:balloon(player,p,i,spec,center,sideOf(center))
   elseif not self:addDrill(player,p,spec,i,center,sideOf(center)) then break end
  end
  ball:Destroy()
 end
 -- The Range: the plane hangs still on the stage and only turns to aim (FlightController follows `Pinned`).
 if cmd.range==true then
  local origin=Course.RANGE.origin
  self:rangeStage()
  local seat=origin*CFrame.new(Course.RANGE.seat)
  p.pin=seat.Position;p.keepLift=true;p.gentle=true;p.model:SetAttribute("Pinned",p.pin);p.model:SetAttribute("Gentle",true)
  if p.model:GetAttribute("State")~="FLYING" then p.body.CFrame=seat;self.flight:fly(p) end
  self:rangePick(player,player:GetAttribute("RangeRows") or "all")
 end
 if cmd.pal==false or PAL_MODES[cmd.pal] then
  local id="tutorialFoe"..player.UserId;local foe=self.flight.byId[id]
  if cmd.pal==false then
   if foe then self.flight:remove(foe,"vacancy") end
   player:SetAttribute("TutorialFoe",nil);return
  end
  -- Only the eraser Pal carries an eraser, so the pellet fights have no lock-on warnings. A Pal kept from another
  -- step (or a replayed lesson) gets refolded when it has the wrong one (Alan 2026-10-22: INCOMING in step 8).
  local loadout=Loadouts.make(self.flight.catalog,cmd.pal=="eraser" and "training" or "training_pellets")
  if not foe then
   foe=self.flight:add(nil,{id=id,foeOf=p.id,area=p.area,seat=p.area and p.area.seats[2],name="Paper Pal",tier="rookie",loadout=loadout,loadoutName="training"})
   if not foe then return end
  elseif (table.find(foe.loadout.weapon_mounts,"eraser")~=nil)~=(cmd.pal=="eraser") then
   foe.loadout=loadout;self.flight:replace(foe)
  end
  -- Pals fly exactly your speed (same plane; Alan 2026-10-19: slower ones were harder, you overshoot and circle
  -- them) and can't crash or run out of Lift (gentle).
  foe.foeOf=p.id;foe.lessonPlayer=player;foe.gentle=true;foe.model:SetAttribute("Gentle",true)
  foe.pal={mode=cmd.pal,eraserLast=cmd.pal=="away",speed=1,at=workspace:GetServerTimeNow(),eraserSlow=foe.pal and foe.pal.eraserSlow or .8}
  if p.area then
   local ways={};for i,at in p.area.map.course.away do ways[i]=p.area.turn*Vector3.new(table.unpack(at)) end
   foe.pal.way,foe.pal.again,foe.pal.i,foe.pal.gap,foe.pal.shoots=ways,p.area.map.course.again,1,cmd.pal=="tail" and 120 or 300,cmd.pal=="tail" or nil
  end
  player:SetAttribute("TutorialFoe",id)
  -- The next Pal now, not after the wait. The ambush (pellet) always starts afresh behind you, even if the last
  -- step's Pal already came back ahead of you, or the step restarted (Alan 2026-10-21: it kept appearing in front).
  local state=foe.model:GetAttribute("State")
  if state=="DESTROYED" or cmd.pal=="pellet" and state~="DESK" then self.flight:replace(foe) end
  self.bots:placePal(foe) -- in the air now, so the step's read pause holds it too
 end
end
-- The Crash Course's balloons (TrainingCourse.BALLOONS): card targets like the Range's, popped by a shot or by flying into one.
function Runtime:balloon(player,p,i,spec,center,side)
 local id="balloon"..player.UserId.."_"..i;local old=self.combat.cards[id]
 if old then self.combat:removeCard(old) end
 spec.color="balloon";self.combat:addCard(p,id,spec,center,side)
end
function Runtime:clearBalloons(p)
 for _,c in pairs(table.clone(self.combat.cards)) do if c.foeOf==p.id and c.spec.ball then self.combat:removeCard(c) end end
end
-- One Combat School practice target plane on its spot (TrainingCourse.DRILLS), flown there by FlightService.
function Runtime:addDrill(player,p,spec,i,center,side)
 local d=self.flight:add(nil,{foeOf=p.id,id="drill"..player.UserId.."_"..i,name="Target",loadout=self.flight.catalog:starterLoadout(),loadoutName="pellet"})
 if not d then return nil end
 self.bots.brains[d.id]=nil -- no brain: FlightService flies it on its spot
 d.foeOf=p.id;d.lessonPlayer=player;d.drill={spec=spec,t0=workspace:GetServerTimeNow(),center=center,face=p.body.Position,side=side}
 local function v(x) return {x.X,x.Y,x.Z} end
 d.drill.path={t0=d.drill.t0,center=v(center),face=v(d.drill.face),side=v(side),speed=spec.speed,span=spec.span,depth=spec.depth,bob=spec.bob,phase=spec.phase,weave=spec.weave}
 publishDrill(d)
 for _,key in {"OriginalHealth","MaxHealth","Health"} do d.model:SetAttribute(key,spec.health) end;d.model:SetAttribute("DrillOf",player.UserId)
 d.hasLaunched=true;d.body.CFrame=Course.pose(spec,center,0,p.body.Position,side);self.flight:fly(d)
 return d
end
-- The Range's targets in the picked rows (`RangeRows`), each a painted card that is the target itself
-- (CombatService:addCard): any that folded (and were cleared away) come back on a fresh stick; ones in rows no longer
-- picked are lowered (`Lowered`: RangeTargets tips them back) and taken away.
function Runtime:rangeTargets(player,p)
 local origin=Course.RANGE.origin
 local rows=player:GetAttribute("RangeRows") or "all"
 for i,spec in ipairs(Course.RANGE.targets) do
  local id="card"..player.UserId.."_"..i;local c=self.combat.cards[id]
  if rows=="all" or spec.row==rows then
   if not c then
    local target=Course.difficulty(spec,player:GetAttribute("RangeDifficulty"))
    self.combat:addCard(p,id,target,origin*spec.at,origin.RightVector)
   end
  elseif c then self:lowerCard(c) end
 end
end
-- Tipped back out of sight (`Lowered`: RangeTargets), then taken away; rangeTargets brings a fresh one when wanted.
function Runtime:lowerCard(c)
 if c.model:GetAttribute("Lowered") then return end
 c.model:SetAttribute("Lowered",true)
 task.delay(.7,function() self.combat:removeCard(c) end)
end
-- The Range's controls (RangeStage), clicked with the crosshair (client RangeBoard): rows, difficulty, a loadout,
-- Reset. Any change starts the score over (docs/plan/TUTORIAL-PLAN.md "The Hangar Range").
local RANGE_ROWS={close=true,medium=true,long=true,all=true}
function Runtime:rangeAction(player,what)
 local p=self.flight.pilots[player]
 if not p or not p.pin then return end
 if RANGE_ROWS[what] then self:rangePick(player,what)
 elseif Course.DIFFICULTY[what] then
  player:SetAttribute("RangeDifficulty",what)
  for i in ipairs(Course.RANGE.targets) do local c=self.combat.cards["card"..player.UserId.."_"..i];if c then self:lowerCard(c) end end
 elseif what:match("^load%d$") then
  -- The Range's own five builds (any part, never match builds); the one picked is remembered in the save.
  local slot=tonumber(what:sub(5));local profile=self.profiles:view(player);local preset=profile and profile.rangePresets and profile.rangePresets[slot]
  if not preset then return end
  player:SetAttribute("RangeSlot",slot);self.flight:refold(p,preset.loadout)
  if profile.rangeSlot~=slot then self.profiles:enqueue(player,{kind="rangeSlot",slot=slot}) end
 elseif what~="reset" then return end
 player:SetAttribute("RangeShots",0);player:SetAttribute("RangeHits",0)
end
-- A shot hit a row-picker plate: those rows stand, that plate stays down (the others stand back up).
function Runtime:rangePick(player,rows)
 local p=self.flight.pilots[player]
 if not p or not p.pin or p.area then return end -- (the Crash Course is there for its hangar only)
 player:SetAttribute("RangeRows",rows);player:SetAttribute("RangeShots",0);player:SetAttribute("RangeHits",0)
 local stage=workspace:FindFirstChild("RangeStage")
 for _,plate in stage and stage:GetChildren() or {} do
  if plate:GetAttribute("RangePick") then
   plate:SetAttribute("Down",plate:GetAttribute("RangePick")==rows);plate.CanQuery=plate:GetAttribute("RangePick")~=rows
  end
 end
 self:rangeTargets(player,p)
end
-- The Range's stage (RangeStage: the puppet theatre from the concept), built once when someone first opens the Range.
function Runtime:rangeStage()
 if not workspace:FindFirstChild("RangeStage") then RangeStage.build(Course.RANGE.origin) end
end
-- No round here: flying, shooting and the lesson's one enemy run without a clock, a score or a roster.
function Runtime:quietRoom()
 self.flight.tutorialRoom=true;self.flight.active=true;self.flight:setSafe(false);self.combat.enabled=true;self.bots.enabled=true
 self.flight:hold(false)
 for _,other in pairs(table.clone(self.flight.pilots)) do
  if other.kind=="bot" and not other.foeOf then self.flight:remove(other,"vacancy");self.bots.brains[other.id]=nil end
 end
end
-- The Dev menu's "Fan Circle": the player alone in a small map (SmallTown) with their own plane, while the match here waits; again: back.
-- ponytail: only with nobody else flying in the room; lessons and duels will open their own maps beside a match.
function Runtime:smallMap(player,name)
 local mine=self.flight.pilots[player]
 local back=mine and mine.area
 for _,p in pairs(self.flight.pilots) do
  if p.player and p.player~=player then player:SetAttribute("MenuMessage","Somebody else is flying here: the small map needs the room to yourself.");return end
 end
 if mine then self:withdraw(player) end
 self.flight:giveBack(player)
 if back then self:lessonRoom(false);self:join(player);self.bots:fill();return end
 self:lessonRoom(true)
 self.view:FireAllClients({phase="READY",mode="FFA",pilots={},serverTime=os.clock()})
 self:quietRoom()
 local area=self.flight:openArea(name,{player})
 local key,skin,trail=self.flight.selectedLooks(player)
 if self.flight:add(player,{area=area,seat=area.seats[1],loadout=self.flight.selectedLoadout(player),practice=true,skin=skin,trail=trail,lookKey=key}) then player:SetAttribute("InMatch",true) end
end
-- The Crash Course (Alan 2026-12-29, docs/decisions/2026-12-30-the-crash-course-in-fan-circle.md): one player's own Fan Circle beside the
-- match, in the room they are in; nobody moves anywhere. Its map stands from the first desk's question, or the first part, to the end.
function Runtime:courseMap(player)
 self.maps=self.maps or {}
 local mine=self.maps[player]
 if not mine then
  self.mapAt=self.mapAt or setmetatable({},{__mode="k"})
  if not player:GetAttribute("ClassroomLoaded") or os.clock()-(self.mapAt[player] or -9)<3 then return nil end
  mine={};self.mapAt[player]=os.clock();self.maps[player]=mine
  local area=self.flight:openArea("fanCircle",{player})
  mine.area,area.kept=area,true
  if self.maps[player]~=mine or not player.Parent then area.kept=nil;self.flight:leaveArea(area);if self.maps[player]==mine then self.maps[player]=nil end;return nil end -- (they left while it was being made)
 end
 while not mine.area do task.wait() end
 return self.maps[player]==mine and mine.area or nil
end
function Runtime:dropMap(player)
 player:SetAttribute("OwnLesson",nil);self.viewText=nil -- (the round's news again, changed or not)
 local mine=self.maps and self.maps[player];if not mine then return end
 self.maps[player]=nil
 if mine.area then mine.area.kept=nil;self.flight:leaveArea(mine.area) end
end
-- Its parts: `quick` (the first desk: the flight alone) or `crash` (the same flight, then the rest); `crash2` in the hangar, on the Range's
-- stage; `crash3` back in the small map with the plane built there. With nobody else in the room its match waits (lessonRoom).
local COURSE={quick=true,crash=true,crash2=true,crash3=true}
function Runtime:course(player,lesson)
 self.entering=self.entering or {}
 if self.entering[player] then return end
 self.entering[player]=true
 local area=self:courseMap(player)
 self.entering[player]=nil
 local profile=self.profiles:view(player)
 if not area or not profile then return end
 local was=self.flight.pilots[player]
 local built=was and was.pin and was.loadout
 if was then self:withdraw(player) end
 self.flight:giveBack(player)
 player:SetAttribute("OwnLesson",area.slot)
 self.view:FireClient(player,{phase="READY",mode="FFA",pilots={},serverTime=os.clock()}) -- (the match goes off their screen)
 if not self:tutorialRoom() and #Players:GetPlayers()==1 and not Root:GetAttribute("DevBeside") then self:lessonRoom(true) end
 if self:tutorialRoom() then self:quietRoom() else self.flight.active=true end
 local hangar=lesson=="crash2"
 local slot=profile.rangeSlot
 if hangar then -- (its plane is saved with every tap: over a Range build nobody has touched, while there is one)
  for i,build in profile.rangePresets do if BuilderModel.equal(build.loadout,self.flight.catalog:starterLoadout()) then slot=i;break end end
  player:SetAttribute("RangeSlot",slot)
 end
 local key,skin,trail=self.flight.selectedLooks(player,hangar)
 local p=self.flight:add(player,{area=area,seat=area.seats[1],practice=true,skin=skin,trail=trail,lookKey=key,loadoutName=hangar and "range" or "training",
  loadout=hangar and profile.rangePresets[slot].loadout or lesson=="crash3" and built or Loadouts.make(self.flight.catalog,"training_crash")})
 if not p then return end
 p.crash,p.lessonIs,p.lessonAt=true,lesson,os.clock()
 if hangar and self.maps[player] then self.maps[player].hangar=true end -- (the chest asks for it: lessonDone)
 p.gentle,p.noLand,p.keepLift=true,true,hangar or lesson=="crash3"
 p.model:SetAttribute("Gentle",true)
 for _,name in {"DrillDown","PalFolds","EraserHits"} do player:SetAttribute(name,0) end
 player:SetAttribute("InMatch",true)
end
function Runtime:practice(player,lesson)
 if not player:GetAttribute("ClassroomLoaded") or not self.profiles:view(player) then return end
 -- How many new players take the tutorial (the first-minutes count's yes/no): Creator Dashboard > Analytics > Custom.
 if not self:tutorialRoom() and self.profiles:view(player).statistics.matches==0 then
  pcall(Analytics.LogCustomEvent,Analytics,player,"TutorialStarted",1,{[Enum.AnalyticsCustomFieldKeys.CustomField01.Name]="Lesson - "..tostring(lesson)})
 end
 if self.lobby then self.lobby:stop(player) end
 if COURSE[lesson] then self:course(player,lesson);return end
 if self.flight.pilots[player] then self:withdraw(player) end
 self.flight:giveBack(player)
 -- A lesson from a match room opens a private room for it, unless this room can be it (lessonRoom).
 player:SetAttribute("WantLesson",type(lesson)=="string" and lesson or nil) -- carried to the tutorial room
 if not self:tutorialRoom() and (self.matchmaking:alone(player) or not self.matchmaking:routeTutorial(player) and Run:IsStudio()) then
  self:lessonRoom(true)
  -- The paused match goes off the screen: its last news stayed up for good, so a break's screen hung over the lesson (Alan 2026-12-24).
  self.view:FireAllClients({phase="READY",mode="FFA",pilots={},serverTime=os.clock()})
 end
 if self:tutorialRoom() then
  self:quietRoom()
 else
  if self.matchmaking.transfers[player] then return end -- on its way to a private tutorial room
  if not self.engine.round or self.engine.phase=="READY" then self:begin("FFA") end
  if self.engine.phase~="ACTIVE" then player:SetAttribute("MenuMessage","Practice opens when the next round starts.");return end
 end
 -- Lessons fly a fixed training plane (Alan 2026-10-18); the player's own builds are untouched.
 -- The Range flies its own builds, starting on the one last flown there (Alan 2026-10-19).
 -- The Hangar Tour runs in the Range on the same builds (TUTORIAL-PLAN Lesson 3).
 local profile=self.profiles:view(player)
 local range=lesson=="range" or lesson=="hangar"
 local slot=profile.rangeSlot
 if range then player:SetAttribute("RangeSlot",slot) end
 local loadout=range and profile.rangePresets[slot].loadout or Loadouts.make(self.flight.catalog,lesson=="combat" and "training_pellets" or "training")
 local key,skin,trail=self.flight.selectedLooks(player,range) -- (a lesson's training plane wears your picked plane's)
 local p=self.flight:add(player,{loadout=loadout,loadoutName=range and "range" or "training",practice=true,skin=skin,trail=trail,lookKey=key})
 if not p then player:SetAttribute("MenuMessage","No free desk for practice right now. Try again in a moment.");return end
 -- Flight School can't be lost (Alan 2026-10-18): walls only bounce you off, Lift stops at 1 second and Boost at 0.01.
 -- Combat School's aiming part asks for gentle itself (lesson cmd); its fights keep crashes (Alan).
 p.lessonIs,p.lessonAt=lesson,os.clock()
 p.gentle=lesson=="flight";p.model:SetAttribute("Gentle",p.gentle or nil)
 -- Combat School is about aiming and fighting: Lift stays full the whole lesson (Alan 2026-10-19).
 p.keepLift=lesson=="combat" or range
 for _,key in {"DrillDown","PalFolds","PalEraserHits","PalEraserMisses","EraserHits"} do player:SetAttribute(key,0) end
 player:SetAttribute("InMatch",true)
end
function Runtime:join(player)
 if self.duels and self.duels.of[player] then return end
 if self.lobby then self.lobby:stop(player) end
 if not player:GetAttribute("ClassroomLoaded") then player:SetAttribute("MenuMessage","The classroom is still loading.");return end
 if not self.profiles:view(player) then return end
 self:firstMinutes(player,3)
 if not self.matchmaking:admit(player) then return end
 if Root:GetAttribute("DevTutorialRoom") then -- somebody else is having a lesson here: the match goes on; the Crash Course stays in its small map, another lesson asks for a room of its own
  for _,other in pairs(table.clone(self.flight.pilots)) do if other.practice and other.player and not other.area then self:withdraw(other.player) end end
  self:lessonRoom(false);task.defer(function() if not self.finished then self.bots:fill() end end)
 end
 self.joined[player]=true;player:SetAttribute("InMatch",true)
 -- Studio test hook: ReplicatedStorage.FlyFightPaper's DevMode attribute ("TDM"/"CONTROL") picks the first round's mode.
 if not self.engine.round or self.engine.phase=="READY" then local voted=self.ballot:take();self:begin(Root:GetAttribute("DevMode") or voted)
 elseif self.engine.phase=="ACTIVE" and not self.flight.pilots[player] then
  local key,skin,trail=self.flight.selectedLooks(player)
  local kept=self.flight:giveBack(player,true) or {} -- (their own desk, from the menu)
  local p=self.flight:add(player,{loadout=self.flight.selectedLoadout(player),skin=skin,trail=trail,lookKey=key,seat=kept.seat,worn=kept.worn})
  if p then self:bind(p);player:SetAttribute("JoinQueued",false)
  else self:queueJoin(player) end
 end
end
-- No bot could give up its desk right now: asked again every step of the match (Runtime:step). Somebody who came in between two matches was
-- forgotten here, and watched the whole next match without a plane (2026-12-24, found coming back from the Crash Course).
function Runtime:queueJoin(player)
 player:SetAttribute("JoinQueued",true);player:SetAttribute("MenuMessage","Waiting for a safe desk vacancy. You'll join automatically.")
end
function Runtime:withdraw(player)
 if self.duels and self.duels.of[player] and self.flight.pilots[player] and self.flight.pilots[player].duel then self.duels:leave(player);return end
 local p=self.flight.pilots[player]
 if p then if p.practice then self.flight:remove(p,"withdrawal") else self.flight:away(p) end end
 self.joined[player]=nil;player:SetAttribute("InMatch",false)
 player:SetAttribute("JoinQueued",false)
 if self.engine.round and self.engine.phase=="ACTIVE" then self.engine:withdraw(tostring(player.UserId));self.bots:fill() end
end
-- Round end (Alan 2026-10-17, docs/decisions/2026-10-17-rounds-never-stop.md): nobody leaves the room. Scoring
-- stops, nothing can hurt anyone, and every flying plane holds still for the winners' moment; the break in the Hangar follows (stepBreak).
local HOME_IN_THE_DARK=5 -- seconds: the camera has left everybody's plane (WinnersCutscene: 4), and is back at 16 or later
function Runtime:finish()
 if self.finished then return end
 self.flight:setSafe(true);self.combat.enabled=false;self.bots.enabled=false
 for _,shot in pairs(self.combat.shots) do local by=self.flight.byId[shot.owner];if not (by and by.area) then self.combat:finish(shot) end end -- (a small map's fly on)
 assert(self.engine:sealCombatDrain(self.engine.round.id,self.engine.round.lastSequence))
 self:scoringAttributes()
 for _,p in pairs(self.flight.pilots) do if p.player then self:payFlight(p) end end
 self.finished=true
 self.lastRound={mode=self.engine.round.mode,seconds=self.engine.round.endedAt-self.engine.round.startedAt,records=self.flight.records,shots=self.combat.totalFired-(self.startShots or 0),hits=self.combat.totalHits-(self.startHits or 0)}
 self:earnings()
 self:queueSettlement()
 local pilots={};for _,p in pairs(self.flight.pilots) do if p.practice and not p.area then table.insert(pilots,p) end end
 for _,p in ipairs(pilots) do
  self.flight:remove(p,"round_end")
  if p.player then p.player:SetAttribute("InMatch",false) end -- practice ends with the round
 end
 self.closed,self.ready={},{}
 for _,player in ipairs(Players:GetPlayers()) do player:SetAttribute("BreakReady",nil) end
 self.flight:hold(true) -- each client plays the winners' cutscene (src/client/WinnersCutscene.luau)
 -- While it is dark every player's plane goes home, one at a time, so the camera comes back to their own desk and closing the report card
 -- changes nothing behind it (Alan 2026-12-30: it came back to the plane in the air, and the card's X then jumped to the desk).
 local round=self.engine.round
 task.delay(HOME_IN_THE_DARK,function()
  for player,p in pairs(table.clone(self.flight.pilots)) do
   if self.engine.round~=round or self.engine.phase~="RESULTS" then return end
   if p.player and self.flight.pilots[player]==p then self.flight:home(p);task.wait(.2) end
  end
 end)
end
-- The break in your Hangar, in every room (Alan 2026-12-26, docs/decisions/2026-12-26-the-break-in-your-hangar.md): after the winners'
-- moment every plane stands at its own desk. Launch says "ready" (`ready`); the next match begins when every player here is, and with two or
-- more after break_seconds anyway. One player alone is waited for. Nobody is taken out of the Hangar: whoever isn't ready stays at the
-- desk and flies in when they like.
-- `closed`: who put the report card away already. They go to their desk at once; when all have, the winners' moment is over.
function Runtime:waitingFor(done)
 local count=0
 for player in pairs(self.joined) do if self.flight.pilots[player] and not done[player] then count+=1 end end
 return count
end
function Runtime:cardClosed(player)
 local p=self.flight.pilots[player]
 if self.engine.phase~="RESULTS" or not self.finished or not p or p.practice then return end
 self.closed[player]=true;self.flight:home(p)
end
-- Launch at the desk between two matches: true if this was a "ready" (or nothing), false if a match is on and the plane may go.
function Runtime:breakReady(p)
 local phase=self.engine.phase
 if self.flight.tutorialRoom or p.practice or phase~="RESULTS" and phase~="HANGAR" then return false end
 local player=p.player
 if player and not self.ready[player] and (phase=="HANGAR" or self.closed[player]) then
  self.ready[player]=true;player:SetAttribute("BreakReady",true)
  pcall(Telemetry.event,player,"BreakLaunch",math.floor(self.engine.now-(self.engine.round.endedAt or self.engine.now)),"Players - "..self:waitingFor({}))
 end
 return true
end
function Runtime:stepBreak()
 local engine=self.engine
 if engine.phase=="RESULTS" or engine.phase=="HANGAR" then self:startDuels() end
 if engine.phase=="RESULTS" then
  if self.closed and next(self.closed) and self:waitingFor(self.closed)==0 then engine.phaseEndsAt=engine.now end
 elseif engine.phase=="HANGAR" then
  local here=0;for _ in pairs(self.joined) do here+=1 end
  if self.ballot then self.ballot:step() end
  -- One person alone: with the vote up its clock runs as for many (Alan 2027-01-01); in a beginner room their Launch starts the match.
  if self:waitingFor(self.ready)==0 then engine.phaseEndsAt=engine.now
  elseif self.ballot and self.ballot.startsAt then engine.phaseEndsAt=self.ballot.startsAt
  elseif here<2 and (not self.ballot or self.ballot:beginners()) then engine.phaseEndsAt=math.huge
  elseif engine.phaseEndsAt==math.huge then engine.phaseEndsAt=engine.now+Config.rounds.break_seconds end
 end
end
function Runtime:phaseChanged(phase)
 if phase=="RESULTS" then self:openCrowd() elseif self.crowd then self:closeCrowd() end
 if phase=="HANGAR" then self.day:stop();self.ballot:open();self.flight:allHome() end
end
-- Playtime chart (docs/plan/PLAYTIME-REWARDS-PLAN.md): every second in the game counts (menus, building, matches)
-- while the player has pressed, moved or tapped something in the last 2 minutes (the client's "here" note, sent at
-- most every 20 s). Saved every 30 s and at a box's time.
-- ponytail: up to 30 s of counted time is lost when a player quits; an auto-clicker passes as a player (as in any
-- Roblox game; Roblox itself kicks after 20 idle minutes).
function Runtime:countPlaytime(player,dt)
 local touched=self.playtimeTouch[player]
 -- Telemetry: a minute with no press, move or tap, and where (once per idle stretch).
 if touched and os.clock()-touched>=60 and self.idleFrom[player]~=touched then
  self.idleFrom[player]=touched
  local p=self.flight.pilots[player]
  pcall(Telemetry.idle,player,p and p.model:GetAttribute("State"))
 end
 if not touched or not Playtime.counts(true,os.clock()-touched) then return end
 local seconds=player:GetAttribute("PlaytimeSeconds")
 -- Past the treasure the time counts toward the next map, up to one whole map.
 if not seconds or seconds>=Playtime.CARRY then return end -- not loaded yet, or a whole next map is already waiting
 local _,toGo=Playtime.nextBox({seconds=seconds})
 local pending=(self.playtimePending[player] or 0)+dt
 self.playtimePending[player]=pending
 local whole=math.floor(pending)
 if whole~=player:GetAttribute("PlaytimePending") then player:SetAttribute("PlaytimePending",whole) end
 if whole>=30 or (toGo and whole>=toGo) then self:flushPlaytime(player) end
end
function Runtime:flushPlaytime(player)
 local pending=self.playtimePending[player];if not pending then return end
 local whole=math.min(math.floor(pending),Economy.playtime.max_add_seconds)
 local day=self.profiles:playtimeMap(player)
 if not player.Parent or not day then self.playtimePending[player]=nil;return end
 if whole<1 then return end
 self.playtimePending[player]=pending-whole
 player:SetAttribute("PlaytimePending",math.floor(pending-whole))
 -- `at`: the save's last-seen time moves on while playing, so a server crash (no leaving) is not "15 minutes away".
 self.profiles:enqueue(player,{kind="playtimeAdd",day=day,seconds=whole,at=require(Root.Shared.DevClock).unix()},nil,function(ok,result)
  if ok and type(result)=="table" and #result.earned>0 then
   player:SetAttribute("PlaytimeStickers",(player:GetAttribute("PlaytimeStickers") or 0)+#result.earned)
  end
 end)
end
-- Somebody leaves mid-match: their downed planes and deaths go into the save now (Alan 2026-12-22: two kills, left early,
-- the profile never showed them). The match's end is too late: a room with one real player closes when they go. The end
-- pays only what came after (a rejoin keeps its row). A match, a win, missions and the rating still need the end.
function Runtime:saveLeaver(key)
 local r=self.engine.round
 local row=r and r.participants[key]
 if not row or row.controllerType~="human" then return end
 self.leaverStats=self.leaverStats or {}
 local saved=self.leaverStats[key] or {kills=0,deaths=0,times=0}
 local kills,deaths=row.kills-saved.kills,row.deaths-saved.deaths
 if kills+deaths<=0 then return end
 self.leaverStats[key]={kills=row.kills,deaths=row.deaths,times=saved.times+1}
 self:reward(row.userId,r.id..":left"..(saved.times+1)..":"..key,{kind="statistics",deltas={eliminations=kills,deaths=deaths}})
end
function Runtime:profileOf(userId) local player=Players:GetPlayerByUserId(userId);return player and self.profiles:view(player) end
function Runtime:queueSettlement()
 local r=self.engine.round
 self:returnBounties();self:dropDuels()
 for _,row in ipairs(r.result.participants) do
  if row.controllerType=="human" and not self.settledRows[row.key] then
   local rewards=self.finalRewards
   -- Flying with friends (Alan 2026-11-30): the +10%s gathered live (earnings) plus the end bonus's for the friends
   -- still here, paid with the final bonus (so a 2x boost doubles it; a player who left gets theirs too).
   -- (friendPaper already counts each friend, so friendBonusPaper takes it as one friend's worth.)
   local seen=self.friendsSeen and self.friendsSeen[row.actorId] or {}
   local atEnd=row.present and self:friendsHere(r.result.participants,row.userId,seen) or 0
   local wanted=row.wantedPaper or 0
   -- The claim is in the report total, but already paid when it was made (earnings) and outside every percentage.
   local ordinaryPaper=row.finalPaper-wanted
   local bonus=EconomyRules.friendBonusPaper((self.friendPaper and self.friendPaper[row.actorId] or 0)+ordinaryPaper*atEnd,1)
   local counted=0;for _ in pairs(seen) do counted+=1 end
   self.friendCounts=self.friendCounts or {};self.friendCounts[row.key]=counted>0 and {count=counted,paper=bonus} or nil
   local counts=row.present or row.completion==true -- (at the menu when it ended: it counts for a player who flew enough)
   local profile=counts and self:profileOf(row.userId)
   -- Tally marks (Alan 2026-12-01, docs/plan/TALLY-MARKS-PLAN.md): the marks held when the match ended add their share
   -- of the match's Paper, paid with the final bonus like the friends' (a 2x boost doubles it); then a properly played
   -- match draws one more, two in the top half of the scoreboard (participants come in scoreboard order).
   local marks=profile and profile.tallyMarks or 0
   local tally=EconomyRules.tallyBonusPaper(row.contribution*Economy.paper_per_point+self:flightPaper(row.actorId)+ordinaryPaper,marks)
   local add=EconomyRules.tallyAdd(table.find(r.result.participants,row),#r.result.participants,row.completion==true)
   self.tallyCounts=self.tallyCounts or {};self.tallyCounts[row.key]={marks=marks,paper=tally,added=add}
   if add>0 then self:reward(row.userId,r.id..":tally:"..row.key,{kind="tally",add=add}) end
   local finalPaper=ordinaryPaper+bonus+tally
   -- A match that went well (top 3 on the scoreboard): MenuController may ask about notifications after it (Alan 2026-12-07).
   local here=row.present and Players:GetPlayerByUserId(row.userId)
   if here then here:SetAttribute("GoodMatch",(table.find(r.result.participants,row) or 99)<=3) end
   -- A player a friend invited gets their invite chest after their first real match: flew and fought (the beginner
   -- rooms' "qualified" test, Alan 2026-11-30). An idle one tells them so on the report card (giftWaiting).
   if profile and profile.friends and profile.friends.invitedBy>0 and not profile.friends.gifted then
    if row.qualified then self:reward(row.userId,r.id..":invite:"..row.key,{kind="inviteGift"})
    else self.giftWaiting=self.giftWaiting or {};self.giftWaiting[row.key]=true end
   end
   -- Every new player's first chest (ProfileService welcomeChest), after their first match ever if no takedown
   -- earned it sooner (combatDeath); WelcomeChest flies it in.
   if profile and not profile.lessons.welcomeChest then self:reward(row.userId,"welcome:"..row.userId,{kind="welcomeChest"}) end
   -- A first match that pays any XP reaches level 2, so its first weapon is there to put on when it ends (UnlockCard; Alan
   -- 2026-12-24). By the numbers of 2026-12-24 a third of new players would have ended a 3-minute match a little short.
   local finalXP=row.finalXP
   if finalXP>0 and profile and profile.statistics and profile.statistics.matches==0 then finalXP=math.max(finalXP,Economy.xp_next_level_base-math.floor((profile.xpMilli or 0)/1000)) end
   if finalPaper>0 or finalXP>0 then self:reward(row.userId,r.id..":bonus:"..row.key,{kind="finalBonus",finalPaper=finalPaper,finalXP=finalXP},r.endedAt,function(input)
    rewards[row.key]={paper=wanted+finalPaper*input.multipliers.paper,xp=finalXP*input.multipliers.xp,missed=input.multipliers.paper==1 and finalPaper or 0,times=input.multipliers.paper}
    if self.friendCounts[row.key] then self.friendCounts[row.key].paper=bonus*input.multipliers.paper end
    if self.tallyCounts[row.key] then self.tallyCounts[row.key].paper=tally*input.multipliers.paper end
   end) else rewards[row.key]={paper=wanted,xp=0,missed=0} end
   if row.qualified then self:reward(row.userId,r.id..":qualification:"..row.key,{kind="qualification",matchId=r.id,activeSeconds=row.activeSeconds,events=row.qualifyingEvents}) end
   local ok,summary=pcall(self.missionSummary,self,row,r)
   if not ok then summary=false end
   local earned=self.earnedTotals
   local basePaper=summary and summary.paper
   -- Studio's "Dev: mission next match" (HangarService): this match finishes one more daily mission (ProfileService).
   local devPlayer=Run:IsStudio() and Players:GetPlayerByUserId(row.userId)
   local devMission=devPlayer and devPlayer:GetAttribute("DevMissionNextMatch")==true or nil
   if devMission then devPlayer:SetAttribute("DevMissionNextMatch",nil) end
   -- Matches per player per day, counted before ranks go in (docs/decisions/2026-11-30-ranks-by-level.md): the same
   -- rule as the matches statistic below. Creator Dashboard > Analytics > Custom shows its count, users and average per
   -- user each day. pcall: an analytics hiccup must never stop a match's rewards.
   local finisher=counts and Players:GetPlayerByUserId(row.userId)
   if finisher then pcall(Analytics.LogCustomEvent,Analytics,finisher,"MatchFinished",1,{[Enum.AnalyticsCustomFieldKeys.CustomField01.Name]="Mode - "..tostring(r.mode)}) end
   if finisher and summary then
    local humans=0
    for _,each in pairs(r.participants) do if each.controllerType=="human" then humans+=1 end end
    local plane=self.flight.byId and self.flight.byId[row.actorId]
    pcall(Telemetry.match,finisher,summary,table.find(r.result.participants,row),profile and EconomyRules.levelForXP(profile.xpMilli),
     {stats=self.missionStats and self.missionStats[row.key],loadout=plane and plane.loadout,count=#r.result.participants,humans=humans,
      builds=self.record and self.record:builds(row.actorId),
      friends=self.friendCounts and self.friendCounts[row.key] and self.friendCounts[row.key].count,bestCombo=row.bestCombo or 0,
      pilotLevel=row.rating and Rating.level(row.rating),roomLevel=self.bots:room()})
   end
   -- Gone to the menu before the end: the weapons they used still count.
   local gone,s=not counts and Players:GetPlayerByUserId(row.userId),self.missionStats and self.missionStats[row.key]
   if gone and s then pcall(Telemetry.gear,gone,r.mode,s.byGear,s) end
   if finisher and profile and profile.statistics then self:firstMinutes(finisher,profile.statistics.matches+6,profile.statistics.matches) end
   -- The pilot rating (PilotRating) and the Rank Points: a counted match's folds, deaths and finishing place, each a duel against the
   -- other plane's rating (participants come in scoreboard order).
   local ratingChange
   local above,below,mine={},{},table.find(r.result.participants,row)
   for i,other in ipairs(r.result.participants) do
    if mine and other~=row and other.present and other.rating then table.insert(i<mine and above or below,{other.rating,person=other.controllerType=="human" or nil}) end
   end
   if finisher and #above+#below>0 then self.aim:finished(finisher,#below/(#above+#below)) end -- (the aim help for their next match)
   if row.completion and row.rating and not row.eased then
    local rated=profile and profile.statistics.rated or Config.bots.rating.settle_matches
    ratingChange=Rating.match(row.rating,rated,row.rankFolds,row.rankDeaths,above,below)
   end
   -- Rank Points: a counted match's change; beginner matches give none, the last of them gives the first rank.
   local rankChange,rankFirst
   if row.completion and profile and profile.statistics then
    if Beginner.graduated(profile) then
     rankChange=RankPoints.match((RankPoints.of(profile.rank)),profile.statistics.rated,row.rankFolds,row.rankDeaths,above,below)
    else
     local st=profile.statistics
     local after={matches=st.matches+1,eliminations=st.eliminations+row.kills}
     if Beginner.graduated({qualification=profile.qualification,statistics=after}) then rankFirst=RankPoints.first(after.eliminations,after.matches) end
    end
   end
   -- A first match ever: its stamp in the save (telemetry: who comes back after which kind of first match).
   local first=finisher and profile and profile.statistics.matches==0 and {day=os.time()//86400,folds=row.kills,deaths=row.deaths,device=MatchRecord.deviceOf(finisher),
    lessons=(profile.lessons.flight or profile.lessons.combat or profile.lessons.hangar)==true} or nil
   local saved=self.leaverStats and self.leaverStats[row.key] or {kills=0,deaths=0} -- (paid when they left: saveLeaver)
   -- A match flown to its end, for the duel bot's start (shared/PilotForm).
   local form,flown=nil,row.completion and row.present and self.flight and self.flight.records and self.flight.records[row.actorId]
   if flown then
    local s=self.missionStats and self.missionStats[row.key]
    form=PilotForm.read(flown);form.seconds=s and s.states and s.states.FLYING
   end
   self:reward(row.userId,r.id..":stats:"..row.key,{kind="statistics",form=form,deltas={matches=counts and 1 or 0,wins=row.victory and row.present and 1 or 0,eliminations=row.kills-saved.kills,deaths=row.deaths-saved.deaths},rating=ratingChange,rankChange=rankChange,rankFirst=rankFirst,first=first,missions=summary,devMission=devMission},nil,nil,function(input)
    if not input.missions then return end
    local contribution=earned and earned[row.actorId]
    local final=rewards[row.key]
    local boostPaper=contribution and contribution.boostPaper or 0
    local finalBoost=final and final.paper-row.finalPaper or 0
    input.missions.paper=math.floor(basePaper+(contribution and contribution.flightPaper or 0)+boostPaper+finalBoost)
   end)
   -- Goals kept while the match was on (sendProfile) get the report card's gold star too.
   local star=self.banked and self.banked[row.key] and Players:GetPlayerByUserId(row.userId)
   if star then self.missionsFinished:FireClient(star,{true}) end
   self.settledRows[row.key]=true
  elseif row.controllerType=="bot" and not self.settledRows[row.key] then
   -- A match bot's desk marks grow by the players' rule (FlightService; Alan 2026-12-02): desk only, nothing paid.
   local p=self.flight and self.flight.byId and self.flight.byId[row.actorId] -- (a match settled without planes, as in tests: none)
   if p and p.tallyMarks then
    local add=EconomyRules.tallyAdd(table.find(r.result.participants,row),#r.result.participants,row.completion==true)
    p.tallyMarks=math.min(Economy.tally.max_marks,p.tallyMarks+add)
    self.flight.desks[p.seat]:SetAttribute("TallyMarks",p.tallyMarks)
   end
   self.settledRows[row.key]=true
  end
 end
 -- Handed off for independent retries. A failed player cannot freeze the intermission.
 self.settled=true
 local paid={};for _,row in ipairs(r.result.participants) do local ok,t=pcall(self.matchTotals,self,row);paid[row.key]=ok and t.paper or nil end -- (the report card's Paper)
 task.spawn(self.note,self,"save",workspace:GetServerTimeNow(),r.result,r.earnings,paid)
 if self.rewardQueue then self.rewardQueue:step() end
end
-- tick: only the client's 3-second refresh. The same save again is not sent (a phone unpacks it once for each of its 16 listeners), but
-- once every 30 s it is: a day change on the client's own clock is answered there.
function Runtime:sendProfile(player,tick)
 local profile=self.profiles:view(player,true)
 if profile then
  local e=self.profiles.entries[player]
  local boost=self.profiles.service:liveBoostView(e.account)
  -- The first three daily goals, shared with everyone: the cork board in this player's hangar (client HangarWalls).
  local live,finished,summary,key=self:liveMissions(player,profile.missions)
  if finished and #finished>0 and not self.banking[key] then
   local banking,banked=self.banking,self.banked
   banking[key]=self.profiles:enqueue(player,{kind="missionBank",missions=summary},nil,function(ok)
    banking[key]=nil
    if ok then banked[key]=true end
   end) or nil
  end
  if typeof(player)=="Instance" then
   local shown={}
   for i=1,math.min(3,live and live.daily and #live.daily or 0) do shown[i]=live.daily[i] end
   local ok,text=pcall(function() return game:GetService("HttpService"):JSONEncode(shown) end)
   if ok then player:SetAttribute("HangarGoals",text) end
  end
  local sent={paper=math.floor(profile.paperMilli/1000),xp=math.floor(profile.xpMilli/1000),ownership=profile.ownership,upgrades=profile.upgrades,tokensBought=profile.tokensBought,unfolds=profile.unfolds,credit=profile.credit,looks=profile.looks,chests=profile.chests,dailyGift=profile.dailyGift,
   missions=live,chestPaperAllowed=self.profiles.service:chestPaperAllowed(e.account,player),
   presets=profile.presets,rangePresets=profile.rangePresets,settings=profile.settings,lessons=profile.lessons,unlocksSeen=profile.unlocksSeen,qualification=profile.qualification,statistics=profile.statistics,capsule=profile.capsule,boosts=boost.status=="ok" and boost.value.boosts or profile.boosts,keptBoosts=profile.keptBoosts,mock=self.profiles.mock,
   friends=profile.friends and {thanked=#profile.friends.rewarded,group=profile.friends.group} or nil,
   trying=boost.status=="ok" and boost.value.trying or nil, -- the passes on a free try (a boost stands still)
   codeUsed=type(profile.extensions)=="table" and profile.extensions.code~=nil or nil,
   kept=self.profiles.service:takeKept(e.account)} -- missions paid by a day change, for the client's notice
  local ok,text=pcall(Http.JSONEncode,Http,sent)
  if tick and ok and e.sentText==text and os.clock()-e.sentAt<30 then return end
  e.sentText,e.sentAt=ok and text or nil,os.clock()
  self.profileView:FireClient(player,sent)
 end
end
function Runtime:matchTotals(row)
 local earned=self.earnedTotals[row.actorId] or {paper=row.contribution*Economy.paper_per_point,xp=row.contribution*Economy.xp_per_point}
 local final=self.finalRewards[row.key] or {paper=row.finalPaper,xp=row.finalXP,missed=row.finalPaper-(row.wantedPaper or 0)}
 return {paper=math.floor(earned.paper+final.paper),xp=math.floor(earned.xp+final.xp),
  doublePaper=math.floor(earned.paper+final.paper)-(row.wantedPaper or 0), -- what "Double this match" adds: no Most Wanted Paper
  missedPaper=math.floor((earned.missed or earned.paper)+(final.missed or final.paper)),
  paperTimes=math.max(earned.times or 1,final.times or 1)} -- (not paid yet: counted as 1x)
end
function Runtime:doubleMatch(player)
 local r=self.engine.round
 if self.engine.phase~="RESULTS" or not r or not r.result then return end
 for _,row in ipairs(r.result.participants) do
  if row.controllerType=="human" and row.userId==player.UserId then
   local totals=self:matchTotals(row)
   self.hangar:doubleMatch(player,{matchId=r.id,paper=totals.doublePaper,xp=totals.xp})
   return
  end
 end
end
function Runtime:step(dt)
 self.clock+=dt;if self.clock<ServerConfig.round.step_seconds then return end;self.clock%=ServerConfig.round.step_seconds
 Root:SetAttribute("TutorialRoom",self:tutorialRoom())
 for _,player in ipairs(Players:GetPlayers()) do self:countPlaytime(player,ServerConfig.round.step_seconds) end
 self:friendsTag()
 -- Rewards go out with or without a match (2026-12-07: the group's chest, given at the main menu with no round
 -- running, waited unsent; it was only stepped from earnings). Safe to step again there: a busy player is skipped.
 if self.rewardQueue then self.rewardQueue:step() end
 if self.voice then self:stepVoice() end
 if self.ballot then self.ballot:look() end
 self:menuDesks()
 -- The tutorial room has no match: the round engine waits (Studio's stand-in room resumes its paused match after).
 for _,p in pairs(self.flight.pilots) do if p.pin and p.player and not p.area and p.model:GetAttribute("State")=="FLYING" then self:rangeTargets(p.player,p) end end
 if self.flight.tutorialRoom then return end
 if self.engine.round then
  if self.engine.phase=="ACTIVE" then
   for player in pairs(self.joined) do
    if player:GetAttribute("JoinQueued") and player.Parent then self:join(player) end
   end
   for _,p in pairs(self.flight.pilots) do
    if p.identity then
     self:tally(p,"states",p.model:GetAttribute("State"),ServerConfig.round.step_seconds)
     self:note("tick",p,ServerConfig.round.step_seconds,workspace:GetServerTimeNow(),self.combat.eraser)
     if p.player and p.model:GetAttribute("State")=="FLYING" then self:tally(p,"zones",Telemetry.zone(p.body.Position),ServerConfig.round.step_seconds) end
     self.engine:observe(p.id,{state=p.model:GetAttribute("State"),protected=self.flight:protected(p,workspace:GetServerTimeNow()),eligible=true,overlay=p.overlay==true,position=p.body.Position})
     if p.player and p.model:GetAttribute("State")=="FLYING" then
      self:gearCount(p,nil,"seconds",ServerConfig.round.step_seconds)
      p.flightSeconds=(p.flightSeconds or 0)+ServerConfig.round.step_seconds;self:flightEarn(p,"air",ServerConfig.round.step_seconds);self:payFlight(p,false)
      self:aimNote(p,"air",ServerConfig.round.step_seconds)
      for _,gun in ipairs(p.loadout.weapon_mounts) do if gun then self:tally(p,"gunSeconds",gun,ServerConfig.round.step_seconds) end end -- (two of a gun: twice the seconds)
      local direction=p.body.CFrame.LookVector
      if not p.activityDirection or direction:Dot(p.activityDirection)<.995 then self.engine:controlActivity(p.id);p.activityDirection=direction end
     end
    end
   end
  end
  self:stepBreak()
  if self.devEnd then -- a dev "end:" button pressed between rounds: one phase of the break a step, then the new round ends
   local phase=self.engine.phase
   if phase=="RESULTS" or phase=="HANGAR" then self.engine.phaseEndsAt=self.engine.now
   elseif phase=="ACTIVE" then self.devEnd=nil;self.engine:_close(self.engine:_clock(),"dev_end") end
  end
  if self.day then self.day:step() end
  self.engine:tick();self:botBounty();self:stepDuels();self:stepReactions();self:stepCrowd();self:earnings()
  if self.engine.phase=="ENDING" then self:finish() end
  if self.engine.phase~=self.lastPhase then self.lastPhase=self.engine.phase;self:phaseChanged(self.engine.phase) end
  if self.finished and not self.settled then self:queueSettlement() end
  if self.engine.phase=="READY" and self.settled and next(self.joined) then local voted=self.ballot:take();self:begin(Root:GetAttribute("DevMode") or voted) end
 end
 local snapshot=table.clone(self.engine:publicSnapshot())
 -- Every row carries its pilot's rank badge (shared/Ranks), from the flight record kept for the round.
 local function ranked(row) local record=self.flight.records and self.flight.records[row.actorId];if record then row.level,row.prestige,row.rank=record.level,record.prestige,record.rank end end
 local pilots={};for i,row in ipairs(snapshot.pilots or {}) do pilots[i]=table.clone(row);ranked(pilots[i]) end;snapshot.pilots=pilots -- (the engine's rows are frozen)
 if self.engine.phase=="HANGAR" then snapshot.waiting=self:waitingFor(self.ready) end
 if snapshot.phaseEndsAt==math.huge then snapshot.phaseEndsAt=nil end -- (one player: the break waits for them)
 snapshot.endsAt=self.engine.round and self.engine.round.endsAt;snapshot.serverTime=roundNow()
 if self.engine.round and self.engine.round.result then
  local result=table.clone(snapshot.result);result.participants={}
  for _,public in ipairs(snapshot.result.participants) do
   local copy=table.clone(public)
   for _,private in ipairs(self.engine.round.result.participants) do
    if public.actorId==private.actorId then
     local totals=self:matchTotals(private)
     copy.paper=totals.paper;copy.doublePaper=totals.doublePaper;copy.missedPaper=totals.missedPaper;copy.paperTimes=totals.paperTimes;copy.xp=totals.xp;local friends=self.friendCounts and self.friendCounts[private.key]
     copy.friends=friends and friends.count;copy.friendPaper=friends and math.floor(friends.paper);copy.giftWaiting=self.giftWaiting and self.giftWaiting[private.key]
     local tally=self.tallyCounts and self.tallyCounts[private.key];copy.tally=tally and {marks=tally.marks,paper=math.floor(tally.paper),added=tally.added}
    end
   end
   ranked(copy)
   table.insert(result.participants,copy)
  end
  snapshot.result=result
 end
 -- To every phone only when something on it changed, or the second a clock shows (it was ten times a second, changed or not, each
 -- unpacked for a dozen listeners).
 local now=snapshot.serverTime
 snapshot.serverTime=nil
 local ok,text=pcall(Http.JSONEncode,Http,snapshot)
 local clock=math.ceil((snapshot.endsAt or 0)-now).." "..math.ceil((snapshot.phaseEndsAt or 0)-now)
 if ok and text==self.viewText and clock==self.viewClock then return end
 self.viewText,self.viewClock=ok and text or nil,clock
 snapshot.serverTime=now
 self:tellRoom(self.view,snapshot)
end
return Runtime
