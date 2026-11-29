"""The Treasure Map's blue sheet on its own: no cork board round it and no tape (Alan 2026-11-29: at the desk in a
match, Rewards shows only the map over the live game, "no piece of tape, just the map").

Reads pieces/sheet.png (the map's blank sheet, cork and tape drawn in) and writes the same sheet with everything that
is not blue paper made see-through, the tape painted out with paper from beside it, as four tiles the size of the
map's own (pack_map.py): assets/ui/playtime/ready/map-float-tile-1..4.png. Run: python .planning/playtime/cut_sheet.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

HERE = Path(__file__).parent
OUT = HERE.parent.parent / "assets/ui/playtime/ready"
sheet = Image.open(HERE / "pieces/sheet.png").convert("RGB")
W, H = sheet.size
rgb = np.asarray(sheet).astype(np.int16)
r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]


def paper_mask(r, g, b):
    # Blue paper and its white torn edge: never redder than blue. Cork and tape are both warm.
    m = b >= r - 4
    m = ndimage.binary_opening(m, iterations=2)
    labels, n = ndimage.label(m)
    sizes = ndimage.sum(m, labels, range(1, n + 1))
    return labels == (1 + int(np.argmax(sizes)))


mask = paper_mask(r, g, b)

# The tape: the warm notch in the top edge, near the middle. Its box, with room for its shadow.
top = np.argmax(mask, axis=0)  # first paper row in each column
mid = slice(W // 2 - 320, W // 2 + 320)
edge = int(np.median(top[: W // 2 - 320]))
cols = np.where(top[mid] > edge + 25)[0] + mid.start
PAD = 64  # room round the tape for its shadow and for the blend, which stays clear of the tape itself
x0, x1 = int(cols.min()) - PAD, int(cols.max()) + PAD
y1 = int(top[x0 + PAD : x1 - PAD].max()) + PAD
print("tape box", x0, x1, "down to", y1, "edge about", edge)

# Paint it out with the same rows from the stretch of sheet just left of it (its own torn edge comes along).
shift = (x1 - x0) + 30
out = np.asarray(sheet).copy()
src = out[0:y1, x0 - shift : x1 - shift].astype(np.float32)
# (the sheet is lit a little differently along its length: the borrowed paper takes the tone of the paper under the tape)
below = slice(y1, y1 + 40)
src += out[below, x0:x1].reshape(-1, 3).mean(0) - out[below, x0 - shift : x1 - shift].reshape(-1, 3).mean(0)
src = np.clip(src, 0, 255)
src_mask = mask[0:y1, x0 - shift : x1 - shift].copy()
feather = np.ones((y1, x1 - x0), np.float32)
ramp = PAD - 28
for i in range(ramp):
    feather[:, i] = np.minimum(feather[:, i], i / ramp)
    feather[:, -1 - i] = np.minimum(feather[:, -1 - i], i / ramp)
    feather[-1 - i, :] = np.minimum(feather[-1 - i, :], i / ramp)
dst = out[0:y1, x0:x1].astype(np.float32)
out[0:y1, x0:x1] = (dst * (1 - feather[..., None]) + src * feather[..., None]).astype(np.uint8)
# The sheet's shape there: the borrowed edge in the middle of the box, the sheet's own where the feather fades out.
new_mask = mask.copy()
own = mask[0:y1, x0:x1]
new_mask[0:y1, x0:x1] = np.where(feather > 0.5, src_mask, own | src_mask)
new_mask = ndimage.binary_fill_holes(new_mask)

# A soft edge, and paper colour under it (no brown fringe where the edge is half see-through).
alpha = Image.fromarray((new_mask * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.8))
# (and any warm speck of cork or tape left on the sheet's top edge takes the paper's colour too)
o = out.astype(np.int16)
warm = (o[..., 0] > o[..., 2] + 4) & new_mask
warm[y1 + 10 :, :] = False
inside = ndimage.binary_erosion(new_mask, iterations=2) & ~ndimage.binary_dilation(warm, iterations=2)
idx = ndimage.distance_transform_edt(~inside, return_distances=False, return_indices=True)
clean = out[idx[0], idx[1]]
out = np.where(inside[..., None], out, clean)
cut = Image.fromarray(out).convert("RGBA")
cut.putalpha(alpha)
cut.save(HERE / "pieces/sheet-float.png")

hw, hh = (W + 1) // 2, (H + 1) // 2
for i, (x, y) in enumerate([(0, 0), (hw, 0), (0, hh), (hw, hh)]):
    tile = cut.crop((x, y, min(W, x + hw), min(H, y + hh)))
    tile.save(OUT / f"map-float-tile-{i + 1}.png")
    print("tile", i + 1, tile.size)

# A look: on dark and on green, whole and the patched top edge close up.
for name, colour in (("dark", (40, 44, 52)), ("green", (90, 160, 90))):
    bg = Image.new("RGBA", cut.size, colour + (255,))
    bg.alpha_composite(cut)
    bg.convert("RGB").save(HERE / f"pieces/_check-float-{name}.jpg", quality=88)
    bg.crop((x0 - 260, 0, x1 + 260, 260)).resize(((x1 - x0 + 520) * 2, 520), Image.LANCZOS).convert("RGB").save(
        HERE / f"pieces/_check-float-{name}-top.jpg", quality=90)
