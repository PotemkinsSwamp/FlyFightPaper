"""Pack the Treasure Map pieces into upload sheets (after cut_map.py and path_map.py).

    python .planning/playtime/pack_map.py

The blank sheet goes up as a 2x2 grid of tiles (each under Roblox's 1024 limit, full size); every other piece is packed
at full size into 1024 sheets, 6 px of clear space round each. Writes assets/ui/playtime/ready/map-*.png,
assets/ui/playtime/ready/map-layout.json (piece -> sheet, spot, size, and where it sits on the 1920 x 1080 screen) and a
by-eye check picture of each sheet on grey (map-check-*.png, not uploaded).
"""
from pathlib import Path
import json
import rectpack
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / ".planning/playtime/pieces"
OUT = ROOT / "assets/ui/playtime/ready"
OUT.mkdir(parents=True, exist_ok=True)
PAD, SIZE = 6, 1024
pieces = json.load(open(SRC / "pieces.json"))
layout = {"tiles": [], "pieces": {}}

sheet = Image.open(SRC / "sheet.png")
sp = pieces.pop("sheet")
hw, hh = (sheet.width + 1) // 2, (sheet.height + 1) // 2
for i in range(4):
    x, y = (i % 2) * hw, (i // 2) * hh
    tile = sheet.crop((x, y, min(sheet.width, x + hw), min(sheet.height, y + hh)))
    tile.save(OUT / f"map-tile-{i + 1}.png")
    layout["tiles"].append({"file": f"map-tile-{i + 1}", "x": sp["x"] + x, "y": sp["y"] + y, "w": tile.width, "h": tile.height})

packer = rectpack.newPacker(rotation=False)
for name, p in pieces.items():
    packer.add_rect(p["w"] + 2 * PAD, p["h"] + 2 * PAD, rid=name)
for _ in range(4):
    packer.add_bin(SIZE, SIZE)
packer.pack()
sheets = {}
for b, x, y, w, h, name in packer.rect_list():
    sheets.setdefault(b, Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0)))
    sheets[b].paste(Image.open(SRC / f"{name}.png"), (x + PAD, y + PAD))
    p = pieces[name]
    layout["pieces"][name] = {"sheet": b + 1, "rx": x + PAD, "ry": y + PAD, "w": p["w"], "h": p["h"], "x": p["x"],
                              "y": p["y"], "z": p["z"], **({"way": p["way"]} if "way" in p else {})}
assert len(layout["pieces"]) == len(pieces), "a piece did not fit"
for b, im in sheets.items():
    used = im.getbbox()
    im.save(OUT / f"map-{b + 1}.png")
    check = Image.new("RGB", im.size, (128, 128, 128))
    check.paste(im, (0, 0), im)
    check.save(SRC / f"_check-map-{b + 1}.png")
for i in range(4):
    t = Image.open(OUT / f"map-tile-{i + 1}.png")
    check = Image.new("RGB", t.size, (128, 128, 128))
    check.paste(t, (0, 0), t)
    check.save(SRC / f"_check-tile-{i + 1}.png")
layout["path"] = json.load(open(SRC / "path.json"))
# Where the concept wrote each stop's words (centre and line height), in walking order; the game writes them in Kalam.
layout["words"] = {
    "stop01": [[517, 880, 42]], "stop02": [[736, 878, 40]], "stop03": [[962, 880, 42]], "stop04": [[1200, 868, 38], [1210, 909, 42]],
    "stop05": [[1468, 882, 44]], "stop06": [[1531, 597, 40]], "stop07": [[1272, 596, 42]], "stop08": [[965, 596, 38], [969, 637, 42]],
    "stop09": [[693, 596, 40]], "stop10": [[432, 596, 40]], "stop11": [[424, 359, 40]], "stop12": [[656, 357, 36], [661, 392, 38]],
    "stop13": [[899, 362, 42]], "stop14": [[1105, 358, 40]], "stop15": [[1318, 359, 42]], "stop16": [[1553, 363, 44]],
}
layout["plane_heading"] = -36  # the plane picture points this way (degrees, screen y down), measured on map-c.png
json.dump(layout, open(OUT / "map-layout.json", "w"), indent=1)
# The same layout for the game, as a module the Treasure Map screen reads.
(ROOT / "src/client/TreasureMapLayout.luau").write_text(
    "-- Where every Treasure Map piece sits (sheet pixels, 1920 x 1080) and where it is on its upload sheet.\n"
    "-- Made by .planning/playtime/pack_map.py from the approved concept; do not edit by hand.\n"
    "return game:GetService(\"HttpService\"):JSONDecode([==[" + json.dumps(layout, separators=(",", ":")) + "]==])\n",
    encoding="utf-8")
print(len(sheets), "sheets,", len(layout["pieces"]), "pieces, 4 tiles")
