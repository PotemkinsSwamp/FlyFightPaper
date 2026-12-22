"""Same frame, same shot, the switch flipped in between: do the aim ring and the shot's hit read exactly the same?
  python same.py   (Studio in Play, the player flying, muted)"""
import time
from drive import lua
CLIENT = r'''
local R=game.ReplicatedStorage.FlyFightPaper
local S=require(script.Parent:WaitForChild("FlyFightPaper"):WaitForChild("FlightController")).state
local catalog=require(R.Shared.Catalog).new(require(R.Generated.Catalog),require(R.Generated.Gameplay))
local n,differ,none=0,0,0
local c=game:GetService("RunService").PreRender:Connect(function()
 if not S.leadFor then none+=1 return end
 for _,id in {"pellet","staple","paperclip","popper"} do
  R:SetAttribute("ScreenRams",nil) local a=S.leadFor(catalog:get(id))
  R:SetAttribute("ScreenRams","on") local b=S.leadFor(catalog:get(id))
  if a or b then n+=1 if a~=b then differ+=1 end else none+=1 end
 end
 R:SetAttribute("ScreenRams",nil)
end)
task.wait(20) c:Disconnect() script:SetAttribute("Result",("aim ring: %d readings, %d differ (no target in %d)"):format(n,differ,none))'''
SERVER = r'''
local D=game.ServerScriptService.FlyFightPaper local R=game.ReplicatedStorage.FlyFightPaper
local C=require(D.CombatService) local step,old=C.step,C.planeHit
local n,hits,differ=0,0,0
C.planeHit=function(self,shot,delta,now)
 local was=R:GetAttribute("ScreenRams")
 R:SetAttribute("ScreenRams",nil) local a,ta=old(self,shot,delta,now)
 R:SetAttribute("ScreenRams","on") local b,tb=old(self,shot,delta,now)
 R:SetAttribute("ScreenRams",was)
 n+=1 if a then hits+=1 end if a~=b or ta~=tb then differ+=1 end
 return a,ta
end
task.wait(20) C.planeHit=old script:SetAttribute("Result",("shots: %d checks, %d hits, %d differ"):format(n,hits,differ))'''
def install(dm, parent, kind, source):
    lua(dm, f'local s=Instance.new("{kind}") s.Name="ClaudeSame" s.Source=[==[{source}]==] s.Parent={parent} return 1')
install("Client", "game.Players.LocalPlayer.PlayerScripts", "LocalScript", CLIENT)
install("Server", "game.ServerScriptService", "Script", SERVER)
time.sleep(23)
print(lua("Client", 'local s=game.Players.LocalPlayer.PlayerScripts.ClaudeSame local r=s:GetAttribute("Result") s:Destroy() return tostring(r)'))
print(lua("Server", 'local s=game.ServerScriptService.ClaudeSame local r=s:GetAttribute("Result") s:Destroy() return tostring(r)'))
