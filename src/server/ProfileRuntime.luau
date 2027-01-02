-- One ProfileStore session per player. Rewards mutate its in-memory Data;
-- autosaves and final saves are the only normal DataStore writes.
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Http=game:GetService("HttpService")
local Root=game.ReplicatedStorage.FlyFightPaper
require(script.Parent.RewardQueue) -- Register offline flushing before ProfileStore's close hook.
local ProfileStore=require(script.Parent.Packages.ProfileStore)
local Profile=require(script.Parent.ProfileService)
local CosmeticOwners=require(script.Parent.CosmeticOwners)
local Leaderboards=require(script.Parent.Leaderboards)
local RankPoints=require(Root.Shared.RankPoints)
local Telemetry=require(script.Parent.Telemetry)
local Schema=require(Root.Shared.ProfileSchema)
local Looks=require(Root.Shared.LooksRules)
local Emotes=require(Root.Shared.EmoteRules)
local Economy=require(Root.Shared.EconomyRules)
local Commerce=require(Root.Shared.CommerceRules)
local Playtime=require(Root.Shared.PlaytimeRules)
local Beginner=require(Root.Shared.BeginnerRules)
local Config=require(Root.Generated.Server).profiles
local Rating=require(Root.Generated.Gameplay).bots.rating
local Capsule=require(Root.Shared.Capsule)
local CapsuleBadge=require(Root.Generated.Economy).time_capsule.badge -- "First Fold Beta Tester"; 0 = none
local Runtime={};Runtime.__index=Runtime
local rewardKinds={tally=true,contribution=true,finalBonus=true,qualification=true,statistics=true,inviteJoin=true,inviteGift=true,inviteReward=true,groupReward=true,firstFoldGift=true,welcomeChest=true,crashChest=true,lessonGift=true}
function Runtime.new(catalog)
 ProfileStore.SetConstant("AUTO_SAVE_PERIOD",Config.auto_save_seconds)
 ProfileStore.SetConstant("START_SESSION_TIMEOUT",Config.load_timeout_seconds)
 ProfileStore.SetConstant("SESSION_STEAL",Config.session_steal_seconds)
 ProfileStore.SetConstant("LOAD_REPEAT_PERIOD",Config.load_repeat_seconds)
 ProfileStore.SetConstant("FIRST_LOAD_REPEAT",Config.first_load_repeat_seconds)
 local store=ProfileStore.New(Config.data_store,Schema.defaults(catalog))
 local mock=Run:IsStudio()
 local self=setmetatable({catalog=catalog,entries={},mock=mock,stopping=false,store=mock and store.Mock or store},Runtime)
 self.service=Profile.new({catalog=catalog,mock=mock,unix=require(Root.Shared.DevClock).unix})
 self.cosmeticOwners=CosmeticOwners.new(Config.data_store,mock)
 self.boards={} -- (Studio reads the live boards but never writes them; without Studio access to API services, none)
 for _,name in Leaderboards.NAMES do pcall(function()self.boards[name]=game:GetService("DataStoreService"):GetOrderedDataStore(name=="RankPoints" and name..RankPoints.SEASON or name)end) end -- (Rank Points: a new board every season)
 pcall(function()self.boards.MatchLevel=game:GetService("DataStoreService"):GetDataStore("MatchLevel")end) -- (the level for Roblox's matchmaking)
 self.leaderboards=Leaderboards.new(self.boards,mock);self.leaderboards:start()
 if not mock then self.cosmeticOwners:startBackfill(Config.data_store) end
 ProfileStore.OnError:Connect(function(_,storeName,key)
  if storeName~=Config.data_store then return end
  for player,e in pairs(self.entries) do
   if key=="Player_"..player.UserId then
    e.saveDelayed=true
    player:SetAttribute("ProfileStatus","Saving delayed. Progress is held in this server.")
   end
  end
 end)
 Players.PlayerAdded:Connect(function(player)self:load(player)end)
 Players.PlayerRemoving:Connect(function(player)
  -- Later removal callbacks may still award a valid contribution. Drain them before ending.
  local e=self.entries[player]
  if e then self:endTest(e);self:left(player);self:seen(player);self:rememberRewardMultipliers(player,e);e.leaving=true;e.releaseAt=os.clock();self.service:setProducerConnected(e.account,false) end
 end)
 for _,player in Players:GetPlayers() do self:load(player) end
 game:BindToClose(function()
  self.stopping=true
  for player in pairs(self.entries) do self:release(player) end
  local deadline=os.clock()+Config.shutdown_seconds
  -- ProfileStore waits for its own final writes and refuses confirmation reads during shutdown.
  while next(self.entries) and not ProfileStore.IsClosing and os.clock()<deadline do task.wait(Config.worker_seconds) end
 end)
 return self
end
function Runtime:left(player) -- the save as it leaves, for whoever asked (ComebackNotes); once, before it can't be read
 if self.onBountyLeave then self.onBountyLeave(player) end
 if self.onLeave and not (self.entries[player] or {}).leaving then pcall(self.onLeave,player,self:view(player)) end
end
function Runtime:bountyNotice(e,result)
 if result.type=="BountySet" or result.type=="BountyBack" or result.type=="BountyClaimed" then
  pcall(Telemetry.event,e.player,result.type,result.amount)
 end
 if result.type=="BountyBack" then
  local remote=Root:FindFirstChild("CombatEvents")
  if remote and e.player.Parent==Players then pcall(remote.FireClient,remote,e.player,{{kind="bountyBack",amount=result.amount}}) end
 end
end
-- Paper won off another pilot (a bounty, Most Wanted) is in the save now: the client's counting Paper note plays it.
function Runtime:paperNote(e,amount)
 local remote=Root:FindFirstChild("CombatEvents")
 if remote and e.player.Parent==Players then pcall(remote.FireClient,remote,e.player,{{kind="paper",amount=amount}}) end
end
-- Run behind older queued operations. Nothing yields between changing the wallet and returning the decision to combat.
function Runtime:bountyOp(player,input)
 local e=self.entries[player]
 if not e or not e.loaded or e.closing or not self:flush(e) then return false,"profile_unavailable" end
 if not self:enqueue(player,input) then return false,"profile_unavailable" end
 local consumed,result=self:process(e)
 if not consumed then
  -- A refused round action must never spend later from the worker queue.
  table.remove(e.queue,1)
  return false,"profile_unavailable"
 end
 return result.status=="ok",result.code
end
-- A claimed bounty reaches its winner as a message in their save, as a gift does: here, in another server or gone home.
-- Sent only once the setter's own save says it is owed (before that, a stopped server simply gives it back). A repeat is
-- known by its id (bountyPaid), so the setter's note may go as soon as the message is stored.
function Runtime:deliverBounty(e)
 local profile=e.profile
 local pay=not e.real and profile.Data.bountyPayout
 if not pay or e.bountySending or os.clock()<(e.nextBountyTry or 0) then return end
 e.nextBountyTry=os.clock()+Config.retry_max_seconds
 local saved=profile.LastSavedData and profile.LastSavedData.bountyPayout
 if not saved or saved.id~=pay.id then
  if profile:IsActive() then profile:Save() end -- (OnAfterSave comes back here)
  return
 end
 e.bountySending=true
 task.spawn(function()
  local ok,sent=pcall(function()
   return self.store:MessageAsync("Player_"..pay.to,{kind="bounty",id=pay.id,amount=pay.amount})
  end)
  e.bountySending=false
  if ok and sent then self:bountyOp(e.player,{kind="bountySent",bountyId=pay.id})
  elseif not ok then warn("Bounty delivery delayed: "..tostring(sent)) end
 end)
end
function Runtime:seen(player) -- the leaving time, for the 15 minutes away (tally marks, playtime map)
 local now=self.service.unix()
 if Schema.integer(now) and now>0 then self:enqueue(player,{kind="seen",at=now}) end
end
function Runtime:release(player)
 local e=self.entries[player]
 if e then self:endTest(e);self:left(player);self:seen(player);self:rememberRewardMultipliers(player,e);e.leaving=true;e.releaseAt=0;self.service:setProducerConnected(e.account,false) end
end
function Runtime:rememberRewardMultipliers(player,e)
 local capture=self.service:producerCapture(e.account)
 if capture.status=="ok" then
  self.rewardMultipliers=self.rewardMultipliers or {};self.rewardMultipliers[player.UserId]=assert(Schema.copy(capture.value))
 end
end
function Runtime:hasPlayer(userId)
 return Players:GetPlayerByUserId(userId)~=nil
end
function Runtime:giftsReady()
 return not self.stopping and not ProfileStore.IsClosing and (self.mock or ProfileStore.DataStoreState=="Access")
end
function Runtime:giftSeen(player,n)
 local e=self.entries[player]
 if not e or not Schema.integer(n) then return end
 for _=1,math.min(n,#(e.giftInbox or {})) do table.remove(e.giftInbox,1) end
 self:update(e)
end
function Runtime:messageReward(userId,input,source,test)
 if test then return true end -- (earned on the test account, which is gone)
 if self:hasPlayer(userId) or (not self.mock and ProfileStore.DataStoreState~="Access") then return false end
 if not input.multipliers and (input.kind=="contribution" or input.kind=="finalBonus") then
  local capture=self.rewardMultipliers and self.rewardMultipliers[userId]
  if capture then input.multipliers=assert(Schema.copy(capture)) end
 end
 return self.store:MessageAsync("Player_"..userId,{kind="reward",source=source,input=assert(Schema.copyOperation(input))})
end
function Runtime:load(player)
 if self.entries[player] or self.stopping then return end
 local e={player=player,account=tostring(player.UserId),queue={},seen={},callbacks={},loaded=false,leaving=false,failures=0}
 self.entries[player]=e;player:SetAttribute("ProfileStatus","Loading");player:SetAttribute("BountyOk",false)
 task.spawn(function()
  if not self.mock then
   local deadline=os.clock()+Config.access_wait_seconds
   while ProfileStore.DataStoreState=="NotReady" and os.clock()<deadline and not e.leaving and not self.stopping do task.wait(Config.worker_seconds) end
   -- ProfileStore can fall back to memory without API access. Never accept that as live saving.
   if ProfileStore.DataStoreState~="Access" then
    self.entries[player]=nil;player:SetAttribute("ProfileStatus","Saving unavailable")
    if player.Parent then player:Kick("Saving is unavailable. Please rejoin later; your existing progress has not been replaced.") end
    return
   end
  end
  local loadDeadline=os.clock()+Config.load_timeout_seconds
  local ok,profile=pcall(function()
   return self.store:StartSessionAsync("Player_"..player.UserId,{Cancel=function()
    return self.stopping or e.leaving or player.Parent~=Players or os.clock()>=loadDeadline
   end})
  end)
  if not ok or not profile then
   self.entries[player]=nil;player:SetAttribute("ProfileStatus","Progress unavailable. Rejoin to retry.")
   warn("Profile load failed for player "..player.UserId)
   if player.Parent and not e.leaving then player:Kick("Your saved progress could not be loaded. Please rejoin later.") end
   return
  end
  if e.leaving or self.stopping or player.Parent~=Players then profile:EndSession();self.entries[player]=nil;return end
  local attached=self.service:attach(e.account,profile,{connected=true,mapLoaded=player:GetAttribute("ClassroomLoaded")==true})
  if attached.status~="ok" then
   warn("Profile refused for player "..player.UserId..": "..tostring(attached.code))
   profile:EndSession();self.entries[player]=nil
   if player.Parent then player:Kick("Your progress needs recovery. It has not been reset.") end
   return
  end
  profile:AddUserId(player.UserId)
  e.profile=profile
  self.service:chestPaperAllowed(e.account,player)
  if attached.bountyBack then
   local n=attached.bountyBack
   local after=profile.Data
   local before=table.clone(after);before.paperMilli-=n*Economy.MILLI
   pcall(Telemetry.saved,player,{kind="bountyBack"},before,after,{type="BountyBack",amount=n})
   self:bountyNotice(e,{type="BountyBack",amount=n})
  end
  if self.mock then
   if typeof(player)=="Instance" and workspace:GetAttribute("DevNewPlayer")~=true then self:seasoned(e) end
   -- Real players only: the unit tests' stand-in players keep the full dev account they were written for.
   self:devAccount(e,not (typeof(player)=="Instance" and workspace:GetAttribute("DevAccountLevel")))
   attached=self.service:view(e.account)
  end
  e.loaded=true;e.snapshot=attached.value;e.lastSavedVersion=profile.LastSavedData and profile.LastSavedData.version or -1
  -- The playtime map (Alan 2026-12-01): after away_seconds away it starts over, unless its treasure waits; the stops
  -- already earned on the old map are taken for the player first (an earned prize is never lost).
  local map=attached.value.playtime
  e.playtimeMap=map.day
  if Playtime.startsOver(map,self.service:awaySeconds(e.account) or 0) then
   for box=1,Playtime.BOX_COUNT-1 do
    if Playtime.canTake(map,box) then self:enqueue(player,{kind="playtimeBox",day=map.day,box=box}) end
   end
   e.playtimeMap=map.day+1
  end
  if self.cosmeticOwners then self.cosmeticOwners:observe(e,attached.value) end
  profile.OnSave:Connect(function()
   self:flush(e)
   -- On the test account the real save only learns that you are still here: a crash is then not "15 minutes away".
   if e.real then profile.Data.seenAt=math.max(profile.Data.seenAt,self.service.unix()) end
   local session=self.service.sessions[e.account]
   if session then self.service:_advance(session) end
  end)
  profile.OnAfterSave:Connect(function(data)
   if data.bountyPayout and e.profile==profile then e.nextBountyTry=nil;self:deliverBounty(e) end
   if self.cosmeticOwners and not self.mock then self.cosmeticOwners:observe(e,data) end
   e.lastSavedVersion=data.version;e.saveDelayed=false
   if e.closing and not profile:IsActive() and not ProfileStore.IsClosing then
    local version=not self.mock and profile.KeyInfo.Version or nil
    local ok,saved=pcall(function()return self.store:GetAsync("Player_"..player.UserId,version)end)
    -- Inactivity precedes the final write; only its saved version has a cleared session lock.
    -- A failed read doesn't block: worst case is the old race, never a session stuck open.
    if ok and saved and (saved.Session or saved.Data.generation~=profile.Data.generation or saved.Data.version<profile.Data.version) then return end
    if self.entries[player]==e then self.service:detach(e.account);self.entries[player]=nil end
   end
  end)
  profile.OnSessionEnd:Connect(function()
   if ProfileStore.IsClosing then e.closing=true;return end
   if e.closing or self.stopping then return end
   self:endTest(e)
   self.service:detach(e.account)
   if self.entries[player]==e then self.entries[player]=nil end
   player:SetAttribute("ProfileStatus","Session moved. Please rejoin.")
   if player.Parent then player:Kick("Your profile was opened in another server. Please rejoin to continue safely.") end
  end)
  profile:MessageHandler(function(message,processed)
   if type(message)~="table" then return end
   local input
   if message.kind=="gift" then
    if not Schema.validGift(message) then return end
    input={kind="giftReceived",giftId=message.giftId,from=message.from,fromName=message.fromName,key=message.key}
   elseif message.kind=="reward" then
    input=Schema.copyOperation(message.input)
    if type(input)~="table" or not rewardKinds[input.kind] or not Schema.id(input.id) or not input.id:match("^reward%w+:%d+$") or type(message.source)~="string" or input.rewardSource~=message.source then return end
   elseif message.kind=="bounty" then
    if not Schema.id(message.id) or not Schema.bountyAmount(message.amount) then return end
    input={kind="bountyClaim",bountyId=message.id,amount=message.amount}
   else return end
   while self.entries[player]==e and not e.closing and profile:IsActive() do
    -- (a gift or a late reward waits for the real profile)
    if not e.real and self:enqueue(player,input,nil,function(ok)if ok then processed()end end) then return end
    task.wait(Config.worker_seconds)
   end
  end)
  self:update(e)
  self:resumeTest(player)
  local nextStatus=0;local processed=0
  while self.entries[player]==e and not e.closing do
   if e.profile.Data.bountyPayout then self:deliverBounty(e) end
   local op=e.queue[1]
   if op then
    processed+=1
    if processed>=Config.operations_per_tick then processed=0;task.wait(Config.worker_seconds) end
    if not self:process(e) then
     e.failures+=1
     warn("Profile operation delayed for player "..player.UserId.."; retrying this player's queue")
     player:SetAttribute("ProfileStatus","Rewards delayed. Retrying.")
     task.wait(math.min(Config.retry_max_seconds,2^math.min(e.failures,3)))
    end
   elseif e.leaving and os.clock()>=(e.releaseAt or 0) then
    e.closing=true
    self.service:setProducerConnected(e.account,false)
    profile:EndSession()
   else
    if os.clock()>=nextStatus then self:update(e);nextStatus=os.clock()+Config.status_seconds end
    task.wait(Config.worker_seconds)
   end
  end
 end)
end
-- Checkout must wait for the lock in storage, not just the operation in Data.
-- Run outside the worker so a slow save never holds up this player's other rewards.
function Runtime:confirmDoubleLock(e,op,version)
 local profile=e.profile;if not profile or not Schema.integer(version) then return false end
 local deadline=os.clock()+Config.access_wait_seconds
 local requested=false
 local function matches(lock)
  return lock and lock.matchId==op.matchId and lock.paper==op.paper and lock.xp==op.xp
 end
 while self.entries[e.player]==e and not e.leaving and not e.closing and profile:IsActive() do
  if not matches(profile.Data.doubleLocks[op.key]) then return false end
  local saved=profile.LastSavedData
  if saved and saved.version>=version and saved.doubleLocks and matches(saved.doubleLocks[op.key]) then return true end
  if os.clock()>=deadline then return false end
  if not requested then
   requested=true
   local ok,sent=pcall(profile.Save,profile)
   if not ok or sent==false then return false end
  else task.wait(Config.worker_seconds) end
 end
 return false
end
function Runtime:process(e)
 local op=e.queue[1];if not op then return true end
 local before=e.profile and e.profile.Data -- (replaced, not changed, by a save change: Telemetry compares the two)
 local success,result=pcall(function()return self.service:apply(e.account,op,e.player:GetAttribute("DayOffset"))end)
 if not success or (result.status~="ok" and result.status~="error") then return false end
 table.remove(e.queue,1);e.failures=0
 if result.status=="ok" and before and e.profile.Data~=before and op.kind~="creatorGift" then pcall(Telemetry.saved,e.player,op,before,e.profile.Data,result.value) end
 if result.status=="ok" and not result.replayed and
  (op.kind=="bountyClaim" or op.kind=="bountySet" or op.kind=="bountyBack") then
  self:bountyNotice(e,result.value)
 end
 if result.status=="ok" and result.value.type=="GiftReceived" then
  e.giftInbox=e.giftInbox or {};table.insert(e.giftInbox,{from=result.value.from,key=result.value.key})
 end
 -- Invite chests arrive like gifts (client GiftMoment, Alan 2026-11-30): the chest, who it's about, and why. Not the
 -- group's: the main menu's Free chest opens it straight away (Alan 2026-12-07: the gift note piled on the menu, "ugly").
 local value=result.status=="ok" and result.value
 if value and value.chest and (value.type=="InviteGift" or value.type=="InviteReward") then
  local about=value.type=="InviteGift" and value.by or value.type=="InviteReward" and value.friend or nil
  if value.type=="InviteGift" then e.player:SetAttribute("InviteChest",nil);e.player:SetAttribute("InviteFace",nil) end -- (off the menu board: InviteWelcome)
  task.spawn(function()
   local ok,name=false,nil
   if about then ok,name=pcall(Players.GetNameFromUserIdAsync,Players,about) end
   e.giftInbox=e.giftInbox or {}
   table.insert(e.giftInbox,{from=ok and name or "",key="chest:"..value.chest,why=value.type=="InviteGift" and "invite" or value.type=="InviteReward" and "thanks" or "group",count=value.count})
   if not e.closing then pcall(self.update,self,e) end
  end)
 end
 -- Start indexing the saved prize while the chest opens. Group rapid openings into one save.
 if result.status=="ok" and result.value.type=="ChestOpened" and not self.mock and not e.chestSavePending then
  e.chestSavePending=true
  task.delay(math.max(0,(e.nextChestSave or 0)-os.clock()),function()
   e.chestSavePending=false
   if not e.closing and e.profile:IsActive() then
    e.nextChestSave=os.clock()+10
    e.profile:Save()
   end
  end)
 end
 if result.status=="ok" and not result.replayed and result.value.finishedMissions and #result.value.finishedMissions>0
  and self.onMissionsFinished and e.player.Parent==Players then
  local sent,err=pcall(self.onMissionsFinished,e.player,result.value.finishedMissions)
  if not sent then warn("Mission notification failed: "..tostring(err)) end
 end
 local done=e.callbacks[op.id];e.callbacks[op.id]=nil
 if done then
  task.defer(function()
   if op.kind=="doubleLock" and result.status=="ok" and not self.mock then
    if not self:confirmDoubleLock(e,op,result.value.version) then done(false,"double_lock_unsaved");return end
   end
   local ok=result.status=="ok"
   done(ok,ok and result.value or result.code,not ok and result.value or nil)
  end)
 end
 if result.status=="error" then warn("Profile operation refused for player "..e.player.UserId..": "..tostring(result.code)) end
 self:update(e)
 if result.status=="ok" and not result.replayed then -- (after update: the note counts up to the Paper attribute it sets)
  if result.value.type=="BountyClaimed" then self:paperNote(e,result.value.amount)
  elseif op.kind=="finalBonus" and op.rewardSource and op.rewardSource:find(":wanted:",1,true) then self:paperNote(e,op.finalPaper) end
 end
 return true,result
end
-- Studio test accounts (self.mock is only true in Studio; live saves never get these).
-- everything (Alan, 2026-10-08; skins and trails 2026-11-18): every part, skin and trail owned at max level with plenty of Paper, so every build can be saved and
-- tested. Its unlocks count as opened (Alan 2026-11-12: the unsaved test account opened a 34-item backpack every Play;
-- test the backpack with the DevUnlock / DevLevelUp attributes, UnlockMoment.luau).
-- A level account (Alan 2026-11-12, to see the buy buttons): workspace DevAccountLevel (default 12) and DevAccountPaper
-- (default 3,000): that level, only its free gear, that Paper, no boosts and no "2x forever" passes (the maker's own Roblox
-- account owns both, so without this a boost could never be seen waiting in Studio; checkPasses leaves it alone too).
-- Alan's Studio-only dev button (DevTools) switches between them in Play; the level account comes back as he left it.
local TEST_PAPER=100000*Economy.MILLI
local KEPT={"xpMilli","paperMilli","unlocksSeen","ownership","upgrades","tokensBought","unfolds","presets","looks","boosts","keptBoosts"}
local function xpFor(want) -- the least XP that is this level
 local lo,hi=0,1e12
 while lo<hi do local mid=(lo+hi)//2; if (Economy.levelForXP(mid) or 1)>=want then hi=mid else lo=mid+1 end end
 return lo
end
-- Studio's pretend save is somebody who has played for a while: every lesson and tip had, out of the beginner rooms, bots at a good player's
-- level (Alan 2027-01-01: "stop treating me like a brand new player unless I press brand new player").
local PLAYED={matches=40,wins=12,eliminations=400,deaths=200,level=4}
function Runtime:seasoned(e)
 local data=e.profile.Data;local s=data.statistics
 if s.matches>0 then return end
 data.statistics=table.clone(s);data.lessons=table.clone(data.lessons)
 for _,key in {"matches","wins","eliminations","deaths"} do data.statistics[key]=PLAYED[key] end
 data.statistics.rating=Rating.start+(PLAYED.level-1)*Rating.points_per_level;data.statistics.rated=PLAYED.matches
 for lesson in Schema.LESSONS do data.lessons[lesson]=true end
end
function Runtime:unlockEverything(data)
 data.ownership=table.clone(data.ownership);data.presets=assert(Schema.copy(data.presets))
 -- every skin and trail too (Alan 2026-11-18), keeping what is worn
 local owned={};for _,list in ipairs({Looks.config().skins,Looks.config().trails}) do for _,look in ipairs(list) do owned[look.id]=true end end
 data.looks={owned=owned,worn=data.looks.worn}
 for _,list in ipairs({self.catalog.weapons,self.catalog.utilities}) do for _,part in ipairs(list) do data.ownership[part.id]=true end end
 data.xpMilli=math.max(data.xpMilli,xpFor(50));data.paperMilli=math.max(data.paperMilli,TEST_PAPER)
 data.unlocksSeen=math.max(data.unlocksSeen,Economy.levelForXP(data.xpMilli) or 1)
end
function Runtime:devAccount(e,everything)
 local data=e.profile.Data
 if everything then
  if e.player:GetAttribute("DevAll")==false then
   e.devLevel={};for _,key in KEPT do e.devLevel[key]=data[key] end
   data.boosts,data.keptBoosts=e.devBoosts[1],e.devBoosts[2]
  end
  self:unlockEverything(data)
 elseif e.devLevel then
  e.devBoosts={data.boosts,data.keptBoosts}
  for _,key in KEPT do data[key]=e.devLevel[key] end
 else
  local fresh=Schema.defaults(self.catalog)
  e.devBoosts={data.boosts,data.keptBoosts};data.boosts,data.keptBoosts=fresh.boosts,fresh.keptBoosts
  local lo=xpFor(math.clamp(math.floor(tonumber(workspace:GetAttribute("DevAccountLevel")) or 12),1,50))
  data.xpMilli=lo;data.paperMilli=math.floor(tonumber(workspace:GetAttribute("DevAccountPaper")) or 3000)*1000
  data.unlocksSeen=math.max(1,Economy.levelForXP(lo) or 1);data.ownership=fresh.ownership;data.upgrades,data.tokensBought,data.unfolds={},0,0;data.presets=fresh.presets;data.looks=fresh.looks
 end
 if not everything then e.devLevel=nil end
 e.player:SetAttribute("DevAll",everything)
 self.service:restartClock(e.account)
end
function Runtime:devSwitch(player)
 local e=self.entries[player]
 if not (self.mock and e and e.loaded and not e.closing) then return end
 self:endTest(e)
 self:devAccount(e,not e.player:GetAttribute("DevAll"))
 self:update(e)
end
function Runtime.isTester() return false end -- (nobody, until Bootstrap hands in the list: Testers.has)
function Runtime.isCreator() return false end -- (the same: Testers.creator, asked in Runtime:update)
-- The test account, live too, for the owner and the listed testers (self.isTester: Testers; Alan 2026-12-15 and 17, docs/decisions/2026-12-15-live-test-account.md): everything
-- unlocked ("all") or +100,000 Paper ("paper") on a COPY of the profile, held only in this server's memory; "off" goes
-- back. The real profile is parked in e.real: its session stays open and locked, its 2x time stands still, and no
-- operation reaches it, so leaving, a server move or a crash can only bring the real one back. A tester's choice is the one
-- thing written on the real save (settings.testAccount): the next room or visit starts on it again (resumeTest).
-- "new" (Studio and FFP Test): the copy is a save nobody has played on, to go through a first visit.
-- "triple": the copy owns both 2x passes and has two bought boosts of each kind waiting (3x: BoostClock; the owner's Dev menu).
-- "code": the copy has used no creator's code and has neither 2x pass, as a new player (the owner's Dev menu, to see the Codes page through again; Alan 2026-12-30).
function Runtime:testAccount(player,kind)
 local e=self.entries[player]
 if not e or not e.loaded or e.leaving or e.closing or not self:flush(e) then return false end
 if kind=="new" or kind=="code" or kind=="triple" then self:endTest(e) end -- (a fresh copy each time)
 if kind=="off" then self:endTest(e)
 else
  if e.profile.Data.bounty or e.profile.Data.bountyPayout then return false end
  if not e.real then
   local copy={Data=kind=="new" and Schema.defaults(self.catalog) or assert(Schema.copy(e.profile.Data)),IsActive=function()return true end,Save=function()return false end} -- nothing to save to
   if kind=="code" then -- (before the copy's clock starts: it keeps the pass)
    copy.Data.boosts.permanentXP,copy.Data.boosts.permanentPaper=false,false
    if copy.Data.extensions then copy.Data.extensions.code=nil end
   elseif kind=="triple" then
    local data=copy.Data
    data.boosts={paperSeconds=0,xpSeconds=0,permanentPaper=true,permanentXP=true};data.keptBoosts={xp_900=2,paper_900=2}
    data.extensions=data.extensions or {};data.extensions.paidBoosts=table.clone(data.keptBoosts)
   end
   local account="-"..e.account -- (still a number: missions are dealt from it)
   if self.service:attach(account,copy,{connected=true,mapLoaded=true}).status~="ok" then return false end
   self.service.sessions[account].chestPaperAllowed=self.service.sessions[e.account].chestPaperAllowed
   self.service:setProducerConnected(e.account,false)
   e.real={account=e.account,profile=e.profile,seen=e.seen}
   e.account,e.profile,e.seen=account,copy,{}
  end
  local data=e.profile.Data
  if kind=="all" then
   self:unlockEverything(data)
   data.emotes=assert(Schema.copy(data.emotes))
   for _,group in ipairs({"leader","runner_up"}) do for _,emote in ipairs(Emotes.list(group)) do if Emotes.price(emote.id) then data.emotes.owned[emote.id]=true end end end -- (the free ones are everybody's)
  elseif kind=="paper" then data.paperMilli+=TEST_PAPER end
  player:SetAttribute("TestAccount",true)
 end
 e.firstVisit=kind=="new" or nil
 if (kind=="all" or kind=="paper" or kind=="off") and self.isTester(player) then
  local save=(e.real and e.real.profile or e.profile).Data
  save.settings=table.clone(save.settings)
  save.settings.testAccount=if kind=="off" then nil elseif save.settings.testAccount=="all" then "all" else kind
 end
 self:update(e)
 return true
end
-- A listed tester who left on the test account is on it again. The list decides, every time; the note on the save alone
-- opens nothing.
function Runtime:resumeTest(player)
 local e=self.entries[player]
 local kind=e and e.loaded and not e.real and e.profile.Data.settings.testAccount
 return kind~=nil and kind~=false and self.isTester(player) and self:testAccount(player,kind)
end
function Runtime:endTest(e)
 local real=e.real;if not real then return end
 self:flush(e);table.clear(e.queue);table.clear(e.callbacks) -- what is still waiting was the copy's
 self.service:detach(e.account)
 e.account,e.profile,e.seen,e.real=real.account,real.profile,real.seen,nil
 self.service:setProducerConnected(e.account,true)
 e.player:SetAttribute("TestAccount",nil)
end
-- The player's classroom is in: their 2x time may run and rewards may be paid. Said to the real save even while a tester is
-- on the test account (its copy starts with it): else, back on the real one, the first reward waited for ever and held up
-- all behind it (a tester, 2026-12-21: two whole matches paid nothing).
function Runtime:mapReady(player)
 local e=self.entries[player]
 if e and e.loaded then self.service:setProducerMapLoaded((e.real or e).account,true) end
end
function Runtime:flush(e)
 while e.queue[1] do if not self:process(e) then return false end end
 return true
end
function Runtime:update(e)
 local view=self.service:view(e.account);if view.status~="ok" then return end
 e.snapshot=view.value
 -- A listed creator gets everything on their real save, once (ProfileService creatorGift); asked here because the list may
 -- come in after the save. The note on the save goes on last, so a visit that breaks off in between starts over.
 if not e.real and e.loaded and not e.leaving and not e.creatorAsked and self.isCreator(e.player) then
  e.creatorAsked=true
  if not (e.snapshot.extensions and e.snapshot.extensions.creator) then
   for _,resource in {"xp","paper"} do self:enqueue(e.player,{kind="passGrant",resource=resource}) end
   self:enqueue(e.player,{kind="creatorGift"})
  end
 end
 -- The time capsule's badge (docs/decisions/2026-12-12-time-capsule.md): given once the capsule is earned. An award can
 -- fail, so a refusal is asked again a minute later, and an earned capsule asks again on every visit (Roblox gives a
 -- badge only once). None in Studio.
 if CapsuleBadge~=0 and not self.mock and not e.real and not e.badged and Capsule.earned(e.snapshot.capsule) then
  e.badged=true
  task.spawn(function()
   local ok,err=pcall(function() return game:GetService("BadgeService"):AwardBadgeAsync(e.player.UserId,CapsuleBadge) end)
   if not ok then warn("Time capsule badge not given: "..tostring(err));task.wait(60);e.badged=nil end
  end)
 end
 if self.mock and self.cosmeticOwners and not e.real then self.cosmeticOwners:observe(e,e.snapshot) end
 e.player:SetAttribute("Paper",math.floor(e.snapshot.paperMilli/Economy.MILLI))
 if self.leaderboards and not e.real then -- (not a test account's)
  local st=e.snapshot.statistics
  self.leaderboards:set(e.player,{Wins=st.wins,Folds=st.eliminations,RankPoints=(RankPoints.of(e.snapshot.rank)),DuelWins=st.duelWins or 0,HighestLevel=Economy.levelForXP(e.snapshot.xpMilli)})
 end
 e.player:SetAttribute("XP",math.floor(e.snapshot.xpMilli/Economy.MILLI))
 e.player:SetAttribute("Level",Economy.levelForXP(e.snapshot.xpMilli))
 e.player:SetAttribute("Prestige",e.snapshot.prestige or 0)
 local points,best=RankPoints.of(e.snapshot.rank) -- (a rank once reached stays for the season: the badge goes by the best)
 e.player:SetAttribute("RankPoints",points);e.player:SetAttribute("Rank",RankPoints.rank(best))
 e.player:SetAttribute("TopRank",RankPoints.top(e.snapshot.rank,type(e.snapshot.extensions)=="table" and e.snapshot.extensions.topRank or nil))
 local emotes=e.snapshot.emotes
 local owned={};for id in pairs(emotes.owned) do table.insert(owned,id) end;table.sort(owned)
 e.player:SetAttribute("EmotesOwned",table.concat(owned,","))
 e.player:SetAttribute("EmoteLeader",Emotes.worn(emotes,"leader"))
 e.player:SetAttribute("EmoteRunnerUp",Emotes.worn(emotes,"runner_up"))
 -- A first visit until the first match is over: straight to the desk, one thing at a time (client FirstVisit). Studio's
 -- pretend save is always new, so there only when asked (workspace DevNewPlayer, or the Dev menu's "Brand-new player").
 e.player:SetAttribute("NewPilot",e.snapshot.statistics.matches==0 and (not self.mock or e.firstVisit or workspace:GetAttribute("DevNewPlayer")==true) or nil)
 -- Their first desk asks: a quick lesson now, or play (client FirstVisit). Testers always see it.
 e.player:SetAttribute("AskStart",e.player:GetAttribute("NewPilot") and not e.snapshot.lessons.tipFirstVisit
  and (self.mock or e.player:GetAttribute("TestAccount") or Beginner.asked(e.player.UserId)) or nil)
 e.player:SetAttribute("Graduated",Beginner.graduated(e.snapshot))
 local now=self.service.unix();local day=math.floor(now/86400)
 -- A press can collect the waiting pile or first record today's visit.
 local gift=e.snapshot.dailyGift
 local offset=e.player:GetAttribute("DayOffset") or 0
 local giftToday=Commerce.giftToday(gift,now,offset) -- (their own calendar's day)
 local waiting=Commerce.giftWaiting(gift)
 local ready=waiting>0 or giftToday>gift.lastDay
 e.player:SetAttribute("DailyGiftWaiting",waiting)
 local giftDay=Commerce.dailyGiftDay(gift,giftToday)
 local paidDays,free=Commerce.giftSaveCost(gift,giftToday)
 e.player:SetAttribute("DailyGiftNext",(giftDay-1)%7+1)
 e.player:SetAttribute("DailyGiftStreakDay",giftDay)
 e.player:SetAttribute("DailyGiftReady",ready)
 e.player:SetAttribute("DailyGiftSecondsLeft",ready and 0 or (giftToday+1)*86400-now-offset)
 e.player:SetAttribute("DailyGiftMissed",Commerce.giftMissedOnVisit(gift,giftToday))
 e.player:SetAttribute("DailyGiftSavePaid",paidDays)
 e.player:SetAttribute("DailyGiftSaveFree",free==1)
 e.player:SetAttribute("TallyMarks",e.snapshot.tallyMarks)
 e.player:SetAttribute("StarterPackEnds",Commerce.starterPackEnds(e.snapshot,now))
 local chart=Playtime.forDay(e.snapshot.playtime,self:playtimeMap(e.player) or e.snapshot.playtime.day) or e.snapshot.playtime
 e.player:SetAttribute("PlaytimeSeconds",chart.seconds)
 e.player:SetAttribute("PlaytimeTaken",chart.taken)
 e.player:SetAttribute("PlaytimeReady",Playtime.ready(chart))
 e.player:SetAttribute("PaperJar",math.floor(e.snapshot.paperJarMilli/Economy.MILLI))
 local used={};for key in pairs(e.snapshot.firstBuys) do table.insert(used,key) end;table.sort(used)
 e.player:SetAttribute("FirstBuysUsed",table.concat(used,","))
 e.player:SetAttribute("BuysToday",e.snapshot.buysToday.day==day and e.snapshot.buysToday.count or 0)
 e.player:SetAttribute("GiftInbox",#(e.giftInbox or {})==0 and "[]" or Http:JSONEncode(e.giftInbox))
 e.player:SetAttribute("ProfileStatus",e.real and "Test account. Nothing here is saved." or self.mock and "Studio session only" or (e.saveDelayed and "Saving delayed. Progress is held in this server." or (e.lastSavedVersion>=e.snapshot.version and "Saved" or "Waiting to save")))
end
function Runtime:view(player,refreshMissions)
 local e=self.entries[player];if not e or not e.loaded or e.leaving or e.closing then return nil end
 local current=self.service:view(e.account,refreshMissions)
 return current.status=="ok" and current.value or nil
end
function Runtime:playtimeMap(player) -- the map's number for new playtime operations (the treasure starts the next)
 local e=self.entries[player];return e and e.loaded and math.max(e.playtimeMap or -1,e.snapshot.playtime.day) or nil
end
function Runtime:playerForUserId(id)
 for player,e in pairs(self.entries) do if player.UserId==id and e.loaded and not e.closing then return player end end
 return nil
end
-- test: a reward earned on the test account (RoundRuntime:reward). It is dropped once the real profile is back, and a
-- real one waits for the real profile.
function Runtime:enqueue(player,input,source,callback,test)
 local e=self.entries[player];if not e or not e.loaded or e.closing then return false end
 if source and (test==true)~=(e.real~=nil) then return test==true end
 if source and e.seen[source] then return true end
 if #e.queue>=Config.queue_limit then return false end
 local copy=Schema.copyOperation(input);if not copy then return false end
 if (copy.kind=="contribution" or copy.kind=="finalBonus") and not copy.multipliers then
  local capture=self.service:producerCapture(e.account)
  if capture.status~="ok" then return false end
  copy.multipliers=assert(Schema.copy(capture.value))
 end
 local reward=copy.rewardSource~=nil
 if reward and (not rewardKinds[copy.kind] or type(copy.rewardSource)~="string" or not Schema.id(copy.id) or not copy.id:match("^reward%w+:%d+$")) then return false end
 local op=reward and copy or self.service:prepare(e.account,copy);if not op then return false end
 if source then e.seen[source]=true end
 local previous=e.callbacks[op.id]
 table.insert(e.queue,op);e.callbacks[op.id]=previous and function(...)previous(...);if callback then callback(...)end end or callback
 return true
end
return Runtime
