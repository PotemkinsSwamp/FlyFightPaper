local Matching=require(game.ServerScriptService.FlyFightPaper.Matchmaking)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
function Spec.run()
 local result,test=Suite.new()
 local function player(count)
  local p=Instance.new("Folder");p.Parent=game.ServerStorage
  return p,{qualification={count=count}}
 end
 test("out of beginner rooms after 3 matches with 15 takedowns, or 5 whatever happened (Alan 2026-12-22); XP does not count",function()
  local function class(counted,finished,takedowns) return Matching.classFor({qualification={count=counted},statistics={matches=finished,eliminations=takedowns},xpMilli=999999999}) end
  assert(Matching.classFor(nil)=="rookie" and class(0,0,0)=="rookie" and class(2,2,400)=="rookie")
  assert(class(3,3,14)=="rookie" and class(3,3,15)=="regular" and class(4,4,0)=="rookie" and class(5,5,0)=="regular")
  assert(class(0,3,15)=="regular" and class(1,5,0)=="regular","matches too quiet to be counted")
 end)
 test("Studio never moves anyone on arrival (it can't change rooms)",function()
  local p,profile=player(5)
  local rooms=Matching.new({view=function()return profile end},{mock=true})
  rooms:arrived(p);assert(rooms.class==nil and next(rooms.transfers)==nil and p:GetAttribute("Routing")==nil);p:Destroy()
 end)
 test("only a tutorial server identifies itself as a tutorial room",function()
  local rooms=Matching.new({},{mock=true})
  assert(not rooms:isTutorialRoom())
  for _,class in ipairs({"rookie","regular","tutorial"}) do
   rooms.class=class;assert(rooms:isTutorialRoom()==(class=="tutorial"))
  end
 end)
 test("tutorial routing refuses mock, loading, unavailable, transferring and tutorial rooms or missing profiles",function()
  local p,profile=player(0)
  local profiles={view=function()return profile end,release=function()error("refused routing released a profile")end}
  local platform={destination=function()error("refused routing requested a destination")end,send=function()error("refused routing sent a player")end}
  for _,state in ipairs({{mock=true},{loading=true},{unavailable=true},{transferring=true},{class="tutorial"},{noProfile=true}}) do
   local transfer=state.transferring and {} or nil
   local rooms=setmetatable({profiles=profiles,platform=platform,mock=state.mock or false,loading=state.loading,
    unavailable=state.unavailable,class=state.class or "rookie",transfers={[p]=transfer}},Matching)
   profiles.view=function()return not state.noProfile and profile or nil end
   assert(rooms:routeTutorial(p)==false and rooms.transfers[p]==transfer)
   assert(p:GetAttribute("Routing")==nil and p:GetAttribute("MenuMessage")==nil)
  end
  p:Destroy()
 end)
 test("Studio isolates a trusted beginner room from graduated profiles",function()
  local a,pa=player(0);local b,pb=player(5)
  b:SetAttribute("Graduated",false)
  local profiles={view=function(_,p)return p==a and pa or pb end}
  local rooms=Matching.new(profiles,{mock=true})
  assert(rooms:admit(a) and rooms.class=="rookie")
  assert(not rooms:admit(b) and rooms.class=="rookie")
  a:Destroy();b:Destroy()
 end)
 test("graduated solo players get a regular room",function()
  local p,profile=player(5)
  local rooms=Matching.new({view=function()return profile end},{mock=true})
  assert(rooms:admit(p) and rooms.class=="regular");p:Destroy()
 end)
 test("a friend in the room keeps anyone there, a brand-new beginner included (Alan 2026-12-03)",function()
  local a,pa=player(5);local b,pb=player(0);local d,pd=player(1);local e,pe=player(5)
  local view={[a]=pa,[b]=pb,[d]=pd,[e]=pe}
  local rooms=Matching.new({view=function(_,p)return view[p] end},{mock=true,friendHere=function(p)return p~=d end})
  assert(rooms:admit(a) and rooms.class=="regular")
  assert(rooms:admit(b),"a brand-new player stays with their friend")
  assert(not rooms:admit(d),"no friend here: beginners stay apart")
  rooms.class="rookie";assert(rooms:admit(e),"a regular stays with a beginner friend too")
  a:Destroy();b:Destroy();d:Destroy();e:Destroy()
 end)
 test("on arrival a player is moved during loading only when the room isn't theirs and no friend keeps them; a beginner with a friend in a players' room is asked",function()
  for _,case in ipairs({
   {count=5,friend=false,room="rookie",want="regular"},{count=0,friend=false,room="rookie",want=nil},
   {count=5,friend=true,room="rookie",want=nil},{count=0,friend=false,room="regular",want="rookie"},
   {count=0,friend=false,room="tutorial",want=nil},{count=5,follow=42,room="rookie",want="friend"},
   {count=5,friend=false,room="regular",want=nil},{count=0,friend=true,room="regular",want=nil,offer=7},
   {count=1,friend=true,room="regular",want=nil},{count=0,follow=42,here=true,room="regular",want=nil,offer=42},
   {count=0,follow=42,here=true,room="rookie",want=nil},{count=0,friend=true,room="rookie",want=nil},
  }) do
   local p,profile=player(case.count);local sent
   local profiles={entries={[p]={}},view=function()return profile end}
   profiles.release=function()profiles.entries[p]=nil end
   local platform={find=function(_,id)assert(id==42);return {class="regular",roomId="friend-room"} end,
    destination=function(_,class)return {class=class}end,send=function(_,_,row,_,data)
     sent=row.roomId=="friend-room" and "friend" or row.class
     assert(data==nil,"an arrival move goes to the menu, not straight to the desk")
    end}
   local rooms=setmetatable({profiles=profiles,platform=platform,mock=false,class=case.room,transfers={},
    friendHere=function()return case.friend and 7 or nil end,following=function()return case.follow or 0 end,playerHere=function()return case.here==true end,joinData=function()return nil end,friendListWait=0},Matching)
   rooms:arrived(p);task.wait(.15)
   assert(sent==case.want,string.format("count %d in a %s room: wanted %s, got %s",case.count,case.room,tostring(case.want),tostring(sent)))
   assert(p:GetAttribute("BeginnerOffer")==case.offer,string.format("count %d in a %s room: asked %s",case.count,case.room,tostring(p:GetAttribute("BeginnerOffer"))))
   p:Destroy()
  end
 end)
 test("a second Play press during the friend lookup can't start a second transfer",function()
  local a,pa=player(5);local b,pb=player(0);local view={[a]=pa,[b]=pb};local release=false
  local rooms=Matching.new({view=function(_,p)return view[p] end},{mock=true,friendHere=function()while not release do task.wait() end return false end})
  assert(rooms:admit(a) and rooms.class=="regular")
  task.spawn(function()rooms:admit(b)end);task.wait()
  assert(not rooms:admit(b),"the overlapping press is refused while the first is still checking")
  release=true;task.wait();a:Destroy();b:Destroy()
 end)
 test("unloaded profiles cannot choose a room",function()
  local p=player(0);p:SetAttribute("Graduated",true)
  local rooms=Matching.new({view=function()return nil end},{mock=true})
  assert(not rooms:admit(p) and rooms.class==nil);p:Destroy()
 end)
 test("live transfer releases the profile before sending and blocks repeat joins",function()
  local p,profile=player(5);local disconnected=false;local sent=false;local order={}
  local entry={account="test"};local profiles={entries={[p]=entry},view=function()return profile end,
   release=function(_,who)assert(who==p);entry.leaving=true;entry.releaseAt=0;disconnected=true;table.insert(order,"pause")end}
  local platform={destination=function()return {class="regular"}end,send=function(_,_,_,_,data)
   assert(profiles.entries[p]==nil and disconnected);sent=true;table.insert(order,"send")
   assert(type(data)=="table" and data.play==true,"a move from Play goes on to the desk in the next room")
  end}
  local rooms=setmetatable({profiles=profiles,platform=platform,mock=false,class="rookie",transfers={}},Matching)
  assert(not rooms:admit(p));assert(not rooms:admit(p))
  task.wait(.05);assert(entry.leaving and entry.releaseAt==0 and disconnected and not sent)
  profiles.entries[p]=nil;task.wait(.15)
  assert(sent and order[1]=="pause" and order[2]=="send");p:Destroy()
 end)
 test("live tutorial routing waits for the final save and transfers only once, including replay",function()
  for _,count in ipairs({0,5}) do
   local p,profile=player(count);local entry={};local destinations=0;local released=0;local sent=0;local order={}
   local destination={class="tutorial",accessCode="private-tutorial",roomId="private-room"}
   local profiles={entries={[p]=entry},view=function()return profile end,release=function(_,who)
    assert(who==p);released+=1;entry.leaving=true;table.insert(order,"release")
   end}
   local platform={destination=function(_,class)
    assert(class=="tutorial");destinations+=1;table.insert(order,"destination");return destination
   end,send=function(_,who,row,canSend)
    assert(who==p and row==destination and profiles.entries[p]==nil and released==1 and canSend())
    sent+=1;table.insert(order,"send")
   end}
   local rooms=setmetatable({profiles=profiles,platform=platform,mock=false,class=Matching.classFor(profile),transfers={}},Matching)
   assert(rooms:routeTutorial(p)==true and rooms:routeTutorial(p)==false and not rooms:admit(p))
   assert(p:GetAttribute("Routing")==true and p:GetAttribute("MenuMessage")=="Opening your practice room. Saving first.")
   task.wait(.05);assert(destinations==1 and released==1 and entry.leaving and sent==0)
   profiles.entries[p]=nil;task.wait(.15)
   assert(sent==1 and destinations==1 and released==1 and order[1]=="destination" and order[2]=="release" and order[3]=="send")
   assert(not rooms:routeTutorial(p));p:Destroy()
  end
 end)
 test("admission leaves a tutorial room for the player's experience class without checking friends",function()
  for _,count in ipairs({0,1,5}) do
   local p,profile=player(count);local requested;local sent=0;local released=0
   local profiles={entries={[p]={}},view=function()return profile end}
   profiles.release=function()released+=1;profiles.entries[p]=nil end
   local platform={destination=function(_,class)requested=class;return {class=class}end,
    send=function(_,who,row,canSend)assert(who==p and row.class==Matching.classFor(profile) and canSend());sent+=1 end}
   local rooms=setmetatable({profiles=profiles,platform=platform,mock=false,class="tutorial",transfers={},friendListWait=0,
    friendHere=function()error("tutorial rooms cannot keep friends")end},Matching)
   assert(not rooms:admit(p));task.wait()
   assert(requested==Matching.classFor(profile) and sent==1 and released==1 and rooms:isTutorialRoom())
   p:Destroy()
  end
 end)
 test("a failed destination keeps the loaded profile and permits retry",function()
  for _,tutorial in ipairs({false,true}) do
   local p,profile=player(5);local entry={account="test"};local attempts=0
   local profiles={entries={[p]=entry},view=function()return profile end}
   local rooms=setmetatable({profiles=profiles,mock=false,class="rookie",transfers={},platform={destination=function()attempts+=1;error("unavailable")end}},Matching)
   for attempt=1,2 do
    if tutorial then assert(rooms:routeTutorial(p)) else assert(not rooms:admit(p)) end;task.wait()
    assert(attempts==attempt and not rooms.transfers[p] and not entry.leaving and profiles.entries[p]==entry and not p:GetAttribute("Routing"))
   end
   p:Destroy()
  end
 end)
 test("a failed send reloads the released profile instead of creating defaults",function()
  local p=player(5);local reloaded=false
  local profiles={entries={},load=function(_,who)assert(who==p);reloaded=true end}
  local rooms=setmetatable({profiles=profiles,transfers={[p]=true}},Matching)
  rooms:failed(p);assert(reloaded and not p:GetAttribute("Routing"));p:Destroy()
 end)
 test("a save timeout clears routing, waits to reload, and never sends a late transfer",function()
  for _,tutorial in ipairs({false,true}) do
   for _,savedAtDeadline in ipairs({false,true}) do
    local p,profile=player(5);local now=100;local sent=0;local loads=0;local entry={}
    local profiles={entries={[p]=entry},view=function()return profile end,release=function()entry.leaving=true end}
    profiles.load=function(_,who)loads+=1;profiles.entries[who]={loaded=true}end
    local rooms=setmetatable({profiles=profiles,mock=false,class="rookie",transfers={},now=function()return now end,
     platform={destination=function(_,class)return {class=class}end,send=function()sent+=1 end}},Matching)
    if tutorial then assert(rooms:routeTutorial(p)) else assert(not rooms:admit(p)) end
    task.wait(.05);now=159.9;task.wait(.15)
    assert(rooms.transfers[p] and sent==0 and loads==0)
    now=160;if savedAtDeadline then profiles.entries[p]=nil end;task.wait(.15)
    local timedOut=not rooms.transfers[p] and p:GetAttribute("Routing")==false and p:GetAttribute("MenuMessage")=="Room transfer timed out. Your progress is safe. Try Play again."
    local held=savedAtDeadline or (profiles.entries[p]==entry and loads==0)
    profiles.entries[p]=nil;task.wait(.15);p:Destroy()
    assert(timedOut and held and sent==0 and loads==1)
   end
  end
 end)
 test("a deadline crossed while refreshing the room prevents the actual send",function()
  local p,profile=player(5);local now=0;local sent=false;local loaded=false
  local profiles={entries={[p]={}},view=function()return profile end,load=function()loaded=true end}
  profiles.release=function()profiles.entries[p]=nil end
  local rooms=setmetatable({profiles=profiles,mock=false,class="rookie",transfers={},now=function()return now end,
   platform={destination=function()return {class="regular"}end,send=function(_,_,_,canSend)
    now=60;assert(canSend and canSend());sent=true
   end}},Matching)
  rooms:admit(p);task.wait()
  assert(not sent and loaded and not rooms.transfers[p] and not p:GetAttribute("Routing"))
  assert(p:GetAttribute("MenuMessage")=="Room transfer timed out. Your progress is safe. Try Play again.");p:Destroy()
 end)
 -- A graduated player in a beginner's room presses Play, so is sent on; the clock is ours, the save is let go at once.
 local function moving(options)
  options=options or {}
  local m={now=100,sends={},asked=0,released=0,loads=0};local p,profile=player(5);m.p=p
  local profiles={entries={[p]={}},view=function()return profile end,release=function(self,who)m.released+=1;self.entries[who]=nil end,
   load=function(self,who)m.loads+=1;self.entries[who]={}end}
  m.rooms=setmetatable({profiles=profiles,mock=false,class="rookie",transfers={},now=function()return m.now end,friendHere=function()return nil end,
   following=function()return options.friend and 42 or 0 end,playerHere=function()return false end,joinData=function()return nil end,
   platform={find=function()return {class="regular",jobId="friend-room"}end,destination=function(_,class)m.asked+=1;return {class=class,jobId="room-"..m.asked}end,
    send=function(_,_,row,canSend,data)assert(canSend() and data.play==true);table.insert(m.sends,row.jobId);if options.throw then error("refused at once") end end}},Matching)
  assert(not m.rooms:admit(p));task.wait(.15)
  function m.at(seconds)m.now=100+seconds;task.wait(.25)end
  function m.refuse(why)m.rooms:refused(p,Enum.TeleportResult[why]);task.wait(.25)end
  function m.atMenu()return m.rooms.transfers[p]==nil and p:GetAttribute("Routing")==false and p:GetAttribute("MenuMessage")=="Couldn't connect. Your progress is safe. Press Play." and m.loads==1 end
  function m.onTheWay(sends)return m.rooms.transfers[p]~=nil and p:GetAttribute("Routing")==true and #m.sends==sends and m.loads==0 and m.released==1 end
  return m
 end
 test("a move still stuck after 25 s goes once more to a fresh server, then the menu with a note (Alan 2026-12-22)",function()
  local m=moving();assert(m.onTheWay(1))
  m.at(24.9);assert(m.onTheWay(1),"a slow move is left alone")
  m.at(25);assert(m.onTheWay(2) and m.sends[1]=="room-1" and m.sends[2]=="room-2","a server is asked for afresh; the save isn't handed over twice")
  assert(not m.rooms:admit(m.p) and #m.sends==2,"a press of Play meanwhile starts nothing")
  m.at(49.9);assert(m.onTheWay(2))
  m.at(50.1);assert(m.atMenu() and #m.sends==2,"two failures: the menu, the save loaded back once")
  m.p:Destroy()
 end)
 test("a move Roblox refuses goes once more, after a short wait (longer when Roblox says too many requests), then the menu",function()
  for why,wait in pairs({Failure=1,GameFull=1,Flooded=15}) do
   local m=moving();m.refuse(why);assert(m.onTheWay(1),why)
   m.at(wait-.1);assert(m.onTheWay(1),why.." sent again too soon")
   m.at(wait);assert(m.onTheWay(2),why.." not sent again")
   m.refuse("Failure");assert(m.atMenu() and #m.sends==2,why);m.p:Destroy()
  end
  local m=moving({throw=true});m.at(1);assert(m.atMenu() and #m.sends==2,"a send that errors counts as refused");m.p:Destroy()
 end)
 test("'already moving' is no failure, and a player who has gone is let be",function()
  local m=moving();m.at(25);m.refuse("IsTeleporting");assert(m.onTheWay(2))
  m.p.Parent=nil;task.wait(.25);assert(m.rooms.transfers[m.p]==nil and m.loads==0);m.at(60);assert(#m.sends==2 and m.loads==0);m.p:Destroy()
 end)
 test("the second try to a friend goes to the friend's room again, not another",function()
  local m=moving({friend=true});m.at(25);assert(m.onTheWay(2) and m.asked==0 and m.sends[1]=="friend-room" and m.sends[2]=="friend-room");m.p:Destroy()
 end)
 test("the beginner's answer: join friend keeps them; beginner match moves them to a room of their own, carrying the friend",function()
  local p,profile=player(0);local requested,data
  local profiles={entries={[p]={}},view=function()return profile end}
  profiles.release=function()profiles.entries[p]=nil end
  local rooms=setmetatable({profiles=profiles,mock=false,class="regular",transfers={},platform={destination=function(_,class)requested=class;return {class=class,accessCode="own"} end,
   send=function(_,_,row,_,d)assert(row.accessCode=="own");data=d end}},Matching)
  rooms:beginnerChoice(p,"beginner");task.wait(.15)
  assert(requested==nil,"no question asked, no move: a client can't ask for one unasked")
  p:SetAttribute("BeginnerOffer",42);rooms:beginnerChoice(p,"friend");task.wait(.15)
  assert(p:GetAttribute("BeginnerOffer")==nil and requested==nil and next(rooms.transfers)==nil)
  p:SetAttribute("BeginnerOffer",42);rooms:beginnerChoice(p,"beginner");task.wait(.15)
  assert(p:GetAttribute("BeginnerOffer")==nil and requested=="rookie" and p:GetAttribute("MenuMessage")=="Opening your beginner match. Saving first.")
  assert(data and data.play==true and data.friend==42 and data.count==0,"straight on to the desk, the friend to go back to")
  p:Destroy()
 end)
 test("Studio answers the beginner match with a note, not a move",function()
  local p,profile=player(0);p:SetAttribute("BeginnerOffer",42)
  local rooms=Matching.new({view=function()return profile end},{mock=true})
  rooms:beginnerChoice(p,"beginner")
  assert(p:GetAttribute("BeginnerOffer")==nil and next(rooms.transfers)==nil and p:GetAttribute("MenuMessage"):find("Studio"));p:Destroy()
 end)
 test("in the beginner's own room the friend they left waits until that match counts, then Play takes them back",function()
  local p,profile=player(0);local found=0;local sent
  local profiles={entries={[p]={}},view=function()return profile end}
  profiles.release=function()profiles.entries[p]=nil end
  local rooms=setmetatable({profiles=profiles,mock=false,class="rookie",transfers={},following=function()return 0 end,playerHere=function()return false end,
   joinData=function()return {play=true,friend=42,count=0} end,friendHere=function()return nil end,
   platform={find=function(_,id)assert(id==42);found+=1;return {class="regular",jobId="friend-room"} end,send=function(_,_,row,_,d)sent=row.jobId=="friend-room" and d and d.play end}},Matching)
  profile.friends={invitedBy=42}
  rooms:arrived(p);task.wait(.1);assert(found==0 and sent==nil,"not sent straight back, even by the invite")
  assert(rooms:admit(p) and found==0,"Play starts the beginner match here")
  profile.qualification.count=1
  assert(not rooms:admit(p));task.wait(.15)
  assert(found==1 and sent==true,"after it counts: off to the friend, on to the desk");p:Destroy()
 end)
 test("only friends share a beginner's room: a lone beginner joins a friend already in one, with no question",function()
  for _,case in ipairs({
   {rows={[5]={class="rookie",accessCode="friend-room"}},want="friend-room"},
   {rows={[5]={class="regular",jobId="players-room"}},want="own"}, -- (a friend in a players' room: they came alone)
   {rows={[6]={class="rookie",accessCode="stranger-room"}},want="own"}, -- (the device's list said 6; not a friend)
   {rows={},want="own"},{rows={[5]={class="rookie",accessCode="friend-room"}},press=true,want="friend-room"},
  }) do
   local p,profile=player(0);local sent,data
   local profiles={entries={[p]={}},view=function()return profile end}
   profiles.release=function()profiles.entries[p]=nil end
   local rooms=setmetatable({profiles=profiles,mock=false,class="regular",transfers={},following=function()return 0 end,joinData=function()return nil end,
    friendHere=function()return nil end,isFriend=function(_,id)return id==5 end,friendListWait=1,
    platform={find=function(_,id)return case.rows[id] end,destination=function(_,class)assert(class=="rookie");return {class="rookie",accessCode="own"} end,
     send=function(_,_,row,_,d)sent=row.accessCode or row.jobId;data=d end}},Matching)
   task.delay(.2,function()rooms:friendsPlaying(p,{6,5,"x",-1})end) -- (the device's list arrives a moment later)
   if case.press then assert(not rooms:admit(p)) else rooms:arrived(p) end
   task.wait(.15)
   assert(sent==case.want,"wanted "..case.want..", got "..tostring(sent))
   assert(p:GetAttribute("BeginnerOffer")==nil and (case.press==true)==(data~=nil and data.play==true))
   p:Destroy()
  end
 end)
 test("a duel's own server moves nobody on arrival, a beginner or a friend's guest neither; Play there goes on to a players' or beginner room",function()
  for _,case in ipairs({{count=5,want="regular"},{count=0,want="rookie"}}) do
   local p,profile=player(case.count);local sent,data
   local profiles={entries={[p]={}},view=function()return profile end}
   profiles.release=function()profiles.entries[p]=nil end
   local rooms=setmetatable({profiles=profiles,mock=false,class="duel",transfers={},friendListWait=0,following=function()return 42 end,playerHere=function()return true end,
    friendHere=function()return 7 end,joinData=function()return nil end,platform={find=function()return nil end,destination=function(_,class)return {class=class}end,send=function(_,_,row,_,d)sent=row.class;data=d end}},Matching)
   rooms:arrived(p);task.wait(.15);assert(sent==nil and next(rooms.transfers)==nil and p:GetAttribute("BeginnerOffer")==nil)
   assert(not rooms:admit(p));task.wait(.15);assert(sent==case.want and data.play==true,"went to "..tostring(sent));p:Destroy()
  end
 end)
 test("to a duel's own server: the save first, the room's row says who it is for, and a move that fails ends in the menu",function()
  local p,profile=player(0);local now,sends,loads=100,{},0
  local profiles={entries={[p]={}},view=function()return profile end,load=function(self,who)loads+=1;self.entries[who]={}end}
  profiles.release=function()profiles.entries[p]=nil end
  local duel={size=1,sides={{{id=1,name="A"}},{{id=2,name="B"}}}}
  local rooms=setmetatable({profiles=profiles,mock=true,class="regular",transfers={},now=function()return now end,platform={destination=function()error("no other room for a duel")end,send=function(_,_,row,_,d)
   assert(profiles.entries[p]==nil and row.class=="duel" and row.roomId=="the-room" and row.duel==duel and d.duel.id=="the-room" and d.duel.sides[2][1]==2 and d.play==nil);table.insert(sends,row)
  end}},Matching)
  assert(not rooms:toDuel(p,"the-room",duel),"never in Studio");rooms.mock=false
  assert(rooms:toDuel(p,"the-room",duel) and not rooms:toDuel(p,"the-room",duel));task.wait(.15);assert(#sends==1)
  now=125;task.wait(.25);assert(#sends==2,"once more, the same room")
  now=151;task.wait(.25);assert(#sends==2 and not rooms.transfers[p] and loads==1 and p:GetAttribute("Routing")==false);p:Destroy()
 end)
 return result
end
return Spec
