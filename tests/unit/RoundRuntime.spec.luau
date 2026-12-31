local Server=game.ServerScriptService.FlyFightPaper
local Runtime=require(Server.RoundRuntime)
local MatchSpec=require(script.Parent["Match.spec"])
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
local function bountyMatch(mode)
 local Root=game.ReplicatedStorage.FlyFightPaper
 local Schema=require(Root.Shared.ProfileSchema)
 local catalog=require(Root.Shared.Catalog).new(require(Root.Generated.Catalog))
 local f=MatchSpec.fixture(mode)
 local profiles=setmetatable({entries={},mock=true,service=require(Server.ProfileService).new({catalog=catalog,mock=true})},require(Server.ProfileRuntime))
 local runtime=setmetatable({engine=f.m,profiles=profiles,flight={byId={},pilots={}},events={},sequence=0},Runtime)
 runtime.combat={emit=function(_,event)table.insert(runtime.events,event)end,enemy=function(_,a,b)return a~=b and (not a.team or a.team~=b.team)end}
 function runtime:earnings() end -- isolate bounty Paper from the ordinary score
 local function attrs()
  local a={}
  return {GetAttribute=function(_,k)return a[k] end,SetAttribute=function(_,k,v)a[k]=v end}
 end
 for i=1,5 do
  local key=tostring(i)
  local identity=f:join(key,i>=4,nil,key)
  local p={id=key,kind=i>=4 and "bot" or "human",identity=identity,model=attrs(),body={Position=Vector3.new(i*10,0,0)}}
  p.model:SetAttribute("State","FLYING")
  p.team=f.m.round.participants[key].teamId
  if i<4 then
   local who=attrs();who.UserId=i;who:SetAttribute("BountyOk",true)
   local data=Schema.defaults(catalog);data.paperMilli=500000;data.boosts.permanentPaper=true;data.tallyMarks=8
   local profile=require(script.Parent.Parent.fixtures.FakeProfiles).new(data)
   assert(profiles.service:attach(key,profile,{connected=true}).status=="ok")
   profiles.entries[who]={account=key,player=who,profile=profile,queue={},callbacks={},seen={},loaded=true,lastSavedVersion=0}
   p.player=who
  end
  runtime.flight.byId[key]=p
  runtime.flight.pilots[p.player or key]=p
 end
 local function fold(folder,reason)
  local p=runtime.flight.byId["4"]
  local claim=runtime:combatEvent("lifeEnded",p,{killer=folder and f:identity(folder),reason=reason,assists={}},f.clock:now())
  f:newLife(p.id);p.identity=f:identity(p.id)
  return claim
 end
 return runtime,f,runtime.flight.byId,fold
end
function Spec.run()
 local result,test=Suite.new()
 test("after a lesson in the room a reward's moment is told on the boost clock's time, not the match's stopped one",function()
  local at
  local runtime=setmetatable({flight={},combat={},bots={},rewardQueue={add=function(_,_,_,_,when)at=when end}},Runtime)
  runtime:lessonRoom(true);local start=os.clock();task.wait(.1);runtime:lessonRoom(false)
  local now=os.clock();runtime:reward(1,"one",{kind="contribution",points=1},now-(os.clock()-start))
  assert(at and math.abs(at-now)<.02,"told "..tostring(at and at-now))
  runtime:reward(1,"two",{kind="finalBonus"},nil);assert(at==nil)
 end)
 test("every bounty refusal leaves the wallet and the existing mark alone",function()
  local rt,f,p=bountyMatch("TDM")
  local setter=p["1"].player;local data=function()return rt.profiles.entries[setter].profile.Data end
  local function refused(target,amount,extra)
   local before=data();local ok,why=rt:setPlayerBounty(setter,extra or {target=target,amount=amount})
   assert(not ok and type(why)=="string" and #why>0)
   assert(data().paperMilli==before.paperMilli and (data().bounty and data().bounty.id)==(before.bounty and before.bounty.id))
  end
  local ally,enemy
  for key,pilot in pairs(p) do if key~="1" then if pilot.team==p["1"].team then ally=key else enemy=key end end end
  refused("1",100);refused(ally,100);refused("missing",100);refused({},100);refused(string.rep("x",1024),100)
  for _,v in {false,"100",0,99,100.5,150,1100,math.huge,0/0} do refused(enemy,v) end
  refused(nil,nil,"bad");refused(nil,nil,{target=enemy,amount=100,by="4"})
  setter:SetAttribute("BountyOk",false);refused(enemy,100);setter:SetAttribute("BountyOk",true)
  refused(enemy,600)
  local row=f.m.round.participants["1"]
  row.present=false;refused(enemy,100);row.present=true
  f.m.round.bounties[enemy]={amount=100};refused(enemy,100);f.m.round.bounties[enemy]=nil
  assert(rt:setPlayerBounty(setter,{target=enemy,amount=200}))
  assert(setter:GetAttribute("BountySet") and p[enemy].model:GetAttribute("Bounty")==200)
  local news=rt.events[1];assert(news.kind=="bounty" and news.byId=="1" and news.targetId==enemy and news.amount==200
   and news.by==row.displayName and news.target==f.m.round.participants[enemy].displayName)
  rt:returnBounties(enemy);refused(enemy,100)
  f.m.phase="READY";refused(enemy,100)
  assert(data().paperMilli==500000)
 end)
 test("a whole match conserves player Paper and only a claimed bot bounty adds Paper",function()
  local rt,f,p,fold=bountyMatch()
  local setter,winner,denied=p["1"].player,p["2"].player,p["3"].player
  local function wallet(who)return rt.profiles.entries[who].profile end
  local function total()return wallet(setter).Data.paperMilli+wallet(winner).Data.paperMilli+wallet(denied).Data.paperMilli end
  assert(rt:setPlayerBounty(setter,{target="4",amount=500}))
  local id=wallet(setter).Data.bounty.id
  assert(total()+500000==1500000 and wallet(setter):Save())
  denied:SetAttribute("BountyOk",false)
  for _,who in {"5","1","3",false} do
   assert(fold(who,"collision")==nil)
   assert(f.m.round.bounties["4"].id==id and p["4"].model:GetAttribute("Bounty")==500)
   assert(wallet(setter).Data.bounty.id==id and total()==1000000)
  end
  assert(fold("2","collision")==500)
  assert(p["4"].model:GetAttribute("Bounty")==nil and not wallet(setter).Data.bounty)
  rt:returnBounties("1");rt:returnBounties("4")
  assert(fold("2","weapon")==nil)
  local entry=rt.profiles.entries[setter]
  local box={} -- what waits in the winner's save
  rt.profiles.store={MessageAsync=function(_,key,message)assert(key=="Player_2");table.insert(box,message);return true end}
  for i=1,3 do entry.nextBountyTry=nil;rt.profiles:deliverBounty(entry) end
  assert(#box==1 and box[1].id==id and box[1].amount==500 and not wallet(setter).Data.bountyPayout)
  for i=1,2 do rt.profiles:bountyOp(winner,{kind="bountyClaim",bountyId=box[1].id,amount=box[1].amount}) end
  assert(total()==1500000 and wallet(winner).Data.paperMilli==1000000)
  f.m.round.participants["5"].foldsByEnemy["4"]=3
  f:advance(f.m.round.botBountyAt-f.clock:now());rt:botBounty()
  local bot=f.m.round.bounties["4"];assert(bot and bot.by=="5")
  local amount=bot.amount;assert(fold("2","weapon")==amount)
  assert(rt:setPlayerBounty(winner,{target="5",amount=100}))
  f:timer();rt:returnBounties();rt:returnBounties()
  assert(total()==1500000+amount*1000 and not wallet(winner).Data.bounty)
 end)
 test("round end, target exit, setter exit and profile release each refund at most once",function()
  for _,reason in {"end","target","setter","release"} do
   local rt,f,p=bountyMatch()
   local who=p["1"].player;local entry=rt.profiles.entries[who]
   assert(rt:setPlayerBounty(who,{target="4",amount=300}))
   if reason=="end" then f:timer();rt:returnBounties()
   elseif reason=="release" then
    rt.profiles.onBountyLeave=function(player)rt:returnBounties(tostring(player.UserId))end
    rt.profiles:release(who)
   else rt:returnBounties(reason=="target" and "4" or "1") end
   assert(not entry.profile.Data.bounty and entry.profile.Data.paperMilli==500000)
   rt:returnBounties("1");rt:returnBounties()
   assert(not f.m.round.bounties["4"] and not rt:claimBounty("4","2"))
   assert(entry.profile.Data.paperMilli==500000)
  end
 end)
 test("bots try once at the chosen time, at two folds, using the most folded bot and allowed amounts",function()
  for _,count in {1,2,4} do
   local rt,f=bountyMatch();local r=f.m.round
   assert(r.botBountyAt>=120 and r.botBountyAt<=300)
   r.participants["4"].foldsByEnemy["1"]=count
   r.participants["5"].foldsByEnemy["1"]=1
   rt:botBounty();assert(not next(r.bounties))
   f:advance(r.botBountyAt);rt:botBounty()
   if count<2 then assert(not next(r.bounties)) else
    local mark=r.bounties["1"];assert(mark.by=="4" and table.find({100,200,300},mark.amount))
   end
   rt:returnBounties();r.participants["4"].foldsByEnemy["1"]=10
   rt:botBounty();assert(not next(r.bounties))
  end
 end)
 test("Studio bot marks use the nearest enemy or the presser without spending the natural bot turn",function()
  local rt,f,p=bountyMatch()
  rt:devMark(p["1"].player,"bounty")
  rt:devMark(p["1"].player,"bountyMe")
  local marks=f.m.round.bounties
  assert(marks["4"].by=="5" and marks["4"].amount==300)
  assert(marks["1"].amount==300 and p[marks["1"].by].kind=="bot" and f.m.round.botBountyAt)
 end)
 local function duelMatch(mode)
  local rt,f,p=bountyMatch(mode)
  rt.pairs,rt.asked,rt.told={},{},{}
  function rt:tell(key,event) table.insert(self.told,{to=key,event=event}) end
  local function folds(folder,victim)
   rt:combatEvent("lifeEnded",p[victim],{killer=f:identity(folder),reason="weapon",assists={}},f.clock:now())
   f:newLife(victim);p[victim].identity=f:identity(victim)
  end
  local function last(key) for i=#rt.told,1,-1 do if rt.told[i].to==key then return rt.told[i].event end end end
  return rt,f,p,folds,last
 end
 test("the Duel button: only the one who was asked answers, a yes keeps it for after the match, one at a time",function()
  local rt,f,p,_,last=duelMatch()
  local one,two=p["1"].player,p["2"].player
  rt:duelAttributes("1");assert(one:GetAttribute("DuelOk")==true and rt:askDuel("1","2"))
  assert(last("2").kind=="duelAsk" and last("2").userId==1 and one:GetAttribute("DuelOk")==nil and one:GetAttribute("DuelAsked")=="2" and one:GetAttribute("DuelWith")==nil)
  assert(not rt:answerDuel("1",true) and not rt:answerDuel("3",true) and not rt:askDuel("3","1") and not rt:askDuel("1","3"))
  assert(rt:answerDuel("2",true) and last("1").kind=="duelOn" and last("2").kind=="duelOn")
  assert(one:GetAttribute("DuelWith")=="2" and two:GetAttribute("DuelWith")=="1" and rt:answerDuel("2",false) and rt.pairs["2"].on)
  assert(rt:askDuel("3","5"));f:timer();rt:dropDuels()
  assert(rt.pairs["1"] and rt.pairs["2"] and not rt.pairs["3"] and not rt.pairs["5"]) -- no answer by the end: nothing
 end)
 test("after the match both go into the duel once both have closed their card, or when its time is up",function()
  for _,how in {"closed","time","bot"} do
   local rt,f,p=duelMatch()
   local started={};rt.duels={of={},start=function(_,seats) table.insert(started,seats) end};rt.closed={}
   local them=how=="bot" and "4" or "2"
   assert(rt:askDuel("1",them) and rt:answerDuel(them,true));f:timer();rt:dropDuels()
   f.m.phase="RESULTS";rt:startDuels();assert(#started==0)
   rt.closed[p["1"].player]=true;rt:startDuels();assert(#started==(how=="bot" and 1 or 0))
   if how=="closed" then rt.closed[p["2"].player]=true elseif how=="time" then f.m.phase="HANGAR" end
   rt:startDuels();rt:startDuels()
   assert(#started==1 and started[1][1][1]==p["1"].player and started[1][2][1]==(how=="bot" and "bot" or p["2"].player) and not next(rt.pairs))
  end
 end)
 test("the Duel button refuses bad targets, a first match, and asking a third time after two noes; a teammate is fine",function()
  local rt,f,p,_,last=duelMatch("TDM")
  local ally,enemy
  for key,pilot in pairs(p) do if key~="1" and pilot.player then if pilot.team==p["1"].team then ally=key else enemy=key end end end
  enemy=enemy or "4";for key,pilot in pairs(p) do if key~="1" and pilot.team==p["1"].team then ally=ally or key end end
  for _,bad in ipairs({"1","missing",{},5,string.rep("x",2000)}) do local ok,why=rt:askDuel("1",bad);assert(not ok and #why>0) end
  assert(not rt:askDuel("1",nil) and not next(rt.pairs))
  assert(rt:askDuel("1",ally) and rt:answerDuel(ally,true));rt:dropDuels("1");assert(not next(rt.pairs))
  assert(rt:askDuel("1",enemy) and rt:answerDuel(enemy,false) and last("1").kind=="duelNo" and not next(rt.pairs))
  local me=p["1"].player
  assert(not rt:answerDuel(enemy,true) and me:GetAttribute("DuelNo")==nil and me:GetAttribute("DuelOk")==true)
  assert(rt:askDuel("1",enemy) and rt:answerDuel(enemy,false) and me:GetAttribute("DuelNo")==","..enemy..",")
  assert(not rt:askDuel("1",enemy) and rt:askDuel(enemy,"1") and rt:answerDuel("1",false)) -- they can still ask
  me:SetAttribute("NewPilot",true);assert(not rt:askDuel("1",ally) and not rt:askDuel(ally,"1") and not next(rt.pairs));me:SetAttribute("NewPilot",nil)
  f.m.phase="READY";assert(not rt:askDuel("1",ally))
 end)
 test("leaving calls the duel off and tells the other one",function()
  local rt,_,p,_,last=duelMatch()
  for i,leaver in ipairs({"1","2"}) do
   assert(rt:askDuel("1","2"));if i==2 then assert(rt:answerDuel("2",true)) end
   rt:dropDuels("3");assert(rt.pairs["1"])
   rt:dropDuels(leaver);local stays=leaver=="1" and "2" or "1"
   assert(last(stays).kind=="duelNo" and not next(rt.pairs) and p[stays].player:GetAttribute("DuelOk")==true)
  end
 end)
 test("a bot says yes to a duel and never asks; no answer counts as no",function()
  local rt,f,p,_,last=duelMatch()
  assert(rt:askDuel("1","4"));f:advance(4);f.m:tick();rt:stepDuels()
  assert(last("1").kind=="duelOn" and p["1"].player:GetAttribute("DuelWith")=="4")
  assert(rt:askDuel("2","3"));f:advance(20);f.m:tick();rt:stepDuels();assert(not rt.pairs["2"] and rt.pairs["1"] and last("2").kind=="duelNo")
 end)
 test("a fold gives each of the two one reaction for the other; bad ones and muted pilots go nowhere",function()
  local rt,f,p,_,last=duelMatch()
  rt.reacts,rt.botReacts,rt.voice={},{},{muted={}}
  local function fold(a,b) rt:openReactions(p[a],p[b]) end
  assert(not rt:react("1",{to="2",kind="angry"})) -- no fold yet
  fold("1","2")
  for _,bad in ipairs({false,5,{},{to="2"},{to="2",kind="rude"},{to="2",kind={}},{to={},kind="angry"},{to="3",kind="angry"},{to="1",kind="angry"},{to=string.rep("x",2000),kind="angry"}}) do
   assert(not rt:react("1",bad))
  end
  assert(not rt:react("3",{to="2",kind="angry"}) and #rt.told==0)
  assert(rt:react("2",{to="1",kind="crying"}))
  local got=last("1");assert(got.kind=="reaction" and got.picture=="crying" and got.from=="2" and got.name and got.answer==nil)
  assert(not rt:react("2",{to="1",kind="angry"})) -- one a fold
  assert(rt:react("1",{to="2",kind="smug"}) and last("2").picture=="smug")
  for _,muted in {{["1"]=true},{all=true}} do
   fold("1","2");rt.voice.muted[p["2"].player]=muted
   local before=#rt.told;assert(rt:react("1",{to="2",kind="angry"}) and #rt.told==before)
  end
  fold("1","2");f.m.round.participants["2"].present=false;assert(not rt:react("1",{to="2",kind="angry"}))
  f.m.round.participants["2"].present=true;f:timer();assert(not rt:react("1",{to="2",kind="angry"}))
 end)
 test("bots send reactions fitting who folded whom, never to each other, and never as an answer",function()
  local rt,f,p,_,last=duelMatch()
  local rules=require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay).rounds.reactions
  rt.reacts,rt.botReacts,rt.voice={},{},{muted={}}
  rt:botReaction(p["4"],p["5"],1);rt:botReaction(p["1"],p["4"],1);assert(not next(rt.botReacts))
  for _,case in {{"4","1","bot_folder"},{"1","4","bot_folded"}} do
   rt:openReactions(p[case[1]],p[case[2]]);rt.botReacts={};rt:botReaction(p["4"],p["1"],1);assert(next(rt.botReacts))
   rt:stepReactions();assert(rt.reacts["4>1"]) -- not at once
   f:advance(rules.bot_to_seconds);f.m:tick();rt:stepReactions()
   assert(not rt.reacts["4>1"] and not next(rt.botReacts) and table.find(rules[case[3]],last("1").picture))
  end
  rt.reacts["4>1"]="folded";rt.reacts["1>4"]="folder"
  assert(rt:react("1",{to="4",kind="laughing"}) and not next(rt.botReacts) and rt.reacts["4>1"])
 end)
 test("the winners' scene: watchers clap and throw, a winner throws back at the last one who hit them, and nothing else gets through",function()
  local rt,f,p=duelMatch()
  local said={};function rt:tellAll(event) table.insert(said,event) end
  f.m.round.participants["1"].contribution=500;f:timer();f:advance(1);f.m:tick()
  while f.m.phase~="RESULTS" and #said==0 and f.m.phase~="HANGAR" do f:advance(.5);f.m:tick() end
  if f.m.phase~="RESULTS" then f.m.phase="RESULTS" end
  rt:openCrowd();rt.crowd.plan={}
  local crowd=rt.crowd
  crowd.place,crowd.who={["1"]=1,["4"]=2,["5"]=3},{"1","4","5"}
  for _,row in pairs(f.m.round.participants) do row.present=true end
  for _,bad in ipairs({{"2","throw",nil},{"2","throw",{place=4,seed=1}},{"2","throw",{place="1",seed=1}},{"2","throw",{place=1}},{"2","throw",{place=1,seed=0/0}},
   {"2","clap","x"},{"2","clap",0/0},{"1","clap",1},{"1","throw",{place=2,seed=1}},{"2","throwBack",{seed=1}},{"1","throwBack",{seed=1}},{"9","clap",1}}) do
   assert(not rt:crowdAct(bad[1],bad[2],bad[3]),bad[1]..bad[2])
  end
  assert(#said==0)
  assert(rt:crowdAct("2","clap",50) and said[1].n==4 and said[1].from=="2" and said[1].name)
  assert(not rt:crowdAct("2","clap",1)) -- too soon
  assert(rt:crowdAct("2","throw",{place=1,seed=7}) and said[2].kind=="crowdBall" and said[2].place==1 and said[2].seed==7)
  assert(not rt:crowdAct("2","throw",{place=1,seed=7}))
  assert(rt:crowdAct("3","throw",{place=1,seed=8}))
  assert(rt:crowdAct("1","throwBack",{seed=9}) and said[4].kind=="crowdBack" and said[4].to=="3" and said[4].place==1)
  f.m.round.participants["2"].present=false;f:advance(2);f.m.phase="RESULTS";f.m.now+=2;assert(not rt:crowdAct("2","clap",1))
  f.m.phase="HANGAR";assert(not rt:crowdAct("3","clap",1));rt:closeCrowd();assert(rt.crowd==nil)
 end)
 test("the winners' scene: watching bots clap and throw inside the scene, bot winners throw back",function()
  local rt,f,p=duelMatch()
  local rules=require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay).rounds.crowd
  local said={};function rt:tellAll(event) table.insert(said,event) end
  f:timer();rt:openCrowd()
  if not rt.crowd then f:advance(1);f.m:tick();rt:openCrowd() end
  assert(rt.crowd,"a result")
  local now=f.m.now
  for _,each in rt.crowd.plan do
   assert(p[each.by].kind=="bot" and not rt.crowd.place[each.by] and each.at>=now+rules.bot_from_seconds and each.at<=now+rules.bot_to_seconds+2)
  end
  rt.crowd.place,rt.crowd.who,rt.crowd.plan={["4"]=1},{"4"},{{at=now,by="5",what="throw",value={place=1,seed=3}}}
  f.m.phase="RESULTS";f.m.round.participants["5"].present=true
  rt:stepCrowd();assert(#said==1 and said[1].from=="5" and rt.crowd.hitBy["4"]=="5")
  rt.crowd.plan={{at=now+2,by="4",what="throwBack",value={seed=4}}}
  rt:stepCrowd();assert(#said==1);f.m.now=now+2;rt:stepCrowd();assert(#said==2 and said[2].kind=="crowdBack" and said[2].to=="5")
 end)
 test("wanted Paper settles once at 1x with boosts, friends and tally, including an offline leaver",function()
  local rules=require(game.ReplicatedStorage.FlyFightPaper.Shared.EconomyRules)
  for _,offline in {false,true} do
   local player={UserId=1}
   local row={controllerType="human",actorId="1",key="1",userId=1,contribution=0,present=not offline,
    finalPaper=offline and 100 or 110,finalXP=0,wantedPaper=100,kills=0,deaths=0}
   local friend={controllerType="human",actorId="2",key="2",userId=2,contribution=0,present=true,finalPaper=0,finalXP=0,kills=0,deaths=0}
   local profiles={entries={[player]={account=1}},service={producerCapture=function()return {status="ok",value={paper=2,xp=2}}end}}
   local wallet={ownership={},paperMilli=0,earnedPaperMilli=0,purchasedPaperMilli=0,xpMilli=0}
   local claims=0
   local function save(userId,input,source)
    if input.kind=="finalBonus" then
     assert(userId==1)
     if source=="m:wanted:1:100" then
      claims+=1;assert(input.finalPaper==100 and input.finalXP==0 and input.multipliers.paper==1)
     end
     wallet=assert(rules.applyFinalBonuses(wallet,input,input.multipliers,input.id)).profile
    end
    return true
   end
   function profiles:playerForUserId(id)return not offline and id==1 and player or nil end
   function profiles:hasPlayer(id)return self:playerForUserId(id)~=nil end
   function profiles:enqueue(who,input,source)return save(who.UserId,input,source)end
   function profiles:messageReward(id,input,source)return save(id,input,source)end
   local r={id="m",mode="FFA",endedAt=100,result={participants={row,friend}},participants={["1"]=row},earnings={}}
   local runtime=setmetatable({engine={round=r},profiles=profiles,settledRows={},finalRewards={},earnedTotals={},earningCursor=0,friendPairs={["1:2"]=true}},Runtime)
   function runtime:profileOf()return {tallyMarks=20,lessons={welcomeChest=true}}end
   runtime:earnings();runtime:earnings()
   assert(claims==1 and wallet.paperMilli==100*1000) -- in the save at once, before the match ends
   runtime:queueSettlement();runtime:queueSettlement()
   local expected=offline and 100 or 126
   assert(claims==1 and wallet.paperMilli==expected*1000 and runtime:matchTotals(row).paper==expected)
   assert(runtime:matchTotals(row).missedPaper==0 and runtime:matchTotals(row).doublePaper==expected-100)
  end
 end)
 test("a first match that pays XP reaches level 2; one that pays none, and later matches, pay what they earned",function()
  local base=require(game.ReplicatedStorage.FlyFightPaper.Generated.Economy).xp_next_level_base
  local function paid(matches,had,earned)
   local row={controllerType="human",actorId="1",key="1",userId=1,contribution=0,present=true,finalPaper=10,finalXP=earned,kills=0,deaths=0}
   local xp;local profiles={entries={},service={}}
   function profiles:playerForUserId()end;function profiles:hasPlayer()return false end
   function profiles:messageReward(_,input)if input.kind=="finalBonus" then xp=input.finalXP end return true end
   local r={id="m",mode="FFA",endedAt=100,result={participants={row}},participants={["1"]=row},earnings={}}
   local runtime=setmetatable({engine={round=r},profiles=profiles,settledRows={},finalRewards={},earnedTotals={},earningCursor=0,friendPairs={}},Runtime)
   function runtime:profileOf()return {xpMilli=had*1000,tallyMarks=20,lessons={welcomeChest=true},statistics={matches=matches}}end
   runtime:queueSettlement();return xp
  end
  assert(paid(0,60,120)==base-60 and paid(0,150,120)==120 and paid(0,0,0)==0 and paid(1,60,120)==120,table.concat({tostring(paid(0,60,120)),tostring(paid(0,150,120)),tostring(paid(0,0,0)),tostring(paid(1,60,120))}," "))
 end)
 test("a Most Wanted or bounty claim reaches the Paper note once, with the save's own total at that moment",function()
  local rt,f,p,fold=bountyMatch()
  rt.earnings,rt.earningCursor,rt.earnedTotals=nil,0,{}
  local entry=rt.profiles.entries[p["2"].player]
  local notes={}
  function rt.profiles:paperNote(e,amount) assert(e==entry);table.insert(notes,{amount,e.player:GetAttribute("Paper")}) end
  local function drain() while entry.queue[1] do assert(rt.profiles:process(entry)) end end
  f.m.round.participants["4"].wanted=true
  for i=1,2 do assert(fold("2","weapon")==nil);drain() end
  assert(#notes==1 and notes[1][1]==100 and notes[1][2]==600) -- 500 + 100: 1x, though this save has 2x Paper
  local before=math.floor(entry.profile.Data.paperMilli/1000)
  assert(rt:placeBounty(f.m.round.participants["5"],f.m.round.participants["4"],300))
  assert(fold("2","weapon")==300)
  assert(#notes==2 and notes[2][1]==300 and notes[2][2]==before+300)
  drain();assert(#notes==2)
 end)
 test("plane and player attributes follow the wanted life and both sides of the rival score",function()
  local f=MatchSpec.fixture(); f:join("a"); f:join("b",true)
  local news={}
  local a={id="a",identity=f:identity("a"),model=Instance.new("Folder"),player=Instance.new("Folder")}
  local b={id="b",name="Bo",identity=f:identity("b"),model=Instance.new("Folder")}
  local runtime=setmetatable({engine=f.m,flight={byId={a=a,b=b}},combat={emit=function(_,event) table.insert(news,event) end}},Runtime)
  for i=1,8 do f:event("lifeEnded","b","a"); f:newLife("a") end
  runtime:scoringAttributes()
  runtime:scoringAttributes() -- (told once, not again while it lasts)
  assert(#news==1 and news[1].kind=="wanted" and news[1].id=="b" and news[1].name=="Bo")
  assert(b.model:GetAttribute("Wanted")==true and a.player:GetAttribute("RivalId")==b.identity.actorId)
  assert(a.player:GetAttribute("RivalThem")==8 and a.player:GetAttribute("RivalMe")==0)
  f:event("lifeEnded","a","b");runtime:scoringAttributes()
  assert(b.model:GetAttribute("Wanted")==false and a.player:GetAttribute("RivalMe")==1)
  assert(f.m:withdraw("b"));runtime:scoringAttributes()
  for _,key in {"RivalId","RivalThem","RivalMe"} do assert(a.player:GetAttribute(key)==nil) end
  a.model:Destroy();a.player:Destroy();b.model:Destroy()
 end)
 test("human mission summaries carry completion time, eligibility and captured Paper boosts",function()
  local rows,paid={},{}
  for i,case in {{"human",true},{"human",false},{"bot",true}} do
   local key=tostring(i)
   rows[i]={controllerType=case[1],completion=case[2],userId=i,key=key,actorId=key,present=true,kills=0,assists=0,deaths=0,
    damage=0,contribution=100,activeSeconds=125,targetPoints=0,zoneEvents=0,bestStreak=0,finalPaper=i==1 and 10 or 0,finalXP=0}
  end
  local runtime=setmetatable({engine={round={id="test",mode="FFA",completedAtUnix=1795000000,result={participants=rows}}},
   settledRows={},finalRewards={},earnedTotals={["1"]={boostPaper=25}},
   flight={records={["1"]={damage=300,kills=2,deaths=1,collisionDeaths=1,shots=50,hits=5},["2"]={damage=0,kills=0,deaths=0,collisionDeaths=0,shots=0,hits=0}}},
   missionStats={["1"]={boosts=0,byGear={},states={FLYING=100}}}},Runtime)
  local forms={}
  function runtime:reward(id,source,input,_,accepted,beforeSend)
   if input.kind=="finalBonus" then accepted({multipliers={paper=2,xp=1}});return end
   if input.kind=="tally" then assert(not paid[source]);paid[source]=input;return end -- tally marks (2026-12-01)
   assert(input.kind=="statistics" and not paid[source])
   beforeSend(input)
   paid[source]=input.missions;forms[source]=input.form
  end
  runtime:queueSettlement()
  runtime:queueSettlement()
  -- The duel bot's start: a match flown to its end, not one left early.
  local form=forms["test:stats:1"]
  assert(form.seconds==100 and form.takedowns==2 and form.crashes==1 and form.hits==5 and forms["test:stats:2"]==nil)
  -- A properly played match in the top half draws two marks; one that wasn't properly played, none.
  assert(paid["test:tally:1"].add==2 and paid["test:tally:2"]==nil and runtime.tallyCounts["1"].added==2)
  local first,second=paid["test:stats:1"],paid["test:stats:2"]
  local rate=require(game.ReplicatedStorage.FlyFightPaper.Generated.Economy).paper_per_point
  assert(first.completedAt==1795000000 and first.eligible and first.paper==math.floor(100*rate+25+20))
  assert(second.completedAt==1795000000 and not second.eligible and not paid["test:stats:3"])
 end)
 test("sending ProfileView requests refreshed missions and publishes them",function()
  local player={};local sent
  local missions={day=4}
  local profiles={entries={[player]={account="1"}},service={
   liveBoostView=function()return {status="ok",value={boosts={}}} end,
   chestPaperAllowed=function()return false end,
   takeKept=function()return nil end,
  }}
  function profiles:view(who,refresh)
   assert(who==player and refresh)
   return {paperMilli=1000,xpMilli=1000,missions=missions}
  end
  local runtime=setmetatable({profiles=profiles,profileView={FireClient=function(_,who,value)assert(who==player);sent=value end}},Runtime)
  runtime:sendProfile(player)
  assert(sent.missions==missions)
 end)
 test("mid-match, missions show the match's running counts on a copy; nothing else does",function()
  local Missions=require(game.ReplicatedStorage.FlyFightPaper.Shared.Missions)
  local saved=assert(Missions.refresh(Missions.defaults(),os.time(),{},1))
  local function mission(tier,action,count) return {tier=tier,kind="total",action=action,count=count,progress=0,claimed=false} end
  saved.daily={mission("easy","folds",12),mission("medium","damage",3600),mission("hard","boosts",30)}
  local row={controllerType="human",userId=7,present=true,key="1",actorId="1",kills=2,assists=0,deaths=1,damage=450.5,
   contribution=10,activeSeconds=60,targetPoints=0,zoneEvents=0,zoneFolds=0,bestStreak=2}
  local runtime=setmetatable({engine={phase="ACTIVE",round={mode="FFA",participants={["1"]=row}}},
   missionStats={["1"]={boosts=3,byGear={}}},earnedTotals={}},Runtime)
  local live=runtime:liveMissions({UserId=7},saved)
  assert(live.daily[1].progress==2 and live.daily[2].progress==450 and live.daily[3].progress==3)
  assert(saved.daily[1].progress==0)
  assert(runtime:liveMissions({UserId=8},saved)==saved)
  row.present=false -- at the menu: the match still counts for them, so the counts stay on show
  assert(runtime:liveMissions({UserId=7},saved).daily[1].progress==2)
  row.forfeited=true
  assert(runtime:liveMissions({UserId=7},saved)==saved)
  row.present,row.forfeited=true,nil
  -- A goal reached is kept at once, once.
  row.kills=12
  local player,ops={UserId=7},{}
  runtime.banking,runtime.banked={},{}
  runtime.profileView={FireClient=function()end}
  runtime.profiles={entries={[player]={account="1"}},service={liveBoostView=function()return {status="ok",value={boosts={}}} end,
   chestPaperAllowed=function()return false end,takeKept=function()return nil end},
   view=function()return {paperMilli=0,xpMilli=0,missions=saved} end,
   enqueue=function(_,_,input,_,callback)table.insert(ops,{input,callback});return true end}
  runtime:sendProfile(player);runtime:sendProfile(player)
  assert(#ops==1 and ops[1][1].kind=="missionBank" and ops[1][1].missions.folds==12)
  ops[1][2](true)
  assert(runtime.banked["1"] and not runtime.banking["1"])
  runtime.engine.phase="RESULTS"
  assert(runtime:liveMissions({UserId=7},saved)==saved)
 end)
  test("the break: one player starts it with Launch and is waited for, two start when both are ready or the time is up; closing the card skips ahead",function()
  local one,two={UserId=1,SetAttribute=function()end},{UserId=2,SetAttribute=function()end}
  local p1,p2={player=one},{player=two}
  local home={}
  local engine={phase="RESULTS",now=100,phaseEndsAt=110,round={endedAt=90}}
  local rt=setmetatable({engine=engine,finished=true,joined={[one]=true},closed={},ready={},
   flight={pilots={[one]=p1},home=function(_,p) home[p]=true end}},Runtime)
  rt:stepBreak();assert(engine.phaseEndsAt==110,"the card is being read")
  assert(rt:breakReady(p1) and not rt.ready[one],"no Launch under an open card")
  rt:cardClosed(one);assert(home[p1]);rt:stepBreak();assert(engine.phaseEndsAt==100,"alone: nobody else to wait for")
  engine.phase,engine.phaseEndsAt="HANGAR",130
  rt:stepBreak();assert(engine.phaseEndsAt==math.huge,"alone: waited for")
  rt.joined[two],rt.flight.pilots[two]=true,p2
  rt:stepBreak();assert(engine.phaseEndsAt==130,"two: the clock runs")
  assert(rt:breakReady(p1));rt:stepBreak();assert(engine.phaseEndsAt==130 and rt:waitingFor(rt.ready)==1)
  assert(rt:breakReady(p2));rt:stepBreak();assert(engine.phaseEndsAt==100,"both ready")
  engine.phase="ACTIVE";assert(not rt:breakReady(p1),"a match is on: the plane may go")
 end)
 test("match doubling uses the same floored totals and match id as the report snapshot",function()
  local f=MatchSpec.fixture();f:join("pilot");f:timer()
  local row=MatchSpec.row(f,"pilot");local player={UserId=1};local offered,snapshot
  local runtime=setmetatable({engine=f.m,clock=0,lastPhase="RESULTS",flight={pilots={}},
   earnedTotals={[row.actorId]={paper=400.75,xp=700.6,missed=50.2}},
   finalRewards={[row.key]={paper=99.65,xp=199.8,missed=0}},
   view={FireAllClients=function(_,value)snapshot=value end},
   hangar={doubleMatch=function(_,buyer,match)assert(buyer==player);offered=match end}},Runtime)
  function runtime:tutorialRoom()return false end
  function runtime:earnings()end
  function runtime:countPlaytime()end
  local Root=game.ReplicatedStorage.FlyFightPaper;local previous=Root:GetAttribute("TutorialRoom")
  runtime:step(require(Root.Generated.Server).round.step_seconds)
  Root:SetAttribute("TutorialRoom",previous)
  runtime:doubleMatch(player)
  assert(snapshot and snapshot.matchId==f.m.round.id and offered.matchId==snapshot.matchId)
  local public;for _,p in ipairs(snapshot.result.participants) do if p.actorId==row.actorId then public=p end end
  assert(public and public.paper==500 and public.xp==900 and public.missedPaper==50)
  assert(offered.paper==public.paper and offered.xp==public.xp)
 end)
 test("match totals retain their unboosted fallback when reward captures are not ready",function()
  local economy=require(game.ReplicatedStorage.FlyFightPaper.Generated.Economy)
  local runtime=setmetatable({earnedTotals={},finalRewards={}},Runtime)
  local row={actorId="pilot",key="pilot",contribution=277,finalPaper=15.5,finalXP=25.75}
  local totals=runtime:matchTotals(row)
  assert(totals.paper==math.floor(277*economy.paper_per_point+15.5) and totals.missedPaper==totals.paper)
  assert(totals.xp==math.floor(277*economy.xp_per_point+25.75))
 end)
 test("match double actions require results and a human row belonging to the requesting account",function()
  local calls=0;local player={UserId=1}
  local round={id="m1",result={participants={{controllerType="bot",userId=1},
   {controllerType="human",userId=2},{controllerType="human",userId=1,actorId="pilot",key="pilot",contribution=0,finalPaper=75,finalXP=90}}}}
  local runtime=setmetatable({engine={round=round},earnedTotals={},finalRewards={},
   hangar={doubleMatch=function(_,buyer,match)
    assert(buyer==player and match.matchId=="m1" and match.paper==75 and match.xp==90);calls+=1
   end}},Runtime)
  for _,phase in ipairs({"READY","ACTIVE","ENDING","HANGAR"}) do
   runtime.engine.phase=phase;runtime:doubleMatch(player)
  end
  assert(calls==0)
  runtime.engine.phase="RESULTS";runtime:doubleMatch({UserId=99});assert(calls==0)
  runtime:doubleMatch(player,{paper=99999,xp=99999,matchId="forged"});assert(calls==1)
  local result=round.result;round.result=nil;runtime:doubleMatch(player);assert(calls==1)
  round.result=result;runtime.engine.round=nil;runtime:doubleMatch(player);assert(calls==1)
 end)
 test("combat death carries damage shares without changing history identities and updates record points",function()
  local Combat=require(Server.CombatService)
  for _,case in ipairs({{60,60,50},{12,228,10},{58,2,80}}) do
   local f=MatchSpec.fixture();f:join("folder",true);f:join("victim",true);f:join("helper",true)
   local folder,victim,helper=f:identity("folder"),f:identity("victim"),table.freeze(f:identity("helper"))
   local now=workspace:GetServerTimeNow()
   local history={{attacker=helper.actorId,at=now,damage=case[1],identity=helper},
    {attacker=folder.actorId,at=now,damage=case[2],identity=folder}}
   local flight={byId={},records={},spitCredit=function() end}
   for _,identity in ipairs({folder,victim,helper}) do flight.records[identity.actorId]={name=identity.actorId,kills=0,assists=0,points=17} end
   local runtime=setmetatable({engine=f.m,flight=flight,earningCursor=0},Runtime)
   function runtime:combatEvent(kind,p,extra)
    assert(kind=="lifeEnded" and p.identity==victim)
    assert(extra.assists[1]~=helper and helper.share==nil)
    assert(extra.assists[1].lifeId==helper.lifeId and extra.assists[1].participationId==helper.participationId)
    MatchSpec.near(extra.assists[1].share,case[1]/(case[1]+case[2]))
    f:event(kind,"folder","victim",extra);self:earnings()
   end
   local combat=setmetatable({flight=flight,info={[victim.actorId]={history=history}},shots={},events={},cosmeticEvents={}},Combat)
   combat.onDeath=function(p,cause,killer,assists,h,damage,total)runtime:combatDeath(p,cause,killer,assists,h,damage,total)end
   combat:death({id=victim.actorId,name="Victim",identity=victim,stats={health=120},body={Position=Vector3.zero}},"weapon")
   assert(flight.records[helper.actorId].assists==1 and flight.records[helper.actorId].points==case[3])
   assert(flight.records[folder.actorId].kills==1 and flight.records[folder.actorId].points==200)
   assert(history[1].identity==helper and helper.share==nil and #combat.info[victim.actorId].history==0)
  end
 end)
 test("big damage takes the fold and the last hitter earns an assist plus the finishing shot (Alan 2026-10-17)",function()
  local Combat=require(Server.CombatService)
  local f=MatchSpec.fixture();f:join("folder",true);f:join("victim",true);f:join("finisher",true)
  local folder,victim,finisher=f:identity("folder"),f:identity("victim"),f:identity("finisher")
  local now=workspace:GetServerTimeNow()
  local history={{attacker=folder.actorId,at=now-2,damage=96,identity=folder},{attacker=finisher.actorId,at=now,damage=24,identity=finisher}}
  local flight={byId={},records={},spitCredit=function() end}
  for _,identity in ipairs({folder,victim,finisher}) do flight.records[identity.actorId]={name=identity.actorId,kills=0,assists=0,points=0} end
  local runtime=setmetatable({engine=f.m,flight=flight,earningCursor=0},Runtime)
  function runtime:combatEvent(kind,p,extra)
   assert(extra.killer.actorId==folder.actorId and extra.assists[1].finisher==true)
   f:event(kind,"folder","victim",extra);self:earnings()
  end
  local combat=setmetatable({flight=flight,info={[victim.actorId]={history=history}},shots={},events={},cosmeticEvents={}},Combat)
  combat.onDeath=function(...)runtime:combatDeath(...)end
  combat:death({id=victim.actorId,name="Victim",identity=victim,stats={health=120},body={Position=Vector3.zero}},"weapon")
  assert(flight.records[folder.actorId].kills==1 and flight.records[finisher.actorId].assists==1)
  assert(flight.records[finisher.actorId].points==20+25,"20 for a fifth of the damage, 25 for the finishing shot")
 end)
 test("a crash or a flight out of bounds right after a hit gives the hitter the fold (backlog B4)",function()
  local Combat=require(Server.CombatService)
  local now=workspace:GetServerTimeNow()
  local function folder(cause,ago)
   local flight={byId={},records={hitter={name="Hitter",kills=0,assists=0},victim={name="Victim",kills=0,assists=0}},spitCredit=function() end}
   local combat=setmetatable({flight=flight,info={victim={history={{attacker="hitter",at=now-ago,damage=1,weapon="pencil"}}}},shots={},events={},cosmeticEvents={}},Combat)
   combat:death({id="victim",name="Victim",stats={health=120},body={Position=Vector3.zero}},cause)
   local news=combat.events[1]
   assert(news.kind=="death" and news.victimId=="victim" and (news.killerId~=nil)==(flight.records.hitter.kills==1))
   return news.killerId,news.killer
  end
  for _,cause in ipairs({"collision","bounds"}) do
   local id,name=folder(cause,14)
   assert(id=="hitter" and name=="Hitter",cause.." 14 s after one small hit: the hitter's fold")
   assert(folder(cause,20)==nil,cause.." 20 s after the hit: nobody's fold")
  end
  assert(folder("round_end",1)==nil and folder("vacancy",1)==nil,"the round ending or the pilot leaving folds nobody")
 end)
 test("human earning rows each send one score popup and record points match all earned kinds",function()
  local f=MatchSpec.fixture();f:join("a");f:join("b",true);f:join("helper",true);f:join("humanHelper")
  for i=1,3 do
   if i>1 then f:newLife("b");f:advance(7) end -- (more than the combo window: no combo rows)
   f:event("lifeEnded","a","b",{assists={f:assist("helper",0.5),f:assist("humanHelper",0.2)}})
  end
  assert(f.m:propContribution("target:1:a","a"));assert(f.m:propContribution("prop:1","a"))
  local popups,rewards={},{}
  local runtime=setmetatable({engine=f.m,earningCursor=0,earnedTotals={},flight={records={
   [f:identity("a").actorId]={points=0},[f:identity("helper").actorId]={points=0},
   [f:identity("humanHelper").actorId]={points=0}}}},Runtime)
  function runtime:reward(userId,source,input,at,accepted)
   assert((userId==1 or userId==4) and input.kind=="contribution" and not rewards[source]);rewards[source]=input.points
   if accepted then accepted({multipliers={paper=1,xp=1}}) end
  end
  function runtime:scorePopup(row)assert(row.controllerType=="human");table.insert(popups,row)end
  runtime:earnings();runtime:earnings()
  assert(#popups==10 and runtime.earningCursor==#f.m.round.earnings)
  local counts={};local ids={}
  for _,row in ipairs(popups) do
   assert(not ids[row.factId] and rewards[row.factId]==row.points);ids[row.factId]=true
   counts[row.kind]=(counts[row.kind] or 0)+1
  end
  assert(counts.fold==3 and counts.fold_assist==3 and counts.first_fold==1 and counts.streak==1 and counts.target==1 and counts.prop==1)
  assert(runtime.flight.records[f:identity("a").actorId].points==477)
  assert(runtime.flight.records[f:identity("helper").actorId].points==150)
  assert(runtime.flight.records[f:identity("humanHelper").actorId].points==60)
  assert(runtime.earnedTotals[f:identity("helper").actorId]==nil)
  MatchSpec.near(runtime.earnedTotals[f:identity("a").actorId].paper,477*0.182)
  MatchSpec.near(runtime.earnedTotals[f:identity("a").actorId].xp,477*0.680)
  assert(f.m:propContribution("target:2:a","a"));runtime:earnings();runtime:earnings()
  assert(#popups==11 and runtime.flight.records[f:identity("a").actorId].points==527)
  assert(runtime.earningCursor==#f.m.round.earnings)
 end)
 test("score popups skip an account that has no connected player",function()
  local runtime=setmetatable({},Runtime)
  runtime:scorePopup({userId=9007199254740991,kind="fold",points=100})
 end)
 test("zone and revenge earnings each reach the human popup feed once",function()
  local f=MatchSpec.fixture("CONTROL");f:join("a");f:join("b")
  f:sample("a");f:advance(5);f:event("lifeEnded","a","b")
  f:newLife("b");f:event("lifeEnded","b","a");f:newLife("a")
  f:sample("a");f:advance(5)
  local runtime=setmetatable({engine=f.m,earningCursor=0,earnedTotals={},flight={records={
   [f:identity("a").actorId]={points=0},[f:identity("b").actorId]={points=0}}}},Runtime)
  local counts,total={},0
  function runtime:reward(userId,source,input,at,accepted)if accepted then accepted({multipliers={paper=1,xp=1}})end end
  function runtime:scorePopup(row)
   assert(row.controllerType=="human");total+=1;counts[row.kind]=(counts[row.kind] or 0)+1
   if row.kind=="zone" then assert(row.points==20 and row.userId==1) end
   if row.kind=="revenge" then assert(row.points==25 and row.userId==2) end
  end
  runtime:earnings();runtime:earnings()
  assert(total==8 and counts.class_dismissed==2 and counts.zone==2 and counts.revenge==1 and counts.first_fold==1 and counts.fold==2)
  assert(runtime.flight.records[f:identity("a").actorId].points==240+200)
  assert(runtime.flight.records[f:identity("b").actorId].points==125+200)
 end)
 test("only a match flown on the owner's test account marks its rewards as the test account's",function()
  local added={}
  local runtime=setmetatable({engine={round={id="m1"}},testFlown={[7]="m1"},
   rewardQueue={add=function(_,id,source,_,_,_,_,test)added[source..id]=test end}},Runtime)
  runtime:reward(7,"fold",{kind="contribution"});runtime:reward(8,"fold",{kind="contribution"});runtime:reward(7,"group",{kind="groupReward"})
  runtime.engine.round={id="m2"};runtime:reward(7,"next",{kind="contribution"})
  assert(added.fold7==true and added.fold8==false and added.group7==false and added.next7==false)
 end)
 test("withdraw and rejoin creates a new damage-eligible life for the same account",function()
  local f=MatchSpec.fixture()
  local Catalog=require(game.ReplicatedStorage.FlyFightPaper.Shared.Catalog)
  local Flight=require(Server.FlightService)
  local catalog=Catalog.new(require(game.ReplicatedStorage.FlyFightPaper.Generated.Catalog))
  local planes=Instance.new("Folder");planes.Parent=game.ServerStorage
  local flight=setmetatable({catalog=catalog,template=game.ServerStorage.Assets.PaperPlane,planes=planes,records={["1"]={kills=0}},padReservations={}},Flight)
  local runtime=setmetatable({engine=f.m,profiles={view=function()return nil end}},Runtime)
  local player={UserId=1}
  local function newPilot()
   return {id="1",player=player,kind="human",name="Pilot",seat=1,home=CFrame.new(0,120,0),loadout=catalog:starterLoadout()}
  end
  local first=newPilot();flight:build(first);runtime:bind(first)
  assert(f.m:withdraw("1"));f:advance(1)
  local nextPilot=newPilot();flight:build(nextPilot);runtime:bind(nextPilot)
  assert(first.identity.lifeId~=nextPilot.identity.lifeId)
  f:join("target",true);f:event("weaponDamage","1","target")
  assert(f.m.round.participants["1"].damage==2 and not f.m.round.participants["1"].forfeited)
  -- The round's time runs out just as a plane respawns (nothing has ticked yet): no new life, no error.
  f.clock:advance(500)
  local late=newPilot();flight:build(late);runtime:bind(late)
  assert(late.identity==nil and f.m.phase~="ACTIVE")
  planes:Destroy()
 end)
 test("Timer results drain combat before reading the finalized result",function()
  local length=require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay).rounds.duration_seconds
  local f=MatchSpec.fixture();f:join("pilot",true);f:advance(length)
  assert(f.m.phase=="ENDING" and f.m.round.result==nil and f.m.round.endedAt==nil)
  -- Rounds never stop (Alan 2026-10-17): only a practice flight leaves; everyone else holds still, safe.
  local removed,held=0,nil
  local pilot,practice={id="pilot"},{id="practice",practice=true}
  local runtime=setmetatable({engine=f.m,finished=false,earningCursor=0,earnedTotals={},settledRows={},
   flight={active=true,records={{cause="weapon"}},pilots={pilot,practice},hold=function(_,on) held=on end,setSafe=function(self,on) self.safe=on end,remove=function(_,p,cause)
    assert(p==practice and cause=="round_end");removed+=1
   end},combat={enabled=true,shots={},totalFired=17,totalHits=3},bots={enabled=true}},Runtime)
  runtime:finish()
  assert(f.m.phase=="RESULTS" and f.m.round.result~=nil)
  assert(runtime.lastRound.seconds==length and runtime.lastRound.shots==17 and runtime.lastRound.hits==3)
  assert(runtime.finished and runtime.settled and removed==1 and held==true)
  assert(runtime.flight.active and runtime.flight.safe and not runtime.combat.enabled and not runtime.bots.enabled)
  runtime:finish();assert(removed==1)
 end)
 test("a failed player reward cannot hold the server in results",function()
  local f=MatchSpec.fixture();f:join("a");f:join("b");f:timer()
  local failed=true;local paid={};local p1={UserId=1};local p2={UserId=2}
  local profiles={entries={[p1]={account=1},[p2]={account=2}},service={producerCapture=function()return {status="ok",value={paper=1,xp=1}}end}}
  function profiles:playerForUserId(id)return id==1 and p1 or p2 end
  function profiles:enqueue(p,input,source)if p==p1 and failed then error("save unavailable")end;paid[source]=p.UserId;return true end
  local runtime=setmetatable({engine=f.m,profiles=profiles,earningCursor=0,earnedTotals={},finalRewards={},settledRows={}},Runtime)
  runtime:earnings();runtime:queueSettlement()
  assert(runtime.settled and runtime.rewardQueue.players[1] and paid[f.matchId..":stats:b"]==2)
  local rounds=require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay).rounds
  f:advance(rounds.results_seconds+rounds.break_seconds);assert(f.m.phase=="READY")
  -- Cleanup is allowed after the handoff, even while one player's retries remain.
  assert(f.m:acknowledgeSettlement(f.matchId,f.m.round.settlementId))
  assert(f.m:cleanup(f.matchId,{upstreamDrained=true,livesEnded=true,replayBarrier=true}))
  assert(f.m:startRound("FFA"))
  failed=false
  for _,item in pairs(runtime.rewardQueue.players[1].items)do item.nextTry=0 end
  runtime.rewardQueue:step();assert(next(runtime.rewardQueue.players)==nil)
 end)
 test("leaving mid-match saves the kills and deaths at once, and the match's end pays only the rest",function()
  local f=MatchSpec.fixture();f:join("a");f:join("b");f:join("victim",true)
  local total,sources={},{}
  local runtime=setmetatable({engine=f.m,earningCursor=0,earnedTotals={},finalRewards={},settledRows={}},Runtime)
  function runtime:reward(userId,source,input)
   if input.kind~="statistics" then return end
   assert(not sources[source]);sources[source]=true
   total[userId]=total[userId] or {matches=0,wins=0,eliminations=0,deaths=0}
   for k,n in input.deltas do assert(n>=0);total[userId][k]+=n end
  end
  local function fold(killer,victim) f:event("lifeEnded",killer,victim);f:newLife(victim) end
  fold("a","victim");fold("a","victim");fold("b","a")
  assert(f.m:withdraw("a"));runtime:saveLeaver("a")
  assert(total[1].eliminations==2 and total[1].deaths==1 and total[1].matches==0,"in the save before the match ends")
  runtime:saveLeaver("a");runtime:saveLeaver("victim");runtime:saveLeaver("nobody")
  assert(total[1].eliminations==2,"asked twice, paid once")
  -- Back into the same match, one more, out again: only the new one is added.
  assert(f.m:join({key="a",actorId=f:identity("a").actorId,controllerType="human",userId=1}));f:newLife("a")
  fold("a","victim");assert(f.m:withdraw("a"));runtime:saveLeaver("a")
  assert(total[1].eliminations==3 and total[1].deaths==1)
  f:timer();runtime:queueSettlement()
  assert(total[1].eliminations==3 and total[1].deaths==1 and total[1].matches==0 and total[2].eliminations==1 and total[2].matches==1)
 end)
 -- Bring friends, edge cases (Alan 2026-11-30, docs/decisions/2026-11-30-bring-friends.md).
 test("friends' 10% counts live: a friend who leaves halfway stops counting, and the leaver still gets theirs",function()
  local Economy=require(game.ReplicatedStorage.FlyFightPaper.Generated.Economy)
  local f=MatchSpec.fixture();f:join("a");f:join("b");f:join("c");f:join("victim",true)
  local bonuses,earned={},{}
  local runtime=setmetatable({engine=f.m,earningCursor=0,earnedTotals={},finalRewards={},settledRows={},
   friendPairs={["1:2"]=true,["2:1"]=true,["1:3"]=true,["3:1"]=true}},Runtime) -- a is friends with b and with c
  function runtime:reward(userId,source,input,_,accepted)
   if input.kind=="contribution" then earned[userId]=(earned[userId] or 0)+input.points
   elseif input.kind=="finalBonus" then bonuses[userId]=input.finalPaper;accepted({multipliers={paper=1,xp=1}}) end
  end
  function runtime:scorePopup() end
  f:event("lifeEnded","a","victim");f:newLife("victim");f:event("lifeEnded","c","victim");f:newLife("victim")
  runtime:earnings()
  local aBoth,cWith=earned[1],earned[3] -- a earned with 2 friends here; c with 1 (a)
  assert(f.m:withdraw("c"))
  f:event("lifeEnded","a","victim")
  runtime:earnings()
  local aOne=earned[1]-aBoth -- with only b left
  assert(aBoth>0 and aOne>0 and cWith>0)
  local rate=Economy.paper_per_point
  MatchSpec.near(runtime.friendPaper[f:identity("a").actorId],aBoth*rate*2+aOne*rate)
  f:timer();runtime:queueSettlement()
  local a=MatchSpec.row(f,"a")
  assert(bonuses[1]==a.finalPaper+math.floor((aBoth*rate*2+aOne*rate+a.finalPaper*1)*0.1+1e-9))
  assert(bonuses[3]==math.floor(cWith*rate*0.1+1e-9)) -- c left: no end bonus, but the live 10% is paid
  assert(runtime.friendCounts.a.count==2 and runtime.friendCounts.c.count==1 and runtime.friendCounts.b.count==1)
 end)
 test("the invite gift needs a real first match; an idle one waits and says so",function()
  local rows={}
  for i,qualified in {true,false} do
   rows[i]={controllerType="human",userId=i,key=tostring(i),actorId=tostring(i),present=true,qualified=qualified,kills=0,assists=0,deaths=0,
    damage=0,contribution=0,activeSeconds=0,targetPoints=0,zoneEvents=0,bestStreak=0,finalPaper=0,finalXP=0}
  end
  local gifts={}
  local runtime=setmetatable({engine={round={id="test",mode="FFA",result={participants=rows}}},settledRows={},finalRewards={},earnedTotals={}},Runtime)
  function runtime:profileOf() return {friends={invitedBy=99,gifted=false},lessons={}} end
  function runtime:reward(userId,_,input) if input.kind=="inviteGift" then gifts[userId]=true end end
  runtime:queueSettlement()
  assert(gifts[1] and not gifts[2] and runtime.giftWaiting["2"] and not runtime.giftWaiting["1"])
 end)
 test("first minutes count only first-time steps: 1-6 before any finished match, 7 and 8 after the first",function()
  local step=Runtime.firstMinutesStep
  assert(step(1,0)=="Joined" and step(5,0)=="First fold" and step(6,0)=="First match finished" and step(7,1)=="Second match finished" and step(8,1)=="Opened the welcome chest" and step(8,0)==step(8,1))
  assert(step(1,1)==nil and step(3,4)==nil and step(6,1)==nil and step(7,0)==nil and step(7,2)==nil and step(8,2)==nil and step(9,1)==nil and step(1,nil)==nil)
 end)
 return result
end
return Spec
