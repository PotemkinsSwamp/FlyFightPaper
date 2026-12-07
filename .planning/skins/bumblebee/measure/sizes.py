"""Bumblebee sheet: sizes read off the pixels (view boxes, insect wings, antennae, stinger, fins, widths), for piece-map.json.
    python .planning/skins/bumblebee/measure/sizes.py
"""
import os

import numpy as np
from PIL import Image
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
SHEET = os.path.join(HERE, "..", "..", "model-sheets", "legendary", "bumblebee", "bumblebee-sheet.png")
a = np.asarray(Image.open(SHEET).convert("RGB")).astype(int)
r, g, b = a[..., 0], a[..., 1], a[..., 2]
bg = np.median(a[:20, :20].reshape(-1, 3), axis=0)
fg = np.sqrt(((a - bg) ** 2).sum(axis=2)) > 60
VIEWS = {"side": (20, 120, 600, 345), "front": (600, 110, 1070, 355), "top": (20, 430, 600, 900),
         "bottom": (1060, 430, 1640, 900), "three_quarter": (1100, 20, 1672, 445)}
pale = (r > 185) & (g > 150) & (b > 170) & fg                                   # the see-through insect wings (pink-white over the magenta)
red = (r > 95) & (r < 200) & (g < 80) & (b < 80) & (r > g + 45) & fg             # antennae and stinger
yellow = (r > 200) & (g > 140) & (b < 110) & fg
brown = (r < 130) & (g < 105) & (b < 90) & (r >= b) & fg & ~red


def main_blob(v):
    """The view's drawing without its label: the biggest connected shape in the view's box."""
    x0, y0, x1, y1 = VIEWS[v]
    lab, n = ndimage.label(fg[y0:y1, x0:x1])
    big = 1 + int(np.argmax(ndimage.sum(np.ones_like(lab), lab, range(1, n + 1))))
    m = np.zeros_like(fg)
    m[y0:y1, x0:x1] = lab == big
    return m


def box(mask):
    ys, xs = np.where(mask)
    return int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1


def blobs(mask, least):
    lab, n = ndimage.label(mask)
    out = []
    for i in range(1, n + 1):
        ys, xs = np.where(lab == i)
        if len(xs) >= least:
            out.append((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1, len(xs)))
    return sorted(out)


M = {v: main_blob(v) for v in VIEWS}
for v in VIEWS:
    x0, y0, x1, y1 = box(M[v])
    ys = np.where(M[v][:, x0])[0]
    print(f"{v:14s} box x {x0}..{x1} ({x1 - x0})  y {y0}..{y1} ({y1 - y0})   leftmost point at row {ys.mean():.1f}")
for v in ("side", "top", "front", "three_quarter"):
    print(v, "pale wings (x0, y0, x1, y1, pixels):", blobs(pale & M[v], 300))
    print(v, "red pieces:", blobs(red & M[v], 40))
# widths along the body in the top and bottom views, heights in the side view (every 25 px from the nose)
tx0, sx0, bx0 = box(M["top"])[0], box(M["side"])[0], box(M["bottom"])[0]
body = (yellow | brown)
for d in range(25, 560, 25):
    line = f"{d:4d} from the nose:"
    for v, x in (("top", tx0 + d), ("bottom", bx0 + d), ("side", sx0 + d)):
        col = np.where((body & M[v])[:, x])[0]
        line += f"  {v} {col.min()}..{col.max()} ({col.max() - col.min() + 1})" if len(col) else f"  {v} -"
    print(line)
