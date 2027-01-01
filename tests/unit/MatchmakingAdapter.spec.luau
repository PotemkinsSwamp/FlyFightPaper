local Adapter=require(game.ServerScriptService.FlyFightPaper.MatchmakingAdapter)
local Config=require(game.ReplicatedStorage.FlyFightPaper.Generated.Server).routing
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
local function fixture()
 local f={writes={},rows={index={}},sent=0,reserved=0,reads=0}
 local function map(name)
  return {GetAsync=function(_,key)f.reads+=1;return f.rows[name][key]end,SetAsync=function(_,key,row,ttl,sortKey)
   if f.fail==name then error("injected room refresh failure") end
   table.insert(f.writes,{name=name,key=key,ttl=ttl,sortKey=sortKey});f.rows[name][key]=table.clone(row)
   if f.onWrite then f.onWrite(name) end
  end,UpdateAsync=function(_,key,change,ttl)
   if f.fail==name then error("injected room refresh failure") end
   local row,sortKey=change(f.rows[name][key]);if row==nil then return nil end
   table.insert(f.writes,{name=name,key=key,ttl=ttl,sortKey=sortKey});f.rows[name][key]=table.clone(row)
   if f.onWrite then f.onWrite(name) end
   return row,sortKey
  end,GetRangeAsync=function()
   if f.fail=="range" then error("injected list failure") end
   local list={};for key,row in f.rows[name] do table.insert(list,{key=key,value=table.clone(row)}) end;return list
  end}
 end
 local teleport={ReserveServerAsync=function(_,placeId)
  assert(placeId==game.PlaceId);f.reserved+=1
  local suffix=f.reserved==1 and "" or "-"..f.reserved
  return "test-code"..suffix,"test-reserved-room"..suffix
 end,TeleportAsync=function(_,_,players,options)
  f.sent+=1;f.players=players;f.options=options;table.insert(f.writes,{name="teleport"})
 end}
 f.adapter=setmetatable({index=map("index"),teleport=teleport},Adapter)
 return f
end
local function person(a,id) return {UserId=id or 1,GetAttribute=function(_,k)return a and a[k] end} end
local function open(id,count,more)
 local row={class="rookie",accessCode="code-"..id,roomId=id,count=count,updatedAt=os.time()}
 for k,v in more or {} do row[k]=v end
 return row
end
function Spec.run()
 local result,test=Suite.new()
 test("with nobody to join, beginner and practice rooms are a fresh reserved room, written only to the index",function()
  for _,class in ipairs({"rookie","tutorial"}) do
   local f=fixture();local before=os.time()
   local first=f.adapter:destination(class);local second=f.adapter:destination(class)
   assert(f.reserved==2 and #f.writes==2,"no player given (a second try), or a lesson: always a new one")
   assert(first.roomId~=second.roomId and first.accessCode~=second.accessCode)
   for i,row in ipairs({first,second}) do
    local write=f.writes[i];local saved=f.rows.index[row.roomId]
    assert(write.name=="index" and write.key==row.roomId and write.ttl==Config.entry_ttl_seconds and write.sortKey==0)
    assert(saved.class==class and saved.accessCode==row.accessCode and saved.roomId==row.roomId and saved.count==0 and saved.updatedAt>=before)
   end
  end
 end)
 test("a beginner goes where other beginners are flying, six people at most, counting those on their way",function()
  local now=os.time()
  local function goesTo(rows,country)
   local f=fixture();for _,row in rows do f.rows.index[row.roomId]=row end
   f.adapter.countryOf=function()return country end
   local row=f.adapter:destination("rookie",person(nil,7))
   assert(f.rows.index[row.roomId].coming["7"]>=now,"their seat is booked")
   return row.roomId,f
  end
  assert(goesTo({open("two",2),open("five",5)})=="five","the most people")
  assert(goesTo({open("two",2),open("full",6)})=="two","six is full")
  assert(goesTo({open("two",2),open("filling",4,{coming={["8"]=now,["9"]=now}})})=="two","four and two on their way is six")
  assert(goesTo({open("two",2),open("late",5,{coming={["8"]=now-Config.coming_seconds-1}})})=="late","somebody who never came holds no seat")
  assert(goesTo({open("two",2),open("home",1,{country="DE"})},"DE")=="home","their own country first")
  assert(goesTo({open("old",3,{updatedAt=now-Config.entry_fresh_seconds}),open("empty",0),open("lesson",1,{class="tutorial"})})=="test-reserved-room","closed, empty and lesson rooms are none")
  local id,f=goesTo({});assert(id=="test-reserved-room")
  assert(f.adapter:destination("rookie",person(nil,8)).roomId==id and f.reserved==1,"the second one in the same moment comes along")
  local g=fixture();g.fail="range";assert(g.adapter:destination("rookie",person(nil,7)).roomId=="test-reserved-room","no list: a room of their own")
 end)
 test("a players' room is any public server: Roblox's matchmaking picks it, nothing reserved or written",function()
  local f=fixture();local row=f.adapter:destination("regular")
  assert(row.class=="regular" and row.accessCode==nil and row.jobId==nil and f.reserved==0 and #f.writes==0)
  f.adapter:send(person(),row)
  assert(f.sent==1 and f.options.ReservedServerAccessCode=="" and f.options.ServerInstanceId=="" and #f.writes==1)
 end)
 test("a friend's public room is joined by its server id",function()
  local f=fixture();f.adapter:send(person(),{class="regular",jobId="friend-job",roomId="friend-job"})
  assert(f.sent==1 and f.options.ServerInstanceId=="friend-job" and f.options.ReservedServerAccessCode=="" and #f.writes==1)
 end)
 test("reserved rooms read their tutorial class from the index",function()
  local f=fixture();f.adapter.privateServerId="test-reserved-room"
  local row={class="tutorial",accessCode="test-code",roomId="test-reserved-room",count=0,updatedAt=os.time()}
  f.rows.index["test-reserved-room"]=row
  assert(f.adapter:currentClass()=="tutorial" and f.adapter.row==row and f.reads==1)
 end)
 test("advertising a tutorial room does not touch its row or any map",function()
  local f=fixture();local row={class="tutorial",count=0,updatedAt=1}
  f.adapter.row=row
  f.adapter:advertise("tutorial")
  assert(#f.writes==0 and f.reads==0 and row.count==0 and row.updatedAt==1)
 end)
 test("sending to a beginner or practice room refreshes only its index before teleport",function()
  for _,class in ipairs({"rookie","tutorial"}) do
   local f=fixture()
   local row=f.adapter:destination(class);row.updatedAt=1
   f.writes={};local player=person();local before=os.time();local checked=false
   f.adapter:send(player,row,function()checked=true;return true end)
   assert(f.sent==1 and checked and f.players[1]==player and f.options.ReservedServerAccessCode==row.accessCode)
   assert(#f.writes==2 and f.writes[1].name=="index" and f.writes[2].name=="teleport")
   local saved=f.rows.index[row.roomId]
   assert(saved.class==class and saved.updatedAt>=before and saved.accessCode==row.accessCode and saved.count==0)
   assert(f.writes[1].ttl==Config.entry_ttl_seconds and f.writes[1].sortKey==1 and saved.coming["1"]>=before and row.updatedAt==1)
  end
 end)
 test("a player's mutes go along on every move, into a tutorial room and out again",function()
  local player=person({Muted=",7,8,",MutedAll=true,WantLesson="combat",CoursePrize=true})
  for _,move in ipairs({{"regular",nil,nil},{"rookie",nil,{play=true}},{"tutorial",nil,nil},{"regular","tutorial",{play=true}}}) do
   local f=fixture();f.adapter.row=move[2] and {class=move[2]} or nil
   f.adapter:send(player,f.adapter:destination(move[1]),nil,move[3])
   local note=f.options:GetTeleportData()
   assert(note.muted==",7,8," and note.mutedAll==true)
   assert((note.tutorial==true)==(move[1]=="tutorial") and (note.lesson=="combat")==(move[1]=="tutorial")) -- (Tutorial.arriving reads this)
   assert((note.prize==true)==(move[2]=="tutorial")) -- (the Crash Course's chest, opened in the match room: MenuController)
   assert((note.tutorialSeen==true)==(move[2]=="tutorial") and (note.play==true)==(move[3]~=nil))
  end
 end)
 test("a failed room-record refresh raises to the routing pcall without teleporting",function()
  local f=fixture();local row=f.adapter:destination("rookie");f.fail="index"
  assert(not pcall(function()f.adapter:send(person(),row)end) and f.sent==0)
 end)
 test("the send deadline is checked after the yielding record refreshes",function()
  for _,class in ipairs({"rookie","tutorial"}) do
   local f=fixture();local row=f.adapter:destination(class);local expired=false
   f.onWrite=function(name)if name=="index" then expired=true end end
   assert(not pcall(function()f.adapter:send(person(),row,function()return not expired end)end))
   assert(expired and f.sent==0)
  end
 end)
 test("a duel's own server: every one of its people writes the same row and goes to the same id; nobody else is ever sent there, and it knows who it is for as long as it lives",function()
  local f=fixture();local duel={size=1,sides={{{id=1}},{{id=2}}}}
  for id=1,2 do f.adapter:send(person({SelectedPreset=3,SelectedClass="scout"},id),{class="duel",roomId="duel-id",duel=duel,count=0,updatedAt=1}) end
  local saved=f.rows.index["duel-id"]
  assert(f.sent==2 and f.reserved==0 and f.options.ReservedServerId=="duel-id" and f.options.ReservedServerAccessCode=="" and f.options.ServerInstanceId=="")
  assert(f.options:GetTeleportData().plane.preset==3 and f.options:GetTeleportData().plane.class=="scout","the plane they picked goes along")
  assert(saved.coming["1"] and saved.coming["2"] and saved.duel.sides[2][1].id==2 and f.writes[1].sortKey==0 and f.writes[1].ttl==Config.entry_ttl_seconds)
  assert(f.adapter:destination("rookie",person(nil,7)).roomId=="test-reserved-room","no place for a beginner")
  f.adapter.where={GetAsync=function()return {class="duel",roomId="duel-id",count=1,updatedAt=os.time()}end};assert(f.adapter:find(1)==nil,"nor for a friend")
  f.adapter.privateServerId="duel-id";assert(f.adapter:currentClass()=="duel" and f.adapter.row.duel.size==1)
 end)
 return result
end
return Spec
