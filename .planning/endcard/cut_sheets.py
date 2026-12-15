"""Cuts the Codex piece sheets (sheets/sheet-N.png, see-through background) into named pieces in pieces/.
A piece is one blob of the sheet's alpha (grown a little first, so a row of crayon dashes stays one piece);
Codex's faint glow (alpha under 40) is cleared. Run: python cut_sheets.py"""
import os
import numpy as np
from PIL import Image
from scipy import ndimage

D = os.path.dirname(os.path.abspath(__file__))
NAMES = {   # reading order as briefed: columns/rows per sheet
    1: ["pencil_red", "pencil_blue", "pencil_yellow", "crayon_red", "crayon_blue"],
    2: ["brush_wide", "brush_red", "brush_blue", "glue", "scissors_red", "scissors_blue"],
    3: ["pot_red", "pot_blue", "pot_yellow", "pot_green", "tape", "eraser", "clip_red", "clip_blue", "clip_yellow", "tack"],
    4: ["protractor", "ruler_short", "ruler_long", "tile_red", "tile_yellow", "tile_blue", "tile_green", "tile_purple", "tile_orange"],
    5: ["burst_red", "burst_blue"],
    6: ["burst_yellow", "ray_yellow", "ray_red", "ray_blue", "dashes_red", "dashes_blue"],
    7: ["plane_red", "plane_blue"],
}
ORDER = {1: "col", 2: "leftcol", 3: "rows", 4: "rows", 5: "row", 6: "leftcol", 7: "row"}


def boxes(alpha, grow=14):
    lab, n = ndimage.label(ndimage.binary_dilation(alpha > 40, iterations=grow))
    out = []
    for sl in ndimage.find_objects(lab):
        ys, xs = sl
        if (ys.stop - ys.start) * (xs.stop - xs.start) < 900: continue     # specks
        out.append((xs.start, ys.start, xs.stop, ys.stop))
    return out


def ordered(bs, how, w):
    cx = lambda b: (b[0] + b[2]) / 2
    cy = lambda b: (b[1] + b[3]) / 2
    if how == "col": return sorted(bs, key=cy)
    if how == "row": return sorted(bs, key=cx)
    if how == "rows":
        top = sorted(bs, key=cy); mid = (cy(top[0]) + cy(top[-1])) / 2
        return sorted([b for b in bs if cy(b) < mid], key=cx) + sorted([b for b in bs if cy(b) >= mid], key=cx)
    if how == "leftcol":   # sheet 2: three brushes in a left column, then the rest left to right; sheet 6: one tall piece, then a column
        if len(bs) == 6 and sorted(bs, key=cx)[0][3] - sorted(bs, key=cx)[0][1] > 0.6 * max(b[3] - b[1] for b in bs):
            first = sorted(bs, key=cx)[0]; return [first] + sorted([b for b in bs if b != first], key=cy)
        left = sorted(bs, key=cx)[:3]
        return sorted(left, key=cy) + sorted([b for b in bs if b not in left], key=cx)


os.makedirs(D + "/pieces", exist_ok=True)
for n, names in NAMES.items():
    im = Image.open(f"{D}/sheets/sheet-{n}.png").convert("RGBA")
    a = np.array(im); a[a[..., 3] < 40] = 0
    bs = ordered(boxes(a[..., 3], 16 if n == 6 else 4), ORDER[n], im.width)   # (sheet 6: a row of dashes is one piece)
    assert len(bs) == len(names), (n, len(bs), len(names))
    for name, (x0, y0, x1, y1) in zip(names, bs):
        piece = a[y0:y1, x0:x1]
        ys, xs = np.nonzero(piece[..., 3]); piece = piece[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        Image.fromarray(piece).save(f"{D}/pieces/{name}.png"); print(n, name, piece.shape[1], piece.shape[0])
