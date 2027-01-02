-- Synced from src/client by default.project.json.
local Players = game:GetService("Players")
-- Tab is the game's own live standings (Scoreboard), so Roblox's player list stays off.
task.spawn(function()
 for _ = 1, 20 do
  if pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false) end) then return end
  task.wait(0.5)
 end
end)
-- Claude's Studio test runs (Alan 2026-11-07): the workspace attribute DevMute, set in Edit before Play, silences
-- every sound so a test doesn't play over Alan's work. Studio only; cleared again after the run.
if game:GetService("RunService"):IsStudio() and workspace:GetAttribute("DevMute") then
 local quiet=Instance.new("SoundGroup");quiet.Name="DevMute";quiet.Volume=0;quiet.Parent=game:GetService("SoundService")
 local function hush(d) if d:IsA("Sound") then d.SoundGroup=quiet end end
 for _,place in ipairs({workspace,game:GetService("SoundService"),game:GetService("ReplicatedStorage"),Players.LocalPlayer}) do
  for _,d in ipairs(place:GetDescendants()) do hush(d) end
 end
 game.DescendantAdded:Connect(function(d) pcall(hush,d) end)
end
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
do -- live balance (Shared/Balance): the server's numbers for this match, taken as it starts
 local Balance = require(Root:WaitForChild("Shared"):WaitForChild("Balance"))
 local function take() Balance.apply(game:GetService("HttpService"):JSONDecode(Root:GetAttribute("Balance") or "{}")) end
 Root:GetAttributeChangedSignal("Balance"):Connect(take)
 take()
end
-- Rank words in Roblox's chat (Alan 2026-11-30): "[Dart] itsfinn: gg", the word in its badge's colour. Chat can't
-- show pictures. ponytail: Roblox drops custom chat prefixes once its platform-integrated chat is required (May 2027).
do
 local Ranks = require(Root:WaitForChild("Shared"):WaitForChild("Ranks"))
 game:GetService("TextChatService").OnIncomingMessage = function(message)
  local player = message.TextSource and Players:GetPlayerByUserId(message.TextSource.UserId)
  local rank = player and player:GetAttribute("Rank")
  if not rank then return end
  local properties = Instance.new("TextChatMessageProperties")
  properties.PrefixText = string.format('<font color="#%s">[%s]</font> %s', Ranks.COLOURS[math.clamp(rank, 1, #Ranks.NAMES)], Ranks.name(rank), message.PrefixText)
  return properties
 end
end
-- Roblox's own price for this player, for every price on screen (Shared.RobuxPrices).
task.spawn(require(Root:WaitForChild("Shared"):WaitForChild("RobuxPrices")).load)
-- Friends playing this game, for the server's room choice (Matchmaking.friendsPlaying: a lone beginner joins a friend's
-- beginner room). Only this player's own device may ask Roblox who of its friends is online; the server checks each.
task.spawn(function()
 local me, ids = Players.LocalPlayer, {}
 local ok, friends = pcall(me.GetFriendsOnlineAsync, me, 200)
 if ok then for _, friend in friends do if friend.PlaceId == game.PlaceId and #ids < 50 then table.insert(ids, friend.VisitorId) end end end
 Root:WaitForChild("RoundAction"):FireServer("friendsPlaying", ids)
end)
require(script.Parent.Loading).show()
-- A room move, even one made while this first loading screen is up: one loading screen through it (Loading.moving).
Players.LocalPlayer:GetAttributeChangedSignal("Routing"):Connect(function() require(script.Parent.Loading).moving(Players.LocalPlayer:GetAttribute("Routing")==true) end)
if Players.LocalPlayer:GetAttribute("Routing") then require(script.Parent.Loading).moving(true) end -- (the move began before this script ran)
local loadingEvents={Root:WaitForChild("RoundView").OnClientEvent:Connect(function()end),Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function()end),Root:WaitForChild("CombatCosmetics").OnClientEvent:Connect(function()end)}
local Loading = require(script.Parent.Loading)
Loading.run()
-- Menus first (docs/plan/LOAD-PLAN.md step 1): the menus work while the town is still arriving; everything below
-- them needs the town's parts, so it starts once they're in (Play waits for that: Loading.town).
local Menu=require(script.Parent.MenuController)
Menu.start()
Loading.waitTown()
-- One walk of the room for all three decorations. Most things arriving later are
-- shots and plane pieces, so only call a tracker for a name it actually uses.
do
 local byName,tracked={},{}
 local function watch(names,add,remove)
  local handler={add=add,remove=remove}
  for _,name in names do byName[name]=handler end
 end
 require(script.Parent.FanSpin).start(watch)
 require(script.Parent.DeskPieces).start(watch)
 require(script.Parent.TowerClock).start(watch)
 local function added(part)
  local handler=byName[part.Name]
  if handler and part:IsA("BasePart") then
   tracked[part]=handler
   handler.add(part)
  end
 end
 for _,part in workspace:GetDescendants() do added(part) end
 workspace.DescendantAdded:Connect(added)
 workspace.DescendantRemoving:Connect(function(part)
  local handler=tracked[part]
  if handler then tracked[part]=nil;handler.remove(part) end
 end)
end
require(script.Parent.RoomLook).start()
require(script.Parent.DeskTally).start()
task.spawn(require(script.Parent.TownLines).start)
require(script.Parent.TrainMotion).start()
task.spawn(require(script.Parent.SpeedPickups).start)
require(script.Parent.FanWind).start()
require(script.Parent.PlaneGlide).start() -- the others fly on when the connection stalls
require(script.Parent.PlaneDeaths).start()
require(script.Parent.WeaponMotion).start()
require(script.Parent.BoosterMotion).start()
require(script.Parent.ControlZone).start()
require(script.Parent.PaperTargets).start()
require(script.Parent.RangeTargets).start()
require(script.Parent.RangeBoard).start()
task.spawn(require(script.Parent.ChalkCloud).start)
require(script.Parent.ChalkLeaderboard).start()
require(script.Parent.ScorePopups).start()
require(script.Parent.MatchNotices).start();require(script.Parent.Reactions).start();require(script.Parent.VoiceOut).start()
require(script.Parent.FirstFold).start();require(script.Parent.PaperNote).start()
require(script.Parent.PlaneLooks).start()
require(script.Parent.PlaneTrails).start()
local PaperBites=require(script.Parent.PaperBites);PaperBites.onBite=require(script.Parent.HitFeel).bite;PaperBites.start() -- planes tear as they are shot
require(script.Parent.LightMode).start() -- the plainer room and far planes for slow devices
local Flight = require(script.Parent.FlightController)
local Camera = require(script.Parent.ChaseCamera)
local HUD = require(script.Parent.FlightHUD)
local planes = workspace:WaitForChild("Planes")
require(script.Parent.RoundEnd).start()
require(script.Parent.Scoreboard).start()
require(script.Parent.DuelScreens).start(game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"))
local action = Root:WaitForChild("FlightAction")
local plane, stopFlight
local function attach(model)
 if model.Name ~= tostring(Players.LocalPlayer.UserId) then return end
 if stopFlight then stopFlight();stopFlight=nil end
 plane = model
 model:WaitForChild("Root")
 if plane~=model then return end -- (another came in while this one loaded: two sets of controls fought over the mouse)
 stopFlight = Flight.start(model)
end
planes.ChildAdded:Connect(attach)
for _, model in ipairs(planes:GetChildren()) do attach(model) end
Camera.start(function() return plane end)
require(script.Parent.FoldCam).start(function() return plane end)
require(script.Parent.DuelSight).start(function() return plane end)
require(script.Parent.GlassBox).start()
-- The day's modes: what hangs in the air, ink and golden planes, the lights going out; and the vote for the next one, at your desk in the break.
for _,name in {"DayAir","DayLooks","LightsOut","LastShot","BlimpWorld","BlimpWins"} do require(script.Parent[name]).start() end
require(script.Parent.VoteLine).start(Players.LocalPlayer:WaitForChild("PlayerGui"),function()
 return Root:GetAttribute("HangarBreak") and plane~=nil and plane:GetAttribute("State")=="DESK"
end)
require(script.Parent.GoingDown).start(function() return plane end) -- and what the flight earned
require(script.Parent.MouseFence).start() -- a free pointer stays inside the window during a match
require(script.Parent.RoomLife).start() -- the kids at the desks are never still
-- LAUNCH (the desk's button or Enter) goes through the launch throw, which sends it on and plays over the takeoff.
local Throw = require(script.Parent.LaunchThrow)
Throw.start(function() return plane end, Camera.VIEW, require(script.Parent.Audio).play)
local RefoldShow = require(script.Parent.RefoldShow)
RefoldShow.start(function() return plane end, require(script.Parent.Audio).play)
require(script.Parent.DeskCare).start(function() return plane end, require(script.Parent.Audio).play)
require(script.Parent.QuickLaunch).start(function() return plane end, function() -- down, and the break: Launch
 RefoldShow.finish();require(script.Parent.FirstVisit).launched();Throw.launch(function() action:FireServer("launch") end)
end)
require(script.Parent.PlaneRams).start(function() return plane end)
HUD.start(function() return plane end, function(name,value)
 if name=="launch" then require(script.Parent.QuickLaunch).launch() else action:FireServer(name,value) end
end)
local effects=require(script.Parent.CombatEffects).start(function() return plane end)
require(script.Parent.Director).start(require(script.Parent.CombatEffects)) -- Studio only: record and replay for marketing clips
require(script.Parent.Spitballs).start(function() return plane end)
require(script.Parent.CombatController).start(function() return plane end,effects)
require(script.Parent.TouchControls).start(function() return plane end)
require(script.Parent.Audio).start(function()return plane end)
require(script.Parent.Tutorial).start(function()return plane end)
require(script.Parent.MatchTips).start(function()return plane end)
require(script.Parent.HomeSign).start(function()return plane end)
require(script.Parent.FirstVisit).goal(function()return plane end)
require(script.Parent.DevTools).start(Menu)
-- Playtime chart: tell the server the player is here (any key, click, mouse move or touch), at most every 20 s.
-- With no note for 2 minutes the server stops counting playtime (docs/plan/PLAYTIME-REWARDS-PLAN.md).
do
	local Input=game:GetService("UserInputService")
	local sent=-math.huge
	local function here()
		local now=os.clock()
		if now-sent>=20 then sent=now;Root.RoundAction:FireServer("here") end
	end
	Input.InputBegan:Connect(here)
	Input.InputChanged:Connect(here)
end
Root.RoundAction:FireServer("mapReady")
task.spawn(require(script.Parent.Report).perf)
require(script.Parent.Report).taps()
Loading.ready()
for _,connection in ipairs(loadingEvents) do connection:Disconnect() end
