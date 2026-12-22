"""The new rule switched on for real, through the Dev menu's own actions: bots sent from the front, the side and behind; when each
plane crumpled on the player's screen, when the server agreed, and what it cost.  python live.py   (Studio in Play at the menu, muted)"""
import sys, time
from drive import lua
WATCH = r'''
local player=game.Players.LocalPlayer
do -- a lap above the town, from wherever the takeoff leaves the plane
 local state=require(player.PlayerScripts:WaitForChild("FlyFightPaper"):WaitForChild("FlightController")).state
 local pts={Vector3.new(-1000,340,700),Vector3.new(-1000,340,-700),Vector3.new(1000,340,-700),Vector3.new(1000,340,700)}
 local i,first=nil,nil
 state.aimOverride=function(body)
  if not first then local l=body.CFrame.LookVector;first=body.Position+Vector3.new(l.X,0,l.Z).Unit*260;first=Vector3.new(first.X,340,first.Z) end
  local goal=i and pts[i] or first
  if (goal-body.Position).Magnitude<(i and 100 or 60) then
   if i then i=i%4+1 else local near=math.huge;for k,q in pts do local d=(q-body.Position).Magnitude if d<near then near=d;i=k end end end
   goal=pts[i]
  end
  return (goal-body.Position).Unit
 end
end
local Deaths=require(script.Parent:WaitForChild("FlyFightPaper"):WaitForChild("PlaneDeaths")) local me=game.Players.LocalPlayer
local lines,was,t0={},{},os.clock()
local function say(x) table.insert(lines,("%.2f %s"):format(os.clock()-t0,x)) script:SetAttribute("Log",table.concat(lines,"\n"):sub(-3500)) end
script:GetAttributeChangedSignal("Say"):Connect(function() say("-- "..script:GetAttribute("Say")) end)
game:GetService("RunService").PreRender:Connect(function()
 local mine=workspace.Planes:FindFirstChild(tostring(me.UserId))
 for _,m in workspace.Planes:GetChildren() do local r=m:FindFirstChild("Root") if r then
  local near=mine and mine:FindFirstChild("Root") and (r.Position-mine.Root.Position).Magnitude or 999
  local w=was[m] or {} was[m]=w local name=m==mine and "ME" or "bot"
  local dying=Deaths.dying(m) local state=m:GetAttribute("State") local hp=m:GetAttribute("Health")
  if near<120 or m==mine then
   if dying and not w.dying then say(name.." crumples on my screen"..(m~=mine and (", middles %.1f apart"):format(near) or "")..", server still says "..state) end
   if w.dying and not dying and m.Parent then say(name.." CAME BACK") end
   if state=="DESTROYED" and w.state~="DESTROYED" then say(name.." folded by the server: "..tostring(m:GetAttribute("DeathCause"))..", "..tostring(m:GetAttribute("Message"))) end
   if m==mine and w.hp and hp~=w.hp and hp<w.hp then say(("ME health %d to %d"):format(w.hp,hp)) end
  end
  w.dying,w.state,w.hp=dying,state,hp
 end end
end)'''
print(lua("Client", 'local r=game.ReplicatedStorage.FlyFightPaper:WaitForChild("RoundAction",30) task.wait(4) r:FireServer("mapReady") task.wait(2) r:FireServer("join") for i=1,20 do task.wait(1) local m=workspace.Planes:FindFirstChild(tostring(game.Players.LocalPlayer.UserId)) if m and m:GetAttribute("State")=="DESK" and i>5 then return "at desk "..i end end return "no desk"'), flush=True)
lua("Client", f'local s=Instance.new("LocalScript") s.Name="ClaudeWatch" s.Source=[==[{WATCH}]==] s.Parent=game.Players.LocalPlayer.PlayerScripts local n=settings().Network n.InboundNetworkMinDelayMs=25 n.OutboundNetworkMinDelayMs=25 return 1')
print(lua("Client", 'local R=game.ReplicatedStorage.FlyFightPaper R.RoundAction:FireServer("devRams") R.FlightAction:FireServer("launch") task.wait(14) return "rule "..tostring(R:GetAttribute("ScreenRams"))'), flush=True)
for weak in (False, True):
    for way in ("front", "side", "behind"):
        me = 'workspace.Planes:FindFirstChild(tostring(game.Players:GetPlayers()[1].UserId))'
        lua("Server", f'local m={me} for i=1,60 do m={me} if m and m:GetAttribute("State")=="FLYING" and not m:GetAttribute("Protected") then break end if m and m:GetAttribute("State")=="DESK" then break end task.wait(.2) end return 1')
        lua("Client", f'local R=game.ReplicatedStorage.FlyFightPaper local m=workspace.Planes:FindFirstChild(tostring(game.Players.LocalPlayer.UserId)) if m and m:GetAttribute("State")=="DESK" then R.FlightAction:FireServer("launch") task.wait(10) end return 1')
        lua("Server", f'local m={me} m:SetAttribute("Health",{20 if weak else "m:GetAttribute([[MaxHealth]])"}) for _,q in workspace.Planes:GetChildren() do if q~=m and q:GetAttribute("State")=="FLYING" then q:SetAttribute("Health",{"q:GetAttribute([[MaxHealth]])" if weak else 40}) end end return 1')
        lua("Client", f'game.Players.LocalPlayer.PlayerScripts.ClaudeWatch:SetAttribute("Say","{way}, {"I am the weaker" if weak else "the bot is the weaker"}") game.ReplicatedStorage.FlyFightPaper.RoundAction:FireServer("devRamBot","{way}") task.wait(5) return 1')
print(lua("Client", 'local n=settings().Network n.InboundNetworkMinDelayMs=0 n.OutboundNetworkMinDelayMs=0 return game.Players.LocalPlayer.PlayerScripts.ClaudeWatch:GetAttribute("Log")'))
