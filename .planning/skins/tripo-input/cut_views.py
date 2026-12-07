"""Cut a model sheet (views on flat magenta) into one see-through PNG per view.

usage: cut_views.py <sheet.png> <out_dir> <id> [keep]
"keep" = the craft itself has pink or violet paint; keep its colours as drawn. The sheet layout is: top row SIDE, FRONT, three-quarter; bottom row TOP, BOTTOM.
"""
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

sheet, out_dir, sid = sys.argv[1], sys.argv[2], sys.argv[3]
CANVAS, FILL = 1024, 900
os.makedirs(out_dir, exist_ok=True)

a = np.asarray(Image.open(sheet).convert("RGB")).astype(np.float32)
H, W, _ = a.shape
spill = np.minimum(a[..., 0], a[..., 2]) - a[..., 1]
bg_spill = float(np.median(spill[:20, :20]))
bg = np.median(a[:20, :20].reshape(-1, 3), axis=0)
m = np.clip(spill / bg_spill, 0, 1)

# colour with the magenta taken back out, and an alpha that keeps see-through parts solid
rgb = np.clip((a - m[..., None] * bg) / np.maximum(1 - m, 0.15)[..., None], 0, 255)
alpha = np.clip((0.97 - m) / 0.2, 0, 1)

fg = m < 0.8
if "keep" in sys.argv[4:]:
    # a craft with pink or violet paint (Pixel Invader, Boombox, Crystal Jet): taking magenta out would recolour it, so
    # the cut goes by distance from the background colour alone (its pinks sit 47+ away, the background's noise under 20)
    dist = np.sqrt(((a - bg) ** 2).sum(axis=2))
    rgb = a
    alpha = ndimage.minimum_filter(np.clip((dist - 25) / 20, 0, 1), 3)
    fg = dist > 35
lab, n = ndimage.label(ndimage.binary_dilation(fg, iterations=8))
sizes = ndimage.sum(fg, lab, range(1, n + 1))
keep = np.argsort(sizes)[::-1][:5] + 1
assert len(keep) == 5, f"{sid}: found {len(keep)} views"
boxes = []
for k in keep:
    ys, xs = np.where((lab == k) & fg)
    boxes.append((k, xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))

top_row = sorted([b for b in boxes if (b[2] + b[4]) / 2 < H / 2], key=lambda b: b[1])
bot_row = sorted([b for b in boxes if (b[2] + b[4]) / 2 >= H / 2], key=lambda b: b[1])
assert len(top_row) == 3 and len(bot_row) == 2, f"{sid}: rows {len(top_row)}/{len(bot_row)}"
named = dict(zip(["left", "front", "threequarter"], top_row))
named.update(zip(["top", "bottom"], bot_row))

scale = FILL / max(max(b[3] - b[1], b[4] - b[2]) for b in boxes)
for name, (k, x0, y0, x1, y1) in named.items():
    al = np.where(lab[y0:y1, x0:x1] == k, alpha[y0:y1, x0:x1], 0)
    piece = np.dstack([rgb[y0:y1, x0:x1], al * 255]).astype(np.uint8)
    im = Image.fromarray(piece, "RGBA").convert("RGBa")
    im = im.resize((round((x1 - x0) * scale), round((y1 - y0) * scale)), Image.LANCZOS).convert("RGBA")
    canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    canvas.paste(im, ((CANVAS - im.width) // 2, (CANVAS - im.height) // 2))
    canvas.save(f"{out_dir}/{sid}-{name}.png")
    if name == "left":
        canvas.transpose(Image.FLIP_LEFT_RIGHT).save(f"{out_dir}/{sid}-right.png")
    print(sid, name, (x0, y0, x1, y1), im.size)
