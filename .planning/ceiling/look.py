"""See the classroom ceiling in the real game (Studio's editor, First Fold place), in the match's light. No Play, no save.
  python .planning/ceiling/look.py SHEET.jpg                  the judge: nine views on one sheet (about 60 seconds)
  python .planning/ceiling/look.py SHEET.jpg --only climb     only the views whose name has this word in it
  python .planning/ceiling/look.py --one OUT.png VIEW         one view, full size (names in VIEWS below)
  python .planning/ceiling/look.py --plane OUT.png X Y Z CLIMB HEADING    a plane anywhere, seen by the chase camera
  python .planning/ceiling/look.py --shot OUT.png X Y Z  AX AY AZ         free camera: from a spot, looking at a point
  ... --pick B                                                which of the looks to show (any of the lines above)
  python .planning/ceiling/look.py --lua "return 1 + 1"       run Luau in the editor (looks and measurements only)
  python .planning/ceiling/look.py --clean                    put the place's own light back (always the last thing you do)
Rojo is live: a saved src/client/CeilingLook.luau is in Studio about a second later; then run this again. Every picture is
cut to 16:9 from the middle of Studio's wide window, so it shows what a player sees."""
import json, os, re, subprocess, sys, time
STUDIO = "bb7e5470-cd37-42ec-9f2d-e796b970f169"  # FlyFightPaper(First Fold). Never the other window.
HERE = os.path.dirname(os.path.abspath(__file__)); CLI = r"D:\FlyFightPaper\tools\studio_cli.py"
VIEWS = {  # plane: x, y, z, climb, heading (degrees); or cam: from, looking at
    "climb-300": dict(plane=(-420, 300, -150, 55, 200)), "climb-450": dict(plane=(-420, 450, -150, 55, 200)),
    "climb-540": dict(plane=(-420, 540, -150, 55, 200)), "climb-595": dict(plane=(-420, 590, -150, 55, 200)),
    "level-570": dict(plane=(-350, 570, 520, 0, -35)), "level-250": dict(plane=(-300, 250, 500, 8, -20)),
    "straight-up-400": dict(plane=(-420, 400, -150, 88, 180)),
    "desk": dict(plane=(-225, 112, 850, 4, 0)), "room": dict(cam=(-1250, 330, 900, 300, 330, -200)),
}
def tool(name, args, *more):
    r = subprocess.run([sys.executable, CLI, name, json.dumps({"studio_id": STUDIO, **args}), *more], capture_output=True, text=True, encoding="utf-8")
    return (r.stdout or r.stderr).strip()
def lua(code): return tool("execute_luau", {"datamodel_type": "Edit", "code": code})
def build(options): return lua("return require(game.ServerStorage.ClaudeCeilingPreview:Clone())(%s)" % options)
def shot(out, p):
    said = tool("screen_capture", {"capture_id": "ScreenCapture_%d" % (time.time() * 10 % 1000000), "camera_position": p[:3], "look_at_position": p[3:]}, out)
    from PIL import Image
    im = Image.open(out).convert("RGB"); w, h = im.size; cw = min(w, round(h * 16 / 9)); left = (w - cw) // 2
    im.crop((left, 0, left + cw, h)).save(out); return said
def view(out, v, extra=""):
    said = build("{ plane = { %s }%s }" % (", ".join(map(str, v["plane"])), extra) if "plane" in v else "{ _ = 0%s }" % extra)
    if not said.startswith("ok"): sys.exit(said)
    m = re.search(r"cam (\S+) (\S+) (\S+) look (\S+) (\S+) (\S+)", said)
    shot(out, [float(x) for x in m.groups()] if m else list(v["cam"])); return said
a = sys.argv[1:]
pick = a[a.index("--pick") + 1] if "--pick" in a else ""
EXTRA = ", old = true" if "--old" in a else (", pick = %r" % pick).replace("'", '"') if pick else ""
if a[0] == "--lua": print(lua(a[1]))
elif a[0] == "--install":  # (Claude's)
    src = open(os.path.join(HERE, "preview.lua"), encoding="utf-8").read()
    print(lua('local m = game.ServerStorage:FindFirstChild("ClaudeCeilingPreview") or Instance.new("ModuleScript")\n'
              'm.Name, m.Archivable = "ClaudeCeilingPreview", true\nm.Source = [==[' + src + ']==]\nm.Parent = game.ServerStorage\nreturn #m.Source'))
elif a[0] == "--clean": print(build("{ clean = true }"))
elif a[0] == "--one": print(view(a[1], VIEWS[a[2]], EXTRA))
elif a[0] == "--plane": print(view(a[1], dict(plane=tuple(float(x) for x in a[2:7])), EXTRA))
elif a[0] == "--shot": print(view(a[1], dict(cam=tuple(float(x) for x in a[2:8])), EXTRA))
else:
    from PIL import Image, ImageDraw, ImageFont
    extra = EXTRA; only = a[a.index("--only") + 1] if "--only" in a else ""
    tiles, folder = [], os.path.join(HERE, "shots"); os.makedirs(folder, exist_ok=True)
    for name, v in VIEWS.items():
        if only in name:
            f = os.path.join(folder, name + ".png"); said = view(f, v, extra); im = Image.open(f); im.thumbnail((800, 450))
            ImageDraw.Draw(im).text((10, 8), name, fill=(255, 255, 0), font=ImageFont.truetype("arialbd.ttf", 24), stroke_width=3, stroke_fill=(0, 0, 0)); tiles.append(im)
    cols = min(3, len(tiles)); w, h = tiles[0].size
    sheet = Image.new("RGB", (cols * w, -(-len(tiles) // cols) * h))
    for i, im in enumerate(tiles): sheet.paste(im, (i % cols * w, i // cols * h))
    sheet.save(a[0], quality=90); print(said, "->", a[0])
