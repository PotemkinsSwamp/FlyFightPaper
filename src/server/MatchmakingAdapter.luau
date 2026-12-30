-- Roblox supplies server discovery and transfers. Access codes remain server-only.
-- The matchmaking mix (Alan 2026-12-20): players' rooms are Roblox's public servers, picked by Roblox's own matchmaking
-- (its weights are set on Creator Hub), so we keep no list of them. Our rooms are reserved ones, each made fresh for one
-- player: a beginner's room (alone with bots) or a practice room. The index says which a reserved room is; "where" says
-- which room each player is in, so a friend can be sent to them.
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
 assert(row and (row.class=="rookie" or row.class=="regular" or row.class=="tutorial"),"Reserved room class unavailable")
 self.row=row;return row.class
end
function Adapter:advertise(class)
 if class=="tutorial" then return end
 local row=self.row or {jobId=game.JobId}
 row.class=class;row.count=#Players:GetPlayers();row.updatedAt=os.time()
 local key=game.PrivateServerId~="" and game.PrivateServerId or game.JobId
 if game.PrivateServerId~="" then self.index:SetAsync(key,row,Config.entry_ttl_seconds,row.count) end
 -- Where each player is, so a friend they invited can be sent to them (find, below; Alan 2026-11-30).
 local here=table.clone(row);here.roomId=key
 for _,player in Players:GetPlayers() do self.where:SetAsync(tostring(player.UserId),here,Config.entry_ttl_seconds) end
end
-- The room a player is in (from its last advertise), or nil if unknown, stale, full or this one.
function Adapter:find(userId)
 local row=self.where:GetAsync(tostring(userId))
 if type(row)~="table" or (row.class~="rookie" and row.class~="regular") or type(row.updatedAt)~="number" or os.time()-row.updatedAt>=Config.entry_fresh_seconds then return nil end
 if type(row.count)=="number" and row.count>=Gameplay.world.maximum_actors then return nil end
 if row.roomId==game.PrivateServerId or row.roomId==game.JobId then return nil end
 return row
end
-- "regular": any public server; Roblox's matchmaking picks which as the player arrives. Anything else: a new reserved
-- room of the player's own, never one already open (a beginner's room is never shared with a stranger).
function Adapter:destination(class)
 if class=="regular" then return {class="regular"} end
 local teleport=self.teleport or Teleport;local code,id=teleport:ReserveServerAsync(game.PlaceId)
 local row={class=class,accessCode=code,roomId=id,count=0,updatedAt=os.time()}
 self.index:SetAsync(id,row,Config.entry_ttl_seconds,0)
 return row
end
function Adapter:send(player,destination,canSend,data) -- data: teleport data for a match room ({play=true}: Matchmaking)
 local row=table.clone(destination);row.updatedAt=os.time()
 if row.accessCode then self.index:SetAsync(row.roomId,row,Config.entry_ttl_seconds,row.count) end
 local options=Instance.new("TeleportOptions")
 if destination.accessCode then options.ReservedServerAccessCode=destination.accessCode elseif destination.jobId then options.ServerInstanceId=destination.jobId end
 -- Leaving a tutorial room: the next room must not send this still-new player straight back to it.
 local note=data and table.clone(data) or {}
 if self.row and self.row.class=="tutorial" then note.tutorialSeen,note.prize=true,player:GetAttribute("CoursePrize")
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
