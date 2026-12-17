local Voice=require(game.ServerScriptService.FlyFightPaper.VoiceService)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
local function person(id)
 local a={}
 return {UserId=id,SetAttribute=function(_,k,v)a[k]=v end,GetAttribute=function(_,k)return a[k] end}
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
 test("nobody is heard by a player who has no Mute button yet, who can still be heard",function()
  local v,a,b=Voice.new(),person(1),person(2)
  local people={[a]={here=true},[b]={here=true,buttons=false}}
  assert(heard(v,a,people,false,0)=="" and heard(v,b,people,false,0)=="1")
  people[b].buttons=true;assert(heard(v,a,people,false,0)=="2")
 end)
 return result
end
return Spec
