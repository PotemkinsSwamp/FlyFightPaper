"""Shared town materials beyond cardboard (Alan 2026-11-30: pages, book cloth, printed carton and crayon wax need their
own textures). Each is a tiling 1024 picture, light grey so the part's colour tints it, plus its bump picture.
Usage: python material_pictures.py <outdir>"""
import sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter

out = sys.argv[1]
N = 1024
rng = np.random.default_rng(11)
Y, X = np.mgrid[0:N, 0:N] / N  # 0..1, tiling coordinates


def smooth(sigma, shape=(N, N)):
    f = gaussian_filter(rng.standard_normal(shape), sigma, mode="wrap")
    return f / f.std()


def save(name, g, height, strength, mean):
    g = g * mean / g.mean()  # every picture keeps one known average, so a part's colour comes out predictable
    Image.fromarray((g * 255).clip(0, 255).astype("uint8")).convert("RGB").save(f"{out}/{name}-color.png")
    gy, gx = np.gradient(np.pad(height, 1, mode="wrap"))
    nx, ny, nz = -gx[1:-1, 1:-1] * strength, gy[1:-1, 1:-1] * strength, np.ones((N, N))
    ln = np.sqrt(nx ** 2 + ny ** 2 + nz ** 2)
    nrm = np.stack([nx / ln, ny / ln, nz / ln], 2)
    Image.fromarray(((nrm * 0.5 + 0.5) * 255).round().clip(0, 255).astype("uint8")).save(f"{out}/{name}-normal.png")
    print(name, "mean", round(g.mean() * 255), "std", round((g * 255).std(), 1))


# PAGES: the edge of a stack of sheets. Thin darker lines across, uneven spacing and strength, some sheets a shade
# off-white, slight waviness; a fine paper fibre on top. Lines run along X (across the picture).
rows = np.zeros(N)
y = 0.0
while y < N:
    i0 = int(y)
    rows[i0 % N] += rng.uniform(0.10, 0.25)  # the gap between two sheets
    y += rng.uniform(5, 11)
rows = gaussian_filter(rows, 0.7, mode="wrap")
sheet_tone = gaussian_filter(rng.standard_normal(N), 3, mode="wrap") * 0.012
wave = (smooth(60) * 2.5).astype(int)  # lines drift up and down a few pixels across the stack
idx = (np.arange(N)[:, None] + wave) % N
pages = 1 - rows[idx] + sheet_tone[idx] + 0.012 * smooth(1.2) + 0.015 * smooth(90)
save("pages", pages, -rows[idx] * 1.0 + 0.01 * smooth(1.2), 6.0, 0.93)

# BOOK CLOTH: a fine woven cross-hatch (threads about 5 px apart, slightly irregular), worn lighter patches.
t = 2 * np.pi * N / 5.2
warp = np.sin(t * X + 0.6 * smooth(8)) * 0.5 + 0.5
weft = np.sin(t * Y + 0.6 * smooth(8)) * 0.5 + 0.5
weave = 0.5 * warp + 0.5 * weft
wear = np.clip(smooth(70), 0, None) * 0.035
cloth = 1 - 0.12 * weave + wear + 0.02 * smooth(1.0) + 0.02 * smooth(40)
save("cloth", cloth, weave * 0.4 + 0.02 * smooth(1.0), 4.0, 0.88)

# PRINTED CARTON: smooth coated board. Very fine print grain, faint blotches, a few long soft creases.
crease = np.zeros((N, N))
for _ in range(7):
    ang = rng.uniform(0, np.pi)
    off = rng.uniform(0, 1)
    d = ((X * np.cos(ang) + Y * np.sin(ang) - off) % 1.0)
    d = np.minimum(d, 1 - d) * N
    crease += np.exp(-(d / 1.3) ** 2) * rng.uniform(0.02, 0.05) * np.clip(smooth(120), 0, None)
carton = 1 - 0.012 * smooth(0.8) + 0.008 * smooth(80) + 0.01 * smooth(18) - crease
save("carton", carton, -crease * 4 + 0.006 * smooth(0.8), 5.0, 0.98)

# CRAYON WAX: soft waxy smudges and fine streaks along the crayon (along Y), a few rubbed lighter flecks.
streak = gaussian_filter(rng.standard_normal((N, N)), (40, 1.2), mode="wrap")
streak /= streak.std()
fleck = np.clip(smooth(2), 2.2, None) - 2.2
wax = 1 - 0.07 * streak + 0.03 * smooth(50) + 0.08 * fleck
save("wax", wax, 0.25 * streak + 0.1 * smooth(50), 3.0, 0.92)
