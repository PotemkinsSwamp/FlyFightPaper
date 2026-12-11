-- Run on the private Studio Play server: matches that start from now on last ten hours, this Play only, so a
-- review flight is not stopped by the report card every eight minutes.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsRunning() and run:IsServer())
local server=game.ServerScriptService
local name="LongMatchPreview"
local helper=server:FindFirstChild(name)
if not helper then
 helper=Instance.new("Script")
 helper.Name=name
 -- The game and the Studio command window have different module caches (as in solo.lua).
 helper.Source=[=[
  local ok,err=pcall(function()
   require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay).rounds.duration_seconds=36000
  end)
  script:SetAttribute("Error",if ok then nil else tostring(err))
  script:SetAttribute("Ready",true)
 ]=]
 helper.Parent=server
end
local deadline=os.clock()+8
repeat task.wait(.1) until helper:GetAttribute("Ready") or os.clock()>deadline
assert(helper:GetAttribute("Ready"),"Long match did not start")
assert(not helper:GetAttribute("Error"),helper:GetAttribute("Error"))
return "OK"
