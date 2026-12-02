"""Tear the plates' edges by hand, so no edge is straight and no two plates match (Alan 2026-12-02: "you're not going
to get a flat edge if you cut a piece of paper", "too uniform"). Moves each plate's outline in and out by a smooth
random amount (a big wobble plus a fine one), fills new paper from the nearest paper, and lightens a thin rim, as torn
paper shows its fibres.  python roughen.py torn1 torn2 ...  (rewrites pieces/<name>.png; seed from the name)"""
import sys, zlib
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage

for name in sys.argv[1:]:
    path = Path(__file__).parent / "pieces" / f"{name}.png"
    im = np.asarray(Image.open(path).convert("RGBA")).astype(np.float32)
    pad = 24
    im = np.pad(im, ((pad, pad), (pad, pad), (0, 0)))
    inside = im[..., 3] > 128
    d = ndimage.distance_transform_edt(inside) - ndimage.distance_transform_edt(~inside)
    rng = np.random.default_rng(zlib.crc32(name.encode()))
    h, w = inside.shape
    s = max(h, w) / 1000
    big = ndimage.gaussian_filter(rng.standard_normal((h, w)), 14 * s + 6)
    fine = ndimage.gaussian_filter(rng.standard_normal((h, w)), 2.2)
    noise = big / big.std() * (2.5 + 3 * s) + fine / fine.std() * 1.0
    torn = (d + noise) > 0
    labels, n = ndimage.label(torn)  # one piece of paper: no loose crumbs, no holes
    torn = ndimage.binary_fill_holes(labels == 1 + int(np.argmax(ndimage.sum(torn, labels, range(1, n + 1)))))
    core = ndimage.binary_erosion(inside, iterations=8)  # new paper takes the colour of paper well inside, not the old rim
    _, (iy, ix) = ndimage.distance_transform_edt(~core, return_indices=True)
    rgb = np.where((inside & ~ndimage.binary_erosion(inside, iterations=3))[..., None] | ~inside[..., None], im[..., :3][iy, ix], im[..., :3])
    rim = ndimage.distance_transform_edt(torn)
    rgb = rgb + (255 - rgb) * np.clip(1 - rim / 3.5, 0, 1)[..., None] * 0.55  # the light fibrous torn rim
    alpha = np.clip(ndimage.gaussian_filter(torn.astype(np.float32), 0.7) * 255, 0, 255)
    out = np.dstack([np.clip(rgb, 0, 255), alpha]).astype(np.uint8)
    ys, xs = np.nonzero(out[..., 3] > 8)
    Image.fromarray(out[ys.min():ys.max() + 1, xs.min():xs.max() + 1]).save(path)
    print(name, "torn")
