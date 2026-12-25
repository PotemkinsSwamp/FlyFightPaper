local Root=game.ReplicatedStorage.FlyFightPaper
local Server=game.ServerScriptService.FlyFightPaper
local Profile=require(Server.ProfileService)
local Runtime=require(Server.ProfileRuntime)
local Hangar=require(Server.HangarService)
local Schema=require(Root.Shared.ProfileSchema)
local Missions=require(Root.Shared.Missions)
local Commerce=require(Root.Shared.CommerceRules)
local Economy=require(Root.Shared.EconomyRules)
local EconomyConfig=require(Root.Generated.Economy)
local Catalog=require(Root.Shared.Catalog)
local Fake=require(script.Parent.Parent.fixtures.FakeProfiles)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
local DAY=86400
local function fixture(options)
 options=options or {}
 local f={now=20000*DAY+100,mono=100}
 f.catalog=Catalog.new(require(Root.Generated.Catalog),require(Root.Generated.Gameplay))
 local data=Schema.defaults(f.catalog)
 if options.setup then options.setup(data) end
 f.profile=Fake.new(data)
 f.service=Profile.new({catalog=f.catalog,mock=options.mock==true,policyInfo=function()return {ArePaidRandomItemsRestricted=false} end,unix=function()return f.now end,monotonic=function()return f.mono end})
 local attached=f.service:attach("user",f.profile,{connected=true,mapLoaded=true})
 assert(attached.status=="ok",attached.code)
 f.player={UserId=123,attributes={}}
 assert(f.service:chestPaperAllowed("user",f.player))
 function f.player:SetAttribute(key,value)self.attributes[key]=value end
 function f.player:GetAttribute(key)return self.attributes[key] end
 f.entry={player=f.player,account="user",loaded=true,lastSavedVersion=0}
 f.runtime=setmetatable({service=f.service,mock=options.mock==true,entries={[f.player]=f.entry}},Runtime)
 f.runtime:update(f.entry)
 function f:apply(input)
  local op=assert(self.service:prepare("user",input))
  local result=self.service:apply("user",op)
  self.runtime:update(self.entry)
  return result,op
 end
 function f:receipt(key,id)
  local offer=assert(Commerce.catalog(require(Root.Generated.Commerce))).byKey[key]
  return self:apply({kind="receipt",receiptId=id or "receipt/"..key,grant=Commerce.operation(assert(offer))})
 end
 function f:arrive(day)return self:apply({kind="dailyGift",day=day or math.floor(self.now/DAY),played=true})end
 function f:claim(day)return self:apply({kind="dailyGift",day=day or math.floor(self.now/DAY),claim=true})end
 function f:arriveAndClaim()
  assert(self:arrive().status=="ok")
  return self:claim()
 end
 function f:rejoin()
  assert(self.profile:EndSession());self.service:detach("user")
  self.profile=Fake.new(self.profile.LastSavedData)
  local joined=self.service:attach("user",self.profile,{connected=true,mapLoaded=true})
  assert(joined.status=="ok",joined.code);self.runtime:update(self.entry)
 end
 return f
end
function Spec.run()
 local result,test=Suite.new()
 -- Studio practice buys run only while the shop is off (live since 2026-12-09, Alan); then Roblox's test box takes them.
 local practiceTest=require(Root.Generated.Commerce).mode=="mock" and test or function() end
 test("emote Paper purchases are refused as Robux only without changing the save",function()
  local f=fixture({setup=function(data)data.paperMilli=999999*Economy.MILLI end})
  local before=Schema.canonical(f.profile.Data)
  local refused=f:apply({kind="emotePurchase",emoteID="Nap"})
  assert(refused.status=="error" and refused.code=="robux_only" and Schema.canonical(f.profile.Data)==before)
 end)
 test("worn emotes replicate separately and the paid list stays sorted across rejoin",function()
  local f=fixture({setup=function(data)data.emotes.owned={Nap=true,APlus=true} end}) -- owned through Robux
  local attrs=f.player.attributes
  assert(attrs.EmotesOwned=="APlus,Nap" and attrs.EmoteLeader=="ToyPilot" and attrs.EmoteRunnerUp=="GoodGame")
  local before=Schema.canonical(f.profile.Data)
  for id,reason in {Doodler="not_owned",missing="unknown"} do
   local refused=f:apply({kind="emoteWear",emoteID=id})
   assert(refused.status=="error" and refused.code==reason and Schema.canonical(f.profile.Data)==before)
  end
  local worn=f:apply({kind="emoteWear",emoteID="APlus"})
  assert(worn.status=="ok" and worn.value.type=="EmoteWorn" and attrs.EmoteLeader=="APlus" and attrs.EmoteRunnerUp=="GoodGame")
  assert(f:apply({kind="emoteWear",emoteID="Nap"}).status=="ok")
  assert(attrs.EmoteLeader=="APlus" and attrs.EmoteRunnerUp=="Nap")
  f:rejoin()
  assert(attrs.EmotesOwned=="APlus,Nap" and attrs.EmoteLeader=="APlus" and attrs.EmoteRunnerUp=="Nap")
 end)
 test("schema 8 migration adds shop defaults and preserves the entire old save without mutating it",function()
  local f=fixture();local old=assert(Schema.copy(f.profile.Data))
  old.schemaVersion=8;old.dailyGift=nil;old.starterPack=nil;old.firstBuys=nil;old.buysToday=nil;old.paperJarMilli=nil;old.playtime=nil
  old.seenAt=nil;old.tallyMarks=nil
  old.paperMilli=123456;old.receiptIds.old_receipt=true;old.extensions={keep="old data"}
  local before=Schema.canonical(old);local migrated=assert(Schema.migrate(old,f.catalog))
  local expected=assert(Schema.copy(old));expected.schemaVersion=Schema.VERSION
  expected.dailyGift={next=1,lastDay=-1,playedDay=-1,freeSaveDay=0,waiting={}};expected.seenAt=0;expected.tallyMarks=0;expected.starterPack={offeredAt=0,bought=false}
  expected.firstBuys={};expected.buysToday={day=-1,count=0};expected.paperJarMilli=0
  expected.playtime={day=-1,seconds=0,taken=0}
  assert(Schema.canonical(migrated)==Schema.canonical(expected) and Schema.canonical(old)==before)
  assert(not Schema.validate(old,f.catalog),"validation must not silently migrate")
 end)
 test("shop schema fields reject missing unknown malformed and out-of-range values",function()
  local f=fixture()
  local changes={
   function(p)p.dailyGift=nil end,function(p)p.dailyGift.next=0 end,function(p)p.dailyGift.next=30 end,
   function(p)p.dailyGift.next=1.5 end,function(p)p.dailyGift.lastDay=-2 end,function(p)p.dailyGift.lastDay=1.5 end,
   function(p)p.dailyGift.extra=true end,function(p)p.dailyGift.next="1" end,
   function(p)p.starterPack=nil end,function(p)p.starterPack.offeredAt=-1 end,function(p)p.starterPack.offeredAt=1.5 end,
   function(p)p.starterPack.bought=1 end,function(p)p.starterPack.extra=true end,
   function(p)p.firstBuys=nil end,function(p)p.firstBuys.paper_pack_1500=false end,
   function(p)p.firstBuys.paper_pack_999=true end,function(p)p.firstBuys.starter_pack=true end,
   function(p)p.buysToday=nil end,function(p)p.buysToday.day=-2 end,function(p)p.buysToday.day=1.5 end,
   function(p)p.buysToday.count=-1 end,function(p)p.buysToday.count=1.5 end,
   function(p)p.buysToday.count="1" end,function(p)p.buysToday.extra=true end}
  for _,change in ipairs(changes) do
   local p=assert(Schema.copy(f.profile.Data));change(p);assert(not Schema.validate(p,f.catalog))
  end
  local copy=assert(Schema.copy(f.profile.Data));copy.dailyGift.next=7;copy.firstBuys.paper_pack_40000=true
  assert(f.profile.Data.dailyGift.next==1 and not f.profile.Data.firstBuys.paper_pack_40000)
  assert(Schema.validate(copy,f.catalog))
 end)
 test("schema 9 migration adds an empty jar and preserves the old save without mutating it",function()
  local f=fixture();assert(f.profile.Data.paperJarMilli==0 and f.player.attributes.PaperJar==0)
  local old=assert(Schema.copy(f.profile.Data));old.schemaVersion=9;old.paperJarMilli=nil;old.playtime=nil
  old.dailyGift={next=1,lastDay=-1};old.seenAt=nil;old.tallyMarks=nil -- (as saved before schema 20)
  old.paperMilli=123456;old.firstBuys.paper_pack_1500=true;old.extensions={keep="old data"}
  local before=Schema.canonical(old);local expected=assert(Schema.copy(old))
  expected.schemaVersion=Schema.VERSION;expected.paperJarMilli=0
  expected.playtime={day=-1,seconds=0,taken=0}
  expected.dailyGift={next=1,lastDay=-1,playedDay=-1,freeSaveDay=0,waiting={}};expected.seenAt=0;expected.tallyMarks=0
  local migrated=assert(Schema.migrate(Schema.freeze(old),f.catalog))
  assert(Schema.canonical(migrated)==Schema.canonical(expected) and Schema.canonical(old)==before)
  assert(Schema.canonical(assert(Schema.migrate(migrated,f.catalog)))==Schema.canonical(migrated))
  assert(not Schema.validate(old,f.catalog))
 end)
 test("jar saves reject missing fractional negative over-cap and nonnumeric values",function()
  local f=fixture();local cap=EconomyConfig.paper_jar.cap_paper*Economy.MILLI
  for _,value in ipairs({-1,cap+1,1.5,"1000",false}) do
   local data=assert(Schema.copy(f.profile.Data));data.paperJarMilli=value
   assert(not Schema.validate(data,f.catalog) and not Schema.migrate(data,f.catalog))
   data.schemaVersion=9;assert(not Schema.migrate(data,f.catalog),"migration must not hide a corrupt jar")
  end
  local data=assert(Schema.copy(f.profile.Data));data.paperJarMilli=nil;assert(not Schema.validate(data,f.catalog))
  data.paperJarMilli=cap;assert(Schema.validate(data,f.catalog))
 end)
 test("contributions fill an extra quarter of actual credited Paper at 1x and 2x retaining milliunits",function()
  for _,multiplier in ipairs({1,2}) do
   local f=fixture({setup=function(p)p.boosts.paperSeconds=multiplier==2 and 900 or 0 end})
   local capture=f.service:producerCapture("user").value;assert(capture.paper==multiplier)
   local paid=f:apply({kind="contribution",points=101,multipliers=capture})
   local credited=18382*multiplier
   assert(paid.status=="ok" and paid.value.paperMilli==credited,paid.code)
   assert(f.profile.Data.paperMilli==credited and f.profile.Data.earnedPaperMilli==credited and f.profile.Data.purchasedPaperMilli==0)
   assert(f.profile.Data.paperJarMilli==math.floor(credited/4) and f.player.attributes.PaperJar==math.floor(credited/4000))
   f:rejoin();assert(f.profile.Data.paperJarMilli==math.floor(credited/4))
  end
 end)
 test("final bonuses fill from their own boosted credit and XP-only bonuses leave the jar alone",function()
  for _,multiplier in ipairs({1,2}) do
   local f=fixture()
   local paid=f:apply({kind="finalBonus",finalPaper=131,finalXP=3,multipliers={paper=multiplier,xp=1}})
   assert(paid.status=="ok" and f.profile.Data.paperMilli==131000*multiplier)
   assert(f.profile.Data.paperJarMilli==32750*multiplier)
   assert(f:apply({kind="finalBonus",finalPaper=0,finalXP=60,multipliers={paper=multiplier,xp=2}}).status=="ok")
   assert(f.profile.Data.paperJarMilli==32750*multiplier)
  end
 end)
 test("contributions and final bonuses cap the jar without capping normal Paper",function()
  local cap=EconomyConfig.paper_jar.cap_paper*Economy.MILLI;assert(cap==5000000 and EconomyConfig.paper_jar.share==0.25)
  for _,input in ipairs({{kind="contribution",points=100},{kind="finalBonus",finalPaper=90,finalXP=120}}) do
   local f=fixture({setup=function(p)p.paperJarMilli=cap-1 end});input.multipliers={paper=2,xp=1}
   local first=f:apply(input);assert(first.status=="ok" and f.profile.Data.paperJarMilli==cap)
   local second=f:apply(input);assert(second.status=="ok" and f.profile.Data.paperJarMilli==cap and f.player.attributes.PaperJar==5000)
   assert(f.profile.Data.paperMilli==first.value.paperMilli+second.value.paperMilli)
  end
 end)
 test("replayed match operation ids fill the jar only once",function()
  local f=fixture()
  for _,input in ipairs({{kind="contribution",points=100},{kind="finalBonus",finalPaper=90,finalXP=120}}) do
   input.multipliers={paper=2,xp=1};local paid,op=f:apply(input);assert(paid.status=="ok")
   local after=Schema.canonical(f.profile.Data);local replay=f.service:apply("user",op)
   assert(replay.status=="ok" and replay.value.paperMilli==paid.value.paperMilli and Schema.canonical(f.profile.Data)==after)
  end
  assert(f.profile.Data.paperJarMilli==54100)
 end)
 test("daily gifts packs starter Paper and direct purchased Paper never fill the jar",function()
  for _,kind in ipairs({"dailyGift","pack","starter","purchased"}) do
   local f=fixture({mock=true,setup=function(p)p.paperJarMilli=1234 end})
   local paid
   if kind=="dailyGift" then paid=f:arriveAndClaim()
   elseif kind=="pack" then paid=f:receipt("paper_pack_1500")
   elseif kind=="starter" then paid=f:receipt("starter_pack")
   else paid=f:apply({kind="purchasedPaper",wholePaper=100}) end
   assert(paid.status=="ok" and f.profile.Data.paperMilli>0 and f.profile.Data.paperJarMilli==1234)
  end
 end)
 test("breaking a jar buys only its whole Paper retains fractions and never takes a first-buy double",function()
  for _,fraction in ipairs({0,725}) do
   local f=fixture({setup=function(p)p.paperJarMilli=250000+fraction;p.paperMilli=5000;p.earnedPaperMilli=5000;p.boosts.permanentPaper=true end})
   local broken,op=f:receipt("paper_jar")
   assert(broken.status=="ok" and broken.value.type=="PaperJarBroken" and broken.value.paper==250,broken.code)
   assert(f.profile.Data.paperMilli==255000 and f.profile.Data.purchasedPaperMilli==250000 and f.profile.Data.earnedPaperMilli==5000)
   assert(f.profile.Data.paperJarMilli==fraction and f.player.attributes.PaperJar==0 and f.player.attributes.BuysToday==1)
   assert(next(f.profile.Data.firstBuys)==nil and f.profile.Data.receiptIds[Profile.receiptKey("receipt/paper_jar")])
   local after=Schema.canonical(f.profile.Data)
   assert(f.service:apply("user",op).value.paper==250 and Schema.canonical(f.profile.Data)==after)
   f:rejoin();assert(f.profile.Data.paperJarMilli==fraction)
   assert(f:apply({kind="contribution",points=100,multipliers={paper=1,xp=1}}).status=="ok")
   local filled=f.profile.Data.paperJarMilli
   assert(filled==fraction+4550 and f.player.attributes.PaperJar==math.floor(filled/1000))
   assert(f:receipt("paper_jar").value.type=="ReceiptAlreadyGranted" and f.profile.Data.paperJarMilli==filled)
   assert(f.player.attributes.BuysToday==1)
  end
 end)
 test("practice jars under 1,500 Paper refuse but real receipts grant what is there and record a buy",function()
  for _,fraction in ipairs({0,999}) do
   local f=fixture({mock=true,setup=function(p)p.paperJarMilli=fraction;p.paperMilli=Economy.MAX_SAFE_INTEGER end})
   local before=Schema.canonical(f.profile.Data)
   assert(f:apply({kind="paperJar"}).code=="jar_low" and Schema.canonical(f.profile.Data)==before)
   local paid=f:receipt("paper_jar");assert(paid.status=="ok" and paid.value.type=="PaperJarBroken" and paid.value.paper==0)
   assert(f.profile.Data.paperMilli==Economy.MAX_SAFE_INTEGER and f.profile.Data.purchasedPaperMilli==0 and f.profile.Data.paperJarMilli==fraction)
   assert(f.profile.Data.receiptIds[Profile.receiptKey("receipt/paper_jar")] and f.player.attributes.BuysToday==1)
   assert(f:receipt("paper_jar").value.type=="ReceiptAlreadyGranted" and f.player.attributes.BuysToday==1)
  end
 end)
 test("two queued receipts each honour the jar available when they apply including zero",function()
  local f=fixture({setup=function(p)p.paperJarMilli=123456 end})
  local grant=Commerce.operation(assert(Commerce.catalog(require(Root.Generated.Commerce))).byKey.paper_jar)
  local first=assert(f.service:prepare("user",{kind="receipt",receiptId="jar/1",grant=grant}))
  local second=assert(f.service:prepare("user",{kind="receipt",receiptId="jar/2",grant=grant}))
  assert(f.service:apply("user",first).value.paper==123 and f.service:apply("user",second).value.paper==0)
  assert(f.profile.Data.paperMilli==123000 and f.profile.Data.paperJarMilli==456 and f.profile.Data.buysToday.count==2)
  assert(f.profile.Data.receiptIds[Profile.receiptKey("jar/1")] and f.profile.Data.receiptIds[Profile.receiptKey("jar/2")])
 end)
 test("practice jar breaks count once and direct jar grants cannot reach real profiles",function()
  local f=fixture({mock=true,setup=function(p)p.paperJarMilli=3000000 end})
  local paid,op=f:apply({kind="paperJar"});assert(paid.status=="ok" and paid.value.paper==3000)
  assert(f.profile.Data.paperMilli==3000000 and f.profile.Data.paperJarMilli==0 and f.player.attributes.BuysToday==1)
  assert(f.profile.Data.receiptIds[Profile.receiptKey("mock:"..op.id)] and f.player.attributes.StarterPackEnds==0)
  local after=Schema.canonical(f.profile.Data);assert(f.service:apply("user",op).value.paper==3000 and Schema.canonical(f.profile.Data)==after)
  f=fixture({setup=function(p)p.paperJarMilli=3000000 end});after=Schema.canonical(f.profile.Data)
  assert(f:apply({kind="paperJar"}).code=="studio_only" and Schema.canonical(f.profile.Data)==after)
 end)
 test("failed match credits and jar grants roll back the jar money receipt and buy count together",function()
  for _,input in ipairs({{kind="contribution",points=100,multipliers={paper=1,xp=1}},
   {kind="finalBonus",finalPaper=90,finalXP=120,multipliers={paper=1,xp=1}},
   {kind="receipt",receiptId="jar/overflow",grant={kind="paperJar"}}}) do
   local f=fixture({setup=function(p)p.paperMilli=Economy.MAX_SAFE_INTEGER;p.paperJarMilli=1000 end})
   local before=Schema.canonical(f.profile.Data)
   assert(f:apply(input).code=="overflow" and Schema.canonical(f.profile.Data)==before)
  end
 end)
 test("jar receipts accept only the kind with no client amount pack key or boost",function()
  for _,grant in ipairs({{kind="paperJar",wholePaper=999},{kind="paperJar",packKey="paper_pack_1500"},
   {kind="paperJar",paperJarMilli=999999},{kind="paperJar",multipliers={paper=2,xp=1}}}) do
   local f=fixture({setup=function(p)p.paperJarMilli=1000 end});local before=Schema.canonical(f.profile.Data)
   assert(f:apply({kind="receipt",receiptId="bad/jar",grant=grant}).code=="invalid_receipt_grant")
   assert(Schema.canonical(f.profile.Data)==before)
  end
 end)
 test("daily gift claims pay once per UTC day and a repeated operation returns its original result",function()
  local f=fixture();local first,op=f:arriveAndClaim()
  assert(first.status=="ok" and first.value.type=="DailyGiftClaimed" and first.value.paper==100,first.code)
  local after=Schema.canonical(f.profile.Data)
  local retry=f.service:apply("user",op)
  assert(retry.status=="ok" and retry.value.paper==100 and Schema.canonical(f.profile.Data)==after)
  local again=f:claim()
  assert(again.status=="error" and again.code=="nothing_waiting" and f.profile.Data.paperMilli==100000)
  assert(f.profile.Data.dailyGift.next==2 and f.profile.Data.dailyGift.lastDay==20000)
  assert(f.profile.Data.paperMilli==100000 and f.profile.Data.earnedPaperMilli==100000 and f.profile.Data.purchasedPaperMilli==0)
  assert(f.player.attributes.DailyGiftNext==1 and not f.player.attributes.DailyGiftReady)
  assert(f.player.attributes.DailyGiftSecondsLeft==DAY-100 and f.player.attributes.BuysToday==0)
 end)
 test("three visits bank three rewards and claims pay the oldest saved row across a rejoin",function()
  local f=fixture()
  for row=1,3 do
   local arrived=f:arrive().value
   assert(arrived.type=="DailyGiftArrived" and arrived.day==row and arrived.waiting==row and arrived.missed==0)
   assert(f:arrive().value.waiting==row and f.profile.Data.paperMilli==0 and next(f.profile.Data.keptBoosts)==nil)
   f.now+=DAY
  end
  f:rejoin()
  local gift=f.profile.Data.dailyGift
  assert(table.concat(gift.waiting,",")=="1,2,3")
  for row=1,3 do
   local paid=f:claim().value
   assert(paid.day==row and paid.waiting==3-row and paid.type=="DailyGiftClaimed")
   if row==3 then assert(paid.resource=="xp" and paid.seconds==900)
   else assert(paid.paper==EconomyConfig.daily_gift.rewards[row].paper) end
   local after=f.profile.Data.dailyGift
   for _,key in {"next","lastDay","playedDay","freeSaveDay"} do assert(after[key]==gift[key]) end
  end
  assert(f.profile.Data.paperMilli==225000 and f.profile.Data.keptBoosts.xp_900==1 and f.profile.Data.boosts.xpSeconds==0 and f:claim().code=="nothing_waiting")
 end)
 test("only true alone can request a claim; invalid claims leave the gift in place",function()
  local f=fixture();f:arrive()
  local before=Schema.canonical(f.profile.Data)
  for _,fields in {{claim=false},{claim=1},{claim=true,played=true},{claim=true,choice="drop"},{claim=true,choice="save"}} do
   fields.kind="dailyGift";fields.day=20000
   assert(f:apply(fields).code=="invalid_operation" and Schema.canonical(f.profile.Data)==before)
  end
 end)
 test("the next UTC day is claimable at midnight and too many missed days drop the row back",function()
  local f=fixture();assert(f:arriveAndClaim().status=="ok")
  f.now=20001*DAY;f.runtime:update(f.entry)
  assert(f.player.attributes.DailyGiftReady and f.player.attributes.DailyGiftSecondsLeft==0 and f.player.attributes.DailyGiftNext==2)
  assert(f:arriveAndClaim().value.paper==125 and f.profile.Data.dailyGift.next==3)
  f.now+=20*DAY -- 19 missed: more than 7 can't be saved, so the row goes back (to day 1 without prestige)
  assert(f:arriveAndClaim().value.paper==100 and f.profile.Data.dailyGift.next==2)
  assert(next(f.profile.Data.keptBoosts)==nil)
 end)
 test("four consecutive weeks award each choice of chest once and the following day goes round from day 15",function()
  local f=fixture()
  local milestones={[7]="paper",[14]="sticker",[21]="blue_ribbon",[28]="golden_star"}
  for day=1,28 do
   local claimed=f:arriveAndClaim()
   assert(claimed.status=="ok" and claimed.value.chest==milestones[day],claimed.code)
   assert(f:claim().code=="nothing_waiting" and f.profile.Data.dailyGift.next==day+1)
   if milestones[day] then
    assert(f.profile.Data.chests.stock[milestones[day]]==1)
    f:rejoin()
   end
   f.now+=DAY
  end
  assert(f.profile.Data.paperMilli==4600000 and f.profile.Data.earnedPaperMilli==4600000)
  for _,kind in ipairs({"xp","paper"}) do for _,seconds in ipairs({900,1800,2700,3600}) do assert(f.profile.Data.keptBoosts[kind.."_"..seconds]==1) end end
  assert(next(f.profile.Data.receiptIds)==nil and f.player.attributes.BuysToday==0)
  assert(f:arriveAndClaim().value.paper==300 and f.profile.Data.dailyGift.next==16)
 end)
 test("daily Paper is earned Paper at a fixed amount despite active or permanent boosts",function()
  for _,permanent in ipairs({false,true}) do
   local f=fixture({setup=function(p)p.boosts.paperSeconds=900;p.boosts.permanentPaper=permanent end})
   assert(f:arriveAndClaim().status=="ok")
   assert(f.profile.Data.paperMilli==100000 and f.profile.Data.earnedPaperMilli==100000 and f.profile.Data.purchasedPaperMilli==0)
   assert(f.profile.Data.boosts.paperSeconds==900)
  end
 end)
 test("daily timed gifts are kept and permanent coverage gives earned Paper instead",function()
  local worth=math.floor(EconomyConfig.playtime.boost_covered_paper_per_hour*900/3600) -- the playtime map's rate
  for _,resource in ipairs({"xp","paper"}) do
   for _,permanent in ipairs({false,true}) do
    local field=resource=="xp" and "xpSeconds" or "paperSeconds"
    local flag=resource=="xp" and "permanentXP" or "permanentPaper"
    local f=fixture({setup=function(p)p.dailyGift.next=resource=="xp" and 3 or 6;p.boosts[field]=25;p.boosts[flag]=permanent end})
    local claimed=f:arriveAndClaim();assert(claimed.status=="ok",claimed.code)
    if permanent then
     assert(claimed.value.paper==worth and claimed.value.seconds==nil)
     assert(f.profile.Data.paperMilli==worth*1000 and f.profile.Data.earnedPaperMilli==worth*1000 and f.profile.Data.boosts[field]==25)
    else
     assert(claimed.value.resource==resource and claimed.value.seconds==900 and f.profile.Data.keptBoosts[resource.."_900"]==1)
     f.mono+=10;assert(f.service:liveBoostView("user").value.boosts[field]==15)
    end
    assert(f.profile.Data.purchasedPaperMilli==0 and f.player.attributes.BuysToday==0)
   end
  end
 end)
 test("invalid or earlier gift days cannot advance the row or the operation watermark",function()
  local f=fixture();assert(f:arriveAndClaim().status=="ok");local before=Schema.canonical(f.profile.Data)
  for _,day in ipairs({-1,1.5,"20001",19999}) do
   assert(f:arrive(day).status=="error" and f:claim(day).status=="error" and Schema.canonical(f.profile.Data)==before)
  end
 end)
 test("starter pack opens on first profile load and never restarts on another session",function()
  local f=fixture();local started=f.now;local ends=started+259200
  assert(f.profile.Data.starterPack.offeredAt==started and f.player.attributes.StarterPackEnds==ends)
  f.now+=DAY;f:rejoin()
  assert(f.profile.Data.starterPack.offeredAt==started and f.player.attributes.StarterPackEnds==ends)
  f.now=ends-1;f.runtime:update(f.entry);assert(f.player.attributes.StarterPackEnds==ends)
  f.now=ends;f.runtime:update(f.entry);assert(f.player.attributes.StarterPackEnds==0)
  f.now+=DAY;f:rejoin();assert(f.player.attributes.StarterPackEnds==0 and f.profile.Data.starterPack.offeredAt==started)
 end)
 test("starter pack is unavailable after any saved receipt permanent pass or starter purchase",function()
  for _,setup in ipairs({function(p)p.receiptIds.old=true end,function(p)p.boosts.permanentXP=true end,
   function(p)p.boosts.permanentPaper=true end,function(p)p.starterPack.bought=true end}) do
   local f=fixture({setup=setup});assert(f.player.attributes.StarterPackEnds==0)
  end
  local f=fixture();assert(f:receipt("xp_boost_15m").status=="ok" and f.player.attributes.StarterPackEnds==0)
 end)
 test("starter receipts atomically grant an upgrade token purchased Paper and XP time exactly once across sessions",function()
  local f=fixture();local first,op=f:receipt("starter_pack")
  assert(first.status=="ok" and first.value.type=="StarterPackGranted",first.code)
  assert(f.profile.Data.tokensBought==1 and not f.profile.Data.ownership.wings_1 and f.profile.Data.paperMilli==1500000 and f.profile.Data.purchasedPaperMilli==1500000)
  assert(f.profile.Data.earnedPaperMilli==0 and f.profile.Data.xpMilli==0 and f.profile.Data.keptBoosts.xp_3600==1)
  assert(f.profile.Data.starterPack.bought and f.profile.Data.chests.paidStock.paper==1 and f.profile.Data.chests.stock.paper==0)
  assert(f.player.attributes.StarterPackEnds==0 and f.player.attributes.BuysToday==1)
  assert(next(f.profile.Data.firstBuys)==nil,"bundle Paper is not a first-buy pack")
  local after=Schema.canonical(f.profile.Data)
  assert(f.service:apply("user",op).status=="ok" and Schema.canonical(f.profile.Data)==after)
  f:rejoin();local replay=f:receipt("starter_pack")
  assert(replay.status=="ok" and replay.value.type=="ReceiptAlreadyGranted")
  assert(f.profile.Data.paperMilli==1500000 and f.profile.Data.keptBoosts.xp_3600==1 and f.player.attributes.BuysToday==1)
 end)
 test("late starter receipts grant even after expiry a previous buy or a racing starter purchase",function()
  for _,reason in ipairs({"expired","previous","bought","permanent"}) do
   local f=fixture({setup=function(p)
    p.ownership.wings_1=true
    if reason=="previous" then p.receiptIds.old=true end
    if reason=="bought" then p.starterPack.bought=true end
    if reason=="permanent" then p.boosts.permanentXP=true;p.boosts.xpSeconds=25 end
   end})
   if reason=="expired" then f.now+=259200 end
   assert(Commerce.starterPackEnds(f.profile.Data,f.now)==0)
   assert(f:receipt("starter_pack").status=="ok")
   -- With 2x XP forever its hour pays 2,000 Paper (earned, not bought) and the old time stays dormant.
   local pass=reason=="permanent"
   assert(f.profile.Data.paperMilli==(pass and 3500000 or 1500000) and f.profile.Data.purchasedPaperMilli==1500000)
   assert(f.profile.Data.keptBoosts.xp_3600==(not pass and 1 or nil) and f.profile.Data.boosts.xpSeconds==(pass and 25 or 0))
  end
 end)
 test("first-buy Paper doubling is per pack at apply time and duplicate receipts never spend it again",function()
  local f=fixture()
  for _,amount in ipairs({1500,5000,7500,15000,40000}) do
   local key="paper_pack_"..amount;local before=f.profile.Data.paperMilli
   assert(f:receipt(key,"first/"..key).status=="ok")
   assert(f.profile.Data.firstBuys[key] and f.profile.Data.paperMilli==before+amount*2000)
   assert(f:receipt(key,"first/"..key).value.type=="ReceiptAlreadyGranted")
   assert(f.profile.Data.paperMilli==before+amount*2000)
   assert(f:receipt(key,"second/"..key).status=="ok" and f.profile.Data.paperMilli==before+amount*3000)
  end
  assert(f.profile.Data.earnedPaperMilli==0 and f.profile.Data.purchasedPaperMilli==f.profile.Data.paperMilli)
  assert(f.player.attributes.BuysToday==10)
  f:rejoin();local before=f.profile.Data.paperMilli
  assert(f:receipt("paper_pack_1500","third").status=="ok" and f.profile.Data.paperMilli==before+1500000)
 end)
 test("receipt pack keys cannot name unknown packs or mismatch their immutable amount",function()
  for _,grant in ipairs({{kind="purchasedPaper",wholePaper=1500,packKey="paper_pack_5000"},
   {kind="purchasedPaper",wholePaper=1500,packKey="paper_pack_999"},{kind="starterPack",wholePaper=1}}) do
   local f=fixture();local before=Schema.canonical(f.profile.Data)
   local refused=f:apply({kind="receipt",receiptId="bad",grant=grant})
   assert(refused.code=="invalid_receipt_grant" and Schema.canonical(f.profile.Data)==before)
  end
 end)
 test("two queued pack grants decide the first-buy bonus when each operation applies",function()
  local f=fixture();local grant=Commerce.operation(assert(Commerce.catalog(require(Root.Generated.Commerce))).byKey.paper_pack_1500)
  local first=assert(f.service:prepare("user",{kind="receipt",receiptId="queued/1",grant=grant}))
  local second=assert(f.service:prepare("user",{kind="receipt",receiptId="queued/2",grant=grant}))
  assert(not f.profile.Data.firstBuys.paper_pack_1500)
  assert(f.service:apply("user",first).status=="ok" and f.profile.Data.paperMilli==3000000)
  assert(f.service:apply("user",second).status=="ok" and f.profile.Data.paperMilli==4500000)
  assert(f.profile.Data.firstBuys.paper_pack_1500 and f.profile.Data.buysToday.count==2)
 end)
 test("failed grants roll back the entire bundle first-buy flag receipt count and boost preview",function()
  for _,kind in ipairs({"starterPack","purchasedPaper","dailyGift"}) do
   local f=fixture({setup=function(p)p.paperMilli=Economy.MAX_SAFE_INTEGER;p.dailyGift.waiting={1} end})
   local input=kind=="dailyGift" and {kind=kind,day=20000,claim=true} or {kind="receipt",receiptId="overflow",grant=kind=="starterPack" and {kind=kind} or {kind=kind,wholePaper=1500,packKey="paper_pack_1500"}}
   local before=Schema.canonical(f.profile.Data);local clock=f.service.sessions.user.clock
   assert(f:apply(input).status=="error" and Schema.canonical(f.profile.Data)==before)
   assert(f.service.sessions.user.clock==clock and clock.state.xpSeconds==0 and clock.revision==0)
  end
  local f=fixture({setup=function(p)p.dailyGift.waiting={3};p.keptBoosts.xp_900=Economy.MAX_SAFE_INTEGER end})
  local before=Schema.canonical(f.profile.Data)
  assert(f:claim().code=="overflow" and Schema.canonical(f.profile.Data)==before)
 end)
 test("buys today counts each receipt once resets at UTC midnight and does not block checkout",function()
  local f=fixture()
  for n=1,4 do assert(f:receipt("xp_boost_15m","buy/"..n).status=="ok" and f.player.attributes.BuysToday==n) end
  f.now=20001*DAY;f.runtime:update(f.entry);assert(f.player.attributes.BuysToday==0)
  assert(f:receipt("xp_boost_15m","buy/1").value.type=="ReceiptAlreadyGranted" and f.player.attributes.BuysToday==0)
  assert(f:receipt("xp_boost_15m","new_day").status=="ok")
  assert(f.profile.Data.buysToday.day==20001 and f.profile.Data.buysToday.count==1 and f.player.attributes.BuysToday==1)
 end)
 test("Player attributes follow claims buys passes first-buy keys and starter expiry",function()
  local f=fixture()
  assert(f.player.attributes.DailyGiftNext==1 and f.player.attributes.DailyGiftReady and f.player.attributes.DailyGiftSecondsLeft==0)
  assert(f.player.attributes.FirstBuysUsed=="" and f.player.attributes.BuysToday==0)
  assert(f:receipt("paper_pack_5000").status=="ok" and f:receipt("paper_pack_1500").status=="ok")
  assert(f.player.attributes.FirstBuysUsed=="paper_pack_1500,paper_pack_5000" and f.player.attributes.StarterPackEnds==0)
  local pass=fixture();assert(pass:apply({kind="passGrant",resource="xp"}).status=="ok" and pass.player.attributes.StarterPackEnds==0)
 end)
 test("practice grants use first-buy doubling count once and permanently close the starter offer",function()
  local f=fixture({mock=true});assert(f.service.mock,"run this suite in Studio")
  local first,op=f:apply({kind="purchasedPaper",wholePaper=1500,packKey="paper_pack_1500"})
  assert(first.status=="ok" and f.profile.Data.paperMilli==3000000 and f.player.attributes.BuysToday==1)
  assert(f.service:apply("user",op).status=="ok" and f.profile.Data.paperMilli==3000000 and f.profile.Data.buysToday.count==1)
  assert(f:apply({kind="purchasedPaper",wholePaper=1500,packKey="paper_pack_1500"}).status=="ok")
  assert(f.profile.Data.paperMilli==4500000 and f.player.attributes.BuysToday==2 and f.player.attributes.StarterPackEnds==0)
  f.now+=DAY;f:rejoin();assert(f.player.attributes.StarterPackEnds==0 and f.player.attributes.BuysToday==0)
  assert(f:apply({kind="boostIntent",resource="paper",action="duration",seconds=900}).status=="ok" and f.player.attributes.BuysToday==1)
 end)
 test("practice starter bundle is one buy and direct practice grants cannot reach real profiles",function()
  local f=fixture({mock=true});assert(f:apply({kind="starterPack"}).status=="ok")
  assert(f.profile.Data.paperMilli==1500000 and f.profile.Data.tokensBought==1 and f.profile.Data.keptBoosts.xp_3600==1)
  local before=Schema.canonical(f.profile.Data)
  assert(f:apply({kind="starterPack"}).code=="starter_pack_ended" and Schema.canonical(f.profile.Data)==before)
  f=fixture();before=Schema.canonical(f.profile.Data)
  for _,input in ipairs({{kind="starterPack"},{kind="purchasedPaper",wholePaper=1500,packKey="paper_pack_1500"},
   {kind="boostIntent",resource="xp",action="duration",seconds=900}}) do
   assert(f:apply(input).code=="studio_only" and Schema.canonical(f.profile.Data)==before)
  end
 end)
 test("Hangar gift answers use server time, ignore client reward data and report the result",function()
  local f=fixture();local inputs={}
  local profiles={view=function()return f.service:view("user").value end}
  function profiles:enqueue(_,input,_,callback)
   table.insert(inputs,assert(Schema.copy(input)));local saved=f:apply(input)
   callback(saved.status=="ok",saved.value or saved.code);return true
  end
  local hangar=Hangar.new({catalog=f.catalog},profiles,nil,{unix=function()return f.now end})
  hangar:handle(f.player,"claimDailyGift",{day=999999,paper=999999})
  assert(#inputs==0 and f.player.attributes.MenuMessage==nil)
  hangar:handle(f.player,"claimDailyGift","drop")
  assert(inputs[1].kind=="dailyGift" and inputs[1].day==20000 and inputs[1].choice=="drop" and inputs[1].played==true and inputs[1].paper==nil)
  assert(f.player.attributes.MenuMessage=="Your streak is safe.")
  local answers=f.player.attributes.MenuAnswer
  hangar:handle(f.player,"claimDailyGift","arrive")
  hangar:handle(f.player,"claimDailyGift","arrive")
  assert(f.player.attributes.MenuAnswer==answers and f.player.attributes.DailyGiftWaiting==1 and f.player.attributes.DailyGiftReady)
  hangar:handle(f.player,"claimDailyGift","claim")
  assert(inputs[4].choice==nil and inputs[4].played==true and inputs[5].claim==true and f.player.attributes.MenuMessage=="Gift claimed: +100 Paper.")
  hangar:handle(f.player,"claimDailyGift","claim")
  assert(f.player.attributes.MenuMessage=="Today's gift is already open. Back tomorrow!")
  f.now+=3*DAY;f:arrive() -- two missed days, one forgiven
  hangar:handle(f.player,"claimDailyGift","save")
  assert(f.player.attributes.MenuMessage=="Your gifts are waiting. Press Claim to open them.")
  assert(f:arrive().value.waiting==1 and f.profile.Data.paperMilli==100000)
  assert(f.profile.Data.dailyGift.freeSaveDay==20017 and f.profile.Data.dailyGift.next==3)
  hangar:handle(f.player,"claimDailyGift","claim")
  assert(f.player.attributes.MenuMessage=="Gift claimed: +125 Paper.")
 end)
 test("the gift's day follows the clock the player's device told, once a visit",function()
  local f=fixture()
  local profiles={view=function()return f.service:view("user").value end}
  function profiles:enqueue(_,input,_,callback)local saved=f:apply(input);callback(saved.status=="ok",saved.value or saved.code);return true end
  local hangar=Hangar.new({catalog=f.catalog},profiles,nil,{unix=function()return f.now end})
  hangar:handle(f.player,"dayOffset",0/0);hangar:handle(f.player,"dayOffset","5")
  assert(f.player.attributes.DayOffset==nil)
  hangar:handle(f.player,"dayOffset",-5*3600);hangar:handle(f.player,"dayOffset",14*3600)
  assert(f.player.attributes.DayOffset==-5*3600)
  f.now=20000*DAY+20*3600;hangar:handle(f.player,"claimDailyGift","arrive") -- 3 p.m. in New York
  f.now=20002*DAY+3600;hangar:handle(f.player,"claimDailyGift","arrive") -- 8 p.m. the next day, two UTC days on
  assert(f.profile.Data.dailyGift.lastDay==20001 and f.profile.Data.dailyGift.next==3 and #f.profile.Data.dailyGift.waiting==2)
 end)
 test("a paid streak save counts by the player's own day",function()
  local f=fixture({mock=true,setup=function(p)p.dailyGift={next=5,lastDay=19997,playedDay=19997,freeSaveDay=30000,waiting={}} end})
  f.now=20001*DAY+3600 -- 8 p.m. on day 20000 in New York: two days missed there (one forgiven), three by UTC
  local op=assert(f.service:prepare("user",{kind="streakSave",days=1}))
  local saved=f.service:apply("user",op,-5*3600)
  assert(saved.status=="ok" and f.profile.Data.dailyGift.lastDay==20000 and f.profile.Data.dailyGift.next==6,saved.code)
 end)
 test("Use starts one kept boost, Use all now a list of them, and bad names start nothing",function()
  local f=fixture({setup=function(p)p.keptBoosts={xp_900=2,paper_1800=1} end})
  local profiles={view=function()return f.service:view("user").value end}
  function profiles:enqueue(_,input,_,callback)local saved=f:apply(input);callback(saved.status=="ok",saved.value or saved.code);return true end
  local hangar=Hangar.new({catalog=f.catalog},profiles,nil,{unix=function()return f.now end})
  hangar:handle(f.player,"useBoost","xp_900")
  assert(f.profile.Data.boosts.xpSeconds==900 and f.player.attributes.MenuMessage=="2x XP is on! 15 min added.")
  for _,bad in ipairs({"xp_x",{},{"xp_900","nope"},table.create(21,"xp_900"),5}) do hangar:handle(f.player,"useBoost",bad) end
  assert(f.profile.Data.keptBoosts.xp_900==1 and f.profile.Data.boosts.xpSeconds==900)
  hangar:handle(f.player,"useBoost",{"xp_900","paper_1800"})
  assert(f.profile.Data.boosts.xpSeconds==1800 and f.profile.Data.boosts.paperSeconds==1800 and next(f.profile.Data.keptBoosts)==nil)
  assert(f.player.attributes.MenuMessage=="Your 2 boosts are on!")
  hangar:handle(f.player,"useBoost","xp_900")
  assert(f.player.attributes.MenuMessage=="That boost is already used." and f.profile.Data.boosts.xpSeconds==1800)
 end)
 test("one remote Claim totals only its 60 saved rewards and reports once after every answer",function()
  local f=fixture({setup=function(p)
   p.dailyGift.waiting=table.create(53,1)
   for _,row in {2,3,3,6,6,7,7} do table.insert(p.dailyGift.waiting,row) end
  end})
  local jobs={}
  local profiles={view=function()return f.service:view("user").value end}
  function profiles:enqueue(_,input,_,callback)
   table.insert(jobs,{input=input,answer=callback})
   return true
  end
  local hangar=Hangar.new({catalog=f.catalog},profiles,nil,{unix=function()return f.now end})
  local function run(job)
   local saved=f:apply(job.input)
   job.answer(saved.status=="ok",saved.value or saved.code)
  end
  hangar:handle(f.player,"claimDailyGift","claim")
  hangar:handle(f.player,"claimDailyGift","claim")
  assert(#jobs==1 and jobs[1].input.played)
  run(jobs[1])
  assert(#jobs==61 and #f.profile.Data.dailyGift.waiting==61)
  for i=2,61 do
   assert(hangar.answers==nil and jobs[i].input.claim==true)
   run(jobs[i])
  end
  assert(hangar.answers==1 and f.player.attributes.MenuMessage=="Gifts claimed: +5425 Paper, 30 minutes of 2x XP, 30 minutes of 2x Paper, 2 x Paper chest.")
  assert(f.player.attributes.DailyGiftWaiting==1 and f.profile.Data.chests.stock.paper==2)
  hangar:handle(f.player,"claimDailyGift","claim")
  run(jobs[62]);run(jobs[63])
  assert(hangar.answers==2 and f.player.attributes.MenuMessage=="Gift claimed: +100 Paper.")
 end)
 test("a deferred arrival cannot claim from a different profile",function()
  local f=fixture()
  local current=f
  local profiles={view=function()return current.service:view("user").value end}
  local arrival
  function profiles:enqueue(_,input,_,callback)
   assert(input.played and not arrival)
   local saved=f:apply(input)
   arrival=function()callback(true,saved.value)end
   return true
  end
  local hangar=Hangar.new({catalog=f.catalog},profiles,nil,{unix=function()return f.now end})
  hangar:handle(f.player,"claimDailyGift","claim")
  current=fixture()
  current:arrive()
  arrival()
  assert(f.player.attributes.MenuMessage=="Saving is busy. Try again shortly." and not hangar.giftClaims[f.player])
  assert(f.profile.Data.paperMilli==0 and current.profile.Data.paperMilli==0)
 end)
 test("older gifts remain claimable with a streak question open",function()
  local f=fixture()
  f:arrive()
  f.now+=3*DAY
  local question=f:arrive().value
  assert(question.missed==1 and question.waiting==1)
  local paid=f:claim().value
  assert(paid.day==1 and paid.paper==100 and paid.missed==1 and paid.waiting==0)
  assert(f:arrive().value.missed==1 and f.profile.Data.dailyGift.next==2)
 end)
 test("Hangar accepts only mission slots and reports the saved result and swap shortfall",function()
  local f=fixture()
  assert(f.service:view("user",true).status=="ok")
  local submissions,refreshes=0,0
  local profiles={view=function()return f.service:view("user").value end}
  function profiles:enqueue(_,input,_,callback)
   submissions+=1
   local saved=f:apply(input)
   local ok=saved.status=="ok"
   callback(ok,ok and saved.value or saved.code,not ok and saved.value or nil)
   return true
  end
  local hangar=Hangar.new({catalog=f.catalog},profiles,nil)
  function hangar.onAnswer(who) assert(who==f.player);refreshes+=1 end
  for _,bad in {true,{list="daily",index=1,price=0},{list="yearly",index=1},{list="weekly",index=2.5},{list="fixed",index=2}} do
   hangar:handle(f.player,"missionSwap",bad)
  end
  assert(submissions==0 and refreshes==0)
  hangar:handle(f.player,"missionClaim",{list="daily",index=2})
  assert(f.player.attributes.MenuMessage=="Not finished yet.")
  local mission=f.profile.Data.missions.daily[2];mission.progress=Missions.goal(mission)
  hangar:handle(f.player,"missionClaim",{list="daily",index=2})
  assert(f.player.attributes.MenuMessage=="Claimed: +200 Paper, +250 XP")
  f.profile.Data.paperMilli=0
  hangar:handle(f.player,"missionSwap",{list="daily",index=1})
  assert(f.player.attributes.MenuMessage=="Mission swapped.")
  hangar:handle(f.player,"missionSwap",{list="daily",index=1})
  assert(f.player.attributes.MenuMessage=="Need 150 more Paper to swap." and submissions==4 and refreshes==4)
  -- Claim all: every finished goal that pays at once, in one message; the sticker weekly keeps its own Claim!
  local data=f.profile.Data.missions
  for _,each in {data.daily[1],data.daily[3],data.weekly[1],data.weekly[2]} do each.progress=Missions.goal(each) end
  local before=submissions
  hangar:handle(f.player,"missionClaimAll",{list="daily",index=1})
  assert(submissions==before)
  hangar:handle(f.player,"missionClaimAll")
  assert(f.player.attributes.MenuMessage=="Claimed: +1400 Paper, +550 XP" and submissions==before+3,f.player.attributes.MenuMessage)
  data=f.profile.Data.missions
  assert(data.daily[1].claimed and data.daily[3].claimed and data.weekly[1].claimed and not data.weekly[2].claimed)
  hangar:handle(f.player,"missionClaimAll")
  assert(submissions==before+3)
 end)
 test("Hangar blocks unavailable starter prompts without asking commerce",function()
  local f=fixture();local calls=0
  local profiles={view=function()return f.service:view("user").value end}
  local commerce={prompt=function()calls+=1;return true end}
  local hangar=Hangar.new({catalog=f.catalog},profiles,commerce,{unix=function()return f.now end})
  hangar:handle(f.player,"buyProduct","starter_pack");assert(calls==1)
  f.now+=259200;hangar:handle(f.player,"buyProduct","starter_pack")
  assert(calls==1 and f.player.attributes.MenuMessage=="The starter pack has ended.")
 end)
 test("Hangar refuses empty jars before prompting and reports a racing commerce refusal",function()
  local f=fixture();local calls=0
  local profiles={view=function()return f.service:view("user").value end}
  local commerce={prompt=function()calls+=1;return false,"jar_low" end}
  local hangar=Hangar.new({catalog=f.catalog},profiles,commerce)
  for _,amount in ipairs({0,999,1499999}) do
   f.profile.Data.paperJarMilli=amount;hangar:handle(f.player,"buyProduct","paper_jar")
   assert(calls==0 and f.player.attributes.MenuMessage=="Your Paper jar breaks at 1,500 Paper. Play a match to fill it.")
  end
  f.profile.Data.paperJarMilli=3000000;hangar:handle(f.player,"buyProduct","paper_jar")
  assert(calls==1 and f.player.attributes.MenuMessage=="Your Paper jar breaks at 1,500 Paper. Play a match to fill it.")
 end)
 practiceTest("Hangar practice jars refuse empty and racing buys and enqueue only the jar kind",function()
  local f=fixture({mock=true});local inputs={};local race=false
  local profiles={mock=true,view=function()return f.service:view("user").value end}
  function profiles:enqueue(_,input,_,callback)
   table.insert(inputs,assert(Schema.copy(input)))
   if race then f.profile.Data.paperJarMilli=1499999 end
   local saved=f:apply(input);callback(saved.status=="ok",saved.value or saved.code);return true
  end
  local hangar=Hangar.new({catalog=f.catalog},profiles)
  for _,amount in ipairs({0,999,1499999}) do
   f.profile.Data.paperJarMilli=amount;hangar:handle(f.player,"mockProduct","paper_jar")
   assert(#inputs==0 and f.player.attributes.MenuMessage=="Your Paper jar breaks at 1,500 Paper. Play a match to fill it.")
  end
  f.profile.Data.paperJarMilli=3000000;hangar:handle(f.player,"mockProduct","paper_jar")
  assert(#inputs==1 and Schema.canonical(inputs[1])==Schema.canonical({kind="paperJar"}))
  assert(f.profile.Data.paperMilli==3000000 and f.profile.Data.paperJarMilli==0 and f.player.attributes.BuysToday==1)
  assert(f.player.attributes.MenuMessage=="Development simulation complete. No real purchase.")
  race=true;f.profile.Data.paperJarMilli=3000000;hangar:handle(f.player,"mockProduct","paper_jar")
  assert(#inputs==2 and f.profile.Data.paperMilli==3000000 and f.profile.Data.paperJarMilli==1499999 and f.player.attributes.BuysToday==1)
  assert(f.player.attributes.MenuMessage=="Your Paper jar breaks at 1,500 Paper. Play a match to fill it.")
 end)
 return result
end
return Spec
