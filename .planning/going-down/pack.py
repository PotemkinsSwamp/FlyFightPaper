"""The sixteen pictures of the going-down moment and the teaching hand on one 1024 sheet, 4 x 4 cells of 256 (cut.py's pieces;
UIAssets.guide has the cells). python pack.py"""
from PIL import Image
import numpy as np
from scipy import ndimage
P = "pieces/"
a1 = Image.open(P + "a-1.png")  # fan and heart touch at the cut
lab, n = ndimage.label(np.asarray(a1)[..., 3] > 24)
sizes = ndimage.sum(np.ones(lab.shape), lab, range(1, n + 1)); big = [i + 1 for i in np.argsort(sizes)[-2:]]
big.sort(key=lambda k: np.nonzero(lab == k)[1].mean())
mid = (np.nonzero(lab == big[0])[1].max() + np.nonzero(lab == big[1])[1].min()) // 2
print("split at", mid)
fan, heart = a1.crop((0, 0, mid, a1.height)), a1.crop((mid, 0, a1.width, a1.height))
s = Image.open(P + "b-6.png"); arr = np.asarray(s).copy(); lab, n = ndimage.label(ndimage.binary_dilation(arr[..., 3] > 24, iterations=3))
scraps = []
for k in sorted(range(1, n + 1), key=lambda k: -(lab == k).sum())[:2]:
    q = arr.copy(); q[lab != k] = 0; scraps.append(Image.fromarray(q))
load = lambda n: Image.open(P + n + ".png")
m = np.asarray(load("b-4").convert("RGBA")).copy(); r, g, b = (m[..., k].astype(int) for k in range(3))
button = (r > 150) & (g > 90) & (b < r - 40) & (g > b + 20)  # the coloured button: white again, for "move the mouse"
for k in (1, 2): m[..., k][button] = m[..., 0][button]
order = [fan, heart, load("a-2"), load("a-3"), load("a-6"), load("a-7"), load("a-4"), load("a-5"),
         load("b-1"), load("b-2"), load("b-3"), load("b-4"), load("b-5"), *scraps, Image.fromarray(m)]
sheet = Image.new("RGBA", (1024, 1024))
for i, im in enumerate(order):
    im = im.crop(im.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox())
    # the two hands keep one scale and one wrist, so pressing doesn't make the hand jump
    k = 244 / 450 if i in (8, 9) else 244 / max(im.size)
    im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
    x, y = (i % 4) * 256 + (256 - im.width) // 2, (i // 4) * 256 + (256 - im.height) // 2
    if i in (8, 9): x, y = (i % 4) * 256 + 256 - 20 - im.width, (i // 4) * 256 + 250 - im.height
    sheet.paste(im, (x, y))
    if i in (8, 9, 10): print(i, (x % 256, y % 256), im.size)
alpha = np.asarray(sheet).copy(); lab, n = ndimage.label(alpha[..., 3] > 0)  # stray specks
for k, size in enumerate(ndimage.sum(np.ones(lab.shape), lab, range(1, n + 1)), 1):
    if size < 150: alpha[lab == k] = 0
sheet = Image.fromarray(alpha)
sheet.save("guide-sheet.png")
b = Image.new("RGB", sheet.size, (110, 150, 180)); b.paste(sheet, (0, 0), sheet); b.save("guide-sheet-preview.jpg", quality=90)
