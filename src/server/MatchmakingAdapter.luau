-- Roblox supplies server discovery and transfers. Access codes remain server-only.
local Players=game:GetService("Players")
local Memory=game:GetService("MemoryStoreService")
local Teleport=game:GetService("TeleportService")
local Config=require(game.ReplicatedStorage.FlyFightPaper.Generated.Server).routing
local Gameplay=require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay)
local Voice=require(script.Parent.VoiceService)
local Adapter={};Adapter.__index=Adapter
function Adapter.new()
 return setmetatable({index=Memory:GetSortedMap("PPD_DEV_room_index"),maps={rookie=Memory:GetSortedMap("PPD_DEV_rookie_rooms"),regular=Memory:GetSortedMap("PPD_DEV_regular_rooms")},
  where=Memory:GetHashMap("PPD_DEV_player_rooms")},Adapter)
end
function Adapter:currentClass()
 local privateServerId=self.privateServerId or game.PrivateServerId
 if privateServerId=="" then return nil end
 local row=self.index:GetAsync(privateServerId)
 assert(row and (row.class=="rookie" or row.class=="regular" or row.class=="tutorial"),"Reserved room class unavailable")
 self.row=row;return row.class
end
function Adapter:advertise(class)
 if class=="tutorial" then return end
 local row=self.row or {jobId=game.JobId}
 row.class=class;row.count=#Players:GetPlayers();row.updatedAt=os.time()
 local key=game.PrivateServerId~="" and game.PrivateServerId or game.JobId
 self.maps[class]:SetAsync(key,row,Config.entry_ttl_seconds,row.count)
 if game.PrivateServerId~="" then self.index:SetAsync(key,row,Config.entry_ttl_seconds,row.count) end
 -- Where each player is, so a friend they invited can be sent to them (find, below; Alan 2026-11-30).
 local here=table.clone(row);here.roomId=key
 for _,player in Players:GetPlayers() do if self.where then self.where:SetAsync(tostring(player.UserId),here,Config.entry_ttl_seconds) end end
end
-- The room a player is in (from its last advertise), or nil if unknown, stale, full or this one.
function Adapter:find(userId)
 local row=self.where:GetAsync(tostring(userId))
 if type(row)~="table" or (row.class~="rookie" and row.class~="regular") or type(row.updatedAt)~="number" or os.time()-row.updatedAt>=Config.entry_fresh_seconds then return nil end
 if type(row.count)=="number" and row.count>=Gameplay.world.maximum_actors then return nil end
 if row.roomId==game.PrivateServerId or row.roomId==game.JobId then return nil end
 return row
end
-- A closing room crosses itself off its list, so nobody is sent to a room that is gone (Alan's phone run
-- 2026-10-28: left the public room, the tutorial sent him back to it 22 s later, "GameEnded" twice).
function Adapter:forget(class)
 if class=="tutorial" then return end
 self.maps[class]:RemoveAsync(game.PrivateServerId~="" and game.PrivateServerId or game.JobId)
end
function Adapter:destination(class)
 if class~="tutorial" then
  for _,entry in ipairs(self.maps[class]:GetRangeAsync(Enum.SortDirection.Ascending,Config.destination_scan_limit)) do
   local row=entry.value
   if type(row)=="table" and row.class==class and type(row.count)=="number" and row.count<Gameplay.world.maximum_actors and type(row.updatedAt)=="number" and os.time()-row.updatedAt<Config.entry_fresh_seconds then
    if entry.key~=game.PrivateServerId and ((type(row.accessCode)=="string" and #row.accessCode>0) or (type(row.jobId)=="string" and #row.jobId>0 and row.jobId~=game.JobId)) then row.roomId=entry.key;return row end
   end
  end
 end
 local teleport=self.teleport or Teleport;local code,id=teleport:ReserveServerAsync(game.PlaceId)
 local row={class=class,accessCode=code,roomId=id,count=0,updatedAt=os.time()}
 self.index:SetAsync(id,row,Config.entry_ttl_seconds,0)
 if class~="tutorial" then self.maps[class]:SetAsync(id,row,Config.entry_ttl_seconds,0) end
 return row
end
function Adapter:send(player,destination,canSend,data) -- data: teleport data for a match room ({play=true}: Matchmaking)
 local row=table.clone(destination);row.updatedAt=os.time()
 local key=row.roomId or row.jobId
 if row.accessCode then self.index:SetAsync(key,row,Config.entry_ttl_seconds,row.count) end
 if row.class~="tutorial" then self.maps[row.class]:SetAsync(key,row,Config.entry_ttl_seconds,row.count) end
 local options=Instance.new("TeleportOptions")
 if destination.accessCode then options.ReservedServerAccessCode=destination.accessCode else options.ServerInstanceId=destination.jobId end
 -- Leaving a tutorial room: the next room must not send this still-new player straight back to it.
 local note=data and table.clone(data) or {}
 if self.row and self.row.class=="tutorial" then note={tutorialSeen=true}
 -- Going to one: the lesson the player picked (Flight School or Combat School) opens there.
 elseif row.class=="tutorial" then note={tutorial=true,lesson=player:GetAttribute("WantLesson")} end
 note.sentAt=os.time() -- (telemetry: how long the move took, RoundRuntime:firstJoin)
 options:SetTeleportData(Voice.pack(player,note))
 assert(not canSend or canSend(),"Room transfer cancelled or timed out")
 local teleport=self.teleport or Teleport;teleport:TeleportAsync(game.PlaceId,{player},options)
end
function Adapter:onFailure(callback)
 return Teleport.TeleportInitFailed:Connect(function(player,result,message)callback(player,result,message)end)
end
return Adapter
