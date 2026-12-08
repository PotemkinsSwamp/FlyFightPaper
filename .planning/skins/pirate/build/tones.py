"""Pirate: how light and dark a picture's wood, gold and cloth are, so the model's paint can be matched to Alan's picture
by numbers (darkest tenth, middle, lightest tenth of each, and its middle colour).
    python .planning/skins/pirate/build/tones.py PICTURE [x0 y0 x1 y1] [PICTURE ...]
A pixel is sorted by its colour: gold (yellow), wood (red-brown), cloth (pale, hardly any colour); sky, magenta and the
black flag are left out.
"""
import sys

import numpy as np
from PIL import Image


def tones(path, box=None):
    im = Image.open(path).convert("RGB"); im = im.crop(box) if box else im
    A = np.asarray(im).astype(float).reshape(-1, 3); R, G, B = A[:, 0], A[:, 1], A[:, 2]
    lum = 0.299 * R + 0.587 * G + 0.114 * B; warm = (R > G) & (G >= B * 0.98) & (R - B > 18)
    kinds = {"gold": warm & (G > 0.60 * R) & (B < 0.66 * G) & (R > 110),
             "wood": warm & (G <= 0.60 * R + 4) & (R > 28),
             "cloth": (R > 150) & (G > 140) & (B > 110) & (R - B < 75) & (R >= B) & (G > 0.82 * R)}
    out = {}
    for k, m in kinds.items():
        if m.sum() < 200: continue
        lo, mid, hi = np.percentile(lum[m], [10, 50, 90]); out[k] = (round(lo), round(mid), round(hi), tuple(int(v) for v in np.median(A[m], 0)), int(m.sum()))
    return out


if __name__ == "__main__":
    args = sys.argv[1:]; i = 0
    while i < len(args):
        path = args[i]; box = None; i += 1
        if i + 3 < len(args) and all(a.lstrip("-").isdigit() for a in args[i:i + 4]): box = tuple(int(a) for a in args[i:i + 4]); i += 4
        print(path, box or "")
        for k, (lo, mid, hi, c, n) in tones(path, box).items(): print("  %-6s darkest tenth %3d, middle %3d, lightest tenth %3d   middle colour %s   (%d px)" % (k, lo, mid, hi, c, n))
