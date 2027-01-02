-- Synced from src/server by default.project.json.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
Players.CharacterAutoLoads = false
-- Dev mode (Alan 2026-10-29): the server marks who may use the test controls; every dev request checks the server's
-- own copy of this attribute (a client's change to it never reaches the server).
local ServiceRules = require(ReplicatedStorage:WaitForChild("FlyFightPaper").Shared.ServiceRules)
local function markDev(player)
 -- Roblox's Shift Lock, a setting some players have on, answers to our Boost key: every press swapped the arrow for a
 -- small aiming ring, or back (a player's report 2026-12-24: "his cursor randomly didn't appear" in the menu).
 player.DevEnableMouseLock = false
 player:SetAttribute("Dev", ServiceRules.devAllowed(player.UserId, game:GetService("RunService"):IsStudio(), game.CreatorType.Name, game.CreatorId))
end
Players.PlayerAdded:Connect(markDev)
for _, player in Players:GetPlayers() do markDev(player) end
-- Keep unused saved art out of the replicated game.
local archive = ServerStorage:FindFirstChild("DormantArt") or Instance.new("Folder")
archive.Name = "DormantArt"
archive.Parent = ServerStorage
local root = ReplicatedStorage:WaitForChild("FlyFightPaper")
for _, child in ipairs(root:GetChildren()) do
 if child.Name ~= "Shared" and child.Name ~= "Generated" and child.Name ~= "Assets" then child.Parent = archive end
end
for _, child in ipairs(workspace:GetChildren()) do
 if child.Name ~= (workspace:FindFirstChild("Arena") and "Arena" or "GreyboxRoom") and child.Name ~= "CityRug" and child.Name ~= "Camera" and child.Name ~= "Terrain" then
  if child:IsA("Model") or child:IsA("Folder") or child:IsA("BasePart") then child:Destroy() end
 end
end
workspace.Gravity = 196.2
workspace:SetAttribute("Milestone", "M4")
local flight = require(script.Parent.FlightService).new()
flight.active=false
local combat = require(script.Parent.CombatService).new(flight)
local bots=require(script.Parent.BotService).new(flight, combat)
local profiles=require(script.Parent.ProfileRuntime).new(flight.catalog)
profiles.isTester=require(script.Parent.Testers).has -- who besides the owner may use the test account
profiles.isCreator=require(script.Parent.Testers).creator -- who gets everything unlocked on their own save
game.ReplicatedStorage.FlyFightPaper:SetAttribute("ScreenRams","on") -- the new ramming (Balance.watch: the live way back; Dev > Match switches it in Studio and FFP Test)
require(game.ReplicatedStorage.FlyFightPaper.Shared.Balance).watch() -- live balance from Configs, taken as each match starts
local commerce=require(script.Parent.CommerceService).new(profiles)
commerce.deals=require(script.Parent.WeeklyDeals).new(profiles.cosmeticOwners.store,require(root.Shared.DevClock).unix)
commerce.deals:start()
require(script.Parent.ComebackNotes).start(profiles) -- (off until economy comeback.message_id is set)
-- The client's telemetry reports (menu screens shown, items looked at): Telemetry checks and caps them.
local telemetry=require(script.Parent.Telemetry)
local report=Instance.new("RemoteEvent");report.Name="TelemetryReport";report.Parent=root
report.OnServerEvent:Connect(function(player,kind,a,b) pcall(telemetry.report,player,kind,a,b) end)
require(script.Parent.Feedback).start(root) -- the Feedback page's Send
local desks=require(script.Parent.DeskService).new(flight,profiles)
local rounds=require(script.Parent.RoundRuntime).new(flight,combat,bots,profiles,commerce)
report.OnServerEvent:Connect(function(player,kind,a,b) if kind=="perf" then rounds:note("perf",player,a,b,workspace:GetServerTimeNow()) end end) -- (Report.perf, for the match record)
-- What the server is busy with, for the match record's slow seconds: ms of its last bot, combat and flight step, hit shapes being built, the
-- bots' town map being made (1) or done (0).
require(script.Parent.MatchRecord).work=function() return bots.lastWorkMs or 0,combat.lastWorkMs or 0,flight.lastWorkMs or 0,require(script.Parent.HitShapes).loading,bots.routes.townBuilt and 0 or 1 end
local props=require(script.Parent.PropsService).new(flight.room)
rounds.onBegin=function()props:reset();combat:resetPaperTargets()end
-- Hidden paper targets: one score per pilot per sign per round, with their own cap.
combat.onPaperTarget=function(p,index)
 if rounds.engine.phase=="ACTIVE" then rounds.engine:propContribution("target:"..index..":"..p.id,p.id);rounds:earnings() end
end
combat.onProp=function(p,part)
 -- The Range's row-picker plates (RangeStage) pick which target rows stand.
 if part:GetAttribute("RangePick") then if p.player then rounds:rangePick(p.player,part:GetAttribute("RangePick")) end return end
 if rounds.engine.phase=="ACTIVE" and props:breakPart(part) then
  rounds.engine:propContribution("prop:"..part.Name,p.id);rounds:earnings()
  combat:emit({kind="prop",position=part.Position})
 end
end
local avatars=require(script.Parent.AvatarService).new(flight)
flight.onKept=function(player,seat) avatars:assign({id=tostring(player.UserId),player=player,name=player.DisplayName,kind="human",seat=seat,home=flight:deskHome(seat)}) end
flight.onGivenBack=function(player) if not flight.pilots[player] then avatars:remove({id=tostring(player.UserId)}) end end
-- Life changes are synchronous. A deferred signal must not reuse a newer plane's identity.
flight.onSpawn=function(p) combat:attach(p);if p.kind=="bot" then bots:reset(p) end;rounds:bind(p);avatars:assign(p) end
flight.onDeath=function(p,cause) combat:death(p,cause) end
flight.upgradesOf=function(player) local profile=profiles:view(player);return profile and profile.upgrades end
flight.trackOf=function(p) local info=combat.info[p.id];return info and info.track or {} end
flight.onRefold=function(p) combat:refit(p) end
flight.onLand=function(p) desks:perform(p,"refill");rounds:flightEarn(p,"land",1) end
-- The winners' moment: the top 3 jump up on their desks; everyone sits back down for the break.
local removed=flight.onRemoved
flight.onRemoved=function(p,cause) combat:detach(p);avatars:remove(p);if removed then removed(p,cause) end end
-- Studio perf readout: server frame times over the last second, shown by the client dev overlay.
if game:GetService("RunService"):IsStudio() then
 local times,clock={},0
 game:GetService("RunService").Heartbeat:Connect(function(dt)
  table.insert(times,dt);clock+=dt
  if clock<1 then return end
  table.sort(times);local total=0;for _,t in ipairs(times) do total+=t end
  root:SetAttribute("ServerFrameMs",total/#times*1000);root:SetAttribute("ServerFrameP95Ms",times[math.ceil(#times*.95)]*1000)
  times,clock={},0
 end)
end
