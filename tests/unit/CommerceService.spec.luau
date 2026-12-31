local Root=game.ReplicatedStorage.FlyFightPaper
local Server=game.ServerScriptService.FlyFightPaper
local Commerce=require(Server.CommerceService)
local Profile=require(Server.ProfileService)
local Hangar=require(Server.HangarService)
local Rules=require(Root.Shared.CommerceRules)
local Schema=require(Root.Shared.ProfileSchema)
local EconomyConfig=require(Root.Generated.Economy)
local Catalog=require(Root.Shared.Catalog)
local Fake=require(script.Parent.Parent.fixtures.FakeProfiles)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
local Decisions=Enum.ProductPurchaseDecision
local function liveConfig()
 local config=assert(Schema.copy(require(Root.Generated.Commerce)))
 config.mode="live";config.live_sales_authorized=true
 for i,offer in ipairs(config.products) do
  offer.roblox_product_id=10000+i;offer.approved_robux_price=10+i;offer.enabled=true
 end
 return config
end
local function signal()
 local s={listeners={},connections=0}
 function s:Connect(fn)
  self.connections+=1;table.insert(self.listeners,fn)
  return {Disconnect=function()end}
 end
 function s:Fire(a,b,c) for _,fn in ipairs(self.listeners) do fn(a,b,c) end end
 return s
end
local function fixture(options)
 options=options or {}
 local f={time=0,unix=20000*86400+100,waits=0,inputs={},sources={},outcomes={},saveTimes={},unloaded=options.unloaded==true}
 f.catalog=Catalog.new(require(Root.Generated.Catalog),require(Root.Generated.Gameplay))
 local data=options.data or Schema.defaults(f.catalog)
 f.profile=Fake.new(data)
 f.players={PlayerAdded=signal(),list={}}
 f.player={UserId=123,DisplayName="Alex",Parent=f.players,attributes={}}
 function f.player:SetAttribute(key,value)self.attributes[key]=value end
 function f.player:GetAttribute(key)return self.attributes[key] end
 function f.players:GetPlayers()return self.list end
 function f.players:GetPlayerByUserId(id)
  if id==f.player.UserId and f.player.Parent==self then return f.player end
 end
 f.marketplace={calls={},owned=options.owned or {},trying={},PromptGamePassPurchaseFinished=signal(),PromptProductPurchaseFinished=signal()}
 function f.marketplace:GetPassOwnershipAsync(player,id)
  table.insert(self.calls,{kind="owns",player=player,id=id})
  if self.ownershipError then error("fake ownership failure") end
  return {Owned=self.owned[id]==true,Active=self.owned[id]==true or self.trying[id]==true}
 end
 function f.marketplace:PromptProductPurchase(player,id)
  table.insert(self.calls,{kind="product",player=player,id=id})
  if self.promptError then error("fake prompt failure") end
 end
 function f.marketplace:PromptGamePassPurchase(player,id)
  table.insert(self.calls,{kind="pass",player=player,id=id})
  if self.promptError then error("fake prompt failure") end
 end
 f.service=Profile.new({catalog=f.catalog,policyInfo=function()return {ArePaidRandomItemsRestricted=options.restricted==true} end,monotonic=function()return f.time end,unix=function()return f.unix end})
 assert(f.service:attach("user",f.profile,{connected=true,mapLoaded=false}).status=="ok")
 local entry={profile=f.profile,account="user"}
 f.profiles={catalog=f.catalog,service=f.service,entries={[f.player]=entry},store=Fake.store()}
 function f.profiles:view(player)
  if f.unloaded or player~=f.player or self.entries[player]~=entry then return nil end
  local view=f.service:view("user")
  return view.status=="ok" and view.value or nil
 end
 function f.profiles:enqueue(player,input,source,callback)
  assert(player==f.player)
  if f.queueFull then return false end
  table.insert(f.inputs,assert(Schema.copy(input)));f.sources[#f.inputs]=source or false
  local function apply()
   local op=assert(f.service:prepare("user",input));local result=f.service:apply("user",op)
   table.insert(f.outcomes,result)
   local ok=result.status=="ok"
   if ok and input.kind=="doubleLock" then ok=f.profile:Save() end
   if callback and not f.dropCallback then callback(ok,result.value or result.code) end
  end
  if f.deferGrant then f.pending=apply else apply() end
  return true
 end
 local save=f.profile.Save
 function f.profile:Save()
  table.insert(f.saveTimes,f.time)
  return save(self)
 end
 f.config=options.config or liveConfig()
 f.looks={}
 f.deps={later=function(_,look)table.insert(f.looks,look)end,marketplace=f.marketplace,players=f.players,config=f.config,timeoutSeconds=options.timeoutSeconds or 3,
  unix=function()return f.unix end,now=function()return f.time end,wait=function(seconds)
   f.time+=seconds;f.waits+=1
   if f.onWait then f.onWait() end
  end}
 if options.existing then f.players.list={f.player} end
 f.commerce=Commerce.new(f.profiles,f.deps)
 f.players.list={f.player}
 function f:offer(key)return assert(self.commerce.catalog.byKey[key])end
 function f:receipt(key,id)
  return {ProductId=self:offer(key).productID,PlayerId=self.player.UserId,PurchaseId=id or "receipt/"..key}
 end
 return f
end
function Spec.run()
 local result,test=Suite.new()
 test("real mock config binds nothing and every public Roblox method refuses without marketplace calls",function()
  local mock=assert(Schema.copy(require(Root.Generated.Commerce)));mock.mode="mock";mock.live_sales_authorized=false
  local f=fixture({config=mock})
  assert(f.commerce.live==false and f.marketplace.ProcessReceipt==nil)
  assert(f.marketplace.PromptGamePassPurchaseFinished.connections==0 and f.players.PlayerAdded.connections==0)
  local ok,why=f.commerce:prompt(f.player,"paper_pack_1500");assert(not ok and why=="off")
  ok,why=f.commerce:checkPasses(f.player);assert(not ok and why=="off")
  assert(f.commerce:processReceipt({})==Decisions.NotProcessedYet)
  assert(#f.marketplace.calls==0 and #f.inputs==0 and f.waits==0)
 end)
 test("invalid or partially authorized configs stay off without reading the marketplace dependency",function()
  local configs={liveConfig(),liveConfig(),liveConfig()}
  configs[1].mode="mock";configs[2].live_sales_authorized=false;configs[3].products[1].amount=1
  for _,config in ipairs(configs) do
   local marketplace=setmetatable({},{__index=function()error("off adapter touched marketplace")end,
    __newindex=function()error("off adapter bound marketplace")end})
   local service=Commerce.new({}, {config=config,marketplace=marketplace,players={}})
   assert(service.live==false and not service:prompt({},"paper_pack_1500") and not service:checkPasses({}))
   assert(service:processReceipt({})==Decisions.NotProcessedYet)
  end
 end)
 test("live adapter binds its receipt callback and both purchase and player signals",function()
  local f=fixture()
  assert(f.commerce.live and type(f.marketplace.ProcessReceipt)=="function")
  assert(f.marketplace.PromptGamePassPurchaseFinished.connections==1 and f.players.PlayerAdded.connections==1)
  assert(f.marketplace.ProcessReceipt(f:receipt("paper_pack_1500"))==Decisions.PurchaseGranted)
 end)
 test("live catalogs naming unknown parts stay off before touching marketplace even for disabled offers",function()
  local catalog=Catalog.new(require(Root.Generated.Catalog),require(Root.Generated.Gameplay))
  for _,mapped in ipairs({true,false}) do
   local config=liveConfig();local part=config.products[16]
   part.key="part_missing_part";part.catalog_id="missing_part"
   if not mapped then
    part.enabled=false;part.roblox_product_id=require(Root.Generated.JSONTypes).Null
    part.approved_robux_price=require(Root.Generated.JSONTypes).Null;part.skip_product_ids=nil
   end
   assert(Rules.catalog(config),"missing catalog part must reach server validation")
   local marketplace=setmetatable({},{__index=function()error("off adapter touched marketplace")end,
    __newindex=function()error("off adapter bound marketplace")end})
   local service=Commerce.new({catalog=catalog},{config=config,marketplace=marketplace,players={}})
   assert(service.live==false and not service:prompt({},part.key) and not service:checkPasses({}))
   assert(service:processReceipt({})==Decisions.NotProcessedYet)
  end
 end)
 test("live part catalogs require a server catalog and accept the injected catalog fallback",function()
  local config=liveConfig()
  local off=Commerce.new({}, {config=config,marketplace={},players={}})
  assert(off.live==false)
  local f=fixture();f.profiles.catalog=nil;f.deps.catalog=f.catalog;f.players.list={}
  assert(Commerce.new(f.profiles,f.deps).live==true)
 end)
 test("Paper receipts grant once under different operation ids and save their receipt and balance together",function()
  local f=fixture();local info=f:receipt("paper_pack_1500");local key=Profile.receiptKey(info.PurchaseId)
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  assert(f.profile.Data.paperMilli==3000000 and f.profile.Data.purchasedPaperMilli==3000000 and f.profile.Data.earnedPaperMilli==0)
  assert(f.profile.LastSavedData.receiptIds[key] and f.profile.LastSavedData.paperMilli==3000000)
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  assert(f.profile.Data.paperMilli==3000000 and f.profile.Data.purchasedPaperMilli==3000000 and #f.inputs==2)
  assert(f.outcomes[1].value.operationID~=f.outcomes[2].value.operationID and f.outcomes[2].value.type=="ReceiptAlreadyGranted")
  assert(f.sources[1]==false and f.sources[2]==false,"source dedupe would suppress a replay's callback")
 end)
 test("nothing bought with Robux can reach the owner's test account",function()
  local f=fixture();local entry=f.profiles.entries[f.player];entry.real={}
  local ok,why=f.commerce:prompt(f.player,"paper_pack_1500");assert(not ok and why=="test_account" and #f.marketplace.calls==0)
  assert(f.commerce:processReceipt(f:receipt("paper_pack_1500"))==Decisions.NotProcessedYet)
  assert(not f.commerce:checkPasses(f.player) and #f.inputs==0)
  entry.real=nil;assert(f.commerce:processReceipt(f:receipt("paper_pack_1500"))==Decisions.PurchaseGranted)
 end)
 test("failed save remains pending and redelivery saves without granting Paper twice",function()
  local f=fixture({timeoutSeconds=4.5});f.profile.failSave=true
  local info=f:receipt("paper_pack_5000");local key=Profile.receiptKey(info.PurchaseId)
  assert(f.commerce:processReceipt(info)==Decisions.NotProcessedYet)
  assert(f.profile.Data.paperMilli==10000000 and f.profile.Data.receiptIds[key] and not f.profile.LastSavedData.receiptIds[key])
  assert(#f.saveTimes>=2 and #f.saveTimes<=3)
  for i=2,#f.saveTimes do assert(f.saveTimes[i]-f.saveTimes[i-1]>=2) end
  f.profile.failSave=false
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  assert(f.profile.Data.paperMilli==10000000 and f.profile.LastSavedData.paperMilli==10000000 and f.profile.LastSavedData.receiptIds[key])
 end)
 test("match double saves before prompting and a receipt in a new server pays locked amounts once",function()
  local f=fixture();local hangar=Hangar.new({catalog=f.catalog},f.profiles,f.commerce)
  f.profile.Data.paperJarMilli=123456
  function f.marketplace:PromptProductPurchase(player,id)
   local lock=f.profile.LastSavedData.doubleLocks.match_double_49
   assert(lock and lock.matchId=="m1" and lock.paper==500 and lock.xp==900,"prompt ran before the lock saved")
   table.insert(self.calls,{kind="product",player=player,id=id})
  end
  local match={matchId="m1",paper=500,xp=900};hangar:doubleMatch(f.player,match)
  local lock=f.profile.LastSavedData.doubleLocks.match_double_49;local call=f.marketplace.calls[1]
  assert(lock.matchId=="m1" and lock.paper==500 and lock.xp==900)
  assert(#f.marketplace.calls==1 and call.kind=="product" and call.id==f:offer("match_double_49").productID and #f.inputs==1)
  assert(f.inputs[1].kind=="doubleLock" and f.profile.Data.paperMilli==0 and f.profile.Data.xpMilli==0)
  assert(f.profile.Data.buysToday.count==0 and next(f.profile.Data.receiptIds)==nil)
  assert(f.player:GetAttribute("MatchDoubled")==nil)
  match.paper=999;match.xp=999
  assert(f.profile:EndSession());f.service:detach("user");f.player.Parent=nil
  f=fixture({data=f.profile.LastSavedData});hangar=Hangar.new({catalog=f.catalog},f.profiles,f.commerce)
  assert(#f.marketplace.calls==0 and f.player:GetAttribute("MatchDoubled")==nil)
  local info=f:receipt("match_double_49","double/locked")
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  assert(Schema.canonical(f.inputs[1].grant)==Schema.canonical({kind="matchDouble",key="match_double_49"}))
  local saved=f.profile.LastSavedData
  assert(saved.paperMilli==500000 and saved.purchasedPaperMilli==500000 and saved.xpMilli==900000)
  assert(saved.earnedPaperMilli==0 and saved.paperJarMilli==123456 and saved.buysToday.count==1)
  assert(f.player:GetAttribute("MatchDoubled")=="m1" and saved.doubleLocks.match_double_49==nil)
  f.player:SetAttribute("MatchDoubled","newer-match")
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted and f.outcomes[2].value.type=="ReceiptAlreadyGranted")
  assert(f.profile.LastSavedData.paperMilli==500000 and f.profile.LastSavedData.xpMilli==900000 and f.profile.LastSavedData.buysToday.count==1)
  assert(f.player:GetAttribute("MatchDoubled")=="newer-match","receipt replay reset the player's match")
  f.player:SetAttribute("MatchDoubled","m1")
  hangar:doubleMatch(f.player,{matchId="m1",paper=500,xp=900})
  assert(#f.marketplace.calls==0 and f.player:GetAttribute("MenuMessage")=="You already doubled this match.")
  local xp=math.round(490*EconomyConfig.xp_per_point/EconomyConfig.paper_per_point)
  assert(f.commerce:processReceipt(f:receipt("match_double_49","double/another-server"))==Decisions.PurchaseGranted)
  assert(Schema.canonical(f.inputs[3].grant)==Schema.canonical({kind="matchDouble",key="match_double_49"}))
  assert(f.outcomes[3].value.paper==490 and f.outcomes[3].value.xp==xp and f.outcomes[3].value.matchId==nil)
  assert(f.profile.LastSavedData.paperMilli==990000 and f.profile.LastSavedData.xpMilli==(900+xp)*1000)
  assert(f.profile.LastSavedData.buysToday.count==2 and f.profile.LastSavedData.paperJarMilli==123456)
  assert(f.player:GetAttribute("MatchDoubled")=="m1")
 end)
 test("a different match double receipt pays its fallback and preserves the pending lock",function()
  local f=fixture();local hangar=Hangar.new({catalog=f.catalog},f.profiles,f.commerce)
  hangar:doubleMatch(f.player,{matchId="m1",paper=500,xp=900})
  local lock=Schema.canonical(f.profile.Data.doubleLocks.match_double_49)
  local xp=math.round(990*EconomyConfig.xp_per_point/EconomyConfig.paper_per_point)
  assert(f.commerce:processReceipt(f:receipt("match_double_99"))==Decisions.PurchaseGranted)
  assert(f.inputs[2].grant.key=="match_double_99" and f.outcomes[2].value.paper==990 and f.outcomes[2].value.xp==xp)
  assert(f.profile.LastSavedData.paperMilli==990000 and f.profile.LastSavedData.xpMilli==xp*1000)
  assert(Schema.canonical(f.profile.LastSavedData.doubleLocks.match_double_49)==lock and f.player:GetAttribute("MatchDoubled")==nil)
  assert(f.commerce:processReceipt(f:receipt("match_double_49"))==Decisions.PurchaseGranted)
  assert(f.profile.LastSavedData.paperMilli==1490000 and f.profile.LastSavedData.xpMilli==(xp+900)*1000)
  assert(f.profile.LastSavedData.doubleLocks.match_double_49==nil and f.player:GetAttribute("MatchDoubled")=="m1")
 end)
 test("cancelled match double checkout can prompt again and a refused receipt keeps its lock",function()
  local f=fixture();local hangar=Hangar.new({catalog=f.catalog},f.profiles,f.commerce)
  local match={matchId="m1",paper=500,xp=900}
  hangar:doubleMatch(f.player,match);hangar:doubleMatch(f.player,match)
  assert(#f.marketplace.calls==2 and #f.inputs==2 and f.player:GetAttribute("MatchDoubled")==nil)
  local lock=Schema.canonical(f.profile.Data.doubleLocks.match_double_49);f.queueFull=true
  assert(f.commerce:processReceipt(f:receipt("match_double_49"))==Decisions.NotProcessedYet)
  assert(Schema.canonical(f.profile.Data.doubleLocks.match_double_49)==lock and f.player:GetAttribute("MatchDoubled")==nil)
  f.queueFull=false;f.marketplace.promptError=true;hangar:doubleMatch(f.player,match)
  assert(f.player:GetAttribute("MenuMessage")=="Shop is closed for now." and Schema.canonical(f.profile.Data.doubleLocks.match_double_49)==lock)
  assert(#f.inputs==3)
 end)
 test("live double checkout waits for the lock callback and never prompts after a save or queue failure",function()
  local f=fixture();local hangar=Hangar.new({catalog=f.catalog},f.profiles,f.commerce)
  f.deferGrant=true;hangar:doubleMatch(f.player,{matchId="m1",paper=500,xp=900})
  assert(#f.inputs==1 and #f.marketplace.calls==0 and next(f.profile.Data.doubleLocks)==nil)
  f.deferGrant=false;f.pending()
  assert(#f.marketplace.calls==1 and f.profile.LastSavedData.doubleLocks.match_double_49.matchId=="m1")
  for _,failure in ipairs({"queue","save","validation"}) do
   local refused=fixture();local h=Hangar.new({catalog=refused.catalog},refused.profiles,refused.commerce)
   refused.queueFull=failure=="queue";refused.profile.failSave=failure=="save"
   h:doubleMatch(refused.player,{matchId="m1",paper=500,xp=failure=="validation" and -1 or 900})
   assert(#refused.marketplace.calls==0 and refused.player:GetAttribute("MenuMessage")=="Saving is busy. Try again shortly.")
   assert(refused.profile.Data.paperMilli==0 and refused.profile.Data.xpMilli==0 and refused.profile.Data.buysToday.count==0)
   assert(next(refused.profile.LastSavedData.doubleLocks)==nil)
  end
  f=fixture();Hangar.new({catalog=f.catalog},f.profiles):doubleMatch(f.player,{matchId="m1",paper=500,xp=900})
  assert(#f.inputs==0 and f.player:GetAttribute("MenuMessage")=="Shop is closed for now." and next(f.profile.Data.doubleLocks)==nil)
 end)
 test("a match double survives a failed save and its receipt replay cannot pay the fallback twice",function()
  local f=fixture();local hangar=Hangar.new({catalog=f.catalog},f.profiles,f.commerce)
  hangar:doubleMatch(f.player,{matchId="m1",paper=500,xp=900});f.profile.failSave=true
  local info=f:receipt("match_double_49")
  assert(f.commerce:processReceipt(info)==Decisions.NotProcessedYet)
  assert(f.profile.Data.paperMilli==500000 and f.profile.Data.xpMilli==900000 and f.profile.Data.buysToday.count==1)
  assert(f.profile.Data.doubleLocks.match_double_49==nil and f.player:GetAttribute("MatchDoubled")=="m1")
  assert(f.profile.LastSavedData.paperMilli==0 and not f.profile.LastSavedData.receiptIds[Profile.receiptKey(info.PurchaseId)])
  f.profile.failSave=false
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted and f.outcomes[3].value.type=="ReceiptAlreadyGranted")
  assert(f.profile.LastSavedData.paperMilli==500000 and f.profile.LastSavedData.xpMilli==900000 and f.profile.LastSavedData.buysToday.count==1)
 end)
 test("a late receipt callback still marks its saved match and a replay preserves a newer lock",function()
  local f=fixture();local hangar=Hangar.new({catalog=f.catalog},f.profiles,f.commerce)
  hangar:doubleMatch(f.player,{matchId="m1",paper=500,xp=900})
  local info=f:receipt("match_double_49","double/late");f.deferGrant=true
  assert(f.commerce:processReceipt(info)==Decisions.NotProcessedYet and f.player:GetAttribute("MatchDoubled")==nil)
  f.deferGrant=false;f.pending()
  assert(f.player:GetAttribute("MatchDoubled")=="m1" and f.profile.Data.paperMilli==500000 and f.profile.Data.xpMilli==900000)
  hangar:doubleMatch(f.player,{matchId="m2",paper=510,xp=777})
  local lock=Schema.canonical(f.profile.Data.doubleLocks.match_double_49)
  f.player:SetAttribute("MatchDoubled",nil)
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  assert(f.player:GetAttribute("MatchDoubled")==nil and Schema.canonical(f.profile.Data.doubleLocks.match_double_49)==lock)
  assert(f.profile.Data.paperMilli==500000 and f.profile.Data.xpMilli==900000 and f.profile.Data.buysToday.count==1)
  assert(f.commerce:processReceipt(f:receipt("match_double_49","double/new-match"))==Decisions.PurchaseGranted)
  assert(f.player:GetAttribute("MatchDoubled")=="m2" and f.profile.LastSavedData.doubleLocks.match_double_49==nil)
  assert(f.profile.LastSavedData.paperMilli==1010000 and f.profile.LastSavedData.xpMilli==1677000 and f.profile.LastSavedData.buysToday.count==2)
 end)
 test("every Robux receipt saves what was bought, the Robux actually paid and when",function()
  local f=fixture();local eraser=f:offer("part_eraser")
  local info={ProductId=eraser.skipIDs[7],PlayerId=f.player.UserId,PurchaseId="receipt/skip",CurrencySpent=919}
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  assert(f.profile.LastSavedData.receiptIds[Profile.receiptKey("receipt/skip")]=="part_eraser_skip_7,919,"..f.unix)
  assert(f.profile.LastSavedData.ownership.eraser)
  local pack=f:receipt("paper_pack_1500","receipt/pack");pack.CurrencySpent=89 -- a Roblox Plus price
  assert(f.commerce:processReceipt(pack)==Decisions.PurchaseGranted)
  assert(f.profile.LastSavedData.receiptIds[Profile.receiptKey("receipt/pack")]=="paper_pack_1500,89,"..f.unix)
  assert(f.commerce:processReceipt(pack)==Decisions.PurchaseGranted and f.profile.Data.paperMilli==3000000) -- a replay pays once
 end)
 test("early part receipts acknowledge only saved ownership and replay without granting more",function()
  local f=fixture();f.profile.failSave=true
  local info=f:receipt("part_eraser");local key=Profile.receiptKey(info.PurchaseId)
  assert(f.commerce:processReceipt(info)==Decisions.NotProcessedYet)
  assert(f.profile.Data.ownership.eraser and f.profile.Data.receiptIds[key])
  assert(not f.profile.LastSavedData.ownership.eraser and not f.profile.LastSavedData.receiptIds[key])
  f.profile.failSave=false
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  assert(f.profile.LastSavedData.ownership.eraser and f.profile.LastSavedData.receiptIds[key])
  assert(f.profile.LastSavedData.paperMilli==0 and f.profile.LastSavedData.purchasedPaperMilli==0 and f.profile.LastSavedData.xpMilli==0)
  assert(f.inputs[1].grant.kind=="partUnlock" and f.inputs[1].grant.catalogID=="eraser")
  assert(f.outcomes[1].value.type=="PartUnlocked" and f.outcomes[2].value.type=="ReceiptAlreadyGranted")
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted and f.outcomes[3].value.type=="ReceiptAlreadyGranted")
  local ok,why=f.commerce:prompt(f.player,"part_eraser")
  assert(not ok and why=="owned" and #f.marketplace.calls==0 and #f.inputs==3)
 end)
 test("a queued asynchronous save is not mistaken for a durable receipt",function()
  local f=fixture();local pending
  function f.profile:Save()self.writes+=1;pending=assert(Schema.copy(self.Data))end
  f.onWait=function()
   assert(not f.profile.LastSavedData.receiptIds[Profile.receiptKey("async/save")])
   if f.time>=0.3 then f.profile.LastSavedData=pending;f.onWait=nil end
  end
  assert(f.commerce:processReceipt(f:receipt("paper_pack_1500","async/save"))==Decisions.PurchaseGranted)
  assert(f.time>=0.3 and f.profile.writes==1 and f.profile.LastSavedData.paperMilli==3000000)
 end)
 test("unknown products, pass ids, absent players and profiles that never load grant nothing",function()
  for _,case in ipairs({"unknown","pass","absent","unloaded"}) do
   local f=fixture();local info=f:receipt("paper_pack_1500")
   if case=="unknown" then info.ProductId=999999
   elseif case=="pass" then info.ProductId=f:offer("permanent_2x_xp").productID
   elseif case=="absent" then info.PlayerId=999
   else f.unloaded=true end
   assert(f.commerce:processReceipt(info)==Decisions.NotProcessedYet,case)
   assert(f.profile.Data.paperMilli==0 and #f.inputs==0 and f.profile.writes==0,case)
  end
 end)
 test("receipt waits for a delayed profile load and a delayed operation callback",function()
  local f=fixture();f.unloaded=true;f.deferGrant=true
  f.onWait=function()
   if f.time>=0.2 then f.unloaded=false end
   if f.time>=0.4 and f.pending then local apply=f.pending;f.pending=nil;apply() end
  end
  assert(f.commerce:processReceipt(f:receipt("paper_pack_1500"))==Decisions.PurchaseGranted)
  assert(f.time>=0.4 and f.profile.LastSavedData.paperMilli==3000000)
 end)
 test("queue refusal, callback failure and callback timeout all leave receipts pending",function()
  for _,case in ipairs({"queue","failure","callback"}) do
   local f=fixture()
   if case=="queue" then f.queueFull=true
   elseif case=="failure" then f.profile.Data.paperMilli=9007199254740991
   else f.dropCallback=true end
   assert(f.commerce:processReceipt(f:receipt("paper_pack_1500"))==Decisions.NotProcessedYet,case)
   assert(f.profile.writes==0 and next(f.profile.LastSavedData.receiptIds)==nil,case)
   if case=="failure" then assert(f.outcomes[1].status=="error") end
   if case=="callback" then
    f.dropCallback=false
    assert(f.commerce:processReceipt(f:receipt("paper_pack_1500"))==Decisions.PurchaseGranted)
    assert(f.profile.LastSavedData.paperMilli==3000000)
   end
  end
 end)
 test("disabled mapped boosts still deliver their paid seconds once",function()
  local config=liveConfig();config.products[1].enabled=false
  local f=fixture({config=config});local info=f:receipt("xp_boost_15m")
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted and f.profile.Data.keptBoosts.xp_900==1)
  assert(f.profile.LastSavedData.keptBoosts.xp_900==1 and f.profile.LastSavedData.boosts.xpSeconds==0)
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted and f.profile.Data.keptBoosts.xp_900==1)
 end)
 test("all developer products use their catalog benefits including part ownership",function()
  local f=fixture();local paper,xp,xpSeconds,paperSeconds,n,parts,looks,emotes,streaks=0,0,0,0,0,0,0,0,0
  for _,offer in ipairs(f.commerce.catalog.offers) do
   if offer.benefit=="streak_save" then -- no missed days wait: refused, so Roblox keeps it for a later join
    assert(f.commerce:processReceipt(f:receipt(offer.key))==Decisions.NotProcessedYet,offer.key);streaks+=1
   elseif offer.benefit=="look_deal" then -- no picked look is known: it waits (the deal tests below)
    assert(f.commerce:processReceipt(f:receipt(offer.key))==Decisions.NotProcessedYet,offer.key)
   elseif offer.kind=="developer_product" then
    n+=1
    assert(f.commerce:processReceipt(f:receipt(offer.key))==Decisions.PurchaseGranted,offer.key)
    if offer.benefit=="paper_balance" then paper+=offer.amount*2000
    elseif offer.benefit=="xp_seconds" then xpSeconds+=offer.amount
    elseif offer.benefit=="paper_seconds" then paperSeconds+=offer.amount
    elseif offer.benefit=="starter_pack" then
     local pack=require(Root.Generated.Economy).starter_pack
     paper+=pack.paper*1000;xpSeconds+=pack.xp_seconds
     assert(f.profile.LastSavedData.starterPack.bought and f.profile.LastSavedData.tokensBought>=pack.tokens)
    elseif offer.benefit=="upgrade_token" then assert(f.profile.LastSavedData.tokensBought>=1)
    elseif offer.benefit=="mode_pick" then assert(f.profile.LastSavedData.extensions.modePicks==1)
    elseif offer.benefit=="unfold" then assert(f.outcomes[#f.outcomes].value.type=="UnfoldKept" and next(f.profile.LastSavedData.upgrades)==nil) -- (nothing to take back here: kept for later)
    elseif offer.benefit=="paper_jar" then
     assert(f.outcomes[#f.outcomes].value.type=="PaperJarBroken" and f.outcomes[#f.outcomes].value.paper==0)
     assert(f.profile.LastSavedData.paperJarMilli==0)
    elseif offer.benefit=="match_double" then
     local fallbackPaper=offer.amount*10
     paper+=fallbackPaper*1000;xp+=math.round(fallbackPaper*EconomyConfig.xp_per_point/EconomyConfig.paper_per_point)*1000
     assert(f.outcomes[#f.outcomes].value.type=="MatchDoubled")
    elseif offer.benefit=="gift" then
     local grant=Rules.giftGrant(Rules.giftBase(offer.key))
     if grant.kind=="purchasedPaper" then paper+=grant.wholePaper*1000
     elseif grant.resource=="xp" then xpSeconds+=grant.seconds
     else paperSeconds+=grant.seconds end
    elseif offer.benefit=="chest_stock" then
     assert(f.profile.LastSavedData.chests.paidStock[offer.chestID]>=1)
    elseif offer.benefit=="look_unlock" then
     assert(f.profile.LastSavedData.looks.owned[offer.lookID])
     looks+=1
    elseif offer.benefit=="emote_unlock" then
     assert(f.profile.LastSavedData.emotes.owned[offer.emoteID])
     emotes+=1
    else
     assert(offer.benefit=="part_unlock" and (f.profile.LastSavedData.ownership[offer.catalogID] or f.outcomes[#f.outcomes].value.type=="UpgradeTokenGranted")) -- (a plane part's pays tokens)
     parts+=1
    end
   end
  end
  local lookOffers=0;for _,o in ipairs(f.commerce.catalog.offers) do if o.benefit=="look_unlock" then lookOffers+=1 end end
  assert(parts>0 and looks==lookOffers and lookOffers==70 and emotes==14 and n==54+parts+looks+emotes and streaks==7 and n==#f.commerce.catalog.offers-2-streaks-7) -- (2 passes, 7 weekly deals)
  assert(f.profile.LastSavedData.paperMilli==paper and f.profile.LastSavedData.purchasedPaperMilli==paper)
  assert(f.profile.LastSavedData.xpMilli==xp)
  local kept={xp=0,paper=0} -- (bought boosts wait too: none of it is running)
  for key,n in f.profile.LastSavedData.keptBoosts do local resource,seconds=Rules.boostOf(key);kept[resource]+=seconds*n end
  assert(kept.xp==xpSeconds and kept.paper==paperSeconds)
  assert(f.profile.LastSavedData.boosts.xpSeconds==0 and f.profile.LastSavedData.boosts.paperSeconds==0)
  for i=2,#f.saveTimes do assert(f.saveTimes[i]-f.saveTimes[i-1]>=2,"receipts must share the save cooldown") end
 end)
 test("a streak save is sold for exactly the paid days waiting; its receipt saves the streak and leaves today's boost unpaid",function()
  local today=20000 -- the fixture's unix day
  local data=Schema.defaults(Catalog.new(require(Root.Generated.Catalog),require(Root.Generated.Gameplay)))
  data.dailyGift={next=3,lastDay=today-6,playedDay=today-1,freeSaveDay=today+1,waiting={1,2}} -- 3 misses after the forgiven one; yesterday was visited
  local f=fixture({data=data})
  local ok,why=f.commerce:prompt(f.player,"streak_save_2")
  assert(not ok and why=="no_streak_save" and #f.marketplace.calls==0)
  assert(f.commerce:prompt(f.player,"streak_save_3") and #f.marketplace.calls==1)
  assert(f.commerce:processReceipt(f:receipt("streak_save_3"))==Decisions.PurchaseGranted)
  local gift=f.profile.LastSavedData.dailyGift
  assert(gift.lastDay==today and gift.next==4 and gift.freeSaveDay==today+1)
  assert(table.concat(gift.waiting,",")=="1,2,3" and next(f.profile.LastSavedData.keptBoosts)==nil)
  assert(f.outcomes[#f.outcomes].value.type=="DailyGiftArrived" and f.outcomes[#f.outcomes].value.waiting==3)
  assert(f.commerce:processReceipt(f:receipt("streak_save_3"))==Decisions.PurchaseGranted and #f.profile.LastSavedData.dailyGift.waiting==3)
  -- A second save with nothing missed is refused (Roblox retries it later), never granted for nothing.
  assert(f.commerce:processReceipt(f:receipt("streak_save_3","second/save"))==Decisions.NotProcessedYet)
  local again,whyAgain=f.commerce:prompt(f.player,"streak_save_3")
  assert(not again and whyAgain=="no_streak_save")
 end)
 test("a racing emote receipt is recorded and reported once even if the player already owns the emote",function()
  local f=fixture();f.profile.Data.emotes.owned.Nap=true
  local ok,why=f.commerce:prompt(f.player,"emote_Nap")
  assert(not ok and why=="owned" and #f.marketplace.calls==0)
  local info=f:receipt("emote_Nap","racing/emote")
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  local applied=f.outcomes[#f.outcomes].value
  local saved=f.profile.LastSavedData
  assert(applied.type=="EmoteGranted" and applied.emoteID=="Nap" and applied.alreadyOwned==true)
  assert(saved.receiptIds[Profile.receiptKey(info.PurchaseId)] and saved.emotes.owned.Nap)
  assert(saved.paperMilli==0 and saved.emotes.runnerUp=="GoodGame" and saved.buysToday.count==1)
  assert(f.player.attributes.MenuMessage=="You already own this emote. The purchase was recorded.")
  f.player.attributes.MenuMessage=nil
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  assert(f.outcomes[#f.outcomes].value.type=="ReceiptAlreadyGranted")
  assert(f.profile.LastSavedData.buysToday.count==1 and f.player.attributes.MenuMessage==nil)
 end)
 test("overlapping deliveries of the same unsaved receipt both acknowledge one durable grant",function()
  local f=fixture();local info=f:receipt("paper_pack_1500","overlapping/receipt");local second
  f.profile.failSave=true
  f.onWait=function()
   f.onWait=nil;f.profile.failSave=false
   second=f.commerce:processReceipt(info)
  end
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted and second==Decisions.PurchaseGranted)
  assert(#f.inputs==2 and f.outcomes[2].value.type=="ReceiptAlreadyGranted")
  assert(f.profile.LastSavedData.paperMilli==3000000 and f.profile.LastSavedData.receiptIds[Profile.receiptKey(info.PurchaseId)])
  assert(#f.saveTimes==2 and f.saveTimes[2]-f.saveTimes[1]>=2)
 end)
 test("a timed receipt that arrives after the forever pass is kept, to go on top of it",function()
  local f=fixture()
  assert(f.profiles:enqueue(f.player,{kind="passGrant",resource="paper"}))
  assert(f.commerce:processReceipt(f:receipt("paper_boost_30m"))==Decisions.PurchaseGranted)
  assert(f.profile.Data.boosts.permanentPaper and f.profile.Data.boosts.paperSeconds==0 and f.profile.Data.keptBoosts.paper_1800==1)
  assert(f.profile.Data.paperMilli==0)
 end)
 test("session loss while waiting for a save leaves the receipt pending",function()
  local f=fixture();f.profile.failSave=true
  f.onWait=function()f.profile.active=false end
  local info=f:receipt("paper_pack_1500")
  assert(f.commerce:processReceipt(info)==Decisions.NotProcessedYet)
  assert(f.profile.Data.paperMilli==3000000 and not f.profile.LastSavedData.receiptIds[Profile.receiptKey(info.PurchaseId)])
 end)
 test("player leaving during profile loading stops the wait without granting",function()
  local f=fixture();f.unloaded=true;f.onWait=function()f.player.Parent=nil end
  assert(f.commerce:processReceipt(f:receipt("paper_pack_1500"))==Decisions.NotProcessedYet)
  assert(f.waits==1 and #f.inputs==0)
 end)
 test("unexpected receipt and save errors never escape ProcessReceipt",function()
  local f=fixture()
  assert(f.commerce:processReceipt(nil)==Decisions.NotProcessedYet)
  assert(f.commerce:processReceipt({})==Decisions.NotProcessedYet)
  local bad=f:receipt("paper_pack_1500");bad.PurchaseId=false
  assert(f.commerce:processReceipt(bad)==Decisions.NotProcessedYet and #f.inputs==0)
  function f.profile:Save()error("fake save error")end
  assert(f.commerce:processReceipt(f:receipt("paper_pack_1500"))==Decisions.NotProcessedYet)
 end)
 test("owned passes grant permanent boosts once and a second check queues nothing",function()
  local f=fixture()
  f.marketplace.owned[f:offer("permanent_2x_xp").productID]=true
  f.marketplace.owned[f:offer("permanent_2x_paper").productID]=true
  assert(f.commerce:checkPasses(f.player) and #f.inputs==2)
  assert(f.profile.Data.boosts.permanentXP and f.profile.Data.boosts.permanentPaper)
  local version=f.profile.Data.version
  assert(f.commerce:checkPasses(f.player) and #f.inputs==2 and f.profile.Data.version==version)
  for _,input in ipairs(f.inputs) do assert(input.kind=="passGrant") end
  for _,call in ipairs(f.marketplace.calls) do assert(call.kind=="owns" and call.player==f.player) end
 end)
 test("ownership errors and unowned passes never grant permanent boosts",function()
  for _,errors in ipairs({true,false}) do
   local f=fixture();f.marketplace.ownershipError=errors
   local ok=f.commerce:checkPasses(f.player)
   assert(ok==(not errors) and #f.inputs==0 and #f.marketplace.calls==2)
   assert(not f.profile.Data.boosts.permanentXP and not f.profile.Data.boosts.permanentPaper)
  end
 end)
 test("a free try of a pass counts double while it lasts and never reaches the save",function()
  local f=fixture();local id=f:offer("permanent_2x_xp").productID
  assert(f.service:setProducerMapLoaded("user",true).status=="ok")
  local function double() f.time+=1;local c=f.service:producerCapture("user").value;return c.xp==2,c.paper==2 end
  local function look() local one=assert(table.remove(f.looks,1),"nobody looks again");one() end
  f.profile.Data.boosts.xpSeconds=600;f.service:restartClock("user")
  f.marketplace.trying[id]=true
  f.marketplace.PromptGamePassPurchaseFinished:Fire(f.player,id,true) -- (Roblox says "purchased" when a try starts)
  local xp,paper=double();assert(xp and not paper and #f.inputs==0)
  local boosts=f.profiles:view(f.player).boosts
  assert(not boosts.permanentXP and boosts.xpSeconds==600,"not saved, and the running boost stands still")
  look();assert(double() and #f.looks==1)
  f.marketplace.trying[id]=nil;look()
  f.service:view("user");f.time+=700
  assert(not double() and #f.looks==0 and f.profiles:view(f.player).boosts.xpSeconds==0,"over: the boost runs on and out")
  -- An error gives nothing, but is asked again.
  f.marketplace.trying[id]=true;f.commerce:checkPasses(f.player);assert(double())
  f.marketplace.ownershipError=true;look();look();assert(not double() and #f.looks==1)
  f.marketplace.ownershipError=false;look();assert(double())
  -- Bought during the try: for good.
  f.marketplace.trying[id],f.marketplace.owned[id]=nil,true
  f.marketplace.PromptGamePassPurchaseFinished:Fire(f.player,id,true)
  assert(double() and #f.inputs==1 and f.profile.Data.boosts.permanentXP==true)
  look();assert(double() and #f.inputs==1 and #f.looks==0 and not f.service:trying("user","xp"))
 end)
 test("disabled mapped passes still restore verified ownership",function()
  local config=liveConfig()
  for _,offer in ipairs(config.products) do if offer.kind=="pass" then offer.enabled=false end end
  local f=fixture({config=config});f.marketplace.owned[f:offer("permanent_2x_xp").productID]=true
  assert(f.commerce:checkPasses(f.player) and f.profile.Data.boosts.permanentXP and #f.inputs==1)
 end)
 test("existing players and new players get authoritative ownership checks after loading",function()
  local config=liveConfig();local catalog=assert(Rules.catalog(config));local id=catalog.byKey.permanent_2x_xp.productID
  local existing=fixture({config=config,existing=true,owned={[id]=true}})
  assert(existing.profile.Data.boosts.permanentXP and #existing.inputs==1)
  local joining=fixture({unloaded=true});joining.marketplace.owned[joining:offer("permanent_2x_paper").productID]=true
  joining.onWait=function()joining.unloaded=false end
  joining.players.PlayerAdded:Fire(joining.player)
  assert(joining.waits==1 and joining.profile.Data.boosts.permanentPaper and #joining.inputs==1)
 end)
 test("join checks stop at a profile timeout or when the player leaves",function()
  for _,leaves in ipairs({true,false}) do
   local f=fixture({unloaded=true})
   if leaves then f.onWait=function()f.player.Parent=nil end end
   f.players.PlayerAdded:Fire(f.player)
   assert(#f.marketplace.calls==0 and #f.inputs==0 and f.waits>0)
   assert(leaves or f.time>=f.commerce.timeoutSeconds)
  end
 end)
 test("purchase-finished never grants from the event claim and rechecks Roblox ownership",function()
  local f=fixture();local id=f:offer("permanent_2x_xp").productID
  f.marketplace.PromptGamePassPurchaseFinished:Fire(f.player,id,false)
  assert(#f.marketplace.calls==0)
  f.marketplace.PromptGamePassPurchaseFinished:Fire(f.player,id,true)
  assert(#f.inputs==0 and not f.profile.Data.boosts.permanentXP)
  f.marketplace.owned[id]=true
  f.marketplace.PromptGamePassPurchaseFinished:Fire(f.player,id,true)
  assert(#f.inputs==1 and f.profile.Data.boosts.permanentXP)
 end)
 test("prompts refuse an owned pass without a marketplace call, and sell its owner a boost",function()
  local f=fixture();assert(f.profiles:enqueue(f.player,{kind="passGrant",resource="xp"}))
  local ok,why=f.commerce:prompt(f.player,"permanent_2x_xp");assert(not ok and why=="owned")
  assert(#f.marketplace.calls==0)
  assert(f.commerce:prompt(f.player,"xp_boost_15m") and #f.marketplace.calls==1)
 end)
 test("prompts call the matching Roblox checkout with the right ids and grant nothing",function()
  local f=fixture()
  -- Above your level a part prompts its "+ skip n levels" product (the last one for anything farther), never its own.
  local eraser=f:offer("part_eraser") -- level 22
  for _,case in ipairs({{nil,10},{15,7},{21,1}}) do
   f.player:SetAttribute("Level",case[1])
   assert(f.commerce:prompt(f.player,"part_eraser") and f.marketplace.calls[#f.marketplace.calls].id==eraser.skipIDs[case[2]])
  end
  f.player:SetAttribute("Level",1) -- (ten levels early, eight products: the last of them)
  local clip=f:offer("part_paperclip")
  assert(f.commerce:prompt(f.player,"part_paperclip") and f.marketplace.calls[#f.marketplace.calls].id==clip.skipIDs[8])
  local config=liveConfig();for _,p in ipairs(config.products) do if p.key=="part_eraser" then p.skip_product_ids={1,2,3} end end
  local short=fixture({config=config});local ok,why=short.commerce:prompt(short.player,"part_eraser")
  assert(not ok and why=="skip_unmapped" and #short.marketplace.calls==0)
  f.player:SetAttribute("Level",50)
  for _,key in ipairs({"paper_pack_15000","xp_boost_60m","permanent_2x_paper","part_eraser","chest_golden_star","chest_trail_paper","look_lava"}) do
   local offer=f:offer(key);local ok,why=f.commerce:prompt(f.player,key)
   assert(ok and why=="prompted")
   local call=f.marketplace.calls[#f.marketplace.calls]
   assert(call.player==f.player and call.id==offer.productID and call.kind==(offer.kind=="pass" and "pass" or "product"))
  end
  assert(#f.inputs==0 and f.profile.Data.paperMilli==0 and not f.profile.Data.boosts.permanentPaper)
  -- 10 short of the save's 1,000 receipts the box stays shut, so buys already paid can still be saved.
  for i=1,require(Root.Generated.Server).schema.max_receipts-10 do f.profile.Data.receiptIds["r_full"..i]=true end
  local okCap,whyCap=f.commerce:prompt(f.player,"paper_pack_1500");assert(not okCap and whyCap=="receipt_cap")
  for i=1,require(Root.Generated.Server).schema.max_receipts-10 do f.profile.Data.receiptIds["r_full"..i]=nil end
  -- An exact look you already own is never prompted again.
  f.profile.Data.looks.owned.lava=true;local calls=#f.marketplace.calls
  local ok2,why2=f.commerce:prompt(f.player,"look_lava");assert(not ok2 and why2=="owned" and #f.marketplace.calls==calls)
 end)
 test("unknown, disabled, unmapped and unavailable-profile prompts refuse without calling Roblox",function()
  local config=liveConfig();config.products[1].enabled=false
  local null=require(Root.Generated.JSONTypes).Null
  config.products[2].enabled=false;config.products[2].roblox_product_id=null;config.products[2].approved_robux_price=null
  local f=fixture({config=config})
  for _,key in ipairs({"unknown","xp_boost_15m","xp_boost_30m"}) do assert(not f.commerce:prompt(f.player,key)) end
  assert(not f.commerce:prompt(f.player,{}))
  f.unloaded=true;local ok,why=f.commerce:prompt(f.player,"paper_pack_1500")
  assert(not ok and why=="profile_unavailable" and #f.marketplace.calls==0 and #f.inputs==0)
 end)
 test("failed checkout calls return refusal and grant nothing",function()
  local f=fixture();f.marketplace.promptError=true
  for _,key in ipairs({"paper_pack_1500","permanent_2x_xp"}) do
   local ok,why=f.commerce:prompt(f.player,key);assert(not ok and why=="marketplace_error")
  end
  assert(#f.inputs==0)
 end)
 test("hangar forwards buyProduct keys and reports a closed shop when checkout refuses",function()
  local f=fixture();local hangar=Hangar.new({catalog=f.catalog},f.profiles,f.commerce)
  hangar:handle(f.player,"buyProduct","paper_pack_1500")
  assert(#f.marketplace.calls==1 and f.marketplace.calls[1].kind=="product" and #f.inputs==0)
  hangar:handle(f.player,"buyProduct",{})
  assert(#f.marketplace.calls==1)
  hangar:handle(f.player,"buyProduct","unknown")
  assert(f.player.attributes.MenuMessage=="Shop is closed for now.")
  local oldSignature=Hangar.new({catalog=f.catalog},f.profiles)
  oldSignature:handle(f.player,"buyProduct","paper_pack_1500")
  assert(#f.marketplace.calls==1)
 end)
 test("restricted accounts cannot prompt paid chests or starter packs and completed receipts still deliver paid stock",function()
  local f=fixture({restricted=true})
  for _,key in {"starter_pack","chest_paper","chest_trail_paper"} do
   local ok,why=f.commerce:prompt(f.player,key)
   assert(not ok and why=="chest_paper_unavailable")
  end
  assert(#f.marketplace.calls==0)
  local info=f:receipt("chest_trail_paper")
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted and f.profile.LastSavedData.chests.paidStock.trail_paper==1)
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted and f.profile.LastSavedData.chests.opened==0)
  assert(f.profile.LastSavedData.chests.paidStock.trail_paper==1)
 end)
 test("starter prompts end exactly at three days and after an earlier buy or pass",function()
  for _,reason in ipairs({"expired","receipt","pass","bought"}) do
   local f=fixture();local ok,why=f.commerce:prompt(f.player,"starter_pack")
   assert(ok and why=="prompted" and #f.marketplace.calls==1 and #f.inputs==0)
   if reason=="expired" then
    f.unix+=259199;assert(f.commerce:prompt(f.player,"starter_pack"));f.unix+=1
   elseif reason=="receipt" then assert(f.commerce:processReceipt(f:receipt("xp_boost_15m"))==Decisions.PurchaseGranted)
   elseif reason=="pass" then assert(f.profiles:enqueue(f.player,{kind="passGrant",resource="paper"}))
   else f.profile.Data.starterPack.bought=true end
   local calls=#f.marketplace.calls
   ok,why=f.commerce:prompt(f.player,"starter_pack")
   assert(not ok and why=="starter_pack_ended" and #f.marketplace.calls==calls)
  end
 end)
 test("expired disabled starter receipts wait for a durable complete bundle and redeliver once",function()
  local config=liveConfig();for _,p in ipairs(config.products) do if p.key=="starter_pack" then p.enabled=false end end
  local f=fixture({config=config});f.unix+=259200;f.profile.failSave=true
  local info=f:receipt("starter_pack");local key=Profile.receiptKey(info.PurchaseId)
  assert(f.commerce:processReceipt(info)==Decisions.NotProcessedYet)
  assert(f.profile.Data.receiptIds[key] and f.profile.Data.starterPack.bought and f.profile.Data.tokensBought==1)
  assert(f.profile.Data.paperMilli==1500000 and f.profile.Data.purchasedPaperMilli==1500000 and f.profile.Data.keptBoosts.xp_3600==1)
  assert(not f.profile.LastSavedData.receiptIds[key] and not f.profile.LastSavedData.starterPack.bought)
  f.profile.failSave=false;assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  local saved=f.profile.LastSavedData
  assert(saved.receiptIds[key] and saved.starterPack.bought and saved.tokensBought==1)
  assert(saved.paperMilli==1500000 and saved.purchasedPaperMilli==1500000 and saved.keptBoosts.xp_3600==1 and saved.buysToday.count==1)
 end)
 test("jar checkout refuses below 1,500 Paper before prompting and grants nothing on prompt",function()
  local f=fixture()
  for _,amount in ipairs({0,999,1499999}) do
   f.profile.Data.paperJarMilli=amount
   local ok,why=f.commerce:prompt(f.player,"paper_jar")
   assert(not ok and why=="jar_low" and #f.marketplace.calls==0 and #f.inputs==0)
  end
  f.profile.Data.paperJarMilli=1500000
  local ok,why=f.commerce:prompt(f.player,"paper_jar");local call=f.marketplace.calls[1]
  assert(ok and why=="prompted" and #f.marketplace.calls==1 and call.kind=="product" and call.id==f:offer("paper_jar").productID)
  assert(f.profile.Data.paperJarMilli==1500000 and f.profile.Data.paperMilli==0 and #f.inputs==0)
 end)
 test("Roblox's box is recorded for analytics (shown, then bought or cancelled) and grants nothing",function()
  local Telemetry=require(Server.Telemetry)
  local f=fixture();f.profile.Data.paperJarMilli=1500000
  table.clear(Telemetry.recent)
  assert(f.commerce:prompt(f.player,"paper_jar"))
  f.marketplace.PromptProductPurchaseFinished:Fire(f.player.UserId,f:offer("paper_jar").productID,false)
  local seen={}
  for _,r in Telemetry.recent do if r[1]=="RobuxBox" then table.insert(seen,r[3]) end end
  assert(table.concat(seen,";")=="Item - paper_jar | Shown;Item - paper_jar | Cancelled",table.concat(seen,";"))
  assert(f.profile.Data.paperMilli==0 and #f.inputs==0)
 end)
 test("disabled jar receipts wait for their saved grant and then honour a racing zero grant",function()
  local config=liveConfig();for _,offer in ipairs(config.products) do if offer.key=="paper_jar" then offer.enabled=false end end
  local f=fixture({config=config});f.profile.Data.paperJarMilli=123456;f.profile.failSave=true
  local info=f:receipt("paper_jar");local key=Profile.receiptKey(info.PurchaseId)
  assert(f.commerce:processReceipt(info)==Decisions.NotProcessedYet)
  assert(f.profile.Data.paperMilli==123000 and f.profile.Data.paperJarMilli==456 and f.profile.Data.receiptIds[key])
  assert(not f.profile.LastSavedData.receiptIds[key] and f.profile.LastSavedData.paperMilli==0)
  f.profile.failSave=false;assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  assert(f.profile.LastSavedData.paperMilli==123000 and f.profile.LastSavedData.purchasedPaperMilli==123000)
  assert(f.profile.LastSavedData.paperJarMilli==456 and f.profile.LastSavedData.receiptIds[key] and f.profile.LastSavedData.buysToday.count==1)
  local second=f:receipt("paper_jar","jar/racing");local secondKey=Profile.receiptKey(second.PurchaseId)
  assert(f.commerce:processReceipt(second)==Decisions.PurchaseGranted)
  local paid=f.outcomes[#f.outcomes].value;assert(paid.type=="PaperJarBroken" and paid.paper==0)
  assert(f.profile.LastSavedData.receiptIds[secondKey] and f.profile.LastSavedData.buysToday.count==2)
  assert(f.profile.LastSavedData.paperJarMilli==456 and f.profile.LastSavedData.paperMilli==123000)
 end)
 test("matching gift receipts send the original purchase id before granting and wait for its save",function()
  local f=fixture();f.commerce:rememberGift(f.player,456,"Sam","paper_pack_5000")
  local info=f:receipt("gift_paper_pack_5000");local key=Profile.receiptKey(info.PurchaseId)
  local enqueue=f.profiles.enqueue
  function f.profiles:enqueue(player,input,source,callback)
   assert(#self.store.messages==1 and self.store.messages[1].message.giftId==info.PurchaseId)
   assert(input.grant.kind=="giftSent" and not f.profile.LastSavedData.receiptIds[key])
   return enqueue(self,player,input,source,callback)
  end
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  local sent=f.profiles.store.messages[1];local saved=f.profile.LastSavedData
  assert(sent.key=="Player_456" and sent.message.kind=="gift" and sent.message.key=="paper_pack_5000")
  assert(sent.message.from==123 and sent.message.fromName=="Alex")
  assert(saved.receiptIds[key] and saved.buysToday.count==1 and saved.paperMilli==0 and next(saved.firstBuys)==nil)
  assert(f.commerce.gifts[f.player]==nil and f.player.attributes.MenuMessage=="Sent! Sam gets it next time they play.")
 end)
 test("gift send failures are pending with no receipt buy or balance change",function()
  for _,failure in ipairs({"failSend","sendError"}) do
   local f=fixture();f.commerce:rememberGift(f.player,456,"Sam","xp_boost_15m")
   f.profiles.store[failure]=true;local info=f:receipt("gift_xp_boost_15m")
   local before=Schema.canonical(f.profile.Data)
   assert(f.commerce:processReceipt(info)==Decisions.NotProcessedYet)
   assert(Schema.canonical(f.profile.Data)==before and #f.inputs==0 and f.profile.writes==0)
   f.profiles.store[failure]=false
   assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
   assert(f.profile.LastSavedData.buysToday.count==1 and f.profile.LastSavedData.boosts.xpSeconds==0)
  end
 end)
 test("gift receipt replay never sends again pays again or consumes a new gift selection",function()
  local f=fixture();f.commerce:rememberGift(f.player,456,"Sam","paper_pack_5000")
  local info=f:receipt("gift_paper_pack_5000")
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  f.commerce:rememberGift(f.player,789,"Taylor","paper_pack_5000");local pending=f.commerce.gifts[f.player]
  f.player:SetAttribute("MenuMessage","newer message")
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  assert(f.profiles.store.sends==1 and f.profile.LastSavedData.buysToday.count==1 and f.profile.LastSavedData.paperMilli==0)
  assert(f.commerce.gifts[f.player]==pending and f.player.attributes.MenuMessage=="newer message")
 end)
 test("an unsaved sent gift retries the save without sending the message twice",function()
  local f=fixture();f.profile.failSave=true;f.commerce:rememberGift(f.player,456,"Sam","paper_pack_5000")
  local info=f:receipt("gift_paper_pack_5000");local key=Profile.receiptKey(info.PurchaseId)
  assert(f.commerce:processReceipt(info)==Decisions.NotProcessedYet)
  assert(f.profiles.store.sends==1 and f.profile.Data.receiptIds[key] and not f.profile.LastSavedData.receiptIds[key])
  assert(f.commerce.gifts[f.player] and f.profile.Data.buysToday.count==1)
  f.profile.failSave=false;assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  assert(f.profiles.store.sends==1 and f.profile.LastSavedData.buysToday.count==1 and f.commerce.gifts[f.player]==nil)
  assert(f.player.attributes.MenuMessage=="Sent! Sam gets it next time they play.")
 end)
 test("missing expired and mismatched gift selections give normal Paper to the giver without first buys",function()
  for _,reason in ipairs({"missing","expired","mismatched"}) do
   local f=fixture()
   if reason=="expired" then f.commerce:rememberGift(f.player,456,"Sam","paper_pack_5000");f.time=3600
   elseif reason=="mismatched" then f.commerce:rememberGift(f.player,456,"Sam","paper_pack_1500") end
   local info=f:receipt("gift_paper_pack_5000");assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
   local saved=f.profile.LastSavedData
   assert(saved.paperMilli==5000000 and saved.purchasedPaperMilli==5000000 and saved.buysToday.count==1)
   assert(next(saved.firstBuys)==nil and saved.paperJarMilli==0 and f.profiles.store.sends==0)
   assert(f.player.attributes.MenuMessage=="Your gift couldn't be sent, so it's yours instead.")
   assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted and f.profile.Data.paperMilli==5000000)
   assert(f.profile.Data.buysToday.count==1 and f.profiles.store.sends==0)
  end
 end)
 test("a gift boost that comes back to a forever owner is kept once",function()
  for _,resource in ipairs({"xp","paper"}) do
   local f=fixture();assert(f.profiles:enqueue(f.player,{kind="passGrant",resource=resource}))
   local info=f:receipt("gift_"..resource.."_boost_30m")
   assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
   assert(f.profile.LastSavedData.paperMilli==0 and f.profile.LastSavedData.buysToday.count==1)
   assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted and f.profile.Data.paperMilli==0)
   assert(f.profile.Data.keptBoosts[resource.."_1800"]==1 and f.profile.Data.boosts[resource.."Seconds"]==0)
  end
 end)
 test("a sent receipt keeps its first recipient when another pick arrives before its grant can queue",function()
  local f=fixture();f.queueFull=true;f.commerce:rememberGift(f.player,456,"Sam","paper_pack_5000")
  local info=f:receipt("gift_paper_pack_5000")
  assert(f.commerce:processReceipt(info)==Decisions.NotProcessedYet and #f.profiles.store.messages==1)
  f.commerce:rememberGift(f.player,789,"Taylor","paper_pack_5000");local pending=f.commerce.gifts[f.player]
  f.queueFull=false;assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  assert(f.profiles.store.messages[2].key=="Player_456" and f.profiles.store.messages[2].message.giftId==info.PurchaseId)
  assert(f.commerce.gifts[f.player]==pending and f.profile.Data.buysToday.count==1)
 end)
 test("gift prompts require their own remembered base key and use separate product ids",function()
  local f=fixture();local ok,why=f.commerce:prompt(f.player,"gift_paper_pack_5000")
  assert(not ok and why=="gift_unchecked" and #f.marketplace.calls==0)
  f.commerce:rememberGift(f.player,456,"Sam","paper_pack_5000")
  assert(f.commerce:prompt(f.player,"gift_paper_pack_5000"))
  assert(f.marketplace.calls[1].id==f:offer("gift_paper_pack_5000").productID)
  assert(f.marketplace.calls[1].id~=f:offer("paper_pack_5000").productID and #f.inputs==0)
 end)
 test("overlapping gift receipt calls send once and let the original finish its saved grant",function()
  local f=fixture();f.commerce:rememberGift(f.player,456,"Sam","paper_pack_5000")
  local info=f:receipt("gift_paper_pack_5000");local second;f.profile.failSave=true
  f.onWait=function()
   f.onWait=nil;second=f.commerce:processReceipt(info);f.profile.failSave=false
  end
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted and second==Decisions.NotProcessedYet)
  assert(f.profiles.store.sends==1 and f.profile.LastSavedData.buysToday.count==1)
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted and f.profiles.store.sends==1)
 end)
 test("a restart after sending but before recording uses the specified giver fallback",function()
  local original=fixture();original.queueFull=true;original.commerce:rememberGift(original.player,456,"Sam","paper_pack_5000")
  local info=original:receipt("gift_paper_pack_5000")
  assert(original.commerce:processReceipt(info)==Decisions.NotProcessedYet and original.profiles.store.sends==1)
  local restarted=fixture({data=original.profile.LastSavedData})
  assert(restarted.commerce:processReceipt(info)==Decisions.PurchaseGranted and restarted.profiles.store.sends==0)
  assert(restarted.profile.LastSavedData.paperMilli==5000000 and restarted.profile.LastSavedData.buysToday.count==1)
 end)
 test("a weekly deal sells the look that was pressed, at the deal's product, once",function()
  local f=fixture();local ids={"dragon"}
  local deals={picks={},sales={}}
  function deals:has(id)return table.find(ids,id)~=nil end
  function deals:remember(user,key,id)if self.down then return false end;self.picks[user]=self.picks[user] or {};self.picks[user][key]=id;return true end
  function deals:picked(user,key)return self.picks[user] and self.picks[user][key] end
  function deals:sold(id)table.insert(self.sales,id)end
  f.commerce.deals=deals
  local key=require(Root.Shared.DealRules).key("dragon")
  local ok,why=f.commerce:prompt(f.player,"deal:ninja");assert(not ok and why=="deal_over")
  ok,why=f.commerce:prompt(f.player,key);assert(not ok and why=="unknown_offer")
  deals.down=true;ok,why=f.commerce:prompt(f.player,"deal:dragon");assert(not ok and why=="deal_unsaved" and #f.marketplace.calls==0);deals.down=false
  assert(f.commerce:prompt(f.player,"deal:dragon") and f.marketplace.calls[1].id==f:offer(key).productID)
  f.marketplace.PromptProductPurchaseFinished:Fire(f.player.UserId,f:offer(key).productID,true)
  ok,why=f.commerce:prompt(f.player,"deal:dragon");assert(not ok and why=="deal_busy") -- paid, its receipt on the way
  local info=f:receipt(key);info.CurrencySpent=749
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted)
  assert(f.profile.LastSavedData.looks.owned.dragon==true and #deals.sales==1 and deals.sales[1]=="dragon")
  assert(string.match(f.profile.LastSavedData.receiptIds[Profile.receiptKey(info.PurchaseId)],"^deal_dragon,749,"))
  assert(f.commerce:processReceipt(info)==Decisions.PurchaseGranted and #deals.sales==1)
  ok,why=f.commerce:prompt(f.player,"deal:dragon");assert(not ok and why=="owned")
 end)
 test("a deal receipt with no look known waits instead of taking the money",function()
  local f=fixture();f.commerce.deals={picks={},picked=function()end}
  assert(f.commerce:processReceipt(f:receipt("deal_skin_rare"))==Decisions.NotProcessedYet and #f.inputs==0)
 end)
 return result
end
return Spec
