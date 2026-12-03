local Run=game:GetService("RunService")
local Gameplay=require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay)
local Config=require(game.ReplicatedStorage.FlyFightPaper.Generated.Server).routing
local LoadLog=require(script.Parent.LoadLog) -- room moves are written beside the joins (tutorial room bug, Alan 2026-10-28)
local TRANSFER_TIMEOUT=60 -- Bound the save wait so Play cannot stay stuck on routing.
local TIMEOUT_MESSAGE="Room transfer timed out. Your progress is safe. Try Play again."
local Service={};Service.__index=Service
-- Roblox's custom matchmaking (first visit, piece 2; Alan 2026-12-02): a joiner is scored toward a public room of their
-- own class before they arrive, so a beginner's first Play needs no room move. Roblox reads two values: this room's
-- class (server attribute RoomClass) and the player's (player attribute PlayerClass, read by Roblox from the
-- MatchClass data store: key = user id, value {class=...}; no key counts as "rookie", so only regulars are written).
-- The signal that compares them is set in the Creator Dashboard (docs/systems/tutorial.md "Beginners' rooms"). Roblox
-- only picks among public rooms with space, never reserved ones: with no beginners' room open, the move on Play stays.
Service.CLASS_STORE,Service.ROOM_ATTRIBUTE="MatchClass","RoomClass"
local okService,Matchmaking=pcall(game.GetService,game,"MatchmakingService")
function Service.classFor(profile)
 return profile and profile.qualification and profile.qualification.count>=Gameplay.bots.rookie_qualifying_matches and "regular" or "rookie"
end
function Service:isTutorialRoom()
 return self.class=="tutorial"
end
-- A beginner may stay in a friend's regular room after `friend_join_matches` qualifying matches (Alan 2026-10-17).
function Service.friendCanStay(profile,hasFriend)
 return hasFriend==true and Service.classFor(profile)=="rookie" and profile.qualification.count>=Gameplay.bots.friend_join_matches
end
local function anyFriendHere(player)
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
  self.platform:onFailure(function(player,result,message)LoadLog.note(player,"move failed: "..tostring(result).." "..tostring(message));self:failed(player)end)
  task.spawn(function()
   local attempt=0
   while self.loading or self.unavailable do
    attempt+=1
    local ok,class=pcall(function()return self.platform:currentClass()end)
    -- What this room thinks it is, shown in each join's log entry ("public", "tutorial", or the error).
    game.ReplicatedStorage.FlyFightPaper:SetAttribute("RoomClass",ok and (class or "public") or "error "..tostring(class):sub(1,80))
    if ok then self:setClass(class);self.loading=false;self.unavailable=false;return end
    if attempt>=Config.discovery_failure_attempts then self.loading=false;self.unavailable=true end
    task.wait(math.min(Config.discovery_retry_max_seconds,2^math.min(attempt-1,Config.discovery_retry_exponent_cap)))
   end
  end)
  game:BindToClose(function() if self.class then pcall(function()self.platform:forget(self.class)end) end end)
  task.spawn(function()
   while true do
    if self.class and not self:isTutorialRoom() then pcall(function()self.platform:advertise(self.class)end) end
    for _,player in game:GetService("Players"):GetPlayers() do self:remember(player) end -- (a beginner who graduated here)
    task.wait(Config.advertise_seconds)
   end
  end)
 end
 return self
end
-- This room's class, told to Roblox's matchmaking too (live public rooms; reserved ones are never matched to).
function Service:setClass(class)
 self.class=class
 if self.mock or not class or not okService then return end
 task.spawn(function()
  local ok,done,why=pcall(Matchmaking.SetServerAttribute,Matchmaking,Service.ROOM_ATTRIBUTE,class)
  if not (ok and done) then warn("[Matchmaking] RoomClass not set: "..tostring(ok and why or done)) end
 end)
end
-- A player's save has loaded here: a public room nobody has picked a class for yet takes theirs (Roblox sends the next
-- joiners by it), and a regular is written down for matchmaking.
function Service:arrived(player)
 local profile=self.profiles:view(player)
 if not profile or self.mock or self.loading or self.unavailable then return end
 if not self.class then self:setClass(Service.classFor(profile)) end
 self:remember(player)
end
-- Writes {class="regular"} once per player per room (a beginner needs no key: Roblox's default is "rookie").
function Service:remember(player)
 local profile=self.profiles:view(player)
 self.remembered=self.remembered or setmetatable({},{__mode="k"})
 if self.mock or not profile or self.remembered[player] or Service.classFor(profile)~="regular" then return end
 self.remembered[player]=true
 task.spawn(function()
  local ok,why=pcall(function()
   game:GetService("DataStoreService"):GetDataStore(Service.CLASS_STORE):SetAsync(tostring(player.UserId),{class="regular"},{player.UserId})
  end)
  if not ok then self.remembered[player]=nil;warn("[Matchmaking] PlayerClass not saved: "..tostring(why)) end
 end)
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
  if not ok then LoadLog.note(player,"no room for "..class..": "..tostring(destination));self:failed(player);return end
  LoadLog.note(player,"moving to "..class)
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
  if not sent then LoadLog.note(player,"send failed: "..tostring(err)) end
  if not sent and self.transfers[player]==transfer then self:failed(player,now()>=deadline and TIMEOUT_MESSAGE or nil) end
 end)
 return true
end
function Service:routeTutorial(player)
 if self.mock or self.loading or self.unavailable or self.transfers[player] or self:isTutorialRoom() or not self.profiles:view(player) then return false end
 return transferPlayer(self,player,"tutorial","Opening your practice room. Saving first.")
end
function Service:admit(player)
 local profile=self.profiles:view(player);if not profile or self.transfers[player] then return false end
 if self.loading or self.unavailable then player:SetAttribute("MenuMessage","Room matching is unavailable. Stay in the menu and try Play again shortly.");return false end
 local class=Service.classFor(profile)
 -- Invited by a friend (Alan 2026-11-30): a beginner who came through a friend's invite flies with that friend, in this
 -- room or theirs, whatever either one's level (no tutorial or first match needed).
 local by=class=="rookie" and type(profile.friends)=="table" and profile.friends.invitedBy or 0
 if by>0 and self.class~="tutorial" then
  if (self.playerHere or function(id)return game:GetService("Players"):GetPlayerByUserId(id)~=nil end)(by) then return true end
  if not self.mock then
   self.checking=self.checking or {};if self.checking[player] then return false end
   self.checking[player]=true;local found,row=pcall(function()return self.platform:find(by)end);self.checking[player]=nil
   if not player.Parent or self.transfers[player] then return false end
   if found and row then transferPlayer(self,player,row.class,"Flying to your friend. Saving before the transfer.",row,{play=true});return false end
  end
 end
 if not self.class then self:setClass(class) end
 if class==self.class then return true end
 -- The friend lookup yields: hold the player so a second Play press can't start a second transfer meanwhile.
 if self.class=="regular" then
  self.checking=self.checking or {};if self.checking[player] then return false end
  self.checking[player]=true;local friend=self.friendHere(player);self.checking[player]=nil
  if not player.Parent or self.transfers[player] then return false end
  if Service.friendCanStay(profile,friend) then return true end
 end
 if self.mock then player:SetAttribute("MenuMessage","Studio keeps beginner and established rooms separate. Start a new Play session to test the other room.");return false end
 transferPlayer(self,player,class,"Finding a room for your experience level. Saving before the transfer.",nil,{play=true})
 return false
end
return Service
