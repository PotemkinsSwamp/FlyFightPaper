"""Swap the repo's MythicalTrailEffects and HangarTrailPreview into the running Play client, then show TRAIL in the
hangar's trail window again.  python hot2.py STUDIO_ID TRAIL   (run from the repo root; nothing is saved)"""
import json, subprocess, sys, tempfile
from pathlib import Path

root = Path("D:/FlyFightPaper")
studio, trail = sys.argv[1], sys.argv[2]
names = ["MythicalTrailEffects", "HangarTrailPreview"]
parts = []
for name in names:
    source = (root / "src/client" / (name + ".luau")).read_text(encoding="utf-8")
    assert "]====]" not in source
    parts.append('put("%s",[====[%s]====])' % (name, source))
code = r'''
local scripts=game.Players.LocalPlayer.PlayerScripts.FlyFightPaper
local host=scripts:FindFirstChild("LivePreview")
if not host then
 host=Instance.new("LocalScript")
 host.Name="LivePreview"
 host.Source=[==[
  local folder=script.Parent
  script:GetAttributeChangedSignal("Rev"):Connect(function()
   local rev=script:GetAttribute("Rev")
   local errors={}
   for _,name in {"MythicalTrailEffects","HangarTrailPreview"} do
    local code=folder:FindFirstChild(name.."_live"..rev)
    if code then
     local ok,fresh=pcall(require,code)
     if ok then local live=require(folder[name]) for k,f in fresh do live[k]=f end
     else table.insert(errors,name..": "..tostring(fresh)) end
    end
   end
   script:SetAttribute("Error",#errors>0 and table.concat(errors," | ") or nil)
   script:SetAttribute("Loaded",rev)
  end)
  script:SetAttribute("Ready",true)
 ]==]
 host.Parent=scripts
 local deadline=os.clock()+8
 repeat task.wait(.1) until host:GetAttribute("Ready") or os.clock()>deadline
 assert(host:GetAttribute("Ready"),"LivePreview did not start")
end
local rev=(host:GetAttribute("Rev") or 0)+1
local function put(name,source)
 local module=Instance.new("ModuleScript")
 module.Name=name.."_live"..rev
 module.Source=source
 module.Parent=scripts
end
''' + "\n".join(parts) + r'''
host:SetAttribute("Rev",rev)
local deadline=os.clock()+10
repeat task.wait(.1) until host:GetAttribute("Loaded")==rev or os.clock()>deadline
local view=game.Players.LocalPlayer.PlayerGui.HangarScreen.Cover.Sheet.Content.BinderSide.PlanePreview
view:SetAttribute("PreviewTrail","")
task.wait(.4)
view:SetAttribute("PreviewTrail","''' + trail + r'''")
task.wait(2.5)
local world=view:FindFirstChildWhichIsA("WorldModel",true)
local folder=world and world:FindFirstChild("TrailPreview",true)
local count=0
if folder then for _,d in folder:GetDescendants() do if d:IsA("BasePart") then count+=1 end end end
return (host:GetAttribute("Loaded")==rev and "live "..rev or "NOT LOADED").." error="..tostring(host:GetAttribute("Error")).." trail="..tostring(folder and folder:GetAttribute("Trail")).." parts="..count
'''
with tempfile.TemporaryDirectory() as temp:
    script = Path(temp) / "hot2.lua"
    script.write_text(code, encoding="utf-8")
    args = dict(studio_id=studio, datamodel_type="Client", code=str(script))
    print(subprocess.check_output([sys.executable, str(root / "tools/studio_cli.py"), "execute_luau", json.dumps(args)], text=True).strip())
