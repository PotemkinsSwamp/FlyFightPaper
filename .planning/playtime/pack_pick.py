"""Put the "Pick one!" pieces where the concept draws them, pack them for upload and draw a check picture.

    python .planning/playtime/pack_pick.py        (after cut_pick.py and wheel_face.py)

Places and sizes are read off the approved concept (.planning/playtime/chest-open.png, 1920 x 1080), except the chest
(Alan 2026-11-28): a wide open wooden chest nearly as wide as the screen, coin mounds at its ends and a dip in the
middle, about its bottom quarter off the screen, the three prizes sitting in it (his yes to
.planning/playtime/pick-one-wide-chest.jpg). For that the two notes sit 40 lower than the concept, each with a dark
shadow baked under it (pale paper on gold had no brightness step), and whole coins of the chest are drawn again in
front of the feet of the notes (never over their words).
Writes assets/ui/playtime/ready/pick-*.png (the upload pictures), pick-layout.json (what PickOneLayout.luau holds)
and .planning/playtime/pick/_preview.png (the screen as it rests after the opening, words in the game's lettering).
"""
from pathlib import Path
import glob
import json
import cv2
import numpy as np
import rectpack
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / ".planning/playtime/pick"
CONCEPT = ROOT / "assets/ui/playtime/concept"
OUT = ROOT / "assets/ui/playtime/ready"
STORE = 1.35  # small pieces are stored this much bigger than they are drawn on the 1920 sheet (sharp on big screens)
PAD, SIZE = 6, 1024
NOTE_DROP = 40  # the notes sit this much lower than the concept draws them, on the coin mounds
CHEST_W, LID_TOP = 1847, 342  # the open chest: how wide it is drawn, and where the top of its lid is on the sheet
MOUTH_ROW = 437  # the row of the open chest picture where the coins of the dip lie: the prizes pop out from here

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
    "note-yellow": (289, 327 + NOTE_DROP, 336, 5),
    "note-cream": (1287, 330 + NOTE_DROP, 385, 5),
    "spin": (780, 790, 344, 6),
    "pencil": (938, 150, 62, 6),
    "pin": (934, 484, 48, 6),
    "coin1": (0, 0, 74, 7), "coin2": (0, 0, 74, 7), "coin3": (0, 0, 72, 7), "coin4": (0, 0, 68, 7),
    "coin5": (0, 0, 52, 7), "coin6": (0, 0, 56, 7),
}
WORDS = {"note-yellow": (318, 596), "note-cream": (1318, 1640)}  # how far across the words of each note reach
WHEEL = (620, 172, 670)  # the plate's box: centre 955, 507
layout = {"pieces": {}, "tiles": [], "chest": {}, "wheel": {"x": WHEEL[0], "y": WHEEL[1], "w": WHEEL[2]},
          "noteDrop": NOTE_DROP}

packer = rectpack.newPacker(rotation=False)
stored = {}
for name, (x, y, w, z) in PLACE.items():
    im = Image.open(SRC / f"{name}.png").convert("RGBA")
    if name in WORDS:  # a hard dark-crayon shadow, down and right
        f = im.width / w
        note, im = im, Image.new("RGBA", (im.width + round(7 * f), im.height + round(9 * f)), (0, 0, 0, 0))
        shade = Image.merge("RGBA", (*Image.new("RGB", note.size, (70, 40, 20)).split(), note.getchannel("A").point(lambda v: int(v * 0.55))))
        im.alpha_composite(shade, (round(7 * f), round(9 * f)))
        im.alpha_composite(note)
        w += 7
    h = round(w * im.height / im.width)
    big = im.resize((round(w * STORE), round(h * STORE)), Image.LANCZOS)
    stored[name] = (big, x, y, w, h, z)
    packer.add_rect(big.width + 2 * PAD, big.height + 2 * PAD, rid=name)

# The open chest, and its coins that come in front of the notes: every whole coin (gold face, orange side) under a
# note whose top is below the words of the note, or beside the words and not far above the foot of the note.
chest_im = Image.open(SRC / "chest-open.png").convert("RGBA")
K = CHEST_W / chest_im.width
CHEST_LEFT = 955 - CHEST_W / 2
art = np.array(chest_im)
solid = ((art[..., 3] > 0) & (art[..., :3].astype(int).sum(axis=2) / 3 > 95)).astype(np.uint8)  # not the dark outlines
n, labels, stats, _ = cv2.connectedComponentsWithStats(solid, 4)
front = np.zeros(solid.shape, np.uint8)
for i in range(1, n):
    x, y, w, h, area = stats[i]
    if area < 150 or w > 300:  # (specks; the long gold rim band)
        continue
    r, g, b = art[..., :3][labels == i].mean(axis=0)
    if not (r > 215 and g > 100 and b < 110):
        continue
    left, right, top = CHEST_LEFT + x * K, CHEST_LEFT + (x + w) * K, LID_TOP + y * K
    name = "note-yellow" if (left + right) / 2 < 955 else "note-cream"
    _, nx, ny, nw, nh, _ = stored[name]
    if right < nx - 70 or left > nx + nw - 7 + 70 or abs((left + right) / 2 - 955) < 330:
        continue
    beside = right < WORDS[name][0] or left > WORDS[name][1]
    if top > ny + nh - 9 - (120 if beside else 30):  # (- 9: the foot of the paper, not of its shadow)
        front[labels == i] = 255
front = cv2.dilate(front, np.ones((9, 9), np.uint8))  # the outlines of the coins come with them
half = art.shape[1] // 2
for name, (a, b) in {"coins-left": (0, half), "coins-right": (half, art.shape[1])}.items():
    part = art[:, a:b].copy()
    part[..., 3] = np.minimum(part[..., 3], front[:, a:b])
    im = Image.fromarray(part)
    x0, y0, x1, y1 = im.getbbox()
    im = im.crop((x0, y0, x1, y1))
    stored[name] = (im, round(CHEST_LEFT + (a + x0) * K, 1), round(LID_TOP + y0 * K, 1), round(im.width * K, 1), round(im.height * K, 1), 6)
    packer.add_rect(im.width + 2 * PAD, im.height + 2 * PAD, rid=name)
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
assert len(layout["pieces"]) == len(stored), "a piece did not fit"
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

# The three poses of the chest, all drawn with the box the same width and standing on the same spot (the middle of
# the bottom edge of the box, under the bottom of the screen). The open one is too big for one picture: two halves.
def box(im):
    a = np.array(im)[..., 3] > 40
    rows = range(int(im.height * 0.80), int(im.height * 0.93))
    return (float(np.median([np.argmax(a[y]) for y in rows])), float(np.median([im.width - np.argmax(a[y][::-1]) for y in rows])))


left, right = box(chest_im)
BOX_W = (right - left) * K
foot = LID_TOP + chest_im.height * K
cut = chest_im.width // 2
for i, (a, b) in enumerate([(0, cut + 2), (cut, chest_im.width)]):  # (2 shared columns: no seam)
    chest_im.crop((a, 0, b, chest_im.height)).save(OUT / f"pick-chest-open-{i + 1}.png")
layout["chest"]["open"] = {"w": round(CHEST_W), "h": round(chest_im.height * K), "ax": round((left + right) / 2 * K, 1),
                           "tiles": [{"x": 0, "w": round((cut + 2) * K, 1)}, {"x": round(cut * K, 1), "w": round((chest_im.width - cut) * K, 1)}]}
layout["chest"]["x"], layout["chest"]["foot"] = round(CHEST_LEFT + (left + right) / 2 * K, 1), round(foot)
for pose in ("closed", "half"):
    im = Image.open(SRC / f"chest-{pose}.png").convert("RGBA")
    left, right = box(im)
    k = BOX_W / (right - left)
    if max(im.size) > SIZE:
        shrink = SIZE / max(im.size)
        im = im.resize((round(im.width * shrink), round(im.height * shrink)), Image.LANCZOS)
        left, right, k = left * shrink, right * shrink, k / shrink
    im.save(OUT / f"pick-chest-{pose}.png")
    layout["chest"][pose] = {"w": round(im.width * k), "h": round(im.height * k), "ax": round((left + right) / 2 * k)}
(OUT / "pick-chest-open.png").unlink(missing_ok=True)  # (the small chest's)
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


def words(lines, cx, cy, size, gap=1.12, across=None):
    d = ImageDraw.Draw(back)
    font = ImageFont.truetype(FONT, size)
    if across:  # as the game's PaperUI.fitWords: the widest line no wider than `across`
        wide = max(d.textlength(line, font=font) for line in lines)
        if wide > across:
            size = int(size * across / wide)
            font = ImageFont.truetype(FONT, size)
    top = cy - (len(lines) - 1) * size * gap / 2
    for i, line in enumerate(lines):
        d.text((cx, top + i * size * gap), line, font=font, fill=INK, anchor="mm", stroke_width=1, stroke_fill=INK)


mouth_y = LID_TOP + MOUTH_ROW * K
RAYS = 900
layout["rays"] = {"x": round(955 - RAYS / 2), "y": round(mouth_y - RAYS * 0.98), "w": RAYS}
over(chest_im, CHEST_LEFT, LID_TOP, CHEST_W)
soft = rays.copy()  # the light lies on the open lid, behind the prizes, at 60%
soft.putalpha(soft.getchannel("A").point(lambda v: int(v * 0.6)))
over(soft, 955 - RAYS / 2, mouth_y - RAYS * 0.98, RAYS, RAYS)
over(wheel, WHEEL[0], WHEEL[1], WHEEL[2])
for name in ("note-yellow", "note-cream", "coins-left", "coins-right", "title", "spin", "pencil", "pin"):
    big, x, y, w, h, z = stored[name]
    over(big, x, y, w, h)
close = Image.open(ROOT / ".planning/playtime/pieces/close.png")
over(close, 1594, 79)
words(["2,000 Paper"], 456, 612 + NOTE_DROP, 52, across=276)
words(["30 min 2x Paper +", "30 min 2x XP"], 1478, 607 + NOTE_DROP, 50, across=322)
# The wheel's words, upright at rest, toward the rim of the slices wide enough for them.
import math
NAMES = [["2,000", "Paper"], ["30 min 2x Paper", "+ 30 min 2x XP"], ["Sticker", "chest"], ["4,000", "Paper"], None, None]  # (config order)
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
