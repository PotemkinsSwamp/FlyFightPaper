"""Shared town materials for the parts-rebuild pilot, cut from today's approved bell-tower pictures.
Writes the PNGs to assets/materials/ (upload with tools/upload_texture.py: Studio shows a MaterialVariant only from
uploaded ids, not from local files or EditableImages)."""
import numpy as np
from PIL import Image, ImageDraw

SRC = r"D:\FlyFightPaper\assets\models\bell-tower"
OUT = r"D:\FlyFightPaper\assets\materials"


def seamless(a):
    """Cross-fade the patch with itself rolled by half: wraps without a seam."""
    n = a.shape[0]
    t = np.abs(np.linspace(-1, 1, n))
    w = 1 - np.maximum.outer(t, t)          # 1 in the middle, 0 at the edges
    w = np.clip(w * 2.0, 0, 1)[..., None]
    r = np.roll(np.roll(a, n // 2, 0), n // 2, 1)
    return a * w + r * (1 - w)


def crop(piece, kind, box):
    return np.asarray(Image.open(f"{SRC}\\parts\\{piece}-{kind}.png").convert("RGB").crop(box), dtype=np.float64)


import os
os.makedirs(OUT, exist_ok=True)
box = (1200, 1000, 2000, 1800)

# 1. Cardboard colour: grain only, mean scaled to 0.8 so the part's colour sets the tint.
col = crop("29-clock-body", "color", box)
mean = col.reshape(-1, 3).mean(0)
grain = seamless(col / mean * 0.8 * 255)
Image.fromarray(np.clip(grain, 0, 255).astype(np.uint8)).resize((1024, 1024), Image.LANCZOS).save(f"{OUT}\\cardboard-color.png")
tint = np.clip(mean / 0.8, 0, 255)
print("cardboard mean", mean.round(1), "part colour", tint.round(0))

# 2. Cardboard bumps (the crinkle), also worn by crumpled paper at a bigger scale.
nor = seamless(crop("29-clock-body", "normal", box))
v = nor / 255 * 2 - 1
v /= np.linalg.norm(v, axis=2, keepdims=True)
Image.fromarray(((v + 1) / 2 * 255).round().astype(np.uint8)).resize((1024, 1024), Image.LANCZOS).save(f"{OUT}\\cardboard-normal.png")

# 3. Cut-cardboard edge: the painted wave rows, colours sampled from the arch's inside strip.
c = crop("13-arches-front-left", "color", (40, 2500, 330, 2860)).reshape(-1, 3)
c = c[c.sum(1) > 90]
lum = c.sum(1)
dark = c[lum <= np.percentile(lum, 40)].mean(0)
light = c[lum >= np.percentile(lum, 92)].mean(0)
print("edge dark", dark.round(0), "light", light.round(0))
S, rows = 512, 4
im = Image.new("RGB", (S * 4, S * 4), tuple(int(x) for x in dark))
d = ImageDraw.Draw(im)
row = S * 4 / rows
lw = int(row * 0.09)
for r in range(rows):
    y0 = r * row
    d.rectangle([0, y0, S * 4, y0 + lw], fill=tuple(int(x) for x in light))
    pts = [(x, y0 + row * 0.55 + row * 0.28 * np.sin(x / (S * 4) * 2 * np.pi * 6)) for x in range(0, S * 4 + 1, 4)]
    d.line(pts, fill=tuple(int(x) for x in light), width=lw)
im.resize((S, S), Image.LANCZOS).save(f"{OUT}\\edge-color.png")

# 4. Clock sticker: today's cream face with its 12 ticks, outside the circle see-through.
clk = Image.open(f"{SRC}\\clock\\clock-color.png").convert("RGB")
reg = np.asarray(clk.crop((853, 1280, 1700, 2048)), dtype=np.int32)
mask = reg.sum(2) > 200
ys, xs = np.nonzero(mask)
cx, cy = (xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2
rad = min(xs.max() - xs.min(), ys.max() - ys.min()) / 2 - 2
print("clock face radius px", rad)
x0, y0 = int(853 + cx - rad), int(1280 + cy - rad)
face = clk.crop((x0, y0, x0 + int(2 * rad), y0 + int(2 * rad))).convert("RGBA")
yy, xx = np.mgrid[0:face.height, 0:face.width]
inside = ((xx - rad) ** 2 + (yy - rad) ** 2) <= rad ** 2
a = np.asarray(face).copy()
a[..., 3] = np.where(inside, 255, 0)
Image.fromarray(a).resize((512, 512), Image.LANCZOS).save(f"{OUT}\\clock-sticker.png")

# 5. Polished metal (bell, topper ball): tiny flat maps, the part's colour is the gold.
Image.new("L", (4, 4), 255).save(f"{OUT}\\metal-metalness.png")
Image.new("L", (4, 4), 36).save(f"{OUT}\\metal-roughness.png")

# 6. Wood (abacus frame; any wooden building): today's only grain strip, a beam face at 8 px per stud. Strips are
# stacked shifted and flipped so the rows don't line up, then made seamless; mean 0.8 so the part colour tints it.
w = np.asarray(Image.open(r"D:\FlyFightPaper\assets\models\abacus-hall\parts\5-open-wood-abacus-frame-color.png")
               .convert("RGB").crop((16, 924, 784, 1020)), dtype=np.float64)  # 768 x 96
rows = []
for i, shift in enumerate((0, 411, 157, 620, 289, 530, 88, 702)):  # uneven, so knots don't line up
    s = np.roll(w, shift, axis=1)
    rows.append(s[::-1] if i % 2 else s)
wood = np.concatenate(rows, 0)  # 768 x 768 = 96 x 96 studs
wmean = wood.reshape(-1, 3).mean(0)
wood = seamless(wood / wmean * 0.8 * 255)
Image.fromarray(np.clip(wood, 0, 255).astype(np.uint8)).resize((512, 512), Image.LANCZOS).save(f"{OUT}\\wood-color.png")
print("wood mean", wmean.round(1), "part colour", np.clip(wmean / 0.8, 0, 255).round(0), "studs per tile 96")

print("files", sorted(f for f in os.listdir(OUT) if f.endswith(".png")))
