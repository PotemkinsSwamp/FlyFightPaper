"""Whole-screen check picture of "Pick one!" with the wide chest (assets/ui/playtime/sheets/chest-wide.png), the prizes sitting in it.

    python .planning/playtime/preview_pick_wide.py 1.23 342 40 out.jpg 0.6 30 120 chest-wide.png 595 545

Arguments: chest scale, the lid top on the 1920 sheet, how far the notes drop, the file, the rays strength, how far coins
may climb a note under its words and at its corners, the sprite, its front rim row and its dip row. Shown to Alan
2026-11-28; pack_pick.py takes these numbers once he has said yes, and this file goes."""
import glob, json, math, sys
from pathlib import Path
import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path("D:/FlyFightPaper")
SRC = ROOT / ".planning/playtime/pick"
READY = ROOT / "assets/ui/playtime/ready"
K, TOP, NOTE_DY, OUTFILE = float(sys.argv[1]), float(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
RAYS_A = float(sys.argv[5]) if len(sys.argv) > 5 else 0.6
CX = 955
SPRITE = sys.argv[8] if len(sys.argv) > 8 else 'chest-wide.png'
RIM_Y = int(sys.argv[9]) if len(sys.argv) > 9 else 585
DIP_Y = int(sys.argv[10]) if len(sys.argv) > 10 else 545
CORNER = int(sys.argv[7]) if len(sys.argv) > 7 else 110
WORDS = {'note-yellow': (318, 596), 'note-cream': (1318, 1640)}
LIFT = int(sys.argv[6]) if len(sys.argv) > 6 else 34

# the chest sprite, cleaned of its faint halo
chest = np.array(Image.open(ROOT / "assets/ui/playtime/sheets" / SPRITE).convert("RGBA"))
chest[chest[..., 3] < 40] = 0
n, labels, stats, _ = cv2.connectedComponentsWithStats((chest[..., 3] > 0).astype(np.uint8), 8)
keep = 1 + int(np.argmax(stats[1:, cv2.CC_STAT_AREA]))
chest[labels != keep] = 0
ys, xs = np.nonzero(chest[..., 3])
x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
chest = chest[y0:y1, x0:x1]
print("chest sprite", chest.shape, "placed w,h", round(chest.shape[1] * K), round(chest.shape[0] * K))
LEFT = CX - chest.shape[1] * K / 2


def to_sprite(sx, sy):
    return (sx - LEFT) / K, (sy - TOP) / K


# front layer: whole coins (and the box) whose middle lies below the notes' feet
luma = chest[..., :3].astype(int).sum(axis=2) / 3
solid = ((chest[..., 3] > 0) & (luma > 95)).astype(np.uint8)  # everything but the dark crayon outlines
n, labels, stats, cents = cv2.connectedComponentsWithStats(solid, 4)
NOTES = {"note-yellow": (289, 327 + NOTE_DY, 336), "note-cream": (1287, 330 + NOTE_DY, 385)}
feet = {}
for name, (x, y, w) in NOTES.items():
    im = Image.open(SRC / f"{name}.png")
    feet[name] = y + round(w * im.height / im.width)
front = np.zeros(solid.shape, np.uint8)
RIM = RIM_Y - y0  # the front rim's top edge on the sprite: everything from here down is in front
for i in range(1, n):
    x, y, w, h, area = stats[i]
    if area < 150:
        continue
    r, g, b = chest[..., :3][labels == i].mean(axis=0)
    if not (r > 215 and g > 100 and b < 110):  # coins: gold faces, orange sides
        continue
    sheet_x, sheet_top = LEFT + (x + w / 2) * K, TOP + y * K
    l, r_ = LEFT + x * K, LEFT + (x + w) * K
    name = "note-yellow" if sheet_x < CX else "note-cream"
    wl, wr = WORDS[name]
    nx, _, nw = NOTES[name]
    if r_ < nx - 70 or l > nx + nw + 70 or abs((l + r_) / 2 - CX) < 330:
        continue
    clear_of_words = r_ < wl or l > wr  # beside the words: may climb the note's lower corners
    if sheet_top > feet[name] - (CORNER if clear_of_words else LIFT):
        front[labels == i] = 255
front = cv2.dilate(front, np.ones((9, 9), np.uint8))
front_im = chest.copy()
front_im[..., 3] = np.minimum(front_im[..., 3], front)

FONT = glob.glob("C:/Program Files/Roblox/Versions/*/content/fonts/Kalam-Regular.ttf")[0]
INK = (40, 30, 24)
back = Image.open(ROOT / "assets/ui/playtime/sheets/pick-blank.png").convert("RGBA").resize((1920, 1080), Image.LANCZOS)


def over(im, x, y, w=None, h=None, alpha=1.0):
    if w:
        im = im.resize((round(w), round(h or w * im.height / im.width)), Image.LANCZOS)
    if alpha < 1:
        im = im.copy()
        im.putalpha(im.getchannel("A").point(lambda v: int(v * alpha)))
    layer = Image.new("RGBA", back.size, (0, 0, 0, 0))
    layer.paste(im, (round(x), round(y)))
    back.alpha_composite(layer)


def words(lines, cx, cy, size, gap=1.12):
    d = ImageDraw.Draw(back)
    font = ImageFont.truetype(FONT, size)
    top = cy - (len(lines) - 1) * size * gap / 2
    for i, line in enumerate(lines):
        d.text((cx, top + i * size * gap), line, font=font, fill=INK, anchor="mm", stroke_width=1, stroke_fill=INK)


W = chest.shape[1] * K
over(Image.fromarray(chest), LEFT, TOP, W)
rays = Image.open(SRC / "rays.png")
RAYS = 900
mouth = TOP + (DIP_Y - y0) * K
over(rays, CX - RAYS / 2, mouth - RAYS * 0.98, RAYS, RAYS, RAYS_A)
WHEEL = (620, 172, 670)
over(Image.open(READY / "pick-wheel.png"), *WHEEL)
for name, (x, y, w) in NOTES.items():
    note = Image.open(SRC / f"{name}.png").convert("RGBA")
    shade = Image.merge("RGBA", (*Image.new("RGB", note.size, (70, 40, 20)).split(), note.getchannel("A")))
    over(shade, x + 7, y + 9, w, None, 0.55)
    over(note, x, y, w)
words(["3,000 Paper"], 456, 612 + NOTE_DY, 52)
words(["1 h 2x Paper +", "1 h 2x XP"], 1478, 607 + NOTE_DY, 50)
over(Image.fromarray(front_im), LEFT, TOP, W)
for name, (x, y, w) in {"title": (663, 78, 620), "spin": (780, 790, 344), "pencil": (938, 150, 62), "pin": (934, 484, 48)}.items():
    over(Image.open(SRC / f"{name}.png"), x, y, w)
over(Image.open(ROOT / ".planning/playtime/pieces/close.png"), 1594, 79)
slices = json.load(open(READY / "pick-wheel.json"))
NAMES = [["3,000", "Paper"], ["1 h 2x Paper", "+ 1 h 2x XP"], ["Sticker", "chest"], ["5,000", "Paper"], None, None]
for s, lines in zip(slices["slices"], NAMES):
    if s["words"] and lines:
        a = math.radians((s["from"] + s["to"]) / 2)
        r = s["words"] * WHEEL[2] / 2
        words(lines, 955 + r * math.sin(a), 507 - r * math.cos(a), 30 if len(lines[0]) < 9 else 26, 1.0)
back.convert("RGB").save(OUTFILE, quality=92)
print("lid top", TOP, "rim", round(TOP + (RIM_Y - y0) * K), "bottom", round(TOP + chest.shape[0] * K), "feet", feet)
