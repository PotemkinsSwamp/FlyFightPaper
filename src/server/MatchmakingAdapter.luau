-- Roblox supplies server discovery and transfers. Access codes remain server-only.
-- The matchmaking mix (Alan 2026-12-20): players' rooms are Roblox's public servers, picked by Roblox's own matchmaking
-- (its weights are set on Creator Hub), so we keep no list of them. Our rooms are reserved ones: a practice room is made
-- fresh for one player; a beginner's room is shared by up to `beginner_people` beginners (Alan 2026-12-29: "at most 6"),
-- bots in the other seats. The index says which a reserved room is, how many are in it and who is on their way; "where"
-- says which room each player is in, so a friend can be sent to them.
-- A duel's own server ("duel": DuelLobby) is a reserved one too, never a place for anybody else (openRoom and find pass it by). Its row
-- says who it is for, and lives as long as the server does (advertise).
local Players=game:GetService("Players")
local Memory=game:GetService("MemoryStoreService")
local Teleport=game:GetService("TeleportService")
local Config=require(game.ReplicatedStorage.FlyFightPaper.Generated.Server).routing
local Gameplay=require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay)
local Voice=require(script.Parent.VoiceService)
local Adapter={};Adapter.__index=Adapter
function Adapter.new()
 return setmetatable({index=Memory:GetSortedMap("PPD_DEV_room_index"),where=Memory:GetHashMap("PPD_DEV_player_rooms")},Adapter)
end
function Adapter:currentClass()
 local privateServerId=self.privateServerId or game.PrivateServerId
 if privateServerId=="" then return nil end
 local row=self.index:GetAsync(privateServerId)
 -- ("regular": a reserved players' room from before the mix, still open just after the publish)
 assert(row and (row.class=="rookie" or row.class=="regular" or row.class=="tutorial" or row.class=="duel"),"Reserved room class unavailable")
 self.row=row;return row.class
end
-- How many are in a room or on their way to it (`coming`: account number -> when they were sent).
local function people(row)
 local n=type(row.count)=="number" and row.count or 0
 for _,at in type(row.coming)=="table" and row.coming or {} do if os.time()-at<Config.coming_seconds then n+=1 end end
 return n
end
-- Where a room stands in the index: the fullest first, a duel's last (openRoom reads the first 100).
local function place(row) return row.class=="duel" and 0 or people(row) end
-- Writes a player down as on their way to a room, in one step even when two servers send somebody at the same moment. Returns the
-- room's row, or nil when it has filled up (`most`) meanwhile.
local function book(self,row,player,most)
 return self.index:UpdateAsync(row.roomId,function(old)
  local now=table.clone(old or row);now.coming=table.clone(now.coming or {})
  local id=tostring(player.UserId);now.coming[id]=nil
  if most and people(now)>=most then return nil end
  now.coming[id]=os.time();now.updatedAt=os.time()
  return now,place(now)
 end,Config.entry_ttl_seconds)
end
local function countryOf(player)
 local ok,code=pcall(function()return game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(player)end)
 return ok and code or nil
end
-- An open beginner room with a seat, booked: one from the player's own country first (the nearest server we can tell), then the one with
-- the most people. nil: none, or the list can't be read.
-- ponytail: the 100 fullest rooms and the country, not the distance; a list per continent if there are ever that many.
function Adapter:openRoom(player)
 local ok,items=pcall(function()return self.index:GetRangeAsync(Enum.SortDirection.Descending,100)end)
 if not ok then return nil end
 local rooms={}
 for _,item in items do
  local row=item.value
  if type(row)=="table" and row.class=="rookie" and row.accessCode and row.roomId~=game.PrivateServerId and type(row.updatedAt)=="number"
   and os.time()-row.updatedAt<Config.entry_fresh_seconds and people(row)>0 and people(row)<Config.beginner_people then table.insert(rooms,row) end
 end
 if #rooms==0 then return nil end
 local home=(self.countryOf or countryOf)(player)
 table.sort(rooms,function(a,b)
  local mine,yours=home~=nil and a.country==home,home~=nil and b.country==home
  if mine~=yours then return mine end
  if people(a)~=people(b) then return people(a)>people(b) end
  return a.roomId<b.roomId
 end)
 for i=1,math.min(3,#rooms) do
  local got,row=pcall(book,self,rooms[i],player,Config.beginner_people)
  if got and row then return row end
 end
 return nil
end
function Adapter:advertise(class)
 if class=="tutorial" then return end
 local row=self.row or {jobId=game.JobId}
 row.class=class;row.count=#Players:GetPlayers();row.updatedAt=os.time()
 if class=="rookie" and not row.country then local first=Players:GetPlayers()[1];row.country=first and countryOf(first) end
 local key=game.PrivateServerId~="" and game.PrivateServerId or game.JobId
 if game.PrivateServerId~="" then
  self.index:UpdateAsync(key,function(old)
   row.coming={} -- (those still on their way; whoever is here is in `count`)
   for id,at in old and old.coming or {} do if os.time()-at<Config.coming_seconds and not Players:GetPlayerByUserId(tonumber(id) or 0) then row.coming[id]=at end end
   return row,place(row)
  end,Config.entry_ttl_seconds)
 end
 -- Where each player is, so a friend they invited can be sent to them (find, below; Alan 2026-11-30).
 local here=table.clone(row);here.roomId=key;here.coming,here.duel=nil,nil
 for _,player in Players:GetPlayers() do self.where:SetAsync(tostring(player.UserId),here,Config.entry_ttl_seconds) end
end
-- The room a player is in (from its last advertise), or nil if unknown, stale, full or this one.
function Adapter:find(userId)
 local row=self.where:GetAsync(tostring(userId))
 if type(row)~="table" or (row.class~="rookie" and row.class~="regular") or type(row.updatedAt)~="number" or os.time()-row.updatedAt>=Config.entry_fresh_seconds then return nil end
 if type(row.count)=="number" and row.count>=(row.class=="rookie" and Config.beginner_people or Gameplay.world.maximum_actors) then return nil end
 if row.roomId==game.PrivateServerId or row.roomId==game.JobId then return nil end
 return row
end
-- "regular": any public server; Roblox's matchmaking picks which as the player arrives. "rookie" with the player given: a seat in an open
-- beginner room (openRoom). Else a new reserved room, which the next beginner may come into.
function Adapter:destination(class,player)
 if class=="regular" then return {class="regular"} end
 local open=class=="rookie" and player and self:openRoom(player)
 if open then return open end
 local teleport=self.teleport or Teleport;local code,id=teleport:ReserveServerAsync(game.PlaceId)
 local row={class=class,accessCode=code,roomId=id,count=0,updatedAt=os.time(),coming=player and {[tostring(player.UserId)]=os.time()} or nil}
 self.index:SetAsync(id,row,Config.entry_ttl_seconds,people(row))
 return row
end
function Adapter:send(player,destination,canSend,data) -- data: teleport data for a match room ({play=true}: Matchmaking)
 local row=destination
 if row.accessCode or row.duel then book(self,row,player) end -- (again: the save before a move can take a while)
 local options=Instance.new("TeleportOptions")
 if destination.duel then options.ReservedServerId=destination.roomId -- (Roblox's newer way, no code to ask for: game.PrivateServerId there is this same id)
 elseif destination.accessCode then options.ReservedServerAccessCode=destination.accessCode elseif destination.jobId then options.ServerInstanceId=destination.jobId end
 -- Leaving a tutorial room: the next room must not send this still-new player straight back to it.
 local note=data and table.clone(data) or {}
 if self.row and self.row.class=="tutorial" then note.tutorialSeen,note.prize=true,player:GetAttribute("CoursePrize")
 -- Going to one: the lesson the player picked (Flight School or Combat School) opens there.
 elseif row.class=="tutorial" then note={tutorial=true,lesson=player:GetAttribute("WantLesson")} end
 note.plane={preset=player:GetAttribute("SelectedPreset"),class=player:GetAttribute("SelectedClass")} -- (the plane they picked: RoundRuntime:firstJoin)
 note.sentAt=os.time() -- (telemetry: how long the move took, RoundRuntime:firstJoin)
 options:SetTeleportData(Voice.pack(player,note))
 assert(not canSend or canSend(),"Room transfer cancelled or timed out")
 local teleport=self.teleport or Teleport;teleport:TeleportAsync(game.PlaceId,{player},options)
end
function Adapter:onFailure(callback)
 return Teleport.TeleportInitFailed:Connect(function(player,result,message)callback(player,result,message)end)
end
return Adapter
