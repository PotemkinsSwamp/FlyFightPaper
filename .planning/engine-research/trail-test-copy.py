"""The light-mode branch in FFP Test's Edit, with a switch back to the old trails, for light-fight.lua and trail-pairs.lua (2026-12-23).
Run it in the branch's folder (C:/Users/gutie/AppData/Local/Temp/ffp-light); nothing is saved in the place:
    python D:/FlyFightPaper/.planning/engine-research/trail-test-copy.py STUDIO_ID put     the branch's files, and the trails from before (OLD) beside them
    python D:/FlyFightPaper/.planning/engine-research/trail-test-copy.py STUDIO_ID back    main's files again, the extra scripts gone, sound and graphics level as they were
The switch: LocalPlayer's DevOldTrails in Play, _G.BenchOld in Edit. `put` also mutes and sets the lowest graphics level."""
import json, os, subprocess, sys, tempfile
OLD = "2d0e2d408" # the branch before any trail was made lighter
TOOLS, CLIENT = "D:/FlyFightPaper/tools/", "game.StarterPlayer.StarterPlayerScripts.FlyFightPaper"
studio, what = sys.argv[1:]
tmp = tempfile.mkdtemp().replace("\\", "/")
def git(*a): return subprocess.run(["git", *a], capture_output=True, check=True).stdout
def show(ref, file): return git("show", f"{ref}:{file}").replace(b"\r\n", b"\n")
def lua(code):
    f = tmp + "/c.lua"; open(f, "w", encoding="utf8", newline="\n").write(code)
    print(subprocess.run([sys.executable, TOOLS + "studio_cli.py", "execute_luau", json.dumps({"studio_id": studio, "datamodel_type": "Edit", "code": f})], capture_output=True, text=True).stdout.strip())
def push(data, name, target):
    f = f"{tmp}/{name}.luau"; open(f, "wb").write(data)
    subprocess.run([sys.executable, TOOLS + "studio_push.py", studio, f, target], check=True)
ROOTS = {"src/client/": CLIENT, "src/shared/": "game.ReplicatedStorage.FlyFightPaper.Shared", "src/generated/": "game.ReplicatedStorage.FlyFightPaper.Generated"}
def place(file):
    root = next(r for r in ROOTS if file.startswith(r)); name = file[len(root):].removesuffix(".luau").removesuffix(".client")
    return ROOTS[root], name
files = git("diff", "--name-only", "main...light-mode", "--", "src").decode().split()
new = [f for f in files if subprocess.run(["git", "cat-file", "-e", "main:" + f], capture_output=True).returncode]
if what == "put":
    lua("".join(f'do local p = {place(f)[0]} if not p:FindFirstChild("{place(f)[1]}") then local s = Instance.new("ModuleScript") s.Name = "{place(f)[1]}" s.Parent = p end end ' for f in new) + f'''
local C = {CLIENT} local o = C:FindFirstChild("OldTrails") or Instance.new("Folder") o.Name = "OldTrails" o.Parent = C
for _, n in {{ "LegendaryTrailEffects", "MythicalTrailEffects", "RocketSmoke", "CompactMesh", "EffectThrift" }} do if not o:FindFirstChild(n) then local s = Instance.new("ModuleScript") s.Name = n s.Parent = o end end
workspace:SetAttribute("DevMute", true) local r = settings().Rendering r.QualityLevel, r.EditQualityLevel = Enum.QualityLevel.Level01, Enum.QualityLevel.Level01 return "places made, mute on, lowest level"''')
    for f in files:
        root, name = place(f); data = show("light-mode", f)
        if name == "PlaneTrails":
            t = data.decode()
            for a, b in (('local Legendary = require(script.Parent.LegendaryTrailEffects)\n', '''local function oldTrails() return Players.LocalPlayer and Players.LocalPlayer:GetAttribute("DevOldTrails") or _G.BenchOld end
local NewTrails, OldTrails, whose = require(script.Parent.LegendaryTrailEffects), require(script.Parent.OldTrails.LegendaryTrailEffects), setmetatable({}, { __mode = "k" })
local Legendary = setmetatable({ new = function(...) local L = if oldTrails() then OldTrails else NewTrails; local e = L.new(...); whose[e] = L; return e end }, { __index = NewTrails })
for _, name in { "rest", "wake", "destroy", "step", "wakePoint" } do Legendary[name] = function(e, ...) return whose[e][name](e, ...) end end
'''), ("\tlocal shape = spec.join and shapes[spec.model]\n", "\tif oldTrails() then return nil end\n\tlocal shape = spec.join and shapes[spec.model]\n")):
                assert t.count(a) == 1, a
                t = t.replace(a, b)
            data = t.encode()
        push(data, name, f"{root}[\"{name}\"]")
    for n in ("LegendaryTrailEffects", "MythicalTrailEffects", "RocketSmoke"): push(show(OLD, f"src/client/{n}.luau"), n, f"{CLIENT}.OldTrails.{n}")
    for n in ("CompactMesh", "EffectThrift"): push(f"return require(script.Parent.Parent.{n})\n".encode(), n, f"{CLIENT}.OldTrails.{n}")
else:
    for f in files:
        if f not in new: root, name = place(f); push(show("main", f), name, f"{root}[\"{name}\"]")
    lua("".join(f'do local s = {place(f)[0]}:FindFirstChild("{place(f)[1]}") if s then s:Destroy() end end ' for f in new) + f'''
local o = {CLIENT}:FindFirstChild("OldTrails") if o then o:Destroy() end workspace:SetAttribute("DevMute", nil)
for _, n in {{ "TrailPair", "TrailPairStop", "TrailPairView", "TrailPairHold", "TrailPairHeld", "TrailPairEye", "TrailPairAim" }} do workspace:SetAttribute(n, nil) end
_G.BenchOld = nil local r = settings().Rendering r.QualityLevel, r.EditQualityLevel = Enum.QualityLevel.Level12, Enum.QualityLevel.Level21 return "main's files, extras gone, sound on, level 12 / 21"''')
