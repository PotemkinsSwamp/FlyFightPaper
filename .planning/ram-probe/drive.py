import json,os,subprocess,sys
SID="35312c13-cfa7-4cbf-8647-61919b15c02b";ROOT="D:/FlyFightPaper";HERE=os.path.dirname(os.path.abspath(__file__))
def lua(dm,code,t=120):
    r=subprocess.run(["python",ROOT+"/tools/studio_cli.py","execute_luau",json.dumps({"datamodel_type":dm,"code":code,"studio_id":SID})],capture_output=True,text=True,encoding="utf-8",env=dict(os.environ,T=str(t),FULL="1",PYTHONIOENCODING="utf-8"),cwd=ROOT)
    return r.stdout.strip()
def install(cfg):
    s=open(HERE+"/server_probe.luau",encoding="utf-8").read();c=open(HERE+"/client_probe.luau",encoding="utf-8").read()
    print(lua("Client",'local p=game.Players.LocalPlayer.PlayerScripts local o=p:FindFirstChild("ClaudeProbe") if o then o:Destroy() end local s=Instance.new("LocalScript") s.Name="ClaudeProbe" s.Source=[==['+c+']==] s.Parent=p task.wait(1) return s:GetAttribute("Ready")'))
    print(lua("Server",'local p=game.ServerScriptService local s=Instance.new("Script") s.Name="ClaudeProbe" s.Source=[==['+s+']==] s:SetAttribute("Config",[==['+json.dumps(cfg)+']==]) s.Parent=p task.wait(1) return s:GetAttribute("Ready")'))
if __name__=="__main__":
    a=sys.argv[1]
    if a=="install": install(json.loads(sys.argv[2]))
    elif a=="lua": print(lua(sys.argv[2],sys.argv[3]))
    elif a=="save":
        out=lua("Client",'return game.ReplicatedStorage.ClaudeResult.Value');log=lua("Server",'return game.ReplicatedStorage.ClaudeServerLog.Value')
        open(HERE+"/"+sys.argv[2]+"-client.json","w").write(out);open(HERE+"/"+sys.argv[2]+"-server.json","w").write(log);print(len(out),len(log))
