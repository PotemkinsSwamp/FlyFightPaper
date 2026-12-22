"""Makes a ruled paper wider by repeating plain bands of itself (Alan 2026-11-09: the Hangar stats paper needs to be wide
for its rows, with its tape still centred, so it widens on both sides of the tape). Each band [AT - WIDTH, AT) is
repeated right after itself; everything right of AT moves right by WIDTH and down by the ruled lines' slope x WIDTH,
so the lines stay continuous. The one seam per band is blended over `blend` pixels.

    python tools/art/widen_paper.py SOURCE OUT SLOPE AT:WIDTH [AT:WIDTH ...]
    python tools/art/widen_paper.py assets/ui/hangarshelf/source/stats-paper.png assets/ui/hangarshelf/source/stats-wide.png 0.034 210:103 620:103
"""
import sys
import numpy as np
from PIL import Image

img = np.asarray(Image.open(sys.argv[1]).convert('RGBA')).astype(float)
slope = float(sys.argv[3])
blend = 30
# Right-most band first, so the positions of the others stay those of the source.
for at, width in sorted((tuple(map(int, a.split(':'))) for a in sys.argv[4:]), reverse=True):
    h, w, _ = img.shape
    drop = round(slope * width)
    out = np.zeros((h + drop, w + width, 4))
    out[:h, :at] = img[:, :at]
    out[drop:, at:] = img[:, at - width:]  # the band, then the rest, all lowered by `drop`
    for i in range(blend):  # blend the seam at `at` (colour weighted by each side's cover)
        x = at - blend // 2 + i
        t = (i + 0.5) / blend
        a = np.zeros((h + drop, 4)); a[:h] = img[:, x]
        b = np.zeros((h + drop, 4)); b[drop:] = img[:, x - width]
        alpha = a[:, 3] * (1 - t) + b[:, 3] * t
        out[:, x, :3] = (a[:, :3] * a[:, 3:4] * (1 - t) + b[:, :3] * b[:, 3:4] * t) / np.maximum(alpha[:, None], 1e-6)
        out[:, x, 3] = alpha
    img = out
Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(sys.argv[2])
print(sys.argv[2], img.shape[1], 'x', img.shape[0])
