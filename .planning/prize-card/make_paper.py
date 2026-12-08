"""The chest prize's paper (Alan 2026-12-07: one light sheet round the plane, the card, the words and the buttons; not
notebook paper). Widens the shop's cream item square (assets/ui/shop/ready/item-square.png) into one long sheet: its
own left and right torn ends, the middle filled with strips of its own middle (some mirrored) so the torn top and
bottom are its own tears, never stretched. Each strip joins where its tear heights match the last one's (top and
bottom), with a short blend, so the edge runs on without a step.
  python .planning/prize-card/make_paper.py  ->  .planning/prize-card/prize-paper.png (1700 x 760)"""
import random
import numpy as np
from PIL import Image, ImageOps

SRC = "assets/ui/shop/ready/item-square.png"
OUT = ".planning/prize-card/prize-paper.png"
W, BLEND, WINDOW = 1700, 14, 24

src = np.asarray(Image.open(SRC).convert("RGBA")).astype(np.float32)
S = src.shape[1]
random.seed(7)


def profile(img):
    """Per column: first and last row that is solid paper."""
    solid = img[:, :, 3] > 128
    top = solid.argmax(axis=0)
    bottom = img.shape[0] - 1 - solid[::-1].argmax(axis=0)
    return top.astype(np.float32), bottom.astype(np.float32)


variants = [src, src[:, ::-1]]  # as drawn and mirrored
profiles = [profile(v) for v in variants]
END = int(S * 0.6)
sheet = np.zeros((S, W, 4), np.float32)
sheet[:, :END] = src[:, :END]
x = END  # sheet column where the next strip's blend starts (overlaps BLEND back)
x -= BLEND
last = None  # profile of the sheet's last WINDOW columns before x
lo, hi = int(S * 0.22), int(S * 0.78)


def sheet_profile(col0):
    return profile(sheet[:, col0:col0 + WINDOW])


def place(img, a, w, at):
    """Lay columns a..a+w of img at sheet column `at`, its first BLEND columns blended over what is there."""
    piece = img[:, a:a + w]
    t = np.ones(w, np.float32)
    t[:BLEND] = np.linspace(0, 1, BLEND)
    t = t[None, :, None]
    sheet[:, at:at + w] = sheet[:, at:at + w] * (1 - t) + piece * t


def best_join(at, choices):
    """Of (variant, column) choices, the one whose first WINDOW columns' tears best match the sheet's at `at`."""
    top, bottom = sheet_profile(at)
    best = None
    for v, a in choices:
        t, b = profiles[v][0][a:a + WINDOW], profiles[v][1][a:a + WINDOW]
        cost = np.abs(t - top).mean() + np.abs(b - bottom).mean()
        if best is None or cost < best[0]: best = (cost, v, a)
    return best


while x < W - (S - END) - 260:  # room left for the right end
    w = random.randint(240, 320)
    choices = [(v, a) for v in (0, 1) for a in range(lo, hi - w)]
    cost, v, a = best_join(x, choices)
    place(variants[v], a, w, x)
    x += w - BLEND
# the right torn end: from wherever its tears match best, to the square's right edge
choices = [(0, a) for a in range(S - END - 60, S - END + 60)]
cost, v, a = best_join(x, choices)
w = S - a  # the whole torn end, never trimmed
if x + w > sheet.shape[1]: sheet = np.concatenate([sheet, np.zeros((S, x + w - sheet.shape[1], 4), np.float32)], axis=1)
place(variants[0], a, w, x)
sheet = sheet[:, :x + w]
Image.fromarray(np.clip(sheet, 0, 255).astype(np.uint8)).save(OUT)
print(OUT, sheet.shape[1], "x", sheet.shape[0])
