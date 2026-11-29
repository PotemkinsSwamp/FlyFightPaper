"""Put the "Pick one!" pieces where the concept draws them, pack them for upload and draw a check picture.

    python .planning/playtime/pack_pick.py        (after cut_pick.py and wheel_face.py)

Places and sizes are read off the approved concept (.planning/playtime/chest-open.png, 1920 x 1080), except the chest:
Alan 2026-11-28, the wooden chest, not squished, its bottom quarter off the screen, everything coming out of it.
Writes assets/ui/playtime/ready/pick-*.png (the upload pictures), pick-layout.json (what PickOneLayout.luau holds)
and .planning/playtime/pick/_preview.png (the screen as it rests after the opening, words in the game's lettering).
"""
from pathlib import Path
import glob
import json
import numpy as np
import rectpack
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / ".planning/playtime/pick"
CONCEPT = ROOT / "assets/ui/playtime/concept"
OUT = ROOT / "assets/ui/playtime/ready"
STORE = 1.35  # small pieces are stored this much bigger than they are drawn on the 1920 sheet (sharp on big screens)
PAD, SIZE = 6, 1024

# The pencil: Codex drew a whole long pencil; the concept's is short. Its plain yellow shaft is shortened.
pencil = Image.open(CONCEPT / "pick-pencil.png").convert("RGBA")
pencil = pencil.crop(pencil.getbbox())
short = Image.new("RGBA", (pencil.width, pencil.height - 200), (0, 0, 0, 0))
short.paste(pencil.crop((0, 0, pencil.width, 225)), (0, 0))
short.paste(pencil.crop((0, 425, pencil.width, pencil.height)), (0, 225))
short.save(SRC / "pencil.png")
pin = Image.open(CONCEPT / "pick-pin.png").convert("RGBA")
pin.crop(pin.getbbox()).save(SRC / "pin.png")

# name: (x, y, width on the sheet); the height follows the piece's own shape. z: drawing order.
PLACE = {
    "title": (663, 78, 620, 6),
    "note-yellow": (289, 327, 336, 5),
    "note-cream": (1287, 330, 385, 5),
    "spin": (780, 790, 344, 6),
    "pencil": (938, 150, 62, 6),
    "pin": (934, 484, 48, 6),
    "coin1": (0, 0, 74, 7), "coin2": (0, 0, 74, 7), "coin3": (0, 0, 72, 7), "coin4": (0, 0, 68, 7),
    "coin5": (0, 0, 52, 7), "coin6": (0, 0, 56, 7),
    "coin-spill": (1300, 968, 190, 4),  # coins that landed on the paper beside the chest
}
WHEEL = (620, 172, 670)  # the plate's box: centre 955, 507
CHEST_X, BOX_W = 955, 640  # the chest's middle, and how wide its box is drawn
layout = {"pieces": {}, "tiles": [], "chest": {}, "wheel": {"x": WHEEL[0], "y": WHEEL[1], "w": WHEEL[2]}}

packer = rectpack.newPacker(rotation=False)
stored = {}
for name, (x, y, w, z) in PLACE.items():
    im = Image.open(SRC / f"{name}.png").convert("RGBA")
    h = round(w * im.height / im.width)
    big = im.resize((round(w * STORE), round(h * STORE)), Image.LANCZOS)
    stored[name] = (big, x, y, w, h, z)
    packer.add_rect(big.width + 2 * PAD, big.height + 2 * PAD, rid=name)
for _ in range(2):
    packer.add_bin(SIZE, SIZE)
packer.pack()
sheets = {}
for b, x, y, w, h, name in packer.rect_list():
    sheets.setdefault(b, Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0)))
    big, px, py, pw, ph, z = stored[name]
    sheets[b].paste(big, (x + PAD, y + PAD))
    layout["pieces"][name] = {"sheet": b + 1, "rx": x + PAD, "ry": y + PAD, "rw": big.width, "rh": big.height,
                              "x": px, "y": py, "w": pw, "h": ph, "z": z}
assert len(layout["pieces"]) == len(PLACE), "a piece did not fit"
OUT.mkdir(parents=True, exist_ok=True)
for b, im in sheets.items():
    im.save(OUT / f"pick-{b + 1}.png")
layout["sheets"] = len(sheets)

# The notebook paper: 2 x 2 tiles at full size.
paper = Image.open(SRC / "paper.png")
px, py = map(int, (SRC / "paper-box.txt").read_text().split(",")[:2])
hw, hh = (paper.width + 1) // 2, (paper.height + 1) // 2
for i in range(4):
    x, y = (i % 2) * hw, (i // 2) * hh
    tile = paper.crop((x, y, min(paper.width, x + hw), min(paper.height, y + hh)))
    tile.save(OUT / f"pick-tile-{i + 1}.png")
    layout["tiles"].append({"x": px + x, "y": py + y, "w": tile.width, "h": tile.height})

# The chest's three poses, each its own picture, all drawn with the box the same width and standing on the same spot
# (the middle of the box's bottom edge). `foot` is where the open chest's bottom edge is: a quarter of it below the screen.
poses = {}
for pose in ("closed", "half", "open"):
    im = Image.open(SRC / f"chest-{pose}.png").convert("RGBA")
    a = np.array(im)[..., 3] > 40
    rows = range(int(im.height * 0.80), int(im.height * 0.93))
    left = float(np.median([np.argmax(a[y]) for y in rows]))
    right = float(np.median([im.width - np.argmax(a[y][::-1]) for y in rows]))
    k = BOX_W / (right - left)
    if max(im.size) > SIZE:
        shrink = SIZE / max(im.size)
        im = im.resize((round(im.width * shrink), round(im.height * shrink)), Image.LANCZOS)
        left, right, k = left * shrink, right * shrink, k / shrink
    im.save(OUT / f"pick-chest-{pose}.png")
    poses[pose] = (im, k, (left + right) / 2)
    layout["chest"][pose] = {"w": round(im.width * k), "h": round(im.height * k), "ax": round((left + right) / 2 * k)}
open_h = layout["chest"]["open"]["h"]
layout["chest"]["x"], layout["chest"]["foot"] = CHEST_X, round(1080 + open_h * 0.25)
rays = Image.open(SRC / "rays.png")
rays.save(OUT / "pick-rays.png")
wheel = Image.open(OUT / "pick-wheel.png")
layout["wheel"]["slices"] = json.load(open(OUT / "pick-wheel.json"))

# ---- the check picture ----------------------------------------------------------------------------------------------
FONT = glob.glob("C:/Program Files/Roblox/Versions/*/content/fonts/Kalam-Regular.ttf")[0]
INK = (40, 30, 24)
back = Image.open(ROOT / "assets/ui/playtime/sheets/pick-blank.png").convert("RGBA").resize((1920, 1080), Image.LANCZOS)


def over(im, x, y, w=None, h=None):
    if w:
        im = im.resize((round(w), round(h or w * im.height / im.width)), Image.LANCZOS)
    layer = Image.new("RGBA", back.size, (0, 0, 0, 0))
    layer.paste(im, (round(x), round(y)))
    back.alpha_composite(layer)


def words(lines, cx, cy, size, gap=1.12):
    d = ImageDraw.Draw(back)
    font = ImageFont.truetype(FONT, size)
    top = cy - (len(lines) - 1) * size * gap / 2
    for i, line in enumerate(lines):
        d.text((cx, top + i * size * gap), line, font=font, fill=INK, anchor="mm", stroke_width=1, stroke_fill=INK)


chest = layout["chest"]
mouth_y = chest["foot"] - chest["open"]["h"] * 0.42  # about where the box's rim is
RAYS = 900  # they stay on the paper: its top edge is about 880 above the chest's mouth
over(rays, CHEST_X - RAYS / 2, mouth_y - RAYS * 0.98, RAYS, RAYS)
layout["rays"] = {"x": round(CHEST_X - RAYS / 2), "y": round(mouth_y - RAYS * 0.98), "w": RAYS}
im, k, ax = poses["open"]
over(im, CHEST_X - chest["open"]["ax"], chest["foot"] - chest["open"]["h"], chest["open"]["w"], chest["open"]["h"])
over(wheel, WHEEL[0], WHEEL[1], WHEEL[2])
for name in ("note-yellow", "note-cream", "title", "spin", "pencil", "pin"):
    big, x, y, w, h, z = stored[name]
    over(big, x, y, w, h)
close = Image.open(ROOT / ".planning/playtime/pieces/close.png")
over(close, 1594, 79)
words(["3,000 Paper"], 456, 612, 52)
words(["1 h 2x Paper +", "1 h 2x XP"], 1478, 607, 50)
# The wheel's words, upright at rest, toward the rim of the slices wide enough for them.
import math
NAMES = [["3,000", "Paper"], ["1 h 2x Paper", "+ 1 h 2x XP"], ["Sticker", "chest"], ["5,000", "Paper"], None, None]
for s, lines in zip(layout["wheel"]["slices"]["slices"], NAMES):
    if s["words"] and lines:
        a = math.radians((s["from"] + s["to"]) / 2)
        r = s["words"] * WHEEL[2] / 2
        words(lines, 955 + r * math.sin(a), 507 - r * math.cos(a), 30 if len(lines[0]) < 9 else 26, 1.0)
layout["mouth"] = round(mouth_y)
json.dump(layout, open(OUT / "pick-layout.json", "w"), indent=1)
(ROOT / "src/client/PickOneLayout.luau").write_text(
    "-- Where every \"Pick one!\" piece sits (sheet pixels, 1920 x 1080) and where it is on its upload sheet.\n"
    "-- Made by .planning/playtime/pack_pick.py from the approved concept; do not edit by hand.\n"
    "return game:GetService(\"HttpService\"):JSONDecode([==[" + json.dumps(layout, separators=(",", ":")) + "]==])\n",
    encoding="utf-8", newline="\n")
back.convert("RGB").save(SRC / "_preview.png")
for b, im in sheets.items():
    check = Image.new("RGB", im.size, (128, 128, 128))
    check.paste(im, (0, 0), im)
    check.save(SRC / f"_check-pick-{b + 1}.png")
print(json.dumps(layout["chest"]), layout["sheets"], "sheet(s)")
