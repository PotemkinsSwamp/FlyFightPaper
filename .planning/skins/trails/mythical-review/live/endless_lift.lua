-- Run on the private Studio Play server after solo.lua: the player's plane never runs out of lift, this Play only.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsRunning() and run:IsServer())
local server=game.ServerScriptService
local name="EndlessLiftPreview"
local helper=server:FindFirstChild(name)
if not helper then
 helper=Instance.new("Script")
 helper.Name=name
 -- The game and the Studio command window have different module caches (as in solo.lua).
 helper.Source=[=[
  local service=require(game.ServerScriptService.FlyFightPaper.BotService)
  local bots=service.active
  while not bots do task.wait(.1) bots=service.active end
  script:SetAttribute("Ready",true)
  while true do
   -- A fresh plane after a crash is a new pilot record: mark it again.
   for _,pilot in pairs(bots.flight.pilots) do
    if pilot.kind~="bot" then pilot.keepLift=true end
   end
   task.wait(1)
  end
 ]=]
 helper.Parent=server
end
local deadline=os.clock()+8
repeat task.wait(.1) until helper:GetAttribute("Ready") or os.clock()>deadline
assert(helper:GetAttribute("Ready"),"Endless lift did not start")
return "OK"
