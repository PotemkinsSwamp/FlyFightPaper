local Root=game.ReplicatedStorage.FlyFightPaper
local Server=game.ServerScriptService.FlyFightPaper
local Runtime=require(Server.ProfileRuntime)
local Service=require(Server.ProfileService)
local Schema=require(Root.Shared.ProfileSchema)
local Economy=require(Root.Shared.EconomyRules)
local Emotes=require(Root.Shared.EmoteRules)
local Catalog=require(Root.Shared.Catalog)
local Fake=require(script.Parent.Parent.fixtures.FakeProfiles)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
local function fixture()
 local catalog=Catalog.new(require(Root.Generated.Catalog))
 local runtime=setmetatable({mock=true,entries={},service=Service.new({catalog=catalog,mock=true,monotonic=function()return 100 end})},Runtime)
 local players={}
 for i=1,2 do
  local player={UserId=i,attributes={}}
  function player:SetAttribute(key,value)self.attributes[key]=value end
  function player:GetAttribute(key)return self.attributes[key]end
  local account=tostring(i);local profile=Fake.new(Schema.defaults(catalog))
  assert(runtime.service:attach(account,profile,{connected=true,mapLoaded=true}).status=="ok")
  runtime.entries[player]={player=player,account=account,queue={},seen={},callbacks={},loaded=true,lastSavedVersion=0}
  players[i]=player
 end
 return runtime,players
end
local function signal()
 local event={listeners={}}
 function event:Connect(callback)table.insert(self.listeners,callback)end
 function event:Fire(value)for _,callback in ipairs(self.listeners) do callback(value) end end
 return event
end
local function waitFor(callback)
 local deadline=os.clock()+1
 while not callback() and os.clock()<deadline do task.wait() end
 assert(callback(),"profile worker did not finish")
end
local function savingFixture(messages)
 local catalog=Catalog.new(require(Root.Generated.Catalog));local profile=Fake.new(Schema.defaults(catalog))
 profile.OnSave=signal();profile.OnAfterSave=signal();profile.OnSessionEnd=signal();profile.KeyInfo={Version="autosave"}
 function profile:AddUserId()end
 function profile:MessageHandler(callback)
  self.handler=callback
  for _,message in ipairs(messages or {}) do task.spawn(callback,assert(Schema.copy(message)),function()self.processed=(self.processed or 0)+1 end) end
 end
 function profile:EndSession()self.OnSave:Fire();self.active=false;self.OnSessionEnd:Fire()end
 local player={UserId=9990042,Parent=game:GetService("Players"),attributes={}}
 function player:SetAttribute(key,value)self.attributes[key]=value end
 function player:GetAttribute(key)return self.attributes[key]end
 function player:Kick(message)self.kicked=message end
 local store={saved={}}
 function store:StartSessionAsync()return profile end
 function store:GetAsync(key,version)
  assert(key=="Player_"..player.UserId and version==profile.KeyInfo.Version)
  if self.fail then error("injected confirmation failure") end
  return self.saved[version]
 end
 local runtime=setmetatable({catalog=catalog,mock=true,entries={},store=store,service=Service.new({catalog=catalog,mock=true,monotonic=function()return 100 end})},Runtime)
 runtime:load(player);waitFor(function()return runtime.entries[player] and runtime.entries[player].loaded end)
 runtime.mock=false -- Exercise version-specific confirmation through the fake store, without live API access.
 return runtime,player,profile,store
end
function Spec.run()
 local result,test=Suite.new()
 -- Studio practice buys run only while the shop is off (live since 2026-12-09, Alan); then Roblox's test box takes them.
 local practiceTest=require(Root.Generated.Commerce).mode=="mock" and test or function() end
 test("finished mission notifications go only to the player and skip operation retries",function()
  local runtime,players=fixture()
  local player=players[1];player.Parent=game:GetService("Players")
  local entry=runtime.entries[player]
  local profile=runtime.service.sessions[entry.account].profile
  runtime.service.unix=function()return 1704067200 end
  assert(runtime:view(player,true))
  profile.Data.missions.daily={
   {tier="easy",kind="total",action="matches",count=1,progress=0,claimed=false},
   {tier="medium",kind="total",action="assists",count=14,progress=0,claimed=false},
   {tier="hard",kind="total",action="folds",count=35,progress=0,claimed=false},
  }
  local notifications=0
  function runtime.onMissionsFinished(who,finished)
   assert(who==player and finished[1].action=="matches")
   notifications+=1
  end
  local input={kind="statistics",id="rewardmissions:1",rewardSource="test",deltas={matches=1},missions={
   completedAt=1704067200,eligible=true,mode="FFA",folds=0,assists=0,damage=0,paper=0,seconds=0,
   wins=0,top3=0,targets=0,boosts=0,zone_points=0,zone_folds=0,deaths=0,best_life=0,byGear={},
  }}
  for _=1,2 do
   assert(runtime:enqueue(player,input) and runtime:process(entry))
   assert(notifications==1 and profile.Data.statistics.matches==1)
  end
 end)
 test("live doubleLock callbacks wait for the actual saved lock without blocking other queued rewards",function()
  local runtime,players=fixture();runtime.mock=false
  local player=players[1];local entry=runtime.entries[player]
  local profile=runtime.service.sessions[entry.account].profile;entry.profile=profile
  local callback,pending
  function profile:Save()
   self.writes+=1;pending=assert(Schema.copy(self.Data))
  end
  assert(runtime:enqueue(player,{kind="doubleLock",key="match_double_49",matchId="m1",paper=500,xp=900},nil,function(ok,value)
   callback={ok=ok,value=value}
  end))
  assert(runtime:process(entry) and profile.Data.doubleLocks.match_double_49.paper==500 and callback==nil)
  waitFor(function()return pending~=nil end)
  assert(callback==nil and next(profile.LastSavedData.doubleLocks)==nil and profile.writes==1)
  assert(runtime:enqueue(player,{kind="contribution",points=10},"while-saving") and runtime:flush(entry))
  assert(player.attributes.Paper==1 and callback==nil)
  profile.LastSavedData=pending;waitFor(function()return callback~=nil end)
  assert(callback.ok and callback.value.type=="DoubleLocked" and callback.value.key=="match_double_49")
  assert(profile.LastSavedData.paperMilli==0 and profile.LastSavedData.xpMilli==0)
 end)
 test("an older saved copy of the same lock cannot confirm a newer lock operation",function()
  local runtime,players=fixture();runtime.mock=false
  local player=players[1];local entry=runtime.entries[player]
  local profile=runtime.service.sessions[entry.account].profile;entry.profile=profile
  profile.LastSavedData.doubleLocks.match_double_49={matchId="m1",paper=500,xp=900}
  local callback
  assert(runtime:enqueue(player,{kind="doubleLock",key="match_double_49",matchId="m1",paper=500,xp=900},nil,function(ok)callback=ok end))
  assert(runtime:flush(entry));waitFor(function()return callback~=nil end)
  assert(callback and profile.writes==1 and profile.LastSavedData.version==profile.Data.version)
 end)
 test("failed saves, lost sessions and replaced locks fail the live doubleLock callback",function()
  for _,failure in ipairs({"save","error","inactive","leaving","replaced"}) do
   local runtime,players=fixture();runtime.mock=false
   local player=players[1];local entry=runtime.entries[player]
   local profile=runtime.service.sessions[entry.account].profile;entry.profile=profile
   function profile:Save()
    self.writes+=1
    if failure=="save" then return false
    elseif failure=="error" then error("fake lock save failure")
    elseif failure=="inactive" then self.active=false
    elseif failure=="leaving" then entry.leaving=true
    else self.Data.doubleLocks.match_double_49={matchId="m2",paper=600,xp=1000} end
   end
   local callback
   assert(runtime:enqueue(player,{kind="doubleLock",key="match_double_49",matchId="m1",paper=500,xp=900},nil,function(ok,value)
    callback={ok=ok,value=value}
   end))
   assert(runtime:flush(entry));waitFor(function()return callback~=nil end)
   assert(not callback.ok and callback.value=="double_lock_unsaved",failure)
   assert(profile.Data.paperMilli==0 and profile.Data.xpMilli==0 and profile.Data.buysToday.count==0)
   assert(next(profile.LastSavedData.doubleLocks)==nil and next(profile.Data.receiptIds)==nil)
  end
 end)
 test("Studio doubleLock callbacks succeed without requesting a live storage write",function()
  local runtime,players=fixture();local player=players[1];local entry=runtime.entries[player]
  local profile=runtime.service.sessions[entry.account].profile;local callback
  assert(runtime:enqueue(player,{kind="doubleLock",key="match_double_49",matchId="m1",paper=500,xp=900},nil,function(ok)callback=ok end))
  assert(runtime:flush(entry));waitFor(function()return callback~=nil end)
  assert(callback and profile.writes==0 and profile.Data.doubleLocks.match_double_49.matchId=="m1")
 end)
 test("an autosave completing after EndSession cannot confirm the final write",function()
  local runtime,player,profile,store=savingFixture();local entry=runtime.entries[player]
  runtime:release(player);waitFor(function()return entry.closing and not profile:IsActive() end)
  -- (copied after release: leaving saves the leaving time, so the final write is the newer version)
  local data=assert(Schema.copy(profile.Data));store.saved.autosave={Data=data,Session={JobId="source"}}
  profile.OnAfterSave:Fire(data)
  assert(runtime.entries[player]==entry and runtime.service.sessions[entry.account] and not player.kicked)
  profile.KeyInfo={Version="final"};store.saved.final={Data=data};profile.OnAfterSave:Fire(data)
  assert(runtime.entries[player]==nil and runtime.service.sessions[entry.account]==nil)
 end)
 test("a failed confirmation read releases (no later save would ever retry it)",function()
  local runtime,player,profile,store=savingFixture();local entry=runtime.entries[player]
  runtime:release(player);waitFor(function()return entry.closing and not profile:IsActive() end)
  local data=assert(Schema.copy(profile.Data));profile.KeyInfo={Version="final"};store.saved.final={Data=data};store.fail=true
  profile.OnAfterSave:Fire(data);assert(runtime.entries[player]==nil)
 end)
 test("a cleared lock from another generation cannot release a profile",function()
  local runtime,player,profile,store=savingFixture();local entry=runtime.entries[player]
  runtime:release(player);waitFor(function()return entry.closing and not profile:IsActive() end)
  local data=assert(Schema.copy(profile.Data));profile.KeyInfo={Version="final"}
  store.saved.final={Data=assert(Schema.copy(data))};store.saved.final.Data.generation+=1
  profile.OnAfterSave:Fire(data);assert(runtime.entries[player]==entry)
  store.saved.final={Data=data};profile.OnAfterSave:Fire(data);assert(runtime.entries[player]==nil)
 end)
 test("joining recovers over-capacity or three-type presets and pending refolds without losing Paper",function()
  local catalog=Catalog.new(require(Root.Generated.Catalog))
  for _,mounts in ipairs({{"eraser",false,"rubber","rubber"},{"pellet","staple","rubber",false}}) do
  for _,state in ipairs({"reserved","delivered","applied","cancelled"}) do
   local data=Schema.defaults(catalog);data.xpMilli=60000000;data.paperMilli=1234567;data.ownership.eraser=true;data.ownership.rubber=true;data.ownership.staple=true
   data.presets[1].name="Saved guided build";data.presets[1].loadout.weapon_mounts=table.clone(mounts)
   local cost=require(Root.Generated.Gameplay).service.full_refold_paper*1000
   data.refolds={pending={state=state,costMilli=cost,loadout=assert(Schema.copy(data.presets[1].loadout)),
    fence={nonce="old",generation=1,sessionGeneration=1,actorId="pilot",lifeId="1",matchId="match",participationId="pilot",padId="desk"}}}
   local profile=Fake.new(data);local service=Service.new({catalog=catalog,monotonic=function()return 100 end})
   assert(service:attach("saved",profile,{connected=true,mapLoaded=true}).status=="ok")
   local view=service:view("saved").value
   assert(view.paperMilli==1234567+((state=="reserved" or state=="delivered") and cost or 0))
   assert(view.xpMilli==60000000 and view.ownership.eraser and view.ownership.rubber and view.presets[1].name=="Saved guided build")
   local left=catalog:starterLoadout() -- (three types: the starter plane; too heavy: one gun lighter, Alan 2026-12-22)
   if mounts[1]=="eraser" then left.weapon_mounts={"eraser",false,"rubber",false} end
   assert(Schema.canonical(view.presets[1].loadout)==Schema.canonical(left) and next(view.refolds)==nil)
   local balance=view.paperMilli;service:detach("saved")
   assert(service:attach("saved",profile,{connected=true,mapLoaded=true}).status=="ok" and service:view("saved").value.paperMilli==balance)
  end end
 end)
 test("one failing profile worker does not stop a healthy worker",function()
  local runtime,players=fixture()
  for _,p in ipairs(players)do assert(runtime:enqueue(p,{kind="contribution",points=10},"reward"))end
  local original=runtime.service.apply
  runtime.service.apply=function(self,account,input)if account=="1"then error("injected worker failure")end;return original(self,account,input)end
  assert(not runtime:process(runtime.entries[players[1]]))
  assert(runtime:process(runtime.entries[players[2]]) and players[2].attributes.Paper==1)
  assert(#runtime.entries[players[1]].queue==1)
  runtime.service.apply=original
  assert(runtime:flush(runtime.entries[players[1]]) and players[1].attributes.Paper==1)
 end)
 test("source retries enqueue once and a closing session rejects new work",function()
  local runtime,players=fixture();local p=players[1];local e=runtime.entries[p]
  assert(runtime:enqueue(p,{kind="contribution",points=10},"same"))
  assert(runtime:enqueue(p,{kind="contribution",points=10},"same") and #e.queue==1)
  assert(runtime:flush(e) and p.attributes.Paper==1)
  e.closing=true;assert(not runtime:enqueue(p,{kind="contribution",points=10},"late"))
 end)
 test("save handoff drains pending operations in order without storage writes",function()
  local runtime,players=fixture();local p=players[1];local e=runtime.entries[p]
  for i=1,10 do assert(runtime:enqueue(p,{kind="contribution",points=i},"reward"..i))end
  assert(runtime:flush(e) and #e.queue==0 and p.attributes.Paper==10)
  local profile=runtime.service.sessions[e.account].profile
  assert(profile.writes==0 and profile.Data.operationIds[runtime.service.sessions[e.account].token]==10)
 end)
 test("reward messages loaded twice pay once and are acknowledged only after applying",function()
  local input={kind="contribution",points=10,multipliers={paper=2,xp=1},id="rewardorigin:1",rewardSource="late_assist"}
  local message={kind="reward",source=input.rewardSource,input=input}
  local runtime,player,profile=savingFixture({message,message});local entry=runtime.entries[player]
  waitFor(function()return profile.processed==2 end)
  local view=runtime.service:view(entry.account).value
  assert(view.paperMilli==100000000+3640 and (Economy.levelForXP(view.xpMilli-6800))==50 and (Economy.levelForXP(view.xpMilli-6801))==49 and view.operationIds.rewardorigin==1)
  local paid=assert(Schema.copy(profile.Data));runtime.service:detach(entry.account)
  local reloaded=Fake.new(paid);assert(runtime.service:attach(entry.account,reloaded,{connected=true,mapLoaded=true}).status=="ok")
  assert(runtime:enqueue(player,input,nil) and runtime:flush(entry))
  assert(reloaded.Data.paperMilli==paid.paperMilli and reloaded.Data.xpMilli==paid.xpMilli)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("message acknowledgements wait for the worker and survive duplicate callbacks",function()
  local runtime,player,profile=savingFixture();local entry=runtime.entries[player];local paid,xp=profile.Data.paperMilli,profile.Data.xpMilli;local processed=0
  local message={kind="reward",source="bonus",input={kind="finalBonus",finalPaper=12,finalXP=17,multipliers={paper=1,xp=2},id="rewardbonus:1",rewardSource="bonus"}}
  local function done()assert(profile.Data.paperMilli==paid+12000);processed+=1 end
  profile.handler(message,done);profile.handler(message,done);assert(processed==0 and #entry.queue==2)
  assert(runtime:flush(entry));waitFor(function()return processed==2 end)
  assert(profile.Data.xpMilli==xp+34000 and #entry.queue==0)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("a failed reward mutation is not acknowledged and remains queued for retry",function()
  local runtime,player,profile=savingFixture();local entry=runtime.entries[player];local processed=false
  local message={kind="reward",source="assist",input={kind="contribution",points=10,multipliers={paper=1,xp=1},id="rewardretry:1",rewardSource="assist"}}
  local apply=runtime.service.apply;runtime.service.apply=function()error("injected mutation failure")end
  profile.handler(message,function()processed=true end)
  assert(not runtime:process(entry) and not processed and #entry.queue==1)
  runtime.service.apply=apply;assert(runtime:flush(entry));waitFor(function()return processed end)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("a reward already applied locally is not paid again by its message",function()
  local runtime,player,profile=savingFixture();local entry=runtime.entries[player];local processed=false
  local input={kind="contribution",points=10,multipliers={paper=1,xp=1},id="rewardlocal:1",rewardSource="assist"}
  assert(runtime:enqueue(player,input,input.rewardSource) and runtime:flush(entry));local paid=profile.Data.paperMilli
  profile.handler({kind="reward",source=input.rewardSource,input=input},function()processed=true end)
  assert(runtime:flush(entry));waitFor(function()return processed end);assert(profile.Data.paperMilli==paid)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("reward message ids cannot authorize purchases or invalid multipliers",function()
  local runtime,player,profile=savingFixture();local entry=runtime.entries[player];local paid=profile.Data.paperMilli;local processed=false
  local input={kind="purchasedPaper",wholePaper=100,id="rewardinvalid:1",rewardSource="purchase"}
  assert(not runtime:enqueue(player,input,nil) and runtime.service:apply(entry.account,input).status=="error")
  input={kind="contribution",points=10,multipliers={paper=4,xp=1},id="rewardinvalid:1",rewardSource="assist"}
  profile.handler({kind="reward",source=input.rewardSource,input=input},function()processed=true end)
  assert(runtime:flush(entry) and not processed and profile.Data.paperMilli==paid and not profile.Data.operationIds.rewardinvalid)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("offline sends use the selected mock store key and keep the departure multiplier",function()
  local runtime,players=fixture();local player=players[1];local entry=runtime.entries[player]
  local profile=runtime.service.sessions[entry.account].profile;profile.Data.boosts.permanentPaper=true
  runtime.service.sessions[entry.account].clock=require(Root.Shared.BoostClock).new(profile.Data.boosts,100,true)
  runtime:release(player);runtime.service:detach(entry.account);runtime.entries[player]=nil
  runtime.store={messages={}}
  function runtime.store:MessageAsync(key,message)table.insert(self.messages,{key=key,message=message});return true end
  local present=false;function runtime:hasPlayer()return present end
  local input={kind="contribution",points=10,id="rewardmock:1",rewardSource="assist"}
  assert(runtime:messageReward(1,input,"assist"))
  local sent=runtime.store.messages[1];assert(sent.key=="Player_1" and sent.message.input.id==input.id and sent.message.input.multipliers.paper==2)
  present=true;assert(not runtime:messageReward(1,input,"assist") and #runtime.store.messages==1)
 end)
 test("gift messages grant once then publish a session inbox and acknowledge after applying",function()
  local runtime,player,profile=savingFixture();local entry=runtime.entries[player]
  local before=profile.Data.paperMilli;local processed=0
  assert(player.attributes.GiftInbox=="[]")
  local message={kind="gift",giftId="gift/received",from=123,fromName="Alex",key="paper_pack_5000"}
  profile.handler(message,function()processed+=1 end)
  assert(processed==0 and #entry.queue==1 and profile.Data.paperMilli==before)
  assert(runtime:flush(entry));waitFor(function()return processed==1 end)
  local inbox=game:GetService("HttpService"):JSONDecode(player.attributes.GiftInbox)
  assert(profile.Data.paperMilli==before+5000000 and profile.Data.giftIds[1]==message.giftId)
  assert(#inbox==1 and inbox[1].from=="Alex" and inbox[1].key=="paper_pack_5000")
  assert(profile.Data.buysToday.count==0 and next(profile.Data.receiptIds)==nil)
  profile.handler(message,function()processed+=1 end)
  assert(runtime:flush(entry));waitFor(function()return processed==2 end)
  assert(profile.Data.paperMilli==before+5000000 and #entry.giftInbox==1)
  runtime:giftSeen(player,1)
  assert(player.attributes.GiftInbox=="[]" and profile.Data.paperMilli==before+5000000 and #profile.Data.giftIds==1)
  assert(profile:Save() and profile.LastSavedData.giftInbox==nil and profile.LastSavedData.giftIds[1]==message.giftId)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("giftSeen drops only the first count and never changes saved value",function()
  local runtime,player,profile=savingFixture();local entry=runtime.entries[player]
  entry.giftInbox={{from="Alex",key="paper_pack_1500"},{from="Sam",key="xp_boost_15m"},{from="Taylor",key="paper_boost_30m"}}
  runtime:update(entry);local before=Schema.canonical(profile.Data)
  for _,n in ipairs({-1,1.5,"1",false,{},math.huge,0/0}) do runtime:giftSeen(player,n) end
  assert(#entry.giftInbox==3);runtime:giftSeen(player,0);assert(#entry.giftInbox==3)
  runtime:giftSeen(player,2);local inbox=game:GetService("HttpService"):JSONDecode(player.attributes.GiftInbox)
  assert(#inbox==1 and inbox[1].from=="Taylor" and Schema.canonical(profile.Data)==before)
  runtime:giftSeen(player,1000000);assert(player.attributes.GiftInbox=="[]" and Schema.canonical(profile.Data)==before)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("a failing gift operation stays queued and cannot acknowledge its message early",function()
  local runtime,player,profile=savingFixture();local entry=runtime.entries[player];local processed=false
  local message={kind="gift",giftId="gift/retry",from=123,fromName="Alex",key="xp_boost_15m"}
  local apply=runtime.service.apply;runtime.service.apply=function()error("injected gift failure")end
  profile.handler(message,function()processed=true end)
  assert(not runtime:process(entry) and not processed and #entry.queue==1 and player.attributes.GiftInbox=="[]")
  runtime.service.apply=apply;assert(runtime:flush(entry));waitFor(function()return processed end)
  assert(profile.Data.keptBoosts.xp_900==1 and #entry.giftInbox==1)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("invalid gift messages are neither queued nor acknowledged",function()
  local runtime,player,profile=savingFixture();local entry=runtime.entries[player];local processed=false
  for _,key in ipairs({"starter_pack","paper_jar","permanent_2x_xp","part_wings_1","gift_paper_pack_1500"}) do
   profile.handler({kind="gift",giftId="gift/invalid",from=123,fromName="Alex",key=key},function()processed=true end)
  end
  assert(#entry.queue==0 and not processed and #profile.Data.giftIds==0 and player.attributes.GiftInbox=="[]")
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("a claimed bounty is sent only after the setter's save says so, once, and again after a failed send or a stopped server",function()
  local runtime,players=fixture();local setter=players[1];local entry=runtime.entries[setter]
  local profile=runtime.service.sessions[entry.account].profile;entry.profile=profile
  local start=profile.Data.paperMilli
  local sent={}
  runtime.store={MessageAsync=function(_,key,message)
   assert(profile.LastSavedData.bountyPayout and profile.LastSavedData.bountyPayout.id==message.id,"sent before it was saved")
   if runtime.store.fail then return false end
   table.insert(sent,{key=key,message=message});return true
  end}
  local function deliver(times) for _=1,times do entry.nextBountyTry=nil;runtime:deliverBounty(entry) end end
  profile.Data.paperMilli=500000
  assert(runtime:bountyOp(setter,{kind="bountySet",bountyId="one",amount=300}));profile:Save()
  assert(runtime:bountyOp(setter,{kind="bountyAward",bountyId="one",to=2}))
  -- The server stops here: the save still holds the note, so the next visit gives it back and nothing was sent.
  local catalog=Catalog.new(require(Root.Generated.Catalog))
  local back=Service.new({catalog=catalog}):attach("1",Fake.new(profile.LastSavedData),{connected=true})
  assert(back.bountyBack==300 and back.value.paperMilli==500000 and #sent==0)
  profile.failSave=true;deliver(3);assert(#sent==0)
  profile.failSave=false;deliver(1);assert(#sent==0 and profile.LastSavedData.bountyPayout)
  -- Here it is owed and not yet sent: the next visit doesn't give it back, it still has the note to send.
  local owed=Fake.new(profile.LastSavedData)
  back=Service.new({catalog=catalog}):attach("1",owed,{connected=true})
  assert(not back.bountyBack and back.value.paperMilli==200000 and owed.Data.bountyPayout.id=="one")
  runtime.store.fail=true;deliver(2);assert(#sent==0 and profile.Data.bountyPayout)
  assert(not runtime:bountyOp(setter,{kind="bountySet",bountyId="two",amount=100}) and profile.Data.paperMilli==200000)
  runtime.store.fail=nil;deliver(3)
  assert(#sent==1 and sent[1].key=="Player_2" and sent[1].message.kind=="bounty" and sent[1].message.amount==300)
  assert(not profile.Data.bountyPayout and runtime:bountyOp(setter,{kind="bountySet",bountyId="two",amount=100}))
  -- A setter already leaving still sends it; the note stays and its repeat is refused by the winner's save.
  assert(runtime:bountyOp(setter,{kind="bountyAward",bountyId="two",to=2}));profile:Save()
  entry.closing=true;deliver(1);assert(#sent==2 and profile.Data.bountyPayout)
 end)
 test("a bounty message pays the winner once and is acknowledged only after applying",function()
  local runtime,player,profile=savingFixture();local entry=runtime.entries[player]
  local before=profile.Data.paperMilli;local processed=0
  local function done()processed+=1 end
  for _,bad in ipairs({{},{id="x"},{id="x",amount=50},{id="x",amount=100000},{id={},amount=100},{id="",amount=100}}) do
   bad.kind="bounty";profile.handler(bad,done)
  end
  assert(#entry.queue==0)
  local message={kind="bounty",id="stake",amount=300}
  profile.handler(message,done);assert(processed==0 and profile.Data.paperMilli==before)
  assert(runtime:flush(entry));waitFor(function()return processed==1 end)
  profile.handler(message,done);assert(runtime:flush(entry));waitFor(function()return processed==2 end)
  assert(profile.Data.paperMilli==before+300000 and #profile.Data.bountyPaid==1)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 -- The owner's test account (Runtime:testAccount). savingFixture's fake save stands in for the live one.
 local function liveAccount()
  local runtime,player,profile,store=savingFixture();local entry=runtime.entries[player]
  local fresh=Schema.defaults(runtime.catalog);local data=profile.Data
  data.xpMilli,data.paperMilli,data.unlocksSeen,data.looks=250000,777000,1,fresh.looks -- a small real account
  data.ownership={eraser=true};data.presets[2].name="My build";data.tallyMarks=7
  runtime.service.sessions[entry.account].chestPaperAllowed=true
  runtime:update(entry)
  return runtime,player,profile,entry,store
 end
 -- Everything in the save but the leaving time.
 local function kept(data) local copy=assert(Schema.copy(data));copy.seenAt=0;return Schema.canonical(copy) end
 test("the test account unlocks everything on a copy and off brings back exactly the real profile",function()
  local runtime,player,profile,entry=liveAccount()
  local before,writes=kept(profile.Data),profile.writes
  local level,paper,account=player.attributes.Level,player.attributes.Paper,entry.account
  assert(paper==777 and level<50)
  assert(runtime:testAccount(player,"all") and entry.real and player.attributes.TestAccount==true)
  local view=runtime:view(player)
  for _,part in runtime.catalog.weapons do assert(view.ownership[part.id]==true,part.id) end
  for _,skin in require(Root.Shared.LooksRules).config().skins do assert(view.looks.owned[skin.id]==true,skin.id) end
  assert(player.attributes.Paper==100000 and player.attributes.Level==50 and view.presets[2].name=="My build")
  -- Spend, earn, rename a build and wear a skin on it; the live save autosaves meanwhile.
  local skin=require(Root.Shared.LooksRules).config().skins[1].id
  assert(runtime:enqueue(player,{kind="openChest",chest="sticker",opened=0,source="paper"}))
  assert(runtime:enqueue(player,{kind="contribution",points=10},"flown",nil,true))
  assert(runtime:enqueue(player,{kind="preset",slot=2,name="Test build",loadout=assert(Schema.copy(view.presets[2].loadout))}))
  assert(runtime:enqueue(player,{kind="lookWear",slot="skin",lookID=skin,planes={"loadout2"}}) and runtime:flush(entry))
  view=runtime:view(player)
  assert(view.presets[2].name=="Test build" and select(1,require(Root.Shared.LooksRules).worn(view.looks,"loadout2"))==skin and view.chests.opened==1 and player.attributes.Paper~=100000)
  profile.OnSave:Fire()
  assert(kept(profile.Data)==before)
  assert(runtime:testAccount(player,"off") and not entry.real and player.attributes.TestAccount==nil)
  assert(kept(profile.Data)==before and entry.profile==profile and entry.account==account and profile.writes==writes)
  assert(player.attributes.Paper==paper and player.attributes.Level==level)
  local sessions=0;for _ in runtime.service.sessions do sessions+=1 end;assert(sessions==1)
  -- ...and the real profile still works.
  assert(runtime:enqueue(player,{kind="contribution",points=10},"real") and runtime:flush(entry) and profile.Data.paperMilli>777000)
  runtime.entries[player]=nil;runtime.service:detach(account)
 end)
 test("the testers' list lets in whole account numbers only; anything wrong with it lets in nobody",function()
  local read=require(Server.Testers).read
  local two=read({SomeName=12345,Other=678});assert(two[12345] and two[678] and not two[1])
  assert(read({12345})[12345])
  for _,bad in {"12345",12345,true,{"12345"},{SomeName="SomeName"},{-5},{0},{1.5},{0/0},{math.huge},{{12345}},{}} do assert(next(read(bad))==nil) end
  assert(next(read(nil))==nil)
 end)
 -- Creators who make our videos (docs/decisions/2026-12-27-creators-get-everything-unlocked.md).
 test("a listed creator gets everything but the Secret look once, on the real save, at their own level",function()
  local Looks=require(Root.Shared.LooksRules);local gift=require(Root.Generated.Economy).creator_gift
  for _,new in {true,false} do
   local runtime,player,profile,entry=liveAccount()
   if new then
    local generation=profile.Data.generation
    for key,value in Schema.defaults(runtime.catalog) do if key~="generation" and key~="operationIds" and key~="operationSessions" then profile.Data[key]=value end end
    profile.Data.generation=generation
   end
   runtime:update(entry);assert(runtime:flush(entry))
   local paper,xp,level=profile.Data.paperMilli,profile.Data.xpMilli,player.attributes.Level
   assert(not profile.Data.extensions and not profile.Data.boosts.permanentXP,"nobody off the list")
   runtime.isCreator=function(who) return who==player end
   runtime:update(entry);assert(runtime:flush(entry))
   local data=profile.Data
   assert(data.extensions.creator==true and data.xpMilli==xp and player.attributes.Level==level)
   assert(data.paperMilli==paper+gift.paper*1000 and data.earnedPaperMilli==0 and data.tokensBought==gift.tokens and gift.tokens>=72)
   assert(data.boosts.permanentXP and data.boosts.permanentPaper)
   for _,list in {Looks.config().skins,Looks.config().trails} do
    for _,look in list do assert((data.looks.owned[look.id]==true)==(look.tier~="secret"),look.id) end
   end
   assert(not data.looks.owned.noob_blade and not data.looks.owned.tix_sparkles and data.looks.owned.dragon)
   for _,list in {runtime.catalog.weapons,runtime.catalog.utilities} do
    for _,part in list do assert(data.ownership[part.id]==true and runtime.catalog:get(part.id)) end
   end
   for _,group in {"leader","runner_up"} do for _,emote in Emotes.list(group) do assert(Emotes.owns(data.emotes,emote.id),emote.id) end end
   assert(Schema.validate(data,runtime.catalog) and player.attributes.TestAccount==nil)
   -- Spent, then the next visit (asked again), or asked twice: nothing comes back.
   data.paperMilli,data.tokensBought=5000,1
   entry.creatorAsked=nil;runtime:update(entry);assert(runtime:flush(entry))
   assert(runtime:enqueue(player,{kind="creatorGift"}) and runtime:flush(entry))
   assert(profile.Data.paperMilli==5000 and profile.Data.tokensBought==1)
   -- A chest they open shows its prize as a new one; the repeat's Paper is paid all the same.
   data=profile.Data;data.chests.stock.paper=1
   local opened=data.chests.opened
   assert(runtime:enqueue(player,{kind="openChest",chest="paper",opened=opened,source="earned"}) and runtime:flush(entry))
   data=profile.Data
   assert(data.chests.opened==opened+1 and data.chests.lastSkin~="" and data.chests.lastRefund==0)
   assert(data.paperMilli==5000+Looks.duplicateRefund(data.chests.lastSkin)*1000 and data.paperMilli>5000)
   -- Off the list: what was given stays.
   runtime.isCreator=function() return false end;runtime:update(entry)
   assert(profile.Data.looks.owned.dragon and profile.Data.boosts.permanentXP)
   runtime.entries[player]=nil;runtime.service:detach(entry.account)
  end
 end)
 test("a creator on the test account gets the gift on the real save, once they are back on it",function()
  local runtime,player,profile,entry=liveAccount()
  assert(runtime:testAccount(player,"paper"))
  runtime.isCreator=function() return true end
  runtime:update(entry);runtime:flush(entry)
  assert(not entry.creatorAsked and not entry.profile.Data.extensions and not profile.Data.extensions)
  assert(runtime:testAccount(player,"off") and runtime:flush(entry) and profile.Data.extensions.creator)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("the owner's 'Try a code again' forgets the code on the copy only, as often as it is pressed",function()
  local runtime,player,profile,entry=liveAccount()
  assert(runtime:enqueue(player,{kind="passGrant",resource="xp"}) and runtime:flush(entry) and profile.Data.boosts.permanentXP)
  profile.Data.extensions={code="REAL"};local before=kept(profile.Data)
  runtime.isTester=function() return true end
  for _=1,2 do
   assert(runtime:testAccount(player,"code") and entry.real and entry.profile.Data.extensions.code==nil)
   assert(runtime:enqueue(player,{kind="codeGift",code="AGAIN"}) and runtime:flush(entry))
   assert(entry.profile.Data.keptBoosts.xp_900==1,"a boost to ask about, not Paper")
  end
  assert(runtime:testAccount(player,"off") and not entry.real and profile.Data.extensions.code=="REAL" and kept(profile.Data)==before)
  assert(profile.Data.settings.testAccount==nil,"not remembered for the next visit")
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("the owner's '2x passes and bought boosts' makes 3x on the copy only",function()
  local runtime,player,profile,entry=liveAccount();local before=kept(profile.Data)
  assert(runtime:testAccount(player,"triple") and runtime:enqueue(player,{kind="useBoost",boost="paper_900"}) and runtime:flush(entry))
  local now=runtime.service:producerCapture(entry.account).value
  assert(now.paper==3 and now.xp==2 and entry.profile.Data.keptBoosts.paper_900==1 and Schema.validate(entry.profile.Data,runtime.catalog))
  assert(runtime:testAccount(player,"off") and kept(profile.Data)==before)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("a listed tester is back on the test account at the next visit; the note on the save alone opens nothing",function()
  local runtime,player,profile,entry=liveAccount();local before=kept(profile.Data)
  -- Not on the list: nothing is remembered, and a note on the save (however it got there) does nothing.
  assert(not runtime:resumeTest(player) and not entry.real)
  profile.Data.settings.testAccount="all"
  assert(not runtime:resumeTest(player) and not entry.real and player.attributes.TestAccount==nil)
  profile.Data.settings.testAccount=nil
  local listed=true;runtime.isTester=function(who) return listed and who==player end
  assert(not runtime:resumeTest(player) and not entry.real,"a tester who never switched it on stays on the real account")
  assert(runtime:testAccount(player,"all") and profile.Data.settings.testAccount=="all")
  local view=runtime:view(player)
  for _,group in {"leader","runner_up"} do for _,emote in Emotes.list(group) do assert(Emotes.owns(view.emotes,emote.id),emote.id) end end
  assert(Schema.validate(entry.profile.Data,runtime.catalog))
  assert(runtime:testAccount(player,"paper") and profile.Data.settings.testAccount=="all")
  runtime:endTest(entry);assert(not entry.real and player.attributes.TestAccount==nil) -- (as leaving or a room move does)
  assert(Schema.validate(profile.Data,runtime.catalog))
  assert(runtime:resumeTest(player) and entry.real and player.attributes.Level==50)
  runtime:endTest(entry);listed=false
  assert(not runtime:resumeTest(player) and not entry.real,"taken off the list")
  listed=true
  assert(runtime:resumeTest(player) and runtime:testAccount(player,"off") and profile.Data.settings.testAccount==nil)
  assert(not runtime:resumeTest(player) and kept(profile.Data)==before)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("the brand-new test player is a save nobody has played on, fresh each time, and marks a first visit",function()
  local runtime,player,profile,entry=liveAccount();profile.Data.statistics.matches=9;runtime:update(entry)
  local before=kept(profile.Data);assert(player.attributes.NewPilot==nil)
  assert(runtime:testAccount(player,"new") and entry.real and player.attributes.TestAccount==true and player.attributes.NewPilot==true)
  assert(player.attributes.AskStart==true,"a tester's first desk asks: lesson or play")
  local view=runtime:view(player)
  assert(view.statistics.matches==0 and player.attributes.Level==1 and next(view.lessons)==nil and not view.ownership.eraser)
  entry.profile.Data.statistics.matches=1;runtime:update(entry);assert(player.attributes.NewPilot==nil and player.attributes.AskStart==nil,"over after the first match")
  assert(runtime:testAccount(player,"new") and runtime:view(player).statistics.matches==0 and player.attributes.NewPilot==true)
  assert(runtime:testAccount(player,"off") and player.attributes.NewPilot==nil and kept(profile.Data)==before)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("test Paper is +100,000 a press on a copy of your own account, at your own level",function()
  local runtime,player,profile,entry=liveAccount();local before,level=kept(profile.Data),player.attributes.Level
  assert(runtime:testAccount(player,"paper") and player.attributes.Paper==100777 and player.attributes.Level==level)
  assert(runtime:testAccount(player,"paper") and player.attributes.Paper==200777)
  assert(runtime:view(player).ownership.eraser and not runtime:view(player).ownership.rubber)
  assert(runtime:testAccount(player,"all") and runtime:view(player).ownership.rubber and player.attributes.Paper==200777)
  assert(runtime:testAccount(player,"off") and player.attributes.Paper==777 and kept(profile.Data)==before)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("2x time stands still on the real profile while the test account is on",function()
  local runtime,player,profile,entry=liveAccount();local now=100
  runtime.service.mono=function()return now end
  profile.Data.boosts.paperSeconds=600
  runtime.service.sessions[entry.account].clock=require(Root.Shared.BoostClock).new(profile.Data.boosts,now,true)
  assert(runtime.service:setProducerMapLoaded(entry.account,true).status=="ok")
  assert(runtime:testAccount(player,"all"));now+=300;runtime:update(entry)
  assert(runtime:testAccount(player,"off") and runtime:view(player).boosts.paperSeconds==600)
  now+=60;assert(runtime:view(player).boosts.paperSeconds==540)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("a tester back from the test account they joined on is paid for their matches",function()
  local runtime,player,profile,entry=liveAccount();local now=100;local before=profile.Data.paperMilli
  runtime.service.mono=function()return now end
  -- As on a join: the save opens before the classroom is in, and the test account is back on before it too.
  local session=runtime.service.sessions[entry.account];session.mapLoaded=false
  session.clock=require(Root.Shared.BoostClock).new(profile.Data.boosts,now,false)
  assert(runtime:testAccount(player,"all"));runtime:mapReady(player);now+=10
  assert(runtime:testAccount(player,"off"));now+=10
  local queue=require(Server.RewardQueue).new(runtime,function()return now end,function()end)
  queue:add(player.UserId,"match:1:earned",{kind="contribution",points=10},now);now+=10;queue:step()
  assert(runtime:flush(entry) and profile.Data.paperMilli>before and next(queue.players)==nil)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("leaving with the test account on saves and keeps only the real profile",function()
  local runtime,player,profile,entry,store=liveAccount();local account=entry.account
  local real=assert(Schema.copy(profile.Data))
  assert(runtime:testAccount(player,"all") and runtime:enqueue(player,{kind="contribution",points=10},"flown",nil,true))
  runtime:release(player);waitFor(function()return entry.closing and not profile:IsActive() end)
  -- A reward from the match it was flying, and one it earned before: only the second may reach the real save.
  function store:MessageAsync(_,message)self.sent=self.sent or {};table.insert(self.sent,message);return true end
  function runtime:hasPlayer()return false end
  runtime.mock=true -- (the fake store; a live send asks ProfileStore first)
  local input={kind="contribution",points=10,multipliers={paper=1,xp=1},id="rewardlate:1",rewardSource="late"}
  assert(runtime:messageReward(player.UserId,input,"late",true) and not store.sent)
  assert(runtime:messageReward(player.UserId,input,"late") and #store.sent==1);runtime.mock=false
  local data=assert(Schema.copy(profile.Data));profile.KeyInfo={Version="final"};store.saved.final={Data=data};profile.OnAfterSave:Fire(data)
  assert(runtime.entries[player]==nil and next(runtime.service.sessions)==nil and player.attributes.TestAccount==nil)
  for _,key in {"paperMilli","xpMilli","ownership","presets","looks","unlocksSeen","tallyMarks","chests"} do
   assert(Schema.canonical({data[key]})==Schema.canonical({real[key]}),key)
  end
  -- Rejoin from what was saved.
  local again=Fake.new(data);assert(runtime.service:attach(account,again,{connected=true,mapLoaded=true}).status=="ok")
  local view=runtime.service:view(account).value
  assert(view.paperMilli==777000 and view.xpMilli==real.xpMilli and view.tallyMarks==7 and not view.ownership.rubber)
  runtime.service:detach(account)
 end)
 test("a crash with the test account on leaves the last autosave: the real profile, and not away",function()
  local runtime,player,profile,entry=liveAccount();local before=kept(profile.Data);local now=profile.Data.seenAt+3600
  assert(runtime:testAccount(player,"all") and runtime:testAccount(player,"paper"))
  runtime.service.unix=function()return now end
  profile.OnSave:Fire();local stored=assert(Schema.copy(profile.Data)) -- (what ProfileStore writes; then the server dies)
  assert(kept(stored)==before and stored.seenAt==now)
  local runtime2=setmetatable({service=Service.new({catalog=runtime.catalog,monotonic=function()return 1 end,unix=function()return now+60 end})},Runtime)
  assert(runtime2.service:attach("back",Fake.new(stored),{connected=true,mapLoaded=true}).status=="ok")
  local view=runtime2.service:view("back").value
  assert(view.paperMilli==777000 and view.presets[2].name=="My build" and view.tallyMarks==7 and not view.ownership.rubber)
  runtime:endTest(entry);runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 test("a session taken over while the test account is on leaves nothing behind",function()
  local runtime,player,profile=liveAccount()
  assert(runtime:testAccount(player,"all"));profile.active=false;profile.OnSessionEnd:Fire()
  assert(next(runtime.service.sessions)==nil and runtime.entries[player]==nil and player.kicked)
 end)
 test("gifts and real rewards wait for the real profile; the test account's own rewards never reach it",function()
  local runtime,player,profile,entry=liveAccount();local before=profile.Data.paperMilli;local processed=false
  assert(runtime:testAccount(player,"paper"))
  local message={kind="gift",giftId="gift/test",from=123,fromName="Alex",key="paper_pack_5000"}
  task.spawn(profile.handler,message,function()processed=true end);task.wait(.1)
  assert(not processed and player.attributes.Paper==100777 and not runtime:enqueue(player,{kind="contribution",points=10},"real"))
  assert(runtime:testAccount(player,"off"));waitFor(function()return processed end)
  assert(profile.Data.paperMilli==before+5000000)
  assert(runtime:enqueue(player,{kind="contribution",points=10},"flown",nil,true) and #entry.queue==0)
  assert(runtime:enqueue(player,{kind="contribution",points=10},"real") and runtime:flush(entry) and profile.Data.paperMilli>before+5000000)
  runtime.entries[player]=nil;runtime.service:detach(entry.account)
 end)
 practiceTest("the practice self gift follows the selected store message handler and receipt path",function()
  local runtime,player,profile=savingFixture();local entry=runtime.entries[player]
  runtime.mock=true;player.DisplayName="Alex";local before=profile.Data.paperMilli
  local store=Fake.store({["Player_"..player.UserId]=profile});runtime.store=store
  local acknowledged=0
  function store.deliver(key,message)
   assert(key=="Player_"..player.UserId)
   profile.handler(message,function()acknowledged+=1 end)
  end
  local previous=workspace:GetAttribute("DevGiftSelf");workspace:SetAttribute("DevGiftSelf",true)
  local ok,why=pcall(function()
   local hangar=require(Server.HangarService).new({catalog=runtime.catalog},runtime,nil,{users={GetUserInfosByUserIdsAsync=function()return {{DisplayName="Alex"}}end}})
   hangar:handle(player,"giftCheck",player.UserId)
   assert(game:GetService("HttpService"):JSONDecode(player.attributes.GiftCheck).status=="ok")
   hangar:handle(player,"buyGift",{friend=player.UserId,key="paper_pack_1500"})
   assert(runtime:flush(entry));waitFor(function()return acknowledged==1 and player.attributes.MenuMessage=="Sent! (practice gift, no real purchase)" end)
   assert(profile.Data.paperMilli==before+1500000 and profile.Data.buysToday.count==1 and #profile.Data.giftIds==1)
   assert(next(profile.Data.firstBuys)==nil and next(profile.Data.receiptIds)~=nil and #entry.giftInbox==1)
   hangar:handle(player,"giftSeen",1);assert(player.attributes.GiftInbox=="[]" and profile.Data.paperMilli==before+1500000)
  end)
  workspace:SetAttribute("DevGiftSelf",previous);runtime.entries[player]=nil;runtime.service:detach(entry.account);assert(ok,why)
 end)
 return result
end
return Spec
