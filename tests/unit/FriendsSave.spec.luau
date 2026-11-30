-- Bring friends (docs/decisions/2026-11-30-bring-friends.md): the friends' Paper bonus, invite chests and the group chest.
local Root=game.ReplicatedStorage.FlyFightPaper
local Service=require(game.ServerScriptService.FlyFightPaper.ProfileService)
local Schema=require(Root.Shared.ProfileSchema)
local Economy=require(Root.Shared.EconomyRules)
local Catalog=require(Root.Shared.Catalog)
local Fake=require(script.Parent.Parent.fixtures.FakeProfiles)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
local function fixture()
 local f={now=100,unix=20000*86400+100,catalog=Catalog.new(require(Root.Generated.Catalog))}
 f.profile=Fake.new(Schema.defaults(f.catalog))
 f.service=Service.new({catalog=f.catalog,monotonic=function()return f.now end,unix=function()return f.unix end})
 assert(f.service:attach("user",f.profile,{connected=true,mapLoaded=true}).status=="ok")
 function f:apply(input)
  local op=assert(self.service:prepare("user",input));return self.service:apply("user",op)
 end
 function f:value(input) local r=self:apply(input);assert(r.status=="ok",tostring(r.code or r.status));return r.value end
 return f
end
function Spec.run()
 local result,test=Suite.new()
 test("friends' bonus is 10% of the match's Paper per friend, up to 5",function()
  assert(Economy.friendBonusPaper(400,0)==0 and Economy.friendBonusPaper(400,1)==40 and Economy.friendBonusPaper(400,5)==200)
  assert(Economy.friendBonusPaper(400,7)==200 and Economy.friendBonusPaper(430,3)==129)
  assert(Economy.friendBonusPaper(-5,2)==0 and Economy.friendBonusPaper(0/0,2)==0 and Economy.friendBonusPaper("400",2)==0 and Economy.friendBonusPaper(400,-1)==0)
 end)
 test("a v18 save gains empty friends and validates",function()
  local f=fixture();local old=Schema.copy(f.profile.Data);old.friends=nil;old.schemaVersion=18
  local p=assert(Schema.migrate(old,f.catalog))
  assert(p.schemaVersion==19 and p.friends.invitedBy==0 and #p.friends.rewarded==0 and p.friends.group==false)
 end)
 test("an inviter is kept once, and only for a new player",function()
  local f=fixture()
  assert(f:apply({kind="inviteJoin",by=0}).status=="error" and f:apply({kind="inviteJoin",by=1.5}).status=="error")
  assert(f:value({kind="inviteJoin",by=77}).by==77 and f:value({kind="inviteJoin",by=88}).by==77)
  local g=fixture();g.profile.Data.statistics.matches=1
  assert(g:value({kind="inviteJoin",by=77}).by==0)
 end)
 test("the invite chest comes once, and opening it thanks the inviter once",function()
  local f=fixture()
  assert(f:value({kind="inviteGift"}).chest==nil) -- nobody invited
  f:value({kind="inviteJoin",by=77})
  local gift=f:value({kind="inviteGift"})
  assert(gift.chest=="paper" and gift.by==77 and f.profile.Data.chests.stock.paper==1)
  assert(f:value({kind="inviteGift"}).chest==nil and f.profile.Data.chests.stock.paper==1)
  local opened=f:value({kind="openChest",chest="paper",opened=0,source="earned"})
  assert(opened.thank==77 and f.profile.Data.friends.thanked)
  f:value({kind="inviteGift"});f.profile.Data.chests.stock.paper=1
  assert(f:value({kind="openChest",chest="paper",opened=1,source="earned"}).thank==nil)
 end)
 test("the inviter's chests climb paper, paper, sticker, sticker, blue ribbon, each friend once",function()
  local f=fixture();local got={}
  for _,friend in ipairs({11,12,12,13,14,15,16}) do table.insert(got,f:value({kind="inviteReward",friend=friend}).chest or "-") end
  assert(table.concat(got,",")=="paper,paper,-,sticker,sticker,blue_ribbon,-",table.concat(got,","))
  local stock=f.profile.Data.chests.stock
  assert(stock.paper==2 and stock.sticker==2 and stock.blue_ribbon==1 and #f.profile.Data.friends.rewarded==5)
  assert(f:apply({kind="inviteReward",friend=-3}).status=="error")
 end)
 test("the group chest comes once",function()
  local f=fixture()
  assert(f:value({kind="groupReward"}).chest=="sticker" and f:value({kind="groupReward"}).chest==nil)
  assert(f.profile.Data.chests.stock.sticker==1)
 end)
 return result
end
return Spec
