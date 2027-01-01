local Run=game:GetService("RunService")
local Beginner=require(game.ReplicatedStorage.FlyFightPaper.Shared.BeginnerRules)
local Config=require(game.ReplicatedStorage.FlyFightPaper.Generated.Server).routing
local LoadLog=require(script.Parent.LoadLog)
local Telemetry=require(script.Parent.Telemetry) -- room moves are written beside the joins (tutorial room bug, Alan 2026-10-28)
local TRANSFER_TIMEOUT=60 -- Bound the save wait so Play cannot stay stuck on routing.
-- A move that doesn't take the player goes once more, then the menu (Alan 2026-12-22, docs/decisions/2026-12-22-a-stuck-move-retries-once-then-the-menu.md).
local TRIES=2
local STUCK_SECONDS=25 -- a player still here this long after a send is stuck (the slowest good move seen took 20)
local AGAIN_SECONDS,FLOODED_SECONDS=1,15 -- before sending a refused player again; "too many requests" needs longer (Roblox's own example)
local FRIEND_LIST_WAIT=4 -- seconds a lone beginner's move waits for their device's list of friends playing (friendsPlaying)
local FAILED_MESSAGE="Couldn't connect. Your progress is safe. Press Play."
local TIMEOUT_MESSAGE="Room transfer timed out. Your progress is safe. Try Play again."
local Service={};Service.__index=Service
-- The matchmaking mix (Alan 2026-12-20, docs/decisions/2026-12-20-matchmaking-mix.md): public rooms are players' rooms
-- ("regular"), filled by Roblox's own matchmaking, so anyone past beginner never moves. A beginner who came alone is
-- moved, while their first loading screen is still up (arrived), to a beginner room ("rookie", reserved): one where other beginners are
-- already flying, at most 6 people, else a new one that the next beginner comes into (Alan 2026-12-29, MatchmakingAdapter:openRoom).
-- They fight each other; bots have the other seats. Whoever is done with beginner matches goes to a players' room as the next match
-- starts (admit), the others stay. A beginner with a friend in a players' room is asked first (offer). A player with a
-- friend in the room stays, whatever either one's level. A lone beginner whose friend is already in a beginner room goes there, with no
-- question. Play still checks (admit), as the back-up.
function Service.classFor(profile)
 return Beginner.graduated(profile) and "regular" or "rookie"
end
function Service:isTutorialRoom()
 return self.class=="tutorial"
end
-- A room opened for somebody in particular, a lesson's or a duel's: no place to play matches in, whoever is there.
local function apart(self) return self.class=="tutorial" or self.class=="duel" end
-- A friend in this room: their account number, or nil.
local function anyFriendHere(player)
 if not player:IsA("Player") then return nil end
 for _,other in ipairs(game:GetService("Players"):GetPlayers()) do
  if other~=player then
   local ok,friend=pcall(player.IsFriendsWith,player,other.UserId)
   if ok and friend then return other.UserId end
  end
 end
 return nil
end
function Service.new(profiles,options)
 options=options or {}
 local mock=options.mock;if mock==nil then mock=Run:IsStudio() or game.PlaceId==0 end
 local self=setmetatable({profiles=profiles,mock=mock,transfers={},loading=not mock,friendHere=options.friendHere or anyFriendHere,now=options.monotonic or os.clock},Service)
 if not mock then
  self.platform=options.platform or require(script.Parent.MatchmakingAdapter).new()
  self.platform:onFailure(function(player,result,message)LoadLog.note(player,"move failed: "..tostring(result).." "..tostring(message));pcall(Telemetry.event,player,"RoomMove",1,"Step - failed","Why - "..tostring(result));self:refused(player,result)end)
  task.spawn(function()
   local attempt=0
   while self.loading or self.unavailable do
    attempt+=1
    local ok,class=pcall(function()return self.platform:currentClass()end)
    -- What this room thinks it is, shown in each join's log entry ("public", "rookie", "tutorial", or the error).
    game.ReplicatedStorage.FlyFightPaper:SetAttribute("RoomClass",ok and (class or "public") or "error "..tostring(class):sub(1,80))
    if ok then self.class=class or "regular";self.loading=false;self.unavailable=false;return end -- (no class: a public room)
    if attempt>=Config.discovery_failure_attempts then self.loading=false;self.unavailable=true end
    task.wait(math.min(Config.discovery_retry_max_seconds,2^math.min(attempt-1,Config.discovery_retry_exponent_cap)))
   end
  end)
  task.spawn(function()
   while true do
    -- (paused for a lone player's Crash Course: still on the list, whoever comes in starts its match beside it: Runtime:join)
    local paused=game.ReplicatedStorage.FlyFightPaper:GetAttribute("DevTutorialRoom")
    for _,player in game:GetService("Players"):GetPlayers() do if player:GetAttribute("OwnLesson")~=nil then paused=false end end
    if self.class and not self:isTutorialRoom() and not paused then pcall(function()self.platform:advertise(self.class)end) end
    task.wait(Config.advertise_seconds)
   end
  end)
 end
 return self
end
-- Roblox refused a move after taking it: transferPlayer, watching, sends again or gives up. "Already moving" is its answer
-- to a second send while the first is only slow: keep waiting.
function Service:refused(player,result)
 local transfer=self.transfers[player]
 if transfer and result~=Enum.TeleportResult.IsTeleporting then transfer.refused=result end
end
function Service:failed(player,message)
 if not self.transfers[player] then return end
 self.transfers[player]=nil;player:SetAttribute("Routing",false)
 player:SetAttribute("MenuMessage",message or FAILED_MESSAGE)
 local e=self.profiles.entries[player]
 if player.Parent and not e then self.profiles:load(player)
 elseif player.Parent and (e.leaving or e.closing) then
  task.spawn(function()
   while self.profiles.entries[player]==e and player.Parent do task.wait(Config.transfer_poll_seconds) end
   if player.Parent and not self.profiles.entries[player] then self.profiles:load(player) end
  end)
 end
end
-- fixed: a known room (a friend's), else the platform picks one. data: teleport data for the next room ({play=true}:
-- the move came from Play, so the next room goes straight on to the desk, not the menu: first visit piece 2's back-up).
local function transferPlayer(self,player,class,message,fixed,data)
 local transfer={};self.transfers[player]=transfer;player:SetAttribute("Routing",true);player:SetAttribute("MenuMessage",message)
 task.spawn(function()
  local now=self.now or os.clock;local deadline=now()+TRANSFER_TIMEOUT
  local ok,destination=pcall(function()return fixed or self.platform:destination(class,player)end)
  if self.transfers[player]~=transfer then return end
  if not ok then LoadLog.note(player,"no room for "..class..": "..tostring(destination));pcall(Telemetry.event,player,"RoomMove",1,"Step - no room","To - "..class);self:failed(player);return end
  LoadLog.note(player,"moving to "..class);pcall(Telemetry.event,player,"RoomMove",1,"Step - sending","To - "..class)
  if now()>=deadline then self:failed(player,TIMEOUT_MESSAGE);return end
  local e=self.profiles.entries[player]
  if not e then self:failed(player);return end
  self.profiles:release(player)
  -- Wait for ProfileStore to confirm the final save before transferring.
  while self.transfers[player]==transfer and self.profiles.entries[player] and player.Parent and now()<deadline do task.wait(Config.transfer_poll_seconds) end
  if self.transfers[player]~=transfer then return end
  if not player.Parent then self.transfers[player]=nil;return end
  if now()>=deadline then self:failed(player,TIMEOUT_MESSAGE);return end
  -- Waits, unless the player leaves, the move is called off or Roblox refuses it.
  local function hold(seconds)
   local till=now()+seconds
   while self.transfers[player]==transfer and player.Parent and not transfer.refused and now()<till do task.wait(Config.transfer_poll_seconds) end
  end
  for try=1,TRIES do
   if try>1 then
    -- The save is already handed over: only a server is asked for afresh (a friend's room stays that room).
    local why=transfer.refused;transfer.refused=nil
    if why then hold(why==Enum.TeleportResult.Flooded and FLOODED_SECONDS or AGAIN_SECONDS) end
    if self.transfers[player]==transfer and player.Parent then
     LoadLog.note(player,"moving to "..class.." again");pcall(Telemetry.event,player,"RoomMove",1,"Step - second try","Why - "..(why and "refused" or "stuck"))
     deadline=now()+STUCK_SECONDS;transfer.refused=nil
     ok,destination=pcall(function()return fixed or self.platform:destination(class)end) -- (no player given: a beginner gets a room of their own now)
     if not ok then LoadLog.note(player,"no room for "..class..": "..tostring(destination));break end
    end
   end
   local sent,err=pcall(function()self.platform:send(player,destination,function()return self.transfers[player]==transfer and player.Parent and now()<deadline end,data)end)
   if not sent and self.transfers[player]==transfer and player.Parent then
    LoadLog.note(player,"send failed: "..tostring(err));pcall(Telemetry.event,player,"RoomMove",1,"Step - send failed","To - "..class)
    if now()>=deadline then self:failed(player,TIMEOUT_MESSAGE);return end
    transfer.refused=transfer.refused or Enum.TeleportResult.Failure
   end
   hold(STUCK_SECONDS)
   if self.transfers[player]~=transfer then return end
   if not player.Parent then self.transfers[player]=nil;return end -- (gone: moved, or left the game)
  end
  self:failed(player)
 end)
 return true
end
-- A beginner by themselves in their own room: a lesson can be had right here (RoundRuntime:lessonRoom).
function Service:alone(player)
 return self.class=="rookie" and not self.transfers[player] and #game:GetService("Players"):GetPlayers()==1
end
function Service:routeTutorial(player)
 if self.mock or self.loading or self.unavailable or self.transfers[player] or self:isTutorialRoom() or not self.profiles:view(player) then return false end
 return transferPlayer(self,player,"tutorial","Opening your practice room. Saving first.")
end
-- To a duel's own server (DuelLobby): every one of its people by themselves to the same id; the first opens it. duel: { size, sides = two lists
-- of { id, name, ... } } goes into the room's row, where that server reads who it is for; the teleport data only tells their screens.
function Service:toDuel(player,id,duel)
 if self.mock or self.transfers[player] or not self.profiles:view(player) then return false end
 local sides={{},{}}
 for side,list in duel.sides do for _,who in list do table.insert(sides[side],who.id) end end
 return transferPlayer(self,player,"duel","Opening your duel. Saving first.",{class="duel",roomId=id,duel=duel,count=0,updatedAt=os.time()},{duel={id=id,sides=sides,size=duel.size}})
end
-- The friends this player's device says are playing this game (only the player's own device may ask Roblox; the server
-- checks each before using it, friendsRoom): up to 50 account numbers, once a visit.
function Service:friendsPlaying(player,ids)
 self.playing=self.playing or setmetatable({},{__mode="k"})
 if type(ids)~="table" or self.playing[player] then return end
 local list={}
 for i,id in ipairs(ids) do if i>50 then break end;if type(id)=="number" and id>0 and id%1==0 then table.insert(list,id) end end
 self.playing[player]=list
end
-- A friend's beginner room with space, or nil. Waits a moment for the device's list (sent as the game starts).
local function friendsRoom(self,player)
 local deadline=os.clock()+(self.friendListWait or FRIEND_LIST_WAIT)
 while not (self.playing and self.playing[player]) and player.Parent and os.clock()<deadline do task.wait(.1) end
 local isFriend=self.isFriend or function(p,id)local ok,yes=pcall(p.IsFriendsWith,p,id);return ok and yes end
 for _,id in ipairs(self.playing and self.playing[player] or {}) do
  local found,row=pcall(function()return self.platform:find(id)end)
  if found and row and row.class=="rookie" and isFriend(player,id) then return row end
 end
 return nil
end
local function here(self,id) return (self.playerHere or function(i)return game:GetService("Players"):GetPlayerByUserId(i)~=nil end)(id) end
-- A beginner who left a friend for one beginner match (beginnerChoice) carries {friend=, count=} in the move's teleport data.
local function leftFriend(self,player)
 local data=(self.joinData or function(p)return p:IsA("Player") and p:GetJoinData().TeleportData end)(player)
 return type(data)=="table" and type(data.friend)=="number" and data.friend>0 and type(data.count)=="number" and data or nil
end
-- The friend a player came to fly with: the one they followed in (Roblox's Join); after the beginner match they left a
-- friend for, that friend (never before it counts); else, while still a beginner, the one whose invite brought them
-- (Alan 2026-11-30). 0 if none.
local function cameFor(self,player,profile)
 local follow=(self.following or function(p)return p:IsA("Player") and p.FollowUserId or 0 end)(player) or 0
 if follow>0 then return follow end
 local left=leftFriend(self,player)
 if left then return profile.qualification.count>left.count and left.friend or 0 end
 return Service.classFor(profile)=="rookie" and type(profile.friends)=="table" and profile.friends.invitedBy or 0
end
-- A beginner with a friend in a players' room (Alan 2026-12-20): "we recommend playing one beginner match to learn the
-- game before joining other players". BeginnerOffer (the friend's account number) puts the question on their screen
-- (client BeginnerMatch); only before their first counted match, as it recommends one.
function Service:offer(player,profile,friend)
 if profile.qualification.count==0 and type(friend)=="number" then player:SetAttribute("BeginnerOffer",friend) end
end
-- The answer: "beginner" moves them to a room of their own, straight on to the desk, carrying the friend to go back to;
-- anything else ("friend") keeps them here.
function Service:beginnerChoice(player,choice)
 local friend=player:GetAttribute("BeginnerOffer");local profile=self.profiles:view(player)
 if type(friend)~="number" or not profile then return end
 player:SetAttribute("BeginnerOffer",nil)
 if choice~="beginner" or self.transfers[player] then return end
 if self.mock then player:SetAttribute("MenuMessage","Studio can't change rooms. Live, this opens your beginner match.");return end
 transferPlayer(self,player,"rookie","Opening your beginner match. Saving first.",nil,{play=true,friend=friend,count=profile.qualification.count})
end
-- A player's save has loaded here, their first loading screen still up (Alan 2026-12-03: a move then is one longer
-- loading screen, not a second one): off to the friend they came for, else to a room of their class unless a friend is
-- here; a beginner with a friend in a players' room is asked (offer). Nothing in Studio, in a tutorial or duel room, or while
-- this room's class is unknown. No {play=true}: they never pressed Play.
function Service:arrived(player)
 local profile=self.profiles:view(player)
 if not profile or self.mock or self.loading or self.unavailable or apart(self) or self.transfers[player] then return end
 local by=cameFor(self,player,profile)
 local withFriend=by>0 and here(self,by)
 if by>0 and not withFriend then
  local found,row=pcall(function()return self.platform:find(by)end)
  if found and row and player.Parent and not self.transfers[player] then transferPlayer(self,player,row.class,"Flying to your friend.",row);return end
 end
 local class=Service.classFor(profile)
 local friend=withFriend and by or class~=self.class and (self.friendHere or anyFriendHere)(player)
 if not player.Parent or self.transfers[player] then return end
 if class=="rookie" and self.class~="rookie" and friend then self:offer(player,profile,friend);return end
 if class==self.class or friend then return end
 local room=class=="rookie" and friendsRoom(self,player)
 if not player.Parent or self.transfers[player] then return end
 if room then transferPlayer(self,player,"rookie","Flying to your friend.",room);return end
 transferPlayer(self,player,class,class=="rookie" and "Opening your beginner match." or "Finding a room for your level.")
end
-- Studio and FFP Test, the Dev menu's test account changed: this room becomes that account's kind, so Play doesn't send
-- them off to another server (where the test account would be gone).
function Service:testRoom(player)
 local profile=self.profiles:view(player)
 if not profile or self:isTutorialRoom() then return end
 self.class=Service.classFor(profile)
 game.ReplicatedStorage.FlyFightPaper:SetAttribute("RoomClass",self.class)
end
-- Play: the back-up check (arrived should already have put the player in the right room). From a duel's own server it is the way back to the matches.
function Service:admit(player)
 local profile=self.profiles:view(player);if not profile or self.transfers[player] then return false end
 if self.loading or self.unavailable then player:SetAttribute("MenuMessage","Room matching is unavailable. Stay in the menu and try Play again shortly.");return false end
 local class=Service.classFor(profile)
 -- With the friend they came for (Alan 2026-11-30, 2026-12-03), in this room or theirs, whatever either one's level.
 local by=cameFor(self,player,profile)
 if by>0 and not apart(self) then
  if here(self,by) then return true end
  if not self.mock then
   self.checking=self.checking or {};if self.checking[player] then return false end
   self.checking[player]=true;local found,row=pcall(function()return self.platform:find(by)end);self.checking[player]=nil
   if not player.Parent or self.transfers[player] then return false end
   if found and row then transferPlayer(self,player,row.class,"Flying to your friend. Saving before the transfer.",row,{play=true});return false end
  end
 end
 if not self.class then self.class=class end
 if class==self.class then return true end
 -- A friend here: stay with them, whatever either one's level (Alan 2026-12-03). The lookup yields: hold the player so a
 -- second Play press can't start a second transfer meanwhile.
 if not apart(self) then
  self.checking=self.checking or {};if self.checking[player] then return false end
  self.checking[player]=true;local friend=(self.friendHere or anyFriendHere)(player);self.checking[player]=nil
  if not player.Parent or self.transfers[player] then return false end
  if friend then return true end
 end
 if self.mock then player:SetAttribute("MenuMessage","Studio keeps beginner and established rooms separate. Start a new Play session to test the other room.");return false end
 if class=="rookie" then
  self.checking=self.checking or {};if self.checking[player] then return false end
  self.checking[player]=true;local room=friendsRoom(self,player);self.checking[player]=nil
  if not player.Parent or self.transfers[player] then return false end
  if room then transferPlayer(self,player,"rookie","Flying to your friend. Saving first.",room,{play=true});return false end
 end
 transferPlayer(self,player,class,class=="rookie" and "Opening your beginner match. Saving first." or "Finding a room for your level. Saving first.",nil,{play=true})
 return false
end
return Service
