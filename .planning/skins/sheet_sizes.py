"""A model sheet's sizes read off the pixels (view boxes, the clash check, widths and heights along the body), for its piece-map.json.
    python .planning/skins/sheet_sizes.py mech|pirate
"""
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
SKIN = sys.argv[1]
SHEET = os.path.join(HERE, "model-sheets", "legendary", SKIN, SKIN + "-sheet.png")
a = np.asarray(Image.open(SHEET).convert("RGB")).astype(int)
r, g, b = a[..., 0], a[..., 1], a[..., 2]
bg = np.median(a[:20, :20].reshape(-1, 3), axis=0)
fg = np.sqrt(((a - bg) ** 2).sum(axis=2)) > 60
VIEWS = {"mech": {"side": (10, 120, 580, 340), "front": (585, 85, 1095, 350), "top": (40, 430, 610, 880),
                  "bottom": (1010, 430, 1570, 880), "three_quarter": (1095, 30, 1672, 425)},
         "pirate": {"side": (20, 140, 620, 380), "front": (620, 150, 1060, 395), "top": (80, 460, 690, 870),
                    "bottom": (930, 460, 1540, 870), "three_quarter": (1090, 60, 1672, 445)}}[SKIN]
# colours worth finding as blobs: name -> mask
MARKS = {"mech": {"blue (wings, fins)": ((b > r + 35) & (b > g + 15) & (b > 90) & fg, 400),
                  "glowing (nose, vents, gold bands)": ((r > 200) & (g > 110) & (b < 110) & fg, 60)},
         "pirate": {"cream (sails)": ((r > 200) & (g > 185) & (b > 150) & fg, 300),
                    "black (flag)": ((r < 60) & (g < 60) & (b < 70) & fg, 40),
                    "gold (trim, masts)": ((r > 190) & (g > 130) & (b < 100) & (r > b + 110) & fg, 150)}}[SKIN]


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


if __name__ == "__main__":
    M = {v: main_blob(v) for v in VIEWS}
    for v in VIEWS:
        x0, y0, x1, y1 = box(M[v])
        ys = np.where(M[v][:, x0])[0]
        print(f"{v:14s} box x {x0}..{x1} ({x1 - x0})  y {y0}..{y1} ({y1 - y0})   leftmost point at row {ys.mean():.1f}")
    for v in ("side", "top", "bottom", "front"):
        for name, (mask, least) in MARKS.items():
            print(v, name, "(x0, y0, x1, y1, pixels):", blobs(mask & M[v], least))
    # the outline's width along the body in the top and bottom views, its height in the side view, and the body without
    # the blue wings (every 25 px from the nose)
    tx0, sx0, bx0 = box(M["top"])[0], box(M["side"])[0], box(M["bottom"])[0]
    for d in range(25, 580, 25):
        line = f"{d:4d} from the nose:"
        for v, x in (("top", tx0 + d), ("bottom", bx0 + d), ("side", sx0 + d)):
            col = np.where(M[v][:, x])[0]
            line += f"  {v} {col.min()}..{col.max()} ({col.max() - col.min() + 1})" if len(col) else f"  {v} -"
        print(line)
