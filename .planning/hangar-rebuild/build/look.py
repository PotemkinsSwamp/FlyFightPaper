"""See the Customize view in the real game (Studio's editor, FFP Test's window). No Play, no save. Options: ORDER.md, "Looking"."""
import base64, json, os, re, subprocess, sys, time
STUDIO = "209a9a18-9218-4ce3-b29c-19131c57ec36"  # FFP Test. Never the other windows.
REPO, HERE = r"D:\FlyFightPaper", os.path.dirname(os.path.abspath(__file__))
CLI = os.path.join(REPO, "tools", "studio_cli.py")
def tool(name, args, *more):
    r = subprocess.run([sys.executable, CLI, name, json.dumps({"studio_id": STUDIO, **args}), *more], capture_output=True, text=True, encoding="utf-8")
    return (r.stdout or r.stderr).strip()
def lua(code): return tool("execute_luau", {"datamodel_type": "Edit", "code": code})
def shot(out, p):
    said = tool("screen_capture", {"datamodel_type": "Edit", "capture_id": "ScreenCapture_%d" % (time.time() % 100000), "camera_position": p[:3], "look_at_position": p[3:]}, out)
    return said
def crop(out, aspect):
    from PIL import Image
    im = Image.open(out); w, h = im.size
    cw = min(w, round(h * aspect)); left = (w - cw) // 2
    im.crop((left, 0, left + cw, h)).save(out)
def put():  # the two files as they are on disk, into a folder of their own beside the game's scripts (never saved)
    said = []
    for name in ("HangarShowroom", "HangarPartsBoard"):
        path = os.path.join(REPO, "src", "client", name + ".luau")
        if not os.path.exists(path): return name + ".luau is not there yet"
        data = base64.b64encode(open(path, "rb").read()).decode()
        lua("_G.LOOK = {} return 'ok'")
        for i in range(0, len(data), 24000): lua('table.insert(_G.LOOK, "%s") return "ok"' % data[i:i + 24000])
        said.append(lua("""
local text = buffer.tostring(game:GetService("EncodingService"):Base64Decode(buffer.fromstring(table.concat(_G.LOOK)))); _G.LOOK = nil
local f, err = loadstring(text); if not f then return "DOES NOT COMPILE " .. tostring(err) end
local C = game.StarterPlayer.StarterPlayerScripts.FlyFightPaper
local m = C:FindFirstChild("Look_%s") or Instance.new("ModuleScript"); m.Name, m.Archivable, m.Source, m.Parent = "Look_%s", false, text, C
return "ok"
""" % (name, name)))
    bad = [s for s in said if s != "ok"]
    return bad and "\n".join(bad) or None
if __name__ == "__main__":
    a = sys.argv[1:]
    if a[0] == "--lua": print(lua(a[1]))
    elif a[0] == "--shot": print(shot(a[1], [float(v) for v in a[2:8]]))
    else:
        clean = a[0] == "--clean"
        wrong = None if clean else put()
        if wrong: raise SystemExit(wrong)
        options = "{ clean = true }" if clean else (a[1] if len(a) > 1 else "{}")
        src = open(os.path.join(HERE, "preview.lua"), encoding="utf-8").read()
        said = lua("local run = (function()\n" + src + "\nend)()\nreturn run(" + options + ")")
        print(said)
        m = re.search(r"ok cam (\S+) (\S+) (\S+) look (\S+) (\S+) (\S+) fov", said)
        if m:
            time.sleep(1.5)
            p = [float(v) for v in m.groups()]
            shot(a[0], p); time.sleep(0.5); print(shot(a[0], p))  # (the first picture after a build can miss the papers)
            r = re.search(r"aspect\s*=\s*([0-9.]+)(?:\s*/\s*([0-9.]+))?", options)
            crop(a[0], float(r.group(1)) / float(r.group(2) or 1) if r else 16 / 9)
