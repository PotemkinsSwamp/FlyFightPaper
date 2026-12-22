local Voice=require(game.ServerScriptService.FlyFightPaper.VoiceService)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
local function person(id)
 local a={}
 return {UserId=id,SetAttribute=function(_,k,v)a[k]=v end,GetAttribute=function(_,k)return a[k] end,
  FindFirstChildWhichIsA=function(self,class)return class=="AudioDeviceInput" and self.mic or nil end}
end
-- Who hears `who`'s microphone after a step, as "2,3".
-- (made-up players get a made-up microphone: Roblox's own one takes only a real Player)
local function heard(voice,who,people,teamRound,now)
 for one,is in people do
  voice.microphones[one]=voice.microphones[one] or {heard=""}
  if is.buttons==nil then is.buttons=true end
 end
 voice:step(people,teamRound,now);return voice.microphones[who].heard
end
function Spec.run()
 local result,test=Suite.new()
 test("everyone in the match hears everyone in a free-for-all and the break; the menu hears nobody",function()
  local v,a,b,c=Voice.new(),person(1),person(2),person(3)
  local people={[a]={here=true,team="team:1"},[b]={here=true,team="team:2"},[c]={here=false}}
  assert(heard(v,a,people,false,0)=="2" and heard(v,b,people,false,0)=="1" and heard(v,c,people,false,0)=="")
 end)
 test("a team round: your team, and a folded enemy for 5 s only if the one speaking said yes",function()
  local v,a,b,c=Voice.new(),person(1),person(2),person(3)
  local people={[a]={here=true,team="team:1",enemies=true},[b]={here=true,team="team:1"},[c]={here=true,team="team:2",enemies=nil}}
  assert(heard(v,a,people,true,0)=="2" and heard(v,c,people,true,0)=="")
  v:fold(a,c,0)
  assert(heard(v,a,people,true,4.9)=="2,3" and heard(v,c,people,true,4.9)=="") -- c never answered: nobody hears c
  people[c].enemies=true;assert(heard(v,c,people,true,4.9)=="1")
  people[c].enemies=false;assert(heard(v,c,people,true,4.9)=="")
  assert(heard(v,a,people,true,5)=="2")
 end)
 test("no team yet is nobody's teammate",function()
  local v,a,b=Voice.new(),person(1),person(2)
  assert(heard(v,a,{[a]={here=true},[b]={here=true}},true,0)=="")
 end)
 test("mute and mute all silence a pilot for you alone, and come off again",function()
  local v,a,b,c=Voice.new(),person(1),person(2),person(3)
  local people={[a]={here=true},[b]={here=true},[c]={here=true}}
  v:mute(b,"1",true);assert(heard(v,a,people,false,0)=="3" and heard(v,b,people,false,0)=="1,3")
  assert(b:GetAttribute("Muted")==",1,")
  v:mute(b,"1",false);assert(heard(v,a,people,false,0)=="2,3" and b:GetAttribute("Muted")==nil)
  v:mute(b,"all",true);assert(heard(v,a,people,false,0)=="3" and heard(v,c,people,false,0)=="1" and b:GetAttribute("MutedAll"))
  v:mute(b,"all",false);assert(heard(v,a,people,false,0)=="2,3" and not b:GetAttribute("MutedAll"))
 end)
 test("a move to another room keeps mutes and Mute all; bots and broken notes are left behind",function()
  local old,new,a,b,c=Voice.new(),Voice.new(),person(1),person(2),person(3)
  old:mute(b,"1",true);old:mute(b,"bot-mix:4",true);old:mute(c,"all",true)
  local b2,c2=person(2),person(3) -- the next room's own copies of the two
  new:unpack(b2,Voice.pack(b,{play=true}));new:unpack(c2,Voice.pack(c,{}))
  local people={[a]={here=true},[b2]={here=true},[c2]={here=true}}
  assert(heard(new,a,people,false,0)=="" and heard(new,b2,people,false,0)=="1")
  assert(b2:GetAttribute("Muted")==",1," and not b2:GetAttribute("MutedAll") and c2:GetAttribute("MutedAll"))
  new:mute(b2,"1",false);new:mute(c2,"all",false);assert(heard(new,a,people,false,0)=="2,3")
  for _,note in ipairs({false,"x",{},{muted=5,mutedAll="yes"}}) do new:unpack(a,note) end
  assert(a:GetAttribute("Muted")==nil and a:GetAttribute("MutedAll")==nil)
 end)
 test("nobody is heard by a player who has no Mute button yet, who can still be heard",function()
  local v,a,b=Voice.new(),person(1),person(2)
  local people={[a]={here=true},[b]={here=true,buttons=false}}
  assert(heard(v,a,people,false,0)=="" and heard(v,b,people,false,0)=="1")
  people[b].buttons=true;assert(heard(v,a,people,false,0)=="2")
 end)
 test("Roblox's own microphone, whenever it comes or is made anew, gets the list at once, its owner on it",function()
  local v,a,b=Voice.new(),person(1),person(2)
  local people={[a]={here=true},[b]={here=true}}
  local function microphone()return{sent=0,SetUserIdAccessList=function(self,ids)self.ids,self.sent=table.concat(ids,","),self.sent+1 end}end
  heard(v,a,people,false,0) -- none yet
  a.mic=microphone();heard(v,a,people,false,0);heard(v,a,people,false,0)
  assert(a.mic.AccessType==Enum.AccessModifierType.Allow and a.mic.ids=="2,1" and a.mic.sent==1)
  people[b].here=false;heard(v,a,people,false,0);assert(a.mic.ids=="1") -- (nobody else hears a player alone)
  a.mic=microphone();heard(v,a,people,false,0);assert(a.mic.AccessType==Enum.AccessModifierType.Allow and a.mic.ids=="1")
 end)
 return result
end
return Spec
