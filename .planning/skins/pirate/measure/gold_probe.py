"""Pirate: reads the gold strips' edges off the sheet's top and bottom views (a working probe for traced.py).
    python .planning/skins/pirate/measure/gold_probe.py
Prints, row by row out from the middle line, where the wing and its gold start and stop (a = pixels along from the nose
tip, d = pixels out), and writes probe-tip.png: the upper wing's tip, 6x, gold outlined, with an (a, d) grid.
"""
import os
import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
SHEET = os.path.join(HERE, "..", "..", "model-sheets", "legendary", "pirate", "pirate-sheet.png")
A = np.asarray(Image.open(SHEET).convert("RGB")).astype(int)
R, G, B = A[..., 0], A[..., 1], A[..., 2]
FG = ~((R > 200) & (G < 90) & (B > 200))                      # not the magenta background
GOLD = FG & (R > 150) & (G > 105) & (B < 0.62 * G) & (R - B > 90)
TOP = (96, 669)


def runs(mask_row):
    idx = np.nonzero(mask_row)[0]
    if not len(idx): return []
    cuts = np.split(idx, np.nonzero(np.diff(idx) > 2)[0] + 1)
    return [(int(c[0]), int(c[-1])) for c in cuts if len(c) >= 3]


if __name__ == "__main__":
    print("upper wing, top view. d: wing from..to (a) | gold runs (a)")
    for d in range(60, 196, 8):
        y = TOP[1] - d
        w = [r for r in runs(FG[y, 96:700])]
        g = [r for r in runs(GOLD[y, 96:700])]
        print(d, w, "|", g)
    print("columns. a: wing d from..to | gold runs (d)")
    for a in range(180, 490, 20):
        col = slice(TOP[1] - 200, TOP[1] - 50)
        w = [(200 - r[1], 200 - r[0]) for r in runs(FG[col, 96 + a])]
        g = [(200 - r[1], 200 - r[0]) for r in runs(GOLD[col, 96 + a])]
        print(a, w, "|", g)
    # the tip, 6x, gold tinted
    x0, y0, x1, y1, Z = 470, 470, 596, 580, 8
    im = Image.fromarray(A[y0:y1, x0:x1].astype(np.uint8)).resize(((x1 - x0) * Z, (y1 - y0) * Z), Image.LANCZOS)
    d = ImageDraw.Draw(im)
    for a in range(380, 500, 10):
        X = (TOP[0] + a - x0) * Z; d.line([(X, 0), (X, im.height)], fill=(0, 255, 255), width=1); d.text((X + 2, 2), str(a), fill=(0, 0, 0))
    for dd in range(100, 200, 10):
        Y = (TOP[1] - dd - y0) * Z; d.line([(0, Y), (im.width, Y)], fill=(0, 255, 0), width=1); d.text((2, Y + 2), str(dd), fill=(0, 0, 0))
    im.save(os.path.join(HERE, "probe-tip.png")); print(os.path.join(HERE, "probe-tip.png"), im.size)
