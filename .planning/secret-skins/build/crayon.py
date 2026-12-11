"""A bare shape (shape.py's white-on-clear render) as a kid's black crayon drawing: the hangar's picture of a Secret skin
you don't own (Alan 2026-12-11: "a crayon drawing of a silhouette ... more vague"; not a 3D model).

    python crayon.py [shape.png] [out.png]

Small details are rubbed out first (studs, horns, grooves), the outline wobbles, the fill is fat slanted strokes with bare
paper between them, gone over a second way in places, and strokes running past the line. Clear background; the drawing only, no paper.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

HERE = Path(__file__).resolve().parent
SRC = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE.parent / "mystery/shape.png"
OUT = Path(sys.argv[2]) if len(sys.argv) > 2 else HERE.parent / "mystery/noob-blade-mystery.png"
RUB, WOBBLE, SLANT, OUT_SIZE = 13, 0.2, 38, 512     # px of detail rubbed out; how far the outline wanders; stroke angle
if len(sys.argv) > 3: RUB = int(sys.argv[3])  # (a third argument rubs out less or more)
CRAYON = (30, 27, 30)
rng = np.random.default_rng(84)


def blur(a, r): return np.asarray(Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(r)), float) / 255


def cloud(n, cell):                                   # soft noise, blobs about `cell` px across, 0..1
    small = Image.fromarray((rng.random((n // cell + 2, n // cell + 2)) * 255).astype(np.uint8))
    return np.asarray(small.resize((n, n), Image.BICUBIC), float) / 255


def strokes(n, long, thick, angle):                   # slanted crayon strokes: streaks `long` px long, `thick` px wide
    big = int(n * 1.5)
    raw = Image.fromarray((rng.random((big // thick + 2, big // long + 2)) * 255).astype(np.uint8)).resize((big, big), Image.BICUBIC)
    turned = raw.rotate(angle, resample=Image.BICUBIC)
    o = (big - n) // 2
    return np.asarray(turned.crop((o, o, o + n, o + n)), float) / 255


alpha = np.asarray(Image.open(SRC).convert("RGBA").getchannel("A"), float) / 255
n = alpha.shape[0]
soft = blur(alpha, RUB)
edge = soft + WOBBLE * (cloud(n, 46) - 0.5) + 0.08 * (cloud(n, 14) - 0.5)
inside, around = edge > 0.5, edge > 0.2                # the drawn shape, and a little past its line
press = 0.62 + 0.38 * cloud(n, 150)                    # how hard the hand pressed, patch by patch
core = blur(inside.astype(float), 6) > 0.86 + 0.12 * (cloud(n, 60) - 0.5)   # well inside: the fill; the rest is the outline, uneven
stroke = lambda long, thick, angle, cut: np.clip((strokes(n, long, thick, angle) - cut) * 4.0, 0, 1)
first = stroke(300, 15, SLANT, 0.3)                    # one pass of fat slanted strokes, gaps of bare paper between them
second = stroke(220, 13, SLANT - 27, 0.44) * (cloud(n, 170) > 0.48)          # gone over again in places, another way
fill = np.maximum(first, 0.8 * second)
tooth = blur(rng.random((n, n)), 1.5)                   # the paper's grain: wax skips its low spots
skip = np.where(tooth < 0.47, 0.55, 1.0)
a = np.zeros((n, n))
a[core] = (0.2 + 0.8 * fill[core]) * press[core]
line = inside & ~core
a[line] = np.maximum(0.92 * press[line], fill[line])    # the outline was drawn first and pressed harder
past = around & ~inside
a[past] = np.clip(first[past] - 0.35, 0, 1) * 1.5 * (cloud(n, 80)[past] > 0.5) * press[past]   # strokes running past the line
a = np.clip(blur(a * skip, 1.1) * 1.1, 0, 1)
rgba = np.dstack([np.full((n, n, 3), CRAYON, np.uint8), (a * 255).astype(np.uint8)])
im = Image.fromarray(rgba, "RGBA")
box = im.getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox()
pad = 24; box = (max(box[0] - pad, 0), max(box[1] - pad, 0), min(box[2] + pad, n), min(box[3] + pad, n))
im = im.crop(box); w, h = im.size; k = OUT_SIZE / max(w, h)
im = im.resize((round(w * k), round(h * k)), Image.LANCZOS)
im.save(OUT); print(OUT.name, im.size)
