"""One frozen moment of a big trail, old above new, from six places, in FFP Test's Edit, no Play (2026-12-23):
    python .planning/engine-research/trail-stills.py STUDIO_ID KIND NEW_FILE OUT.jpg
Both fly the same two seconds of the same turn in the same place; each is shown alone. About 40 s."""
import json, os, subprocess, sys, tempfile
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
here, tmp = Path(__file__).parent, Path(tempfile.mkdtemp())
studio, kind, new, out = sys.argv[1:]
text = Path(new).read_text(encoding="utf8")
n = 1
while "]" + "=" * n + "]" in text: n += 1
def run(tool, args, *more): return subprocess.run([sys.executable, str(here.parent.parent / "tools/studio_cli.py"), tool, json.dumps({"studio_id": studio, "datamodel_type": "Edit", **args}), *more], env={**os.environ, "T": "120"}, capture_output=True, text=True, encoding="utf8").stdout
def lua(code):
    f = tmp / "c.lua"; f.write_text(code, encoding="utf8"); return run("execute_luau", {"code": str(f)})
head = (here / "trail-side-by-side.lua").read_text(encoding="utf8").split("\nclear()\n")[0]
head = head.replace("@@STEM@@", Path(new).stem).replace("@@NEW@@", "[" + "=" * n + "[\n" + text + "]" + "=" * n + "]")
VIEWS = {"whole": ((0, 436, 288), (0, 398, 352)), "chase": ((42, 415, 365), (12, 406, 382)), "ahead": ((-4, 414, 404), (24, 402, 350)), "behind": ((-52, 412, 312), (6, 400, 326)), "close": ((15, 405, 343), (33, 402, 343)), "tail": ((4, 402, 336), (12, 396, 318))}
if os.environ.get("VIEWS"): VIEWS = {v: VIEWS[v] for v in os.environ["VIEWS"].split(",")} # e.g. VIEWS=close,tail # chase: as the pilot, the others as somebody else
rows = []
for view, (eye, at) in VIEWS.items():
    print(view, lua(head + """
clear() local PLANE local L={old=module("old"),new=module("new")} local shapes=loadShapes()
local f=Instance.new("Folder") f.Name="TrailCompare" f.Archivable=false f.Parent=workspace.CurrentCamera
local eye=Vector3.new(%s)
for name,E in L do local dart=Instance.new("Model") dart.Name=name dart.Parent=f PLANE=dart
 local wing=Instance.new("WedgePart") wing.Name="Root" wing.Anchored=true wing.Color=Color3.new(1,1,1) wing.Size=Vector3.new(0.6,12,14) wing.Parent=dart
 local home=Instance.new("Folder") home.Name="trail" home.Parent=f local first=E.new("%s",home,shapes,Root:FindFirstChild("Assets"),0,nil,nil,PLANE) for i=1,3 do E.step(first,i/60,CFrame.new(0,900,-i),1,eye) end task.wait(name=="new" and 2.5 or 1) E.destroy(first)
 local s=E.new("%s",home,shapes,Root:FindFirstChild("Assets"),0,nil,nil,PLANE) s.pencilSeed=4242 s.phase=1 if s.rocket then s.rocket.other=%s end
 for i=0,150 do local now=i/60 local a=1.05+(now-2.5)*110/34
  local p=Vector3.new(math.cos(a)*34,402+6*math.sin(a),350+math.sin(a)*34)
  local cf=CFrame.lookAt(p,p+Vector3.new(-math.sin(a),0.15*math.cos(a),math.cos(a)))*CFrame.Angles(0,0,-0.7)
  wing.CFrame=cf*CFrame.Angles(0,0,math.pi/2) s.nextPose=0 E.step(s,now,cf*CFrame.new(0,0,7),1,eye) end home.Parent=dart
end
f.new.Parent=nil _G.TrailStill={f=f,new=nil} for _,e in shapes do e.part:Destroy() end
local keep=Instance.new("Folder") return "ready"
""".replace("f.new.Parent=nil _G.TrailStill={f=f,new=nil}", "local store=game.ServerStorage:FindFirstChild('TrailStill') or Instance.new('Folder') store.Name='TrailStill' store.Archivable=false store.Parent=game.ServerStorage store:ClearAllChildren() f.new.Parent=store").replace("local keep=Instance.new(\"Folder\") ", "") % (",".join(map(str, eye)), kind, kind, "false" if view == "chase" else "true")).strip()[-300:])
    pair = []
    for name in ("old", "new"):
        if name == "new": lua("local f=workspace.CurrentCamera.TrailCompare local s=game.ServerStorage.TrailStill f.old.Parent=nil s.new.Parent=f task.wait(0.5)")
        shot = tmp / f"{view}-{name}.png"
        run("screen_capture", {"capture_id": f"{view}_{name}", "camera_position": eye, "look_at_position": at}, str(shot))
        pair.append(Image.open(shot).convert("RGB"))
    rows.append(pair)
lua("local s=game.ServerStorage:FindFirstChild('TrailStill') if s then s:Destroy() end for _,d in workspace.CurrentCamera:GetChildren() do if d.Name=='TrailCompare' then d:Destroy() end end for _,d in game.StarterPlayer.StarterPlayerScripts.FlyFightPaper:GetChildren() do if d.Name=='LTEnew' or d.Name=='LTEpart' then d:Destroy() end end")
w, h = rows[0][0].size
crop = (int(w / 2 - h * 0.75), 0, int(w / 2 + h * 0.75), h)
cw = crop[2] - crop[0]
sheet = Image.new("RGB", (cw * len(rows), h * 2))
pen, font = ImageDraw.Draw(sheet), ImageFont.truetype("arialbd.ttf", 40)
for i, (view, pair) in enumerate(zip(VIEWS, rows)):
    for j, im in enumerate(pair):
        sheet.paste(im.crop(crop), (i * cw, j * h)); pen.text((i * cw + 16, j * h + 12), f"{('OLD', 'NEW')[j]} {view}", fill="white", stroke_width=3, stroke_fill="black", font=font)
sheet.thumbnail((2400, 2400)); sheet.save(out, quality=90); print(out, sheet.size)
