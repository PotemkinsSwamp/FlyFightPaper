# The picked badge picture (3-box) shrunk onto more of its own blue paper so the whole banner sits inside Roblox's
# circle crop. The artwork itself is not redrawn.
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
D = r"D:/FlyFightPaper/.planning/secret-skins/capsule/"
SCALE = 0.74
src = Image.open(D + "badge-concepts/3-box.png").convert("RGB")
N = src.width
n = round(N * SCALE)
pad = (N - n) // 2
small = src.resize((n, n), Image.LANCZOS)
arr = np.asarray(small).astype(np.float32)
# More paper: each edge pixel carried outward, smoothed, with the paper's own grain put back.
wide = np.pad(arr, ((pad, N - n - pad), (pad, N - n - pad), (0, 0)), mode="edge")
# (Only the paper counts toward the smoothing: the artwork inside is masked out, so the banner's cream never bleeds in.)
valid = np.ones((N, N), np.float32)
valid[pad + 5:pad + n - 5, pad + 5:pad + n - 5] = 0
from scipy.ndimage import gaussian_filter
def blur(a): return gaussian_filter(a, sigma=(30, 30, 0), mode="nearest")
soft = blur(wide * valid[:, :, None]) / np.maximum(blur(valid[:, :, None]), 1e-4)
patch = arr[8:60, n // 2 - 150:n // 2 + 150]  # plain paper along the top edge
grain = float(np.mean(np.std(patch - np.asarray(Image.fromarray(patch.astype(np.uint8)).filter(ImageFilter.GaussianBlur(4))).astype(np.float32), axis=(0, 1))))
rng = np.random.default_rng(7)
noise = rng.normal(0, grain, (N, N, 1)).astype(np.float32)
noise = np.asarray(Image.fromarray(np.clip(noise[:, :, 0] * 8 + 128, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.7))).astype(np.float32)
noise = ((noise - 128) / 8 * 1.6)[:, :, None]
ground = np.clip(soft + noise, 0, 255)
# The artwork laid on it, its outer few pixels feathered into the new paper.
mask = Image.new("L", (N, N), 0)
ImageDraw.Draw(mask).rectangle((pad + 6, pad + 6, pad + n - 7, pad + n - 7), fill=255)
m = np.asarray(mask.filter(ImageFilter.GaussianBlur(3))).astype(np.float32)[:, :, None] / 255
out = Image.fromarray(np.clip(wide * m + ground * (1 - m), 0, 255).astype(np.uint8))
out.save(D + "badge-concepts/3-box-fitted.png")
out.resize((512, 512), Image.LANCZOS).save(D + "badge-icon-512.png")
print("grain", round(grain, 2), "pad", pad)

# How Roblox shows it: the circle at 512, 150, 64 and 40 across.
BG = (40, 40, 44)
def circ(size):
    s = out.resize((size, size), Image.LANCZOS)
    k = Image.new("L", (size * 4, size * 4), 0)
    ImageDraw.Draw(k).ellipse((0, 0, size * 4 - 1, size * 4 - 1), fill=255)
    o = Image.new("RGB", (size, size), BG)
    o.paste(s, (0, 0), k.resize((size, size), Image.LANCZOS))
    return o
sheet = Image.new("RGB", (512 + 40 + 150 + 40, 552), BG)
sheet.paste(circ(512), (20, 20))
sheet.paste(circ(150), (562, 40))
sheet.paste(circ(64), (605, 230))
sheet.paste(circ(40), (617, 330))
sheet.save(D + "badge-icon-as-circle.png")
