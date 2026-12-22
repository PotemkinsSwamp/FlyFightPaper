import json,sys,time
from drive import lua,install
CONDS=json.loads(sys.argv[1]);SECS=float(sys.argv[2]);TAG=sys.argv[3]
def net(i,ij,o,oj,l=0): return f'local n=settings().Network n.InboundNetworkMinDelayMs={i} n.InboundNetworkJitterMs={ij} n.OutboundNetworkMinDelayMs={o} n.OutboundNetworkJitterMs={oj} n.InboundNetworkLossPercent={l} n.OutboundNetworkLossPercent={l} return "net {i}/{o}"'
chk=open('chk.luau').read().replace('\n',' ')
print(lua("Client",'local r=game.ReplicatedStorage.FlyFightPaper:WaitForChild("RoundAction",30) task.wait(4) r:FireServer("mapReady") task.wait(2) r:FireServer("join") for i=1,20 do task.wait(1) local m=workspace.Planes:FindFirstChild(tostring(game.Players.LocalPlayer.UserId)) if m and m:GetAttribute("State")=="DESK" and i>5 then return "at desk "..i end end return "no desk"'),flush=True)
install(CONDS[0]["cfg"]);print(lua("Client",net(*CONDS[0]["net"])))
print(lua("Client",'game.ReplicatedStorage.FlyFightPaper.FlightAction:FireServer("launch") task.wait(10) return "launched"'),flush=True)
for k,c in enumerate(CONDS):
    if k:
        lua("Client",net(*c["net"]))
        lua("Server",'game.ServerScriptService.ClaudeProbe:SetAttribute("Config",[==['+json.dumps(c["cfg"])+']==]) return 1')
    t=time.time();print(c["cfg"]["cond"],lua("Client",chk),flush=True)
    time.sleep(max(0,SECS-(time.time()-t)))
    print("   end",lua("Client",chk),"passes",lua("Server",'return game.ServerScriptService.ClaudeProbe:GetAttribute("Count")'),flush=True)
print(lua("Server",'local s=game.ServerScriptService.ClaudeProbe s:SetAttribute("Stop",true) task.wait(3) return game.ReplicatedStorage.ClaudeServerLog:GetAttribute("Parts")'),flush=True)
lua("Client",net(0,0,0,0))
lua("Client",'task.wait(3) game.Players.LocalPlayer.PlayerScripts.ClaudeProbe:SetAttribute("Analyse",true) return 1')
for _ in range(90):
    time.sleep(2);f=lua("Client",'local s=game.Players.LocalPlayer.PlayerScripts.ClaudeProbe return tostring(s:GetAttribute("Finished")).." "..tostring(s:GetAttribute("Done"))')
    if not f.startswith("nil"): break
print("analysis",f)
def pull(dm,name):
    n=int(lua(dm,f'return game.ReplicatedStorage.{name}:GetAttribute("Parts")'))
    out="".join(lua(dm,f'return game.ReplicatedStorage.{name}.p{i+1}.Value') for i in range(n));json.loads(out);return out
open(TAG+"-client.json","w").write(pull("Client","ClaudeResult"));open(TAG+"-server.json","w").write(pull("Server","ClaudeServerLog"))
