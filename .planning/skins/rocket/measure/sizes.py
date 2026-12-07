"""Rocket sheet: sizes read off the pixels (portholes, nozzle, bands, view lengths), printed for piece-map.json.
    python .planning/skins/rocket/measure/sizes.py
"""
import os

import numpy as np
from PIL import Image
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
SHEET = os.path.join(HERE, "..", "..", "model-sheets", "legendary", "rocket", "rocket-sheet.png")
a = np.asarray(Image.open(SHEET).convert("RGB")).astype(int)
r, g, b = a[..., 0], a[..., 1], a[..., 2]
bg = np.median(a[:20, :20].reshape(-1, 3), axis=0)
fg = np.sqrt(((a - bg) ** 2).sum(axis=2)) > 60
VIEWS = {"side": (20, 120, 565, 335), "front": (610, 120, 1062, 350), "top": (20, 436, 565, 850),
         "bottom": (1040, 436, 1582, 850), "three_quarter": (1095, 50, 1662, 436)}
blue = (b > r + 45) & (b > 140) & fg
grey = (abs(r - g) < 18) & (abs(g - b) < 22) & (r > 70) & (r < 235) & fg
cream = (r > 205) & (g > 175) & (b > 120) & (b < 215) & (r - b > 25) & fg


def box(mask, v):
    x0, y0, x1, y1 = VIEWS[v]
    ys, xs = np.where(mask[y0:y1, x0:x1])
    return xs.min() + x0, ys.min() + y0, xs.max() + x0 + 1, ys.max() + y0 + 1


def blobs(mask, v, least):
    x0, y0, x1, y1 = VIEWS[v]
    lab, n = ndimage.label(mask[y0:y1, x0:x1])
    out = []
    for i in range(1, n + 1):
        ys, xs = np.where(lab == i)
        if len(xs) >= least:
            out.append((round(xs.mean() + x0, 1), round(ys.mean() + y0, 1), xs.max() - xs.min() + 1, ys.max() - ys.min() + 1, len(xs)))
    return sorted(out)


for v in VIEWS:
    x0, y0, x1, y1 = box(fg, v)
    print(f"{v:14s} box x {x0}..{x1} ({x1 - x0})  y {y0}..{y1} ({y1 - y0})")
print("portholes, side view (centre x, y, wide, tall, pixels):", blobs(blue, "side", 150))
print("portholes, top view:", blobs(blue, "top", 25))
print("portholes, three-quarter:", blobs(blue, "three_quarter", 150))
print("portholes, front view:", blobs(blue, "front", 40))
for v in ("side", "top", "bottom"):
    x0, y0, x1, y1 = VIEWS[v]
    m = grey.copy()
    m[:, : x0 + 480] = False                       # the nozzle is the grey at the back end
    print("nozzle,", v, box(m, v))
# bands along the nose: cream runs on the top view's centre line and the side view's mid-height line
for v, y in (("top", 661), ("bottom", 661), ("side", 296)):
    x0, _, x1, _ = VIEWS[v]
    row = cream[y - 2:y + 3, x0:x1].mean(axis=0) > 0.5
    edges = np.flatnonzero(np.diff(row.astype(int))) + x0 + 1
    print("cream along the nose,", v, "row", y, ":", edges.tolist()[:8])
# wing bands: cream runs across the top view's upper wing at x = 440
for v, x in (("top", 440), ("bottom", 1440)):
    col = cream[436:660, x - 2:x + 3].mean(axis=1) > 0.5
    print("cream bands across the wing,", v, "column", x, ":", (np.flatnonzero(np.diff(col.astype(int))) + 437).tolist())
# body width where no wing covers it, and the side view's heights
for x in (100, 150, 200, 250):
    ys = np.where(fg[436:850, x])[0] + 436
    zs = np.where(fg[120:335, x])[0] + 120
    print(f"x={x}: top view width {ys.max() - ys.min() + 1} (y {ys.min()}..{ys.max()})   side view height {zs.max() - zs.min() + 1} (y {zs.min()}..{zs.max()})")
