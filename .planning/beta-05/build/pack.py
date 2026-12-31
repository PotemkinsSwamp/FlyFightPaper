"""Packs the 0.5 screens' pictures for one upload: python .planning/beta-05/build/pack.py ART_FOLDER
upload/small-1.png, small-2.png (many small ones a sheet), cards-1.png .. cards-3.png (two start cards each; the blimp's icon and card wait for its model: Alan 2026-12-31) and rows.txt for UIAssets.day."""
import sys, os
from collections import deque
import numpy as np
from PIL import Image
art = sys.argv[1]; here = os.path.dirname(os.path.abspath(__file__)); out = here + "/upload/"
rows = []
def place(sheet, name, im, x, y, w, h, pad=8):
    im = im.crop(im.getbbox()); k = min((w - 2 * pad) / im.width, (h - 2 * pad) / im.height)
    im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
    px, py = x + (w - im.width) // 2, y + (h - im.height) // 2
    sheet[1].alpha_composite(im, (px, py)); rows.append((name, sheet[0], px, py, im.width, im.height))
def new(name): return (name, Image.new("RGBA", (1024, 1024)))
real = here + "/upload/real/"  # made by real_cards.py; ART_FOLDER only has what is not a thing in the air
def load(n): return Image.open((real if os.path.exists(real + n + ".png") else art + "/") + n + ".png").convert("RGBA")
one, two = new("small-1"), new("small-2")
for i, n in enumerate("ballRed inkPlane aPlus crown bulb voteBox chalkboard modeFfa modeTeam modeAirspace modeFan".split()):
    place(one, n, load(n), i % 3 * 341, i // 3 * 256, 341, 256)
for i, n in enumerate("ballBlue inkDrop dotFull dotEmpty flagRed flagBlue shield planeWhite desk robot clothespin".split()):
    place(two, n, load(n), i % 4 * 256, i // 4 * 256, 256, 256)
place(two, "clothesline", load("clothesline"), 0, 800, 1024, 160)
def bare(path):  # the card without the light grey round it
    im = Image.open(path).convert("RGB"); a = np.asarray(im).astype(int); h, w, _ = a.shape
    grey = (a.max(2) - a.min(2) < 16) & (a.min(2) > 175)
    seen = np.zeros((h, w), bool); q = deque((y, x) for y in range(h) for x in range(w) if (y in (0, h - 1) or x in (0, w - 1)) and grey[y, x])
    for p in q: seen[p] = True
    while q:
        y, x = q.popleft()
        for b, c in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
            if 0 <= b < h and 0 <= c < w and grey[b, c] and not seen[b, c]: seen[b, c] = True; q.append((b, c))
    from PIL import ImageFilter
    mask = Image.fromarray((~seen * 255).astype("uint8")).filter(ImageFilter.MinFilter(5)).filter(ImageFilter.GaussianBlur(1))
    im.putalpha(mask); return im
C = [("cardGrab", "05a-card-paper-grab"), ("cardInk", "05c-card-ink-spill"), ("cardHomework", "05d-card-homework"), ("cardGold", "05e-card-gold-rush"), ("cardLast", "05f-card-last-plane")]
sheets = [one, two]
for i, (n, f) in enumerate(C):
    if i % 2 == 0: sheets.append(new(f"cards-{i // 2 + 1}"))
    place(sheets[-1], n, bare(real + f + ".png" if os.path.exists(real + f + ".png") else f"{here}/../{f}.jpg"), 0, i % 2 * 512, 1024, 512, 4)
for name, im in sheets: im.save(out + name + ".png")
open(out + "rows.txt", "w").write("\n".join("%s %s %d %d %d %d" % r for r in rows))
show = Image.new("RGB", (5 * 512, 512), (120, 120, 120))
for i, (_, im) in enumerate(sheets): t = im.resize((512, 512)); show.paste(t, (i * 512, 0), t)
show.save(out + "all.jpg", quality=90)
