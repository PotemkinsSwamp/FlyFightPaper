"""A check picture of the Treasure Map pieces put together (my own check before Studio; the screen itself is assembled
in Studio by src/client/TreasureMap.luau). Shows the same moment as the concept: 5 stops reached, 3 taken, 4:12 to go.

    python .planning/playtime/preview_map.py      -> .planning/playtime/pieces/_preview.png and _compare.png
"""
from pathlib import Path
import glob, json
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
P = ROOT / ".planning/playtime/pieces"
pieces = json.load(open(P / "pieces.json"))
words = json.load(open(P / "words.json"))
path = json.load(open(P / "path.json"))
concept = Image.open(ROOT / ".planning/playtime/map-c.png").convert("RGBA")
FONT = glob.glob("C:/Program Files/Roblox/Versions/*/content/fonts/Kalam-Regular.ttf")[0]
INK = (40, 30, 24, 255)
LINES = {1: ["100 Paper"], 2: ["5 min 2x XP"], 3: ["100 Paper"], 4: ["30 min", "15 min 2x Paper"], 5: ["150 Paper"],
         6: ["5 min 2x XP"], 7: ["150 Paper"], 8: ["1 h", "400 Paper"], 9: ["200 Paper"], 10: ["5 min 2x XP"],
         11: ["200 Paper"], 12: ["1 h 30", "30 min 2x XP"], 13: ["250 Paper"], 14: ["5 min 2x XP"], 15: ["250 Paper"], 16: ["2 h"]}

out = concept.copy()
def put(name, at=None, turn=0):
    p = pieces[name]
    im = Image.open(P / f"{name}.png").convert("RGBA")
    x, y = (p["x"], p["y"]) if at is None else (round(at[0] - im.width / 2), round(at[1] - im.height / 2))
    if turn:
        im = im.rotate(-turn, expand=True, resample=Image.BICUBIC)
        x, y = round(at[0] - im.width / 2), round(at[1] - im.height / 2)
    out.alpha_composite(im, (x, y))

def along(s):
    pts, ss = np.array(path["points"]), np.array(path["s"])
    return np.interp(s, ss, pts[:, 0]), np.interp(s, ss, pts[:, 1])

put("sheet")
earned, taken, frac = 5, 3, 1 - 252 / 450
s0, s1 = path["stops"][5], path["stops"][6]
room = min(70, (s1 - s0) / 3)
plane_s = s0 + room + (s1 - s0 - 2 * room) * frac
spot = along(plane_s)
for name in sorted(k for k in pieces if k.startswith("trail")):
    if pieces[name]["s"] <= plane_s:
        put(name)
for name in ["title", "footer", "start", "close"] + [f"stop{i:02d}" for i in range(1, 17)] + ["chest"]:
    put(name)
d = ImageDraw.Draw(out)
def size_for(text, ink_w):  # the size at which the words are as wide as the concept's lettering (the game does the same)
    return 100 * ink_w / d.textlength(text, font=ImageFont.truetype(FONT, 100))
def write(text, cx, cy, size, anchor="mm"):
    d.text((cx, cy), text, font=ImageFont.truetype(FONT, round(size)), fill=INK, anchor=anchor, stroke_width=1, stroke_fill=INK)
for i in range(1, 17):
    spots = words[f"stop{i:02d}"]
    size = min(min(size_for(line, w), cap) for line, (_, _, _, w, cap) in zip(LINES[i], spots))  # one label, one size
    for line, (cx, cy, h, w, cap) in zip(LINES[i], spots):
        write(line, cx, cy, size)
write("Next stop in 4:12", 1626, 132, size_for("Next stop in 4:12", 412), anchor="rm")
STAR, TICK = (-38, 27), (45, 10)
MARKS = {4: ((52, 25), (96, 2))}
for i in range(1, earned + 1):
    cx, cy = along(path["stops"][i])
    star, tick = MARKS.get(i, (STAR, TICK))
    put("star", (cx + star[0], cy + star[1]))
    if i <= taken:
        put("tick", (cx + tick[0], cy + tick[1]))
e = 2.0
a, b = along(plane_s - e), along(plane_s + e)
heading = np.degrees(np.arctan2(b[1] - a[1], b[0] - a[0]))
put("plane", spot, turn=heading - (-36))
out.convert("RGB").save(P / "_preview.png")
both = Image.new("RGB", (1920, 2160 + 20), (255, 255, 255))
both.paste(concept.convert("RGB"), (0, 0)); both.paste(out.convert("RGB"), (0, 1100))
both.save(P / "_compare.png")
print("saved")
