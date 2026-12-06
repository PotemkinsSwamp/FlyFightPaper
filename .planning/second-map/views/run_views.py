"""Codex pictures for Tripo, one piece at a time: the front first, then the back drawn from that front.
Run from .planning/second-map/views:  python run_views.py [--front-only] [piece-id ...]   (skips pictures that already exist)
Codex can't save files on this PC (lessons.md), so each picture is copied from ~/.codex/generated_images/<session>/."""
import json, os, re, shutil, subprocess, sys, glob

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = json.load(open(os.path.join(HERE, "pieces.json"), encoding="utf8"))
STYLE = os.path.normpath(os.path.join(HERE, DATA["style"]))
GEN = os.path.join(os.path.expanduser("~"), ".codex", "generated_images")
RULES = ("Use your image generation tool only. The picture you generate is collected by hand afterwards: do NOT run "
         "shell commands, do NOT use computer-use or screen-control tools, and do NOT try any other way to save or copy "
         "files. Do not open Roblox Studio. One generated picture is the whole job.\n\n")
TAIL = ("Plain flat light grey background (RGB about 200, 200, 200), no ground, no shadow, no labels, no words, no "
        "frame. The whole object in view, centred, with at least 80 pixels of empty space round it. One picture, {size}.\n\n"
        "When done, say in one line that the picture is generated.")

def front_prompt(p):
    return (RULES + DATA["style_note"] + "\n\nDraw ONE view: the FRONT of " + p["desc"] + "\n\nSeen straight on "
            "from the front at the height of the object's middle: camera level, no view from above, no perspective "
            "lean. Perfectly upright, flat level bottom, nothing leans or bends that should be straight. "
            + TAIL.format(size=p["size"]))

def back_prompt(p):
    return (RULES + "The attached picture is the FRONT view of " + p["name"] + " for a 3D model.\n\nDraw ONE view: "
            "the BACK of THIS SAME object, seen straight on from directly behind, at the same height and the same "
            "distance. Same size, same height, same proportions and the same place in the picture as the front. Same "
            "colours, materials, light and render style. Round things stay round; parts that stick out to the left on "
            "the front stick out to the right on the back. The back is as detailed as the front: where the front has "
            "lights, panels or decoration, the back has its own (different ones, same style); things that can only be "
            "seen from the front (a printed picture, a door) are not repeated unless the object would really have "
            "them. Camera level, no view from above, perfectly upright. " + TAIL.format(size=p["size"]))

def top_prompt(p):  # a build reference only: Tripo multi-view has no top slot
    return (RULES + "The attached picture is the FRONT view of " + p["name"] + " for a 3D model.\n\nDraw ONE view: "
            "THIS SAME object seen from DIRECTLY ABOVE, looking straight down (a top view, no perspective, no tilt). "
            "Same object, same proportions, same colours, materials, light and render style. Anything round is a "
            "perfect circle from above. " + p.get("top", "") + " " + TAIL.format(size=p["size"]))

def run(prompt, image, out, logname):
    with open(os.path.join(HERE, logname), "w", encoding="utf8") as log:
        subprocess.run(["codex", "exec", "-s", "workspace-write", "--skip-git-repo-check", "-", "-i", image],
                       input=prompt, text=True, encoding="utf8", stdout=log, stderr=subprocess.STDOUT, cwd=HERE,
                       shell=(os.name == "nt"))
    text = open(os.path.join(HERE, logname), encoding="utf8", errors="replace").read()
    m = re.search(r"session id: ([0-9a-f-]+)", text)
    pics = sorted(glob.glob(os.path.join(GEN, m.group(1), "*.png")), key=os.path.getmtime) if m else []
    if not pics:
        print("NO PICTURE", out, flush=True)
        return False
    shutil.copy(pics[-1], out)
    print("ok", out, flush=True)
    return True

FRONT_ONLY = "--front-only" in sys.argv
want = {a for a in sys.argv[1:] if not a.startswith("--")}
for p in DATA["pieces"]:
    if want and p["id"] not in want:
        continue
    front = os.path.join(HERE, p["id"] + "-front.png")
    back = os.path.join(HERE, p["id"] + "-back.png")
    if not os.path.exists(front) and not run(front_prompt(p), STYLE, front, p["id"] + "-front-log.txt"):
        continue
    if not os.path.exists(back) and not FRONT_ONLY:
        run(back_prompt(p), front, back, p["id"] + "-back-log.txt")
    top = os.path.join(HERE, p["id"] + "-top.png")
    if "--top" in sys.argv and not os.path.exists(top):
        run(top_prompt(p), front, top, p["id"] + "-top-log.txt")
