"""Upload paper plane pieces (meshes + their colour/normal/roughness maps) through Roblox Open Cloud.

Run from D:/FlyFightPaper:  python tools/art/upload_paper.py         (Classic, paper-sample/: 12 pieces)
                            python tools/art/upload_paper.py set     (the other parts, paper-set/: every manifest entry)
                            python tools/art/upload_paper.py sheet   (skin copies, skin-sheet/: mesh + crease normal map;
                                                                      also any other FBX there, such as a booster's copies: mesh only)
                            python tools/art/upload_paper.py propeller   (the Propeller Booster, booster-propeller/: its one
                                                                      picture, then each piece in pieces.json)
                            python tools/art/upload_paper.py balloon     (the Balloon Booster, booster-balloon/: the same)
                            python tools/art/upload_paper.py bottles     (the Twin Bottle Rockets, booster-bottles/: the same)
                            python tools/art/upload_paper.py conditions  (the condition looks, conditions/: shapes only)
Then read each uploaded Model's inner MeshId in Studio (the FBX uploads as a Model wrapping a MeshPart; the game
needs the mesh id): `python tools/art/upload_paper.py [set] lua` prints Luau for Studio's execute_luau (Server);
save its JSON output to a file and run `python tools/art/upload_paper.py [set] meshes <file>` to add "mesh" ids.
Resumable: asset ids go into assets/models/planes/<folder>/uploads.json as each one finishes; re-running skips
what is already there. One file at a time (Roblox moderation: upload slowly). Never prints credentials.
"""
import json
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
args = sys.argv[1:]
FOLDERS = {"set": "paper-set", "sheet": "skin-sheet", "propeller": "booster-propeller", "balloon": "booster-balloon", "bottles": "booster-bottles", "conditions": "conditions"}
MODE = args[0] if args[:1] and args[0] in FOLDERS else ""
SET = MODE == "set"
args = args[1:] if MODE else args
D = ROOT / "assets/models/planes" / FOLDERS.get(MODE, "paper-sample")
RECORD = D / "uploads.json"
# The Classic pieces the game shows (AircraftPieces body_standard, nose_0, wings_0, tail_0); stickers are swapped for
# team stickers in game, so they are not needed.
NAMES = ["body-paper-L", "body-paper-R", "nose-paper-L", "nose-paper-R", "nose-accent", "wings-paper-L",
         "wings-paper-R", "wings-accent-L", "wings-accent-R", "tail-paper-L", "tail-paper-R", "tail-accent"]
if SET:
    NAMES = [e["object"] for e in json.loads((D / "manifest.json").read_text())["exports"]]
if MODE == "sheet":  # skins use the skin's own colour picture; each copy brings only its creases
    NAMES = [e["piece_name"] for e in json.loads((D / "manifest.json").read_text())["pieces"]]
    NAMES += sorted(f.stem for f in D.glob("*.fbx") if f.stem not in NAMES)  # copies made elsewhere (propeller_booster.py): no crease map
if MODE == "conditions": NAMES = [e["piece"] for e in json.loads((D / "pieces.json").read_text())["pieces"]]  # bent copies: the shape only, they wear today's pictures
BOOSTER = MODE not in ("", "set", "sheet", "conditions")  # a booster: every piece wears the folder's one picture
if BOOSTER:
    NAMES = ["picture"] + [e["piece"] for e in json.loads((D / "pieces.json").read_text())["pieces"]]
MAPS = () if BOOSTER or MODE == "conditions" else ("normal",) if MODE == "sheet" else ("color", "normal", "roughness")

rec = json.loads(RECORD.read_text()) if RECORD.exists() else {}
if args[:1] == ["lua"]:
    ids = json.dumps({k: v["model"] for k, v in rec.items() if "model" in v and "mesh" not in v})
    sys.exit(print("local H,I,o=game:GetService('HttpService'),game:GetService('InsertService'),{} for k,id in pairs(H:JSONDecode('"
                   + ids + "')) do local m=I:LoadAsset(tonumber(id)) o[k]={mesh=m:FindFirstChildWhichIsA('MeshPart',true)"
                   ".MeshId:match('%d+')} m:Destroy() task.wait() end return H:JSONEncode(o)"))
if args[:1] == ["meshes"]:
    for k, v in json.loads(Path(args[1]).read_text()).items():
        rec[k]["mesh"] = v["mesh"]
    RECORD.write_text(json.dumps(rec, indent=2) + "\n")
    if MODE == "conditions":  # PlaneLooks.luau reads these; run tools/generate_config.py after
        man = json.loads((D / "pieces.json").read_text())
        rows = {r["piece"]: {"mesh": int(rec[r["piece"]]["mesh"]), "centre": r["centre"], "size": r["size"]} for r in man["pieces"] if r["step"] != 2 and "mesh" in rec.get(r["piece"], {})}
        (ROOT / "config/part-conditions.json").write_text(json.dumps({"_comment": "Bent copies of the plane pieces by condition (@0 Crumpled, @1 Creased, @3 Mint; Crisp is the "
            "piece itself: its slimmed mesh is in plane_pieces.py), in the part's own frame, and how a wing's sticker lies on them (lift, slope across, slope along). Written by tools/art/upload_paper.py conditions meshes.",
            "pieces": rows, "stickers": man["stickers"]}, indent=1) + "\n")
    if MODE == "sheet":  # the game reads the copies from config (PlaneLooks.luau); run tools/generate_config.py after
        pieces = {k: {key: int(v[key]) for key in ("mesh", "normal") if key in v} for k, v in sorted(rec.items()) if "mesh" in v}
        (ROOT / "config/skin-pieces.json").write_text(json.dumps({"_comment": "Printed-sheet skin copies of the plane "
            "pieces (mesh + crease normal map ids), written by tools/art/upload_paper.py sheet meshes.", "pieces": pieces},
            indent=1) + "\n")
    sys.exit(print("Mesh ids added:", sum("mesh" in v for v in rec.values()), "of", len(rec)))
for name in NAMES:
    files = [(D / f"{name}.fbx", "model")] + [(D / f"{name}-{k}.png", k) for k in MAPS if (D / f"{name}-{k}.png").exists() or MODE != "sheet"]
    if name == "picture": files = [(D / "color.png", "color")]
    for path, key in files:
        rec.setdefault(name, {})
        if key in rec[name]:
            continue
        out = D / "upload-tmp.json"
        out.unlink(missing_ok=True)
        done = subprocess.run([sys.executable, str(ROOT / "tools/upload_texture.py"), str(path), "--creator", "52064999",
                               "--name", f"FFP {'skin ' if MODE == 'sheet' else 'plane '}{name} {key}"[:50], "--output", str(out)]
                              + (["--model"] if key == "model" else []))
        if done.returncode:
            sys.exit(f"Stopped at {name} {key}; see {out}. Re-run to continue.")
        rec[name][key] = json.loads(out.read_text())["response"]["assetId"]
        out.unlink()
        RECORD.write_text(json.dumps(rec, indent=2) + "\n")
        time.sleep(1)
print("All done:", sum(len(v) for v in rec.values()), "uploads")
