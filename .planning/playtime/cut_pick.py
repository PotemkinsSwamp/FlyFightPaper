"""Cut Codex's "Pick one!" and chest sheets into pieces (assets/ui/playtime/sheets/ -> .planning/playtime/pick/).

    python .planning/playtime/cut_pick.py

Each piece is one item of a sheet, found by where the sheet draws it (the boxes below, read off the sheets), cleaned of
faint stray specks and trimmed to its own edge. The notebook paper is the blank concept (pick-blank.png) at screen
size with the cork cut away. Also draws the soft light rays (no picture of them exists on their own).
pack_pick.py puts the pieces where the concept draws them.
"""
from pathlib import Path
import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
SHEETS = ROOT / "assets/ui/playtime/sheets"
OUT = ROOT / ".planning/playtime/pick"
OUT.mkdir(exist_ok=True)


def clean(im):
    """Drop near-invisible pixels and specks that are not part of the item."""
    a = np.array(im)
    a[a[..., 3] < 10] = 0
    n, labels, stats, _ = cv2.connectedComponentsWithStats((a[..., 3] > 0).astype(np.uint8), 8)
    for i in range(1, n):
        if stats[i, cv2.CC_STAT_AREA] < 60:
            a[labels == i] = 0
    return Image.fromarray(a)


def cut(sheet, name, box):
    im = clean(Image.open(SHEETS / sheet).convert("RGBA").crop(box))
    im = im.crop(im.getbbox())
    im.save(OUT / f"{name}.png")
    print(name, im.size)
    return im


# sheet-pick.png (1536 x 1024): the title, the two notes, the Spin! strip.
cut("sheet-pick.png", "title", (0, 0, 1536, 212))
cut("sheet-pick.png", "note-yellow", (0, 212, 745, 765))
cut("sheet-pick.png", "note-cream", (745, 212, 1536, 765))
cut("sheet-pick.png", "spin", (0, 765, 1536, 1024))
# sheet-coins.png: six single coins left to right (its pile and spill were for the small chest).
coins = Image.open(SHEETS / "sheet-coins.png").convert("RGBA").crop((0, 620, 1536, 1024))
alpha = (np.array(clean(coins))[..., 3] > 0).astype(np.uint8)
n, _, stats, _ = cv2.connectedComponentsWithStats(alpha, 8)
found = sorted((stats[i] for i in range(1, n) if stats[i, cv2.CC_STAT_AREA] > 2000), key=lambda s: s[0])
assert len(found) == 6, f"{len(found)} single coins found"
for i, s in enumerate(found):
    x, y, w, h = int(s[0]), int(s[1]), int(s[2]), int(s[3])
    cut("sheet-coins.png", f"coin{i + 1}", (x - 4, 620 + y - 4, x + w + 4, 620 + y + h + 4))


def chests(sheet, names):
    """The wide chest's drawings on a sheet, top to bottom, each without the faint brown haze Codex leaves round it."""
    a = np.array(Image.open(SHEETS / sheet).convert("RGBA"))
    a[a[..., 3] < 40] = 0
    n, labels, stats, _ = cv2.connectedComponentsWithStats((a[..., 3] > 0).astype(np.uint8), 8)
    big = sorted(sorted(range(1, n), key=lambda i: -stats[i, cv2.CC_STAT_AREA])[:len(names)], key=lambda i: stats[i, cv2.CC_STAT_TOP])
    for name, i in zip(names, big):
        x, y, w, h = (int(v) for v in stats[i][:4])
        one = a[y:y + h, x:x + w].copy()
        one[labels[y:y + h, x:x + w] != i] = 0
        Image.fromarray(one).save(OUT / f"{name}.png")
        print(name, (w, h))


# The wide wooden chest (Alan 2026-11-28): open and full of coins; closed and half open for its opening.
chests("chest-wide.png", ["chest-open"])
chests("chest-wide-poses.png", ["chest-closed", "chest-half"])

# The notebook paper: the blank concept at screen size, the cork and the room cut away (the game draws its own board).
blank = Image.open(SHEETS / "pick-blank.png").convert("RGB").resize((1920, 1080), Image.LANCZOS)
rgb = np.array(blank).astype(int)
light = ((rgb.sum(axis=2) > 520) & (rgb[..., 2] > 120)).astype(np.uint8)  # paper and tape, not cork or wood
light = cv2.morphologyEx(light, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8))  # the ruled lines and the margin stay in
n, labels, stats, _ = cv2.connectedComponentsWithStats(light, 4)
biggest = 1 + int(np.argmax(stats[1:, cv2.CC_STAT_AREA]))
mask = (labels == biggest).astype(np.uint8) * 255
mask = cv2.GaussianBlur(mask, (3, 3), 0)
paper = Image.merge("RGBA", (*blank.split(), Image.fromarray(mask)))
box = paper.getbbox()
paper = paper.crop(box)
paper.save(OUT / "paper.png")
print("paper", box)
(OUT / "paper-box.txt").write_text(",".join(map(str, box)))

# Light rays out of the chest: soft pale-yellow beams fanning up from one point, as the concept draws them.
SIZE = 1024
rays = Image.new("L", (SIZE, SIZE), 0)
draw = ImageDraw.Draw(rays)
origin = (SIZE / 2, SIZE * 0.98)
rng = np.random.default_rng(7)
for angle in np.linspace(-66, 66, 15):
    a = np.radians(angle + rng.uniform(-3, 3))
    half = np.radians(rng.uniform(1.0, 2.4))
    reach = SIZE * rng.uniform(0.82, 1.0)
    pts = [origin] + [(origin[0] + reach * np.sin(a + d), origin[1] - reach * np.cos(a + d)) for d in (-half, half)]
    draw.polygon(pts, fill=int(rng.uniform(150, 215)))
rays = rays.filter(ImageFilter.GaussianBlur(5))
# fade out toward the tips
yy, xx = np.mgrid[0:SIZE, 0:SIZE]
far = np.hypot(xx - origin[0], yy - origin[1]) / (SIZE * 0.95)
fade = np.clip(1.15 - far, 0, 1) ** 0.8
alpha = (np.array(rays) * fade).astype(np.uint8)
glow = Image.merge("RGBA", (*Image.new("RGB", (SIZE, SIZE), (255, 226, 110)).split(), Image.fromarray(alpha)))
glow.save(OUT / "rays.png")
print("rays", glow.size)
