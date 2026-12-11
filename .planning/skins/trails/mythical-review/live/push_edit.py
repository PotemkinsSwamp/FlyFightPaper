"""Put repo files into the open place's scripts in Edit (unsaved), as a Rojo sync would, and say if each compiles.
Args: STUDIO_ID [path:Name:Service ...] (no files named: the trail scripts)."""
import json, subprocess, sys, tempfile
from pathlib import Path

root = Path("D:/FlyFightPaper")
studio = sys.argv[1]
# repo file -> (script name, service, sibling it sits beside when it has to be made)
FILES = {"src/client/CompactMesh.luau": ("CompactMesh", "StarterPlayer", "MythicalTrailEffects"),
         "src/client/MythicalTrailEffects.luau": ("MythicalTrailEffects", "StarterPlayer", None),
         "src/client/LegendaryTrailEffects.luau": ("LegendaryTrailEffects", "StarterPlayer", None),
         "src/client/RocketSmoke.luau": ("RocketSmoke", "StarterPlayer", None),
         "src/generated/Trails.luau": ("Trails", "ReplicatedStorage", None)}
if sys.argv[2:]:
    FILES = {a.split(":")[0]: (a.split(":")[1], a.split(":")[2], None) for a in sys.argv[2:]}
parts = []
for path, (name, service, beside) in FILES.items():
    source = (root / path).read_text(encoding="utf-8")
    assert "]====]" not in source
    parts.append('put("%s","%s",%s,[====[%s]====])' % (name, service, '"%s"' % beside if beside else "nil", source))
code = r'''
local out={}
local function find(name,service)
 local found={}
 for _,d in game:GetService(service):GetDescendants() do
  if d.Name==name and d:IsA("ModuleScript") and (name~="Trails" or d.Parent.Name=="Generated") then table.insert(found,d) end
 end
 return found
end
local function put(name,service,beside,source)
 local found=find(name,service)
 if #found==0 and beside then
  local near=find(beside,service)
  assert(#near==1,beside.." found "..#near.." times")
  local made=Instance.new("ModuleScript")
  made.Name=name
  made.Parent=near[1].Parent
  found={made}
 end
 assert(#found==1,name.." found "..#found.." times")
 local same=found[1].Source:gsub("\r","")==source
 found[1].Source=source
 local compiled,problem=loadstring(source)
 table.insert(out,found[1]:GetFullName()..(same and " (already equal)" or " updated")..(compiled and "" or " DOES NOT COMPILE: "..tostring(problem)))
end
''' + "\n".join(parts) + '\nreturn table.concat(out,"\\n")\n'
with tempfile.TemporaryDirectory() as temp:
    script = Path(temp) / "push.lua"
    script.write_text(code, encoding="utf-8")
    args = dict(studio_id=studio, datamodel_type="Edit", code=str(script))
    print(subprocess.check_output([sys.executable, str(root / "tools/studio_cli.py"), "execute_luau", json.dumps(args)], text=True).strip())
