"""Edit a Mythical trail while Play keeps running (Alan 2026-12-10: watch it fly, give notes, see the change).

    python .planning/skins/trails/mythical-review/live/hot.py STUDIO_ID [trail_id]

Sends the repo's src/client/MythicalTrailEffects.luau into the running Play client and swaps the game's own copy of
its functions, then puts the trail on again so the new code draws. The new code runs as an ordinary game script, not
with the Studio tool's extra rights, so what shows is what the real game can draw (Spirit Wake looked right in a
tool-run preview and never drew in the game). Nothing is saved; Stop Play clears it.
"""
import json, subprocess, sys, tempfile
from pathlib import Path

root = Path(__file__).resolve().parents[5]
studio = sys.argv[1]
trail = sys.argv[2] if len(sys.argv) > 2 else "spirit_wake"
source = (root / "src/client/MythicalTrailEffects.luau").read_text(encoding="utf-8")
assert "]====]" not in source
code = 'local source=[====[' + source + ']====]\nlocal trail="' + trail + '"\n' + r'''
local scripts=game.Players.LocalPlayer.PlayerScripts.FlyFightPaper
local host=scripts:FindFirstChild("LiveTrail")
if not host then
 host=Instance.new("LocalScript")
 host.Name="LiveTrail"
 -- Runs in the game's own script world: it can reach the table the game's trail code already holds.
 host.Source=[==[
  local live=require(script.Parent.MythicalTrailEffects)
  local player=game.Players.LocalPlayer
  script:GetAttributeChangedSignal("Rev"):Connect(function()
   local ok,fresh=pcall(require,script:WaitForChild("Code"..script:GetAttribute("Rev")))
   if not ok then script:SetAttribute("Error",tostring(fresh)) return end
   for name,f in fresh do live[name]=f end
   script:SetAttribute("Error",nil)
   -- Off and on again: each plane throws its old trail away and builds one from the new code.
   player:SetAttribute("DevTrail",nil)
   task.wait(.25)
   player:SetAttribute("DevTrail",script:GetAttribute("Trail"))
   script:SetAttribute("Loaded",script:GetAttribute("Rev"))
  end)
  script:SetAttribute("Ready",true)
 ]==]
 host.Parent=scripts
 local deadline=os.clock()+8
 repeat task.wait(.1) until host:GetAttribute("Ready") or os.clock()>deadline
 assert(host:GetAttribute("Ready"),"LiveTrail did not start")
end
local rev=(host:GetAttribute("Rev") or 0)+1
local module=Instance.new("ModuleScript")
module.Name="Code"..rev
module.Source=source
module.Parent=host
host:SetAttribute("Trail",trail)
host:SetAttribute("Rev",rev)
local deadline=os.clock()+10
repeat task.wait(.1) until host:GetAttribute("Loaded")==rev or host:GetAttribute("Error") or os.clock()>deadline
return if host:GetAttribute("Loaded")==rev then "live "..rev else "FAILED "..tostring(host:GetAttribute("Error"))
'''
with tempfile.TemporaryDirectory() as temp:
    script = Path(temp) / "hot.lua"
    script.write_text(code, encoding="utf-8")
    args = dict(studio_id=studio, datamodel_type="Client", code=str(script))
    print(subprocess.check_output([sys.executable, str(root / "tools/studio_cli.py"), "execute_luau", json.dumps(args)], text=True).strip())
