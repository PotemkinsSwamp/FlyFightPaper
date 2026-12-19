"""See the hangar in the real game (Studio's editor, First Fold place), from the desk camera.
  python .planning/hangar-look/ingame/look.py OUT.png "{ yaw = 40 }"     build the hangar, aim the camera, save a picture
  python .planning/hangar-look/ingame/look.py --lua "return 1 + 1"        run Luau in the editor (read-only looks, measurements)
  python .planning/hangar-look/ingame/look.py --shot OUT.png X Y Z  AX AY AZ   picture from a free camera spot, looking at a point
Options (a Luau table): yaw (degrees, looking around), fov and back (lens and distance; the game has 77 and 22.8, the defaults), others = true
(all 12 hangars with stand-in planes), desk = "DeskNorth1", name, health, full, lift, liftMax, daily (a goals list), clean = true.
Rojo is live: a saved src/client/HangarWalls.luau is in Studio about a second later; then run this again."""
import json, subprocess, sys, time
STUDIO = "7f405328-c755-4e46-ac4f-46b1489c906e"  # FlyFightPaper(First Fold). Never the other window.
CLI = r"D:\FlyFightPaper\tools\studio_cli.py"
def tool(name, args, *more):
    r = subprocess.run([sys.executable, CLI, name, json.dumps({"studio_id": STUDIO, **args}), *more], capture_output=True, text=True)
    return (r.stdout or r.stderr).strip()
def lua(code): return tool("execute_luau", {"datamodel_type": "Edit", "code": code})
if sys.argv[1] == "--lua":
    print(lua(sys.argv[2]))
elif sys.argv[1] == "--shot":
    p = [float(v) for v in sys.argv[3:9]]
    print(tool("screen_capture", {"capture_id": "ScreenCapture_%d" % (time.time() % 100000), "camera_position": p[:3], "look_at_position": p[3:]}, sys.argv[2]))
else:
    print(lua("return require(game.ServerStorage.ClaudePreview:Clone())(%s)" % (sys.argv[2] if len(sys.argv) > 2 else "{}")))
    print(tool("screen_capture", {"capture_id": "ScreenCapture_%d" % (time.time() % 100000)}, sys.argv[1]))
