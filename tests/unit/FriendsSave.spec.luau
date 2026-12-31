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
  assert(p.schemaVersion==Schema.VERSION and p.friends.invitedBy==0 and #p.friends.rewarded==0 and p.friends.group==false)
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
 test("the inviter's chests climb paper, paper, sticker, sticker, blue ribbon and start over, each friend once",function()
  -- friends 1-12 (12 asked twice, 14 again in the second round): the note fills 1-5 and starts over with friend 6
  local f=fixture();local got,filled={},{}
  for _,friend in ipairs({1,2,2,3,4,5,6,7,8,9,10,4,11,12}) do
   table.insert(got,f:value({kind="inviteReward",friend=friend}).chest or "-")
   table.insert(filled,Economy.inviterChestIndex(#f.profile.Data.friends.rewarded))
  end
  assert(table.concat(got,",")=="paper,paper,-,sticker,sticker,blue_ribbon,paper,paper,sticker,sticker,blue_ribbon,-,paper,paper",table.concat(got,","))
  assert(table.concat(filled,",")=="1,2,2,3,4,5,1,2,3,4,5,5,1,2",table.concat(filled,","))
  local stock=f.profile.Data.chests.stock
  assert(stock.paper==6 and stock.sticker==4 and stock.blue_ribbon==2 and #f.profile.Data.friends.rewarded==12)
  assert(Economy.inviterChestIndex(0)==0 and Economy.inviterChestIndex(0/0)==0 and Economy.inviterChestIndex(nil)==0)
  assert(f:apply({kind="inviteReward",friend=-3}).status=="error")
  assert(Schema.validate(f.profile.Data,f.catalog))
 end)
 test("the thanked-friends list stops at its cap so the save can't grow without end",function()
  local f=fixture();local r=f.profile.Data.friends.rewarded
  for i=1,Schema.MAX_INVITED_FRIENDS do r[i]=1000+i end
  assert(Schema.validate(f.profile.Data,f.catalog))
  assert(f:value({kind="inviteReward",friend=5}).chest==nil and #f.profile.Data.friends.rewarded==Schema.MAX_INVITED_FRIENDS)
  local over=Schema.copy(f.profile.Data);table.insert(over.friends.rewarded,9) -- (the save is a new table after each change)
  assert(Schema.validate(over,f.catalog)==nil)
 end)
 test("the group chest comes once",function()
  local f=fixture()
  local before=f.profile.Data.chests.stock.paper or 0
  assert(f:value({kind="groupReward"}).chest=="paper" and f:value({kind="groupReward"}).chest==nil) -- (Alan 2026-12-07: Paper, opened as a trail)
  assert(f.profile.Data.chests.stock.paper==before+1)
  assert(f:value({kind="groupReward",again=true}).chest=="paper" and f.profile.Data.chests.stock.paper==before+2) -- (Studio's dev button)
  assert(f:apply({kind="groupReward",again=1}).status=="error")
 end)
 -- (a one-time gift like the group's; it lives here rather than in a spec of its own)
 test("a creator's code gives its three gifts once, whichever code comes after",function()
  local f=fixture();local before=assert(Schema.copy(f.profile.Data))
  local stock=function(p) return p.chests.stock.sticker or 0 end
  assert(f:value({kind="codeGift",code="PLANEONE"}).given==true)
  local after=assert(Schema.copy(f.profile.Data))
  assert(after.paperMilli==before.paperMilli+600*1000 and stock(after)==stock(before)+1 and after.keptBoosts.xp_900==(before.keptBoosts.xp_900 or 0)+1)
  assert(after.extensions.code=="PLANEONE" and Schema.validate(after,f.catalog))
  assert(f:value({kind="codeGift",code="OTHER"}).given==false)
  assert(f.profile.Data.paperMilli==after.paperMilli and stock(f.profile.Data)==stock(after) and f.profile.Data.keptBoosts.xp_900==after.keptBoosts.xp_900 and f.profile.Data.extensions.code=="PLANEONE")
  assert(f:apply({kind="codeGift"}).status=="error" and f:apply({kind="codeGift",code="A",paper=9}).status=="error")
  -- With 2x XP forever the 15 minutes are paid as 500 Paper (CodeGift says so).
  local g=fixture();g:value({kind="passGrant",resource="xp"});local paper=g.profile.Data.paperMilli
  assert(g:value({kind="codeGift",code="PLANEONE"}).given==true)
  assert(g.profile.Data.paperMilli==paper+(600+500)*1000 and not g.profile.Data.keptBoosts.xp_900)
 end)
 test("the Crash Course's chest comes once, and only through its own op",function()
  local f=fixture()
  assert(f:apply({kind="lessonDone",lesson="crash"}).status=="error" and f.profile.Data.lessons.crash~=true) -- (a client can't tick it)
  assert(f:value({kind="crashChest"}).chest=="sticker" and f:value({kind="crashChest"}).chest==nil)
  assert(f.profile.Data.chests.stock.sticker==1 and f.profile.Data.lessons.crash==true)
  assert(f:apply({kind="crashChest",again=true}).status=="error")
  assert(Schema.validate(f.profile.Data,f.catalog))
 end)
 test("a finished lesson pays its Paper once, and only through its own op",function()
  local f=fixture();local paper=f.profile.Data.paperMilli
  for i,lesson in {"flight","combat","hangar"} do
   assert(f:apply({kind="lessonDone",lesson=lesson}).status=="error" and f.profile.Data.lessons[lesson]~=true) -- (a client can't tick it)
   assert(f:value({kind="lessonGift",lesson=lesson}).paper==1000 and f:value({kind="lessonGift",lesson=lesson}).paper==nil)
   assert(f.profile.Data.lessons[lesson]==true and f.profile.Data.paperMilli==paper+i*1000*1000)
  end
  assert(f:apply({kind="lessonDone",lesson="build"}).status=="error") -- (Build your plane's Paper: what one first upgrade costs)
  assert(f:value({kind="lessonGift",lesson="build"}).paper==200 and f:value({kind="lessonGift",lesson="build"}).paper==nil and f.profile.Data.lessons.build)
  for _,lesson in {"crash","tipFold","range",1} do assert(f:apply({kind="lessonGift",lesson=lesson}).status=="error") end
  assert(Schema.validate(f.profile.Data,f.catalog))
 end)
 test("the first fold's Paper gift comes once",function()
  local f=fixture();local before=f.profile.Data.paperMilli
  assert(f:value({kind="firstFoldGift"}).paper==100 and f:value({kind="firstFoldGift"}).paper==nil)
  assert(f.profile.Data.paperMilli==before+100*1000 and f.profile.Data.lessons.firstFold==true)
 end)
 test("the welcome chest comes once, and only to a save in its first match",function()
  local f=fixture()
  assert(f:value({kind="welcomeChest"}).chest=="paper" and f:value({kind="welcomeChest"}).chest==nil)
  assert(f.profile.Data.chests.stock.paper==1 and f.profile.Data.lessons.welcomeChest==true)
  local old=fixture();old.profile.Data.statistics.matches=5
  assert(old:value({kind="welcomeChest"}).chest==nil and old.profile.Data.chests.stock.paper==0 and old.profile.Data.lessons.welcomeChest==true)
  assert(old:value({kind="welcomeChest",again=true}).chest=="paper" and old.profile.Data.chests.stock.paper==1) -- (Studio's dev button)
  assert(old:apply({kind="welcomeChest",again=1}).status=="error")
  assert(Schema.validate(f.profile.Data,f.catalog))
 end)
 return result
end
return Spec
