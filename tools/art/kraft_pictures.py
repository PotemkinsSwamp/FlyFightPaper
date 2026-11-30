"""Shared cardboard look: a tiling kraft picture cut from today's town pictures, its bump picture, and one soft
edge-shading picture. Usage: python kraft_pictures.py <repo> <outdir>"""
import sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter

repo, out = sys.argv[1], sys.argv[2]
rng = np.random.default_rng(7)

# 1. speckle from today's monorail station north leg (a clean kraft patch), as relative brightness
src = np.asarray(Image.open(f"{repo}/assets/models/monorail-station-north/parts/1-left-stand-box-1-color.png").convert("RGB")).astype(float)
L = src[380:380 + 480, 50:50 + 480].mean(2)
L = L - gaussian_filter(L, 40) + L.mean()  # keep only the speckle, drop any slow shading in the crop
rel = L / L.mean()

# make it tile: blend with a half-shifted copy, the copy wins near the crop's edges (where the seam would be)
n = rel.shape[0]
t = np.minimum(np.arange(n), n - 1 - np.arange(n)) / (n / 2)  # 0 at edges, 1 in the middle
w = np.clip(np.minimum.outer(t, t) * 2.2, 0, 1)
sh = np.roll(rel, (n // 2, n // 2), (0, 1))
rel = w * rel + (1 - w) * sh
rel = 1 + (rel - 1) * (6.5 / ((rel - 1).std() * L.mean()))  # blending softens the speckle: restore today's strength
fine = np.asarray(Image.fromarray(((rel - 0.5) * 255).clip(0, 255).astype("uint8")).resize((1024, 1024), Image.BICUBIC)).astype(float) / 255 + 0.5

# 2. soft blotches (tiling smooth noise), a few % either way, as today's smudgy kraft
def smooth(sigma):
    f = gaussian_filter(rng.standard_normal((1024, 1024)), sigma, mode="wrap")
    return f / f.std()
blot = 1 + 0.03 * smooth(110) + 0.012 * smooth(28)

g = fine * blot
g = g * (203 / 255) / g.mean()  # same average as the old shared picture, so matched colours stay matched
Image.fromarray((g * 255).clip(0, 255).astype("uint8")).convert("RGB").save(f"{out}/kraft-color.png")

# 3. bump picture from the speckle (+ a little of the blotches), as a tangent-space normal map
h = gaussian_filter((fine - 1), 0.8, mode="wrap") + 0.02 * smooth(28)
gy, gx = np.gradient(np.pad(h, 1, mode="wrap"))
gx, gy = gx[1:-1, 1:-1], gy[1:-1, 1:-1]
k = 9.0  # strength
nx, ny, nz = -gx * k, gy * k, np.ones_like(h)
ln = np.sqrt(nx ** 2 + ny ** 2 + nz ** 2)
nrm = np.stack([nx / ln, ny / ln, nz / ln], 2)
Image.fromarray(((nrm * 0.5 + 0.5) * 255).round().clip(0, 255).astype("uint8")).save(f"{out}/kraft-normal.png")
print("normal x/y std", ((nrm[..., 0] * 127.5).std()).round(1), ((nrm[..., 1] * 127.5).std()).round(1))

# 4. soft shading: clear middle, darker rim, strongest at the foot, then the top; sides lighter. Black + alpha.
S = 512
y = np.linspace(0, 1, S)[:, None] * np.ones((1, S))
x = np.ones((S, 1)) * np.linspace(0, 1, S)[None, :]
def band(d, width, amt):
    s = np.clip(1 - d / width, 0, 1)
    return amt * s * s * (3 - 2 * s)  # smooth fall-off
a = 1 - (1 - band(1 - y, 0.23, 0.27)) * (1 - band(y, 0.16, 0.18)) * (1 - band(x, 0.075, 0.10)) * (1 - band(1 - x, 0.075, 0.10))
nz = gaussian_filter(rng.standard_normal((S, S)), 40); a = a * (1 + 0.18 * nz / nz.std())
a = gaussian_filter(a, 6, mode='nearest').clip(0, 1)
rgba = np.zeros((S, S, 4), "uint8"); rgba[..., 3] = (a * 255).round()
Image.fromarray(rgba, "RGBA").save(f"{out}/kraft-shade.png")
print("kraft mean", (g * 255).mean().round(1), "std", (g * 255).std().round(1), "shade max alpha", a.max().round(2))
