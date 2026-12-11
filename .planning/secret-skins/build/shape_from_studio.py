"""The craft WITH its noob as a bare white shape, from a Studio capture (the real in-game noob, sitting up and waving,
everything white neon on a black wall, narrow lens), for crayon.py.

    python shape_from_studio.py capture.jpg out-shape.png

White on clear, 1024 square, the shape centred with a little room, like shape.py's.
"""
import sys

import numpy as np
from PIL import Image

src, out = sys.argv[1], sys.argv[2]
grey = np.asarray(Image.open(src).convert("L"))
mask = grey > 150  # past the glow's halo; low enough to keep his head, which does not glow
ys, xs = np.nonzero(mask)
x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
side = int(max(x1 - x0, y1 - y0) * 1.12)
cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
canvas = np.zeros((side, side), bool)
ox, oy = side // 2 - (cx - x0), side // 2 - (cy - y0)
canvas[oy:oy + (y1 - y0 + 1), ox:ox + (x1 - x0 + 1)] = mask[y0:y1 + 1, x0:x1 + 1]
alpha = Image.fromarray((canvas * 255).astype(np.uint8)).resize((1024, 1024), Image.LANCZOS)
white = Image.new("RGBA", (1024, 1024), (255, 255, 255, 0))
white.putalpha(alpha)
white.save(out)
