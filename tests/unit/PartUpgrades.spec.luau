-- Every plane part free and upgraded with Paper or tokens (docs/plan/PART-UPGRADES-PLAN.md): the rules, the save, the old buyers.
local Root=game.ReplicatedStorage.FlyFightPaper
local Profile=require(game.ServerScriptService.FlyFightPaper.ProfileService)
local Schema=require(Root.Shared.ProfileSchema)
local Economy=require(Root.Shared.EconomyRules)
local Upgrades=require(Root.Shared.PartUpgrades)
local Catalog=require(Root.Shared.Catalog)
local Fake=require(script.Parent.Parent.fixtures.FakeProfiles)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
local catalog=Catalog.new(require(Root.Generated.Catalog),require(Root.Generated.Gameplay))
local function xpFor(level) local xp=0;while Economy.levelForXP(xp)<level do xp+=100000 end;return xp end
local function fixture(setup)
 local f={now=20000*86400}
 local data=Schema.defaults(catalog)
 if setup then setup(data) end
 f.profile=Fake.new(data)
 f.service=Profile.new({catalog=catalog,mock=false,unix=function()return f.now end,monotonic=function()return 100 end})
 local attached=f.service:attach("user",f.profile,{connected=true,mapLoaded=true});assert(attached.status=="ok",attached.code)
 function f:apply(input) return self.service:apply("user",assert(self.service:prepare("user",input))) end
 function f:up(part,way,how) return self:apply({kind="upgradePart",part=part,way=way or 1,how=how or "token"}) end
 function f:tokens() local p=self.profile.Data;return Upgrades.tokens(p,catalog,Economy.levelForXP(p.xpMilli)) end
 function f:same(result,code) assert(result.status=="error" and result.code==code,result.code) end
 return f
end
function Spec.run()
 local result,test=Suite.new()
 test("an un-upgraded starter flies as before; one of each upgrade is the old part; Mint is the plan's",function()
  local plane=catalog:starterLoadout()
  local none,mint=catalog:deriveStats(plane),{}
  for _,slot in {"body","nose","wings","tail"} do mint[plane[slot]]={9,0,0,0} end
  local best=assert(catalog:deriveStats(plane,mint))
  assert(none.health==120 and math.abs(none.speed-102)<1e-6 and math.abs(none.turn-114.8)<1e-6)
  assert(best.health==144 and math.abs(best.speed-114)<1e-6 and math.round(best.turn)==127 and math.round(best.pitch)==127 and math.round(best.yaw)==127,best.turn)
  -- Swept Wings: Stronger adds speed, Steadier adds swerve only.
  plane.wings="wings_1"
  local bare,fast,steady=catalog:deriveStats(plane),catalog:deriveStats(plane,{wings_1={3,0}}),catalog:deriveStats(plane,{wings_1={0,3}})
  assert(math.abs(fast.speed-bare.speed-3)<1e-6 and fast.yaw==bare.yaw and steady.speed==bare.speed and steady.yaw>bare.yaw and steady.pitch==bare.pitch)
 end)
 test("every part has its ways, each way gives something, and the conditions climb to Mint",function()
  local n=0
  for _,parts in catalog.structuresBySlot do for _,part in parts do
   n+=1;assert(#Upgrades.ways(part)==#part.upgrades and (#part.upgrades==1)==(part.id:match("_0$")~=nil or part.id=="body_standard"),part.id)
   for way in part.upgrades do local sum=0;for _,x in Upgrades.bonus(part,{[part.id]={way==1 and 1 or 0,way==2 and 1 or 0}}) do sum+=x end;assert(sum>0,part.id) end
  end end
  assert(n==24)
  local names={};local upgrades={}
  for i=0,9 do
   table.insert(names,Upgrades.condition(upgrades,"nose_1"):sub(1,3));local _,filled=Upgrades.stage(upgrades,"nose_1");assert(filled==i%3)
   if i<9 then Upgrades.add(upgrades,"nose_1",2,"paper") end
  end
  assert(table.concat(names," ")=="Cru Cru Cru Cre Cre Cre Cri Cri Cri Min" and upgrades.nose_1[3]==3600)
 end)
 test("every small upgrade shows on the plane, and three of them add up to one bar",function()
  local flat=0
  for slot,parts in catalog.structuresBySlot do for _,part in parts do for way,gives in part.upgrades do
   local plane=catalog:starterLoadout();plane[slot]=part.id;plane=catalog:fitMounts(plane) or plane
   local bar=Upgrades.bonus(part,{[part.id]={way==1 and 3 or 0,way==2 and 3 or 0,0,0}})
   for stat,sum in bar do assert(math.abs(sum-(gives[stat] or 0))<1e-9,part.id) end
   for n=0,8 do
    local ways={way==1 and n or 0,way==2 and n or 0,0,0}
    local before=catalog:deriveStats(plane,{[part.id]=ways});local more={[part.id]=ways};Upgrades.add(more,part.id,way,"paper")
    local after=catalog:deriveStats(plane,more)
    local moved=after.health>before.health or after.speed>before.speed+1e-6 or after.pitch>before.pitch+1e-6 or after.yaw>before.yaw+1e-6 or after.lift>before.lift+1e-6
    if moved and not Upgrades.gain(catalog,plane,{[part.id]=ways},part.id,way,"paper") then flat+=1 end
   end
  end end end
  assert(flat==0,flat.." small upgrades look like nothing")
 end)
 test("tokens: five by level 50, any part at any level, no Paper, never past Mint, never without one",function()
  local gave={};for level=1,50 do if Upgrades.earned(level)>Upgrades.earned(level-1) then table.insert(gave,level) end end
  assert(table.concat(gave," ")=="10 20 30 40 50")
  local f=fixture(function(p)p.xpMilli=xpFor(5);p.tokensBought=5 end)
  assert(f:tokens()==5)
  for i=1,3 do local r=f:up("tail_4",i==2 and 2 or 1);assert(r.status=="ok" and r.value.count==i*3 and r.value.tokens==5-i,r.code) end
  f:same(f:up("tail_4"),"part_mint")
  f:same(f:up("body_standard",2),"invalid_upgrade") -- Classic has one way only
  f:same(f:up("pellet"),"unknown_part");f:same(f:up("nose_1",3),"invalid_upgrade")
  assert(f:up("body_standard").status=="ok" and f:up("nose_1",2).status=="ok" and f:tokens()==0)
  local before=Schema.canonical(f.profile.Data)
  f:same(f:up("nose_1"),"no_token");f:same(f:up("nose_1",1,"free"),"invalid_upgrade");assert(Schema.canonical(f.profile.Data)==before)
  assert(f:apply({kind="upgradePart",part="nose_1",way=1,how="token",extra=true}).code=="invalid_operation")
  assert(f:apply({kind="receipt",receiptId="t1",grant={kind="upgradeToken"}}).status=="ok" and f:tokens()==1)
  assert(f:apply({kind="receipt",receiptId="t1",grant={kind="upgradeToken"}}).value.type=="ReceiptAlreadyGranted" and f:tokens()==1)
 end)
 test("Paper: 200, 400 and 600 a small upgrade, Crisp from level 15, Mint from 30; Unfold gives Paper back as Paper, never as tokens",function()
  local f=fixture(function(p)p.xpMilli=xpFor(9);p.paperMilli=1000*1000 end)
  local function paper() return f.profile.Data.paperMilli/1000 end
  local function pay(id) local p=f.profile.Data;return Upgrades.pay(p,catalog,Economy.levelForXP(p.xpMilli),paper(),id) end
  assert(pay("nose_1")=="paper")
  local r;for i=1,3 do r=f:up("nose_1",i==2 and 1 or 2,"paper");assert(r.status=="ok" and r.value.how=="paper" and r.value.count==i and paper()==1000-200*i and f:tokens()==0) end
  f:same(f:up("nose_1",1,"paper"),"level_locked")
  local how,why,short=pay("nose_1");assert(how=="robux" and why=="Crisp opens at level 15." and not short,why)
  assert(f:up("wings_2",1,"paper").status=="ok" and f:up("wings_2",2,"paper").status=="ok" and paper()==0);f:same(f:up("tail_1",1,"paper"),"insufficient_paper")
  how,why,short=pay("tail_1");assert(how=="robux" and why=="You need 200 more Paper." and short,why)
  f.profile.Data.tokensBought=1;assert(pay("nose_1")=="token" and f:up("nose_1",1).status=="ok" and f:tokens()==0 and paper()==0 and Upgrades.condition(f.profile.Data.upgrades,"nose_1")=="Crisp") -- a token skips the level
  r=f:apply({kind="unfold"});assert(r.status=="ok" and r.value.back==1 and r.value.refund==1000 and paper()==1000 and f:tokens()==1)
  -- The Paper that comes back pays for the Unfold.
  for _=1,3 do f:up("nose_1",1,"paper") end;f.profile.Data.paperMilli=0
  assert(f:apply({kind="unfold"}).status=="ok" and paper()==100)
  -- A token on a part-full bar fills the rest of it; the Paper already in it still comes back.
  f.profile.Data.paperMilli=200*1000;f:up("nose_1",2,"paper");r=f:up("nose_1",1)
  assert(r.value.count==3 and f:tokens()==0 and Schema.canonical(f.profile.Data.upgrades)==Schema.canonical({nose_1={2,1,200,1}}))
  r=f:apply({kind="unfold"});assert(r.code=="insufficient_paper",r.code)
  f.profile.Data.upgrades={};f.profile.Data.tokensBought=0
  f.profile.Data.xpMilli=xpFor(30);f.profile.Data.paperMilli=3600*1000
  for _=1,9 do assert(f:up("nose_1",1,"paper").status=="ok") end
  assert(Upgrades.condition(f.profile.Data.upgrades,"nose_1")=="Mint" and paper()==0)
  -- A late receipt for the part gives its Paper back; a prestige does not.
  assert(f:apply({kind="receipt",receiptId="late",grant={kind="partUnlock",catalogID="nose_1"}}).status=="ok" and paper()==3600)
  local named={};local level=1
  while true do local words,at=Upgrades.nextAt(level);if not at then break end;table.insert(named,at.." "..words);level=at end
  assert(table.concat(named,", ")=="10 1 upgrade token, 15 Crisp upgrades, 20 1 upgrade token, 30 Mint upgrades, 40 1 upgrade token, 50 1 upgrade token",table.concat(named,", "))
 end)
 test("Unfold gives every token back: free, then 500 Paper more each time up to 5,000; a paid one takes no Paper",function()
  local f=fixture(function(p)p.xpMilli=xpFor(4);p.tokensBought=4;p.paperMilli=1400*1000 end)
  f:same(f:apply({kind="unfold"}),"nothing_used")
  f:up("wings_2");f:up("nose_0")
  local r=f:apply({kind="unfold"});assert(r.status=="ok" and r.value.back==2 and r.value.paper==0 and f:tokens()==4 and next(f.profile.Data.upgrades)==nil)
  f:up("wings_2");r=f:apply({kind="unfold"});assert(r.value.paper==500 and f.profile.Data.paperMilli==900*1000)
  f:up("wings_2");f:same(f:apply({kind="unfold"}),"insufficient_paper");assert(f:tokens()==3)
  f:same(f:apply({kind="unfold",paid=true}),"studio_only") -- nobody but a receipt may say it is paid
  assert(f:apply({kind="receipt",receiptId="u1",grant={kind="unfold",paid=true}}).value.type=="Unfolded" and f.profile.Data.paperMilli==900*1000 and f:tokens()==4)
  assert(f.profile.Data.unfolds==3 and f:apply({kind="receipt",receiptId="u2",grant={kind="unfold",paid=true}}).value.type=="UnfoldKept" and f.profile.Data.unfolds==0)
  assert(f:apply({kind="receipt",receiptId="u3",grant={kind="unfold"}}).code=="invalid_receipt_grant")
  assert(Upgrades.unfoldPaper(0)==0 and Upgrades.unfoldPaper(9)==4500 and Upgrades.unfoldPaper(40)==5000)
 end)
 test("an old save: bought parts arrive Mint and keep three upgrades of their own, the levels' tokens are there",function()
  local old=Schema.defaults(catalog)
  old.schemaVersion=26;old.upgrades=nil;old.tokensBought=nil;old.unfolds=nil;old.xpMilli=xpFor(20);old.paperMilli=77000
  old.ownership.wings_3=true;old.ownership.body_slim=true;old.ownership.crayon=true
  local before=Schema.canonical(old)
  local f=fixture();local p=assert(Schema.migrate(old,catalog))
  assert(Schema.canonical(old)==before and p.schemaVersion==Schema.VERSION and p.paperMilli==77000 and p.ownership.crayon)
  assert(Upgrades.condition(p.upgrades,"wings_3")=="Mint" and Upgrades.condition(p.upgrades,"body_slim")=="Mint" and Upgrades.condition(p.upgrades,"nose_0")=="Crumpled")
  assert(p.upgrades.crayon==nil and Upgrades.tokens(p,catalog,20)==2)
  f=fixture(function(d)for k,v in p do d[k]=v end end)
  local r=f:apply({kind="unfold"});assert(r.value.back==0 and f:tokens()==2)
  for _=1,3 do assert(f:up("wings_3",2).status=="ok") end
  assert(f:tokens()==2);f:same(f:up("wings_3",2),"part_mint")
 end)
 test("a part's late receipt makes it Mint and gives back the tokens used on it; free parts can't be bought for the free upgrades",function()
  local f=fixture(function(p)p.xpMilli=xpFor(3);p.tokensBought=3;p.paperMilli=1e9 end)
  f:up("nose_3");f:up("nose_3");assert(f:tokens()==1)
  assert(f:apply({kind="receipt",receiptId="p1",grant={kind="partUnlock",catalogID="nose_3"}}).status=="ok")
  assert(f:tokens()==3 and Upgrades.condition(f.profile.Data.upgrades,"nose_3")=="Mint")
  f:same(f:apply({kind="equipmentPurchase",catalogID="nose_4"}),"free_item")
 end)
 test("a prestige starts upgrades over; plane parts bought with Robux stay, Mint",function()
  local f=fixture(function(p)
   p.xpMilli=xpFor(50);p.tokensBought=2;p.unfolds=4
   p.ownership.wings_3=true;p.ownership.nose_5=true;p.ownership.wings_1=true;p.ownership.crayon=true
   p.upgrades={wings_3={6,3,0,0},nose_5={0,9,0,0},wings_1={6,3,0,0},body_heavy={3,3,0,2}}
   p.receiptIds={a="part_nose_5_skip_3,449,1765000000",b="starter_pack,99,1765000000",c="part_body_heavy,799,1765000000",d=true}
  end)
  local r=f:apply({kind="prestige"});assert(r.status=="ok",r.code)
  local p=f.profile.Data
  assert(p.ownership.nose_5 and p.ownership.wings_1 and not p.ownership.wings_3 and not p.ownership.crayon and not p.ownership.body_heavy)
  assert(Upgrades.condition(p.upgrades,"nose_5")=="Mint" and Upgrades.condition(p.upgrades,"wings_1")=="Mint" and Upgrades.condition(p.upgrades,"wings_3")=="Crumpled")
  assert(p.tokensBought==0 and p.unfolds==0 and f:tokens()==0)
 end)
 test("a save with more used than it has loads with every token and all the Paper back; a made-up one is refused",function()
  local p=Schema.defaults(catalog);p.paperMilli=5000;p.upgrades={nose_1={3,3,0,2},tail_1={3,0,600,0}}
  assert(not Schema.validate(p,catalog))
  local fixed=assert(Schema.migrate(p,catalog));assert(next(fixed.upgrades)==nil and fixed.paperMilli==605000)
  -- FFP Test 162 saved one number per condition: those loads too, crumpled, with its tokens.
  local old=Schema.defaults(catalog);old.xpMilli=xpFor(20);old.tokensBought=1;old.upgrades={nose_1={1,1}}
  old=assert(Schema.migrate(old,catalog));assert(next(old.upgrades)==nil and Upgrades.tokens(old,catalog,20)==3)
  for _,bad in {{pellet={1,0,0,0}},{nose_1={0,0,0,0}},{nose_1={10,0,0,0}},{nose_0={0,1,0,0}},{nose_1={.5,.5,0,0}},{nose_1={1}},{nose_1={1,0}},{nose_1={1,0,-1,0}},{nose_1={3,0,0,4}},{nose_1={1,0,1,0,0}},{nose_1=1},{nothing={1,0,0,0}}} do
   local q=Schema.defaults(catalog);q.xpMilli=xpFor(20);q.tokensBought=9;q.upgrades=bad;assert(not Schema.validate(q,catalog))
  end
 end)
 test("what an upgrade adds is what the plane's stats then show, and the first part to upgrade is found",function()
  local plane=catalog:starterLoadout();plane.wings="wings_1"
  local words=assert(Upgrades.gain(catalog,plane,{},"wings_1",1));assert(words:match("^%+%d+ Speed"),words)
  assert(Upgrades.gain(catalog,plane,{},"wings_1",2):find("Swerve"))
  assert(Upgrades.gain(catalog,plane,{},"tail_1",1)==nil) -- (not on this plane)
  assert(Upgrades.first(plane,{})=="body" and Upgrades.first(plane,{[plane.body]={9,0,0,0},[plane.nose]={9,0,0,0}})=="wings")
 end)
 test("no token is sold when nothing could take it",function()
  local p=Schema.defaults(catalog);assert(Upgrades.room(p,catalog,50))
  p.tokensBought=67;assert(not Upgrades.room(p,catalog,50) and Upgrades.room(p,catalog,49))
 end)
 return result
end
return Spec
