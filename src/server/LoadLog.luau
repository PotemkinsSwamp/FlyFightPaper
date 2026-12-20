-- Load recorder (docs/plan/LOAD-PLAN.md step 2): each join's loading times, saved so slow phone joins can be read in
-- Studio later: require(game.ServerScriptService.FlyFightPaper.LoadLog).recent() in the Server VM.
-- ponytail: one key holding the newest 50 joins; a store per day if we ever need more history.
-- An unpublished Studio copy has no data stores (asking for one is an error, which stopped the whole match server
-- there, 2026-12-09): the recorder then keeps nothing and the game runs.
local ok,Store=pcall(function() return game:GetService("DataStoreService"):GetDataStore("LoadTimes") end)
local KEEP=50
local LoadLog={}
-- No account numbers (deletion requests, 2026-12-20: Roblox's templates can't reach one shared key): a join is `who`, a
-- throwaway code that lasts one visit, so its two load reports and its room moves still read together.
local codes=setmetatable({},{__mode="k"})
local function who(player) codes[player]=codes[player] or game:GetService("HttpService"):GenerateGUID(false):sub(1,8);return codes[player] end
local function add(entry)
 if not ok then return end
 task.spawn(pcall,Store.UpdateAsync,Store,"recent",function(list)
  list=type(list)=="table" and list or {}
  for _,e in list do e.user=nil end -- (joins kept before 2026-12-20 held account numbers)
  table.insert(list,1,entry)
  while #list>KEEP do table.remove(list) end
  return list
 end)
end

-- From the client, twice per player at most (once the town's shapes are in, then when everything is):
-- {times=string, device=string, skipped=number?, failures=number?, health=string?}.
function LoadLog.save(player,report)
 local sent=player:GetAttribute("LoadLogged") or 0
 if type(report)~="table" or type(sent)~="number" or sent>=2 then return end
 player:SetAttribute("LoadLogged",sent+1)
 local entry={at=os.time(),who=who(player),place=game.PlaceVersion,
  room=game.ReplicatedStorage.FlyFightPaper:GetAttribute("RoomClass"), -- public / tutorial / rookie / regular (Matchmaking)
  noStreaming=not workspace.StreamingEnabled or nil, -- (v367: off by mistake, so phones got the whole town at once)
  times=type(report.times)=="string" and report.times:sub(1,300) or "?",
  device=type(report.device)=="string" and report.device:sub(1,40) or "?",
  health=type(report.health)=="string" and report.health:sub(1,500) or nil, -- "fps/texture MB/files waiting" every 2.5 s
  skipped=type(report.skipped)=="number" and math.floor(report.skipped*10)/10 or nil,
  failures=type(report.failures)=="number" and math.floor(report.failures) or nil}
 add(entry)
end

-- A room move (Matchmaking): where the player was sent, or why it failed. Not from Studio (its tests route fakes).
function LoadLog.note(player,text)
 if game:GetService("RunService"):IsStudio() then return end
 add({at=os.time(),who=who(player),place=game.PlaceVersion,room=game.ReplicatedStorage.FlyFightPaper:GetAttribute("RoomClass"),note=tostring(text):sub(1,600)})
end

-- Newest first, one line per join.
function LoadLog.recent()
 local list=ok and Store:GetAsync("recent") or {}
 local lines={}
 for _,e in list do
  if e.note then table.insert(lines,string.format("%s v%s %s room %s: %s",os.date("!%m-%d %H:%M",e.at),tostring(e.place),tostring(e.room),tostring(e.who),e.note));continue end
  table.insert(lines,string.format("%s v%s%s %s%s %s%s: %s%s%s",os.date("!%m-%d %H:%M",e.at),tostring(e.place),e.noStreaming and " STREAMING OFF" or "",e.device,e.room and " ("..e.room.." room)" or "",tostring(e.who),
   e.skipped and string.format(" (skip %.1f)",e.skipped) or "",e.times,e.failures and e.failures>0 and string.format(" [%d failed]",e.failures) or "",
   e.health and "\n   fps/texture MB/waiting every 2.5 s: "..e.health or ""))
 end
 return table.concat(lines,"\n")
end

return LoadLog
