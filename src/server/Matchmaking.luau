local Run=game:GetService("RunService")
local Gameplay=require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay)
local Config=require(game.ReplicatedStorage.FlyFightPaper.Generated.Server).routing
local LoadLog=require(script.Parent.LoadLog)
local Telemetry=require(script.Parent.Telemetry) -- room moves are written beside the joins (tutorial room bug, Alan 2026-10-28)
local TRANSFER_TIMEOUT=60 -- Bound the save wait so Play cannot stay stuck on routing.
local TIMEOUT_MESSAGE="Room transfer timed out. Your progress is safe. Try Play again."
local Service={};Service.__index=Service
-- Beginners' rooms (first visit piece 2, Alan 2026-12-03): every public room is a beginners' room, so a new player
-- never moves. Anyone else is moved to a room of their class while their first loading screen is still up (arrived),
-- and a player with a friend in the room stays, whatever either one's level. Regular rooms are reserved (private) rooms,
-- found through the adapter's lists. Play still checks (admit), as the back-up.
function Service.classFor(profile)
 return profile and profile.qualification and profile.qualification.count>=Gameplay.bots.rookie_qualifying_matches and "regular" or "rookie"
end
function Service:isTutorialRoom()
 return self.class=="tutorial"
end
local function anyFriendHere(player)
 if not player:IsA("Player") then return false end
 for _,other in ipairs(game:GetService("Players"):GetPlayers()) do
  if other~=player then
   local ok,friend=pcall(player.IsFriendsWith,player,other.UserId)
   if ok and friend then return true end
  end
 end
 return false
end
function Service.new(profiles,options)
 options=options or {}
 local mock=options.mock;if mock==nil then mock=Run:IsStudio() or game.PlaceId==0 end
 local self=setmetatable({profiles=profiles,mock=mock,transfers={},loading=not mock,friendHere=options.friendHere or anyFriendHere,now=options.monotonic or os.clock},Service)
 if not mock then
  self.platform=options.platform or require(script.Parent.MatchmakingAdapter).new()
  self.platform:onFailure(function(player,result,message)LoadLog.note(player,"move failed: "..tostring(result).." "..tostring(message));pcall(Telemetry.event,player,"RoomMove",1,"Step - failed","Why - "..tostring(result));self:failed(player)end)
  task.spawn(function()
   local attempt=0
   while self.loading or self.unavailable do
    attempt+=1
    local ok,class=pcall(function()return self.platform:currentClass()end)
    -- What this room thinks it is, shown in each join's log entry ("public", "tutorial", or the error).
    game.ReplicatedStorage.FlyFightPaper:SetAttribute("RoomClass",ok and (class or "public") or "error "..tostring(class):sub(1,80))
    if ok then self.class=class or "rookie";self.loading=false;self.unavailable=false;return end -- (no class: a public room)
    if attempt>=Config.discovery_failure_attempts then self.loading=false;self.unavailable=true end
    task.wait(math.min(Config.discovery_retry_max_seconds,2^math.min(attempt-1,Config.discovery_retry_exponent_cap)))
   end
  end)
  game:BindToClose(function() if self.class then pcall(function()self.platform:forget(self.class)end) end end)
  task.spawn(function()
   while true do
    if self.class and not self:isTutorialRoom() then pcall(function()self.platform:advertise(self.class)end) end
    task.wait(Config.advertise_seconds)
   end
  end)
 end
 return self
end
function Service:failed(player,message)
 if not self.transfers[player] then return end
 self.transfers[player]=nil;player:SetAttribute("Routing",false)
 player:SetAttribute("MenuMessage",message or "Room transfer failed. Your saved progress is safe. Try Play again.")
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
  local ok,destination=pcall(function()return fixed or self.platform:destination(class)end)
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
  local sent,err=pcall(function()self.platform:send(player,destination,function()return self.transfers[player]==transfer and player.Parent and now()<deadline end,data)end)
  if not sent then LoadLog.note(player,"send failed: "..tostring(err));pcall(Telemetry.event,player,"RoomMove",1,"Step - send failed","To - "..class) end
  if not sent and self.transfers[player]==transfer then self:failed(player,now()>=deadline and TIMEOUT_MESSAGE or nil) end
 end)
 return true
end
function Service:routeTutorial(player)
 if self.mock or self.loading or self.unavailable or self.transfers[player] or self:isTutorialRoom() or not self.profiles:view(player) then return false end
 return transferPlayer(self,player,"tutorial","Opening your practice room. Saving first.")
end
local function here(self,id) return (self.playerHere or function(i)return game:GetService("Players"):GetPlayerByUserId(i)~=nil end)(id) end
-- The friend a player came to fly with: the one they followed in (Roblox's Join), or, while still a beginner, the one
-- whose invite brought them (Alan 2026-11-30). 0 if none.
local function cameFor(self,player,profile)
 local follow=(self.following or function(p)return p:IsA("Player") and p.FollowUserId or 0 end)(player) or 0
 if follow>0 then return follow end
 return Service.classFor(profile)=="rookie" and type(profile.friends)=="table" and profile.friends.invitedBy or 0
end
-- A player's save has loaded here, their first loading screen still up (Alan 2026-12-03: a move then is one longer
-- loading screen, not a second one): off to the friend they came for, else to a room of their class unless a friend is
-- here. Nothing in Studio, in a tutorial room, or while this room's class is unknown. No {play=true}: they never pressed Play.
function Service:arrived(player)
 local profile=self.profiles:view(player)
 if not profile or self.mock or self.loading or self.unavailable or self:isTutorialRoom() or self.transfers[player] then return end
 local by=cameFor(self,player,profile)
 if by>0 then
  if here(self,by) then return end
  local found,row=pcall(function()return self.platform:find(by)end)
  if found and row and player.Parent and not self.transfers[player] then transferPlayer(self,player,row.class,"Flying to your friend.",row);return end
 end
 local class=Service.classFor(profile)
 if class==self.class or (self.friendHere or anyFriendHere)(player) or not player.Parent or self.transfers[player] then return end
 transferPlayer(self,player,class,"Finding a room for your level.")
end
-- Play: the back-up check (arrived should already have put the player in the right room).
function Service:admit(player)
 local profile=self.profiles:view(player);if not profile or self.transfers[player] then return false end
 if self.loading or self.unavailable then player:SetAttribute("MenuMessage","Room matching is unavailable. Stay in the menu and try Play again shortly.");return false end
 local class=Service.classFor(profile)
 -- With the friend they came for (Alan 2026-11-30, 2026-12-03), in this room or theirs, whatever either one's level.
 local by=cameFor(self,player,profile)
 if by>0 and self.class~="tutorial" then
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
 if self.class~="tutorial" then
  self.checking=self.checking or {};if self.checking[player] then return false end
  self.checking[player]=true;local friend=(self.friendHere or anyFriendHere)(player);self.checking[player]=nil
  if not player.Parent or self.transfers[player] then return false end
  if friend then return true end
 end
 if self.mock then player:SetAttribute("MenuMessage","Studio keeps beginner and established rooms separate. Start a new Play session to test the other room.");return false end
 transferPlayer(self,player,class,"Finding a room for your experience level. Saving before the transfer.",nil,{play=true})
 return false
end
return Service
