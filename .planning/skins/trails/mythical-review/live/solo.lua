-- Run only in the private Studio Play server. Stop restores the normal roster.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsRunning() and run:IsServer())
assert(#game.Players:GetPlayers()<=1,"Solo preview requires a private single-player test")
local server=game.ServerScriptService
local name="SoloTrailPreview"
local helper=server:FindFirstChild(name)
if not helper then
 helper=Instance.new("Script")
 helper.Name=name
 -- The game and the Studio command window have different module caches.
 helper.Source=[=[
  local service=require(game.ServerScriptService.FlyFightPaper.BotService)
  local bots=service.active
  while not bots do task.wait(.1) bots=service.active end
  service.fill=function() end
  bots.enabled=false
  local removing={}
  for _,pilot in pairs(bots.flight.pilots) do
   if pilot.kind=="bot" then table.insert(removing,pilot) end
  end
  for _,pilot in removing do
   if bots.flight.byId[pilot.id]==pilot then
    bots.flight:remove(pilot,"vacancy")
    bots.brains[pilot.id]=nil
   end
  end
  script:SetAttribute("Ready",true)
 ]=]
 helper.Parent=server
end
local deadline=os.clock()+8
repeat task.wait(.1) until helper:GetAttribute("Ready") or os.clock()>deadline
assert(helper:GetAttribute("Ready"),"Solo preview did not start")
return "OK"
